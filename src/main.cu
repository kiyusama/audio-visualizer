#include "Recorder.hpp"
#include "SignalFacade.cuh"
#include <iostream>

int main() {
  constexpr int BUFFER_SIZE = 1024;

  Recorder recorder(BUFFER_SIZE);
  SignalFacade signalFacede(BUFFER_SIZE);

  while (true) {
    recorder.read(hInput);

    // GPUに転送
    cudaMemcpy(dInput, hInput.data(), sizeof(float) * N,
               cudaMemcpyHostToDevice);

    // fft実行
    cufftExecR2C(plan, dInput, dOutput);

    // GPUに転送
    cudaMemcpy(hOutput.data(), dOutput, sizeof(cufftComplex) * (N / 2 + 1),
               cudaMemcpyDeviceToHost);

    std::cout << hOutput[N / 2].x << std::endl;
  }
}
