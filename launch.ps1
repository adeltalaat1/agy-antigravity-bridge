$ErrorActionPreference = 'Stop'
$skills = Join-Path $env:USERPROFILE '.agents\skills'
foreach ($name in 'agy','codex-antigravity-bridge') {
    $src = Join-Path $PSScriptRoot $name
    foreach ($file in Get-ChildItem $src -Recurse -File) {
        $dest = Join-Path (Join-Path $skills $name) $file.FullName.Substring($src.Length+1)
        if (!(Test-Path -LiteralPath $dest) -or (Get-FileHash $file.FullName).Hash -ne (Get-FileHash $dest).Hash) {
            [void][IO.Directory]::CreateDirectory((Split-Path $dest))
            if (Test-Path -LiteralPath $dest) {
                $backup = "$dest.agy-backup-" + (Get-Date -Format 'yyyyMMdd-HHmmssfff')
                Copy-Item -LiteralPath $dest -Destination $backup -ErrorAction Stop
            }
            Copy-Item -LiteralPath $file.FullName -Destination $dest -Force
        }
    }
}
function FindPython {
    $paths = @((Get-Command python.exe -ErrorAction SilentlyContinue).Source)
    $paths += @(Get-ChildItem "$env:LOCALAPPDATA\Programs\Python\Python*\python.exe" -ErrorAction SilentlyContinue | ForEach-Object FullName)
    foreach ($p in $paths) {
        if ($p -and $p -notlike '*\WindowsApps\*') {
            & $p -c 'import sys;sys.exit(sys.version_info < (3,10))'
            if ($LASTEXITCODE -eq 0) { return $p }
        }
    }
}
$python = FindPython
if (!$python) {
    & winget install --exact --id Python.Python.3.12 --scope user --silent --accept-package-agreements --accept-source-agreements --disable-interactivity
    $python = FindPython
    if (!$python) { throw 'Python installation failed.' }
}
$worker = Join-Path $skills 'codex-antigravity-bridge\Start-Desktop-Bridge.ps1'
$probe = "import sys;sys.path.insert(0,sys.argv[1]);from run import fresh_request,DEFAULT_QUEUE;s=fresh_request(DEFAULT_QUEUE,'status',float(sys.argv[2]));sys.exit(0 if s.get('sendReady') else 2)"
$scripts = Join-Path $skills 'agy\scripts'
function IsReady($seconds) {
    $previousPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $output = & $python -B -c $probe $scripts $seconds 2>&1
        $code = $LASTEXITCODE
        if ($code -ne 0 -and $output) {
            $script:lastProbeError = ($output | ForEach-Object { "$_" }) -join [Environment]::NewLine
        }
        return ($code -eq 0)
    } finally {
        $ErrorActionPreference = $previousPreference
    }
}
function OpenCodex {
    $item = Get-StartApps | Where-Object { $_.AppID -like 'OpenAI.Codex*!App' } | Select-Object -First 1
    if ($item) { Start-Process explorer.exe -ArgumentList ("shell:AppsFolder\"+$item.AppID) }
}
function StopStaleWorkers {
    Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" -ErrorAction SilentlyContinue |
        Where-Object { $_.CommandLine -like '*Start-Desktop-Bridge.ps1*' } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
}
function Launch {
    # Windows PowerShell can turn redirected native stderr into a terminating error.
    try { if (IsReady 8) { OpenCodex; return } } catch {}
    StopStaleWorkers
    $app = @("$env:LOCALAPPDATA\Programs\Antigravity\Antigravity.exe","$env:ProgramFiles\Antigravity\Antigravity.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (!$app) { throw 'Antigravity Desktop installation could not be located.' }
    function HasEndpoint {
        foreach ($name in 'Antigravity','Antigravity IDE') {
            try {
                $port = [int](Get-Content (Join-Path $env:APPDATA "$name\DevToolsActivePort") -TotalCount 1 -ErrorAction Stop)
                $v = Invoke-RestMethod "http://127.0.0.1:$port/json/version" -TimeoutSec 2
                if ($v.'Protocol-Version') { return $true }
            } catch {}
        }
        return $false
    }
    if (!(HasEndpoint)) {
        $windows = @(Get-Process Antigravity -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $app -and $_.MainWindowHandle })
        foreach ($window in $windows) { [void]$window.CloseMainWindow() }
        $until = (Get-Date).AddSeconds(5)
        while ((Get-Process Antigravity -ErrorAction SilentlyContinue | Where-Object Path -eq $app) -and (Get-Date) -lt $until) {
            if (HasEndpoint) { break }
            Start-Sleep -Milliseconds 500
        }
        if (!(HasEndpoint)) {
            $remaining = @(Get-Process Antigravity -ErrorAction SilentlyContinue | Where-Object Path -eq $app)
            foreach ($process in $remaining) {
                $current = Get-Process -Id $process.Id -ErrorAction SilentlyContinue
                if ($current -and $current.Path -eq $app -and $current.StartTime -eq $process.StartTime) {
                    Stop-Process -Id $current.Id -Force -ErrorAction SilentlyContinue
                }
            }
            $until = (Get-Date).AddSeconds(10)
            while ((Get-Process Antigravity -ErrorAction SilentlyContinue | Where-Object Path -eq $app) -and (Get-Date) -lt $until) { Start-Sleep -Milliseconds 500 }
        }
        if (!(HasEndpoint)) {
            Start-Process $app -ArgumentList '--remote-debugging-address=127.0.0.1','--remote-debugging-port=0'
        }
        $until = (Get-Date).AddSeconds(45)
        while (!(HasEndpoint) -and (Get-Date) -lt $until) { Start-Sleep -Milliseconds 500 }
        if (!(HasEndpoint)) { throw 'Antigravity did not open its local desktop connection.' }
    }
    $log = Join-Path $env:TEMP ('agy-worker-'+[guid]::NewGuid()+'.log')
    Start-Process powershell.exe -WindowStyle Hidden -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -File "'+$worker+'"') -RedirectStandardError $log
    if (!(IsReady 80)) {
        $detail = if (Test-Path -LiteralPath $log) { (Get-Content -LiteralPath $log -Raw).Trim() } else { '' }
        if (!$detail) { $detail = $script:lastProbeError }
        throw "Bridge is not ready. $detail"
    }
    OpenCodex
}
Launch
Write-Host 'AGY is ready.'
