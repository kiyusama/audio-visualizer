#include "DataBinner.cuh"
#include <cufft.h>
#include <thrust/host_vector.h>

DataBinner::DataBinner(int numBars, int bufferSize, int sampleRate)
    : numBars(numBars), bufferSize(bufferSize), sampleRate(sampleRate),
      hBinningOffsets(numBars + 1) {

  cudaMalloc((void **)&dBinningOffsets, sizeof(int) * (numBars + 1));
  setupBinningOffsets();
}

DataBinner::~DataBinner() { cudaFree(dBinningOffsets); }

void DataBinner::setupBinningOffsets() {
  // 可視化する周波数の最小値最大値
  constexpr float fMin = 20.0f;
  constexpr float fMax = 20000.0f;
  float dF = static_cast<float>(sampleRate) / static_cast<float>(bufferSize);

  // binningの境界を計算
  for (int i = 0; i <= numBars; ++i) {
    int idx =
        fMin *
        powf(fMax / fMin, static_cast<float>(i) / static_cast<float>(numBars)) /
        dF;
    hBinningOffsets[i] = idx;
  }

  // gpuにコピー
  cudaMemcpy(dBinningOffsets, hBinningOffsets.data(),
             sizeof(int) * (numBars + 1), cudaMemcpyHostToDevice);
}

void DataBinner::applyBinning(
    const thrust::device_vector<float> &dPowerSpectrums,
    thrust::device_vector<float> &dBins) {

  for (int i = 0; i < numBars; ++i) {

    int begin = hBinningOffsets[i];
    int end = hBinningOffsets[i + 1];

    // 0除算を防ぐため幅1は保証
    if (end <= begin) {
      end = begin + 1;
    }

    // 各ビンでの和
    float sum = thrust::reduce(dPowerSpectrums.begin() + begin,
                               dPowerSpectrums.begin() + end);
    thrust::host_vector<float> test(numBars);
    test[i] = sum / static_cast<float>(end - begin);
    dBins = test;
  }
}
