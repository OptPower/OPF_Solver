/* ParLDL -- a parallel multifrontal LDL^T solver for sparse symmetric
 * indefinite systems, written for the KKT systems of interior point methods.
 *
 *   A = P^T S^-1 (L D L^T) S^-1 P        D has 1x1 and 2x2 blocks
 *
 * Features
 *   - threshold partial pivoting (Bunch-Kaufman / Duff-Reid 1x1 and 2x2
 *     pivots) with delayed pivots, so the inertia is the true inertia;
 *   - AMD and nested dissection orderings, chosen by a parallel cost model;
 *   - relaxed supernodes with a static storage layout that is reused for
 *     every factorization having the same sparsity pattern;
 *   - OpenMP task parallelism over the assembly tree for both the
 *     factorization and the triangular solves;
 *   - for a given ordering the results are bitwise identical for any number
 *     of threads (with PARLDL_ORDER_AUTO the choice between AMD and nested
 *     dissection takes the number of threads into account).
 *
 * The matrix is passed either as one triangle in compressed column (or,
 * equivalently, compressed row) form with 0-based indices, or as a list of
 * coordinates.  Entries may come in any order, may be in either triangle,
 * and duplicates are summed.
 */
#ifndef PARLDL_H
#define PARLDL_H

#ifdef __cplusplus
extern "C" {
#endif

typedef struct parldl_solver parldl_solver;

enum {
   PARLDL_ORDER_AUTO  = 0, /* AMD; if that fills a lot, also METIS, and the
                              one with the smaller modelled time is kept     */
   PARLDL_ORDER_AMD   = 1,
   PARLDL_ORDER_METIS = 2,
   PARLDL_ORDER_USER  = 3  /* use the permutation given in user_perm         */
};

enum {
   PARLDL_SCALE_NONE = 0,
   PARLDL_SCALE_RUIZ = 1   /* iterative infinity-norm equilibration          */
};

/* return codes */
enum {
   PARLDL_OK            = 0,
   PARLDL_SINGULAR      = 1,  /* factorization done, matrix is rank deficient */
   PARLDL_ERR_ARG       = -1,
   PARLDL_ERR_MEMORY    = -2,
   PARLDL_ERR_STATE     = -3, /* call order violated                          */
   PARLDL_ERR_ORDERING  = -4
};

typedef struct parldl_options
{
   int    num_threads;     /* 0: omp_get_max_threads() of the caller           */
   int    ordering;        /* PARLDL_ORDER_*                                  */
   int    scaling;         /* PARLDL_SCALE_*                                  */
   int    scaling_iter;    /* maximum number of equilibration sweeps          */
   double pivtol;          /* threshold u in [0,0.5] for pivot acceptance     */
   double small;           /* |pivot| below this is treated as zero           */
   double merge_overhead;  /* per-front overhead (in flops) used when deciding
                              whether to amalgamate a child into its parent  */
   int    merge_nemin;     /* always merge if both nodes have fewer pivots    */
   int    panel;           /* panel width of the dense factorization          */
   double par_min_flops;   /* run sequentially below this many flops          */
   double task_grain;      /* a subtree task holds at most 1/task_grain of
                              the work (independent of the thread count)     */
   double order_bias;      /* auto ordering: prefer METIS if its modelled
                              time is below order_bias * (AMD time)          */
   double metis_min_fill;  /* auto ordering: METIS is tried only if AMD gives
                              nnz(L) > metis_min_fill * nnz(A)               */
   int    pair_zero_diag;  /* 1: order each zero-diagonal row right behind a
                              neighbour so that it can be pivoted on (KKT)   */
   const int* user_perm;   /* for PARLDL_ORDER_USER: perm[new] = old          */
   int    print_level;     /* 0 silent, 1 summary of analyse, 2 per factor    */
} parldl_options;

typedef struct parldl_info
{
   /* analyse */
   int       n;
   long long nnz_a;          /* entries of the pattern, duplicates merged     */
   long long nnz_l;          /* predicted entries of L (including zeros that
                                relaxed supernodes store explicitly)          */
   double    flops;          /* predicted multiply-adds of the factorization  */
   int       num_supernodes;
   int       max_front;      /* largest frontal matrix (predicted)            */
   int       ordering_used;  /* PARLDL_ORDER_AMD or PARLDL_ORDER_METIS        */
   int       num_tasks;      /* independent subtrees handed to the threads    */
   int       num_threads;    /* threads actually used                         */
   double    crit_path_frac; /* share of the flops on the longest tree path   */
   double    time_analyse;
   /* last factorization */
   int       num_neg;        /* negative eigenvalues                          */
   int       num_zero;       /* zero pivots (rank deficiency)                 */
   int       num_two;        /* 2x2 pivots                                    */
   int       num_forced;     /* pivots that failed the threshold test and were
                                accepted (only in the root front)             */
   double    max_l;          /* largest |L_ij| of the factor (stability of the
                                pivots: at most 1/pivtol when none is forced) */
   int       num_delayed;    /* pivots delayed to an ancestor                 */
   int       max_front_fact; /* largest front met (delays enlarge fronts)     */
   long long nnz_l_fact;     /* entries of L actually stored                  */
   double    time_factor;    /* everything, including time_scale              */
   double    time_scale;     /* summing duplicates and scaling                */
   int       scale_sweeps;   /* equilibration sweeps of the last factorization */
   /* last solve */
   double    time_solve;
   /* totals */
   long long num_factor;
   long long num_solve;
   double    total_time_factor;
   double    total_time_solve;
} parldl_info;

void parldl_default_options(parldl_options* opt);

parldl_solver* parldl_create(void);
void parldl_destroy(parldl_solver* s);

/* Symbolic analysis.  colptr has n+1 entries, rowind colptr[n] entries.
 * values may be NULL; if given they are used to recognise zero diagonal
 * entries (see pair_zero_diag). */
int parldl_analyse(parldl_solver* s, int n, const int* colptr,
                   const int* rowind, const double* values,
                   const parldl_options* opt);

/* The same for a matrix given by its nz coordinates (rows[k], cols[k]); the
 * indices start at base (0 or 1). */
int parldl_analyse_coord(parldl_solver* s, int n, int nz, const int* rows,
                         const int* cols, int base, const double* values,
                         const parldl_options* opt);

/* Numerical factorization; values are in the order of the analysed pattern.
 * Only pivtol, small, scaling, scaling_iter, panel and print_level of opt are
 * used here (opt may be NULL to keep the options given to parldl_analyse). */
int parldl_factor(parldl_solver* s, const double* values,
                  const parldl_options* opt);

/* Solve A X = B for nrhs right hand sides; b is n-by-nrhs, column major,
 * and is overwritten by the solution. */
int parldl_solve(parldl_solver* s, int nrhs, double* b);

void parldl_get_info(const parldl_solver* s, parldl_info* info);

/* Permutation used: perm[new] = old (n entries). */
int parldl_get_perm(const parldl_solver* s, int* perm);

const char* parldl_version(void);

#ifdef __cplusplus
}
#endif
#endif
