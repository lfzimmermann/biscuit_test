#!/bin/bash
set -euo pipefail

TARGET="/Users/lfzimmermann/CLionProjects/biscuit_test"
WORKDIR="$HOME/biscuit_test"

sync_project_keep_third_party() {
  mkdir -p "$WORKDIR"

  if [[ ! -d "$WORKDIR/third_party" ]]; then
    cp -a "$TARGET/third_party" "$WORKDIR/"
  fi

  rsync -a --delete --exclude='third_party/' "$TARGET/" "$WORKDIR/"
}

build_biscuit() {
  rsync -a --delete "$TARGET/third_party/biscuit/" "$WORKDIR/third_party/biscuit/"
  cd "$WORKDIR/third_party/biscuit"
  mkdir -p build_riscv
  cd build_riscv
  cmake .. -DCMAKE_C_COMPILER=riscv64-linux-gnu-gcc -DCMAKE_CXX_COMPILER=riscv64-linux-gnu-g++
  make -j12
}

build_and_run_test() {
  cd "$WORKDIR"
  ./build.sh
  cd build
  ./btest
}

sync_project_keep_third_party

if [[ "${1:-}" == "build_biscuit" ]]; then
  build_biscuit
fi

build_and_run_test
