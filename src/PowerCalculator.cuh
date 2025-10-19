#ifndef POWERCALCULATOR_CUH
#define POWERCALCULATOR_CUH

#include <thrust/device_vector.h>

class PowerCalculator {
public:
  PowerCalculator(int bufferSize);

private:
  thrust::device_vector<float> powerSpectrums;
};

#endif // !POWERCALCULATOR_CUH
