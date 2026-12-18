@echo off
setlocal
set "SCRIPT_DIR=%~dp0"
set "PYSCRIPT=%SCRIPT_DIR%AntiDPI_Tray.py"
set "EXE=%SCRIPT_DIR%AntiDPI_Tray.exe"

rem
where pythonw.exe >nul 2>&1
if %errorlevel%==0 (
    start "" pythonw.exe "%PYSCRIPT%"
    goto :eof
)

rem
if exist "%EXE%" (
    start "" "%EXE%"
    goto :eof
)

rem
echo.
echo Error: neither Python (pythonw.exe) nor AntiDPI_Tray.exe could be found.
echo Install Python 3.8+ or build AntiDPI_Tray.exe via build-exe.ps1.
echo.
pause
exit /b 1
