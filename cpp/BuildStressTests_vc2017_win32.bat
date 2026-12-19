@echo off
setlocal EnableExtensions
cd /d "%~dp0"

set VC_ROOT=%ProgramFiles(x86)%\Microsoft Visual Studio\2017
set VCVARS_ARG=x86

if exist "%VC_ROOT%\Professional\VC\Auxiliary\Build\vcvarsall.bat" goto UseVcProfessional
if exist "%VC_ROOT%\Community\VC\Auxiliary\Build\vcvarsall.bat" goto UseVcCommunity

goto ErrorNoVcVarsAll

:UseVcProfessional
call "%VC_ROOT%\Professional\VC\Auxiliary\Build\vcvarsall.bat" %VCVARS_ARG%
goto Building

:UseVcCommunity
call "%VC_ROOT%\Community\VC\Auxiliary\Build\vcvarsall.bat" %VCVARS_ARG%
goto Building

:Building
set MSSDK=%ProgramFiles(x86)%\Microsoft SDKs\Windows\v7.1A
set PATH=%MSSDK%\bin;%PATH%

cl /cgthreads2 /O2 /EHsc /I. %* tests\StressTests_MathParser.cpp MathParser.cpp MathParserComplex.cpp MathParserFactorInt.cpp MathParserRawResult.cpp /Fe:StressTests_MathParser.exe
if errorlevel 1 goto End
del /q StressTests_MathParser.obj MathParser.obj MathParserComplex.obj MathParserFactorInt.obj MathParserRawResult.obj >nul 2>&1
goto End

:ErrorNoVcVarsAll
echo ERROR: Could not find "vcvarsall.bat"
goto End

:End
endlocal
