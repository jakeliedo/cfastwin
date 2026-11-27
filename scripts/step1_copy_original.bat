@echo off
echo ============================================
echo  STEP 1 - Copy files from ORIGINAL card
echo ============================================
echo.
echo Plugged in the ORIGINAL (working) CFast card.
echo.

REM Phat hien tu dong drive letter cua the CFast
set ORIGINAL=
for %%d in (E F G H I J K L M N O P Q R S T U V W X Y Z) do (
    if exist "%%d:\Windows\System32\config\SAM" (
        if not "%%d:"=="I:" (
            set ORIGINAL=%%d:
        )
    )
)

if "%ORIGINAL%"=="" (
    echo ERROR: Cannot find original CFast card.
    echo Make sure the ORIGINAL card is plugged in and NOT the modified one.
    pause & exit /b 1
)

echo Found original card at: %ORIGINAL%
echo.

set TMP_DIR=C:\Users\ADMIN\AppData\Local\Temp\cfast_backup
mkdir "%TMP_DIR%\config"  2>nul
mkdir "%TMP_DIR%\drivers" 2>nul

echo Copying SAM + SECURITY ...
takeown /F "%ORIGINAL%\Windows\System32\config\SAM"      /A >nul 2>&1
takeown /F "%ORIGINAL%\Windows\System32\config\SECURITY" /A >nul 2>&1
icacls "%ORIGINAL%\Windows\System32\config\SAM"      /grant "Administrators:F" /Q >nul 2>&1
icacls "%ORIGINAL%\Windows\System32\config\SECURITY" /grant "Administrators:F" /Q >nul 2>&1
copy /Y "%ORIGINAL%\Windows\System32\config\SAM"      "%TMP_DIR%\config\SAM"
copy /Y "%ORIGINAL%\Windows\System32\config\SECURITY"  "%TMP_DIR%\config\SECURITY"

echo Copying drivers ...
xcopy /Y /I /H "%ORIGINAL%\Windows\System32\drivers\*" "%TMP_DIR%\drivers\"

echo.
echo ============================================
echo  DONE. Files saved to:
echo  %TMP_DIR%
echo.
echo  NOW: Remove this card, insert MODIFIED card
echo  then run: step2_restore_modified.bat
echo ============================================
pause
