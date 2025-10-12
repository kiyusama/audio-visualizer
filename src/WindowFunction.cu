#include "WindowFunction.cuh"

WindowFunction::WindowFunction(int bufferSize) {
  cudaMalloc((void **)&hanWindow, sizeof(float) * bufferSize);
}
