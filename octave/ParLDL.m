classdef ParLDL < handle
%PARLDL  LDL' factorization of a sparse symmetric (indefinite) matrix with ParLDL.
%   F = PARLDL(A)          analyses and factorizes the symmetric matrix A
%   F = PARLDL(A, OPTS)    with options (struct):
%       ordering      'auto' (default), 'amd' or 'metis'
%       threads       number of threads (default 0 = all logical processors)
%       scaling       true (default): iterative equilibration; false: none
%       pivtol        pivot threshold in [0, 0.5] (default 0.01; larger: more stable,
%                     smaller: less fill)
%       print_level   0 (default), 1 analysis summary, 2 also every factorization
%
%   X = F \ B              solves A X = B (B full, one or more columns)
%   X = solve(F, B)        the same
%   refactor(F, A2)        factorizes A2, which must have the sparsity pattern of A
%                          (reuses the analysis; much faster than a new PARLDL)
%   [npos, nneg, nzero] = inertia(F)   inertia of the last factorization
%   S = info(F)            statistics (sizes, nnz(L), flops, timings, inertia, ...)
%   delete(F) or clear F   frees the factorization
%
%   A must be symmetric. If it has entries in both strict triangles, only the lower
%   triangle is read; a matrix given by one triangle only (TRIL(A) or TRIU(A)) is also
%   accepted. Full matrices are accepted and converted.
%
%   ParLDL uses threshold pivoting with 1x1 and 2x2 pivots, so the inertia (numbers of
%   positive, negative and zero eigenvalues) is exact; this is what interior point
%   methods need for their KKT systems.
%
%   Example
%     n = 1000; e = ones(n,1);
%     H = spdiags([-e 2*e -e], -1:1, n, n); C = sparse(1:10, 1:10, 1, 10, n);
%     K = [H C'; C sparse(10,10)];             % KKT matrix: n positive, 10 negative eigenvalues
%     F = ParLDL(K);
%     b = rand(n+10, 1); x = F \ b;  norm(K*x - b)
%     [p, q, z] = inertia(F)
%
%   See also PARLDL_SOLVE.
%
%   ParLDL-OPF Licence (LICENSE.txt): free for academic and non-commercial use; commercial use
%   needs a licence agreement.

    properties (SetAccess = private)
        n = 0;              % order of the matrix
    end
    properties (Access = private)
        h = uint64(0);      % handle of the MEX gateway
    end

    methods
        function F = ParLDL(A, opts)
            if nargin < 2
                opts = struct();
            end
            if ~issparse(A)
                A = sparse(A);
            end
            F.h = parldl_mex('create', A, opts);
            F.n = size(A, 1);
        end

        function refactor(F, A)
            if ~issparse(A)
                A = sparse(A);
            end
            parldl_mex('factor', F.h, A);
        end

        function X = solve(F, B)
            if issparse(B)
                B = full(B);
            end
            X = parldl_mex('solve', F.h, double(B));
        end

        function X = mldivide(F, B)
            X = solve(F, B);
        end

        function [npos, nneg, nzero] = inertia(F)
            s = parldl_mex('info', F.h);
            npos = s.num_pos;
            nneg = s.num_neg;
            nzero = s.num_zero;
            if nargout <= 1
                npos = [npos, nneg, nzero];
            end
        end

        function s = info(F)
            s = parldl_mex('info', F.h);
        end

        function delete(F)
            if F.h ~= 0
                try
                    parldl_mex('destroy', F.h);
                catch
                end
                F.h = uint64(0);
            end
        end
    end

    methods (Static)
        function v = version()
            v = parldl_mex('version');
        end
    end
end
