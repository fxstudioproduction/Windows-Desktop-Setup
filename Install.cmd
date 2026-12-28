@echo off
choice /C SN /M "Includere NekoDrop (driver di rete sperimentale, richiede admin)"
if errorlevel 2 goto standard
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install.ps1" -Apply -IncludeNekoDrop
goto end
:standard
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install.ps1" -Apply
:end
pause
