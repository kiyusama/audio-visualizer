#ifndef DATABINNER_CUH
#define DATABINNER_CUH

#include <thrust/device_vector.h>
#include <vector>

class DataBinner {
public:
  DataBinner();
  void applyBinning(thrust::device_vector<float> dDecibels);

private:
  void setupBinningOffsets();

  // 各ビンの開始位置を保持
  std::vector<int> binningOffsets;
};

#endif // !DATABINNER_CUH
