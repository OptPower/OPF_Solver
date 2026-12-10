<div align="center">

# ParLDL-OPF

### One of the world's fastest available OPF solvers ([benchmarks](#performance))

**Fast and robust AC optimal power flow for MATPOWER cases on Windows,
built on our own parallel interior point solver (ParIPM) and our own rewritten parallel linear solver (ParLDL)**

![version](https://img.shields.io/badge/version-1.3-blue)
![platform](https://img.shields.io/badge/platform-Windows%20x64-lightgrey)
![MATLAB](https://img.shields.io/badge/MATLAB-R2020b%2B-orange)
![Octave](https://img.shields.io/badge/GNU%20Octave-11-blue)
![license](https://img.shields.io/badge/license-free%20for%20academic%20use-green)
![discussion](https://img.shields.io/badge/discussion-welcome-brightgreen)

[Highlights](#highlights) · [Performance](#performance) · [Robustness](#robustness) ·
[How it works](#how-it-works) · [Quick start](#quick-start) · [Discussion](#discussion-and-feedback) ·
[License](#license)

</div>

---

## Highlights

- **Fastest in our benchmark on medium and large grids.** On every MATPOWER 8.1 case with
  1,000 buses or more that it solves (25 cases), ParLDL-OPF was faster than each of the nine
  setups of other open-source OPF packages we compared: MATPOWER (MIPS; Ipopt with MUMPS or
  HSL's MA57), PowerModels.jl, ExaModels.jl (Ipopt, MadNLP), Gravity, pandapower and Egret.
- **15 to 65 times faster on cases with 5,000 buses or more** (geometric mean per package;
  MATPOWER's MIPS solves only two of these cases, 5.5 times). The 70,000-bus
  `case_ACTIVSg70k` takes 21 s, against 189 to 301 s for the packages that solve it.
- **Robust on systems above 500 buses.** It solves 25 of the 27 MATPOWER 8.1 cases with more
  than 500 buses, every one that any other package solves (the best of them solves 21). On the
  PGLib-OPF v23.07 set, whose starting points are poor, it reaches the reference cost within
  0.01 % on all 141 cases above 500 buses (Ipopt with the same model: 125), and on all 198
  cases of the set.
- **Reproducible.** With ParIPM the iterations and the result are the same, to the last digit,
  for any number of threads.
- **Easy to use.** It reads MATPOWER case files and runs from the command line, from MATLAB and
  from GNU Octave. In MATLAB and Octave the result comes back as MATPOWER tables, with LMPs and
  branch flows.
- **A rewritten linear solver.** The KKT systems of the interior point iterations are solved
  by ParLDL, our own rewritten parallel linear solver. It is also included for use on its own
  (C library and MATLAB/Octave functions), and as the linear solver of the included Ipopt 3.14:
  with Ipopt, the program runs 2.6 times faster with ParLDL than with HSL's MA57 on the cases
  with 5,000 buses or more.

---

## Performance

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/speedup_dark.png">
  <img alt="Bar chart: time of other AC OPF packages relative to ParLDL-OPF on MATPOWER cases with at least 5,000 buses. Egret 65 times, PowerModels.jl 32, MATPOWER with Ipopt and MUMPS 28, MATPOWER with Ipopt and MA57 21, ExaModels.jl with Ipopt 15, Gravity 15, ExaModels.jl with MadNLP 15, MATPOWER MIPS 5.5 (2 cases)." src="images/speedup_light.png" width="820">
</picture>

Wall-clock seconds for one case, from reading the case file to the optimal solution
(MATPOWER 8.1, all with tolerance 1e-6 or the package's default):

| Case | Buses | **ParLDL-OPF** | MATPOWER (MIPS) | MATPOWER + Ipopt (MA57) | PowerModels.jl | ExaModels.jl + MadNLP | Gravity |
|---|---:|---:|---:|---:|---:|---:|---:|
| case2869pegase | 2,869 | **1.12** | 3.25 | 2.48 | error | 2.71 | 3.92 |
| case8387pegase | 8,387 | **4.25** | 27.39 | time limit | error | error | infeasible |
| case9241pegase | 9,241 | **3.25** | 15.36 | 167.84 | error | 22.32 | 29.33 |
| case_ACTIVSg10k | 10,000 | **2.31** | not converged | 40.14 | 112.22 | 44.52 | 102.15 |
| case13659pegase | 13,659 | **5.52** | not converged | time limit | 218.66 | time limit | time limit |
| case_ACTIVSg25k | 25,000 | **5.95** | not converged | 37.78 | 170.21 | 78.81 | 90.45 |
| case_ACTIVSg70k | 70,000 | **21.15** | not converged | 188.62 | time limit | 241.42 | 300.76 |

*error*: the package stopped with an error before or while solving (mostly in reading the
case); *infeasible*: it stopped at a point of local infeasibility; *time limit*: 300 s.
The full table with all 78 cases and 11 setups, and how the runs were made, is in
`COMPARISON.html` of the package.

**ParIPM against Ipopt in the same program.** Ipopt 3.14 remains available as an option
(`-n ipopt`), with ParLDL or (for comparison only, not included) HSL's MA57:

| Same program, solver | < 1,000 buses (34 cases) | 1,000 – 5,000 buses (15) | ≥ 5,000 buses (10) | Total time, these 59 cases |
|---|---:|---:|---:|---:|
| **ParIPM + ParLDL** (default) | 1 | 1 | 1 | **68 s** |
| Ipopt + ParLDL | 1.07× | 1.14× | 1.29× | 93 s |
| Ipopt + MA57 | 1.05× | 1.88× | 3.34× | 239 s |

(time relative to ParIPM, geometric means over the cases that both solve)

---

## Robustness

**Systems above 500 buses**

| Test set | ParLDL-OPF | Ipopt 3.14, same model | Best other package |
|---|---:|---:|---:|
| MATPOWER 8.1, 27 cases with more than 500 buses: solved | **25** | 25 | 21 (ExaModels.jl + MadNLP) |
| PGLib-OPF v23.07, 141 cases with more than 500 buses: reference cost reached (0.01 %) | **141** | 125 | — |

Every MATPOWER case above 500 buses that any package solves, ParLDL-OPF solves too. The two it
does not solve (`case1197`, `case_SyntheticUSA`) end at a point of local infeasibility, and no
package solves them.

**All sizes**

| Test set | ParLDL-OPF | Ipopt 3.14, same model |
|---|---:|---:|
| MATPOWER 8.1, 73 cases with cost data: solved (best other package: 54) | **59** | 59 |
| MATPOWER stress variants (higher loads, lower ratings, narrower voltage bands), 138 cases: solved | **53** | 53 |
| PGLib-OPF v23.07, 198 cases (typical, congested, small angle difference): reference cost reached (0.01 %) | **198** | 181 |
| PGLib-OPF, solver time for the 198 cases | **1,502 s** | 3,587 s |

Below 500 buses, 12 MATPOWER cases end without a solution: 11 at a point of local
infeasibility, with Ipopt too, and one at the iteration limit (`case16am`, the only one of the
12 that another package, PowerModels.jl, solves).

ParIPM is a general nonlinear programming method; the power-flow application is its first
user. On the 47 models of Hans Mittelmann's AMPL-NLP benchmark (translated to Pyomo), it ends
with an optimal status on 46. In this release ParIPM is available through the OPF solver only.

---

## How it works

```mermaid
flowchart LR
    A["MATPOWER case file (.m)"] --> B["OPF model<br/>polar formulation, analytic derivatives,<br/>parallel evaluation (OpenMP)"]
    B --> C{"nonlinear solver"}
    C -- "default" --> D["ParIPM<br/>parallel primal-dual<br/>interior point method"]
    C -- "-n ipopt" --> E["Ipopt 3.14<br/>with parallel vector operations"]
    D -. "KKT systems" .-> F["ParLDL<br/>rewritten parallel linear solver"]
    E -. "KKT systems" .-> F
    D --> G["results.txt<br/>MATLAB / Octave struct"]
    E --> G
```

| Component | What it does |
|---|---|
| **ParIPM** | A primal-dual interior point method with a filter line search, an adaptive barrier parameter and its own feasibility restoration phase. It starts the bound multipliers from the barrier parameter, does not lower the barrier parameter below the duality gap per bound that the current step predicts, and when a solve fails it starts again with other methods (a feasibility phase, the monotone barrier rule, a curvature test). It works on plain arrays whose sparsity patterns are analysed once, and runs its own work in parallel. It contains no Ipopt code. |
| **ParLDL** | Our own rewritten parallel linear solver for the KKT systems of the interior point method, and a key part of the speed: in the same program with Ipopt, the whole run is 2.6 times faster with ParLDL than with HSL's MA57 on the cases with 5,000 buses or more. |
| **OPF model** | AC OPF in polar coordinates: power balance at every bus, voltage and generator limits, branch flow limits (apparent power), branch angle-difference limits as in MATPOWER, polynomial and piecewise-linear costs. Functions and derivatives are evaluated in parallel, without intermediate matrices; parallel and serial evaluation give the same results bit for bit. |

---

## Quick start

**Command line**

```bat
cd release\bin
opf_solve D:\cases\case9241pegase.m -q -t 8 -o D:\results\pegase
```

```
case        D:/cases/case9241pegase.m
solver      ParIPM with ParLDL
status      Solve_Succeeded (0)
objective   315911.8924 $/h
iterations  69
buses 9241, generators 1445, branches 16049
time        2.879 s (read 0.099, model 0.239, solver 2.508, output 0.033)
results     D:/results/pegase/results.txt
```

The time is split into reading the case, building the model, the solver and writing the
results. `results.txt` holds the solution as text, here for `case9`:

```
# objective  5296.686308 $/h (total generation cost)

# buses 9: bus number, Vm (p.u.), Va (degrees)
       bus             Vm             Va
         1     1.09997221     0.00000000
         2     1.09735976     4.89333383
       ...
# generators 3: row of the gen table, bus number, status, Pg (MW), Qg (MVAr), cost ($/h, ...)
       gen        bus status               Pg               Qg               cost
         1          1      1      89.79865079      12.95016868        1486.010999
         2          2      1     134.32063118       0.04092590        2294.757474
         3          3      1      94.18741290     -22.62598433        1515.917835

# total cost of the generators 5296.686308 $/h
```

Useful options: `-n ipopt` (solve with Ipopt), `-t N` (threads), `--tol X`, `--max-iter N`,
`--no-thermal`, `--matpower` (also write `results.m` and CSV files with LMPs and branch
flows), `--help` for all.

**MATLAB and GNU Octave**

```matlab
addpath('C:\path\to\release\matlab')      % GNU Octave: the octave folder
res = opfsolve('C:\path\to\release\cases\case9241pegase.m');   % or a MATPOWER case struct
res.f                                     % generation cost ($/h)
res.bus(:, [1 8 9 14])                    % bus number, Vm, Va (degrees), LMP ($/MWh)
res.gen(:, [1 2 3])                       % bus, Pg (MW), Qg (MVAr)
ri = opfsolve(res.casefile, struct('nlp_solver', 'ipopt'));   % the same case with Ipopt
```

---

## What is in the package

| Component | Command line | MATLAB / Octave | C / C++ |
|---|---|---|---|
| **OPF solver** | `bin\opf_solve.exe` | `opfsolve` | — |
| **ParLDL** parallel linear solver | `bin\parldl_example.exe` (demo) | `ParLDL`, `parldl_solve` | `parldl.h`, `libparldl.dll` |
| **Ipopt 3.14** with ParLDL and MUMPS | `bin\ipopt_hs071_*.exe` (demos) | `ipopt` (also usable by MATPOWER's `runopf`) | `coin-or\*.hpp`, `IpStdCInterface.h`, `libipopt-3.dll` |

Also included: examples for C, C++, MATLAB and Octave, the MATPOWER test cases used by the
examples, the user manual (`USER_MANUAL.html` / `.pdf`) and the comparison
(`COMPARISON.html` / `.pdf`). All runtime DLLs are included; the MATLAB MEX files need no DLLs
at all.

**Requirements:** Windows 10 or 11 (64 bit); a CPU with AVX2 and FMA (2013 or later); MATLAB
R2020b or later for the MATLAB functions; GNU Octave 11 for the Octave functions. No compiler
is needed.

---

## How the numbers were measured

- **MATPOWER comparison:** Intel Core i7-11850H laptop (8 cores, 16 threads), 64 GB, Windows 11.
  Our times are whole program runs (process start, reading, model, solve, output); MATPOWER ran
  in a running MATLAB session, the Julia and Python packages in running sessions after a
  warm-up, so their start-up and compilation time is not counted. Limits: 1,000 iterations and
  300 s solver time where a package has such options. A result counts only if its cost agrees
  with MATPOWER's within 0.1 %. Other programs were running on the laptop during our own runs,
  so our times here are on the slow side (the same Ipopt program took 35 % longer than on a
  quiet machine).
- **PGLib-OPF:** 56-core Xeon Gold 6238R server, 16 threads per run, 6 runs at a time,
  1,000 iterations and 600 s per run, tolerance 1e-6; reference costs from PGLib-OPF's
  `BASELINE.md`.
- Times on one machine vary by about ±10–25 % between identical runs; differences below
  1.3× are not significant.

---

## Discussion and feedback

**Questions, ideas and discussion are very welcome!** We would be glad to hear from you, for
example about:

- your results on other grids, or comparisons with other OPF tools;
- cases that fail or run slowly;
- features you would like to see, such as other formulations, constraints or interfaces;
- the methods behind ParIPM.

Please use the repository's **Discussions** for questions and ideas, and **Issues** for bugs.
When reporting a problem, attach the case file (or say where it comes from), the command or
MATLAB call you used, and the files `summary.txt` and `opf.log` (written with `-q`) from the
output folder.

---

## License

ParLDL, ParIPM, the OPF solver, the MATLAB/Octave interfaces, the examples and the
documentation are under the **ParLDL-OPF Licence** (`LICENSE.txt`):

- free for **academic and other non-commercial use**, including modification and sharing
  under the same licence;
- **commercial use** needs a separate licence agreement; please contact the repository owner.

The third-party components keep their own licences (`licenses\THIRD_PARTY.md`): Ipopt
(EPL 2.0), MUMPS (CeCILL-C), METIS and GKlib (Apache 2.0), OpenBLAS and SuiteSparse AMD
(BSD 3-clause), Eigen (MPL 2.0), the GCC runtime (GPL 3 with the runtime library exception),
winpthreads (MIT/BSD), and the MATPOWER test cases (BSD 3-clause). HSL's MA57 is not part of
the package; it was used only for the comparison.

## Acknowledgements

The test cases come from [MATPOWER](https://matpower.org) and
[PGLib-OPF](https://github.com/power-grid-lib/pglib-opf); Ipopt is from
[COIN-OR](https://github.com/coin-or/Ipopt). We thank their authors.
