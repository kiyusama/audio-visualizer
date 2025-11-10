#include "SignalFacade.cuh"

int main() {
  constexpr int BUFFER_SIZE = 1024;
  constexpr int SAMPLE_RATE = 44100;
  constexpr int WIDTH = 150;
  constexpr int HEIGHT = 30;

  SignalFacade signalFacede(BUFFER_SIZE, SAMPLE_RATE, WIDTH, HEIGHT);

  while (true) {
    signalFacede.soundToBar();
  }
}
