# FRAME proposal

**Status: Design finalized for the first implementation pass. No compiler is implemented yet.**

## What it does

FRAME is a small compiled language for learning and debugging algorithms that mutate arrays. A normal program can tell you that `[5, 2]` became `[2, 5]`. FRAME is designed to show the intermediate writes too, including the moment insertion sort temporarily leaves `[5, 5]` in the array.

The point is not unusual syntax or a new sorting algorithm. It is that a programmer can opt in to a reusable write history without adding print statements throughout the algorithm.

## What a program looks like

This is proposed syntax, not runnable code yet. The example shows two writes from an insertion-sort pass:

```text
observe[data :: [5, 2]]
slot[key :: at[data :: 1]]
change[at[data :: 1] :: at[data :: 0] :: shift]
change[at[data :: 0] :: key :: insert]
replay[data]
```

| Step | Index | Previous → New | Label | Array after step |
| --- | ---: | --- | --- | --- |
| Initial | | | | `[5, 2]` |
| 1 | 1 | 2 → 5 | shift | `[5, 5]` |
| 2 | 0 | 5 → 2 | insert | `[2, 5]` |

- `observe` creates an array and saves its initial contents. A successful element write records the zero-based index, old value, new value and optional programmer-supplied label. Unlabeled writes still count, and so do writes that store the same value. Invalid writes do not become trace events.
- Functions receive arrays by reference. Observation belongs to the array, not the variable name, so a write made through a function parameter appears in the original array’s history.
- `replay` reconstructs the intermediate states from the snapshot and event log. It does not rerun the sort or change the live array. Labels like `shift` are supplied by the programmer, not inferred by the compiler.

## Course scope and implementation

The language targets signed integers and integer arrays, variables and assignment, arithmetic and comparisons, `choose` / `otherwise` for branches, `cycle` for loops, and `frame` / `run` / `yield` for functions. Array indexing uses `at`, and `size` returns the length. Short-circuit `&&` is required so a guard can prevent an invalid array read. Bounds errors should be reported rather than silently corrupting data.

```text
.frm source → Flex tokens → Bison AST → name/type checks
            → LLVM IR → native executable + FRAME runtime
```

Flex scans the program; Bison parses it into an abstract syntax tree (AST); semantic checks resolve names and check types before LLVM IR is generated. The first backend target is ahead-of-time (AOT) compilation. The runtime handles printing and, later, trace storage and replay. Instrumentation records successful writes only when observation is enabled for that array.

## What proves it works

1. **Insertion Sort** demonstrates labeled shifts and inserts, including mutation through a function parameter.
2. **Merge Sort** demonstrates recursive calls, temporary storage and writes back to the observed destination. Use the same input for both demos and compare their write histories, not just whether both return the same sorted array.
3. For each demo, check the sorted output against a known result and check that replay ends at exactly that result. Include empty, single-element, duplicate, negative, sorted and reverse-sorted inputs in tests. Check bounds failures, aliasing and short-circuit evaluation separately.

No GUI, optimizer, JIT or general-purpose debugger is required for this scope. See the [implementation roadmap](roadmap.md) for the order and acceptance checks.
