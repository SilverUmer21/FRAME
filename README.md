# FRAME

FRAME is a planned compiler for a small language that records writes to selected arrays. Each record stores the index, previous value, and new value. The program can replay those writes to show how the array changed. The first planned examples are insertion sort and merge sort.

## Status

The language proposal is complete. The compiler is not implemented yet.

The first milestone is to use Flex, Bison, and LLVM to compile `print[2 + 3]` into an executable that prints `5`.

## Documentation

- [Language proposal](docs/proposal.md): syntax, array replay, and compiler design.
- [Implementation roadmap](docs/roadmap.md): planned milestones and tests.
