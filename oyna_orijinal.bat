@echo off
rem Doom, C kaynagindan cevrilen birebir port. Parametreler Doom'unkidir, orn. oyna_orijinal -warp 1 3
"C:\Program Files\MATLAB\R2026b\bin\matlab.exe" -sd "%~dp0vanilla" -r "doom_commandline('%*')"
