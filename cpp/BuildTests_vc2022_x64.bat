@echo off
setlocal EnableExtensions
cd /d "%~dp0"

set VC_ROOT=%ProgramFiles%\Microsoft Visual Studio\2022
set VCVARS_ARG=amd64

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
set "COMPLEX_SRC=MathParserComplex.cpp"
echo %CL% | findstr /C:"SMARTMATH_COMPLEX_NUMBERS=0" >nul && set "COMPLEX_SRC="
cl /cgthreads2 /O2 /EHsc /I. %* tests\Tests_MathParser.cpp MathParser.cpp %COMPLEX_SRC% MathParserFactorInt.cpp MathParserRawResult.cpp /Fe:Tests_MathParser.exe
if errorlevel 1 goto End
del /q Tests_MathParser.obj MathParser.obj MathParserComplex.obj MathParserFactorInt.obj MathParserRawResult.obj >nul 2>&1
goto End

:ErrorNoVcVarsAll
echo ERROR: Could not find "vcvarsall.bat"
goto End

:End
endlocal