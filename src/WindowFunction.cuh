#ifndef WINDOWFUNCTION_CUH
#define WINDOWFUNCTION_CUH

#include <vector>

class WindowFunction {
public:
  WindowFunction(int bufferSize);

private:
  float *hanWindow;

  void setupHan();
};

#endif // !WINDOWFUNCTION_CUH
