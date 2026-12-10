// OpenMP helpers for Ipopt's linear algebra (added for the ParLDL project, not part of Ipopt).
// Active only when the library is compiled with IPOPT_OMP_LINALG; otherwise the macros are
// empty and the code is the original serial code.
// All parallel loops are element-wise (each iteration writes its own entries), or reductions
// whose result does not depend on the order (min, max), or matrix-vector products that keep,
// for every output entry, the original order of the additions; results are therefore bitwise
// the same as those of the serial code, for any number of threads.
// Starting a parallel region costs microseconds, so short loops stay serial:
//   IPOPT_OMP_MIN_VEC  minimum vector length for parallel vector operations (default 100000)
//   IPOPT_OMP_MIN_NNZ  minimum number of nonzeros for parallel matrix operations (default 50000)
// (environment variables, read once; 0 = always parallel, a huge value = never).
#ifndef __IPOMP_HPP__
#define __IPOMP_HPP__

#ifdef IPOPT_OMP_LINALG
#include <omp.h>
#include <cstdlib>

namespace Ipopt
{
inline int OmpThreshold(
   const char* name,
   int         def
)
{
   const char* s = std::getenv(name);
   return s != NULL ? std::atoi(s) : def;
}

inline int OmpMinVec()
{
   static const int v = OmpThreshold("IPOPT_OMP_MIN_VEC", 100000);
   return v;
}

inline int OmpMinNnz()
{
   static const int v = OmpThreshold("IPOPT_OMP_MIN_NNZ", 50000);
   return v;
}
} // namespace Ipopt

namespace Ipopt
{
/* Storage of vector and matrix values: blocks of at least 16384 numbers that are freed are kept
 * (exact size, a few per size, at most 1 GB) and given out again, instead of being returned to the
 * operating system and zero-filled again on the next allocation (Windows frees large blocks with
 * VirtualFree). The blocks are ordinary new[] arrays, so delete[] may also be used for them. */
double* PoolAllocNumbers(
   int n
);
void PoolFreeNumbers(
   double* p,
   int     n
);
} // namespace Ipopt

#define IPOPT_OMP_PRAGMA_(x) _Pragma(#x)
/* parallel element-wise loop over n vector entries */
#define IPOPT_OMP_FOR(n) IPOPT_OMP_PRAGMA_(omp parallel for schedule(static) if((n) >= Ipopt::OmpMinVec()))
/* parallel loop over n matrix nonzeros */
#define IPOPT_OMP_FOR_NNZ(n) IPOPT_OMP_PRAGMA_(omp parallel for schedule(static) if((n) >= Ipopt::OmpMinNnz()))
/* parallel loop if cond holds */
#define IPOPT_OMP_FOR_IF(cond) IPOPT_OMP_PRAGMA_(omp parallel for schedule(static) if(cond))
#else
#define IPOPT_OMP_FOR(n)
#define IPOPT_OMP_FOR_NNZ(n)
#define IPOPT_OMP_FOR_IF(cond)
#endif

#endif
