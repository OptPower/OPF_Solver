%IPOPT  Nonlinear optimization with Ipopt 3.14 and the ParLDL linear solver.
%   [X, INFO] = IPOPT(X0, FUNCS, OPTIONS) solves
%
%       min f(x)   subject to   lb <= x <= ub,   cl <= c(x) <= cu
%
%   from the starting point X0. (This text belongs to the MEX file: ipopt.mexw64 in MATLAB,
%   ipopt.mex in Octave.)
%
%   FUNCS is a struct of function handles:
%     objective(x)              f(x), a scalar                                 (required)
%     gradient(x)               gradient of f, a vector with numel(x0) elements (required)
%     constraints(x)            c(x), a vector with m elements
%     jacobian(x)               sparse m-by-n Jacobian of c
%     jacobianstructure()       sparse m-by-n matrix whose nonzeros are the Jacobian's pattern
%     hessian(x, sigma, lambda) sparse lower triangle of  sigma*Hf(x) + sum_i lambda(i)*Hc_i(x)
%     hessianstructure()        sparse lower triangular n-by-n pattern of the Hessian
%     iterfunc(iter, f, info)   called every iteration; return false to stop (optional);
%                               info has inf_pr, inf_du, mu, d_norm, regularization_size,
%                               alpha_du, alpha_pr, ls_trials, mode
%   Without hessian/hessianstructure, Ipopt approximates the Hessian (limited-memory BFGS).
%   If OPTIONS.auxdata is given, it is passed as an additional last argument to every
%   function (e.g. objective(x, auxdata), hessian(x, sigma, lambda, auxdata)).
%   Jacobian and Hessian values may also be returned as full matrices; entries outside the
%   structure must be zero.
%
%   OPTIONS is a struct with
%     lb, ub        bounds on x (default -Inf, Inf)
%     cl, cu        bounds on c(x) (required with constraints; equal for equalities)
%     zl, zu, lambda  starting multipliers (use with ipopt option warm_start_init_point)
%     auxdata       any MATLAB value, passed to the functions
%     ipopt         struct of Ipopt options, e.g. struct('tol',1e-8,'print_level',0,
%                   'linear_solver','parldl','mu_strategy','adaptive')
%   The linear solver is ParLDL unless ipopt.linear_solver says otherwise ('ma57', 'ma27',
%   'mumps'). ParLDL's options: parldl_ordering ('auto','amd','metis'), parldl_pivtol,
%   parldl_pivtolmax, parldl_num_threads, parldl_scaling, parldl_print_level.
%
%   INFO fields: status (Ipopt return code: 0 solved, 1 solved to acceptable level,
%   2 infeasible, -1 iteration limit, ...), status_text, iter, cpu, wall, objective,
%   zl, zu (bound multipliers), lambda (constraint multipliers), g = c(x), eval (numbers
%   of function evaluations).
%
%   Ctrl-C stops Ipopt at the end of the current iteration (status 5).
%
%   Example (Hock-Schittkowski problem 71):  see example_ipopt_hs071.m
%     funcs.objective = @(x) x(1)*x(4)*sum(x(1:3)) + x(3);
%     funcs.gradient  = @(x) [x(1)*x(4) + x(4)*sum(x(1:3)); x(1)*x(4); x(1)*x(4) + 1; x(1)*sum(x(1:3))];
%     funcs.constraints = @(x) [prod(x); sum(x.^2)];
%     funcs.jacobian  = @(x) sparse([prod(x)./x'; 2*x']);
%     funcs.jacobianstructure = @() sparse(ones(2,4));
%     options.lb = ones(4,1); options.ub = 5*ones(4,1);
%     options.cl = [25; 40]; options.cu = [Inf; 40];
%     [x, info] = ipopt([1;5;5;1], funcs, options);
%
%   With this folder on the path, MATPOWER's runopf(mpc, mpoption('opf.ac.solver', 'IPOPT'))
%   also uses this Ipopt (through IPOPT_AUXDATA).
%
%   See also IPOPT_AUXDATA, OPFSOLVE, PARLDL.
%
%   This interface: ParLDL-OPF Licence (LICENSE.txt): free for academic and non-commercial use;
%   commercial use needs a licence agreement. Ipopt itself: Eclipse Public License 2.0.
