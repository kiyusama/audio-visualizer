#include "PowerCalculator.cuh"

PowerCalculator::PowerCalculator(int bufferSize)
    : bufferSize(bufferSize), dPowerSpectrums(bufferSize / 2 + 1) {

  blockSize = 256;
  gridSize = (bufferSize / 2 + 1 + blockSize - 1) / blockSize;
}

__global__ void toPowerKernel(const cufftComplex *dOutput,
                              float *dPowerSpectrums, int bufferSize) {
  int idx = blockIdx.x * blockDim.x + threadIdx.x;

  // fft後の1/N正規化
  float x = dOutput[idx].x / static_cast<float>(bufferSize);
  float y = dOutput[idx].y / static_cast<float>(bufferSize);

  dPowerSpectrums[idx] = x * x + y * y;
}

void PowerCalculator::toPower(const cufftComplex *dOutput) {
  // kernel関数に渡すため生のポインタを取り出す
  float *raw_ptr = thrust::raw_pointer_cast(dPowerSpectrums.data());
  // パワースペクトルを計算
  toPowerKernel<<<gridSize, blockSize>>>(dOutput, raw_ptr, bufferSize);
}

const thrust::device_vector<float> &PowerCalculator::getPowers() const {
  return dPowerSpectrums;
}
