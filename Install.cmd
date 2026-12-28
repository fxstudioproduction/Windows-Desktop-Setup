@echo off
choice /C SN /M "Includere NekoDrop (driver di rete sperimentale, richiede admin)"
if errorlevel 2 goto standard
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install.ps1" -Apply -IncludeNekoDrop
goto end
:standard
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install.ps1" -Apply
:end
if errorlevel 1 goto failed
choice /C SN /M "Aprire il menu degli strumenti Windows opzionali"
if errorlevel 2 goto done
call "%~dp0System-Tools.cmd"
goto done
:failed
echo Installazione interrotta. Controlla il messaggio di errore.
:done
pause
