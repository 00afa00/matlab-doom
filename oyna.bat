@echo off
rem MATLAB DOOM baslatici. Parametresiz menuyu acar, "oyna E2M2" o haritayi baslatir.
set "CMD=doomwad"
if not "%~1"=="" set "CMD=doomwad('%~1')"
"C:\Program Files\MATLAB\R2026b\bin\matlab.exe" -sd "%~dp0port" -r "%CMD%"
