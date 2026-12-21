# Smoke / Parity Tests (Authoring Expectations)

Load when **adding or reviewing** test expectations (including stress), or when any test fails ("Handling a test mismatch"). Not needed when gates only run and pass (build-gates skill). For complex-domain cases, also read complex-support.

## Stress suite (not smoke / not regular C++ tests)

Elevated soft-cap / nest-depth **stress** cases are a separate combined suite. They are **never** added to smoke or to the regular C++ harness.

| Side | Source (combined suite) | Runner | Executable |
|---|---|---|---|
| Basic | `tests/StressTest_MathParser.bas` | `RunStressTests64.bat` / `RunStressTests32.bat` (repo root) | `StressTest_MathParser64.exe` / `StressTest_MathParser32.exe` |
| C++ | `cpp/tests/StressTests_MathParser.cpp` | `cpp/RunStressTests_vc2022_x64.bat` | `StressTests_MathParser.exe` |

- **Every new stress case** goes into those two sources (mirrored), not into `tests/SmokeTest_MathParser.bas` or `cpp/tests/Tests_MathParser.cpp`.
- Those two files are the **only** homes for stress coverage; they form one Basic↔C++ stress suite (parity skill).
- Production soft-cap **boundary** cases (e.g. 95 / 96 / 97 nest depth) stay in smoke / `Tests_MathParser.cpp`. Stress is for elevated override depths and long-running nest pressure.
- Basic can push deeper expression nests than C++ (heap trampoline vs recursive AST / native stack). Keep the same scenarios on both sides; expression depths may differ when C++ would overflow the native stack — document the chosen depths in the stress sources.
- What counts toward 128 (UDF / lambda / EXPR; not ROOT / HO; idle bound bump): coding-standards "Soft-cap depth 128". Soft-cap **boundary** and unselected-`iif` / nest-mix cases stay in smoke; elevated override stress is separate.
- Basic EXPR overshoot often uses **98** wrappers (`EXPR_OVER_DEPTH`); C++ nestTower/AST may fail at **97** for the same shape — mirror scenarios, document the constant in each harness.
- Soft-cap override for stress: Basic `smBoundEvalDepthMaxOverride`; C++ `MathParser::setMaxEvalDepthOverride`. Set the override **above** the expression depth so the soft cap does not fire before the stress depth is reached.
- Stress gates are separate from smoke / C++ run (build-gates "Gate: Stress").
- **C++ analyze-stress stack:** `BuildStressTestsAnalyze_vc2022_x64.bat` must keep the **default** process stack. Do not enlarge `/STACK` (or equivalent) so thick `/analyze` frames "fit". The gate exists to prove MathParser survives stress with fat frames; an analyze-only stack overflow means a path still OS-recurses too deep — fix by heap-iterating / trampolining that path (build-gates "Gate: C++ analyze stress"), not by growing the stack or silently shrinking stress depths.
- **Host stack occupy:** smoke, regular C++ tests, and both stress suites consume 600 kB of the native stack before MathParser is invoked (`tests/HostStackConsume.bi`, `cpp/tests/HostStackConsume.hpp`). Keep the default stack size.

## Coverage in `tests/SmokeTest_MathParser.bas`

- Normal behavior; invalid arity/types; array/scalar combos when arrays apply; variadic min + extra args when applicable.
- When a function or operator accepts arrays, include `()`. Those expectations come from empty-array-policy and `USAGE_AND_SYNTAX.md`. Python `sum([])` and `math.prod([])` are not the reference. An empty `range` span follows Python and is `()`.
- 1-arg or variadic functions: one normal single-arg case, one single-arg edge, one overflow/range case when the domain has limits.
- Regression cases for fixed defects (fix-behavior flow).
- When touching compare / sort / unique / clamp / min-max ordering: include regressions that keep distinct exact integers above `2^53` distinct, and time-vs-NaN unordered / NaN-first cases (numeric-behavior "Shared scalar comparison"). Prefer exact-string or `hex`/`uhex` near `2^53` so tolerant float compare cannot hide a demotion.
- Match existing naming and assertion style. Mirror equivalent cases into `cpp/tests/Tests_MathParser.cpp` (parity skill).
- **ASCII rule (comments):** test comments (including generated `.bas` / `.cpp.inc` tables) must use only bytes `\x00-\x7F` — coding-standards "ASCII rule". Replace any non-ASCII character with an ASCII equivalent before finishing.
- The Basic main `tests(1 to N)` table and C++ `expectEval` **skip** a case whose signature duplicates an earlier one. Bump `N` when appending, and check each run's "Detected duplicate cases" count so a new case is not silently skipped.
- C++ parity rows construct a fresh `MathParser` per case; multi-step state checks (assign, then read) need a dedicated test.
- `ans` is always the last **successful** result (fix-behavior "`ans` is the last successful result"). Cover a fresh parser (`ans` is `0`), then a successful value, then errors that must leave that value unchanged: incorrect expressions, assignments, function/lambda definitions, function/lambda calls, and a successful nested call whose outer statement later fails. Include classic definitions, lambda-style definitions, and anonymous `sortby` / `filter` lambdas. Do not seed those expectations from parser output.
- Feature flags: time values and lambdas are **on** by default, so ordinary duration and lambda cases belong in the main tables; their option suites (`RunTimeValuesSupportOptionTests`, `RunLambdaFunctionsSupportOptionTests` and the C++ equivalents) are for behavior that depends on the flag. Only complex support is off by default; complex cases follow complex-support isolation. In C++, any case that needs a feature also sits inside that feature's `#if SMARTMATH_*` guard (complex-support flow).
- A user-function case and its lambda counterpart are one pair (user-functions-and-lambdas flow): classic definition, lambda-style definition, and the anonymous `sortby` / `filter` form when that form can express the rule.

## External reference for expected values (Required)

Applies to every expectation: `tests/SmokeTest_MathParser.bas`, `cpp/tests/Tests_MathParser.cpp`, `tests/StressTest_MathParser.bas`, `cpp/tests/StressTests_MathParser.cpp`, generated tables, coverage-audit batches.

- **Never** seed `expected` from current parser output (`Parser_TryEvaluateEx`, `parseAndEvaluate`, `calc.exe`, probes) — that locks bugs in.
- Derive expectations from:
  1. **Python** (`math` / `cmath` / `statistics` / project rules) — prefer `tools/verify_smoke_expected_vs_python.py` when it translates the expression; else a short script.
  2. Internal skills/flows for intentional project semantics Python does not model: `numeric-behavior.md` (trig snap, NaN per function, compensated `sum`, exact-int aggregates/compares, display digits), coding-standards (exact-int metadata), empty-array-policy, complex-support, percent/time rules. Keep `tools/verify_smoke_expected_vs_python.py` stubs aligned with those flows.
  3. `USAGE_AND_SYNTAX.md` only for **end-user** semantics it actually states (everyday signatures, Advanced Behavior overview, error policy phrasing). Do not invent USAGE bullets for edge cases — put the rule in numeric-behavior (usage-docs "Audience"). When USAGE and Python disagree on plain everyday math, verify by hand and fix whichever is wrong.
  4. IEEE / exact-integer rules when the above are silent (e.g. `nan==nan` → `0`, SmInt overflow promotion).
- After setting expectations, run both harnesses and handle every failure with "Handling a test mismatch" below.

### Expected string format

- **Floats:** C++ prints `'%.16g'` with the exponent padded to at least 3 digits. Convert Python accordingly: `'%.16g' % x` gives `1e-05` → write `1e-005`; `1.5e+20` → `1.5e+020`. Basic (FreeBASIC `str()`) matches except on exact decimal ties (parity skill), which is a floating-point display difference under "Handling a test mismatch"; keep tie inputs such as `1e15+0.5` out of exact-string tables.
- **Exact integers** (SmInt/SmUInt metadata) print every digit, not `%.16g` (`2**63` → `9223372036854775808`).
- **Non-finite:** `nan`, `inf`, `-inf`.
- **Complex:** real and imaginary parts each formatted as above, joined by `+`/`-`, suffix `i`; a zero part is omitted (`2i`, `3`); a unit coefficient prints as `i` / `-i` (`1+i`, `-i`).
- **Special display rules** override `%.16g` where documented. Rules that differ between Basic and C++ (the `±2^63` cases) are listed in the parity skill's known differences and use tolerant comparison.

### Comparison mode per harness

| Harness | Float comparison |
|---|---|
| Basic `ResultCloseEnough` (main table `RunCase`, band batches, most sub-suites, `cxLogBase`) and C++ `smokeResultCloseEnough` (parity rows, `expectEval`, the complex `ln`/`log` table) | same rule on both sides: equal or adjacent doubles, or within `16 * DBL_EPSILON * max(abs(a), abs(e))` (relative at every magnitude) |
| C++ hand-written `kRows` tables compared with `p.getResult() != row.expect`, Basic tables compared with `rt <>` (e.g. `cxFmtOk`) | **exact string** |

Both tolerant comparators treat an expected `0`, `±1`, or `±inf` strictly, compare complex results (last character `i`) part by part, and compare array results element by element with the same rules. Keep the two comparators identical; a change to one is a mirrored harness change. Limits to keep in mind when choosing where a case goes:

- The tolerance compares numeric values only. Near `2^53` it spans about ±32, and an exact integer equals a float with the same double value (`9223372036854775808` matches `9.223372036854776e+018`). Exact-integer results that must be checked digit for digit (SmInt/SmUInt metadata, values above `2^53`) belong in an exact-string table or are checked through `hex` / `uhex`.
- The tolerance is relative, so tiny values are checked as strictly as large ones (`1e-20` does not match `5e-20`, and `1e-20` does not match `0`); they belong in tolerant tables like any float.
- Exact-string tables are only for display/format checks (exponent width, base prefix, separators, duration, rational form) and digit-exact integers. Do not put general float results there: a last-digit floating-point difference would fail them (see "Handling a test mismatch").

### Generated tables

Both test suites include generated tables: `tools/*_generated*.bas` in `tests/SmokeTest_MathParser.bas`, and `tools/*_generated*.cpp.inc` in `cpp/tests/Tests_MathParser.cpp`. Any `tools/gen_*.py` that calls `NegBandProbe.exe` or `Tests_MathParser.exe --eval` (currently `gen_neg_band_cases.py` and `gen_new_coverage_tests.py`) takes its expectations from **parser output**.

- The generators do not build anything: before regenerating, rebuild `tools/NegBandProbe.exe` (`tools/build_neg_band_probe.bat`) and `cpp/Tests_MathParser.exe` (C++ test build) from the current sources. A missing or stale probe silently gives old-parser output, or falls back to C++.
- Treat a regeneration as a draft: diff it, and confirm every changed row against Python before committing.
- `gen_neg_band_cases.py` prefers the Basic probe (32-bit when built by `tools/build_neg_band_probe.bat`, while smoke runs 64-bit) and falls back to C++ `--eval`. Existing band tables may come from C++ output, so a regeneration can change rows where Basic differs (for example the `±2^63` cases in the parity skill) or where the two bitness builds differ. Keep the reference value for those rows.
- After a behavior fix, prefer editing the individual stale rows by hand over regenerating.
- Most tables exist in both languages (same base name, `.bas` and `.cpp.inc`); edit both copies of a row together. A few are one-sided (`naninf_mirror_generated.bas`, `pos_band_cases_generated*.cpp.inc`): mirror their cases into the other harness by hand only when the reflection gate requires it.

### Strange Python / principal-branch results

- Prefer a **real** value under project real-only semantics when applicable.
- Confirm with the **inverse** (`(-5)**3` = `-125` ⇒ `(-125)**(1/3)` = `-5`, not a complex root).
- Comment the test when diverging from Python's default branch.

### Errors

Prefer substrings from `USAGE_AND_SYNTAX.md` or documented error policy; do not copy ad-hoc parser text unchecked. C++ lowercases identifiers in unknown-name errors; use lowercase names in tests shared by both sides. Do not add an expected error for a rejection or limit that raise-concerns has not yet had the user decide.

## Handling a test mismatch (Required)

Applies to every failing expectation in smoke, stress, regression (formatter/copy), band/generated, and C++ tests.

1. **Re-derive the expected value independently** in Python (or the reference order above), from the expression, not from either parser's output. Show the computation in the progress note. Formatter and copy regression tests check formatting and copy normalization, which Python does not model: their reference is the formatter/copy rules and `USAGE_AND_SYNTAX.md`, and they always compare exact strings, so step 3 does not apply to them.
2. **The expected value was wrong:** correct it in every copy (Basic, C++, generated `.bas` / `.cpp.inc`) and list it in the report as old → new with the Python evidence.
3. **The expected value is right and the difference is only floating-point inaccuracy:** allowed, not a defect. That means the same mathematical result, rounded differently because a double has a limited number of fractional bits: a difference of a few ulps relative to the larger magnitude (accumulated rounding, `log(hypot(...))` versus Python's `log1p` form, a 16-digit decimal tie). Keep the Python value as the expected value and compare it with a tolerant comparator: move the case out of an exact-string table rather than copying the parser value into it. Note the allowed difference in a test comment when it is larger than one ulp.
4. **Anything else is a defect** (fix-behavior flow), even when the digits look close:
   - any difference in an exact integer or exact-int metadata, or a value that should be an exact integer printed as a float (or the reverse), except the parity skill's known differences;
   - wrong sign, magnitude, or digit count (a dropped or extra digit is not rounding);
   - a missing, extra, or snapped-to-`0` Cartesian part; `nan` / `inf` versus a finite value;
   - a value versus an error, or different error text;
   - display format (exponent width, base prefix, separators, duration format, rational form);
   - a difference larger than the harness tolerance. If it can still be explained by rounding (cancellation, ill-conditioned input), report it as a precision issue; do not widen a tolerance to make it pass.
5. **The user accepts a defect instead of fixing it:** record it in the parity skill's known differences (inputs, each side's value, the reference value). Keep the reference value as the expected value, with a comparator that accepts the difference; never copy the parser value into an exact-string table.
6. Do not change a comparator's tolerance as part of fixing a mismatch. A tolerance change is a separate, reported test-harness change, mirrored in Basic and C++.

### Rerun workflow for failing Basic and C++ tests (required)

- Use direct foreground commands, one step at a time; do not use orchestration wrappers for mismatch diagnosis.
- Basic rerun sequence (when Basic gates are involved):
  1. `cmd /c "Compile.bat < nul"`
  2. `cmd /c "RunFormatterTests.bat < nul"`
  3. `cmd /c "RunCopyRegressionTests.bat < nul"`
  4. `cmd /c "RunSmokeTests64.bat < nul"` (and `RunSmokeTests32.bat` when bitness coverage applies)
  5. optional by trigger: factorint/stress
- C++ rerun sequence (after required Basic gates are clean):
  1. `cmd /c "BuildTests_vc2022_x64.bat < nul"`
  2. `.\Tests_MathParser.exe`
  3. if needed for diagnostics quality: `cmd /c "BuildTestsAnalyze_vc2022_x64.bat < nul"`
- Do not run DLL compile, Basic test compile/run, and C++ test compile/run in parallel. They share MathParser sources; concurrent execution can produce misleading failures.
- Do not diagnose from a backgrounded or partially observed run; if execution state is unclear, restart the current step from scratch.
- Prefer direct gate outputs over custom wrappers when collecting evidence for mismatch handling.

## Value preservation in tests (Required)

Expectations encode correct math and structure; step 4 above lists what counts as a defect. In addition:

- Aggregates / structure-only builtins (`sum`, `product`, `reverse`, `unique`, `unpack`, `sort`, aliases): operands survive except for the operation itself.
- Operands with `inf`/`-inf`/`nan`: expected strings still show every nonzero Cartesian part, exact-int metadata when applicable, and duration formatting when applicable.
- `nan` is valid only when IEEE or documented domain rules require it — not from spurious `0*Inf` or display shortcuts. Wrapped integer overflow is never a valid expectation.
