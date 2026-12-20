@echo off
setlocal

rem SmartMath nest-stack stress tests runner (always 32-bit)
rem Usage:
rem   1) Double-click RunStressTests32.bat
rem   2) Or run from terminal in project root: RunStressTests32.bat

set "FB_HOME=C:\tools\FreeBASIC"
if not exist "%FB_HOME%" (
  echo ERROR: FreeBASIC not found in "%FB_HOME%". Please specify the correct path to FreeBASIC in "%~nx0".
  exit /b 1
)
if not exist "%FB_HOME%\bin\win32" (
  echo ERROR: FreeBASIC bin\win32 not found in "%FB_HOME%\bin\win32"
  exit /b 1
)

set "PATH=%PATH%;%FB_HOME%;%FB_HOME%\bin\win32"

echo ==========================================
echo SmartMath nest-stack stress tests (32-bit)
echo ==========================================
echo.
echo [1/3] Compiling StressTest_MathParser.bas ...
fbc -arch 386 -strip -O 2 -Wc -O2 "tests\StressTest_MathParser.bas" "MathParser.bas" -x "StressTest_MathParser32.exe"
if errorlevel 1 goto :compile_failed

echo.
echo [2/3] Running StressTest_MathParser32.exe ...
echo.
"StressTest_MathParser32.exe"
set "TEST_EXIT=%ERRORLEVEL%"

echo.
echo [3/3] Done.
if not "%TEST_EXIT%"=="0" goto :tests_failed

echo Stress tests PASSED (32-bit).
exit /b 0

:compile_failed
echo.
echo Compilation failed.
exit /b 1

:tests_failed
echo Stress tests FAILED (32-bit, exit code %TEST_EXIT%).
exit /b %TEST_EXIT%
