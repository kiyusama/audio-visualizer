#ifndef BARMANAGER_CUH
#define BARMANAGER_CUH

#include "DataBinner.cuh"
#include <cufft.h>
#include <thrust/device_vector.h>
#include <vector>

class BarManager {
public:
  BarManager(int numBars, int bufferSize, int sampleRate, int height);
  void toBarHeight(cufftComplex *dOutput, std::vector<int> &bars);

private:
  int numBars;
  int bufferSize;
  int sampleRate;
  int height;
  int blockSize;
  int gridSize;
  DataBinner dataBinner;
  thrust::device_vector<float> dDecibels;
  // binningしたあとのデータ
  std::vector<float> hMeans;

  void toDecibel(cufftComplex *dOutput);
};

#endif // !BARMANAGER_CUH
