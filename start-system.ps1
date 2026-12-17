# ==============================================================================
#  PHÚ QUÝ LUXURY FURNITURE - ONE-CLICK SYSTEM LAUNCHER (Windows)
#
#  Click 1 lan -> Database + Backend (8080) + Frontend (5173) + trinh duyet
#
#  Cach dung:
#    - Double-click file nay (Windows PowerShell)
#    - powershell -ExecutionPolicy Bypass -File start-system.ps1
#
#  Tuy chon:
#    -SkipDb     : bo qua buoc khoi dong / nap database
#    -ResetDb    : xoa va tao lai database tu dau
#    -NoBrowser  : khong tu mo trinh duyet
#    -SkipInstall: khong chay npm install
# ==============================================================================

param(
    [switch]$SkipDb,
    [switch]$ResetDb,
    [switch]$NoBrowser,
    [switch]$SkipInstall
)

$ErrorActionPreference = "Continue"

$ROOT_DIR = $PSScriptRoot
if (-not $ROOT_DIR) { $ROOT_DIR = (Get-Location).Path }
$BACKEND_DIR  = Join-Path $ROOT_DIR "backend"
$FRONTEND_DIR = Join-Path $ROOT_DIR "frontend"
$LOG_DIR      = Join-Path $ROOT_DIR "logs"

# ------------------------------------------------------------------------------
#  TIEN ICH
# ------------------------------------------------------------------------------
function Write-Banner {
    Write-Host ""
    Write-Host "=============================================================" -ForegroundColor Cyan
    Write-Host "   PHU QUY - LUXURY FURNITURE E-COMMERCE + AI RAG" -ForegroundColor Cyan
    Write-Host "   Database . Backend :8080 . Frontend :5173" -ForegroundColor DarkCyan
    Write-Host "=============================================================" -ForegroundColor Cyan
    Write-Host ""
}

function Test-Port {
    param([int]$Port)
    try {
        return [bool](Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue)
    } catch {
        return $false
    }
}

function Stop-Port {
    param([int]$Port)
    $conns = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
    foreach ($c in $conns) {
        Write-Host "  [*] Dung process PID $($c.OwningProcess) tren cong $Port..." -ForegroundColor Yellow
        Stop-Process -Id $c.OwningProcess -Force -ErrorAction SilentlyContinue
    }
}

function Wait-Port {
    param([int]$Port, [int]$TimeoutSec = 90, [string]$Label = "")
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    while ($sw.Elapsed.TotalSeconds -lt $TimeoutSec) {
        if (Test-Port -Port $Port) {
            Write-Host ("  [+] {0} san sang sau {1:N1}s" -f $Label, $sw.Elapsed.TotalSeconds) -ForegroundColor Green
            return $true
        }
        Start-Sleep -Milliseconds 700
    }
    Write-Host ("  [!] {0} timeout sau {1}s" -f $Label, $TimeoutSec) -ForegroundColor Red
    return $false
}

Write-Banner

# ------------------------------------------------------------------------------
#  0. KIEM TRA .env
# ------------------------------------------------------------------------------
if (-not (Test-Path (Join-Path $ROOT_DIR ".env"))) {
    Write-Host "[!] Chua co file .env - dang tao..." -ForegroundColor Yellow
    $setup = Join-Path $ROOT_DIR "setup-env.ps1"
    if (Test-Path $setup) { & powershell -ExecutionPolicy Bypass -File $setup | Out-Null }
}
if (Test-Path (Join-Path $ROOT_DIR ".env")) {
    Write-Host "[+] .env: OK" -ForegroundColor Green
} else {
    Write-Host "[!] .env: thieu - backend se dung gia tri mac dinh (localhost)." -ForegroundColor Yellow
}

if (-not (Test-Path $LOG_DIR)) { New-Item -ItemType Directory -Path $LOG_DIR -Force | Out-Null }

# ------------------------------------------------------------------------------
#  1. DATABASE
# ------------------------------------------------------------------------------
if ($SkipDb) {
    Write-Host "[1/4] Database: BO QUA (theo yeu cau)" -ForegroundColor Magenta
} else {
    Write-Host "[1/4] Database: chuan bi PostgreSQL + nap schema/seed..." -ForegroundColor Magenta
    $dbScript = Join-Path $ROOT_DIR "db-setup.ps1"
    if (Test-Path $dbScript) {
        $dbArgs = @("-ExecutionPolicy", "Bypass", "-File", $dbScript)
        if ($ResetDb) { $dbArgs += "-Reset" }
        & powershell @dbArgs
    } else {
        Write-Host "  [!] Khong tim thay db-setup.ps1" -ForegroundColor Red
    }
}

# ------------------------------------------------------------------------------
#  2. BACKEND (Spring Boot :8080)
# ------------------------------------------------------------------------------
Write-Host "[2/4] Backend: Spring Boot :8080" -ForegroundColor Magenta
if (Test-Port -Port 8080) {
    Write-Host "  [+] Cong 8080 da co process dang chay - giu nguyen." -ForegroundColor Green
} else {
    $backendLog = Join-Path $LOG_DIR "backend.log"
    Write-Host "  [*] Dang khoi dong backend (log: logs\backend.log)..." -ForegroundColor Yellow

    # Nap bien moi tu .env vao process moi (hai dinh dang: cho .cmd va cho .ps1)
    $envFile = Join-Path $ROOT_DIR ".env"
    $envLines = @()
    $envLinesPS = @()
    if (Test-Path $envFile) {
        foreach ($line in Get-Content $envFile -ErrorAction SilentlyContinue) {
            $t = $line.Trim()
            if ($t -and -not $t.StartsWith("#") -and $t.Contains("=")) {
                $k, $v = $t.Split("=", 2)
                $envLines += "set `"$($k.Trim())=$($v.Trim())`""
                $envLinesPS += "`$env:$($k.Trim())='$($v.Trim())'"
            }
        }
    }

    # Runner: nap bien .env roi chay Maven. Log duoc ghi truc tiep bang redirect trong .cmd
    # Luu y: trong file .cmd, dong bat dau bang "---" se bi cmd.exe parse sai.
    #       Do duoc bo dau gach, chi ghi "PHU QUY BACKEND (8080)".
    $runner = @"
@echo off
title PHU QUY BACKEND (8080)
cd /d "$BACKEND_DIR"
$($envLines -join "`r`n")
echo Groq model: %GROQ_CONTENT_MODEL% > "$backendLog"
echo PHU QUY BACKEND (8080) >> "$backendLog"
echo. >> "$backendLog"
call mvnw.cmd spring-boot:run >> "$backendLog" 2>&1
"@
    $runnerFile = Join-Path $LOG_DIR "_backend_runner.cmd"
    [System.IO.File]::WriteAllText($runnerFile, $runner, [System.Text.Encoding]::Default)
    # Xoa log CU truoc khi chay (khong xoa sau, se lam mat log vua ghi)
    if (Test-Path $backendLog) { Remove-Item $backendLog -Force -ErrorAction SilentlyContinue }

    # Bat cua so backend (hien thi cho nguoi dung). Redirect nam trong file .cmd
    # de tranh loi quoting cua Start-Process voi dau '>'
    Start-Process cmd.exe -ArgumentList "/c", "`"$runnerFile`"" `
        -WorkingDirectory $BACKEND_DIR -WindowStyle Minimized | Out-Null

    if (Wait-Port -Port 8080 -TimeoutSec 120 -Label "Backend") {
        Write-Host "  [+] Backend: http://localhost:8080/api/v1" -ForegroundColor Green
    } else {
        Write-Host "  [!] Backend chua len qua cmd.exe - thu lai bang PowerShell runner..." -ForegroundColor Yellow
        # Fallback: chay truc tiep bang PowerShell voi RedirectStandardOutput
        $psRunner = @"
`$ErrorActionPreference='Continue'
Set-Location '$BACKEND_DIR'
$($envLinesPS -join "`r`n")
Write-Host '--- PHU QUY BACKEND (8080) ---' -ForegroundColor Cyan
& .\mvnw.cmd spring-boot:run
"@
        $psRunnerFile = Join-Path $LOG_DIR "_backend_runner.ps1"
        $backendErrLog = Join-Path $LOG_DIR "backend-error.log"
        [System.IO.File]::WriteAllText($psRunnerFile, $psRunner, [System.Text.Encoding]::UTF8)
        Start-Process powershell -ArgumentList "-NoExit", "-ExecutionPolicy", "Bypass", "-File", "`"$psRunnerFile`"" `
            -WorkingDirectory $BACKEND_DIR -WindowStyle Minimized `
            -RedirectStandardOutput $backendLog -RedirectStandardError $backendErrLog | Out-Null

        if (Wait-Port -Port 8080 -TimeoutSec 120 -Label "Backend (fallback)") {
            Write-Host "  [+] Backend: http://localhost:8080/api/v1" -ForegroundColor Green
        } else {
            Write-Host "  [!] Backend van khong len. Xem logs\backend.log" -ForegroundColor Red
            Get-Content $backendLog -Tail 25 -ErrorAction SilentlyContinue | ForEach-Object { Write-Host "      $_" -ForegroundColor DarkGray }
        }
    }
}

# ------------------------------------------------------------------------------
#  3. FRONTEND (Vite :5173)
# ------------------------------------------------------------------------------
Write-Host "[3/4] Frontend: Vite + React :5173" -ForegroundColor Magenta
if (Test-Port -Port 5173) {
    Write-Host "  [+] Cong 5173 da co process dang chay - giu nguyen." -ForegroundColor Green
} else {
    if (-not $SkipInstall) {
        if (-not (Test-Path (Join-Path $FRONTEND_DIR "node_modules"))) {
            Write-Host "  [*] Cai dat dependencies frontend (npm install)..." -ForegroundColor Yellow
            Push-Location $FRONTEND_DIR
            npm install --no-audit --no-fund 2>&1 | Select-Object -Last 3 | ForEach-Object { Write-Host "      $_" -ForegroundColor DarkGray }
            Pop-Location
        }
    }

    $frontendLog = Join-Path $LOG_DIR "frontend.log"
    Write-Host "  [*] Dang khoi dong frontend (log: logs\frontend.log)..." -ForegroundColor Yellow
    $frontRunner = @"
@echo off
title PHU QUY FRONTEND (5173)
cd /d "$FRONTEND_DIR"
echo PHU QUY FRONTEND (5173)
echo.
call npm run dev -- --host > "$frontendLog" 2>&1
"@
    $frontRunnerFile = Join-Path $LOG_DIR "_frontend_runner.cmd"
    [System.IO.File]::WriteAllText($frontRunnerFile, $frontRunner, [System.Text.Encoding]::Default)
    if (Test-Path $frontendLog) { Remove-Item $frontendLog -Force -ErrorAction SilentlyContinue }

    Start-Process cmd.exe -ArgumentList "/c", "`"$frontRunnerFile`"" `
        -WorkingDirectory $FRONTEND_DIR -WindowStyle Minimized | Out-Null

    if (Wait-Port -Port 5173 -TimeoutSec 90 -Label "Frontend") {
        Write-Host "  [+] Frontend: http://localhost:5173" -ForegroundColor Green
    } else {
        Write-Host "  [!] Frontend khong len. Xem logs\frontend.log" -ForegroundColor Red
    }
}

# ------------------------------------------------------------------------------
#  4. KIEM TRA & MO TRINH DUYET
# ------------------------------------------------------------------------------
Write-Host "[4/4] Kiem tra dich vu..." -ForegroundColor Magenta
$backendOk = Test-Port -Port 8080
$frontendOk = Test-Port -Port 5173

if ($backendOk) {
    try {
        $r = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/products?size=1" -TimeoutSec 10
        Write-Host "  [+] API phan hoi OK (san pham: $($r.data.content.Count) mau)" -ForegroundColor Green
    } catch {
        Write-Host "  [!] API chua phan hoi: $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "=============================================================" -ForegroundColor Cyan
if ($backendOk -and $frontendOk) {
    Write-Host "   HE THONG DA KHOI DONG THANH CONG!" -ForegroundColor Green
} else {
    Write-Host "   HE THONG DA KHOI DONG (mot phan chua san sang)" -ForegroundColor Yellow
}
Write-Host "=============================================================" -ForegroundColor Cyan
Write-Host "   Frontend Web  : http://localhost:5173" -ForegroundColor White
Write-Host "   Backend API   : http://localhost:8080/api/v1" -ForegroundColor White
Write-Host "   Admin         : http://localhost:5173/admin  (admin@phuquy.com / admin123)" -ForegroundColor White
Write-Host "   Logs          : logs\backend.log , logs\frontend.log" -ForegroundColor DarkGray
Write-Host ""
Write-Host "   Dung ban phim Ctrl+C de dong, hoac chay stop-system.ps1" -ForegroundColor DarkGray
Write-Host "=============================================================" -ForegroundColor Cyan
Write-Host ""

if (-not $NoBrowser) {
    Start-Sleep -Seconds 2
    Start-Process "http://localhost:5173"
}
