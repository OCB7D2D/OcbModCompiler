@echo off
setlocal

if "%~1"=="" (
  echo Usage: MSB7D2D [MSBuild arguments]
  exit /b 64
)

if defined MSBUILD_EXE if exist "%MSBUILD_EXE%" goto RunMSBuild
set "MSBUILD_EXE="

for /f "delims=" %%I in ('where.exe MSBuild.exe 2^>nul') do (
  if not defined MSBUILD_EXE set "MSBUILD_EXE=%%~I"
)
if defined MSBUILD_EXE goto RunMSBuild

set "VSWHERE_DIR=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer"
if not exist "%VSWHERE_DIR%\vswhere.exe" set "VSWHERE_DIR=%ProgramFiles%\Microsoft Visual Studio\Installer"
if not exist "%VSWHERE_DIR%\vswhere.exe" goto MSBuildNotFound
pushd "%VSWHERE_DIR%" >nul
for /f "delims=" %%I in ('vswhere.exe -latest -products * -requires Microsoft.Component.MSBuild -find MSBuild\**\Bin\MSBuild.exe 2^>nul') do (
  if not defined MSBUILD_EXE set "MSBUILD_EXE=%%~I"
)
popd
if not defined MSBUILD_EXE goto MSBuildNotFound
if not exist "%MSBUILD_EXE%" goto MSBuildNotFound

:RunMSBuild
echo Using MSBuild: "%MSBUILD_EXE%"
"%MSBUILD_EXE%" /nologo /verbosity:minimal %*
set "MSBUILD_EXIT_CODE=%ERRORLEVEL%"
endlocal & exit /b %MSBUILD_EXIT_CODE%

:MSBuildNotFound
echo Error: MSBuild.exe was not found on PATH or in a Visual Studio installation.
echo Error: Install Visual Studio Build Tools or set MSBUILD_EXE to its full path.
endlocal & exit /b 2
