#include "SignalFacade.cuh"
#include <ncurses.h>

int main()
{
  constexpr int BUFFER_SIZE = 1024;
  constexpr int SAMPLE_RATE = 44100;

  initscr();
  noecho();
  curs_set(FALSE);
  int width = COLS;
  int height = LINES;

  SignalFacade signalFacede(BUFFER_SIZE, SAMPLE_RATE, width, height);

  while (true)
  {
    signalFacede.soundToBar();
  }
}
