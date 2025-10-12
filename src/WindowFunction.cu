#include "WindowFunction.cuh"
#include <cuda_runtime.h>
#include <math_constants.h>

WindowFunction::WindowFunction(int bufferSize, float *dInput)
    : bufferSize(bufferSize) {

  blockSize = 256;
  gridSize = (bufferSize + blockSize - 1) / blockSize;

  cudaMalloc((void **)&hanWindow, sizeof(float) * bufferSize);

  setupHan(dInput);
}

__global__ void setupHanKernel(float *dInput, int bufferSize) {
  int idx = blockIdx.x * blockDim.x + threadIdx.x;

  dInput[idx] =
      0.5f * (1.0f - cosf(2.0f * CUDART_PI_F * idx / (bufferSize - 1)));
}

void WindowFunction::setupHan(float *dInput) {
  setupHanKernel<<<gridSize, blockSize>>>(dInput, bufferSize);
}
