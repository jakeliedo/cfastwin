@REM CFast Win7e - MPC-HC Video Background Build
@REM Modified from OPSA original for Dragon-Tiger Baccarat display

IF [%USERNAME%] == [admin2] GOTO ADMIN
IF [%USERNAME%] == [setup] GOTO SETTINGS

IF [%1]==[MINIMIZED] GOTO MINIMIZED
start /min "CMD window" %0 MINIMIZED
GOTO EOF
:MINIMIZED
timeout /t 2 /NOBREAK
start /min /wait c:\startup\logrotate.cmd
start /min cscript c:\startup\Starter.vbs
:EOF
EXIT

:ADMIN
start explorer.exe
start taskmgr.exe
EXIT

:SETTINGS
C:
cd C:\Programs
start C:\Programs\G4Settings.exe
EXIT
