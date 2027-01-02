# FRAME implementation roadmap

FRAME is a small compiled language designed to record and replay writes to selected arrays. This document describes the planned language in implementation order. The [language proposal](proposal.md) defines the syntax and runtime behavior.

| Milestone | Scope | Completion criteria |
| --- | --- | --- |
| Native compilation | Flex scanner, Bison parser, LLVM IR, and a native executable for integer addition and printing. | A clean build compiles `print[2 + 3]` to a program that prints `5`. Malformed input is rejected with a line number. |
| Variables | Integer declarations, reads, and assignments in straight-line code. | Native tests check assignment and saved values; invalid declarations and references fail before IR is written. |
| Branches | Signed comparisons and scoped `choose` / `otherwise` blocks. | Tests cover both outcomes, assignment after a join, and block-local names. |
| Loops (implemented) | Conditional `cycle` blocks with signed comparisons and block scope. | Native tests cover zero iterations, rechecking the condition after assignments, nested control flow, and block-local names. |
| Native CI | Build and test FRAME on Ubuntu in GitHub Actions. | Pushes and pull requests targeting `main` run the native demo and smoke tests from a clean checkout. |
| Arrays (implemented) | Fixed-length integer arrays, indexed reads and writes, length, and bounds checks. | Native tests cover reads, writes, scope, and invalid indices. |
| Short-circuit conditions (implemented) | Evaluate the right comparison only when the left side of `&&` is true. | Native tests verify that a false guard skips an invalid array read and a true guard evaluates it. |
| Functions | Typed parameters, calls, and returns. Arrays are passed by reference. | A write through an array parameter changes the caller's array. |
| Observation and replay | An initial snapshot and ordered write records for each observed array. | Replay reproduces the recorded states without rerunning the program or mutating the array. Failed writes are not recorded. |
| Insertion Sort (implemented) | Native example using checked arrays and short-circuit conditions. | Tests verify exact output for duplicate, negative, descending, sorted, empty, and singleton inputs. |
| Merge Sort (planned) | Recursion, temporary arrays, and writes back to the observed destination. | It sorts the shared fixtures and its replay ends at the sorted state. |
| Release documentation | Build and usage instructions, example output, and an explanation of the compiler and tracing runtime. | A fresh checkout builds successfully and runs both examples with the documented commands. |

A graphical interface, optimization passes, and JIT compilation are outside the initial scope.
