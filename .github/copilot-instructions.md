# Copilot Instructions for `biscuit_test`

## Build and test commands

### Root project (`biscuit_test`)

- Default way to build and run the app:
  ```bash
  lima ./lima-build.sh
  ```
- If linker errors occur (especially undefined references), rebuild Biscuit and run again:
  ```bash
  lima ./lima-build.sh build_biscuit
  ```

### Vendored Biscuit library (`third_party/biscuit`)

- Configure and build:
  ```bash
  cd third_party/biscuit
  cmake -B build -G Ninja
  cmake --build build
  ```
- Run full test suite:
  ```bash
  ctest --test-dir build --output-on-failure
  ```
- Run a single CTest target:
  ```bash
  ctest --test-dir build -R biscuit_tests_ctest --output-on-failure
  ```
- Run a single Catch2 test case (inside Biscuit test binary):
  ```bash
  ./build/tests/biscuit_tests "VAADD.VV"
  ```

## High-level architecture

- This repository is a small RISC-V JIT/demo harness around a vendored `biscuit` runtime codegen library.
- `src/main.cpp` is the only top-level program source. It:
  - allocates a local code buffer,
  - emits RISC-V instructions via `biscuit::Assembler`,
  - marks the memory page executable with `mprotect`,
  - casts the buffer to a function pointer and executes it.
- `build.sh` compiles `src/main.cpp` with `riscv64-linux-gnu-g++` and statically links against the vendored Biscuit archive located at `third_party/biscuit/build_riscv/src`.
- `third_party/biscuit` is an upstream CMake project with its own sources, tests (Catch2), and CI workflow; it is treated as an embedded dependency that the root project links against.

## Key repository conventions

- Treat `third_party/biscuit` as vendored upstream code: only modify it when intentionally updating/fixing the dependency, and keep root-project changes in `src/` + build scripts unless dependency work is required.
- The normal app entrypoint is `lima ./lima-build.sh`; use `lima ./lima-build.sh build_biscuit` as the recovery path for undefined-reference or similar linker failures.
- Top-level compilation is intentionally direct (scripted compiler invocation) rather than a root CMake target; prefer updating `build.sh`/`lima-build.sh` when changing root build behavior.
- `lima-build.sh` syncs the project to `~/biscuit_test` and preserves `third_party/` during rsync (`--exclude='third_party/'`) to avoid clobbering local vendored build state.
