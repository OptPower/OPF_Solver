function [x, info] = parldl_solve(A, b, opts)
%PARLDL_SOLVE  Solve A x = b for a sparse symmetric (indefinite) matrix A with ParLDL.
%   X = PARLDL_SOLVE(A, B)
%   X = PARLDL_SOLVE(A, B, OPTS)
%   [X, INFO] = PARLDL_SOLVE(...)  also returns statistics (inertia num_pos/num_neg/
%                                  num_zero, nnz_l, flops, timings, ...)
%
%   A is symmetric (lower triangle read if both triangles are given). B may have several
%   columns. OPTS as for PARLDL. For several right hand sides at different times, or for
%   matrices with the same pattern, use the PARLDL object, which keeps the factorization.
%
%   Example
%     n = 10000; e = ones(n, 1);
%     A = spdiags([-e 2*e -e], -1:1, n, n); A(1,1) = -1;   % indefinite
%     b = ones(size(A,1), 1);
%     [x, info] = parldl_solve(A, b); norm(A*x - b) / norm(b)
%
%   See also PARLDL.
%
%   ParLDL-OPF Licence (LICENSE.txt): free for academic and non-commercial use; commercial use
%   needs a licence agreement.
if nargin < 3
    opts = struct();
end
F = ParLDL(A, opts);
x = F \ b;
if nargout > 1
    info = F.info();
end
end
