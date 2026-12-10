<div align="center">

# ⚡ ParLDL-OPF

### 🏆 One of the world's fastest available OPF solvers ([benchmarks](#performance))

**Fast and robust AC optimal power flow for MATPOWER cases on Windows,
built on our own parallel interior point solver (ParIPM), with an enhanced Ipopt for MATLAB and MATPOWER included**

![speed](https://img.shields.io/badge/large%20grids-15%E2%80%9365%C3%97%20faster-brightgreen?style=for-the-badge)
![MATPOWER](https://img.shields.io/badge/MATPOWER%20%3E500%20buses-25%2F27%20solved-blue?style=for-the-badge)
![PGLib](https://img.shields.io/badge/PGLib%20%3E500%20buses-141%2F141%20solved-blueviolet?style=for-the-badge)
![Ipopt](https://img.shields.io/badge/Ipopt%20MEX-ready%20for%20MATPOWER-orange?style=for-the-badge)

![version](https://img.shields.io/badge/version-1.3-blue)
![platform](https://img.shields.io/badge/platform-Windows%20x64-lightgrey)
![MATLAB](https://img.shields.io/badge/MATLAB-R2020b%2B-orange)
![Octave](https://img.shields.io/badge/GNU%20Octave-11-blue)
![license](https://img.shields.io/badge/license-free%20for%20academic%20use-green)
![discussion](https://img.shields.io/badge/discussion-welcome-brightgreen)

[Highlights](#highlights) · [Performance](#performance) · [Robustness](#robustness) ·
[Enhanced Ipopt](#ipopt) · [Quick start](#quick-start) · [Package](#package) ·
[Discussion](#discussion) · [License](#license)

</div>

---

<a name="highlights"></a>
## ✨ Highlights

- 🏆 **Fastest in our benchmark on medium and large grids.** On every MATPOWER 8.1 case with
  1,000 buses or more that it solves (25 cases), ParLDL-OPF was faster than each of the nine
  setups of other open-source OPF packages we compared: MATPOWER (MIPS; Ipopt with MUMPS or
  HSL's MA57), PowerModels.jl, ExaModels.jl (Ipopt, MadNLP), Gravity, pandapower and Egret.
- 🚀 **15 to 65 times faster on cases with 5,000 buses or more** (geometric mean per package;
  MATPOWER's MIPS solves only two of these cases, 5.5 times). The 70,000-bus
  `case_ACTIVSg70k` takes **21 s**, against 189 to 301 s for the packages that solve it.
- 🛡️ **Robust on systems above 500 buses.** It solves 25 of the 27 MATPOWER 8.1 cases with more
  than 500 buses, every one that any other package solves (the best of them solves 21). On the
  PGLib-OPF v23.07 set, whose starting points are poor, it reaches the reference cost within
  0.01 % on **all 141 cases above 500 buses** (Ipopt with the same model: 125), and on all 198
  cases of the set.
- 🔧 **An enhanced Ipopt for MATLAB and MATPOWER, ready to use.** The package includes Ipopt
  3.14 with a fast parallel linear solver built in, as a MATLAB and GNU Octave MEX function that
  **MATPOWER's `runopf` uses directly**. It needs **no licence key, no registration and no
  compiler**, unlike HSL's MA27/MA57 or PARDISO. See [Enhanced Ipopt](#ipopt).
- 🔁 **Reproducible.** With ParIPM the iterations and the result are the same, to the last digit,
  for any number of threads.
- 🧰 **Easy to use.** It reads MATPOWER case files and runs from the command line, from MATLAB and
  from GNU Octave. In MATLAB and Octave the result comes back as MATPOWER tables, with LMPs and
  branch flows.

---

<a name="performance"></a>
## 🚀 Performance

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/speedup_dark.png">
  <img alt="Bar chart: time of other AC OPF packages relative to ParLDL-OPF on MATPOWER cases with at least 5,000 buses. Egret 65 times, PowerModels.jl 32, MATPOWER with Ipopt and MUMPS 28, MATPOWER with Ipopt and MA57 21, ExaModels.jl with Ipopt 15, Gravity 15, ExaModels.jl with MadNLP 15, MATPOWER MIPS 5.5 (2 cases)." src="images/speedup_light.png" width="820">
</picture>

Wall-clock seconds for one case, from reading the case file to the optimal solution
(MATPOWER 8.1, all with tolerance 1e-6 or the package's default):

| Case | Buses | **⚡ ParLDL-OPF** | MATPOWER (MIPS) | MATPOWER + Ipopt (MA57) | PowerModels.jl | ExaModels.jl + MadNLP | Gravity |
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
(`-n ipopt`): the package's enhanced Ipopt, or, for comparison only (not included), Ipopt with
HSL's MA57:

| Same program, solver | < 1,000 buses (34 cases) | 1,000 – 5,000 buses (15) | ≥ 5,000 buses (10) | Total time, these 59 cases |
|---|---:|---:|---:|---:|
| **⚡ ParIPM** (default) | 1 | 1 | 1 | **68 s** |
| 🔧 Enhanced Ipopt (`-n ipopt`) | 1.07× | 1.14× | 1.29× | 93 s |
| Ipopt + HSL MA57 | 1.05× | 1.88× | 3.34× | 239 s |

(time relative to ParIPM, geometric means over the cases that both solve)

> [!NOTE]
> Our times are whole program runs, from process start to the written results. MATPOWER ran in a
> running MATLAB session, and the Julia and Python packages in running sessions after a warm-up,
> so their start-up and compilation time is not counted. Details in
> [How the numbers were measured](#measured).

---

<a name="robustness"></a>
## 🛡️ Robustness

**Systems above 500 buses**

| Test set | ⚡ ParLDL-OPF | Ipopt 3.14, same model | Best other package |
|---|---:|---:|---:|
| MATPOWER 8.1, 27 cases with more than 500 buses: solved | **25** | 25 | 21 (ExaModels.jl + MadNLP) |
| PGLib-OPF v23.07, 141 cases with more than 500 buses: reference cost reached (0.01 %) | **141** | 125 | — |

> [!TIP]
> Every MATPOWER case above 500 buses that any package solves, ParLDL-OPF solves too. The two
> it does not solve (`case1197`, `case_SyntheticUSA`) end at a point of local infeasibility,
> and no package solves them.

**All sizes**

| Test set | ⚡ ParLDL-OPF | Ipopt 3.14, same model |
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

<a name="ipopt"></a>
## 🔧 Enhanced Ipopt for MATLAB and MATPOWER

> [!TIP]
> **Ready to use, free for academic work.** The package includes Ipopt 3.14 with a fast
> parallel linear solver built in, as a MATLAB and GNU Octave MEX function `ipopt` that
> **MATPOWER calls directly**. No licence key, no registration and no compiler are needed.
> The usual fast linear solvers for Ipopt, HSL's MA27/MA57 and PARDISO, come under their own
> licences and need a registration or a licence key.

**With MATPOWER**: add the package's `matlab` folder to the path and choose Ipopt in MATPOWER's
options; `runopf` then uses the enhanced Ipopt.

```matlab
addpath('C:\path\to\release\matlab')          % GNU Octave: the octave folder
mpopt = mpoption('opf.ac.solver', 'IPOPT');
r = runopf('case9241pegase', mpopt);
```

On `case9241pegase`, MATPOWER's `runopf` took **27 s with the enhanced Ipopt, against 97 s
with Ipopt's standard MUMPS solver**; most of the 27 s is MATPOWER's own MATLAB code for the
derivatives, so the OPF solver of this package (`opfsolve`, about 3 s) is faster still.

**For your own optimization problems**: the usual Ipopt MATLAB interface,

```matlab
[x, info] = ipopt(x0, funcs, options);        % funcs: objective, gradient, constraints, jacobian, hessian, ...
```

with the example `example_ipopt_hs071`. The same Ipopt is also included as a C/C++ library
(`libipopt-3.dll` with its headers) for your own programs.

- ⚙️ The linear solver and Ipopt's own vector and matrix operations run in parallel on all
  cores; the parallel vector operations give the same results as Ipopt's serial code, bit for
  bit.
- 📦 The MATLAB MEX files are self-contained: they need no DLLs, so other toolboxes cannot
  interfere with them.
- 🚀 In the OPF solver (`-n ipopt`), the enhanced Ipopt is **2.6 times faster** than Ipopt with
  HSL's MA57 on the cases with 5,000 buses or more.

---

<a name="quick-start"></a>
## ▶️ Quick start

**Command line**

```bat
cd release\bin
opf_solve D:\cases\case9241pegase.m -q -t 8 -o D:\results\pegase
```

```
case        D:/cases/case9241pegase.m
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

Useful options: `-n ipopt` (solve with the enhanced Ipopt), `-t N` (threads), `--tol X`,
`--max-iter N`, `--no-thermal`, `--matpower` (also write `results.m` and CSV files with LMPs
and branch flows), `--help` for all.

**MATLAB and GNU Octave**

```matlab
addpath('C:\path\to\release\matlab')      % GNU Octave: the octave folder
res = opfsolve('C:\path\to\release\cases\case9241pegase.m');   % or a MATPOWER case struct
res.f                                     % generation cost ($/h)
res.bus(:, [1 8 9 14])                    % bus number, Vm, Va (degrees), LMP ($/MWh)
res.gen(:, [1 2 3])                       % bus, Pg (MW), Qg (MVAr)
ri = opfsolve(res.casefile, struct('nlp_solver', 'ipopt'));   % the same case with the enhanced Ipopt
```

---

<a name="package"></a>
## 📦 What is in the package

| Component | Command line | MATLAB / Octave | C / C++ |
|---|---|---|---|
| ⚡ **OPF solver** (ParIPM, or Ipopt with `-n ipopt`) | `bin\opf_solve.exe` | `opfsolve` | — |
| 🔧 **Enhanced Ipopt 3.14** | `bin\ipopt_hs071_*.exe` (demos) | `ipopt`, used by MATPOWER's `runopf` | `coin-or\*.hpp`, `IpStdCInterface.h`, `libipopt-3.dll` |

Also included: examples for C, C++, MATLAB and Octave, the MATPOWER test cases used by the
examples, the user manual (`USER_MANUAL.html` / `.pdf`) and the comparison
(`COMPARISON.html` / `.pdf`). All runtime DLLs are included; the MATLAB MEX files need no DLLs
at all.

**Requirements:** Windows 10 or 11 (64 bit); a CPU with AVX2 and FMA (2013 or later); MATLAB
R2020b or later for the MATLAB functions; GNU Octave 11 for the Octave functions. No compiler
is needed.

---

<a name="measured"></a>
## 📏 How the numbers were measured

- **MATPOWER comparison:** Intel Core i7-11850H laptop (8 cores, 16 threads), 64 GB, Windows 11.
  Our times are whole program runs (process start, reading, model, solve, output); MATPOWER ran
  in a running MATLAB session, the Julia and Python packages in running sessions after a
  warm-up, so their start-up and compilation time is not counted. Limits: 1,000 iterations and
  300 s solver time where a package has such options. A result counts only if its cost agrees
  with MATPOWER's within 0.1 %. Other programs were running on the laptop during our own runs,
  so our times here are on the slow side (the same Ipopt program took 35 % longer than on a
  quiet machine).
- **MATPOWER's `runopf` with the enhanced Ipopt:** the same laptop, a running MATLAB R2020b
  session, MATPOWER 8.1 with its default model code.
- **PGLib-OPF:** 56-core Xeon Gold 6238R server, 16 threads per run, 6 runs at a time,
  1,000 iterations and 600 s per run, tolerance 1e-6; reference costs from PGLib-OPF's
  `BASELINE.md`.
- Times on one machine vary by about ±10–25 % between identical runs; differences below
  1.3× are not significant.

---

<a name="discussion"></a>
## 💬 Discussion and feedback

> [!TIP]
> **Questions, ideas and discussion are very welcome!** Use the repository's **Discussions**
> for questions and ideas, and **Issues** for bugs.

We would be glad to hear from you, for example about:

- 📊 your results on other grids, or comparisons with other OPF tools;
- 🐢 cases that fail or run slowly;
- 💡 features you would like to see, such as other formulations, constraints or interfaces;
- 🔬 the methods behind ParIPM.

When reporting a problem, attach the case file (or say where it comes from), the command or
MATLAB call you used, and the files `summary.txt` and `opf.log` (written with `-q`) from the
output folder.

---

<a name="license"></a>
## 📄 License

> [!IMPORTANT]
> The OPF solver, ParIPM, the enhancements of Ipopt, the MATLAB/Octave interfaces, the examples
> and the documentation are under the **ParLDL-OPF Licence** (`LICENSE.txt`): free for
> **academic and other non-commercial use**, including modification and sharing under the same
> licence; **commercial use** needs a separate licence agreement. Please contact the repository
> owner.

The third-party components keep their own licences (`licenses\THIRD_PARTY.md`): Ipopt
(EPL 2.0), MUMPS (CeCILL-C), METIS and GKlib (Apache 2.0), OpenBLAS and SuiteSparse AMD
(BSD 3-clause), Eigen (MPL 2.0), the GCC runtime (GPL 3 with the runtime library exception),
winpthreads (MIT/BSD), and the MATPOWER test cases (BSD 3-clause). HSL's MA57 is not part of
the package; it was used only for the comparison.

## 🙏 Acknowledgements

The test cases come from [MATPOWER](https://matpower.org) and
[PGLib-OPF](https://github.com/power-grid-lib/pglib-opf); Ipopt is from
[COIN-OR](https://github.com/coin-or/Ipopt). We thank their authors.
