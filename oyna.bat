@echo off
rem MATLAB DOOM baslatici. Parametresiz menuyu acar, "oyna E2M2" o haritayi baslatir.
set "CMD=doomwad"
if not "%~1"=="" set "CMD=doomwad('%~1')"
set "MATLAB_EXE="
for /d %%D in ("%ProgramFiles%\MATLAB\R*") do if exist "%%D\bin\matlab.exe" set "MATLAB_EXE=%%D\bin\matlab.exe"
for %%M in (matlab.exe) do if not "%%~$PATH:M"=="" set "MATLAB_EXE=%%~$PATH:M"
if not defined MATLAB_EXE echo MATLAB bulunamadi. MATLAB'in bin klasorunu PATH'e ekleyin. / MATLAB not found: add its bin folder to PATH.
if not defined MATLAB_EXE pause
if not defined MATLAB_EXE exit /b 1
"%MATLAB_EXE%" -sd "%~dp0port" -r "%CMD%"
