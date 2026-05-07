CC=riscv64-linux-gnu-g++

$CC -std=c++20 -static ./src/main.cpp -I./third_party/biscuit/include -L./third_party/biscuit/build_riscv/src -lbiscuit -o ./build/btest
