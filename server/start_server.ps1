# NetDisk Server starter - kills old process, starts fresh.
# Uses relative paths (no hardcoded absolute machine paths).
# Prereq: set env var QTDIR to your Qt bin dir, or edit the fallback below.
$ErrorActionPreference = "Stop"

Write-Host "=== NetDisk Server Starter ===" -ForegroundColor Cyan

# Kill old
$old = Get-Process -Name "NetDiskServer" -ErrorAction SilentlyContinue
if ($old) {
    $old | Stop-Process -Force
    Write-Host "[INFO] Killed old server process(es)" -ForegroundColor Yellow
    Start-Sleep -Seconds 2
}

# Qt bin dir: env var QTDIR, or fallback default
if (-not $env:QTDIR) { $env:QTDIR = "D:\Qt\5.15.2\mingw81_64" }
$env:Path = "$env:QTDIR\bin;$env:Path"

# Locate exe relative to this script (works regardless of repo location)
$exe = Join-Path $PSScriptRoot "build\Desktop_Qt_5_15_2_MinGW_64_bit-Debug\debug\NetDiskServer.exe"
if (-not (Test-Path $exe)) {
    Write-Host "[ERROR] Server exe not found. Build first in Qt Creator." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "[INFO] Starting server..." -ForegroundColor Green
$proc = Start-Process -FilePath $exe -PassThru
Start-Sleep -Seconds 3

if ($proc.HasExited) {
    Write-Host "[ERROR] Server crashed. Exit code: $($proc.ExitCode)" -ForegroundColor Red
    Write-Host "[HINT] Check MySQL is running and config.ini credentials are correct"
} else {
    Write-Host "[OK] Server running (PID: $($proc.Id)) on 127.0.0.1:8899" -ForegroundColor Green
}

Read-Host "Press Enter to exit"
