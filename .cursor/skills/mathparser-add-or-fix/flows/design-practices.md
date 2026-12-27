# Software Design Practices and Patterns

Load when analyzing parser code, planning changes, or updating parser/test code under `mathparser-add-or-fix` or `mathparser-refactor`. Other flows do not restate these rules; they assume this file when loaded.

## Rule (required)

When analyzing the code and/or planning changes to the code or updating the code, be guided by software design best practices and design patterns. When you notice that a more correct/suitable architectural approach could be applied to the _existing_ code, report it to user (with explanation and examples); When you notice that a more correct/suitable architectural approach could be applied to the _new_ code, apply it automatically. Do this for both refactoring and add-or-fix skills/flows.

## Existing vs new

| Scope | Action |
|---|---|
| **Existing** code (already in the tree, not introduced by this task’s edit) | **Report** to the user: name the smell or pattern gap, why a better approach fits, and concrete before/after examples (input/behavior or structure). Do **not** rewrite that existing architecture in this task unless the user asks. |
| **New** code (helpers, paths, types, or control flow this task introduces) | **Apply** the better approach automatically, within the skill’s hard constraints (behavior, parity, efficiency, empty-array policy, etc.). |

"New code" includes a greenfield helper and a new branch that could be structured cleanly without forcing a drive-by rewrite of untouched call sites. Prefer extending an existing shared helper (coding-standards) when that is the suitable pattern.

## Where new evaluation state goes

Prefer a return status when only the caller, or a short chain, needs the code. Use a `ParserSession` field (`gSession`) when many distant readers share the same fact. Do not add a new module `dim shared` for either. The full rule is coding-standards "Per-evaluation state (Basic)". Apply that rule to new code.

## Interaction with other rules

- Behavior, limits, and mathematical mismatches still go through raise-concerns; design-pattern reports are separate and do not wait on raise-concerns unless the better design would change user-visible results or errors.
- Use-after-free, dangling pointers, dangling references, dangling `byref` aliases, and stale `StrPtr` / `c_str()` / `data()` are defects, not style nits. Raise them per raise-concerns, same as stack corruption, heap/memory corruption, null-pointer dereference, out-of-range indexing, and other undefined behavior (coding-standards "Undefined behavior and memory safety").
- `mathparser-refactor` stays behavior-preserving: applying a better design to **new** code in a refactor must not change results or error text unless the user explicitly requested a behavior change (then use add-or-fix).
- C++ shape still follows cpp-class-design; Basic stays procedural. Prefer patterns that fit those layouts (Facade, Strategy, Template Method, shared helpers) over forcing OOP onto Basic.

## Reporting existing-architecture opportunities

In the user-visible message (plan, progress, or completion report), for each finding:

1. Where (file / function / pattern name if clear).
2. Why the current approach is weaker.
3. What to use instead (pattern or structure).
4. Short examples: current shape vs proposed shape (code sketch or call-flow), and when useful one input that stays the same behaviorally.

Do not only bury this in an internal note.
