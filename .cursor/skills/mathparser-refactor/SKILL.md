---
name: mathparser-refactor
description: >-
  Review and refactor Basic/C++ parser code for reusability and cleanup. Use
  when the user asks to extract duplicate code, reuse/update helpers, simplify
  without behavior or performance regressions, improve maintainability, or
  remove legacy/unused/dead parser code. User-defined functions and lambdas
  are one callable: refactoring, reviewing, or optimizing either surface
  includes the other and keeps their shared body and parameter helpers shared.
---

# Refactor MathParser (Behavior-Preserving)

## Purpose

Behavior-preserving, efficiency-safe cleanup/refactor of `MathParser.bas` (and the modules it includes), `cpp/MathParser.cpp`, `cpp/MathParser.hpp`, and `cpp/MathParserInternal.hpp`.

User-defined functions and lambdas are two surfaces of the same callable. Analyzing, verifying, testing, correcting, optimizing, refactoring, or otherwise changing either surface does the same for the other, and reuses their shared code. A change on one surface can change the other.

Maintenance only. For new builtins/constants or behavior fixes, use `mathparser-add-or-fix`. If thinking finds a rejection, a limit, or a mathematical mismatch, raise it per raise-concerns and fix it only when asked, through that skill's fix-behavior flow.

## Agent loading rules

Read on demand:

| When | Read |
|---|---|
| Analyzing code, planning changes, or updating parser/test code (architecture / patterns) | `.cursor/skills/mathparser-add-or-fix/flows/design-practices.md` |
| Before first edit, and after each successful multi-stage / cluster stage (stage checkpoints) | `.cursor/skills/internal-mathparser-protect-workspace/SKILL.md` |
| Planning or reviewing behavior, including a defect found during the refactor | `.cursor/skills/mathparser-add-or-fix/flows/raise-concerns.md` |
| Editing helpers / int metadata / string constants / non-finite handling | `.cursor/skills/mathparser-add-or-fix/flows/coding-standards.md` |
| Analyzing or changing compile/eval hot path, nest/stack, AST teardown, value layout, allocations, PerfHotPath, or memory cost | `.cursor/skills/mathparser-add-or-fix/flows/hot-path-and-memory.md` |
| Analyzing, verifying, testing, correcting, optimizing, refactoring, or changing a user-defined function or a lambda (either surface, including a shared body or parameter helper) | `.cursor/skills/mathparser-add-or-fix/flows/user-functions-and-lambdas.md` |
| Editing `cpp/MathParser.hpp` / `.cpp`, or moving C++ functions off `MathParser` | `.cursor/skills/mathparser-add-or-fix/flows/cpp-class-design.md` |
| Changing real/complex operator or builtin paths | `.cursor/skills/mathparser-add-or-fix/flows/complex-support.md` |
| Adding or changing test expectations, or a test fails | `.cursor/skills/mathparser-add-or-fix/flows/smoke-tests.md` |
| Mirroring Basic↔C++, or editing `cpp/calc.cpp` / `tools/calc.bas` | `.cursor/skills/internal-mathparser-basic-cpp-parity/SKILL.md` |
| Before compile/test or choosing gates | `.cursor/skills/internal-mathparser-build-gates/SKILL.md` |

Do not load the full `mathparser-add-or-fix` skill unless the task becomes a feature add or fix.

## What to optimize

1. Follow design-practices throughout analysis, planning, and edits: software design best practices and design patterns; report better approaches for _existing_ code (explanation and examples); apply better approaches automatically to _new_ code.
2. Extract/reuse helpers for duplicate logic (repeated loops, branches, validation, error text); extend existing helpers before adding new ones. User-function and lambda rules already share helpers; extend those, and do not leave a second copy on the other surface (user-functions-and-lambdas flow). Collapse duplicate scalar compare / hash sites into the shared compare helpers (numeric-behavior / coding-standards); keep exact-int metadata through those paths.
3. Simplify control flow; cut maintenance burden.
4. Remove dead/unused code only with evidence.

All of it within the hard constraints below.

## Hard constraints

- No behavior change unless explicitly requested. Keep the exact-int/exact-uint behavior the path already had; do not add metadata it did not keep.
- Prefer a return status when only the caller, or a short chain, needs the code. Use a `ParserSession` field when many distant readers share the fact. Do not add a `dim shared` for either (coding-standards "Per-evaluation state (Basic)").
- User functions and lambdas stay one callable. Edit the shared helper, then review both surfaces (user-functions-and-lambdas flow). A cleanup of one surface that leaves the other with its own copy is incomplete.
- Do not change `()` results. Behavior changes go through mathparser-add-or-fix and its empty-array policy.
- No user-visible error message drift unless explicitly requested.
- C++: follow cpp-class-design, including its cleanup order (one cluster at a time). Leave Basic's procedure layout as it is.
- No UB; no use-after-free, dangling pointers, dangling references, dangling `byref` aliases, or stale `StrPtr` / `c_str()` / `data()` (coding-standards "Undefined behavior and memory safety"); keep Basic/C++ parity; string constants per coding-standards.
- ASCII rule: comments in source/header/test files use only bytes `\x00-\x7F` (coding-standards / smoke-tests). Replace any non-ASCII character in a comment before finishing.
- Line endings: keep each file's existing newline sequence; restore a mismatch without rewriting line bytes (coding-standards "Line endings").
- No runtime slowdown: avoid extra allocations/copies on hot paths. Do not replace iterator-style walks with eager flattening unless semantics require it. Start from `hot-path-and-memory.md` (applied optimizations, remaining ideas, Basic/C++ map). Keep that file current when a mapped path changes.
- If the user approved a behavior change on a touched operator/builtin path, apply the coding-standards non-finite rule and lock it with tests.

## Refactor workflow

1. Protect-workspace before the first edit.
2. Inventory duplicates and design smells (impact / risk / testability); report existing-architecture opportunities per design-practices.
3. Choose helper strategy (reuse → extend → narrow new helper) per coding-standards, cpp-class-design, and design-practices (apply suitable patterns to new helpers/paths automatically).
4. Preserve efficiency: single-pass walks, pre-count + one allocation, scratch-buffer reuse in C++, no extra hot-path temps. Load `hot-path-and-memory.md` first. For hot-path clusters, record a perf baseline before the first edit and compare after (build-gates "Performance").
5. Apply one logical cluster at a time. Between clusters, compile the side you touched when practical (build-gates compile, error and warning discipline on a failure or any new warning). After a cluster succeeds and more clusters remain, take a protect-workspace **stage checkpoint** of the files that cluster completed (importance/completeness — not mid-cluster, not every tiny edit).
6. Remove dead code only when unused/unreachable/superseded is confirmed; otherwise list it as a candidate.
7. Mirror and reflect via the parity skill, then run the required build-gates once for the final diff; all of them must pass before completion, with no new compiler warning and a clean C++ analyze gate (build-gates "Warnings").

## Dead/unused code criteria

Removable only if:

- No references/call sites in the repo and not part of the required external API, or
- Provably unreachable under enclosing guards, or
- Fully superseded helper with no remaining use.

Record a short justification per removal.

## Completion report format

Report: files changed; duplicates eliminated; helper reuse/extraction; when a user function or a lambda was in scope, both surfaces checked and which shared helper owns the rule; dead code removed + reason; dead-code candidates kept (and why); existing-architecture design opportunities reported (per design-practices), or that none were identified; warnings found and fixed (or confirmed pre-existing); efficiency notes (why no slowdown, with perf baseline numbers when measured); concerns raised to the user, and the decision for each, or that none were identified; one pass/fail line per gate that ran; defects found but not fixed.
