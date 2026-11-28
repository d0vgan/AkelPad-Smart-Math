@echo off
setlocal

rem SmartMath nest-stack stress tests (elevated soft cap; not part of regular smoke)
rem Usage:
rem   1) Double-click RunStressTests.bat
rem   2) Or run from terminal in project root: RunStressTests.bat

set "FB_HOME=C:\tools\FreeBASIC"
if exist "%FB_HOME%\bin\win64" (
  set "PATH=%PATH%;%FB_HOME%;%FB_HOME%\bin\win64"
  set "FBC_ARCH=-arch x86_64"
) else (
  set "PATH=%PATH%;%FB_HOME%;%FB_HOME%\bin\win32"
  set "FBC_ARCH="
)

echo ==========================================
echo SmartMath nest-stack stress tests
echo ==========================================
echo.
echo [1/3] Compiling StressTest_MathParser.bas ...
fbc %FBC_ARCH% -strip -O 2 -Wc -O2 "tests\StressTest_MathParser.bas" "MathParser.bas" -x "StressTest_MathParser.exe"
if errorlevel 1 goto :compile_failed

echo.
echo [2/3] Running StressTest_MathParser.exe ...
echo.
"StressTest_MathParser.exe"
set "TEST_EXIT=%ERRORLEVEL%"

echo.
echo [3/3] Done.
if not "%TEST_EXIT%"=="0" goto :tests_failed

echo Stress tests PASSED.
exit /b 0

:compile_failed
echo.
echo Compilation failed.
exit /b 1

:tests_failed
echo Stress tests FAILED (exit code %TEST_EXIT%).
exit /b %TEST_EXIT%
