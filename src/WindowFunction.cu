#include "WindowFunction.cuh"
#include <cuda_runtime.h>
#include <math_constants.h>

WindowFunction::WindowFunction(int bufferSize) : bufferSize(bufferSize) {

  blockSize = 256;
  gridSize = (bufferSize + blockSize - 1) / blockSize;

  cudaMalloc((void **)&hanWindow, sizeof(float) * bufferSize);

  setupHan();
}

WindowFunction::~WindowFunction() { cudaFree(hanWindow); }

__global__ void setupHanKernel(float *hanWindow, int bufferSize) {
  int idx = blockIdx.x * blockDim.x + threadIdx.x;
  if (idx >= bufferSize)
    return;

  hanWindow[idx] =
      0.5f * (1.0f - cosf(2.0f * CUDART_PI_F * idx / (bufferSize - 1)));
}

void WindowFunction::setupHan() {
  setupHanKernel<<<gridSize, blockSize>>>(hanWindow, bufferSize);
}

__global__ void mulWindowKernel(float *dInput, float *hanWindow,
                                int bufferSize) {
  int idx = blockIdx.x * blockDim.x + threadIdx.x;
  if (idx >= bufferSize)
    return;

  dInput[idx] *= hanWindow[idx];
}

void WindowFunction::mulWindow(float *dInput) {
  mulWindowKernel<<<gridSize, blockSize>>>(dInput, hanWindow, bufferSize);
}
