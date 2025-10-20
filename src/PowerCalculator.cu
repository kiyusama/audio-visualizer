#include "PowerCalculator.cuh"

PowerCalculator::PowerCalculator(int bufferSize) : bufferSize(bufferSize) {

  blockSize = 256;
  gridSize = (bufferSize / 2 + 1 + blockSize - 1) / blockSize;

  cudaMalloc((void **)&dPowerSpectrums, sizeof(float) * (bufferSize / 2 + 1));
}

PowerCalculator::~PowerCalculator() { cudaFree(dPowerSpectrums); }

__global__ void toPowerKernel(const cufftComplex *dOutput,
                              float *dPowerSpectrums, int bufferSize) {
  int idx = blockIdx.x * blockDim.x + threadIdx.x;
  if (idx >= bufferSize / 2 + 1)
    return;

  // fft後の1/N正規化
  float x = 2.0f * dOutput[idx].x / static_cast<float>(bufferSize);
  float y = 2.0f * dOutput[idx].y / static_cast<float>(bufferSize);

  dPowerSpectrums[idx] = x * x + y * y;
}

void PowerCalculator::toPower(const cufftComplex *dOutput) {
  // パワースペクトルを計算
  toPowerKernel<<<gridSize, blockSize>>>(dOutput, dPowerSpectrums, bufferSize);
}

const float *PowerCalculator::getPowers() const { return dPowerSpectrums; }
