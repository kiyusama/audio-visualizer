#ifndef RENDERER_HPP
#define RENDERER_HPP

#include <vector>
class Renderer {
public:
  Renderer(int width, int height);
  ~Renderer();
  void renderBar(const std::vector<int> &bars);

private:
  int width, height;
};

#endif // !RENDERER_HPP
