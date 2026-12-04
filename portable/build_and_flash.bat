@echo off
setlocal enabledelayedexpansion

REM ==============================================================================
REM Portable STM32 Build & Flash Script (Windows)
REM Usage:
REM   build_and_flash.bat <project_name_or_path> [--build-only]
REM Examples:
REM   build_and_flash.bat OLED
REM   build_and_flash.bat ..\OLED --build-only
REM ==============================================================================

set "ROOT_DIR=%~dp0"
if "%ROOT_DIR:~-1%"=="\" set "ROOT_DIR=%ROOT_DIR:~0,-1%"
set "TOOLS_DIR=%ROOT_DIR%\tools\win"

REM Prepend portable tools to PATH if present
if exist "%TOOLS_DIR%\arm-gnu-toolchain\bin" set "PATH=%TOOLS_DIR%\arm-gnu-toolchain\bin;%PATH%"
if exist "%TOOLS_DIR%\cmake\bin" set "PATH=%TOOLS_DIR%\cmake\bin;%PATH%"
if exist "%TOOLS_DIR%\ninja" set "PATH=%TOOLS_DIR%\ninja;%PATH%"
if exist "%TOOLS_DIR%\openocd\bin" set "PATH=%TOOLS_DIR%\openocd\bin;%PATH%"

if "%~1"=="" (
    echo Usage: %~nx0 ^<project_name_or_path^> [--build-only]
    echo Available projects in %ROOT_DIR%\projects:
    dir /b "%ROOT_DIR%\projects" 2>nul
    exit /b 1
)

set "ARG=%~1"
set "BUILD_ONLY=0"
if /I "%~2"=="--build-only" set "BUILD_ONLY=1"

if exist "%ROOT_DIR%\projects\%ARG%\" (
    set "PROJECT_DIR=%ROOT_DIR%\projects\%ARG%"
) else if exist "%ARG%\" (
    pushd "%ARG%"
    set "PROJECT_DIR=%CD%"
    popd
) else (
    echo Error: Project '%ARG%' not found in '%ROOT_DIR%\projects' or as a path.
    exit /b 1
)

set "BUILD_DIR=%PROJECT_DIR%\build\Debug"

REM 1. Configure with CMake if needed
if not exist "%BUILD_DIR%\build.ninja" (
    echo ==^> Configuring project...
    cmake -S "%PROJECT_DIR%" -B "%BUILD_DIR%" -G Ninja ^
        -DCMAKE_TOOLCHAIN_FILE="%PROJECT_DIR%\cmake\gcc-arm-none-eabi.cmake" ^
        -DCMAKE_BUILD_TYPE=Debug
    if errorlevel 1 exit /b 1
)

REM 2. Compile with Ninja
echo ==^> Building project...
ninja -C "%BUILD_DIR%"
if errorlevel 1 exit /b 1

set "ELF_FILE="
for %%F in ("%BUILD_DIR%\*.elf") do (
    set "ELF_FILE=%%~fF"
    goto :found_elf
)
:found_elf

if "%ELF_FILE%"=="" (
    echo Error: No .elf file produced in '%BUILD_DIR%'.
    exit /b 1
)

set "HEX_FILE=%ELF_FILE:.elf=.hex%"
arm-none-eabi-objcopy -O ihex "%ELF_FILE%" "%HEX_FILE%"
if errorlevel 1 exit /b 1

echo ==^> Built: %ELF_FILE%
echo ==^> Built: %HEX_FILE%

if "%BUILD_ONLY%"=="1" (
    echo ==^> Build-only mode complete.
    exit /b 0
)

REM 3. Flash with OpenOCD
echo ==^> Flashing via OpenOCD...
set "SCRIPTS_OPT="
if exist "%TOOLS_DIR%\openocd\openocd\scripts" (
    set "SCRIPTS_OPT=-s "%TOOLS_DIR%\openocd\openocd\scripts""
) else if exist "%TOOLS_DIR%\openocd\scripts" (
    set "SCRIPTS_OPT=-s "%TOOLS_DIR%\openocd\scripts""
)

set "ELF_FWD=%ELF_FILE:\=/%"
openocd %SCRIPTS_OPT% -f interface/stlink.cfg -f target/stm32f1x.cfg -c "program \"%ELF_FWD%\" verify reset exit"
if errorlevel 1 exit /b 1

echo ==^> Done!
endlocal
