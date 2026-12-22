# FRAME

FRAME is a small compiled language for studying how algorithms change arrays. Its planned tracing feature records the index, previous value, and new value of each write to an observed array. Replay reconstructs the intermediate states without rerunning the algorithm.

## Current implementation

The compiler supports `print`, integer addition, and straight-line integer variables. `slot[name :: expression]` declares a variable, and `change[name :: expression]` assigns a new value. Names must be declared before use and cannot be redeclared. It scans the source with Flex, parses it with Bison, and emits LLVM IR. Clang turns that IR into a native executable. Addition uses 64-bit wraparound. Branches, loops, arrays, tracing, Insertion Sort, and Merge Sort are not implemented yet.

![FRAME compilation pipeline: Flex tokenizes the print example, Bison builds the syntax tree, FRAME emits LLVM IR, and Clang links the executable that prints 5.](docs/assets/native-demo.svg)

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

To run [the variables example](examples/variables.frm), substitute `examples/variables.frm` for `examples/hello.frm` in the commands above. It prints `5` and then `9`: updating `total` does not change the earlier value copied into `original`.

Run `make test` for the compiler smoke tests. These check native execution, reassignment, and source errors such as unknown or duplicate names.

## Documentation

- [Language proposal](docs/proposal.md): source syntax, array write history, and replay semantics.
- [Implementation roadmap](docs/roadmap.md): feature order and completion criteria.
