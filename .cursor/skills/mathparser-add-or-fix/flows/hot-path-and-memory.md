# Hot Path, Other Paths, And Memory

Load when analyzing, planning, or editing parser compile/eval, nest/stack, AST teardown, value layout, allocations, or PerfHotPath. Also load when a refactor or add/fix is likely to change those costs. This file is the knowledge start: findings, applied optimizations, remaining ideas, memory, and the Basic <-> C++ map.

Keep this document current in the same task that changes a mapped path (see "Keep this document current"). Do not seed numbers from live parser output as test expectations. Perf probes measure cost only.

Architecture while analyzing: design-practices. Stack overflow, access violation, use-after-free, dangling pointer / dangling reference / dangling `byref` / stale `StrPtr`: raise-concerns. Nest shapes and occupy rules that belong to coding: coding-standards "Soft-cap depth 96", "Undefined behavior and memory safety", and the nest-shapes matrix. Gates: build-gates "Performance" and the occupy /analyze stress rules.

## How to use this as a start

1. Identify the path: mixed-scalar hot path, compile, evaluate, teardown, nest tower, UDF/lambda, HO, residual OS-recursion, or memory layout.
2. Read the matching Basic and C++ sections below. A change on one side is a candidate change on the other (parity skill). User functions and lambdas stay one callable.
3. Record a PerfHotPath baseline before a hot-path edit; compare after. Use phase profile when the C++ drop is in compile versus evaluate.
4. After the edit, update this file: applied items, remaining ideas, and the map if a helper moved.

## Hot path (what PerfHotPath actually times)

Mixed-scalar throughput. Flags: time off, lambda off, complex off. C++ `RunPerfBaseline_vc2022_x64.bat` also compiles with `SMARTMATH_COMPLEX_NUMBERS=0`, `SMARTMATH_TIME_VALUES=0`, `SMARTMATH_LAMBDA_FUNCTIONS=0`, `SMARTMATH_FACTORINT=0`. Basic `tools/RunPerfBaseline.bat` turns the runtime flags off and seeds `myconst1` / `myconst2` as variables (Basic has no `addConst`).

Expressions (`cpp/tests/PerfHotPath_MathParser.cpp`, `tools/PerfHotPath_MathParser.bas`):

- `myconst1 / (i + 0.5)` every 10th
- `myconst1 + i` / `myconst1 - i` / bitwise `|` `&` `<<`
- default: `((myconst1 & 0xFFFF) + (myconst2 | 0x07)) << (2 + 3)`

Each iteration is one full parse+eval. C++: `parseAndEvaluateRaw` (compile every call). Basic: `Parser_TryEvaluateExRaw` (no compiled AST). Official sizes: 300k x 5 and 1M x 3, sequential, idle machine. Median ops/sec. C++-only `profile` mode splits expr-build / compile / evaluate / raw export. Basic has no profile mode: parse and eval are one call.

Host-stack occupy is **not** on the perf benches. Occupy is for smoke/stress (see "Stack").

Phase-profile finding (C++, 300k, 2026-12-20): **compile dominates (~73-75%)**. `compile` includes `resetCompileState()`, which destroys the previous AST through `Expr::~Expr`. Evaluate is the smaller slice. Raw export is tiny.

C++ hot-path trees are small (a handful of nodes). They take the cheap `parseNestTower` reject, recursive-descent parse, scalar-only eval, then teardown of that small tree on the next `compile`.

Basic hot path always enters the nest trampoline (`NestRunOwnedExprTail` -> `NestRun` -> `NestRunTrampoline`) even for `myconst1 + i`. There is no C++-style compiled AST to reuse.

### C++ hot-path map

| Step | Code |
|---|---|
| Entry | `MathParser::parseAndEvaluateRaw` in `cpp/MathParser.cpp` |
| Compile reset (teardown of previous program) | `resetCompileState` -> `compiled_.program.clear()` |
| Source prep | `prepareCompileParseSource` |
| Single-expression compile | `tryCompileSingleExpressionProgram` then `parseExpression` / `parsePrimary` |
| Cheap tower reject | `primaryMayStartNestTower` / `parenGroupMayStartNestTower`; false -> ordinary descent |
| Bind names | `bindCompiledVariableRefs` (rebind on evaluate if `variablesVersion_` changed) |
| Scalar-only mark | `programIsScalarOnly` -> `compiled_.scalarOnly` |
| Evaluate | `evaluate` -> `runCompiledProgram(..., compiled_.scalarOnly)` |
| Scalar walk | `evalExprScalar` (array variable retries `evalExpr`) |
| Result | `finalizeEvaluate` stores `lastResult_`; `toRawResult` |

Compile-once, evaluate-many is available on the public API (`compile` then `evaluate`). PerfHotPath does not use it; it recompiles every iteration, matching a calculator that sees a new string each time.

### Basic hot-path map

| Step | Code |
|---|---|
| Entry | `Parser_TryEvaluateExRaw` -> `Parser_TryEvaluateExCore(..., needResultText=FALSE)` in `MathParser.bas` |
| Session reset | `ResetTopLevelEvaluationState` when `gSession.evalDepth = 1` |
| Statement | `TryEvaluateTopLevelStatements` or `TryEvaluateStatementCore` |
| Fused parse+eval | `NestRunOwnedExprTail` / `NestRunFromStreamToEnd` -> `NestRunBound` -> `NestRunTrampoline` |
| Raw export | `CommitLastRawResult` then `Parser_GetLastRawResult` |

`NestRunOwnedExprTail` reuses the owned buffer when the tail starts at offset 0; otherwise it copies the remaining suffix with `Mid`. Nested expression spans use `NestTryPushExprSpan` (pointer span, no string copy).

## Other paths

| Path | Basic | C++ | Notes |
|---|---|---|---|
| Unary / paren / single-arg Call / 1-arg and 3-arg iif / index towers | Heap trampoline EXPR frames | `parseNestTower` + `evalNestSpine` | Production cap 96 (`BOUND_EVAL_DEPTH_MAX` / `kMaxEvalDepth`). 1-arg `iif` expands a sole unpack argument on `evalNestSpine` |
| Multi-arg Call spines `pow(pow(...), 0)` and `unpack(1, iif(...), 20)` | Same trampoline | `parseNestTower` including wide extra arguments on CallExtra frames; extraArgs allocated only after a comma | Nested extra-arg spines use an eval resume stack, not native `evalNestSpine` recursion |
| UDF forwarding `abs(g(x))` | Bound UDF frames + trampoline | `evalUserFunctionCall` heap trampoline | Body compile: Basic reparse; C++ definition check fills `compiledProgram` |
| sortby / filter | `NestHoDrive` HO_CONT frames | `evalBuiltinHoUnary` | Deferred lambda syntax queue; both surfaces |
| Residual Binary / `**` spines | `nativeExprDepth` capped by fixed `BOUND_EVAL_DEPTH_MAX` | `parseDepth` / `evalExpr` / `evalExprScalar` OS-recursion ceiling `kMaxOsEvalRecursion` | Override does not raise the OS ceiling |
| Unselected iif arm | Heap EXPR + `syntaxCheck` | `checkUnevaluatedCallShapes` | Looks up variables and known unpack counts for shape and nested `iif` arity; ordinary call arity waits for the selected arm; coding-standards nest matrix |
| Lambda body reuse | Body text + memo on nest frames | `EvalValue.lambdaProgram` shared `BoundProgram`; `LambdaBodyRef` span into `sourceKeep` | `freezeSourceKeep` on first capture |
| AST / lambda teardown | FB destroys EvalValue / strings with the value | `Expr::~Expr`, `EvalValue::~EvalValue` | Must stay heap-iterative (see teardown) |

C++ `parsePrimary` always calls `parseNestTower` first. Hot-path identifiers without `(` / `[` return `NotTower` immediately. `primaryMayStartNestTower` and the save/restore of parse state still run on that reject.

C++ `evalExpr` switches to `evalNestSpine` for unary, index, 1-arg and 3-arg iif, single-arg Call other than `iif`, multi-arg Call first-arg spines, and every `unpack` call. Nested extra-arg and iif-condition spines stay on that walk's resume stack. Hot-path Binary nodes stay in `evalExprScalar` because `programIsScalarOnly` is true.

## Stack safety (occupy, trampolines, teardown)

Dangling pointers and use-after-free are evil and must not happen, same as stack corruption, heap/memory corruption, null-pointer dereference, out-of-range indexing, and other undefined behavior (coding-standards "Undefined behavior and memory safety"). Do not hold a `Frame&`, `Item&`, `byref` queue slot, or `StrPtr` across `push_back` / `redim preserve` of that storage. Copy or index first.

Test harnesses consume **600 kB** of the native stack before MathParser (`tests/HostStackConsume.bi`, `cpp/tests/HostStackConsume.hpp`). Parameter name: `bytesToConsume`. Callers: Basic smoke/stress, C++ tests/stress. **Default linker stack stays unchanged.** Never enlarge `/STACK` to hide occupy or `/analyze` overflow.

Default stacks (do not treat as a license to recurse deeper): FreeBASIC x64 `0x200000`; FreeBASIC x86 and C++ `0x100000`. After 600 kB occupy, remaining stack is tight. `/analyze` frames are thicker than `/O2`.

C++ teardown (must stay):

- `Expr::~Expr` (`cpp/MathParser.cpp`): leaf with no child/left/right/elements and no uniquely owned `lambdaProgram` returns immediately (`exprOwnsHeapForTeardown`).
- Otherwise steal owned unique_ptrs onto `ExprTeardownWorklist`, then `destroyOwnedExprForest`.
- Worklist: `kExprTeardownInline = 8` inline `unique_ptr` slots; spill to a heap `vector` only when that live frontier grows.
- Uniquely owned nested `lambdaProgram` ASTs are detached and walked (`enqueueBoundProgramExprs`). Shared programs (`use_count() != 1`) are left for the last owner.
- `EvalValue::~EvalValue`: lambda-on build heap-walks a uniquely owned program; `#if SMARTMATH_LAMBDA_FUNCTIONS` else `= default` (PerfHotPath C++ uses the default).
- `Expr` copy is deleted; move is default. The user-defined destructor still costs a call even on the leaf fast path.

Why heap-walk: recursive `unique_ptr` member destruction of 800+ nested `abs`, or 400 nested `sortby` uniquely owned programs, overflowed occupy + `/analyze`. Do not revert to default recursive teardown.

Inline size must stay small (8-16). Spill is driven by **live frontier size**, not nest depth: a unary 1280-`abs` tower has frontier ~1. A large inline array grows every `~Expr` frame; occupy leaves little stack and `/analyze` reports C6262.

C++ `parseNestTower` Call frames allocate `extraArgs` only when the next token is a comma. Empty `vector` construction on every single-arg call was measurable compile cost.

Basic nest: one heap trampoline (`NestRunTrampoline` / `NestRunTrampolineAt` / `NestHoDrive`). Nested syntax checks heap-drive (`NestDriveOwnedSyntaxBody`) instead of OS-recursing. Soft-cap counters and yield rules: coding-standards.

## Applied optimizations (current tree)

Stack / correctness (not PerfHotPath speed):

- Host occupy 600 kB without raising `/STACK`.
- Basic nest trampoline / HO / column / iif `syntaxCheck` restore.
- C++ `parseNestTower` extra args on CallExtra frames; close loop indexes `frames[fi]` so a wide extra-arg `push_back` cannot dangle a `Frame&`; `evalNestSpine` resume stack for nested extra-arg spines; iterative Expr/EvalValue teardown.
- Basic deferred lambda syntax drain copies queue body/param/enclosing strings before a nested check can `redim preserve` those arrays.
- Basic trampoline pop, memo store/find, UDF/lambda param bind, and sortby/filter HO copies use `ValueAssignEval` so a scalar keeps only the scalar payload. `NestMemoSlot` reads a memo hit in place; an iif arm memo hit checks the slot and skips the unused `EvalValue` copy.

Destructor hot-path (C++):

- Leaf `~Expr` early return.
- 8-slot inline teardown worklist; heap spill only when the frontier grows.
- `EvalValue` default destructor when lambdas are compiled out.
- `parseNestTower` extraArgs only on comma.

Finding that led to the destructor work: a user-defined `Expr` destructor that allocated a `vector` per tree dropped C++ PerfHotPath ~9-10% vs HEAD. A destructor-only isolate matched the drop; restoring default destructors recovered HEAD-like throughput. `parseNestTower` and occupy were not the cause. After the four destructor/hot-path items, part of the drop recovered; a small remainder vs default-destructor HEAD is leftover user-defined `~Expr` call cost. Machine noise on this bench is several percent; rerun medians on an idle machine before calling a regression.

## Remaining optimization ideas (not applied)

Treat as candidates. Measure. Do not change results, errors, or the nest cap.

Compile (C++ hot path, largest slice):

- Avoid rebuilding the AST when the host repeats `compile` of the same source (API already has compile-once; PerfHotPath is parse-every-time). Only if a caller asks.
- Reduce per-node allocations in `parseExpression` / `make_*` for tiny scalar trees.
- Keep `primaryMayStartNestTower` cheap; do not run tower machinery on hot-path infix.
- `bindCompiledVariableRefs` walk: skip when there are no assignments and names did not change (`boundVariablesVersion` already skips rebind on evaluate).

Evaluate:

- Keep `evalExprScalar` for scalar-only programs; do not force the general `evalExpr` on the hot path.
- `evalNestSpine` allocates a `vector<SpineStep>` per spine; hot path usually misses this, towers hit it.
- Basic: trampoline + ROOT frame + possible `Mid` copy on every evaluate. A fused non-nest fast path would be a large design change; report it, do not apply unasked (design-practices). Details: "Basic non-nest fast path (not applied)".

Teardown:

- Keep iterative teardown. Do not restore recursive unique_ptr destruction.
- Inlining leaf `~Expr` in the header could drop the out-of-line call; weigh include cost and ABI. Measure.
- Do not grow `kExprTeardownInline` into a large stack array.

Basic interpreter:

- Memo arrays start at 8 slots (`NestMemoStore`); hot path `myconst1 + i` usually does not memo.
- `EvalValue` copies still happen on `ans` / raw commit and on function-return of a nest result. Prefer `byref` where a copy is not required.
- `needResultText` false on the Raw path already skips `ValueToString`.

Lambda / HO (not PerfHotPath mixed-scalar):

- C++ `lambda-stress` mode in `PerfHotPath_MathParser.cpp`.
- Reuse `BoundProgram` / `lambdaProgram`; do not reparse a checked lambda body every element.

## Basic non-nest fast path (not applied)

Report this; do not apply it unless the user asks. `1+1` would still return `2`.

### Current cost

`myconst1 + i` and `1+1` never push child EXPR frames. `NestAdvanceExprSpan` marks nest only when it sees `(` or `[`, and `NestEvalEx` then calls `NestParseFrameBody` on the current frame.

Every evaluate still enters `NestRunOwnedExprTail` -> `NestRun` -> `NestRunBound` -> `NestNewRoot` -> `NestRunTrampoline`. That allocates a ROOT frame, saves and restores trampoline session state, reparses the body, then pops and copies the result. For `myconst1 + i` that work is bookkeeping around a parse that did not need a heap nest.

C++ already has the analogous cheap reject: hot-path identifiers skip tower machinery and stay on `evalExprScalar`. Basic has no equivalent top-level skip. Assignment and index RHS use `NestRunFromStreamToEnd`, which also always calls `NestRun`.

### Proposed shape

Keep the trampoline for anything that can nest. Add a conservative pre-scan, then parse nest-free tails without ROOT:

```
' current
NestRunOwnedExprTail -> NestRun -> NestNewRoot -> NestRunTrampoline -> NestParseFrameBody

' proposed
if tail has no '(' and no '[':
  NestParseFrameBody          ' yield stays off because NestDepth() = 0
else:
  NestRunOwnedExprTail        ' unchanged trampoline
```

`abs(1)`, `(1+1)`, `a[1]`, `iif(...)`, UDF calls, and `sortby` / `filter` stay on the trampoline.

The scan must be conservative. If a nested `abs(abs(...))` slipped onto the no-ROOT path, `NestCanYield()` would be false (`NestDepth() <= 0`) and `NestEvalEx` would OS-recurse. That is the stack-overflow path the trampoline exists to prevent.

UDF and lambda bodies stay on `NestRunBound`. Those surfaces share one callable path; a top-level scalar skip must not invent a second body evaluator. Idle syntax check (`SyntaxCheckBodyWithParams` / `NestDriveOwnedSyntaxBody`) also stays on the trampoline.

### New code / helpers

Yes. Existing helpers can be reused, but they do not already form this path.

Reuse: `NestAdvanceExprSpan`, `NestParseFrameBody`, leftover-token / deferred-error / `ans` / raw-result handling already around `NestRunOwnedExprTail`.

New Basic code still needed:

- a dispatch helper on `NestRunOwnedExprTail` and `NestRunFromStreamToEnd`
- the same leftover / error-column / semicolon rules `NestRunTrampolineAt` currently applies after ROOT `NestParseFrameBody`
- `rootEvalStart` / `rootEvalLen` setup the ROOT frame currently does
- fallback to the current trampoline whenever the scan sees nest

C++ parser code is a parity no-op unless a test expectation changes.

### Size estimate

Rough, not a quote:

| Area | Lines |
|---|---|
| `MathParser.bas` | 100-150 |
| Smoke tests, Basic + C++ | 60-120 |
| This file, after the path lands | 10-20 |
| Stress sources | 0 |
| C++ parser | 0 |
| All in | about 170-290 |

`MathParser.bas` split: nest scan 15-25; root-finish helper 25-40; fast-path runner 40-70; entry dispatch 20-40; declarations 2-4. Some of that can move out of `NestRunTrampolineAt` rather than being duplicated.

### Functions affected

Must change: `NestRunOwnedExprTail`, `NestRunFromStreamToEnd`, `NestRunTrampolineAt` (leftover/semicolon handling extracted or kept in sync).

Likely touched, small: `TryEvaluateStatementCore` only if the fast path cannot keep the current `NestRunOwnedExprTail` error contract; `ResetTopLevelEvaluationState` only if the fast path needs the same `rootEvalStart` / `rootEvalLen` setup.

Reuse, probably no body change: `NestParseFrameBody`, `NestAdvanceExprSpan`, `NestCanYield` / `NestEvalEx`, `FinalizeDeferredEvalErrors`, `SetAnsValue`, `CommitLastRawResult`.

Leave on the trampoline: `NestRun`, `NestRunBound`, `NestRunTrampoline`, `EvaluateBoundBody`, `EvaluateUserFunction`, lambda push, `SyntaxCheckBodyWithParams` / `NestDriveOwnedSyntaxBody`, `NestHoDrive` / sortby / filter.

### Tests

Regular smoke: yes. `1+1 -> 2` already locks the result, not the new branch or the fallback. Add mirrored Basic/C++ cases for nest-free success and errors (`1+1`, leftover junk, unknown name, error column) and mandatory trampoline fallback (`(1+1)`, `abs(1)`, `a[1+1]`, `iif(1,2,3)`, a UDF call, a lambda / `sortby` / `filter` call). Keep existing cheap-reject, nest-trampoline-mix, max-depth 95/96/97, and unselected-`iif` cases as the fallback net. Sticky nested-error then nest-free follow-up (`2+2`) stays covered.

Stress: no new cases required. Deep `abs` / paren / `sortby` towers must still miss the fast path. After the change, run the existing Basic and C++ stress suites, including analyze-stress. Add a stress case only if the fast path itself creates a new deep shape.

Perf: lock correctness with smoke; measure the win with `tools/RunPerfBaseline.bat`. Record a baseline before the first edit. Do not put those timings into expected test values.

The risky part is matching ROOT leftover, error-column, and deferred-error behavior, and keeping every `(` / `[` / UDF / lambda / HO shape on the trampoline.

## Memory

### Layout (always pay on the hot path)

C++ `ScalarValue` (`cpp/MathParserInternal.hpp`): kind, flags, `SmFloat` scalar/imag, exact int/uint, imag exact fields. Feature flags do not shrink this struct at runtime.

C++ `EvalValue`: kind, flags, `ScalarValue`, `vector<ScalarValue> arr`, `string funcRefName`, `vector<string> lambdaParams`, `LambdaBodyRef`, `shared_ptr<BoundProgram> lambdaProgram`, error-column ints. `lambdaProgram` exists even when lambdas are compiled out. Every AST literal node embeds an `EvalValue`.

C++ `Expr`: tag, embedded `literalValue`, `name`, builtin id, `boundVariable` pointer, op fields, `unique_ptr` child/left/right, `vector<unique_ptr<Expr>> elements`. Each parse node is a heap allocation. Hot-path trees are small; tower/HO trees are large and live until teardown.

C++ `CompiledProgramState`: `program` AST, `rootSourceExpr`, ready/scalarOnly/hasAssignments, `boundVariablesVersion`. Lives on the `MathParser` until the next `compile` / `resetCompileState`.

C++ `RawResult`: public snapshot; `toRawResult` copies out of `lastResult_`. PerfHotPath times this as raw export (small).

C++ `EvalContext.sourceKeep`: first lambda capture freezes `sourceExpr` so `LambdaBodyRef` spans stay valid.

Basic `ScalarValue` / `EvalValue` (`MathParser.bas`): similar fat value; `arr(any)`, lambda param/body strings. Every nest frame, memo slot, `ans`, and local `EvalValue` can copy that blob. `NestMemoState` stores `EvalValue` by value.

Basic `ParserSession` (`gSession`): per-evaluation cursor, errors, nest counters, `lastRawResult`. `nestStack` is session-owned storage beside `gSession` (coding-standards).

### Memory optimizations already in the tree

- C++ teardown inline worklist: hot-path trees do not heap-allocate the destructor worklist.
- C++ `extraArgs` only on comma.
- C++ `boundVariable` pointers: no name lookup on every eval after bind.
- C++ lambda body as span into `sourceKeep`, program shared by `shared_ptr`.
- Basic `NestTryPushExprSpan`: nested spans without a string copy.
- Basic `NestRunOwnedExprTail`: no copy when the tail is the whole buffer.
- Basic trampoline pop / memo / HO / bound-param copies use `ValueAssignEval`; memo hits can be read through `NestMemoSlot`.
- Scalar-only C++ eval skips array machinery unless a variable is an array.

### Ways to optimize memory (candidates)

- Shrink hot-path `Expr` if a scalar-only node can omit unused fields. ABI / parser-wide layout; report before doing (design-practices).
- Pool or arena AST nodes for compile-every-time hosts. Large change; measure compile allocations first.
- Remaining Basic `EvalValue` copies on nest function-return, `ans`, and raw commit.
- Do not keep compiled C++ AST longer than needed; `resetCompileState` already drops it on the next compile. A long-lived `MathParser` holds `lastResult_` and `compiled_`.
- Teardown spill `vector` only for bushy frontiers (array constructors, multi-arg calls). Unary towers should stay on the inline list.
- Do not put a large teardown worklist on the native stack.

## Measurement

- C++: `cpp/RunPerfBaseline_vc2022_x64.bat`. Profile: `cpp/BuildRunPerfHotPath_vc2022_x64.bat` then `PerfHotPath_MathParser.exe 300000 1 0 profile`.
- Basic: `tools/RunPerfBaseline.bat`.
- Run sequentially on an idle machine. Report medians. A consistent slowdown beyond run-to-run noise is a regression (build-gates "Performance"). Basic 300k can move inside a noisy band; prefer the 1M median plus a rerun.
- Isolate a suspected C++ cost with a temporary rebuild (destructor-only vs parse-only) before changing unrelated paths.
- Stack: smoke/stress/analyze-stress with occupy. A stack overflow is a parser bug, not a `/STACK` request. A use-after-free, dangling pointer, dangling reference, or dangling `byref` alias is also a parser bug, not a "usually works" leftover.

Do not copy PerfHotPath numbers into smoke expected values.

## Keep this document current

Update this file in the **same task** when any of these change:

- `compile` / `evaluate` / `parseAndEvaluate` / `parseAndEvaluateRaw` / `resetCompileState` / `runCompiledProgram` / `evalExpr` / `evalExprScalar` / `evalNestSpine` / `parseNestTower` / `primaryMayStartNestTower`
- `Expr` / `EvalValue` / `ScalarValue` / `CompiledProgramState` / `RawResult` layout or special members
- AST or lambda teardown (`Expr::~Expr`, `EvalValue::~EvalValue`, worklist, `lambdaProgram` ownership)
- Basic `Parser_TryEvaluateEx*` / `ResetTopLevelEvaluationState` / `NestRun*` / nest memo / `EvalValue` copy sites / `CommitLastRawResult`
- Host occupy amount or which suites occupy
- PerfHotPath expressions, flags, runners, or a measured hot-path finding
- An applied optimization, a rejected idea, or a remaining idea that became wrong

If the map is still accurate, a one-line "verified unchanged" is not required. If the map would mislead, fix it before finishing the task.

coding-standards nest matrix stays the implementation rule for shapes. This file stays the cost, memory, and optimization knowledge. When both mention teardown or extraArgs, keep them consistent.
