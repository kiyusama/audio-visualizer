#include "Renderer.hpp"
#include <ncurses.h>
#include <vector>

Renderer::Renderer(int width, int height) : width(width), height(height) {

  initscr();
  noecho();
  curs_set(FALSE);
}

Renderer::~Renderer() { endwin(); }

void Renderer::renderBar(const std::vector<int> &bars) {}
