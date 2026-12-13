$ErrorActionPreference = 'Stop'
[Console]::InputEncoding = [System.Text.Encoding]::UTF8

if ($env:HC_TERMINAL_ID -notmatch '^[A-Za-z0-9][A-Za-z0-9_-]*$') { exit 0 }
$AppHome = if ($env:HERDR_APP_HOME) { $env:HERDR_APP_HOME } else { Join-Path $HOME '.config\herdr-app' }
if (-not (Test-Path -LiteralPath $AppHome)) { exit 0 }

try {
    $Data = [Console]::In.ReadToEnd() | ConvertFrom-Json
    $Dir = Join-Path $AppHome 'data\claude-statusline'
    $File = Join-Path $Dir "$($env:HC_TERMINAL_ID).session.json"
    switch ($Data.hook_event_name) {
        'SessionStart' {
            if ($Data.session_id) {
                [void][System.IO.Directory]::CreateDirectory($Dir)
                $Json = [pscustomobject]@{ session_id = $Data.session_id; cwd = $Data.cwd } | ConvertTo-Json -Compress
                [System.IO.File]::WriteAllText($File, $Json)
            }
        }
        'SessionEnd' {
            if ($Data.reason -in 'prompt_input_exit', 'logout', 'bypass_permissions_disabled') {
                Remove-Item -LiteralPath $File -ErrorAction SilentlyContinue
            }
        }
    }
} catch {}
exit 0
