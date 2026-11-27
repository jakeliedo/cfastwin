@echo off
echo ============================================
echo  STEP 2 - Restore modified card (I:)
echo ============================================
echo.

set TMP_DIR=C:\Users\ADMIN\AppData\Local\Temp\cfast_backup

if not exist "%TMP_DIR%\config\SAM" (
    echo ERROR: Backup not found. Run step1_copy_original.bat first!
    pause & exit /b 1
)

if not exist "I:\Windows" (
    echo ERROR: Modified card not found at I:
    echo Make sure the MODIFIED CFast card is plugged in.
    pause & exit /b 1
)

REM === 1. Revert autologon ve user program ===
echo [1/3] Reverting autologon to user: program ...
reg load HKLM\FIXSW "I:\Windows\System32\config\SOFTWARE"
if errorlevel 1 (
    echo ERROR: Cannot load SOFTWARE hive. Run as Administrator!
    pause & exit /b 1
)
reg add "HKLM\FIXSW\Microsoft\Windows NT\CurrentVersion\Winlogon" /v DefaultUserName   /d "program" /f
reg add "HKLM\FIXSW\Microsoft\Windows NT\CurrentVersion\Winlogon" /v DefaultDomainName /d "GCG5"    /f
reg add "HKLM\FIXSW\Microsoft\Windows NT\CurrentVersion\Winlogon" /v DefaultPassword   /d ""        /f
reg add "HKLM\FIXSW\Microsoft\Windows NT\CurrentVersion\Winlogon" /v AutoAdminLogon    /d "1"       /f
reg unload HKLM\FIXSW
echo    Done.
echo.

REM === 2. Restore SAM + SECURITY goc ===
echo [2/3] Restoring original SAM from backup ...
takeown /F "I:\Windows\System32\config\SAM"      /A >nul 2>&1
takeown /F "I:\Windows\System32\config\SECURITY" /A >nul 2>&1
icacls "I:\Windows\System32\config\SAM"      /grant "Administrators:F" /Q >nul 2>&1
icacls "I:\Windows\System32\config\SECURITY" /grant "Administrators:F" /Q >nul 2>&1
copy /Y "%TMP_DIR%\config\SAM"      "I:\Windows\System32\config\SAM"
copy /Y "%TMP_DIR%\config\SECURITY"  "I:\Windows\System32\config\SECURITY"
echo    Done.
echo.

REM === 3. Copy drivers ===
echo [3/3] Restoring drivers ...
takeown /F "I:\Windows\System32\drivers" /A /R /D Y >nul 2>&1
icacls "I:\Windows\System32\drivers" /grant "Administrators:(OI)(CI)F" /T /Q >nul 2>&1
xcopy /Y /I /H "%TMP_DIR%\drivers\*" "I:\Windows\System32\drivers\"
echo    Done.
echo.

echo ============================================
echo  ALL DONE. Safely remove card I: and boot!
echo ============================================
pause
