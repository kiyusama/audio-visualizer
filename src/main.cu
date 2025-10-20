#include "SignalFacade.cuh"

int main() {
  constexpr int BUFFER_SIZE = 1024;
  constexpr int SAMPLE_RATE = 48000;
  constexpr int NUM_BARS = 200;
  constexpr int WIDTH = 200;
  constexpr int HEIGHT = 30;

  SignalFacade signalFacede(BUFFER_SIZE, SAMPLE_RATE, NUM_BARS, WIDTH, HEIGHT);

  while (true) {
    signalFacede.soundToBar();
  }
}
