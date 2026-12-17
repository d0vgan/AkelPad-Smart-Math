# Implement Builtin Function Or Operator

Load when adding or changing a **builtin function** or an **operator**. Tests, docs, and gates follow the `SKILL.md` workflow.

## Implementation files

- `MathParser.bas`
- C++ under `cpp/`: `cpp/MathParserInternal.hpp` (enums), `cpp/MathParser.cpp` (tables, handlers), mirrored tests

## 1) Register the function in `MathParser.bas`

Each builtin is one id plus one row in each table; all tables are indexed by the id, so order must match the enum exactly.

- `BuiltinFunctionId`: add a `FUNC_*` enumerator.
- `FunctionNames(FUNC_*) = FB_STR_*`: the only spelling (string constant per coding-standards). Elsewhere (dispatch, hints, keywords, reserved-name checks) use `FunctionNames(FUNC_*)` / `OperatorNames(OP_*)` or their wrappers, never name literals. UDFs then cannot reuse the name.
- `K_BUILTIN_META_ROWS`: one row at the enum position with flags (`BUILTIN_FLAG_*`), min/max arity (`BUILTIN_META_ARITY_UNBOUNDED` for variadic), hint kind (`BHK_*`), unary scalar kind (`USK_*`, `USK_NONE` when not unary), and category (`BC_*`, which selects the dispatch family).
## 2) Implement in `MathParser.bas`

- Route through the handler for the row's `BC_*` category; follow existing helper patterns.
- Validate arity and type/support rules beyond what the metadata row enforces.
- Arrays: `()` and return shape follow empty-array-policy. Preserve broadcasting and size checks.
- Variadic: enforce minimum arity; process extra args deterministically.
- Decide non-finite handling per raise-concerns and follow the other coding-standards rules. Settled numeric edge rules (trig snap, aggregation accuracy, `sign(nan)`, shared scalar compare / unique hash, …) are in numeric-behavior — implement and test them there; do not add those details to USAGE function bullets (usage-docs).
- A builtin or operator that compares, orders, clamps, or dedupes scalars must wire through the shared compare helpers (and exact-int-aware unique hash when hashing). Lock exact-int-above-`2^53` and NaN cases with smoke/parity tests per numeric-behavior and smoke-tests.

## 3) Signature hint

Hints come from the metadata row's hint kind: `TryGetBuiltinSignatureHint` (Basic) and `getBuiltinFunctionMissingCallHint` (C++) switch on it.

- Reuse an existing `BHK_*` / `BuiltinHintKind` whose text matches the signature (spelling, fixed/variadic arity, argument meaning/optionals).
- Only for a new argument shape: add the `BHK_*` / `BuiltinHintKind` enumerator, its `FB_STR_PAR_*` / `STR_*` text constant, and a `case` in both hint functions. Match neighboring hint formatting.

## 4) Implement in C++

- One `BuiltinFunctionId` enumerator (`cpp/MathParserInternal.hpp`), one `functionNames()` entry, one `kBuiltinMeta` row, and one `kUnaryScalarKind` entry, all at the same position. Update the `static_assert` count on `kBuiltinMeta`.
- Mirror behavior, error text, and exact-int metadata, placing code per cpp-class-design ("Adding a builtin or operator"). Do not mirror Basic's procedure layout onto `MathParser`.
- If the builtin only exists with a feature (complex, time, lambdas, factorint), wrap its C++ code and tests in the matching `#if SMARTMATH_*` block (complex-support flow, build-gates "Feature matrix").

## Operators

Collect before editing: token spelling, precedence and associativity relative to neighbors, unary/binary/postfix form, and conflicts with existing tokens, identifiers, or number literals.

- Register keyword operators (`and`, `or`, `not`, `mod`) only in `OperatorNames` with an `OP_*` index. Symbol operators have no name table; find how a neighbor at the same precedence level is lexed and parsed, and extend that code.
- Place the operator at the same precedence level in both parsers, and test it against each neighboring level and against both associativity directions.
- Follow the real ↔ complex parity rules (complex-support flow) when the operator accepts complex operands. `deg` and `rad` stay real-only even when complex support is on; a nonzero imaginary part is `incompatible operands`.
- A domain the operator rejects, or a result that breaks ordinary arithmetic, is raised per raise-concerns before it is implemented or tested.

## Function arguments

`sortby` and `filter` take a named user function or an anonymous lambda. Those are one callable (user-functions-and-lambdas flow). A change to what they accept, or to how the per-element call behaves, is implemented and tested as both.

## Unary scalar-only argument

A builtin that takes **exactly one** argument and accepts **only a scalar** (not elementwise / not array-shaped input) must normalize that argument with `TryNormalizeUnaryScalarInput` (Basic) / `tryNormalizeUnaryScalarInput` (C++, `smartmath_internal`):

- A scalar passes through.
- A length-1 array unwraps to that element (same as `polar(flat(10))` and `factorint(flat(40))`).
- `()`, multi-element arrays, and other non-scalars stay `expects scalar values` (or the call's existing scalar-only error).

Do not hand-roll a length-1 check beside this helper. Multi-argument scalar-only builtins (for example `random(min, max)`) stay strict scalars on each bound and do not unwrap length-1 arrays unless a later decision says otherwise. Empty-array and `()` results still follow empty-array-policy.
