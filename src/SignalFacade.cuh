#ifndef SIGNALFACADE_HPP
#define SIGNALFACADE_HPP

#include <cufft.h>
#include <vector>

class SignalFacade {
public:
  SignalFacade(int bufferSize);
  ~SignalFacade();

private:
  void window();
  void fourier();

  cufftHandle plan;
  // GPU用入出力
  float *dInput;
  cufftComplex *dOutput;
  // CPU用入出力
  std::vector<float> hInput;
  std::vector<cufftComplex> hOutput;
};

#endif // !SIGNALFACADE_HPP
