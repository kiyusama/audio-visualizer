#ifndef RECORDER_HPP
#define RECORDER_HPP

#include <pulse/def.h>
#include <pulse/error.h>
#include <pulse/sample.h>
#include <pulse/simple.h>
#include <vector>

class Recorder {
public:
  Recorder(int bufferSize);
  ~Recorder();
  void read(std::vector<int16_t> buffer);

private:
  pa_buffer_attr attr;
  pa_sample_spec ss;
  int error;
  pa_simple *s;
};

#endif // !RECORDER_HPP
