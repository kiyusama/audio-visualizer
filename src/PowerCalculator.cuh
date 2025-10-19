#ifndef POWERCALCULATOR_CUH
#define POWERCALCULATOR_CUH

#include <cufft.h>
#include <thrust/device_vector.h>

class PowerCalculator {
public:
  PowerCalculator(int bufferSize);
  void toPower(const cufftComplex *dOutput);
  const thrust::device_vector<float> &getPowers() const;

private:
  int bufferSize;
  int blockSize;
  int gridSize;
  thrust::device_vector<float> dPowerSpectrums;
};

#endif // !POWERCALCULATOR_CUH
