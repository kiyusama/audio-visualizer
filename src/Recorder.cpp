#include "Recorder.hpp"
#include <pulse/sample.h>
#include <vector>

Recorder::Recorder(int bufferSize, uint32_t sampleRate) {

  // pulseAudioの内部バッファサイズを指定
  // これをしないと遅延する!
  attr.maxlength = (uint32_t)-1;
  attr.tlength = (uint32_t)-1;
  attr.prebuf = (uint32_t)-1;
  attr.minreq = (uint32_t)-1;
  attr.fragsize = bufferSize * sizeof(int16_t);

  ss = {.format = PA_SAMPLE_FLOAT32LE, .rate = sampleRate, .channels = 1};
  s = pa_simple_new(NULL, "audio-visualizer", PA_STREAM_RECORD,
                    "alsa_output.pci-0000_01_00.1.hdmi-stereo.monitor",
                    "visualizer-stream", &ss, NULL, &attr, &error);
}

Recorder::~Recorder() { pa_simple_free(s); }

void Recorder::read(std::vector<float> &buffer) {
  pa_simple_read(s, buffer.data(), buffer.size() * sizeof(int16_t), &error);
}
