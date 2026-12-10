function [x, info] = ipopt_auxdata(x0, funcs, options)
%IPOPT_AUXDATA  IPOPT with OPTIONS.auxdata passed to the functions.
%   [X, INFO] = IPOPT_AUXDATA(X0, FUNCS, OPTIONS) is the calling form of the classic Ipopt
%   MATLAB interface for problem data in OPTIONS.auxdata: every function in FUNCS gets the
%   auxdata as an extra last argument (objective(x, auxdata), jacobianstructure(auxdata),
%   hessian(x, sigma, lambda, auxdata), ...).
%
%   This package's IPOPT passes OPTIONS.auxdata to the functions itself, so this is the same
%   as IPOPT(X0, FUNCS, OPTIONS). The file exists for programs that call IPOPT_AUXDATA, such as
%   MATPOWER: with this folder on the path, MATPOWER's
%       runopf(mpc, mpoption('opf.ac.solver', 'IPOPT'))
%   solves with this Ipopt and the ParLDL linear solver. (MATPOWER uses IPOPT only if
%   IPOPT_AUXDATA is found for Ipopt 3.11 and later; in a session where MATPOWER had already
%   looked for IPOPT before the path was set, call have_feature('all', 'clear_cache') once.)
%
%   See also IPOPT.
%
%   ParLDL-OPF Licence (LICENSE.txt): free for academic and non-commercial use; commercial use
%   needs a licence agreement.
[x, info] = ipopt(x0, funcs, options);
end
