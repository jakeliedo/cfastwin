@ECHO OFF

rem // logFilePath with trailing backslash
Set logFilePath=D:\StartupLogs\

rem // only log file name without path and without extension
Set logFileName=StartupLog

rem // log file extension with preceding dot
Set logExt=.txt

rem // number of backup logs to hold on disk
Set NrLogRotates=100

rem *******************************************************
rem
rem					Do not change anything below this line
rem
rem *******************************************************

if exist %logFilePath%%logFileName%%NrLogRotates%%logExt% del %logFilePath%%logFileName%%NrLogRotates%%logExt%

set i=%NrLogRotates%

:STARTLOOP
set /a currFile=%i%-1
if exist %logFilePath%%logFileName%%currFile%%logExt% ren %logFilePath%%logFileName%%currFile%%logExt% %logFileName%%i%%logExt%
set i=%currFile%

if %i% GTR 1 goto STARTLOOP

if exist %logFilePath%%logFileName%%logExt% ren %logFilePath%%logFileName%%logExt% %logFileName%1%logExt%

@ECHO ON
EXIT
