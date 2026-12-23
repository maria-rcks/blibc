#include <stdexcept>
#include <string>
struct Guard { int *p; ~Guard() { ++*p; } };
static void inner(int x) { throw std::runtime_error(std::to_string(x)); }
extern "C" int catches(int x) { int n = 0; try { Guard g{&n}; inner(x); } catch (const std::exception &e) { return std::stoi(e.what()) + n; } return -1; }
