#include "Renderer.hpp"
#include <ncurses.h>
#include <vector>

Renderer::Renderer(int width, int height) : width(width), height(height) {

  initscr();
  noecho();
  curs_set(FALSE);
}

Renderer::~Renderer() { endwin(); }

void Renderer::renderBar(const std::vector<int> &bars) {
  for (int i = 0; i < bars.size(); ++i) {
    int bar = bars[i];
    for (int j = 0; j < bar; ++j) {
      mvaddch(height - 1 - j, i, '#');
    }
  }
  refresh();
  erase();
}
