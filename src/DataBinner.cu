#include "DataBinner.cuh"
#include <cufft.h>
#include <thrust/host_vector.h>

DataBinner::DataBinner(int numBars, int bufferSize, int sampleRate)
    : numBars(numBars), bufferSize(bufferSize), sampleRate(sampleRate),
      hBinningOffsets(numBars + 1) {

  blockSize = 256;
  gridSize = (numBars + blockSize - 1) / blockSize;

  cudaMalloc((void **)&dBinningOffsets, sizeof(int) * (numBars + 1));
  setupBinningOffsets();
}

DataBinner::~DataBinner() { cudaFree(dBinningOffsets); }

void DataBinner::setupBinningOffsets() {
  // 可視化する周波数の最小値最大値
  constexpr float fMin = 100.0f;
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

__global__ void applyBinningKernel(const float *dPowerSpectrums, float *dBins,
                                   const int *dBinningOffsets, int numBars) {
  int idx = blockIdx.x * blockDim.x + threadIdx.x;
  if (idx >= numBars)
    return;

  int begin = dBinningOffsets[idx];
  int end = dBinningOffsets[idx + 1];

  // 0除算を防ぐため幅1は保証
  if (end <= begin) {
    end = begin + 1;
  }

  float sum = 0.0f;
  for (int i = begin; i < end; ++i) {
    sum += dPowerSpectrums[i];
  }

  dBins[idx] = sum / static_cast<float>(end - begin);
}

void DataBinner::applyBinning(const float *dPowerSpectrums, float *dBins) {

  applyBinningKernel<<<gridSize, blockSize>>>(dPowerSpectrums, dBins,
                                              dBinningOffsets, numBars);
}
