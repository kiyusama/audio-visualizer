#ifndef RECORDER_HPP
#define RECORDER_HPP

#include <pulse/error.h>
#include <pulse/sample.h>
#include <pulse/simple.h>

class Recorder {
public:
  Recorder(int bufferSize);
  ~Recorder();
  void read(float *buffer);

private:
  pa_sample_spec ss;
  int error;
  pa_simple *s;
};

#endif // !RECORDER_HPP
