/* ParLDL example: factorize and solve a sparse symmetric indefinite (KKT) system.
 *
 *     K = [ H  C' ]     H: 2-D Laplacian on a k-by-k grid (n = k*k, positive definite)
 *         [ C  0  ]     C: p rows, each coupling two grid points
 *
 * K has n positive and p negative eigenvalues, which ParLDL reports as its inertia.
 * The right hand side is K*ones, so the solution is a vector of ones.
 *
 * Build (MinGW-w64, from this folder; see build_mingw.bat):
 *     gcc -O2 parldl_example.c -I../../include -L../../lib -lparldl -o parldl_example.exe
 * Run:   parldl_example [k] [threads]      (default k = 300)
 */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>

#include "parldl.h"

/* lower triangle of K in compressed column form */
static void build_kkt(int k, int p, double shift, int *n_out, int **colptr, int **rowind, double **val)
{
    const int n = k * k, N = n + p;
    int nz_max = 3 * n + 2 * p, nz = 0, j, c;
    int *cp = (int *)malloc((N + 1) * sizeof(int));
    int *ri = (int *)malloc(nz_max * sizeof(int));
    double *v = (double *)malloc(nz_max * sizeof(double));
    /* constraint r couples grid points a(r) = r*(n/p) and b(r) = a(r) + 1 */
    const int step = n / p;
    for (j = 0; j < N; j++)
    {
        cp[j] = nz;
        if (j < n)
        {
            const int x = j % k, y = j / k;
            ri[nz] = j; v[nz++] = 4.0 + shift;                 /* diagonal */
            if (x + 1 < k) { ri[nz] = j + 1; v[nz++] = -1.0; }  /* right neighbour */
            if (y + 1 < k) { ri[nz] = j + k; v[nz++] = -1.0; }  /* upper neighbour */
            for (c = 0; c < p; c++)                            /* C' entries in column j: rows n + c */
            {
                if (c * step == j) { ri[nz] = n + c; v[nz++] = 1.0; }
                if (c * step + 1 == j) { ri[nz] = n + c; v[nz++] = -1.0; }
            }
        }
        /* columns n .. N-1: zero block, nothing in the lower triangle */
    }
    cp[N] = nz;
    *n_out = N;
    *colptr = cp;
    *rowind = ri;
    *val = v;
}

/* y = K x with K given by its lower triangle */
static void sym_matvec(int N, const int *cp, const int *ri, const double *v, const double *x, double *y)
{
    int j, q;
    for (j = 0; j < N; j++)
        y[j] = 0.0;
    for (j = 0; j < N; j++)
        for (q = cp[j]; q < cp[j + 1]; q++)
        {
            const int i = ri[q];
            y[i] += v[q] * x[j];
            if (i != j)
                y[j] += v[q] * x[i];
        }
}

static int solve_and_check(parldl_solver *s, int N, const int *cp, const int *ri, const double *v, const char *what)
{
    double *x = (double *)malloc(N * sizeof(double));
    double *b = (double *)malloc(N * sizeof(double));
    double *r = (double *)malloc(N * sizeof(double));
    double err = 0.0, res = 0.0, bn = 0.0;
    int i, rc;
    parldl_info info;

    for (i = 0; i < N; i++)
        x[i] = 1.0;
    sym_matvec(N, cp, ri, v, x, b);            /* b = K * ones */
    for (i = 0; i < N; i++)
        x[i] = b[i];
    rc = parldl_solve(s, 1, x);                /* x = K \ b, in place */
    if (rc != PARLDL_OK)
    {
        fprintf(stderr, "parldl_solve failed: %d\n", rc);
        return 1;
    }
    sym_matvec(N, cp, ri, v, x, r);
    for (i = 0; i < N; i++)
    {
        err = fmax(err, fabs(x[i] - 1.0));
        res = fmax(res, fabs(r[i] - b[i]));
        bn = fmax(bn, fabs(b[i]));
    }
    parldl_get_info(s, &info);
    printf("%-10s inertia (+,-,0) = (%d, %d, %d), 2x2 pivots %d, factor %.3f s, solve %.4f s, "
           "|x - 1|max = %.1e, residual %.1e\n",
           what, info.n - info.num_neg - info.num_zero, info.num_neg, info.num_zero, info.num_two,
           info.time_factor, info.time_solve, err, res / bn);
    free(x);
    free(b);
    free(r);
    return 0;
}

int main(int argc, char **argv)
{
    const int k = argc > 1 ? atoi(argv[1]) : 300;
    const int p = k;                                  /* number of constraints */
    int N, *cp, *ri;
    double *v;
    parldl_options opt;
    parldl_info info;
    parldl_solver *s;
    int rc;

    build_kkt(k, p, 0.0, &N, &cp, &ri, &v);
    printf("%s: KKT matrix of order %d (%d grid points, %d constraints), %d entries in the lower triangle\n",
           parldl_version(), N, k * k, p, cp[N]);

    parldl_default_options(&opt);
    opt.num_threads = argc > 2 ? atoi(argv[2]) : 0;   /* 0: all logical processors */
    opt.pivtol = 0.01;                                 /* threshold for 1x1/2x2 pivots */

    s = parldl_create();
    rc = parldl_analyse(s, N, cp, ri, v, &opt);
    if (rc != PARLDL_OK)
    {
        fprintf(stderr, "parldl_analyse failed: %d\n", rc);
        return 1;
    }
    parldl_get_info(s, &info);
    printf("analyse: %s ordering, nnz(L) = %lld, %.2e flops, %d supernodes, %d threads, %.3f s\n",
           info.ordering_used == PARLDL_ORDER_METIS ? "METIS" : "AMD", info.nnz_l, info.flops, info.num_supernodes,
           info.num_threads, info.time_analyse);

    rc = parldl_factor(s, v, NULL);
    if (rc < 0)
    {
        fprintf(stderr, "parldl_factor failed: %d\n", rc);
        return 1;
    }
    if (solve_and_check(s, N, cp, ri, v, "first"))
        return 1;

    /* new values with the same pattern (as in every iteration of an interior point method):
       the analysis is reused, only the numerical factorization is repeated */
    free(cp);
    free(ri);
    free(v);
    build_kkt(k, p, 0.5, &N, &cp, &ri, &v);
    rc = parldl_factor(s, v, NULL);
    if (rc < 0)
    {
        fprintf(stderr, "parldl_factor failed: %d\n", rc);
        return 1;
    }
    if (solve_and_check(s, N, cp, ri, v, "refactor"))
        return 1;

    parldl_destroy(s);
    free(cp);
    free(ri);
    free(v);
    return 0;
}
