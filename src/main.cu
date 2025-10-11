#include "Recorder.hpp"
#include <cufft.h>
#include <iostream>
#include <ostream>
#include <vector>

int main() {
  int N = 1024;

  Recorder recorder(N);

  cufftHandle plan;
  cufftPlan1d(&plan, N, CUFFT_R2C, 1);

  // GPU用出入力
  float *dInput;
  cufftComplex *dOutput;
  cudaMalloc((void **)&dInput, sizeof(float) * N);
  cudaMalloc((void **)&dOutput, sizeof(cufftComplex) * (N / 2 + 1));

  // CPU用出入力
  std::vector<float> hInput(N);
  std::vector<cufftComplex> hOutput(N / 2 + 1);

  // 録音用バッファ
  std::vector<int16_t> buffer(N);

  while (true) {
    recorder.read(buffer);

    // int16_tからfloatに変換
    for (int i = 0; i < N; ++i) {
      hInput[i] = (static_cast<float>(buffer[i]));
    }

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

  cufftDestroy(plan);
  cudaFree(dInput);
  cudaFree(dOutput);
}
