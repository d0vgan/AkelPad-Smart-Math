---
name: internal-mathparser-basic-cpp-parity
description: >-
  Internal Basic↔C++ MathParser porting and reflection rules, plus the list of
  known intentional differences. Not a user entry point — load only when
  referenced by mathparser-add-or-fix or mathparser-refactor.
disable-model-invocation: true
---

# Internal: Basic/C++ Parity

Load when Basic or C++ parser/test sources change and mirroring may be required, or when `cpp/calc.cpp` or `tools/calc.bas` changes.

## Porting rules

All C++ artifacts (sources, test batches, tools) stay under `cpp/`.

- Port in **both** directions when either parser changes: fixes, refactors, cleanup, hardening, and behavior-preserving rewrites that can still affect edges.
- A user-function change and a lambda change are one change (user-functions-and-lambdas flow). Mirror both surfaces into the other language.
- Mirror test expectations and cases in each language's own harness. Stress cases mirror between `tests/StressTest_MathParser.bas` and `cpp/tests/StressTests_MathParser.cpp` only (smoke-tests "Stress suite"); do not place them in smoke / `Tests_MathParser`.
- Preserve intent, not only syntax.
- Implement equivalent logic in the other language; do not call or depend on the other language's runtime, binaries, or test harness.
- **Independent test sources:** C++ tests build and run without any Basic test source, and Basic tests without C++ sources or binaries. A convenience helper that reads the other side's files must be optional and must not fail when they are missing.
- No UB; no use-after-free, dangling pointers, dangling references, dangling `byref` aliases, or stale `StrPtr` / `c_str()` / `data()` (coding-standards "Undefined behavior and memory safety").

## Structure may diverge

C++ may move functions off `MathParser` per `.cursor/skills/mathparser-add-or-fix/flows/cpp-class-design.md`; Basic stays procedural. Such a move is a **no-op** on the Basic side when behavior, error text, and exact-int metadata are unchanged — say so in the reflection note. A behavior or error-text change is still mirrored both ways.

Known structural differences (not behavior; nothing to mirror):

- C++ compiles features in or out with `SMARTMATH_*` macros (complex-support flow); Basic always contains every feature and gates it only at runtime.
- Basic has one constant-name table (`ConstNames`); C++ spells reserved constants at two sites (implement-constant flow).

Language-specific workarounds are not mirrored when the other side has no such defect (for example FreeBASIC constant-folding or `Int()` wrap workarounds); record them as no-ops.

## Known intentional differences

Do not "fix" these unless the user asks, and do not write shared tests that require them to match. A new entry is allowed only after the user has decided to keep that rejection or limit (raise-concerns flow). Floating-point inaccuracy needs no entry; smoke-tests "Handling a test mismatch" covers it.

- Unknown-name errors: both sides lowercase identifiers; C++ lists every unknown name in the input, and Basic stops at the first.
- Float formatting: prefer the shortest round-trip decimal (often 15 significant digits, else 16 — numeric-behavior "Float display digits"). C++ prints correctly rounded `%.16g`; Basic uses FreeBASIC `str()`, which can differ on exact decimal ties (`1e15+0.5`: Basic `1000000000000001.0`, C++ `1000000000000000.0`). Both append `.0` when that general form has no fraction and no exponent, and both use scientific form for a non-exact value with magnitude above `2^53`. The plugin auto formatter uses the same rule and then strips leading zeros in the exponent (`9.907919180215092e+15`).
- `±2^63` **display-only** float results (accepted within the test tolerance; do not write exact-string tests that require them to match):
  - `-9223372036854775808-1` and `9223372036854775807+0.5`: C++ displays `±9.223372036854778e+018` (deliberate `DecScientificSmIntBoundHigh` display rule, not `%.16g`); Basic displays `±9.223372036854776e+018` (its `decScientificSmIntBoundHigh` property is never set). The two are adjacent doubles.
  - Exact SmUInt `9223372036854775808` (e.g. `-(-INT_MIN)`, `0-(-INT_MIN)`, `INT_MIN*(-1)`) is **not** a known difference — both parsers keep exact metadata and print every digit.
- Complex `ln`/`log` real part is `log(hypot(re, im))`, which can be one ulp from Python near `|z| = 1` (`log(1+i,2)` → `0.5000000000000001+...`, Python `0.5+...`). This is allowed floating-point inaccuracy: the tests expect the Python value with tolerant comparison.
- Error location text: both attach `at col N:  snippet|...` for root-cursor parse failures and remapped `sortby`/`filter` lambda body errors. Signature hints (`function: …`, `user-defined function: …`) stay bare with no location. C++ does not emit Basic's optional `line 1, ` (`Parser_ShowErrorLine`). Exact leftover columns on some UDF-definition junk cases may still differ (for example `bad1(x)=x)`).
- Calc interactive banner: full `calc` / `tools/calc.bas` print the same feature-on banner. The C++ `calc_mini` build compiles time, complex, and lambda support out, so its banner says those features are off. That is a compile-flag difference, not a parser mismatch.
- Plain 97 parentheses / `abs` wrappers: Basic can still return the inner value because expression nests use N-1 heap frames; C++ reports `max evaluation depth reached (96)`. Nested `iif` with a parenthesized condition charges the `iif` itself, so 96 such parentheses are a depth error on both sides.

Empty-array results follow `.cursor/skills/mathparser-add-or-fix/flows/empty-array-policy.md`. A Basic/C++ mismatch with that policy is a defect, not an entry in this list.

## Calc tools

`cpp/calc.cpp` (C++ parser) and `tools/calc.bas` (Basic parser) are command-line calculators for testing each parser. They are always synchronized:

- **Every change to one is made to the other in the same task**: options, argument parsing, help text, output and error formats, exit codes, enabled features, and stdin/terminal handling. Neither is ever left ahead of the other.
- Allowed divergence is language-level only: runtime workarounds with no counterpart (for example `_dowildcard` in `calc.bas`, which stops the MinGW runtime from expanding `*` in arguments) and idiomatic structure. Record such items as no-ops.
- After editing either, rebuild both (build-gates "Behavior probes") and run the same command lines through both, covering the changed behavior. Outputs must match except for the parser differences listed below.
- **Cross-language verification:** an issue found while testing with either calc tool (wrong result, wrong error, crash, hang) is checked on the other with the same command line before it is reported or fixed. Report both outputs. If the other side has it too, fix both (fix-behavior flow); if not, say so and name the side that matches the reference.

## Reflection gate

Single home for the gate-rerun rule. Whenever parser/tests change in either language, for each affected item record either:

- **Mirrored change** — equivalent update on the other side, or
- **No-op with justification** — the other side already has *provably* equivalent behavior. Prefer a regression test that proves it (expectations per `.cursor/skills/mathparser-add-or-fix/flows/smoke-tests.md`).

If gates already ran for the pre-reflection diff, rerun **only** the gates required for files the reflection changed. If gates have not run yet, run the gates required for the final diff (build-gates skill).

Parity mismatch, build failure, or test failure is a blocker: fix, rebuild, rerun until required sides pass.
