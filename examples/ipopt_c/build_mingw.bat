@echo off
rem Build the Ipopt C example (hs071) with MinGW-w64 (gcc of MSYS2 mingw64 on PATH), then run it.
gcc -O2 hs071_c.c -I..\..\include\coin-or -L..\..\lib -lipopt -o hs071_c.exe || exit /b 1
set PATH=%~dp0..\..\bin;%PATH%
hs071_c.exe
