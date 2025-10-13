#include "BarManager.cuh"
#include <cmath>

BarManager::BarManager(int numBars, int bufferSize, int sampleRate)
    : numBars(numBars), bufferSize(bufferSize), sampleRate(sampleRate),
      binningOffsets(numBars + 1) {

  setupBinningOffsets();
}

void BarManager::setupBinningOffsets() {
  // 可視化する周波数の最小値最大値
  constexpr float fMin = 20.0f;
  constexpr float fMax = 20000.0f;
  float dF = static_cast<float>(sampleRate) / static_cast<float>(bufferSize);

  for (float i = 0; i <= numBars; ++i) {
    int idx = fMin * powf(fMax / fMin, i / static_cast<float>(numBars)) / dF;
    binningOffsets[i] = idx;
  }
}
