#ifndef SIGNALFACADE_HPP
#define SIGNALFACADE_HPP

#include "Recorder.hpp"
#include <cufft.h>
#include <vector>

class SignalFacade {
public:
  SignalFacade(int bufferSize);
  ~SignalFacade();
  void soundToBar();

private:
  void window();
  void fourier();

  Recorder recorder;
  int bufferSize;
  cufftHandle plan;
  // GPU用入出力
  float *dInput;
  cufftComplex *dOutput;
  // CPU用入出力
  std::vector<float> hInput;
  std::vector<cufftComplex> hOutput;
};

#endif // !SIGNALFACADE_HPP
