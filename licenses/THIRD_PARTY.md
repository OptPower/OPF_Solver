# Third-party components

ParLDL, ParIPM, the OPF solver, the MATLAB and Octave interfaces, the examples and the documentation are
under the ParLDL-OPF Licence (`LICENSE.txt` in the top folder): free for academic and
non-commercial use, modification and sharing; commercial use needs a licence agreement with
the copyright holder. The components below are not covered by it; their own licences apply.
All of them allow commercial use.

The MATLAB MEX files in `matlab\` contain the components they use, linked statically. The
other binaries use the DLLs in their folder.

| Component | Version | Used in | Licence | Text |
|---|---|---|---|---|
| Ipopt | 3.14.14 | libipopt-3.dll; MATLAB `ipopt`, `opfsolve` MEX (static) | Eclipse Public License 2.0 | `Ipopt-EPL-2.0.txt` |
| MUMPS (sequential) | 4.10.0 | libipopt-3.dll; MATLAB `ipopt`, `opfsolve` MEX (static) | CeCILL-C | `MUMPS-CeCILL-C.txt` |
| METIS | 5.2.1 | libipopt-3.dll, libparldl.dll, opf_solve.exe; MEX files (static) | Apache License 2.0 | `METIS-Apache-2.0.txt` |
| GKlib (needed by METIS) | 0.0.1 | as METIS | Apache License 2.0 | `GKlib-Apache-2.0.txt` |
| OpenBLAS | 0.3.26, built for this package (below) | libopenblas.dll (in `octave\` named libopenblas_lapack.dll); MATLAB MEX files (static) | BSD 3-clause | `OpenBLAS-BSD.txt` |
| SuiteSparse AMD, SuiteSparse_config | MSYS2 package | ParLDL's AMD ordering: libparldl.dll, libipopt-3.dll, opf_solve.exe, MEX files (static) | BSD 3-clause | https://github.com/DrTimothyAldenDavis/SuiteSparse |
| Eigen | 3.4.0 | opf_solve.exe, `opfsolve` MEX files (header library; built with `EIGEN_MPL2_ONLY`) | MPL 2.0 | https://eigen.tuxfamily.org |
| GCC runtime: libgcc, libstdc++, libgomp, libgfortran | GCC 13 (MSYS2) | all binaries. MATLAB MEX files: all linked statically. `octave\`: libgcc, libstdc++, libgfortran linked statically, libgomp is Octave's DLL | GPL 3 with the GCC Runtime Library Exception | `GCC-runtime-exception.txt`, `GCC-GPL-3.0.txt` |
| libquadmath (needed by libgfortran) | GCC 13 (MSYS2) | DLL in `bin\`; linked statically into the MATLAB `ipopt` and `opfsolve` MEX files; `octave\`: Octave's DLL | LGPL 2.1 | https://gcc.gnu.org/onlinedocs/libquadmath/ |
| winpthreads | MSYS2 package | all binaries (MATLAB MEX files: static) | MIT and BSD | `winpthreads.txt` |
| MATPOWER test cases | 8.1 | `cases\` | BSD 3-clause | `MATPOWER-LICENSE.txt` |

The package contains no GPL code: the OPF solver does not use UMFPACK, CHOLMOD or CXSparse
(SuiteSparse, GPL/LGPL), and METIS is version 5 (Apache 2.0), not METIS 4.0, whose licence
restricts commercial use and redistribution.

The Ipopt in this package is the COIN-OR source of version 3.14.14 with three additions:

- the ParLDL linear-solver interface;
- OpenMP parallel linear algebra, with results identical to the serial code;
- a build option without HSL.

These changes to Ipopt are under Ipopt's licence, the EPL 2.0, like Ipopt itself. The EPL
requires that recipients of the binaries can obtain the source code of the changed Ipopt.

OpenBLAS is version 0.3.26, built as the MSYS2 project builds it (same compiler and options),
with two changes that reduce the memory it reserves: its work buffers are 32 MB instead of
128 MB, and they are allocated when a thread first needs one, not one per processor when the
library is loaded. The computed results are the same.

It contains **no HSL code**: the HSL routines (MA27, MA57, MC19, …) are under the HSL
Academic Licence, which does not permit redistribution. Holders of an HSL licence can load
their own HSL library at run time with Ipopt's option `hsllib`.

libquadmath is under the LGPL 2.1. The MATLAB `ipopt` and `opfsolve` MEX files contain it,
linked statically. When they are distributed, recipients must be able to link them again with
a modified libquadmath, for example from object files provided on request.
