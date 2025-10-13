#include "Recorder.hpp"
#include "Renderer.hpp"
#include "SignalFacade.cuh"

SignalFacade::SignalFacade(int bufferSize, int sampleRate, int numBars,
                           int width, int height)
    : recorder(bufferSize, sampleRate), windowFunction(bufferSize),
      barManager(numBars, bufferSize, sampleRate, height),
      renderer(width, height), bufferSize(bufferSize), sampleRate(sampleRate),
      numBars(numBars), hInput(bufferSize), bars(numBars) {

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
  toBar();

  std::cout << bars[25] << std::endl;
}

void SignalFacade::window() {
  // 窓関数かけ合わせ
  windowFunction.mulWindow(dInput);
}

void SignalFacade::fourier() {
  // fft実行
  cufftExecR2C(plan, dInput, dOutput);
}

void SignalFacade::toBar() {
  // バーの高さに変換
  barManager.toBarHeight(dOutput, bars);
}
