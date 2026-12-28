# FRAME implementation roadmap

FRAME is a small compiled language designed to record and replay writes to selected arrays. This document describes the planned language in implementation order. The [language proposal](proposal.md) defines the syntax and runtime behavior.

| Milestone | Scope | Completion criteria |
| --- | --- | --- |
| Native compilation | Flex scanner, Bison parser, LLVM IR, and a native executable for integer addition and printing. | A clean build compiles `print[2 + 3]` to a program that prints `5`. Malformed input is rejected with a line number. |
| Variables | Integer declarations, reads, and assignments in straight-line code. | Native tests check assignment and saved values; invalid declarations and references fail before IR is written. |
| Branches | Signed comparisons and scoped `choose` / `otherwise` blocks. | Tests cover both outcomes, assignment after a join, and block-local names. |
| Loops (implemented) | Conditional `cycle` blocks with signed comparisons and block scope. | Native tests cover zero iterations, rechecking the condition after assignments, nested control flow, and block-local names. |
| Native CI | Build and test FRAME on Ubuntu in GitHub Actions. | Pushes and pull requests targeting `main` run the native demo and smoke tests from a clean checkout. |
| Arrays | Fixed-length integer arrays, indexing, bounds checks, and short-circuit conditions. | An invalid index produces a runtime diagnostic. A false left operand of `&&` prevents evaluation of the right operand. |
| Functions | Typed parameters, calls, and returns. Arrays are passed by reference. | A write through an array parameter changes the caller's array. |
| Observation and replay | An initial snapshot and ordered write records for each observed array. | Replay reproduces the recorded states without rerunning the program or mutating the array. Failed writes are not recorded. |
| Sorting examples | Insertion Sort, then Merge Sort with recursion and temporary arrays. | Both examples sort the same fixtures correctly. Their replay ends at the sorted state, including for duplicate and negative values. |
| Release documentation | Build and usage instructions, example output, and an explanation of the compiler and tracing runtime. | A fresh checkout builds successfully and runs both examples with the documented commands. |

A graphical interface, optimization passes, and JIT compilation are outside the initial scope.
