#ifndef BARMANAGER_CUH
#define BARMANAGER_CUH

#include <vector>

class BarManager {
public:
  BarManager(int numBars, int bufferSize, int sampleRate);

private:
  int numBars;
  int bufferSize;
  int sampleRate;
  std::vector<int> binningOffsets;

  void setupBinningOffsets();
};

#endif // !BARMANAGER_CUH
