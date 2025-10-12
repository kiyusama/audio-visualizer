#ifndef WINDOWFUNCTION_CUH
#define WINDOWFUNCTION_CUH

#include <vector>

class WindowFunction {
public:
  WindowFunction(int bufferSize);
  ~WindowFunction();
  void mulWindow(float *dInput);

private:
  void setupHan();

  int bufferSize;
  int blockSize;
  int gridSize;
  float *hanWindow;
};

#endif // !WINDOWFUNCTION_CUH
