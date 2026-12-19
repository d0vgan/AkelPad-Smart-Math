@echo off
rem Basic counterpart of cpp\RunPerfBaseline_vc2022_x64.bat.
cd /d "%~dp0"

echo [1/2] Mixed-scalar Basic baseline: 300000 iterations x 5 repeats
call "%~dp0BuildRunPerfHotPath.bat" 300000 5
if errorlevel 1 exit /b 1

echo [2/2] Mixed-scalar Basic baseline: 1000000 iterations x 3 repeats
call "%~dp0BuildRunPerfHotPath.bat" 1000000 3
if errorlevel 1 exit /b 1

echo Basic perf baseline runs PASSED.
exit /b 0
