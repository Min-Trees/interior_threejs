# ==============================================================================
#  PHU QUÝ - STOP SYSTEM
#  Tat backend (:8080), frontend (:5173) va xoa file log tam
#
#  Cach dung:
#    powershell -ExecutionPolicy Bypass -File stop-system.ps1
# ==============================================================================

$ErrorActionPreference = "Continue"

$ROOT_DIR = $PSScriptRoot
if (-not $ROOT_DIR) { $ROOT_DIR = (Get-Location).Path }
$LOG_DIR = Join-Path $ROOT_DIR "logs"

function Stop-Port {
    param([int]$Port, [string]$Label)
    $conns = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
    if (-not $conns) {
        Write-Host "  [i] $Label (:$Port) - khong co process" -ForegroundColor Gray
        return
    }
    foreach ($c in $conns) {
        Write-Host "  [*] Dung $Label PID $($c.OwningProcess)..." -ForegroundColor Yellow
        Stop-Process -Id $c.OwningProcess -Force -ErrorAction SilentlyContinue
    }
    Start-Sleep -Seconds 1
    Write-Host "  [+] $Label da dung." -ForegroundColor Green
}

Write-Host ""
Write-Host "=== DUNG PHU QUY SYSTEM ===" -ForegroundColor Cyan
Stop-Port -Port 8080 -Label "Backend"
Stop-Port -Port 5173 -Label "Frontend"

if (Test-Path $LOG_DIR) {
    Get-ChildItem $LOG_DIR -Filter "_*_runner.*" -ErrorAction SilentlyContinue |
        Remove-Item -Force -ErrorAction SilentlyContinue
}

Write-Host ""
Write-Host "  [+] Da dung toan bo dich vu." -ForegroundColor Green
Write-Host ""
