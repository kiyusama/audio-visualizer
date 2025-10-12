#include "SignalFacade.cuh"

int main() {
  constexpr int BUFFER_SIZE = 1024;

  SignalFacade signalFacede(BUFFER_SIZE);

  while (true) {

    signalFacede.soundToBar();
  }
}
