# ==============================================================================
#  PHÚ QUÝ - DATABASE BOOTSTRAP (PostgreSQL)
#  Tao database + schema + seed du lieu san pham da da dang hoa
#
#  Cach dung:
#    powershell -ExecutionPolicy Bypass -File db-setup.ps1
#    powershell -ExecutionPolicy Bypass -File db-setup.ps1 -Reset
# ==============================================================================

param(
    [switch]$Reset,
    [switch]$SkipSeed
)

$ErrorActionPreference = "Continue"

$RootPath = $PSScriptRoot
if (-not $RootPath) { $RootPath = (Get-Location).Path }

$EnvPath = Join-Path $RootPath ".env"

# ------------------------------------------------------------------------------
# 1. DOC .env
# ------------------------------------------------------------------------------
function Read-DotEnv {
    $map = @{}
    if (-not (Test-Path $EnvPath)) { return $map }
    foreach ($line in Get-Content $EnvPath -ErrorAction SilentlyContinue) {
        $t = $line.Trim()
        if (-not $t -or $t.StartsWith("#") -or -not $t.Contains("=")) { continue }
        $k, $v = $t.Split("=", 2)
        $map[$k.Trim()] = $v.Trim().Trim('"').Trim("'")
    }
    return $map
}

$envVars = Read-DotEnv

$DbHost = if ($envVars["DB_HOST"]) { $envVars["DB_HOST"] } else { "localhost" }
$DbPort = if ($envVars["DB_PORT"]) { $envVars["DB_PORT"] } else { "5432" }
$DbUser = if ($envVars["DB_USER"]) { $envVars["DB_USER"] } else { "postgres" }
$DbPass = if ($envVars["DB_PASSWORD"]) { $envVars["DB_PASSWORD"] } else { "postgres" }
$DbName = if ($envVars["DB_NAME"]) { $envVars["DB_NAME"] } else { "phuquy_db" }

Write-Host ""
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "   PHU QUY - DATABASE SETUP" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "  Target : $DbUser@$DbHost`:$DbPort/$DbName" -ForegroundColor Gray

# ------------------------------------------------------------------------------
# 2. TIM PSQL
# ------------------------------------------------------------------------------
function Find-Psql {
    $candidates = @(
        "psql.exe",
        "C:\Program Files\PostgreSQL\17\bin\psql.exe",
        "C:\Program Files\PostgreSQL\16\bin\psql.exe",
        "C:\Program Files\PostgreSQL\15\bin\psql.exe",
        "C:\Program Files\PostgreSQL\14\bin\psql.exe"
    )
    foreach ($c in $candidates) {
        $found = Get-Command $c -ErrorAction SilentlyContinue
        if ($found) { return $found.Source }
    }
    # Tim trong %ProgramFiles%\PostgreSQL\*\bin\psql.exe
    $glob = Get-ChildItem "C:\Program Files\PostgreSQL\*\bin\psql.exe" -ErrorAction SilentlyContinue |
            Sort-Object FullName -Descending | Select-Object -First 1
    if ($glob) { return $glob.FullName }
    return $null
}

$psql = Find-Psql
if (-not $psql) {
    Write-Host "[X] Khong tim thay psql.exe. Hay cai PostgreSQL 15+ hoac them vao PATH." -ForegroundColor Red
    exit 1
}
Write-Host "  psql   : $psql" -ForegroundColor Gray

# ------------------------------------------------------------------------------
# 3. BAT DAU POSTGRES LOCAL NEU CHUA
# ------------------------------------------------------------------------------
if ($DbHost -eq "localhost" -or $DbHost -eq "127.0.0.1") {
    $svc = Get-Service -Name "postgres*" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($svc) {
        if ($svc.Status -ne "Running") {
            Write-Host "[*] Dang khoi dong service PostgreSQL..." -ForegroundColor Yellow
            Start-Service -Name $svc.Name -ErrorAction SilentlyContinue
            Start-Sleep -Seconds 3
        }
        $running = (Get-Service -Name $svc.Name -ErrorAction SilentlyContinue).Status
        if ($running -eq "Running") {
            Write-Host "[+] PostgreSQL service: $($svc.Name) [Running]" -ForegroundColor Green
        }
    }
}

$env:PGPASSWORD = $DbPass

# ------------------------------------------------------------------------------
# 4. TAO DATABASE NEU CHUA TON TAI
# ------------------------------------------------------------------------------
function Invoke-Psql {
    param([string]$Sql, [string]$Db = "postgres")
    $out = & $psql -h $DbHost -p $DbPort -U $DbUser -d $Db -t -A -c $Sql 2>&1
    return ($out | Out-String).Trim()
}

$exists = Invoke-Psql -Sql "SELECT 1 FROM pg_database WHERE datname = '$DbName'" -Db "postgres"

if ($Reset -and $exists -eq "1") {
    Write-Host "[*] Reset: dang drop database '$DbName'..." -ForegroundColor Yellow
    # Terminate moi connection dang mo
    Invoke-Psql -Sql "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '$DbName' AND pid <> pg_backend_pid()" -Db "postgres" | Out-Null
    Invoke-Psql -Sql "DROP DATABASE IF EXISTS \"$DbName\"" -Db "postgres" | Out-Null
    $exists = ""
    Write-Host "[+] Database da duoc drop va tao lai." -ForegroundColor Green
}

if ($exists -ne "1") {
    Write-Host "[*] Tao database '$DbName'..." -ForegroundColor Yellow
    Invoke-Psql -Sql "CREATE DATABASE \"$DbName\"" -Db "postgres" | Out-Null
    Write-Host "[+] Database '$DbName' da tao thanh cong." -ForegroundColor Green
} else {
    Write-Host "[+] Database '$DbName' da ton tai (giu nguyen du lieu)." -ForegroundColor Green
}

# ------------------------------------------------------------------------------
# 5. SCHEMA + SEED
# ------------------------------------------------------------------------------
$SchemaFile = Join-Path $RootPath "backend\src\main\resources\schema.sql"
$SeedFile   = Join-Path $RootPath "backend\src\main\resources\seed\seed_products_diverse.sql"

if (Test-Path $SchemaFile) {
    Write-Host "[*] Nap schema.sql..." -ForegroundColor Yellow
    & $psql -h $DbHost -p $DbPort -U $DbUser -d $DbName -q -v ON_ERROR_STOP=0 -f $SchemaFile 2>&1 |
        Where-Object { $_ -match "ERROR" } | ForEach-Object { Write-Host "  [!] $_" -ForegroundColor Red }
    Write-Host "[+] Schema da duoc nap." -ForegroundColor Green
} else {
    Write-Host "[!] Khong tim thay schema.sql (backend se tu tao bang qua Hibernate)." -ForegroundColor Yellow
}

if (-not $SkipSeed -and (Test-Path $SeedFile)) {
    Write-Host "[*] Nap seed du lieu da da dang hoa..." -ForegroundColor Yellow
    & $psql -h $DbHost -p $DbPort -U $DbUser -d $DbName -q -v ON_ERROR_STOP=0 -f $SeedFile 2>&1 |
        Where-Object { $_ -match "ERROR" } | ForEach-Object { Write-Host "  [!] $_" -ForegroundColor Red }
    Write-Host "[+] Seed da nap xong (idempotent - chay lai khong trung du lieu)." -ForegroundColor Green
}

# ------------------------------------------------------------------------------
# 6. BAO CAO
# ------------------------------------------------------------------------------
Write-Host ""
Write-Host "  --- Thong ke du lieu ---" -ForegroundColor Cyan
foreach ($q in @(
    @{ L = "Danh muc";       Q = "SELECT COUNT(*) FROM categories" },
    @{ L = "San pham";       Q = "SELECT COUNT(*) FROM products WHERE is_active = TRUE" },
    @{ L = "Bien the SKU";   Q = "SELECT COUNT(*) FROM product_variants" },
    @{ L = "Nhom option";    Q = "SELECT COUNT(*) FROM product_options" },
    @{ L = "Gia tri option"; Q = "SELECT COUNT(*) FROM product_option_values" },
    @{ L = "Thong so ky thuat"; Q = "SELECT COUNT(*) FROM product_specifications" }
)) {
    $c = Invoke-Psql -Sql $q.Q -Db $DbName
    Write-Host ("  {0,-22}: {1}" -f $q.L, $c) -ForegroundColor White
}

Write-Host ""
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "  DATABASE SAN SANG!" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""
