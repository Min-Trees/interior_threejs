@echo off
REM ============================================================================
REM  PHU QUY LUXURY FURNITURE - DOUBLE-CLICK LAUNCHER
REM  Click file nay -> Database + Backend (8080) + Frontend (5173) + trinh duyet
REM ============================================================================
setlocal
cd /d "%~dp0"

title Phu Quy - Database + Backend + Frontend

echo.
echo ==============================================================
echo    PHU QUY - LUXURY FURNITURE E-COMMERCE + AI RAG
echo    Database . Backend :8080 . Frontend :5173
echo ==============================================================
echo.

REM --- Chay launcher chinh ---
powershell -ExecutionPolicy Bypass -NoProfile -File "%~dp0start-system.ps1" %*

set EXITCODE=%ERRORLEVEL%

echo.
if "%EXITCODE%"=="0" (
    echo [+] He thong dang chay. Cua so backend/frontend o trang thai Minimized.
    echo     Mo trinh duyet tai http://localhost:5173
) else (
    echo [!] Script gap loi (exit code %EXITCODE%). Xem logs\backend.log va logs\frontend.log de chan do.
)
echo.

pause

endlocal
