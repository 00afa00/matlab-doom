@echo off
rem Doom, C kaynagindan cevrilen birebir port. Parametreler Doom'unkidir, orn. oyna_orijinal -warp 1 3
set "MATLAB_EXE="
for /d %%D in ("%ProgramFiles%\MATLAB\R*") do if exist "%%D\bin\matlab.exe" set "MATLAB_EXE=%%D\bin\matlab.exe"
for %%M in (matlab.exe) do if not "%%~$PATH:M"=="" set "MATLAB_EXE=%%~$PATH:M"
if not defined MATLAB_EXE echo MATLAB bulunamadi. MATLAB'in bin klasorunu PATH'e ekleyin. / MATLAB not found: add its bin folder to PATH.
if not defined MATLAB_EXE pause
if not defined MATLAB_EXE exit /b 1
"%MATLAB_EXE%" -sd "%~dp0vanilla" -r "doom_commandline('%*')"
