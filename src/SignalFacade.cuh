#ifndef SIGNALFACADE_HPP
#define SIGNALFACADE_HPP

#include "BarManager.cuh"
#include "Recorder.hpp"
#include "WindowFunction.cuh"
#include <cufft.h>
#include <vector>

class SignalFacade {
public:
  SignalFacade(int bufferSize, int sampleRate, int numBars);
  ~SignalFacade();
  void soundToBar();

private:
  void window();
  void fourier();

  Recorder recorder;
  WindowFunction windowFunction;
  BarManager barManager;
  int bufferSize;
  int sampleRate;
  int numBars;
  cufftHandle plan;
  // GPU用入出力
  float *dInput;
  cufftComplex *dOutput;
  // CPU用入出力
  std::vector<float> hInput;
  std::vector<cufftComplex> hOutput;
};

#endif // !SIGNALFACADE_HPP
