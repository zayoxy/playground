#include "tools.cuh"
#include <cstdio>
#include <cstdlib>

__global__ void cuda_hello() { printf("Hello World from GPU!\n"); }

__global__ void vec_add(int *out, const int *a, const int *b, size_t size) {
  size_t idx = blockIdx.x * blockDim.x + threadIdx.x;
  if (idx < size) {
    out[idx] = a[idx] + b[idx];
  }
}

int main() {
  // cuda_hello<<<1, 1>>>();

  // Vector pointer on host (CPU)
  int *a, *b, *out;

  // Vector pointer on Device (GPU)
  int *device_a, *device_b, *device_out;

  const size_t N = 500'000'000;
  const size_t sizeofN = N * sizeof(int);
  printf("Will allocate %.2f GiB of RAM on host and %.2f GiB on device.\n",
         3.0 * sizeofN / (1024 * 1024 * 1024),
         3.0 * sizeofN / (1024 * 1024 * 1024));

  // Allocation host
  a = new int[N];
  b = new int[N];
  out = new int[N];
  for (size_t i = 0; i < N; i++) {
    a[i] = i + 1;
    b[i] = i + 1;
  }

  // Allocation device
  CUDA_CHECK(cudaMalloc((void **)&device_a, sizeofN));
  CUDA_CHECK(cudaMalloc((void **)&device_b, sizeofN));
  CUDA_CHECK(cudaMalloc((void **)&device_out, sizeofN));

  // Copy input on gpu side
  CUDA_CHECK(cudaMemcpy(device_a, a, sizeofN, cudaMemcpyHostToDevice));
  CUDA_CHECK(cudaMemcpy(device_b, b, sizeofN, cudaMemcpyHostToDevice));

  // We don't need to copy the output array, since it will be overwritten by
  // CUDA computation.
  // cudaMemcpy(device_out, out, sizeofN, cudaMemcpyHostToDevice);

  // Standard CUDA kernel launch parameters
  // https://www.geeksforgeeks.org/cpp/launching-a-kernel-in-cuda/
  const unsigned int threads_per_block = 256;
  const unsigned int blocks = (N + threads_per_block - 1) / threads_per_block;

  vec_add<<<blocks, threads_per_block>>>(device_out, device_a, device_b, N);

  // Get the result from device to host
  CUDA_CHECK(cudaMemcpy(out, device_out, sizeofN, cudaMemcpyDeviceToHost));

  const int PRINT_COUNT = 50;
  printf("Printing first %d elements of the result:\n", PRINT_COUNT);

  for (size_t i = 0; i < PRINT_COUNT && i < N; i++) {
    printf("%d ", out[i]);
  }
  printf("\n");

  // Assert that the result is correct
  bool correct = assert_vec_equal(out, a, b, N);

  // Cleaning
  delete[] a;
  delete[] b;
  delete[] out;
  CUDA_CHECK(cudaFree(device_a));
  CUDA_CHECK(cudaFree(device_b));
  CUDA_CHECK(cudaFree(device_out));

  return correct ? EXIT_SUCCESS : EXIT_FAILURE;
}
