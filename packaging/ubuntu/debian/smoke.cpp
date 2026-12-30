#include <verdictan.hpp>
int main() {
  try { verdictan::Client("invalid","test").agents(); }
  catch (const std::runtime_error&) { return 0; }
  return 1;
}
