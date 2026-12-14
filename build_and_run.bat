@echo off
rem Rebuilds ScreamShift.exe from ScreamShift.cpp, then runs it.
rem Double-click this file after every change you save.
cd /d "%~dp0"
set PATH=D:\work\MSYS2\MSYS2\ucrt64\bin;%PATH%
taskkill /IM ScreamShift.exe /F >nul 2>&1
echo Building...
g++ -O2 -static-libgcc -static-libstdc++ -o ScreamShift.exe ScreamShift.cpp -lfreeglut -lopengl32 -lwinmm
if errorlevel 1 (
    echo.
    echo BUILD FAILED - fix the errors above. The old ScreamShift.exe was not replaced.
    pause
    exit /b 1
)
echo Build OK - starting the game.
start "" ScreamShift.exe
