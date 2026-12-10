%EXAMPLE_OPF  AC optimal power flow of MATPOWER cases with OPFSOLVE, and with MATPOWER.
%   Run from the release's matlab (or octave) folder; the cases are in ../cases.
%   Parts 1 and 2 use ParIPM, the package's own interior point solver (the default); part 3
%   solves a case with Ipopt (option nlp_solver 'ipopt'). Part 4 runs
%   only if MATPOWER is on the path: MATPOWER's RUNOPF with this package's Ipopt (ParLDL),
%   with MATPOWER 8's default model code and with its legacy (MATPOWER 7) code.

here = fileparts(mfilename('fullpath'));
cases = fullfile(here, '..', 'cases');

% 1) a small case, with the solver's (ParIPM's) iterations shown
res = opfsolve(fullfile(cases, 'case9.m'), struct('verbose', 2));
fprintf('\ncase9: %s, cost %.2f $/h\n', res.status_text, res.f);
fprintf('  bus   Vm (pu)  Va (deg)  LMP ($/MWh)\n');
fprintf('  %3d  %7.4f  %8.3f  %10.3f\n', [res.bus(:, 1), res.bus(:, 8), res.bus(:, 9), res.bus(:, 14)]');
fprintf('  gen at bus %d: Pg = %.2f MW, Qg = %.2f MVAr\n', [res.gen(:, 1), res.gen(:, 2), res.gen(:, 3)]');

% 2) a larger case, with options
opts = struct('threads', 0, 'tol', 1e-6, 'verbose', 1);
res = opfsolve(fullfile(cases, 'case2869pegase.m'), opts);
loading = 100 * max(hypot(res.branch(:, 14), res.branch(:, 15)), hypot(res.branch(:, 16), res.branch(:, 17))) ...
          ./ res.branch(:, 6);
loading(res.branch(:, 6) == 0) = 0;
fprintf('case2869pegase: %s in %.2f s, cost %.2f $/h, %d branches at their limit (>= 99.9 %%)\n', ...
        res.status_text, res.et, res.f, sum(loading >= 99.9));

% 3) the same case with Ipopt, the default solver before version 1.3 (the same kind of
%    method; res.nlp_solver tells which solver computed the result)
opts.nlp_solver = 'ipopt';
ri = opfsolve(fullfile(cases, 'case2869pegase.m'), opts);
fprintf('case2869pegase with %s: %s in %.2f s, cost %.2f $/h (%s above: %.2f s, %.2f $/h)\n', ...
        ri.nlp_solver, ri.status_text, ri.et, ri.f, res.nlp_solver, res.et, res.f);

% 4) MATPOWER's runopf with this package's Ipopt (ParLDL), if MATPOWER is on the path.
%    MATPOWER calls Ipopt through ipopt_auxdata.m (in this folder). MATPOWER 8 builds the OPF
%    model with its object-oriented code (MP-Core) by default; the option
%    'exp.use_legacy_core', 1 selects its older code from MATPOWER 7, which solves the same
%    problem and computes the derivatives faster. MATPOWER evaluates the functions and
%    derivatives in MATLAB code, so OPFSOLVE is faster still.
if exist('runopf', 'file') == 2
    have_feature('all', 'clear_cache');            % in case MATPOWER looked for IPOPT before
    mpopt = mpoption('opf.ac.solver', 'IPOPT', 'verbose', 0, 'out.all', 0);
    if exist('have_feature_mp_core', 'file') == 2 && have_feature('mp_core')
        variants = {0, 'default model code (MP-Core)'; 1, 'legacy model code'};
    else
        variants = {[], 'MATPOWER before version 8'};   % only the old code exists
    end
    casefile = fullfile(cases, 'case2869pegase.m');
    for k = 1:size(variants, 1)
        if ~isempty(variants{k, 1})
            mpopt = mpoption(mpopt, 'exp.use_legacy_core', variants{k, 1});
        end
        t = tic;
        r = runopf(casefile, mpopt);
        t = toc(t);
        status = 'solved';
        if ~r.success
            status = 'not solved';
        end
        fprintf('MATPOWER runopf, IPOPT + ParLDL, %-29s %s in %5.2f s, %3d iterations, cost %.2f $/h\n', ...
                [variants{k, 2} ':'], status, t, r.raw.output.iterations, r.f);
    end
    fprintf('(runopf used %s; opfsolve above: %.2f s, cost %.2f $/h)\n', which('ipopt'), res.et, res.f);
else
    fprintf('MATPOWER is not on the path: part 4 (runopf with this Ipopt) skipped.\n');
end
