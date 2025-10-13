#ifndef SIGNALFACADE_HPP
#define SIGNALFACADE_HPP

#include "BarManager.cuh"
#include "Recorder.hpp"
#include "Renderer.hpp"
#include "WindowFunction.cuh"
#include <cufft.h>
#include <vector>

class SignalFacade {
public:
  SignalFacade(int bufferSize, int sampleRate, int numBars, int height,
               int width);
  ~SignalFacade();
  void soundToBar();

private:
  void window();
  void fourier();
  void toBar();

  Recorder recorder;
  WindowFunction windowFunction;
  BarManager barManager;
  Renderer renderer;
  int bufferSize;
  int sampleRate;
  int numBars;
  cufftHandle plan;
  // GPU用入出力
  float *dInput;
  cufftComplex *dOutput;
  // CPU用入出力
  std::vector<float> hInput;
  // バーの高さ
  std::vector<int> bars;
};

#endif // !SIGNALFACADE_HPP
