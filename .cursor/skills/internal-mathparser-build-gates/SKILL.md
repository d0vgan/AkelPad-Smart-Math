---
name: internal-mathparser-build-gates
description: >-
  Internal MathParser build/test gate rules (sequential Basic then C++, compile
  error and warning discipline, change-detection inventories, invocation, feature matrix,
  C++ static analysis, stress, factorint and docs index checks, behavior probes, bitness, performance).
  Not a user entry point — load only when referenced by mathparser-add-or-fix
  or mathparser-refactor.
disable-model-invocation: true
---

# Internal: MathParser Build And Test Gates

Load when deciding which gates apply, immediately before any compile/test run, or before probing behavior.

## Source inventories (single source of truth)

**Basic implementation sources** (trigger `Compile.bat` and formatter/copy regression):

- `MathParser.bas` and the modules it includes: `MathParserComplex.bas`, `MathParserFactorInt.bas`, `MathParserRawResult.bas`, `Inc/*.bi`
- `SmartMath.bas`, `SmartMath_About.bas`, `SmartMath_Config.bas`, `SmartMath_Format.bas`, `SmartMath_CopyNormalize.bas`, `SmartMath_Globals.bi`, `SmartMath_Menu.bas`
- plus any other Basic implementation module

**Formatter / copy test sources** (also trigger formatter/copy regression):

- `tests/FormatterRegressionTests.bas`, `tests/FormatterTest_Globals.bas`, `tests/CopyRegressionTests.bas`

**Basic smoke triggers** (`RunSmokeTests64.bat`; also `RunSmokeTests32.bat` when bitness coverage applies):

- `tests/SmokeTest_MathParser.bas` or other **regular** Basic test modules under `tests/` (including `tests/WidthGenericDecimal.bi`); **not** `tests/StressTest_MathParser.bas`
- `MathParser.bas` or any module it includes (above)
- generated Basic test data included by the smoke test: `tools/*_generated*.bas`
- precaution: `SmartMath.bas` / `SmartMath_Format.bas`

**C++ triggers** (`cpp/BuildTests_vc2022_x64.bat` then `cpp/Tests_MathParser.exe`):

- `cpp/MathParser.cpp`, `cpp/MathParser.hpp`, `cpp/MathParserInternal.hpp`, `cpp/MathParserComplex.cpp`, `cpp/MathParserFactorInt.cpp`, `cpp/MathParserRawResult.cpp`, `cpp/tests/Tests_MathParser.cpp`
- generated C++ test data included by the tests: `tools/*_generated*.cpp.inc`
- plus any other C++ parser or **regular** test source/header under `cpp/` (**not** `cpp/tests/StressTests_MathParser.cpp` alone)

**Stress triggers** (`RunStressTests64.bat`; also `RunStressTests32.bat` when bitness coverage applies; and/or `cpp/RunStressTests_vc2022_x64.bat`):

- `tests/StressTest_MathParser.bas`, `RunStressTests64.bat`, `RunStressTests32.bat`
- `cpp/tests/StressTests_MathParser.cpp`, `cpp/BuildStressTests_vc2022_x64.bat`, `cpp/RunStressTests_vc2022_x64.bat`, `cpp/BuildStressTestsAnalyze_vc2022_x64.bat`
- A new or changed elevated soft-cap / nest-pressure case belongs only in those stress sources (smoke-tests "Stress suite"); editing them is what triggers this gate. Soft-cap **boundary** cases (95/96/97) stay in smoke / regular C++ tests.

**Feature matrix triggers** (`cpp/RunFeatureMatrixTests_vc2022_x64.bat`, instead of the single C++ build/run):

- adding, removing, or moving code across an `#if SMARTMATH_*` boundary (`SMARTMATH_COMPLEX_NUMBERS`, `_TIME_VALUES`, `_LAMBDA_FUNCTIONS`, `_FACTORINT`) in C++ parser or test sources
- a new builtin, constant, or test that exists only with one feature

**Factorint triggers** (`RunFactorintTimeoutTests.bat`, in addition to smoke):

- `MathParserFactorInt.bas`, `tests/SmokeTest_Factorint.bas`

**Docs index triggers** (`cpp/CheckDocsFunctionIndex.bat`):

- `USAGE_AND_SYNTAX.md` "Quick index", or any change to `FunctionNames` (added, renamed, or removed builtin)

**Non-triggers alone:** `USAGE_AND_SYNTAX.md` outside the Quick index, `.cursor/` skill/rule/process-doc edits, unrelated notes, probe tools (`tools/NegBandProbe.bas`, `cpp/calc.cpp`, `tools/calc.bas`). An edit to either calc tool instead requires rebuilding both calc tools and comparing them (parity skill "Calc tools").

When unsure whether a file affects runtime behavior, treat it as a trigger.

## Invocation

The batch files pause at the end; run them non-interactively:

| Gate | Working directory | Command |
|---|---|---|
| Compile | repo root | `cmd /c "Compile.bat < nul"` |
| Formatter | repo root | `cmd /c "RunFormatterTests.bat < nul"` |
| Copy | repo root | `cmd /c "RunCopyRegressionTests.bat < nul"` |
| Smoke | repo root | `cmd /c "RunSmokeTests64.bat < nul"` (always 64-bit; compiles `SmokeTest_MathParser64.exe` itself). 32-bit: `cmd /c "RunSmokeTests32.bat < nul"` (always 32-bit; compiles `SmokeTest_MathParser32.exe`) |
| Basic stress | repo root | `cmd /c "RunStressTests64.bat < nul"` (always 64-bit; compiles `StressTest_MathParser64.exe`; not part of smoke). 32-bit: `cmd /c "RunStressTests32.bat < nul"` (always 32-bit; compiles `StressTest_MathParser32.exe`) |
| C++ build | `cpp/` | `cmd /c "BuildTests_vc2022_x64.bat < nul"` |
| C++ run | `cpp/` | `.\Tests_MathParser.exe` (exit code 0 = pass) |
| C++ stress | `cpp/` | `cmd /c "RunStressTests_vc2022_x64.bat < nul"` (builds and runs `StressTests_MathParser.exe`; not part of regular C++ tests) |
| C++ analyze | `cpp/` | `cmd /c "BuildTestsAnalyze_vc2022_x64.bat < nul"` (`/std:c++17 /W4 /analyze`; builds only, then delete the ignored `Tests_MathParser_analyze.exe`; the `*.nativecodeanalysis.xml` files it writes are generated noise, never add them) |
| C++ analyze stress | `cpp/` | `cmd /c "BuildStressTestsAnalyze_vc2022_x64.bat < nul"` then `StressTests_MathParser_analyze.exe` (exit 0), then delete that exe. Same `/analyze` build as the test analyze gate; run it with the C++ stress gate so a fat frame cannot hide behind the release stress binary |
| Feature matrix | `cpp/` | `cmd /c "RunFeatureMatrixTests_vc2022_x64.bat < nul"` (builds and runs all 8 flag combinations; replaces C++ build + run) |
| Factorint | repo root | `cmd /c "RunFactorintTimeoutTests.bat < nul"` (32 cases, 10 s limit each) |
| Docs index | repo root | `cmd /c "cpp\CheckDocsFunctionIndex.bat < nul"` |

Output is long: redirect to a file and search it for `FAIL`, `warning` and the final totals, rather than reading it whole. The C++ build is MSVC with the default language standard (C++14); do not use C++17 library features.

### Safer execution style (required)

- Prefer the simplest gate invocation form above, one gate per command, in the listed order.
- Run required gates in the foreground, not through a single custom orchestration wrapper (`Start-Process` chains, nested redirect pipelines, or multi-gate mega-scripts). Wrapper complexity can hide which step is running and make hangs look like parser/build failures.
- If a gate is interrupted, manually backgrounded, or its status is unclear, rerun that gate command directly from scratch and treat only the explicit rerun result as authoritative.
- Keep shell dialects explicit: use `cmd /c "..."` for batch gates; avoid mixing `cmd` syntax (`if exist`, `%...%`) into PowerShell command bodies unless wrapped in `cmd /c`.
- This safer approach applies to both Basic and C++ gates.
- Do not run compile/test/run steps in parallel. `Compile.bat` (SmartMath DLL), Basic tests, and C++ tests all read/compile the same MathParser sources; parallel execution can race on shared inputs/outputs and produce misleading failures.
- In particular, never overlap these pairs:
  1. DLL compile (`Compile.bat`, `Compile32.bat`, `Compile64.bat`) with any Basic/C++ test compile.
  2. DLL compile with any test run.
  3. Basic test compile/run with C++ test compile/run.
- For C++ gate triage, prefer this exact sequence as separate commands:
  1. `cmd /c "BuildTests_vc2022_x64.bat < nul"`
  2. `.\Tests_MathParser.exe`
  3. `cmd /c "BuildTestsAnalyze_vc2022_x64.bat < nul"`
- For Basic gate triage, prefer this exact sequence as separate commands:
  1. `cmd /c "Compile.bat < nul"`
  2. `cmd /c "RunFormatterTests.bat < nul"`
  3. `cmd /c "RunCopyRegressionTests.bat < nul"`
  4. `cmd /c "RunSmokeTests64.bat < nul"`
  5. optional by trigger: `RunFactorintTimeoutTests.bat`, `RunStressTests64.bat`
- After analyze succeeds, delete `cpp/Tests_MathParser_analyze.exe` (ignored artifact), and do not add `cpp/*.nativecodeanalysis.xml`.

## Behavior probes (not gates)

Use probes to reproduce and re-verify behavior; never to seed test expectations (smoke-tests flow).

- **Calc tools (preferred for probing either parser):** `cpp/calc.cpp` tests the C++ parser and `tools/calc.bas` tests the Basic parser. They are synchronized twins (parity skill "Calc tools"): the same command line gives the same output on both, apart from the parser differences listed in the parity skill. Both enable complex, time, and lambda support. Run `calc -h` for usage. Common forms: `calc "<expr>"`, `calc -f setup.txt "<expr>"` (setup lines first, so variables and `ans` carry over), `calc x=5 -f cases.txt`, and expressions piped on stdin, one per line. Errors in files are prefixed `file:line:`; the exit code is 1 if any evaluation failed.
  - Build C++: `cpp/BuildCalc_vc2022_x64.bat` (from `cpp/`) → `cpp/calc.exe`. Build Basic: `tools/build_calc.bat` (from anywhere) → `tools/calc.exe`, 64-bit when FreeBASIC `bin\win64` exists. Rebuild after parser changes.
  - **Cross-check rule:** whenever a calc run on one side shows a wrong result, error, or crash, run the same command line on the other side before concluding anything, and report both outputs. A defect on one side is a candidate defect on the other until verified.
- **C++, one expression:** `cpp/Tests_MathParser.exe --eval "<expr>"` (or `--eval --complex "<expr>"`) prints the result with default flags (complex off unless `--complex`); rebuild with the C++ test build after parser changes.
- **Basic, one expression:** `tools/NegBandProbe.bas` evaluates one expression from the command line (`--complex` first to enable complex mode; time and lambdas keep parser defaults). `tools/build_neg_band_probe.bat` (from the repo root) builds the 32-bit `tools/NegBandProbe.exe`, which the `tools/gen_*.py` generators also use; rebuild after parser changes. For a 64-bit probe, from the repo root with `C:\tools\FreeBASIC` and its `bin\win64` on `PATH`: `fbc -arch x86_64 -s console -O 2 tools\NegBandProbe.bas MathParser.bas -x <temp>\NegBandProbe64.exe` (output outside the repo, or delete it when done). For a 32-bit calc, run `tools/build_calc.bat` on a machine without `bin\win64`, or call `fbc` without `-arch x86_64` the same way.
- **Probing `HEAD`:** to tell whether a difference predates the current diff, build the probe from a temporary `git worktree` outside the repo (protect-workspace); never `git checkout` over the working tree. If the probe source differs from `HEAD` or is missing there (`git diff HEAD -- tools/NegBandProbe.bas tools/calc.bas cpp/calc.cpp`, `git ls-files`), copy the current probe source into the worktree first; an older copy may not print results.
- **Bitness:** `RunSmokeTests64.bat` always builds 64-bit (`-arch x86_64`) and `RunSmokeTests32.bat` always builds 32-bit (`-arch 386`). The default Basic smoke gate is the 64-bit runner. `RunStressTests64.bat` / `RunStressTests32.bat` follow the same always-64 / always-32 split; the default Basic stress gate is the 64-bit runner. The plugin ships both (`Compile32.bat` / `Compile64.bat`). For numeric, literal-parsing, shift, or overflow changes, also run `RunSmokeTests32.bat`: 32-bit x87 extended precision can hide double rounding and overflow, and FreeBASIC 64-bit constant handling can differ. For the same changes on the C++ side, also run `cpp/BuildTests_vc2022_win32.bat` then `cpp/Tests_MathParser.exe`. When a stress trigger also needs bitness coverage, also run `RunStressTests32.bat`.
- **Type configurations:** a change to numeric code, limits or tests also has to work for other `SmFloat`/`SmInt`/`SmUInt` choices (coding-standards "Numeric types and limits"). Narrow C++ (MSVC): `cl /EHsc /I. /DSMARTMATH_FLOAT_TYPE=float /DSMARTMATH_INT_TYPE=int /DSMARTMATH_UINT_TYPE=unsigned tests\Tests_MathParser.cpp MathParser.cpp MathParserComplex.cpp MathParserFactorInt.cpp MathParserRawResult.cpp` (that line leaves `SMARTMATH_COMPLEX_NUMBERS` at 1, so it compiles `MathParserComplex.cpp`; a command that passes `/DSMARTMATH_COMPLEX_NUMBERS=0` omits that file) (outputs outside the repo; the run executes only the width-generic suites). Wide C++ (emscripten, 128-bit int and `long double`): the same sources with `em++ -std=c++17 "-DSMARTMATH_FLOAT_TYPE=long double" -DSMARTMATH_INT_TYPE=__int128 "-DSMARTMATH_UINT_TYPE=unsigned __int128"` and `node` (emscripten prints and parses `long double` through double precision, so the width-generic suite compares prefixes there). Narrow Basic: `fbc -arch x86_64 -d SM_NARROW_TYPES tests\SmokeTest_MathParser.bas MathParser.bas -x <temp>\narrow.exe` (Single/Long/ULong; also the formatter, factorint and calc builds). fbc has nothing wider than 64 bits. `RunTypeProfileTests.bat` runs the whole set that MSVC and fbc can do (`powershell -File tools\check_type_literals.ps1 -Strict` for hard-coded widths, Basic narrow, C++ float/int/unsigned and C++ double/int/unsigned) and prints one PASS/FAIL line per gate; it writes only to `%TEMP%\smartmath_profiles`. Wrap code that is bound to one width in `SM_FIXED_WIDTH` / `SM_FIXED_WIDTH_BEGIN..END` so the checker allows it (unbalanced markers are reported).
- **Performance:** for refactors of hot paths (evaluation loop, scalar arithmetic, array walks), load `.cursor/skills/mathparser-add-or-fix/flows/hot-path-and-memory.md` first. Compare `cpp/RunPerfBaseline_vc2022_x64.bat` timings before and after the change, and `tools/RunPerfBaseline.bat` when Basic hot-path cost can move. Run sequentially on an idle machine. Report the numbers; treat a consistent slowdown beyond run-to-run noise as a regression. C++ phase split: `PerfHotPath_MathParser.exe` with `profile`. Do not copy those timings into smoke expected values. After a mapped-path change, keep `hot-path-and-memory.md` current.

## Compile, build error and warning discipline (Required)

On any build/compile failure or compiler warning (`Compile.bat`, `Compile32.bat`, `Compile64.bat`, formatter/copy/smoke/stress/factorint batches, `cpp/BuildTests_vc2022_x64.bat` / `_win32.bat`, `cpp/BuildStressTests_vc2022_x64.bat`, the feature matrix, related toolchains):

- **Toolchain stop:** if the batch is missing or the failure is the environment (FreeBASIC path, MSVC toolset), stop immediately. Report the blocker and the last output. Do not edit sources to work around it, and do not spend the 3-iteration loop on it.
- Assume the toolchain is right; "compiler bug" is last resort after the checklist.
- Fix the **first meaningful error**; ignore cascading diagnostics until it is gone.
- Smallest direct fix only; no drive-by refactors.
- One hypothesis → one edit → one compile/build. If diagnostics do not improve, **roll back** that edit before the next hypothesis.
- Checklist before blaming the compiler, in order:
  1. Touched files saved, and they are the files the build compiles
  2. Includes/modules (`Compile.bat` ↔ `Compile32.bat`/`Compile64.bat` parity, C++ headers)
  3. Types, signatures, and declaration order (Basic `byref`/`byval`; C++ const/member/static, arity, a type used before its `using` declaration)
  4. Generated or copied code (stale `.obj`/`.exe`, wrong output path)
  5. Arch/flags (`-arch`, MSVC config, bitness)
  6. Clean rebuild (incremental artifacts)
  7. Toolchain versions (FreeBASIC path, MSVC toolset)
  8. API/parity drift (renamed helpers, moved declarations, Basic vs C++)
- **Hard loop limit:** after **3** failed fix-compile iterations on the same primary error or warning, stop, summarize facts (first diagnostic text, files changed, hypotheses tried, rollback status), and ask for human review — do not invent workarounds or disable checks.

### Warnings

A warning is a finding, exactly like an error. A build that exits 0 but prints a new warning has not passed.

- **Look for them every time.** Redirect each build to a file and search it for `warning` as well as `error` / `FAIL`: MSVC prints `warning C####` (compiler), `warning D####` (driver) and `warning LNK####`; `fbc` prints `warning` lines before the program runs (smoke, stress, formatter, copy, factorint, `Compile.bat`). The profile gate keeps its logs in `%TEMP%\smartmath_profiles` (`cpp_*\build.log`, `smoke_narrow.log`); scan those too. The C++ analyze gate below is where the stricter MSVC diagnostics (C6326, C4127, ...) appear; the plain test builds do not print them.
- **Baseline.** Warnings already present before your change are pre-existing: note them in the report, do not fix them unless asked, and do not let them hide new ones (compare by message number, file and line text, not by count). Every warning your diff adds or moves into new code must be fixed. When unsure, build the same flags from `HEAD` (a temporary worktree outside the repo, as for probes).
- **Read before fixing.** Take the first new warning, read the diagnostic number and the exact line, and decide which kind it is:
  1. a real defect (uninitialized value, narrowing or sign change, unreachable code, ignored result, shadowed name): fix the code, and add or adjust a test when behavior could differ;
  2. a type-configuration artifact (a comparison or condition that folds to a constant for one `SmFloat`/`SmInt`/`SmUInt` choice, such as C6326 "Potential comparison of a constant with another constant" or C4127 "conditional expression is constant"): keep the check, but make it width-generic without a runtime constant condition. In `cpp/tests/Tests_MathParser.cpp` compare through the `widthgeneric::same()` / `greater()` helpers; in parser code use a `static_assert`, a template overload or tag dispatch (the build is C++14, no `if constexpr`; see `ddMulExactBy`); in Basic use `SM_STATIC_ASSERT` or `#if`.
- **Never silence.** No `#pragma warning(disable)`, `/wd`, `NOLINT`, `#pragma GCC diagnostic`, `(void)` or a cast on a value that is used, removed checks, or changes to the warning flags in the `.bat` files (`/W4 /analyze` stays). If a warning looks like a false positive, show the evidence and ask instead of suppressing it.
- **Same discipline as errors:** smallest direct fix, one hypothesis per rebuild, roll back an edit that did not clear the warning, and apply the hard loop limit.
- **A fix must not move the problem.** After clearing a warning rebuild every build that compiles the file (analyze, x64, win32 and VC2017 for C++; the narrow and mixed profiles for width-sensitive code; Basic `Compile.bat` and smoke for Basic) and confirm no new warning appeared elsewhere.

## Test and guard execution order (Required)

- Always run sequentially — **never in parallel**. Each gate must exit 0 and print no new warning (see "Warnings") before the next starts, except for the `Compile.bat` exception below.
- Explicitly: no overlapping DLL compile, test compile, or test run steps on either side. MathParser implementation files are shared by DLL and tests, so compile/run concurrency is forbidden.
- **Any test failure** (formatter, copy, smoke, stress, factorint, C++, feature matrix): handle each failing value with mathparser-add-or-fix `flows/smoke-tests.md` "Handling a test mismatch" before changing code or expectations (re-derive the expected value first; floating-point inaccuracy is allowed). Some suites stop at their first failing row; after a fix, rerun until the suite is clean rather than assuming one failure was the only one.
- **Exception:** if `Compile.bat` failed, still run `RunFormatterTests.bat` then `RunCopyRegressionTests.bat` so those regressions stay visible. After fixing compile, rerun `Compile.bat` and both regression batches.
- When Basic and C++ gates are both required, complete **all** required Basic gates first; a failed Basic gate blocks C++:
  1. `Compile.bat`
  2. `RunFormatterTests.bat` then `RunCopyRegressionTests.bat`
  3. `RunSmokeTests64.bat` (and `RunSmokeTests32.bat` when bitness coverage applies), then `RunFactorintTimeoutTests.bat` when triggered, then `RunStressTests64.bat` when stress is triggered on the Basic side (and `RunStressTests32.bat` when bitness coverage applies)
  4. `cpp/BuildTests_vc2022_x64.bat` then `cpp/Tests_MathParser.exe`, or the feature matrix when triggered; then the C++ analyze gate (same triggers, not part of the feature matrix); then `cpp/RunStressTests_vc2022_x64.bat` when stress is triggered on the C++ side, then the C++ analyze-stress gate (build, run, delete) in that same stress trigger
  5. Docs index check, when triggered (no build dependency; may also run alone for docs-only changes)

## Gate: Compile (`Compile.bat`)

- Run only when a **Basic implementation source** changed.
- If you edit `Compile.bat`'s module list, keep `Compile32.bat` and `Compile64.bat` in lockstep (same sources, same order; only `-arch` / `-x` / arch flags may differ).
- On failure or a new warning: toolchain stop, otherwise compile, error and warning discipline.

## Gate: Formatter + copy regression

- Run **both** when a **Basic implementation source** or a **formatter/copy test source** changed.
- `RunFormatterTests.bat` → `FormatterRegressionTests.exe`; then `RunCopyRegressionTests.bat` → `CopyRegressionTests.exe`.
- On failure: toolchain stop, otherwise mismatch handling (execution order section), then fix format/copy sources or tests until exit 0.

## Gate: Basic smoke (`RunSmokeTests64.bat` / `RunSmokeTests32.bat`)

- Run only for **Basic smoke triggers**. `RunSmokeTests64.bat` must pass before any required C++ gate.
- Also run `RunSmokeTests32.bat` when bitness coverage applies (numeric, literal-parsing, shift, or overflow changes).
- Failures are blockers: toolchain stop, otherwise mismatch handling (execution order section), then fix and rerun until pass.
- Does **not** compile or run the stress suite (`StressTest_MathParser64.exe` / `StressTest_MathParser32.exe`).

## Gate: Stress (Basic and/or C++)

- Run only for **stress triggers**. Basic stress after smoke (when both are required); C++ stress after the regular C++ build/run (or feature matrix) and analyze when those are required.
- Basic: `RunStressTests64.bat` → `StressTest_MathParser64.exe` (and `RunStressTests32.bat` → `StressTest_MathParser32.exe` when bitness coverage applies). C++: `RunStressTests_vc2022_x64.bat` → `StressTests_MathParser.exe`.
- After the release C++ stress exe passes, run the analyze stress gate: `BuildStressTestsAnalyze_vc2022_x64.bat` (build only), then `StressTests_MathParser_analyze.exe` must exit 0, then delete that exe. Release `/O2` frames are smaller than `/analyze`; a stack overflow only in the analyze exe is a failure, not a reason to lower the depth **and not a reason to raise the linker stack** (`/STACK`, `editbin`, manifests, etc.).
- These executables are **not** smoke / `Tests_MathParser`; new stress cases go only into `tests/StressTest_MathParser.bas` and `cpp/tests/StressTests_MathParser.cpp` (smoke-tests "Stress suite").
- Failures are blockers: toolchain stop, otherwise mismatch handling, then fix and rerun until pass. Long-running; do not fold into smoke or regular C++ gates.

## Gate: C++ build/test

- Run only for **C++ triggers**, after every required Basic gate passed.
- Build failure or a new warning in the build output: toolchain stop, otherwise compile, error and warning discipline.
- Test failure: mismatch handling (execution order section), then fix → rebuild → rerun until pass.
- When the feature matrix is triggered, it replaces the single build/run; a failure names the flag combination to reproduce.
- Does **not** compile or run `StressTests_MathParser.exe`.

## Gate: C++ analyze (`cpp/BuildTestsAnalyze_vc2022_x64.bat`)

- Run for **C++ triggers**, after the C++ build/run passed. It compiles the tests and parser with `/std:c++17 /W4 /analyze /wd4100` and runs nothing; it is the only gate that shows C6326, C4127, null-dereference, uninitialized-use and similar diagnostics.
- Success is exit 0 **and zero new warnings**. At the time of writing the tree is clean, so any `warning` line in the output is new: fix it by the warnings rules above, then rerun until the output has none. Compare against a `HEAD` build if a warning looks pre-existing.
- Cleanup: delete `cpp/Tests_MathParser_analyze.exe` (ignored by git) and do not add the `cpp/*.nativecodeanalysis.xml` files it writes.

## Gate: C++ analyze stress (`cpp/BuildStressTestsAnalyze_vc2022_x64.bat`)

- Run for **stress triggers** on the C++ side, after `RunStressTests_vc2022_x64.bat` passed. Same flags as the test analyze gate (`/std:c++17 /W4 /analyze /wd4100`). The batch builds only.
- **Default process stack only.** Do **not** pass `/link /STACK:…`, run `editbin /STACK`, or otherwise enlarge the stack for this exe (or for `BuildStressTests_*.bat`). The point of the analyze-stress gate is that MathParser must survive the stress suite with **thick `/analyze` frames on the default Windows stack** (~1MB). Hiding an overflow by growing the stack defeats the gate.
- Smoke, regular C++ tests, and both stress suites consume **600 kB** of that default native stack before MathParser runs (`tests/HostStackConsume.bi`, `cpp/tests/HostStackConsume.hpp`). Leave the linker stack size unchanged.
- Then run `cpp/StressTests_MathParser_analyze.exe`. Success is exit 0 (every stress case passed, no stack overflow).
- Zero new warnings, same rule as the test analyze gate.
- Cleanup: delete `cpp/StressTests_MathParser_analyze.exe` and do not add `cpp/*.nativecodeanalysis.xml`.
- If analyze-stress stack-overflows while release stress passes: fix the parser (heap-iterate / trampoline the path that still OS-recurses under thick frames). Do not raise `/STACK` and do not weaken the stress depths solely to silence the gate (see Stress gate above).

## Gate: Factorint (`RunFactorintTimeoutTests.bat`)

- Run only for **factorint triggers**, after smoke passed. Exit 124 is a timeout (a performance regression, not a mismatch); any other non-zero exit is a failing case handled like a smoke failure.

## Gate: Docs index (`cpp/CheckDocsFunctionIndex.bat`)

- Compares the `USAGE_AND_SYNTAX.md` Quick index with `FunctionNames` in `MathParser.bas`. It does not resolve aliases, so it already fails on the clean tree, listing aliases (`arcsin`, `prod`, `sorted`, ...) as "Unknown in docs".
- Run it before and after the change and compare: only lines the change added are findings. Fix those in the docs or the name table; do not edit the checker in the same task unless asked.
