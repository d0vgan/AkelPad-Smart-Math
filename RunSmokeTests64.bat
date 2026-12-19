@echo off
setlocal

rem SmartMath parser smoke tests runner (always 64-bit)
rem Usage:
rem   1) Double-click RunSmokeTests64.bat
rem   2) Or run from terminal in project root: RunSmokeTests64.bat

set "FB_HOME=C:\tools\FreeBASIC"
if not exist "%FB_HOME%" (
  echo ERROR: FreeBASIC not found in "%FB_HOME%". Please specify the correct path to FreeBASIC in "%~nx0".
  exit /b 1
)
if not exist "%FB_HOME%\bin\win64" (
  echo ERROR: FreeBASIC bin\win64 not found in "%FB_HOME%\bin\win64"
  exit /b 1
)

set "PATH=%PATH%;%FB_HOME%;%FB_HOME%\bin\win64"

echo ==========================================
echo SmartMath parser smoke tests (64-bit)
echo ==========================================
echo.
echo [1/3] Compiling SmokeTest_MathParser.bas ...
fbc -arch x86_64 -strip -O 2 -Wc -O2 "tests\SmokeTest_MathParser.bas" "MathParser.bas" -x "SmokeTest_MathParser64.exe"
if errorlevel 1 goto :compile_failed

echo.
echo [2/3] Running SmokeTest_MathParser64.exe ...
echo.
"SmokeTest_MathParser64.exe"
set "TEST_EXIT=%ERRORLEVEL%"

echo.
echo [3/3] Done.
if not "%TEST_EXIT%"=="0" goto :tests_failed

echo Smoke tests PASSED (64-bit).
exit /b 0

:compile_failed
echo.
echo Compilation failed.
exit /b 1

:tests_failed
echo Smoke tests FAILED (64-bit, exit code %TEST_EXIT%).
exit /b %TEST_EXIT%
