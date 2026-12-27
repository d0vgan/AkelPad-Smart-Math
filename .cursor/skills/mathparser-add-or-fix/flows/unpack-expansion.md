# Unpack Expansion

Load when adding or changing a function call, `unpack`, `isinstance`, `iif`, `ratio`, `filter`, `sortby`, or any other call that receives arguments. Basic and C++ match. This is an accepted decision.

## Rule

`unpack(...)` marks its result so a call expands that value into positional arguments. Every function uses the same expansion, including builtins, user-defined functions, lambdas, `ratio`, `filter`, and `sortby`. `isinstance` and `iif` are exceptions.

A plain array is still one argument. Only an unpack-formed value expands.

- `clamp(1,2,3)` and `clamp(unpack(1,2,3))` are the same call.
- `pow((1,2))` stays an arity error. `pow(unpack(1,2))` is `pow(1,2)`.
- After `v=unpack(1,2,3)`, `clamp(v)` is `clamp(1,2,3)`.
- `ratio((1,2))` stays element-wise. `ratio(unpack((1,2)))` is `ratio(1,2)` and is an arity error.
- `filter((1,0,2), x:x)` stays `(1,2)`. `filter(unpack((1,0,2)), x:x)` expands to four arguments and is an arity error. The same holds for a named `filter` / `sortby` function and for an anonymous lambda.

## isinstance exception

`isinstance` always takes two written arguments. The type argument remains a bare name written in the call. Unpack does not splice extra positional arguments into those slots. A one-item unpack-formed value still unwraps to that one item.

- `isinstance(unpack(5), int)` is `isinstance(5, int)`.
- `isinstance(unpack(1,2))` is an arity error. It is not rewritten to `isinstance(1,2)`.
- `isinstance(unpack((1,2)), int)` is an arity error.
- `isinstance(unpack(()), int)` is an arity error.

## iif exception

`iif` with exactly one unpack-formed argument expands that value into the three `iif` arguments, then chooses a branch. The unused expanded value is already evaluated, because `unpack` evaluates its items first.

When `unpack` is one of several written `iif` arguments, `iif` stays lazy. Unpack does not splice into those slots. The condition and the selected arm stay one value each, even when that value is unpack-formed. An unused arm is syntax-checked for tokens, brackets, and call shape, and is not evaluated. Argument counts in an unused arm are not checked. The selected unpack-formed arm stays unpack-formed, so an outer call can expand it.

A sole `iif` argument is evaluated only when it can be unpack-formed: a variable, `unpack`, `iif`, or a user-function or lambda call. A numeric literal, unary operator, or ordinary builtin such as `rand` cannot yield that form, so `iif` rejects the arity without evaluating the argument.

An unused arm does not apply argument-count checks to ordinary calls. `iif` arity still applies in an unused arm, including a sole unpack that does not expand to three values. A definition-time `iif` condition still arity-checks ordinary calls. A lambda body in an unused arm still arity-checks. After `v=unpack(1,2)`, an unused `pow(v)` is valid. An unused `clamp(unpack(1))` is valid. A selected `clamp(unpack(1))` is an arity error. The same rule holds in a user function or lambda body.

- `iif(unpack(1,10,20))` is `10`.
- `iif(unpack(1))`, `iif(unpack(1,10))`, `iif(unpack(()))`, and `iif(unpack(1,10,20,30))` are arity errors.
- `iif((1,10,20))` is an arity error. A plain array stays one argument.
- `iif(unpack(0,10,20))` is `20`.
- `iif(1, unpack(10,20), 30)` is `(10,20)`.
- `iif(0, unpack(1/0), 20)` stays `20`.
- `iif(0, 1/0, 20)` stays `20`.
- `iif(rand(), 1)` stays an arity error and does not draw.
- `iif(rand())` stays an arity error and does not draw.
- `iif(1/0)` stays an arity error.
- `upv=unpack(1,2); iif(1, 10, pow(upv))` is `10`.
- `iif(1, 10, clamp(unpack(1)))` is `10`.
- `iif(0, 10, clamp(unpack(1)))` is an arity error.
- `n=1; x = iif(n, pi/2, unpack(10,3)); iif(n, sin(x), pow(x))` is `1`.
- `n=0; x = iif(n, pi/2, unpack(10,3)); iif(n, sin(x), pow(x))` is `1000`.
- `pow(iif(0, 1, unpack(10, 3)))` is `pow(10, 3)` and is `1000`.
- `sin(iif(1, pi/2, unpack(pi/2, pi/3)))` is `sin(pi/2)`.
- The same outer-call expansion holds in a user function or lambda body, including `powi(a,b)=pow(iif(0, 1, unpack(a, b)))`.

## Empty unpack array

`unpack(())` is `()`. When that empty unpack array is a call argument, both parsers currently keep it as one argument, matching the existing `NormalizeCallArgs` / `normalizeCallArgs` empty-expansion path. `pow(unpack(()))` stays an arity error with one argument.
