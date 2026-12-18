# FRAME implementation roadmap

A workday is a focused session, not a calendar promise. Start with one achievable result and stop once its acceptance checks pass. Aim for 2–4 meaningful commits on a workday when the work naturally splits that way. Don’t add filler commits. After a session, report what changed, what passed and what comes next.

| Workday | Deliverable | Stop when |
| --- | --- | --- |
| 1 · Proposal | Record the language’s purpose, behavior and scope. Link docs from the README. | The proposal distinguishes planned features from shipped code; both sort demos are in scope. No compiler implementation. |
| 2 · First executable | Set up a reproducible build. Use Flex and Bison to handle `print[2 + 3]`, then emit LLVM IR and build a native executable. | A clean checkout can build and run it to print `5`; malformed syntax fails with a line number. Stop at this tiny slice. |
| 3 · Language basics | Add variable declarations, assignment, comparisons, branches and loops; introduce integer arrays, indexing, bounds checks and short-circuit conditions. | Small programs exercise both branch outcomes, a terminating loop and array mutation. A false left operand prevents an invalid read on the right of `&&`. Split into two sessions if needed. |
| 4 · Functions and tracing | Add function calls and returns, array parameters and the observation runtime. Check that the same array remains observed inside a function. | A short program records the expected ordered events and replay reconstructs the final state without mutating or rerunning the array. |
| 5 · Insertion Sort | Ship the first complete example and its expected output. | The sort and replay agree for the normal case and edge cases, and the labeled trace is easy to follow. |
| 6 · Merge Sort | Add the recursion and temporary-array support needed by the second example. | Both examples sort the same test inputs correctly, replay ends at the right result and temporary scratch writes are not mistaken for writes to the observed output. Split into more sessions if needed. |
| 7 · Portfolio release | Add tested build/run instructions, a short demo and a technical write-up. Draft a résumé bullet, LinkedIn post and article from real evidence. | A fresh reader can run both examples and explain what FRAME adds. Public posts remain drafts until approved. |

## Guardrails

- Land the native executable before building the full grammar or a trace viewer.
- Every feature should arrive with a small positive example and a relevant failure check. Keep the spec and examples aligned with the implementation.
- Store one initial snapshot and ordered writes, not a full copy of the array after every write.
- Keep the first demo readable in a terminal. Decide later whether a graphical viewer adds anything.
