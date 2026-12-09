#include <cstdio>
#include <cuda_runtime.h>

// --- https://stackoverflow.com/a/14038590 ---
#define CUDA_CHECK(ans)                                                        \
  {                                                                            \
    gpuAssert((ans), __FILE__, __LINE__);                                      \
  }

inline void gpuAssert(cudaError_t code, const char *file, int line,
                      bool abort = true) {
  if (code != cudaSuccess) {
    fprintf(stderr, "GPUassert: %s %s %d\n", cudaGetErrorString(code), file,
            line);
    if (abort)
      exit(code);
  }
}
// -----------------------------------

inline bool assert_vec_equal(const int *out, const int *a, const int *b, size_t size) {
  bool correct = true;

  for (size_t i = 0; i < size; i++) {
    if (out[i] != a[i] + b[i]) {
      printf("Error at index %zu: expected %d, got %d\n", i, a[i] + b[i],
             out[i]);
      correct = false;
      break;
    }
  }

  if (correct) {
    printf("All %zu elements are correct.\n", size);
  }

  return correct;
}
