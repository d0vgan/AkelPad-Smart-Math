# Coding Standards (Parser Implementation)

Load when writing or editing Basic/C++ parser implementation (skip for docs-only or gate-only work). This file is the single home for the rules below; other flows link here instead of restating them.

Architecture and design patterns while analyzing, planning, or editing: `.cursor/skills/mathparser-add-or-fix/flows/design-practices.md` (report better approaches for existing code; apply them automatically to new code).

## Helper reuse and optimization

- Search for an existing helper that covers or nearly covers the need before adding one.
- User-function and lambda body, parameter, and definition rules already share one helper per rule (user-functions-and-lambdas flow). Extend that helper. Do not add a second copy for the other surface.
- **Comparison / equality / ordering / dedupe:** every scalar compare path (operators, `sort` / `sortby`, `unique` equality, `clamp`, mixed `min`/`max`, array element compares) must call the shared compare helpers (`CmpScalarValuesForCompare` / `cmpScalarValuesForCompare`, `CmpRealScalars` / `cmpRealScalars`, and the sort-order variant). Do not reimplement float `<` / `==` for scalars. `unique` hashing follows numeric-behavior (exact-int keys when metadata is present at/above `2^53`).
- If close: extend it and migrate old and new call sites; keep it hot-path efficient.
- Cost, memory, and the Basic/C++ hot-path map: `.cursor/skills/mathparser-add-or-fix/flows/hot-path-and-memory.md`. Keep that file current when a mapped path changes.
- Otherwise add a **narrow** new helper (no overlapping responsibilities).
- Reuse existing locals/state before adding temporaries.
- Keep project indentation and clean nested blocks.

## Line endings

An edit keeps the newline sequence that file already uses (CRLF or LF). Do not convert the file. A new file uses the same sequence as the sibling it was split from, or as the other files of that kind in the same directory. When a working copy's endings differ from that established sequence, restore the endings and leave the bytes of each line alone. Restoring endings is not `git checkout` or `git restore` of the whole file.

## C++ class shape

C++ helper placement follows `.cursor/skills/mathparser-add-or-fix/flows/cpp-class-design.md`: a `MathParser` method only when it reads or writes session state. Basic stays procedural; do not restructure `MathParser.bas` to match C++ types.

## Per-evaluation state (Basic)

`ParserSession` (`gSession` in `MathParser.bas`) is the per-evaluation parse, nest, and error context. There is one module instance; it is not a multi-session type.

Prefer a return status when only the caller, or a short chain, needs the code. The codes belong to that function: `0` is success, and each non-zero value is an error that function's own caller understands. Do not add a process-wide code table for a status that one chain uses. `ValueApplyBinarySmInt` is the example: it returns `0` for success, `1` for a plain failure, and `2` for a wide-float `%` range error. Test an Integer status with `= 0`. In FreeBASIC a Boolean success is `-1`, so the status must not be used as a Boolean.

Use a `ParserSession` field when many distant readers share the same fact (`parseError`, `lastErrorText`, nest, stream, syntax check). Do not add a `dim shared` for either a return status or a session field.

Stay module-level (not on the session):

- Process-wide tables and feature knobs: `variables`, `userFunctions`, `Parser_SupportComplexNumbers`, `Parser_SupportTimeValues`, `Parser_SupportLambdaFunctions`, `Parser_ShowErrorLine`.
- `nestStack`, because `PtrStack` is non-copyable. It is session-owned storage kept beside `gSession`.

### Soft-cap depth 128 (Basic nest trampoline)

Production limit `BOUND_EVAL_DEPTH_MAX` / C++ `kMaxEvalDepth` is **96**. Dual counters on Basic (do not unify without retuning smoke 95/96/97):

| Counter | Counts |
|---|---|
| `nestEvalSlotCount` | `NEST_KIND_UDF`, `NEST_KIND_LAMBDA`, `NEST_KIND_EXPR` on `nestStack` |
| `boundEvalDepth` | UDF/lambda nest pushes, plus idle `EvaluateUserFunction` bumps (no nest slot) |

`NEST_KIND_ROOT` and `NEST_KIND_HO_CONT` do **not** count. Expression nests often need **N−1** heap frames for N wrappers (innermost leaf inline); Basic smoke uses `EXPR_OVER_DEPTH = 98` while some C++ nestTower/AST cases fire at 97 — document chosen overshoots in the test sources. Yield (`nestYield`) is control flow, not `parseError`; unwind with `NestParseStopped()`.

iif unselected-arm shape-check keeps `syntaxCheckDepth > 0` so indexing/bitwise stay stubbed. `iifArmSyntaxCheck` defers ordinary call arity on that walk; nest frames snapshot and restore it across a yield. Those nested spans trampoline-yield onto EXPR frames marked `syntaxCheck`; the trampoline restores `syntaxCheckDepth` on those frames and clears it before the parent iif reparses. Nested-iif arm validate and in-nest body syntax checks heap-drive a temporary frame above the live parent (`NestRunTrampolineAt`) instead of OS-recursing. Soft-cap still applies. Yield-off remains only for the idle fallback when no trampoline is live.

Pending call-site wait offsets use `nestPendingCallOffsetStack` sized to `UDF_CALL_STACK_MAX`. Overflow sets `PARSE_ERR_INTERNAL_EVAL_ERROR` and must not set `pushedWait`. Idle `NestRunBound` under a live trampoline (`NestDepth() > 0`) also sets INTERNAL — never `NestClearStack` under active frames.

#### Nest shapes matrix (C++ trampolines vs Basic)

Basic owns one unified heap trampoline (`NestRunTrampoline` / `NestHoDrive`). C++ splits the same soft-cap across specialized iterative walks — know which path owns a shape before editing:

| Shape | Parse | Eval soft-cap | Notes |
|---|---|---|---|
| Unary / paren / single-arg Call / 1-arg and 3-arg iif / index towers | `parseNestTower` | `evalNestSpine` | Production soft-cap is the limit. 1-arg `iif` expands a sole unpack argument on `evalNestSpine` |
| Multi-arg Call spines (`pow(pow(...),c)`, `unpack(1, iif(...), 20)`) | `parseNestTower`, including wide extra arguments on CallExtra frames | `evalNestSpine` (first-arg spine, or heap-eval of every argument when the first arg is not a spine; size-1 `ArrayOrParens` transparent) | Heap parse and the eval resume stack keep elevated towers off the native stack. Nested extra-arg spines must not recurse `evalNestSpine` on the OS stack. Do **not** enlarge `/STACK` for analyze-stress (build-gates) |
| UDF forwarding / `abs(g(x))` wraps | body compile | `evalUserFunctionCall` trampoline | Shared `applyUnaryOpToValue` with spine |
| sortby / filter (lambda + UDF keys) | deferred lambda syntax queue | `evalBuiltinHoUnary` | Index-based HO frames; both surfaces. C++ `Expr` / `EvalValue` teardown heap-walks unique_ptr towers and uniquely owned nested `lambdaProgram` ASTs so occupy + `/analyze` cannot overflow on destructor recursion. Empty nodes return immediately; the walk uses an 8-slot inline worklist and spills to heap only when that frontier grows. Cost and remaining ideas: hot-path-and-memory |
| Residual Binary / bushy AST | `parseDepth` | OS-recursion ceiling (`kMaxOsEvalRecursion`) | Override does **not** raise the OS ceiling |
| Unselected iif arm | parse of full input | `checkUnevaluatedCallShapes` depth charge | Basic parity: heap EXPR frames with `syntaxCheck` stubs |

C++ keeps a typed enum for the same choice (`FloatModuloStatus` from `tryApplyFloatModulo`). It does not copy Basic's integer numbers. Do not add a `MathParser` member or a file-scope static to mirror a call result (cpp-class-design).

## Non-finite values

For a new operator or builtin, or a touched path whose behavior changes: whether `inf` / `-inf` / `nan` are accepted or rejected is a raise-concerns decision (standard math and typical calculator behavior). After the user decides, keep Basic/C++ parity and lock the decision with tests (including error text when rejecting). Settled per-function NaN rules (e.g. `sign(nan)`, `median` with any `nan`) and related numeric edge behavior live in `numeric-behavior.md` — do not expand them into `USAGE_AND_SYNTAX.md` function bullets (usage-docs "Audience").

## Undefined behavior and memory safety

No UB in C++ or Basic. Dangling pointers and use-after-free are evil and must not happen. Treat them as the same class of defect as stack corruption, heap/memory corruption, null-pointer dereference, out-of-range indexing, and every other form of undefined behavior. A path that "usually works" because the old buffer was not reused yet is still a defect. Raise every such finding per raise-concerns.

Do not keep a pointer, reference, iterator, C++ `T&` / `T*`, Basic `byref` alias, `StrPtr`, `c_str()`, or `data()` into a container, string, or array across any operation that can reallocate, move, grow, shrink, `redim`, `redim preserve`, `erase`, `push_back`, `emplace_back`, `insert`, `resize`, or rehash that storage. Copy the needed value, or keep an index, then grow. After growth, look the element up again. Index a `vector` / array after `push_back`; do not hold `back()` or `operator[]` by reference across that growth.

C++ examples that are defects: `const auto& item = vec[i];` then `vec.push_back(...)` then use `item`; `T& top = vec.back();` then `vec.push_back(...)` then use `top`; `Frame& fr = frames.back();` then `frames.push_back(...)`.

Basic examples that are defects: pass `arr(i)` `byref` into a call that can `redim preserve arr`; keep `StrPtr(s)` after `s` or its owning string array can move.

Reuse the existing helpers below instead of writing new checks:

| Need | C++ | Basic |
|---|---|---|
| Signed overflow checked **before** the operation (never by inspecting a wrapped result) | `tryAddSmIntChecked`, `trySubSmIntChecked`, `tryMulSmIntChecked` | `TryAddSmUIntChecked`, `TryMulSmUIntChecked` (unsigned) |
| Sign-magnitude form, so the most negative `SmInt` is never negated as a signed value | `uintMagnitudeOfSmInt`, `smIntFromNegatedMagnitude`, `tryGetExactSignMagnitudeFromScalar`, `makeScalarFromSignMagnitude` | `uintMagnitudeOfSmInt`, `TryGetExactSignMagnitudeScalar`, `ValueSetFromSignMagnitude` |
| Double → integer with a range check first | `tryRoundFloatToSmInt`, `tryRoundFloatToSmUInt`, `tryRoundHalfUpFloatToSmInt` | `TryRoundHalfUpFloatToSmInt` |

Range-check every double before converting it to an integer: C++ casts out of range are UB, and FreeBASIC `Int` / `CLngInt` wrap through `LongInt` for magnitudes `>= 2^63`.

## Numeric types and limits (Required)

The parser is retargetable: only `SmFloat`, `SmInt` and `SmUInt` name the numeric types (C++ `smartmath::SmFloat/SmInt/SmUInt`, Basic `SmFloat/SmInt/SmUInt`), and every limit, bound, tolerance and table derived from them lives in one file per language: `cpp/MathParserTypes.hpp` and `Inc/MathParserTypes.bi` (`kIntMax`/`SM_INT_MAX`, `kFloatSmIntBound`/`SM_FLOAT_SMINT_BOUND`, `kMaxExactIntFromFloat`/`SM_MAX_EXACT_INT_FROM_FLOAT`, `kMaxExactIntFromFloatOp`/`SM_MAX_EXACT_INT_FROM_FLOAT_OP`, `kTolLost*`/`SM_TOL_LOST*`, `pow10SmUInt`, `factorialInt`, the range helpers, ...).

- Never write `double`, `long long`, `int64_t`, `Double`, `LongInt`, `ULongInt`, `9223372036854775807`, `2^53`-style literals or `1ull << n` in parser code; use the types and the derived names above. Add a new derived limit to the type file, with a baseline `static_assert` / `SM_STATIC_ASSERT` that pins the default value.
- Name functions, constants and enumerators after the types they handle: `SmInt` / `SmUInt` (`tryMulSmIntChecked`, `kFloatSmIntBound`, `SM_FLOAT_SMINT_BOUND`, `RSK_SMINT`), never `SInt` / `UInt` or a width such as `Int64` / `UInt64`. Struct fields, accessors and locals (`exactInt`, `hasUInt`) and the `kInt*` / `kUInt*` / `SM_INT_*` / `SM_UINT_*` limit constants keep their short names.
- The float-to-integer range checks use the exclusive bounds (`isFloatInSmIntRange`, `isFloatInSmUIntRange`); never compare against `double(LLONG_MAX)` (that value rounds up to `2^63`).
- Code that must stay bound to a width (the binary64 `ddMulExact`, the 64-bit factorint algorithm, the libc extern block, binary64 test helpers) is wrapped in `SM_FIXED_WIDTH_BEGIN` / `SM_FIXED_WIDTH_END` (or a trailing `SM_FIXED_WIDTH`) and explains why.
- Width-generic code must compile without warnings for every type choice. A condition that folds to a constant in one configuration (C6326 "Potential comparison of a constant with another constant", C4127) is fixed, not suppressed: in tests use `widthgeneric::same()` / `greater()`, in parser code a `static_assert`, a template overload or tag dispatch (C++14), in Basic `SM_STATIC_ASSERT` / `#if`. See build-gates "Warnings".
- Tests that expect 64-bit / binary64 text are built only when `SMARTMATH_BASELINE_WIDTHS` (C++) / `SM_BASELINE_WIDTHS` (Basic) is set; width-generic expectations are derived by decimal-string arithmetic from the type widths (`widthgeneric` in `Tests_MathParser.cpp`, `tests/WidthGenericDecimal.bi`), never from the parser output or its own tables.
- `tools/check_type_literals.ps1 -Strict` must report zero hits outside the type files and the marked fixed-width regions.

## Integer metadata preservation (Required)

Promote a computed result to an exact int only when the result is certain: Bound H applies clearly, or an extra verification such as reconstruct / double-check of the calculated result succeeded. Do not promote when the result is uncertain or cannot be verified. MaybeExact is the Bound H promote helper; do not copy an input's exact metadata onto an unverified float just because the value looks integer (`random(2**30, 2**30)` stays float because `|v| >= B`).

Two tiers — do not conflate them:

1. **Provenance preserve** — exact-int inputs + integer-nature ops (checked SmInt/SmUInt `+−*/`, verified int×float promote / **pow·√·hypot reconstruct**, exact median/avg when divisible, trig/exp/ln named snaps, rounding builtins, bitwise, counts, and **digit-exact numeric literals**) keep exact metadata at full `SmInt`/`SmUInt` range via `makeScalarInt` / `ValueSetSmInt` (and uint peers). Do **not** route these through MaybeExact.
2. **Float-result promote (Bound H)** — a bare **computed** `SmFloat` (operation/function result, not a digit-exact literal) may gain exact metadata **only** through the single helper pair `makeScalarMaybeExact` / `ValueSetScalarMaybeExact` (and their shared extract `tryExtractExactSmIntFromFloatForPromote` / `TryGetExactSmIntFromFloatForPromote`). Promote when finite, integer-valued (`v == trunc(v)`), and `|v| < B` with  
   `B = 2^min(⌊p/2⌋, n−1)` where `p` = float mantissa digits and `n` = `SmInt` bits.  
   Code names: Basic `SM_MAX_EXACT_INT_FROM_FLOAT_OP`; C++ `smartmath::kMaxExactIntFromFloatOp` (baseline binary64+int64 → `2^26`). No call-site `|v| < B` checks; no second looser “restore up to full mantissa for ops” API.

`MAX_MAGNITUDE` = `2^mantissa` (baseline `2^53`): largest magnitude at which every integer is an exact float bit-pattern. Code names: Basic `SM_MAX_EXACT_INT_FROM_FLOAT`; C++ `smartmath::kMaxExactIntFromFloat`. Use the **Strict** extract (`TryGetExactSmIntFromFloat` / `tryExtractExactSmIntFromFloat`) only for **non-promote** questions (metadata↔shadow consistency, FactorInt gates, “is this float an exact integer within full exact-int-from-float range?”). Never as a parallel promote-to-exact path — sites that stamp exact from a float use MaybeExact (Bound H).

Exact signed/unsigned metadata (`exactInt` / `exactUInt` or equivalents) is first-class in Basic and C++:

| Where the integer comes from | exact-int | exact-uint |
|---|---|---|
| **Preserved (provenance):** integer op / verified reconstruct / intentional round-to-int / digit-exact literal / already-valid metadata | `SmInt` min…max | `0`…`SmUInt` max |
| **Promoted from a computed float (Bound H via MaybeExact only)** | exclusive `|v| < B` | nonnegative subset of that range |
| **Strict float identity (non-promote)** | within `MAX_MAGNITUDE` | within `MAX_MAGNITUDE` |

Rules:

- Never drop valid provenance metadata, including structure-only transforms (flatten, reshape, sort, reverse, dedupe, format, unpack). Prefer metadata-carrying scalar walkers over raw `double` buffers.
- Never promote a computed float with `|v| ≥ B` (Bound H), even when it is integer-valued within `MAX_MAGNITUDE` — false-exact risk from lost low bits (e.g. near `2^51`).
- Never round a non-integer into an integer, and never use a tolerance helper (such as `nearlyInt`) to stamp exact metadata.
- **Literals (input, digit-exact):** the written form is exact. Integer tokens (`1`, `1e2`) and decimals whose fractional digits are all zero after applying a decimal exponent (`1.0`, `2.00`, `1.0e3`, `0.123e4`) stamp full-range exact metadata from digit arithmetic — **not** Bound H / MaybeExact. A non-zero written fraction (`1.5`, `1.0e-1`) stays plain float. Do not demote `67108864.0` (or larger digit-exact forms that fit `SmUInt`) just because `|v| ≥ B`.
- **Verified pow / √ / hypot reconstruct:** float is only a candidate guess; stamp only after checked `SmUInt`/`SmInt` power (or `n*n`) matches the **exact** base. Signed float-assisted ByKind is mag-gated to `|base| < MAX_MAGNITUDE` (`2^mantissa`) so the float shadow holds the base. **Unsigned** ByKind is **not** mag-gated: large exact nonnegative bases (`|v| ≥ MAX_MAGNITUDE`) still try SmUInt reconstruct (`pow(2**62,1/2)`). That is provenance, not Bound H — do not confuse the `2^53` signed gate with Bound H `B`. A wrong float guess fails verify (missed exact), it does not false-stamp.
- **Aggregates:** float `sum` / `product` / `avg`/`mean` / `median` finishes use MaybeExact (Bound H), same as binary `+` — so `sum(1.5,1.5)` matches `1.5+1.5` when the float result is integer-valued under H. All-exact-int folds keep provenance. Non-divisible exact-sum avg / even median midpoints that are float also go through MaybeExact. `variance`/`stddev` stay plain float.
- **Complex / ratio:** Cartesian `FromFloats` / float-restore and ratio near-int stamp via MaybeExact (not Strict→`makeScalarInt`).
- Transcendental bodies call MaybeExact once on the float result; named snaps `0`/`±1` may use provenance `makeScalarInt` or MaybeExact (equivalent under H). Inverse/hyperbolic, `atan2`, `phase`/`polar`, float `sqr`, unverified `sqrt`, and a negative odd-root float fallback use the same finish.
- Time converters (`seconds`/`minutes`/`hours`/`days`), duration/duration divide, postfix `%` (`/100`), ratio near-zero `0`, equal-bound `random`, and C++ unary minus of a float also finish through MaybeExact. Equal-bound `random` does not copy the bound's exact metadata: `random(5,5)` promotes under H, `random(2**30,2**30)` stays float.
- Rounding builtins (`floor`/`ceil`/`round`/`trunc`/`int`) keep provenance stamps — intentional round-to-int.
- Applies when adding a builtin/operator or intentionally changing numeric behavior. A behavior-preserving cleanup keeps the metadata behavior it found.
- Keep Basic/C++ boundaries and errors aligned; lock display kind (`RSK_SMINT` vs floating) with tests where affected.
- **Signed `*` SmUInt promote:** when checked SmInt mul fails, try the sign-magnitude product into SmUInt (covers `INT_MIN*(-1)`, neg×neg → `2^63`, and both-nonneg above `INT_MAX`). Negative products promote only when they still fit SmInt (incl. `INT_MIN`). Keep `/`'s `INT_MIN/-1` path; `0-(-INT_MIN)` / `INT_MAX-(-1)` promote via checked add of magnitudes into SmUInt like unary `-INT_MIN`.

## ASCII rule (comments in source / headers)

Every character in a comment in source or header files must be in the byte range `\x00-\x7F` (7-bit ASCII). Applies to Basic and C++ implementation and tests: `MathParser.bas`, included `Inc/*.bi` and other Basic modules, `cpp/MathParser*.hpp` / `.cpp` and related headers/sources, `tests/*.bas`, `cpp/tests/*.cpp`, generated `.bas` / `.cpp.inc` tables, and any other project `.bas` / `.bi` / `.cpp` / `.hpp` / `.h` whose comments you add or change.

- No bytes above `\x7F` in comments: no en/em dashes, smart quotes, arrows, math symbols, non-Latin letters, or other non-ASCII.
- If a new or edited comment contains a non-ASCII character, replace it with an ASCII equivalent (`-`, `->`, `"`, `*`, `<=`, `sqrt`, plain Latin transliteration, etc.) before finishing the edit.
- End-user docs ASCII rule for `USAGE_AND_SYNTAX.md`: usage-docs flow.

## String constants naming

- String literals longer than one character → named constant; one-character literals may stay inline.
- Reuse an existing constant for the same literal.
- Names are semantic (`STR_*` in C++, `FB_STR_*` in Basic); no opaque `STR_0001` names.
