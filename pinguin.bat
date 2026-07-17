@echo off
setlocal EnableExtensions DisableDelayedExpansion

set "SCRIPT_DIR=%~dp0"
set "FAILED=0"
set "PUSHED=0"
set "FUTURA_FONT="

if exist "%SCRIPT_DIR%Futura Heavy.ttf" set "FUTURA_FONT=%SCRIPT_DIR%Futura Heavy.ttf"
if not defined FUTURA_FONT if exist "%SCRIPT_DIR%fonts\Futura Heavy.ttf" set "FUTURA_FONT=%SCRIPT_DIR%fonts\Futura Heavy.ttf"

if "%~1"=="" goto :usage

where py.exe >nul 2>&1
if not errorlevel 1 (
    set "PYTHON_MODE=launcher"
) else (
    where python.exe >nul 2>&1
    if errorlevel 1 goto :no_python
    set "PYTHON_MODE=python"
)

pushd "%SCRIPT_DIR%" || goto :no_script_dir
set "PUSHED=1"

:next_file
if "%~1"=="" goto :done

if not exist "%~f1" (
    echo [ERROR] File not found: "%~f1"
    set "FAILED=1"
    shift
    goto :next_file
)

if /I not "%~x1"==".brd" (
    echo [SKIP] Not an EAGLE .brd file: "%~f1"
    set "FAILED=1"
    shift
    goto :next_file
)

echo.
echo Pinguin: "%~f1"
if defined FUTURA_FONT (
    echo Font: "%FUTURA_FONT%" for vector, proportional, and fixed text
    if "%PYTHON_MODE%"=="launcher" (
        py -3 "%SCRIPT_DIR%pinguin.py" "%~f1" -vfont "%FUTURA_FONT%" -pfont "%FUTURA_FONT%" -ffont "%FUTURA_FONT%"
    ) else (
        python "%SCRIPT_DIR%pinguin.py" "%~f1" -vfont "%FUTURA_FONT%" -pfont "%FUTURA_FONT%" -ffont "%FUTURA_FONT%"
    )
) else (
    if "%PYTHON_MODE%"=="launcher" (
        py -3 "%SCRIPT_DIR%pinguin.py" "%~f1"
    ) else (
        python "%SCRIPT_DIR%pinguin.py" "%~f1"
    )
)

if errorlevel 1 (
    echo [ERROR] Pinguin failed for "%~f1"
    set "FAILED=1"
) else (
    echo [OK] Wrote "%~dpn1_out.brd"
)

shift
goto :next_file

:usage
echo Drag one or more EAGLE .brd files onto pinguin.bat.
echo Output is written beside each input as NAME_out.brd.
set "FAILED=2"
goto :finish

:no_python
echo [ERROR] Python 3 was not found. Install Python with Pillow, then try again.
set "FAILED=2"
goto :finish

:no_script_dir
echo [ERROR] Could not open the Pinguin directory: "%SCRIPT_DIR%"
set "FAILED=2"
goto :finish

:done
if "%PUSHED%"=="1" popd
echo.
if "%FAILED%"=="0" (
    echo Pinguin finished successfully.
) else (
    echo Pinguin finished with one or more errors.
)

:finish
if not defined PINGUIN_NO_PAUSE pause
endlocal & exit /b %FAILED%
