#include "Recorder.hpp"
#include "SignalFacade.cuh"
#include <iostream>

SignalFacade::SignalFacade(int bufferSize, int sampleRate, int numBars)
    : recorder(bufferSize, sampleRate), windowFunction(bufferSize),
      barManager(numBars, bufferSize, sampleRate), bufferSize(bufferSize),
      sampleRate(sampleRate), numBars(numBars), hInput(bufferSize),
      hOutput(bufferSize / 2 + 1) {

  cufftPlan1d(&plan, bufferSize, CUFFT_R2C, 1);
  cudaMalloc((void **)&dInput, sizeof(float) * bufferSize);
  cudaMalloc((void **)&dOutput, sizeof(cufftComplex) * (bufferSize / 2 + 1));
}

SignalFacade::~SignalFacade() {
  cufftDestroy(plan);
  cudaFree(dInput);
  cudaFree(dOutput);
}

void SignalFacade::soundToBar() {
  recorder.read(hInput);

  // GPUに転送
  cudaMemcpy(dInput, hInput.data(), sizeof(float) * bufferSize,
             cudaMemcpyHostToDevice);

  window();
  fourier();

  barManager.toDecibel(dOutput);

  // CPUに転送
  cudaMemcpy(hOutput.data(), dOutput,
             sizeof(cufftComplex) * (bufferSize / 2 + 1),
             cudaMemcpyDeviceToHost);

  //  std::cout << hOutput[bufferSize / 2].x << std::endl;
}

void SignalFacade::window() {
  // 窓関数かけ合わせ
  windowFunction.mulWindow(dInput);
}

void SignalFacade::fourier() {
  // fft実行
  cufftExecR2C(plan, dInput, dOutput);
}
