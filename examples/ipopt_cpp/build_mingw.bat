@echo off
rem Build the Ipopt C++ example (hs071) with MinGW-w64 (g++ of MSYS2 mingw64 on PATH), then run it.
rem The C++ interface of Ipopt needs the same compiler family as the library (MinGW-w64 GCC).
g++ -O2 hs071_main.cpp hs071_nlp.cpp -I..\..\include\coin-or -L..\..\lib -lipopt -o hs071_cpp.exe || exit /b 1
set PATH=%~dp0..\..\bin;%PATH%
hs071_cpp.exe
