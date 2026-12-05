@echo off
setlocal EnableExtensions
cd /d "%~dp0"

rem Nest-stack stress (elevated soft cap; not part of regular Tests_MathParser)
echo ==========================================
echo SmartMath C++ nest-stack stress tests
echo ==========================================
echo.
echo [1/2] Compiling StressTests_MathParser_analyze ...
call "%~dp0BuildStressTestsAnalyze_vc2022_x64.bat"
if errorlevel 1 goto :compile_failed

echo.
echo [2/2] Running StressTests_MathParser_analyze.exe ...
echo.
"%~dp0StressTests_MathParser_analyze.exe"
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
