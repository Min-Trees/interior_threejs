# ==============================================================================
#  PHU QUY - RUN FAST (Khoi dong nhanh Backend :8080 + Frontend :5173)
#  Mac dinh: khong khoi dong lai DB, khong cai lai dependencies, co mo trinh duyet.
#  Cach dung:
#    powershell -ExecutionPolicy Bypass -File run-fast.ps1
#    powershell -ExecutionPolicy Bypass -File run-fast.ps1 -NoBrowser
#    powershell -ExecutionPolicy Bypass -File run-fast.ps1 -WithDb
# ==============================================================================
param(
    [switch]$WithDb,
    [switch]$NoBrowser,
    [int]$BackendPort = 8080,
    [int]$FrontendPort = 5173
)

$ErrorActionPreference = 'Stop'
$ROOT = $PSScriptRoot
if (-not $ROOT) { $ROOT = (Get-Location).Path }
$BACKEND = Join-Path $ROOT 'backend'
$FRONTEND = Join-Path $ROOT 'frontend'
$LOG_DIR = Join-Path $ROOT 'logs'
if (-not (Test-Path $LOG_DIR)) { New-Item -ItemType Directory -Path $LOG_DIR -Force | Out-Null }

function Stop-Port($port) {
    try {
        $conns = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue
        foreach ($c in $conns) {
            $proc = Get-Process -Id $c.OwningProcess -ErrorAction SilentlyContinue
            if ($proc) {
                Write-Host "  [x] Dung $($proc.ProcessName) (PID $($proc.Id)) tren port $port" -ForegroundColor DarkGray
                Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
            }
        }
    } catch {}
}

function Wait-Port($port, $timeoutSec, $label) {
    for ($i = 0; $i -lt $timeoutSec; $i++) {
        if (Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue) {
            return $true
        }
        Start-Sleep -Seconds 1
    }
    Write-Host "  [!] $label khong len trong $timeoutSec giay. Xem logs\\$label.log" -ForegroundColor Red
    return $false
}

Write-Host "`n=== PHU QUY : RUN FAST ===" -ForegroundColor Cyan

# 1. Don cac tien trinh cu (ke ca port audit 8082/5174)
foreach ($p in @($BackendPort, $FrontendPort, 8082, 5174)) { Stop-Port $p }

# 2. Nap .env vao bien moi truong cua script nay
$envMap = @{}
$envFile = Join-Path $ROOT '.env'
if (Test-Path $envFile) {
    foreach ($line in Get-Content $envFile -ErrorAction SilentlyContinue) {
        $t = $line.Trim()
        if ($t -and -not $t.StartsWith('#') -and $t.Contains('=')) {
            $k, $v = $t.Split('=', 2)
            $envMap[$k.Trim()] = $v.Trim()
        }
    }
    Write-Host "  [+] Da nap $($envMap.Count) bien tu .env" -ForegroundColor Green
}
foreach ($k in $envMap.Keys) { Set-Item -Path "env:$k" -Value $envMap[$k] -ErrorAction SilentlyContinue }
$env:SERVER_PORT = "$BackendPort"

# 3. Database (chi khi yeu cau)
if ($WithDb) {
    Write-Host "  [*] Khoi dong PostgreSQL..." -ForegroundColor Magenta
    $dbScript = Join-Path $ROOT 'db-setup.ps1'
    if (Test-Path $dbScript) { & powershell -ExecutionPolicy Bypass -File $dbScript | Out-Null }
}

# 4. Sinh runner .cmd (co .env de chay truc tiep khong phu thuoc process cha)
$envLines = foreach ($k in $envMap.Keys) { "set `"$k=$($envMap[$k])`"" }
$envCmd = $envLines -join "`r`n"

$backendLog = Join-Path $LOG_DIR 'backend.log'
$frontendLog = Join-Path $LOG_DIR 'frontend.log'
Remove-Item $backendLog, $frontendLog -Force -ErrorAction SilentlyContinue

$backendRunner = @"
@echo off
title PHU QUY BACKEND ($BackendPort)
cd /d "$BACKEND"
$envCmd
set "SERVER_PORT=$BackendPort"
call mvnw.cmd -q spring-boot:run >> "$backendLog" 2>&1
"@
$backendRunnerFile = Join-Path $LOG_DIR '_fast_backend.cmd'
[System.IO.File]::WriteAllText($backendRunnerFile, $backendRunner, [System.Text.Encoding]::Default)

$frontendRunner = @"
@echo off
title PHU QUY FRONTEND ($FrontendPort)
cd /d "$FRONTEND"
set "VITE_GOOGLE_CLIENT_ID=$($envMap['VITE_GOOGLE_CLIENT_ID'])"
call npm run dev -- --host --port $FrontendPort > "$frontendLog" 2>&1
"@
$frontendRunnerFile = Join-Path $LOG_DIR '_fast_frontend.cmd'
[System.IO.File]::WriteAllText($frontendRunnerFile, $frontendRunner, [System.Text.Encoding]::Default)

Write-Host "  [*] Khoi dong Backend :$BackendPort va Frontend :$FrontendPort ..." -ForegroundColor Yellow
Start-Process cmd.exe -ArgumentList '/c', "`"$backendRunnerFile`"" -WorkingDirectory $BACKEND -WindowStyle Minimized | Out-Null
Start-Process cmd.exe -ArgumentList '/c', "`"$frontendRunnerFile`"" -WorkingDirectory $FRONTEND -WindowStyle Minimized | Out-Null

$bOk = Wait-Port $BackendPort 90 'backend'
$fOk = Wait-Port $FrontendPort 60 'frontend'

Write-Host ""
if ($bOk -and $fOk) {
    Write-Host "  [OK] HE THONG SAN SANG!" -ForegroundColor Green
} else {
    Write-Host "  [!] Mot dich vu chua san sang - kiem tra logs\\backend.log / frontend.log" -ForegroundColor Yellow
}
Write-Host "  Web    : http://localhost:$FrontendPort" -ForegroundColor White
Write-Host "  API    : http://localhost:$BackendPort/api/v1" -ForegroundColor White
Write-Host "  Admin  : http://localhost:$FrontendPort/admin (admin@phuquy.com / admin123)" -ForegroundColor White
Write-Host "  Logs   : logs\\backend.log , logs\\frontend.log" -ForegroundColor DarkGray
Write-Host ""

if (-not $NoBrowser) {
    Start-Sleep -Seconds 1
    Start-Process "http://localhost:$FrontendPort"
}


