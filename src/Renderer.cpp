#include "Renderer.hpp"
#include <ncurses.h>
#include <vector>

Renderer::Renderer(int width, int height) : width(width), height(height) {}

Renderer::~Renderer() { endwin(); }

void Renderer::renderBar(const std::vector<int> &bars)
{
  for (int i = 0; i < bars.size(); ++i)
  {
    int bar = bars[i];
    for (int j = 0; j < bar; ++j)
    {
      mvaddwstr(height - 1 - j, i, L"█");
    }
  }
  refresh();
  erase();
}
