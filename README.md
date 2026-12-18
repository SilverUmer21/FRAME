# FRAME

**See the sort, not just the result.**

FRAME is a small compiler project for a language that records writes to observed arrays and replays them one at a time. Each event shows the index, previous value and new value. Insertion Sort and Merge Sort are the first planned demos.

**Status: Proposal finalized. Compiler implementation has not started.**

- [Language proposal](docs/proposal.md): syntax, trace behavior and compiler architecture.
- [Implementation roadmap](docs/roadmap.md): workday-sized milestones and acceptance checks.

**Next milestone:** Use Flex, Bison and LLVM to compile `print[2 + 3]` to a native executable that prints `5`.
