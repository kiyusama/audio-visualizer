#include <cufft.h>
#include <iostream>
#include <ostream>
#include <pulse/error.h>
#include <pulse/simple.h>
#include <vector>

int main() {
  int N = 1024;

  // pulseAudioの内部バッファサイズを指定
  // これをしないと遅延する!
  pa_buffer_attr attr;
  attr.maxlength = (uint32_t)-1;
  attr.tlength = (uint32_t)-1;
  attr.prebuf = (uint32_t)-1;
  attr.minreq = (uint32_t)-1;
  attr.fragsize = N * sizeof(int16_t);

  pa_sample_spec ss = {.format = PA_SAMPLE_S16LE, .rate = 48000, .channels = 1};
  int error;
  pa_simple *s =
      pa_simple_new(NULL, "audio-visualizer", PA_STREAM_RECORD,
                    "alsa_output.pci-0000_01_00.1.hdmi-stereo.monitor",
                    "visualizer-stream", &ss, NULL, &attr, &error);

  cufftHandle plan;
  cufftPlan1d(&plan, N, CUFFT_R2C, 1);

  // GPU用出入力
  float *dInput;
  cufftComplex *dOutput;
  cudaMalloc((void **)&dInput, sizeof(float) * N);
  cudaMalloc((void **)&dOutput, sizeof(cufftComplex) * (N / 2 + 1));

  // CPU用出入力
  std::vector<float> hInput(N);
  std::vector<cufftComplex> hOutput(N / 2 + 1);

  // 録音用バッファ
  std::vector<int16_t> buffer(N);

  while (true) {
    pa_simple_read(s, buffer.data(), buffer.size() * sizeof(int16_t), &error);

    // int16_tからfloatに変換
    for (int i = 0; i < N; ++i) {
      hInput[i] = (static_cast<float>(buffer[i]));
    }

    // GPUに転送
    cudaMemcpy(dInput, hInput.data(), sizeof(float) * N,
               cudaMemcpyHostToDevice);

    // fft実行
    cufftExecR2C(plan, dInput, dOutput);

    // GPUに転送
    cudaMemcpy(hOutput.data(), dOutput, sizeof(cufftComplex) * (N / 2 + 1),
               cudaMemcpyDeviceToHost);

    std::cout << hOutput[N / 2].x << std::endl;
  }

  pa_simple_free(s);

  cufftDestroy(plan);
  cudaFree(dInput);
  cudaFree(dOutput);
}
