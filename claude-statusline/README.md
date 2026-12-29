# claude-statusline

Status line for Claude Code:

![The status line below Claude Code's input box](assets/statusline.png)

Renders, in one line:

- **Git branch** of the current workspace (omitted outside a repo; short SHA when detached)
- **Model** display name
- **Ctx** — context-window usage as a green→yellow→red bar with percentage and `used/total` tokens
- **5h / 7d** — session rate-limit usage bars with time-until-reset
- **[CAVEMAN:MODE]** indicator when the caveman plugin's mode flag is active

Inside a Herdr app pane it also writes the context percentage, model and effort level (`{"pct":34,"model":"Opus 5.6","effort":"high"}`) to `data\claude-statusline\<terminal id>.json` in the app's folder (`~\.config\herdr-app`), which the Agent Cards mod of [herdr-mods](https://github.com/Cerbrus/herdr-mods) shows per agent.

A `SessionStart` and `SessionEnd` hook (`herdr-session.ps1`) records, per Herdr terminal, which conversation runs there in `data\claude-statusline\<terminal id>.session.json`. A normal exit (`/exit`, Ctrl+C, logout) removes it; anything else, such as a reboot, keeps it. When herdr-core brings the terminal back, the `powershell-profile` utility resumes that conversation with `claude --resume`.

The same script, as a `Stop` and `Interrupt` hook, writes the background work still running when a turn ends (shells, watchers, background agents, workflows, from the hook's `background_tasks`, and scheduled wakeups from `session_crons`) to `data\claude-statusline\<terminal id>.tasks.json`, and removes it when nothing runs and at the start and end of a session. Agent Cards shows such an agent as Waiting instead of Idle and keeps it awake.

## Files

| File | Purpose |
|------|---------|
| `pr-statusline.ps1` | The status line script; Claude Code pipes session JSON to it on stdin |
| `herdr-session.ps1` | `SessionStart`/`SessionEnd` hook that records the conversation of a Herdr terminal; `Stop`/`Interrupt` hook that records its background work |
| `Install.ps1` | Points `statusLine` in Claude Code's `settings.json` at the script and adds the hooks |

## Install

```powershell
.\Install.ps1
```

Updates the `statusLine` entry and the `SessionStart`, `SessionEnd`, `Stop` and `Interrupt` hooks in `settings.json` (in `$env:CLAUDE_CONFIG_DIR`, defaulting to `~\.claude`), preserving all other settings. If `settings.json` doesn't exist yet (Claude Code never started), the installer skips with a message — start Claude Code once and re-run. Idempotent. After moving this repo, re-run it: the entry references the script by absolute path.

## Test

Feed it a sample payload:

```powershell
'{"model":{"display_name":"Test"},"context_window":{"used_percentage":42}}' | powershell -File .\pr-statusline.ps1
```
