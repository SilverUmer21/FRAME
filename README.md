# FRAME

FRAME is a small compiled language for studying how algorithms change arrays. Its planned tracing feature records the index, previous value, and new value of each write to an observed array. Replay reconstructs the intermediate states without rerunning the algorithm.

## Current implementation

The compiler supports `print`, 64-bit integer addition, variables, branches, and conditional loops. `slot[name :: expression]` declares a variable; `change[name :: expression]` assigns a new value. Addition wraps at 64 bits.

`choose[left < right] { ... } otherwise { ... }` runs one branch. The `otherwise` block is optional. Comparisons use signed values and support `<`, `<=`, `>`, `>=`, `==`, and `!=`. A block may declare its own names; they can shadow outer names but are not visible outside the block. Assigning to an outer name updates it after the branch.

`cycle[left < right] { ... }` checks its condition before every iteration. The body may run zero times. Body-local declarations are initialized each time the body runs, and changes to outer variables are visible to the next condition and after the loop.

Flex scans the source, Bison builds the syntax tree, and FRAME emits LLVM IR. Clang links the IR into a native executable. Arrays, tracing, Insertion Sort, and Merge Sort are not implemented yet.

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

The [branch example](examples/branch.frm) runs the `choose` arm and prints `7` after the branches rejoin.

The [loop example](examples/cycle.frm) prints `0`, `1`, and `2` inside the loop, then prints `3` after the condition becomes false. Run it with the same commands above, substituting `examples/cycle.frm` for `examples/hello.frm`.

Run `make test` for the compiler smoke tests. These check native execution, reassignment, both branch outcomes, loop execution, block scope, and source errors such as unknown or duplicate names.

## Continuous integration

[Native build](https://github.com/SilverUmer21/FRAME/actions/workflows/native.yml) runs on pushes to `main` and pull requests targeting `main`. It installs the compiler toolchain on Ubuntu, builds FRAME from a clean checkout, and runs the demo and smoke tests. It does not deploy anything.

To run the same build and checks locally:

```sh
make clean
make -j2
make demo test
```

## Documentation

- [Language proposal](docs/proposal.md): source syntax, array write history, and replay semantics.
- [Implementation roadmap](docs/roadmap.md): feature order and completion criteria.
