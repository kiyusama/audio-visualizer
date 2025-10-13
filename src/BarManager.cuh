#ifndef BARMANAGER_CUH
#define BARMANAGER_CUH

#include <cufft.h>
#include <thrust/device_vector.h>
#include <vector>

class BarManager {
public:
  BarManager(int numBars, int bufferSize, int sampleRate);
  void toBarHeight(cufftComplex *dOutput);

private:
  int numBars;
  int bufferSize;
  int sampleRate;
  int blockSize;
  int gridSize;
  // 各ビンの開始位置を保持
  std::vector<int> binningOffsets;
  thrust::device_vector<float> dDecibels;
  // binningしたあとのデータ
  std::vector<float> hMeans;

  void setupBinningOffsets();
  void toDecibel(cufftComplex *dOutput);
  void applyBinning(thrust::device_vector<float> dDecibels);
};

#endif // !BARMANAGER_CUH
