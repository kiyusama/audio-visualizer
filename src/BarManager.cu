#include "BarManager.cuh"
#include "DataBinner.cuh"
#include <algorithm>
#include <cmath>
#include <cufft.h>
#include <vector>

BarManager::BarManager(int numBars, int bufferSize, int sampleRate, int height)
    : numBars(numBars), bufferSize(bufferSize), sampleRate(sampleRate),
      height(height), powerCalculator(bufferSize),
      dataBinner(numBars, bufferSize, sampleRate), hBinsOld(numBars)
{

  blockSize = 256;
  gridSize = (numBars + blockSize - 1) / blockSize;

  cudaMalloc((void **)&dBins, sizeof(float) * numBars);
}

BarManager::~BarManager() { cudaFree(dBins); }

__global__ void toDecibelKernel(float *dBins, int numBars)
{
  int idx = blockIdx.x * blockDim.x + threadIdx.x;
  if (idx >= numBars)
    return;

  dBins[idx] = 10.0f * log10f(dBins[idx]);
}

void BarManager::toDecibel(float *dBins)
{
  toDecibelKernel<<<gridSize, blockSize>>>(dBins, numBars);
}

void BarManager::toBarHeight(cufftComplex *dOutput, std::vector<int> &bars)
{

  // power spectrumに変換
  powerCalculator.toPower(dOutput);

  // ビンニングしてまとめる
  dataBinner.applyBinning(powerCalculator.getPowers(), dBins);

  // decibelに変換
  toDecibel(dBins);

  // test用
  // 本当はGPU上でやった方がいい
  // ここらへん後で改修
  std::vector<float> hBins(numBars);
  cudaMemcpy(hBins.data(), dBins, sizeof(float) * numBars,
             cudaMemcpyDeviceToHost);

  // std::cout << hBins[0] << std::endl;

  // 見た目のバランスを取る
  // 番号に比例してdBを加算する
  for (int i = 0; i < numBars; ++i)
  {
    hBins[i] +=
        30.0f * (static_cast<float>(i) / static_cast<float>(numBars - 1) - 0.5f);
  }

  // 0-1に正規化
  constexpr float min = -80.0f;
  constexpr float max = -20.0f;
  for (auto &iter : hBins)
  {
    iter = fmaxf(iter, min);
    iter = fminf(iter, max);
    iter = (iter - min) / (max - min);
  }

  // 減衰
  float decay = 0.90f;
  for (int i = 0; i < numBars; ++i)
  {
    if (hBins[i] < hBinsOld[i])
    {
      hBins[i] = hBinsOld[i] * decay;
    }
  }
  hBinsOld = hBins;

  // バーの高さへ変換
  std::transform(hBins.begin(), hBins.end(), bars.begin(),
                 [this](float x)
                 { return x * height; });
}
