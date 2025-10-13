#include "BarManager.cuh"

BarManager::BarManager(int numBars, int sampleRate)
    : numBars(numBars), sampleRate(sampleRate), binningOffsets(numBars) {

  setupBinningOffsets();
}

void BarManager::setupBinningOffsets() {
  // 可視化する周波数の最小値最大値
  constexpr int fMin = 20;
  constexpr int fMax = 20000;
}
