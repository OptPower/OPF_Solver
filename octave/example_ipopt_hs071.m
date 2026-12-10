%EXAMPLE_IPOPT_HS071  Ipopt from MATLAB or Octave: Hock-Schittkowski problem 71.
%
%   min  x1*x4*(x1 + x2 + x3) + x3
%   s.t. x1*x2*x3*x4 >= 25
%        x1^2 + x2^2 + x3^2 + x4^2 = 40
%        1 <= x1, x2, x3, x4 <= 5
%
%   Solution: x = [1.00000000; 4.74299963; 3.82114998; 1.37940829], f = 17.0140173

x0 = [1; 5; 5; 1];

funcs.objective         = @(x) x(1)*x(4)*sum(x(1:3)) + x(3);
funcs.gradient          = @(x) [x(1)*x(4) + x(4)*sum(x(1:3));
                                x(1)*x(4);
                                x(1)*x(4) + 1;
                                x(1)*sum(x(1:3))];
funcs.constraints       = @(x) [prod(x); sum(x.^2)];
funcs.jacobian          = @(x) sparse([prod(x)./x'; 2*x']);
funcs.jacobianstructure = @() sparse(ones(2, 4));
% lower triangle of sigma*Hf + lambda(1)*Hc1 + lambda(2)*Hc2 (an anonymous function, so that
% the script also runs in Octave, which has no functions at the end of scripts)
funcs.hessian           = @(x, sigma, lambda) sparse(tril( ...
    sigma * [2*x(4)             0      0   0;
             x(4)               0      0   0;
             x(4)               0      0   0;
             2*x(1)+x(2)+x(3)   x(1)   x(1) 0] + ...
    lambda(1) * [0          0          0          0;
                 x(3)*x(4)  0          0          0;
                 x(2)*x(4)  x(1)*x(4)  0          0;
                 x(2)*x(3)  x(1)*x(3)  x(1)*x(2)  0] + ...
    lambda(2) * diag([2 2 2 2])));
funcs.hessianstructure  = @() sparse(tril(ones(4)));
funcs.iterfunc          = @(iter, f, info) true;      % return false to stop

options.lb = ones(4, 1);
options.ub = 5 * ones(4, 1);
options.cl = [25; 40];
options.cu = [Inf; 40];
options.ipopt.linear_solver = 'parldl';                % the default of this release
options.ipopt.tol = 1e-8;
options.ipopt.print_level = 5;

[x, info] = ipopt(x0, funcs, options);

fprintf('\nstatus %d (%s), %d iterations\n', info.status, info.status_text, info.iter);
fprintf('x = [%.8f %.8f %.8f %.8f], f = %.7f\n', x, funcs.objective(x));
fprintf('constraint multipliers: [%.6f %.6f]\n', info.lambda);
