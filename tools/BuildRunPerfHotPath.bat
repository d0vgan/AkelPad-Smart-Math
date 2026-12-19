@echo off
rem Basic counterpart of cpp\BuildRunPerfHotPath_vc2022_x64.bat.
cd /d "%~dp0.."

set "FB_HOME=C:\tools\FreeBASIC"
if exist "%FB_HOME%\bin\win64" (
  set "PATH=%PATH%;%FB_HOME%;%FB_HOME%\bin\win64"
  set "FBC_ARCH=-arch x86_64"
) else (
  set "PATH=%PATH%;%FB_HOME%;%FB_HOME%\bin\win32"
  set "FBC_ARCH="
)

fbc %FBC_ARCH% -s console -strip -O 2 -Wc -O2 "tools\PerfHotPath_MathParser.bas" "MathParser.bas" -x "tools\PerfHotPath_MathParser.exe"
if errorlevel 1 exit /b 1

set ITERATIONS=%1
if "%ITERATIONS%"=="" set ITERATIONS=200000

set REPEATS=%2
if "%REPEATS%"=="" set REPEATS=3

set WARMUP=%3
if "%WARMUP%"=="" set WARMUP=1

set MODE=%4
if "%MODE%"=="" (
  echo Running Basic perf with %ITERATIONS% iterations, %REPEATS% repeats, %WARMUP% warmup runs...
  echo Modes: lambda-stress
  "tools\PerfHotPath_MathParser.exe" %ITERATIONS% %REPEATS% %WARMUP%
) else (
  echo Running Basic perf mode "%MODE%" with %ITERATIONS% iterations...
  "tools\PerfHotPath_MathParser.exe" %ITERATIONS% %REPEATS% %WARMUP% %MODE%
)
if errorlevel 1 exit /b 1
exit /b 0
