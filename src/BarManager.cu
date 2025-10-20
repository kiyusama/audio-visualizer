#include "BarManager.cuh"
#include "DataBinner.cuh"
#include <algorithm>
#include <cmath>
#include <cufft.h>
#include <thrust/device_ptr.h>
#include <thrust/host_vector.h>
#include <thrust/reduce.h>
#include <thrust/transform.h>
#include <vector>

BarManager::BarManager(int numBars, int bufferSize, int sampleRate, int height)
    : numBars(numBars), bufferSize(bufferSize), sampleRate(sampleRate),
      height(height), dBins(numBars), powerCalculator(bufferSize),
      dataBinner(numBars, bufferSize, sampleRate) {

  blockSize = 256;
  gridSize = (numBars + blockSize - 1) / blockSize;
}

__global__ void toDecibelKernel(float *dBins) {

  int idx = blockIdx.x * blockDim.x + threadIdx.x;

  dBins[idx] = 10.0f * log10f(dBins[idx]);
}

void BarManager::toDecibel(float *dBins) {

  toDecibelKernel<<<gridSize, blockSize>>>(dBins);
}

void BarManager::toBarHeight(cufftComplex *dOutput, std::vector<int> &bars) {

  // power spectrumに変換
  powerCalculator.toPower(dOutput);

  // ビンニングしてまとめる
  dataBinner.applyBinning(powerCalculator.getPowers(), dBins);

  // kernel関数に渡すため生のポインタを取り出す
  float *raw_ptr = thrust::raw_pointer_cast(dBins.data());
  // decibelに変換
  toDecibel(raw_ptr);

  // test用
  thrust::host_vector<float> hBins(numBars);
  hBins = dBins;

  // 0-1に正規化
  constexpr float min = -120;
  for (auto &iter : hBins) {
    iter = fmaxf(iter, min);
    iter = (iter - min) / -min;
  }

  // バーの高さへ変換
  std::transform(hBins.begin(), hBins.end(), bars.begin(),
                 [this](float x) { return x * height; });
}
