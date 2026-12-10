function res = opfsolve(casefile, opts)
%OPFSOLVE  AC optimal power flow of a MATPOWER case (ParIPM or Ipopt, with the ParLDL solver).
%   RES = OPFSOLVE(CASEFILE)
%   RES = OPFSOLVE(CASEFILE, OPTS)
%
%   CASEFILE  path of a MATPOWER case file ('C:\cases\case9.m'), or the name of a case
%             file on the MATLAB path ('case9'). With MATPOWER installed it may also be a
%             MATPOWER case struct, or a case file whose MATLAB code computes the data
%             (most distribution cases); these are first saved as a plain data file with
%             MATPOWER's SAVECASE.
%   OPTS      struct with any of the fields (defaults in brackets)
%     nlp_solver   nonlinear solver: 'paripm' ['paripm'] = ParIPM, the package's own parallel
%                  interior point solver (Ipopt takes over a solve that ParIPM ends with an
%                  error), or 'ipopt' = Ipopt 3.14 (the default before version 1.3; the same
%                  kind of method, less robust from poor starting points, slower on large cases)
%     solver       Ipopt linear solver (nlp_solver 'ipopt'): 'parldl' ['parldl'], 'ma57',
%                  'ma27', 'mumps' (ParIPM always uses ParLDL)
%     threads      number of threads [0 = all logical processors]
%     max_iter     iteration limit [1000]
%     max_time     time limit in seconds [1200] (Ipopt: max_cpu_time; ParIPM: wall-clock time)
%     tol          tolerance [1e-6]
%     thermal      branch flow limits (RATE_A) as constraints [true]
%     angle_limits branch angle-difference limits (ANGMIN, ANGMAX) as constraints, as in
%                  MATPOWER [true]
%     openmp       parallel function evaluation (same results as sequential) [true]
%     full_flow    the application's multi-step flow (feasibility steps, controls) [false]
%     verbose      0 nothing, 1 one summary line, 2 the solver's iterations [1]
%     print_level  the solver's print level for verbose = 2 and the log file [5]
%     ipopt        struct of further Ipopt options, e.g. struct('mu_strategy','monotone')
%                  (nlp_solver 'ipopt'; not used by ParIPM)
%     paripm       struct of further ParIPM options, e.g. struct('fallback','none')
%                  (the names are listed in the user manual)
%     out          work folder for the log and option files [tempdir/opfsolve_<case>]
%     write_files  also write the application's files opfsol_states.txt, opfsol_cases.raw [false]
%
%   RES fields
%     success      true if an optimal point was found (status 0)
%     status       return status in Ipopt's terms (0 Solve_Succeeded, 1 Solved_To_Acceptable_Level,
%                  2 Infeasible_Problem_Detected, -1 Maximum_Iterations_Exceeded, ...)
%     status_text  the status as text
%     nlp_solver   the solver that computed the result: 'ipopt' or 'paripm'
%     f            objective, total generation cost ($/h)
%     iterations   iterations of the solver
%     et, time_read, time_solve   elapsed time in seconds (total, reading, solving = model + solver)
%     time_model, time_solver, time_output   parts in seconds: building the model, the nonlinear
%                  solver (ParIPM or Ipopt), the solution tables and result files
%     baseMVA      of the case file
%     bus          bus table, MATPOWER columns 1-13 with VM, VA (degrees) of the solution,
%                  column 14 LAM_P ($/MWh) and 15 LAM_Q ($/MVArh)
%     gen          generator table, MATPOWER columns 1-10 with PG, QG (MW, MVAr) and VG of
%                  the solution; generators out of service have PG = QG = 0
%     branch       branch table, MATPOWER columns 1-13, columns 14-17 PF, QF, PT, QT (MW, MVAr
%                  at the from and to end)
%     gencost      generator cost table of the case
%     casefile, work_folder, log_file, warnings
%
%   The rows are in the order of the case file, and the column positions are those of
%   MATPOWER (e.g. define_constants: VM = 8, VA = 9, LAM_P = 14, PG = 2, PF = 14).
%
%   Examples
%     res = opfsolve('case9');
%     fprintf('cost %.2f $/h, LMP range %.2f - %.2f $/MWh\n', res.f, min(res.bus(:,14)), max(res.bus(:,14)));
%     res = opfsolve('case9241pegase', struct('nlp_solver', 'ipopt'));     % solved with Ipopt
%
%   See also IPOPT, PARLDL_SOLVE, PARLDL.
%
%   ParLDL-OPF Licence (LICENSE.txt): free for academic and non-commercial use; commercial use
%   needs a licence agreement.

if nargin < 2 || isempty(opts)
    opts = struct();
end
if ~isstruct(opts)
    error('opfsolve:opts', 'OPTS must be a struct.');
end

[file, name, tmpfile] = case_file(casefile);
cleanup = onCleanup(@() delete_if(tmpfile));

if ~isfield(opts, 'out') || isempty(opts.out)
    opts.out = fullfile(tempdir, ['opfsolve_' name]);
end
res = opfsolve_mex(file, opts);
end

function [file, name, tmpfile] = case_file(c)
tmpfile = '';
if isstruct(c)
    need_matpower();
    tmpfile = temp_case_file();
    savecase(tmpfile, c);
    file = tmpfile;
    name = 'struct';
    return
end
if ~ischar(c) && ~(isstring(c) && isscalar(c))
    error('opfsolve:case', 'CASEFILE must be a file name or a MATPOWER case struct.');
end
c = char(c);
[~, name, ext] = fileparts(c);
if isempty(ext)
    c = [c '.m'];
end
if exist(c, 'file') == 2 && ~isempty(fileparts(c))
    file = c;
else
    w = which(c);
    if isempty(w)
        if exist(c, 'file') == 2
            w = c;
        else
            error('opfsolve:case', 'Case file %s not found.', c);
        end
    end
    file = w;
end
f = dir(file);
if ~isempty(f)
    file = fullfile(f.folder, f.name);
end
% a case file whose MATLAB code computes the data: saved as plain data with MATPOWER
if has_code(file)
    if exist('loadcase', 'file') == 2 && exist('savecase', 'file') == 2
        tmpfile = temp_case_file();
        savecase(tmpfile, loadcase(file));
        file = tmpfile;
    end
end
end

function tf = has_code(file)
% true if the file has statements (other than table assignments) after the function line
txt = fileread(file);
lines = regexp(txt, '\r?\n', 'split');
tf = false;
intable = false;
for k = 1:numel(lines)
    s = strtrim(regexprep(lines{k}, '%.*$', ''));
    if isempty(s) || startsWith(s, 'function')
        continue
    end
    if intable
        if table_end(s)
            intable = false;
        end
        continue
    end
    if ~isempty(regexp(s, '^mpc\.\w+\s*=\s*[\[\{]', 'once'))
        intable = ~table_end(s);
        continue
    end
    if ~isempty(regexp(s, '^mpc\.(version|baseMVA)\s*=\s*[''\d.]+[^;]*;?$', 'once')) && ...
            isempty(regexp(s, '[\*/\+]', 'once'))
        continue
    end
    if strcmp(s, 'return') || strcmp(s, 'end')
        continue
    end
    tf = true;
    return
end
end

function f = temp_case_file()
% a temporary case file whose name is a valid function name (SAVECASE writes other names under
% a changed name; Octave's TEMPNAME contains a hyphen)
[~, name] = fileparts(tempname);
f = fullfile(tempdir, ['opfcase_' regexprep(name, '\W', '_') '.m']);
end

function tf = table_end(s)
tf = ~isempty(strfind(s, '];')) || ~isempty(strfind(s, '};'));     % (Octave has no CONTAINS)
end

function need_matpower()
if exist('savecase', 'file') ~= 2
    error('opfsolve:matpower', 'A MATPOWER case struct needs MATPOWER (savecase) on the MATLAB path.');
end
end

function delete_if(f)
if ~isempty(f) && exist(f, 'file') == 2
    delete(f);
end
end
