@echo off
setlocal EnableExtensions
cd /d "%~dp0"

rem Nest-stack stress (elevated soft cap; not part of regular Tests_MathParser)
echo ==========================================
echo SmartMath C++ nest-stack stress tests
echo ==========================================
echo.
echo [1/2] Compiling StressTests_MathParser ...
call "%~dp0BuildStressTests_vc2017_win32.bat"
if errorlevel 1 goto :compile_failed

echo.
echo [2/2] Running StressTests_MathParser.exe ...
echo.
"%~dp0StressTests_MathParser.exe"
set "TEST_EXIT=%ERRORLEVEL%"

echo.
if not "%TEST_EXIT%"=="0" goto :tests_failed
echo C++ stress tests PASSED.
exit /b 0

:compile_failed
echo.
echo Compilation failed.
exit /b 1

:tests_failed
echo C++ stress tests FAILED (exit code %TEST_EXIT%).
exit /b %TEST_EXIT%
