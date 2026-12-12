@echo off
setlocal
pushd "%~dp0"
if errorlevel 1 exit /b 1
call :launch
set "QS_EXIT=%errorlevel%"
if not "%QS_EXIT%"=="0" (
    echo QuantumShield Analyzer could not start. See README.md for Windows setup.
    pause
)
popd
exit /b %QS_EXIT%

:launch
if exist ".venv\Scripts\python.exe" (
    ".venv\Scripts\python.exe" main.py gui
    exit /b
)
where py.exe >nul 2>nul
if not errorlevel 1 (
    py -3 main.py gui
    exit /b
)
python main.py gui
exit /b
