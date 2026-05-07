#include "biscuit/registers.hpp"
#include <biscuit/assembler.hpp>
#include <cstdint>
#include <cstring>
#include <sys/mman.h>

int main(int argc, char *argv[]) {
  const char *msg = "Hello, world!\n";
  uint8_t code_buffer[2048];
  biscuit::Assembler as(code_buffer, sizeof(code_buffer));

  // print to STDOUT (1)
  as.LI(biscuit::a0, 1);
  as.LI(biscuit::a1, reinterpret_cast<uintptr_t>(msg));
  as.LI(biscuit::a2, strlen(msg));

  // load syscall for write into required register
  as.LI(biscuit::a7, 64);
  as.ECALL();
  as.RET();

  // make executable for modern OS
  mprotect((void *)((uintptr_t)code_buffer & ~(0xFFF)), 4096,
           PROT_READ | PROT_WRITE | PROT_EXEC);

  // cast code_buffer to function
  auto func = (void (*)())code_buffer;

  func();
  return 0;
}
