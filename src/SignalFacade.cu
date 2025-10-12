#include "SignalFacade.cuh"

SignalFacade::SignalFacade(int bufferSize)
    : hInput(bufferSize), hOutput(bufferSize / 2 + 1) {
  cufftPlan1d(&plan, bufferSize, CUFFT_R2C, 1);
  cudaMalloc((void **)&dInput, sizeof(float) * bufferSize);
  cudaMalloc((void **)&dOutput, sizeof(cufftComplex) * (bufferSize / 2 + 1));
}

SignalFacade::~SignalFacade() {
  cufftDestroy(plan);
  cudaFree(dInput);
  cudaFree(dOutput);
}
