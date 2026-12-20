# FRAME

FRAME is a small compiled language for studying how algorithms change arrays. Its planned tracing feature records the index, previous value, and new value of each write to an observed array. Replay reconstructs the intermediate states without rerunning the algorithm.

## Current implementation

The first compiler supports one or more `print` statements containing non-negative integer literals and addition. It scans the source with Flex, parses it with Bison, and emits LLVM IR. Clang turns that IR into a native executable. Addition uses 64-bit wraparound. Variables, arrays, tracing, Insertion Sort, and Merge Sort are not implemented yet.

## Build and run

Requirements: GNU Make 4.3 or newer, Flex, GNU Bison 3.8 or newer, a C++17 compiler, and Clang 15 or newer with a working system linker and C library. The example below uses a Linux shell; the first build was tested on Linux.

```sh
make
./build/framec examples/hello.frm --emit-llvm -o build/hello.ll
clang -Wno-override-module -x ir build/hello.ll -o build/hello
./build/hello
```

The example contains `print[2 + 3]` and prints `5`.

`make demo` builds and runs the same example. If Clang is installed under a versioned name, pass it as `CLANG=clang-19` to Make.

Run `make test` for the compiler smoke tests. These check native execution and confirm that invalid source fails with a line-numbered diagnostic.

## Documentation

- [Language proposal](docs/proposal.md): source syntax, array write history, and replay semantics.
- [Implementation roadmap](docs/roadmap.md): feature order and completion criteria.
