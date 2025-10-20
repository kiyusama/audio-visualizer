#ifndef POWERCALCULATOR_CUH
#define POWERCALCULATOR_CUH

#include <cufft.h>
#include <thrust/device_vector.h>

class PowerCalculator {
public:
  PowerCalculator(int bufferSize);
  ~PowerCalculator();
  void toPower(const cufftComplex *dOutput);
  const float *getPowers() const;

private:
  int bufferSize;
  int blockSize;
  int gridSize;
  float *dPowerSpectrums;
};

#endif // !POWERCALCULATOR_CUH
