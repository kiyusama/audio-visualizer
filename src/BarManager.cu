#include "BarManager.cuh"
#include "DataBinner.cuh"
#include <algorithm>
#include <cmath>
#include <cufft.h>
#include <iostream>
#include <thrust/device_ptr.h>
#include <thrust/reduce.h>
#include <thrust/transform.h>
#include <vector>

BarManager::BarManager(int numBars, int bufferSize, int sampleRate, int height)
    : numBars(numBars), bufferSize(bufferSize), sampleRate(sampleRate),
      height(height), powerCalculator(bufferSize),
      dataBinner(numBars, bufferSize, sampleRate),
      dDecibels(bufferSize / 2 + 1), hMeans(numBars) {

  blockSize = 256;
  gridSize = (bufferSize / 2 + 1 + blockSize - 1) / blockSize;
}

// dBを0-1に正規化するオペレータ
struct Normalize {
  float dBMin, dBMax;
  __host__ __device__ float operator()(float x) const {
    return (x - dBMin) / (dBMax - dBMin);
  }
};

void BarManager::toBarHeight(cufftComplex *dOutput, std::vector<int> &bars) {

  // power spectrumに変換
  powerCalculator.toPower(dOutput);

  // ビンニングしてまとめる
  dataBinner.applyBinning(powerCalculator.getPowers());

  // 0-1に正規化
  //  thrust::transform(dDecibels.begin(), dDecibels.end(), dDecibels.begin(),
  //                   Normalize{dBMin, dBMax});

  // 0-1に正規化
  constexpr float min = -60;
  for (auto &iter : hMeans) {
    iter = fmaxf(iter, min);
    iter = (iter - min) / -min;
  }

  // バーの高さへ変換
  std::transform(hMeans.begin(), hMeans.end(), bars.begin(),
                 [this](float x) { return x * height; });
}
