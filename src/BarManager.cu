#include "BarManager.cuh"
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
      height(height), binningOffsets(numBars + 1),
      dDecibels(bufferSize / 2 + 1), hMeans(numBars) {

  blockSize = 256;
  gridSize = (bufferSize / 2 + 1 + blockSize - 1) / blockSize;

  setupBinningOffsets();
}

void BarManager::setupBinningOffsets() {
  // 可視化する周波数の最小値最大値
  constexpr float fMin = 20.0f;
  constexpr float fMax = 20000.0f;
  float dF = static_cast<float>(sampleRate) / static_cast<float>(bufferSize);

  for (int i = 0; i <= numBars; ++i) {
    int idx =
        fMin *
        powf(fMax / fMin, static_cast<float>(i) / static_cast<float>(numBars)) /
        dF;
    binningOffsets[i] = idx;
  }
}

__global__ void toDecibelKernel(cufftComplex *dOutput, float *dDecibels,
                                int bufferSize) {
  int idx = blockIdx.x * blockDim.x + threadIdx.x;

  // fft後の1/N正規化
  dOutput[idx].x /= bufferSize;
  dOutput[idx].y /= bufferSize;

  dDecibels[idx] = 10.0f * log10f(dOutput[idx].x * dOutput[idx].x +
                                  dOutput[idx].y * dOutput[idx].y);
}

void BarManager::toDecibel(cufftComplex *dOutput) {
  // kernel関数に渡すため生のポインタを取り出す
  float *raw_ptr = thrust::raw_pointer_cast(dDecibels.data());

  toDecibelKernel<<<gridSize, blockSize>>>(dOutput, raw_ptr, bufferSize);
}

void BarManager::applyBinning(thrust::device_vector<float> dDecibels) {

  for (int i = 0; i < numBars; ++i) {

    int begin = binningOffsets[i];
    int end = binningOffsets[i + 1];

    // 0除算を防ぐため幅1は保証
    if (end <= begin) {
      end = begin + 1;
    }

    // 各ビンでの和
    float sum =
        thrust::reduce(dDecibels.begin() + begin, dDecibels.begin() + end);
    hMeans[i] = sum / (end - begin);
  }
}

// dBを0-1に正規化するオペレータ
struct Normalize {
  float dBMin, dBMax;
  __host__ __device__ float operator()(float x) const {
    return (x - dBMin) / (dBMax - dBMin);
  }
};

void BarManager::toBarHeight(cufftComplex *dOutput, std::vector<int> &bars) {
  constexpr float dBMin = -120.0f;
  constexpr float dBMax = 0.0f;

  toDecibel(dOutput);

  // 0-1に正規化
  //  thrust::transform(dDecibels.begin(), dDecibels.end(), dDecibels.begin(),
  //                   Normalize{dBMin, dBMax});

  // ビンニングしてまとめる
  applyBinning(dDecibels);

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
