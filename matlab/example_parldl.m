%EXAMPLE_PARLDL  ParLDL from MATLAB or Octave: solve a sparse symmetric indefinite (KKT) system.
%   Run from the release's matlab (or octave) folder, or add it to the path.

% KKT matrix K = [H C'; C 0]: H positive definite (2-D Laplacian), C has full row rank
k = 400;                                   % grid size: n = k^2 = 160000 unknowns
e = ones(k, 1);
T = spdiags([-e 2*e -e], -1:1, k, k);
H = kron(speye(k), T) + kron(T, speye(k));  % n-by-n, positive definite (= delsq(numgrid('S', k+2)))
n = size(H, 1);
p = 2000;                                  % constraints
a = 1 + (0:p-1) * floor((n - 1) / p);       % constraint i: x(a(i)) - x(a(i)+1)
C = sparse([1:p, 1:p], [a, a + 1], [ones(1, p), -ones(1, p)], p, n);
K = [H C'; C sparse(p, p)];
b = K * ones(n + p, 1);                    % exact solution: ones

fprintf('%s, matrix of order %d with %d nonzeros\n', ParLDL.version(), size(K, 1), nnz(K));

% 1) one call
tic; [x, info] = parldl_solve(K, b); t = toc;
fprintf('parldl_solve: %.3f s, error %.1e, inertia (+,-,0) = (%d, %d, %d)\n', t, norm(x - 1, inf), ...
        info.num_pos, info.num_neg, info.num_zero);

% 2) factorization object: several solves and refactorization with new values
F = ParLDL(K);                             % analyse + factorize
x1 = F \ b;                                % solve
K2 = K + blkdiag(0.1 * speye(n), sparse(p, p));   % same pattern, new values
refactor(F, K2);                           % reuses the analysis
x2 = F \ (K2 * ones(n + p, 1));
s = F.info();
fprintf('ParLDL object: nnz(L) = %d, ordering %s, %d threads; factor %.3f s, solve %.4f s, errors %.1e %.1e\n', ...
        s.nnz_l, s.ordering, s.num_threads, s.time_factor, s.time_solve, norm(x1 - 1, inf), norm(x2 - 1, inf));
[npos, nneg, nzero] = inertia(F);
fprintf('inertia of K2: %d positive, %d negative, %d zero (expected %d, %d, 0)\n', npos, nneg, nzero, n, p);

% 3) comparison with the backslash operator (MATLAB: LDL' with MA57 for symmetric indefinite
%    matrices; Octave: LU with UMFPACK)
if exist('OCTAVE_VERSION', 'builtin')
    env = 'Octave';
else
    env = 'MATLAB';
end
tic; x3 = K \ b; t3 = toc;
fprintf('%s backslash: %.3f s, error %.1e\n', env, t3, norm(x3 - 1, inf));
clear F                                    % frees the factorization
