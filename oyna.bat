@echo off
rem MATLAB DOOM baslatici. Istege bagli parametre: harita adi, orn. oyna E2M2
set "MAP=%~1"
if "%MAP%"=="" set "MAP=E1M1"
"C:\Program Files\MATLAB\R2026b\bin\matlab.exe" -sd "%~dp0port" -r "doomwad('%MAP%')"
