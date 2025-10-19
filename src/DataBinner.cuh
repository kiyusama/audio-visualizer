#ifndef DATABINNER_CUH
#define DATABINNER_CUH

#include <cufft.h>
#include <thrust/device_vector.h>
#include <vector>

class DataBinner {
public:
  DataBinner(int numBars, int bufferSize, int sampleRate);
  ~DataBinner();
  void applyBinning(const thrust::device_vector<float> &dPowerSpectrums,
                    float *dBins);

private:
  int numBars;
  int bufferSize;
  int sampleRate;
  // 各ビンの開始位置を保持
  std::vector<int> hBinningOffsets;
  int *dBinningOffsets;

  void setupBinningOffsets();
};

#endif // !DATABINNER_CUH
