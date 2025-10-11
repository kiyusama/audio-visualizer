#include <pulse/error.h>
#include <pulse/simple.h>
#include <thread>
#include <vector>

int main() {
  pa_sample_spec ss = {.format = PA_SAMPLE_S16LE, .rate = 48000, .channels = 1};
  int error;

  pa_simple *s =
      pa_simple_new(NULL, "audio-visualizer", PA_STREAM_RECORD,
                    "alsa_output.pci-0000_01_00.1.hdmi-stereo.monitor",
                    "visualizer-stream", &ss, NULL, NULL, &error);

  std::vector<int16_t> buffer(1024);

  while (true) {
    pa_simple_read(s, buffer.data(), buffer.size() * sizeof(int16_t), &error);

    std::this_thread::sleep_for(std::chrono::milliseconds(20));
  }

  pa_simple_free(s);
}
