
#include "DataBinner.cuh"

DataBinner::DataBinner() { setupBinningOffsets(); }

void DataBinner::setupBinningOffsets() {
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
