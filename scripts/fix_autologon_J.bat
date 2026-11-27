@echo off
echo === Fix autologon on J: (modified card) ===

reg load HKLM\FIXSW "J:\Windows\System32\config\SOFTWARE"
if errorlevel 1 (
    echo ERROR: Cannot load hive. Run as Administrator!
    pause & exit /b 1
)

reg add "HKLM\FIXSW\Microsoft\Windows NT\CurrentVersion\Winlogon" /v DefaultUserName   /d "program" /f
reg add "HKLM\FIXSW\Microsoft\Windows NT\CurrentVersion\Winlogon" /v DefaultDomainName /d "GCG5"    /f
reg add "HKLM\FIXSW\Microsoft\Windows NT\CurrentVersion\Winlogon" /v DefaultPassword   /d ""        /f
reg add "HKLM\FIXSW\Microsoft\Windows NT\CurrentVersion\Winlogon" /v AutoAdminLogon    /d "1"       /f

reg query "HKLM\FIXSW\Microsoft\Windows NT\CurrentVersion\Winlogon" /v DefaultUserName

reg unload HKLM\FIXSW

echo.
echo DONE - SAM da restore, autologon -> program
echo Rut the ra va boot thu!
pause
