# Numeric Behavior (Internal Reference)

Load when implementing, fixing, or testing numeric edge cases, NaN/Inf handling, trig snapping, aggregation accuracy, float display digit choice, or RNG detail. These rules are **agent/internal** — do **not** paste them into `USAGE_AND_SYNTAX.md` (usage-docs "Audience"). Lock them with smoke/parity tests and keep Basic/C++ parity. A brief Advanced Behavior note in USAGE is allowed only when usage-docs says so.

Accepted decisions below are already settled (raise-concerns "Already decided"). A **new** rejection or limit still goes through raise-concerns.

## Trig angle snap (`sin` / `cos` / `tan`)

Mirror `CalcSin` / `CalcCos` / `CalcTan` (Basic) and `calcSin` / `calcCos` / `calcTan` (C++):

- Snap only when the angle is a proved multiple of `pi/2` (and for `tan`, also `pi/4` odd multiples → `±1`). The residual is `fma(-n, multiple, x)`, not `x/multiple - round(x/multiple)`. Accept when that residual is within `tolQ * |multiple|`, with `tolQ = min(16 * epsilon * |k|, 1e-9)`, and half an ulp of `k * multiple` still fits that tolerance (`|k| <= 9.007e6`). `|k|` must also fit exact-int-from-float.
- Then `sin` / `cos` return exact `0`, `±1` from `k mod 4`; `tan` returns `0` on `pi` multiples and `±inf` on odd `pi/2` multiples (sign is the sign of `k`).
- Finite snap results `0` / `±1` stamp **SmInt** metadata (`isinstance(sin(0), int)` → `1`). A library result that is literally `0` or `±1` is stamped the same way. `±inf` stays float.
- Do **not** snap approximate constants: `sin(1e-10)`, `sin(3.14159265359)`, `cos(1.5707963268)` stay unsnapped (near-zero or wrong-sign residual relative to true `pi`).
- Past the proof bound the library value is the result. On 64-bit, `cos(1e12*pi)` is `0.9999999636275452` and `cos(2**51-1)` is `0.9992440500214199`. The 32-bit C runtime differs from those values by at most about `9.3e-5` relative. The large-angle rows keep the Python strings and accept a relative error of `2e-4`. An exact `0`, `±1`, or `±inf` still fails those rows.
- Basic `sin` / `cos` call the `msvcrt` exports through a `cdecl` pointer. The mingw import spills the argument to x87 `fsin` / `fcos` and does not match the 64-bit C runtime for large angles. A plain function pointer is stdcall in the 32-bit gcc build and crashes on the call. `tan` is already the C runtime import.

Python `math.sin` / `math.cos` without this snap is **not** the reference for those exact-multiple cases; the verifier stubs (`sin_sm` / `cos_sm` / `tan_sm`) must mirror the parser.

## `sign` and NaN

- Real `sign(nan)` → `nan` (not `0`). Plain compare `x < 0` / `x > 0` is wrong for NaN.
- `sign(±inf)` → `±1`. Complex `sign` stays `c/abs(c)` (coding-standards / complex-support for non-finite complex).

## Shared scalar comparison (Required)

Every scalar comparison, ordering, or equality site must go through the shared entry helpers — Basic `CmpScalarValuesForCompare` / `CmpScalarValuesForSortOrder` (and `CmpRealScalars` for real three-way), C++ `cmpScalarValuesForCompare` / `cmpRealScalars`. That includes comparison operators, `sort` / `sortby`, `unique` equality, `filter` predicates that compare, `clamp` bound checks, mixed `min` / `max` winner selection, array element compares, and compares inside user functions / lambdas. Do not reimplement float `<` / `==` at a call site.

**Real ladder** (`CmpRealScalars` / `cmpRealScalars`; neither operand NaN):

- Both sides have exact int/uint metadata → sign-magnitude integer compare
- Exact vs float (including when `|shadow| ≥ 2^53`) → `CmpSignMagnitudeWithFloat` / `cmpSignMagnitudeWithFloat` (never raw float shadows alone)
- Both float (no usable exact metadata) → float `<` / `>`
- NaN: comparison ops are unordered (`==` false, `!=` true); `sort` / `sortby` put NaN first; `unique` keeps only the first NaN
- ±Inf: normal float / sign-magnitude-with-float ordering

**Complex:** explicit `<` / `>` stay rejected. Equality and implicit ordering (`sortby`, `unique`, …) compare **per component** via the shared real compare (mixed exact-vs-float included). NaN in any Cartesian part keeps the unordered / sort-unique rules above.

**Time:** same top-level compare entry; early branch compares exact millisecond `SmInt` totals (time↔time, time↔a finite number whose `seconds * 1000` fits `SmInt`, and `±inf`, which may saturate to the extreme millisecond). A finite number whose millisecond total does not fit `SmInt` orders strictly outside every time (positive greater, negative less). Time vs NaN uses the same NaN policy as reals (ops unordered; sort NaN-first; unique first-NaN) — never map NaN to `0` ms.

**`unique` hash:** when exact-int/uint metadata is present and `|v| ≥ 2^53` (and per exact complex component), derive the hash from sign + magnitude (mix re/im the same way as the float Cartesian mix). Keep `+0`/`-0` canonicalization and the first-NaN short-circuit. Equality confirmation still uses the shared compare for two values of the same kind. A hash match is not enough on its own: a small real's IEEE bit key can equal a large exact integer's magnitude key (`unique(4607182418800017408, 1)` keeps both). A time and a number stay distinct elements even when compare treats the number as the same number of seconds (`1s == 1` is still `1`; `unique(1s, 1)` is `(00:01, 1)`). When the set contains a time, hash a time by its exact millisecond sign-magnitude and hash a number with the real key mixed by a domain tag. `unique(1s, 1000)` keeps both. Two times whose millisecond totals differ stay distinct even when `float(ms)` is the same.

**`gcd` / `lcm`:** `gcd(0,0)` and `lcm(0,0)` are exact `0`. An `SmUInt` lcm that does not fit stays a float, not an error.

**Real `sin` / `cos` / `tan`:** `nan` and `±inf` return `nan`. A finite angle with `|theta| >= 2^mantissa` (`SM_MAX_EXACT_INT_FROM_FLOAT`) is `numeric error in sin()` (same text for `cos` and `tan`).

**Complex `exp`:** a non-finite part, or a finite imaginary angle outside that same trig bound, is `nan` (both parts). That matches principal complex power. `exp(0)` stays `1`.

**Complex `acosh` of a real argument:** with complex support on, real `x` in `(-1, 1)` is `0 + acos(x)·i` (`acosh(0.5)` is `1.047197551196598i`, `acosh(0)` is `1.570796326794897i`, `acosh(-0.5)` is `2.094395102393195i`). Do not use `ln(z + sqrt(z-1)*sqrt(z+1))` on that interval: the magnitude is 1, and a hypot one ulp low becomes a real part of `-2^-53`. `acosh(1)` stays `0` and `acosh(-1)` stays `pi·i`. A nonzero imaginary part stays on the general path. Real-only mode still returns `nan` for `x < 1`.

## Exact-int promote vs false exact (Bound H)

coding-standards owns the two-tier rule (provenance preserve vs float promote). Summary for numeric tests:

- **Promote only when sure:** stamp exact int only when Bound H applies clearly, or when an extra verification such as reconstruct / double-check of the calculated result succeeded. Do not promote when uncertain or unverified.
- **Bound H:** `B = 2^min(⌊mant/2⌋, intBits−1)` → baseline `2^26`. Only `makeScalarMaybeExact` / `ValueSetScalarMaybeExact` may promote a **computed** float to exact.
- **May promote under H:** `1.5+1.5` → exact `3`; `sqr(sqrt(27))` → exact `27`; named trig snaps `0`/`±1`; `asin(0)`, `cosh(0)`, `atan2(0,1)`, `phase(1)`; whole-unit converters such as `seconds(1:00)` → exact `60`; equal-bound `random(5,5)` → exact `5`; small integer-valued float-op results with `|v| < B`.
- **Must stay float (no exact metadata):** large integer-looking float products near mantissa loss, e.g. `(2**51-8)*((5/2)+1e-12)`; any float-op result with `|v| ≥ B` even if `v == trunc(v)` (`sqr(sqrt(67108865))`, equal-bound `random(2**30,2**30)`); non-integer input decimals (`1.5`); `minutes(0:45)` → `0.75`.
- **Provenance still exact at full SmInt/SmUInt range:** `1+1`, `sqrt(81)`, `hypot(3,4)`, all-exact `sum(1,2)`, `floor(1.7)`, digit-exact literals (`1`, `1.0`, `67108864.0`, `0.123e4`), and verified reconstruct including large unsigned bases (`pow(2**62,1/2)`, `pow((2**32-1)**2,1/2)`) — Bound H does not apply to that stamp. Non-perfect large roots stay float (`pow(2**63,1/2)`).

## `%` and `mod`

One float helper per language (`TryApplyFloatModulo` / `tryApplyFloatModulo`), used by both the operator and `mod()`. Arrays stay elementwise; `mod((), 1.5)` and `() % 1.5` stay `()`. Complex values and durations stay rejected. Do not call `fmod` for the cases below that return early or error.

Per pair, in order:

1. Either argument NaN → `nan` (including a NaN beside an exact int past `2^53`).
2. Dividend `±inf` → `nan` (including `mod(inf, 0)` and `mod(inf, 2**60)`).
3. Divisor `±inf` and a finite dividend → that dividend, exact int metadata included. `mod(2**60, inf)` is the exact integer `2**60`.
4. Both sides have exact int/uint metadata → existing sign-magnitude trunc remainder (sign of the dividend). `3.0` is exact, so `mod(2**60, 3.0)` stays integer modulo. `5 % -2` stays `1`. `mod(10, 0)` is `numeric error in mod()`. `5%0` is `incompatible operands`.
5. Divisor `±0` → the same errors as integer zero. Do not call `fmod` (it would return NaN and raise invalid).
6. A finite operand whose magnitude is not below `IsMagBelowExactFloatLimit` / `isMagBelowExactFloatLimit` (magnitude `>= 2^53`, same cutoff as `sin`) → numeric error, unless step 4 already handled an exact-int pair. This includes a wide exact int mixed with a non-exact float, and a float that itself is that wide: `mod(2**53, 1.5)`, `mod(2**60, 1.5)`, `mod(2**64, 7)`, `mod(2**100, 7)`, `mod(1.123e+197, 7)`, `1e20%3`, and `mod(1.5, 2**100)`. `mod(2**53-1, 1.5)` is computed. `mod(1.123e-20, 7)` is computed. Function text: `numeric error in mod()`. Operator text: `numeric error in expression`.
7. Otherwise convert an exact int with magnitude `< 2^53` to that exact float, call `fmod`, and store the result with `ValueSetScalarMaybeExact` / `makeScalarMaybeExact` (Bound H). `7.5 % 2.5` is exact `0`. `5.5 % 1.5` is exact `1`. A zero remainder, including `-0`, promotes to exact `0`.

The remainder sign follows the dividend (`math.fmod`), not Python `%`. `5.5 % -2` and `mod(5.5, -2)` are `1.5`. `-5.5 % 2` is `-1.5`.

`fmod` runs only when both finite operands are below `2^53`. It is exact for those stored values. A tiny divisor can still make `|x/y|` exceed `2^53`, so the call stays `fmod` rather than `x - trunc(x/y)*y`. Basic calls libc `fmod` through `LibFmod`. C++ calls `std::fmod`. Expectations for the pairs that still call `fmod` come from Python `math.fmod`, then Bound H. If either CRT disagrees with that reference, stop and report it.

Operator `1:00%2` is `modulo operands must be integer values`. `mod(1+2i, 2)` is `incompatible operands`. A complex whose real and imag are both NaN is stored as a real NaN before the operator runs, so `(nan+nan*i)%3` is `nan`. Function `mod(1:00, 2)` keeps the text each side already produced: Basic `modulo operands must be integer values`, C++ `mod() expects integer values`.

## Aggregates: `sum`, `avg`/`mean`, `median`, `unique`, compares/sorts

- **`sum` / `product`:** all-exact-int folds keep exact metadata. Floating finishes use MaybeExact (Bound H; Neumaier for sum) so `sum(1.5,1.5)` matches `1.5+1.5` under H. Compensated example: `sum(1e100, 1, -1e100)` → `1`; `sum(0.1, 0.2, 0.3)` → `0.6`.
- **`avg` / `mean`:** integer inputs are summed and divided exactly when divisible (`avg(9007199254740993, 9007199254740995)` → `9007199254740994`). Non-divisible exact-sum quotient and float finishes use MaybeExact.
- **`median`:** any input `nan` → `nan`. When **every** arg has exact-int metadata, sort/midpoint on exact integers (not only large-mag cases): odd count keeps the middle item's metadata; even count with an integer midpoint stays exact (`median(1,3)` → `2`); a non-integer midpoint uses MaybeExact (`median(1,2)` → `1.5` float). Mixed/non-exact args keep `ScalarValue` metadata and order with the shared compare (`median(9007199254740993, 9007199254740995, 1.5)` → `9007199254740993`). Odd mixed count keeps the middle item's metadata. Even mixed midpoint uses the exact-integer midpoint when both middle items are exact, otherwise the overflow-safe float midpoint (`0.5*lo + 0.5*hi`) with MaybeExact, so `median(1e308, 1.5e308)` → `1.25e+308` and `median(-1e308, 1e308)` → `0`. Time median sorts exact millisecond totals; even count rounds half away from zero.
- **`variance` / `stddev`:** always plain float (no MaybeExact).
- **`hypot`:** when both legs have exact-int metadata, a zero leg returns `|other|` with metadata; otherwise sum-of-squares then the same perfect-square verify as `sqrt` (`hypot(3,4)` → exact `5`). Non-perfect / float fallback uses MaybeExact (Bound H).
- **`unique` / `sort` / compares / `clamp` / mixed `min`/`max`:** follow "Shared scalar comparison" above. Distinct exact integers above `2^53` (and SmUInt range) stay distinct and order by true integer value. `unique` keeps only the first NaN; later `nan` / `-nan` drop (USAGE Advanced Behavior may mention NaN uniqueness briefly; full exact-int rule stays here).
- Empty remaining values → `()` (empty-array-policy).

## Float display digits

- Prefer the shortest decimal that round-trips (often 15 significant digits); use 16 when 15 is not enough. Large binary64 magnitudes keep scientific form (`1e23` → `1e+023`).
- C++ / Basic / plugin formatter differences that remain intentional are listed in the parity skill (ties, `±2^63` display-only floats). Do not document digit heuristics in USAGE function sections.

## Random

- `rand` / `random` are seeded from the clock at start-up.
- C++ draws a full floating-point mantissa per call; keep Basic/C++ statistical contract (`random(a,a)` → `a`, range half-open) without putting RNG implementation text in USAGE.
- Equal-bound `random` finishes through MaybeExact only. Do not copy the bound's exact metadata. `random(5,5)` is exact `5`; `random(2**30,2**30)` stays float because `|v| >= B`.
- With complex support on, a nonzero imaginary bound is `incompatible operands` (`random(1+2i, 3)`). A zero imaginary part stays real (`random(1+0*i, 1+0*i)` → `1`).
- A non-finite real or imaginary bound is `numeric error in random()` (`random(inf, 2)`, `random(1+inf*i, 2)`).

## Complex divide

- Cartesian divide scales by the larger denominator part (Smith) so a finite quotient stays finite when `|den|^2` would overflow. `(1+i)/(1e200+1e200*i)` → `1e-200`. `(1+2i)/2` stays `0.5+i`. A zero denominator stays `nan`.

## Time millisecond add/sub

- Duration add and sub combine exact millisecond `SmInt` totals with the checked integer helpers. Do not round-trip those totals through `SmFloat`. `milliseconds(9007199254740993ms+1ms)` → `9007199254740994`. `1s+1s` stays `00:02`.
- Unary minus of a duration keeps the time kind (`-(1:00)` → `-01:00`). Negating the most-negative millisecond total does not fit `SmInt`, so that case is `incompatible operands`, the same overflow error as multiplying that duration by `-1`.

## `ratio`

- Non-exact finite values use the best reduced fraction of the stored float with denominator `<= 10_000_000`, matching Python `Fraction(stored_float).limit_denominator(10_000_000)`. Example: `ratio(0.123456789012345)` → `1234559/9999928`; `ratio(pi)` → `5419351/1725033`; `ratio(sqrt(2))` → `13250218/9369319`.
- Exact decimal powers of ten may use a larger denominator. `ratio(7.73e-8)` → `773/10000000000`; `ratio(1e-8)` → `1/100000000`. Python `limit_denominator(10_000_000)` is not the reference for those two cases.
- Values above `2**53` in magnitude stay unchanged. `nan` / `inf` pass through.

## Where else this lives

| Concern | Also see |
|---|---|
| Exact-int provenance / Bound H / `MAX_MAGNITUDE` | coding-standards "Integer metadata preservation" |
| Shared compare / unique hash helper reuse | coding-standards "Helper reuse and optimization" |
| Non-finite accept/reject for a **new** path | coding-standards "Non-finite values" + raise-concerns |
| Empty `()` aggregates | empty-array-policy |
| Test expectations / Python verifier stubs | smoke-tests; `tools/verify_smoke_expected_vs_python.py` |
| End-user wording | usage-docs "Audience" |
