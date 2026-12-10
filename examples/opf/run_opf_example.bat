@echo off
rem AC optimal power flow of two cases of the release with opf_solve.exe: with Ipopt (the
rem default), and the larger case also with ParIPM, the package's own interior point solver.
set BIN=%~dp0..\..\bin
set CASES=%~dp0..\..\cases
"%BIN%\opf_solve.exe" "%CASES%\case9.m" -o "%~dp0case9_result"
"%BIN%\opf_solve.exe" "%CASES%\case2869pegase.m" -q -o "%~dp0case2869pegase_result"
"%BIN%\opf_solve.exe" "%CASES%\case2869pegase.m" -n paripm -q -o "%~dp0case2869pegase_result_paripm"
echo.
echo Results: %~dp0case9_result, %~dp0case2869pegase_result and
echo %~dp0case2869pegase_result_paripm (results.m, bus.csv, gen.csv, branch.csv)
