@echo off
echo ============================================
echo  Fix Boot Loop - CFast I: from original J:
echo ============================================
echo.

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

REM === 2. Restore SAM goc tu J: (fix LSASS / password corruption) ===
echo [2/3] Restoring original SAM from J: ...
if exist "J:\Windows\System32\config\SAM" (
    takeown /F "I:\Windows\System32\config\SAM" /A >nul 2>&1
    icacls "I:\Windows\System32\config\SAM" /grant "Administrators:F" /Q >nul 2>&1
    copy /Y "J:\Windows\System32\config\SAM"      "I:\Windows\System32\config\SAM"
    copy /Y "J:\Windows\System32\config\SECURITY"  "I:\Windows\System32\config\SECURITY"
    echo    Done.
) else (
    echo    WARNING: J:\Windows\System32\config\SAM not found - skipping
)
echo.

REM === 3. Copy drivers con thieu tu J: sang I: ===
echo [3/3] Copying missing drivers from J: to I: ...
takeown /F "I:\Windows\System32\drivers" /A /R /D Y >nul 2>&1
icacls "I:\Windows\System32\drivers" /grant "Administrators:(OI)(CI)F" /T /Q >nul 2>&1
xcopy /Y /I /H "J:\Windows\System32\drivers\*" "I:\Windows\System32\drivers\"
echo    Done.
echo.

echo ============================================
echo  FINISHED. Safely remove CFast I: and boot.
echo ============================================
pause
