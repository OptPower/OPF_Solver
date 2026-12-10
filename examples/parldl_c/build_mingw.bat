@echo off
rem Build the ParLDL C example with MinGW-w64 (gcc of MSYS2 mingw64 on PATH), then run it.
rem The DLLs are in the release's bin folder.
gcc -O2 parldl_example.c -I..\..\include -L..\..\lib -lparldl -o parldl_example.exe || exit /b 1
set PATH=%~dp0..\..\bin;%PATH%
parldl_example.exe 300
