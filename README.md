# ParLDL-OPF 1.3

AC optimal power flow, the ParLDL parallel sparse LDLᵀ solver, and Ipopt 3.14 with ParLDL,
for Windows x64. Each can be used from the command line, from MATLAB and GNU Octave, and from
C/C++.

| | Command line | MATLAB / Octave | C / C++ |
|---|---|---|---|
| OPF solver | `bin\opf_solve.exe case.m` | `res = opfsolve('case.m')` | — |
| ParLDL | `bin\parldl_example.exe` | `F = ParLDL(A); x = F \ b` | `parldl.h`, `libparldl.dll` |
| Ipopt | `bin\ipopt_hs071_*.exe` | `[x, info] = ipopt(x0, funcs, opts)` | `coin-or\*.hpp`, `libipopt-3.dll` |

The OPF is solved with ParIPM, the package's own parallel interior point solver (the default
since version 1.3), or with Ipopt: `opf_solve case.m -n ipopt`,
`opfsolve('case.m', struct('nlp_solver', 'ipopt'))`.

**Start here**

```bat
bin\opf_solve.exe cases\case118.m
```

```matlab
addpath('<this folder>\matlab')       % GNU Octave: '<this folder>\octave'
res = opfsolve('<this folder>\cases\case118.m');
example_opf, example_parldl, example_ipopt_hs071
```

The user manual is `USER_MANUAL.html` (also as `USER_MANUAL.pdf`), the comparison with other
OPF packages `COMPARISON.html` (also as `COMPARISON.pdf`), and the licences are in `licenses\`.

Licence: ParLDL, ParIPM, the OPF solver and the MATLAB/Octave interfaces are free for academic and
non-commercial use, including modification; commercial use needs a licence agreement with the
copyright holder (`LICENSE.txt`). The third-party components keep their own licences
(`licenses\THIRD_PARTY.md`).

Requirements: Windows 10/11 x64, a CPU with AVX2 (2013 or later); MATLAB R2020b or later for
the MATLAB functions, GNU Octave 11 for the Octave functions. All runtime DLLs are included.
