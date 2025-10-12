#ifndef WINDOWFUNCTION_CUH
#define WINDOWFUNCTION_CUH

#include <vector>

class WindowFunction {
public:
  WindowFunction(int bufferSize, float *dInput);

private:
  int bufferSize;
  int blockSize;
  int gridSize;
  float *hanWindow;

  void setupHan(float *dInput);
};

#endif // !WINDOWFUNCTION_CUH
