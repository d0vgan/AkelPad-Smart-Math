'' Nest-stack stress: elevated soft cap (smBoundEvalDepthMaxOverride) above production 96.
'' Run via RunStressTests64.bat or RunStressTests32.bat (not part of regular smoke).
'' When override > 0, NestRunTrampoline asserts nestEvalSlotCount matches counted nest kinds.

#include once "crt.bi"
#include once "..\Inc\MathParser.bi"
#include once "HostStackConsume.bi"

common shared smBoundEvalDepthMaxOverride as Integer

dim shared g_passed as Integer = 0
dim shared g_failed as Integer = 0

'' Seconds before the dot; five fractional digits (ms + rounded us).
private function FormatSeconds5(byval secs as SmFloat) as String
  dim buf as zstring * 64
  sprintf(@buf, "%.4f", secs)
  return buf
end function

private function BuildUdfChainExpr(byval depth as Integer, byval callInnermost as Boolean, byval wrapAbs as Boolean = FALSE) as String
  dim expr as String = ""
  dim i as Integer
  for i = 1 to depth
    if i < depth then
      if wrapAbs then
        expr &= "f" & str(i) & "(x)=abs(f" & str(i + 1) & "(x)); "
      else
        expr &= "f" & str(i) & "(x)=f" & str(i + 1) & "(x); "
      end if
    else
      expr &= "f" & str(i) & "(x)=x; "
    end if
  next i
  if callInnermost then
    expr &= "f1(1)"
  end if
  return expr
end function

private function BuildNestedSortbyLambdaExpr(byval depth as Integer) as String
  dim expr as String = ""
  dim i as Integer
  for i = 1 to depth
    expr &= "sortby((1), x:"
  next i
  expr &= "x"
  for i = 1 to depth
    expr &= ")"
  next i
  return expr
end function

'' Fair compare to nested sortby lambdas: each UDF body is sortby((1), nextUDF),
'' so nesting is in the key callable (like lambda bodies), not sortby(sortby(...)).
private function BuildNestedSortbyUdfExpr(byval depth as Integer) as String
  dim expr as String = ""
  dim i as Integer
  for i = 1 to depth
    if i < depth then
      expr &= "f" & str(i) & "(x)=sortby((1), f" & str(i + 1) & "); "
    else
      expr &= "f" & str(i) & "(x)=x; "
    end if
  next i
  expr &= "f1(1)"
  return expr
end function

private function BuildNestedFilterLambdaExpr(byval depth as Integer) as String
  dim expr as String = ""
  dim i as Integer
  for i = 1 to depth
    expr &= "filter((1), x:"
  next i
  expr &= "1"
  for i = 1 to depth
    expr &= ")"
  next i
  return expr
end function

private function BuildNestedFilterUdfExpr(byval depth as Integer) as String
  dim expr as String = ""
  dim i as Integer
  for i = 1 to depth
    if i < depth then
      expr &= "f" & str(i) & "(x)=filter((1), f" & str(i + 1) & "); "
    else
      expr &= "f" & str(i) & "(x)=1; "
    end if
  next i
  expr &= "f1(1)"
  return expr
end function

private function BuildNestedPowCallExpr(byval depth as Integer) as String
  dim expr as String = "2"
  dim i as Integer
  for i = 1 to depth
    expr = "pow(" & expr & ",0)"
  next i
  return expr
end function

private function BuildNestedAbsExpr(byval depth as Integer) as String
  dim expr as String = "1"
  dim i as Integer
  for i = 1 to depth
    expr = "abs(" & expr & ")"
  next i
  return expr
end function

private function BuildNestedAbsOnIdent(byval depth as Integer, byref ident as String) as String
  dim expr as String = ident
  dim i as Integer
  for i = 1 to depth
    expr = "abs(" & expr & ")"
  next i
  return expr
end function

private function BuildNestedAddChainExpr(byval depth as Integer) as String
  dim expr as String = "1"
  dim i as Integer
  for i = 1 to depth
    expr &= "+1"
  next i
  return expr
end function

private function BuildNestedParenExpr(byval depth as Integer) as String
  dim expr as String = "1"
  dim i as Integer
  for i = 1 to depth
    expr = "(" & expr & ")"
  next i
  return expr
end function

private function BuildNestedIifExpr(byval depth as Integer) as String
  dim expr as String = "1"
  dim i as Integer
  for i = 1 to depth
    expr = "iif(1," & expr & ",0)"
  next i
  return expr
end function

'' unpack(1) is a single-arg Call tower. Nested unpack(unpack(...)) stays 1.
private function BuildNestedUnpackExpr(byval depth as Integer) as String
  dim expr as String = "1"
  dim i as Integer
  for i = 1 to depth
    expr = "unpack(" & expr & ")"
  next i
  return expr
end function

'' range(1, 901) is 1..900. unpack flattens that to 900 call items when expanded.
private function BuildWideUnpackExpr() as String
  return "unpack(range(1,901))"
end function

'' Unused unpack(1/0) must stay unevaluated on every nested 3-arg iif.
private function BuildNestedIifUnusedUnpackDiv0Expr(byval depth as Integer) as String
  dim expr as String = "1"
  dim i as Integer
  for i = 1 to depth
    expr = "iif(1," & expr & ",unpack(1/0))"
  next i
  return expr
end function

'' Selected unpack-formed arm stays expandable through nested 3-arg iif.
private function BuildNestedIifSelectedUnpackPowExpr(byval depth as Integer) as String
  dim expr as String = "unpack(2,3)"
  dim i as Integer
  for i = 1 to depth
    expr = "iif(1," & expr & ",0)"
  next i
  return "pow(" & expr & ")"
end function

'' 1-arg iif expands a sole unpack of (1, inner, 20) and keeps the inner result.
private function BuildNestedIifSoleUnpackExpr(byval depth as Integer) as String
  dim expr as String = "iif(unpack(1,10,20))"
  dim i as Integer
  for i = 2 to depth
    expr = "iif(unpack(1," & expr & ",20))"
  next i
  return expr
end function

'' Unused pow of an assigned two-item unpack stays valid on every nested iif.
private function BuildNestedIifUnusedAssignedPowExpr(byval depth as Integer) as String
  dim expr as String = "10"
  dim i as Integer
  for i = 1 to depth
    expr = "iif(1," & expr & ",pow(upv))"
  next i
  return expr
end function

private function BuildNestedIndexExpr(byval depth as Integer) as String
  dim expr as String = "0"
  dim i as Integer
  for i = 1 to depth
    expr = "a[" & expr & "]"
  next i
  return "a=(0,1); " & expr
end function

private sub RunNestStackStressTests()
  print "=== Nest-stack stress (elevated soft cap) ==="
  dim subPass as Integer = 0
  dim subFail as Integer = 0
  dim r as SmFloat
  dim rt as String
  dim ia as Boolean
  dim t0 as SmFloat
  dim elapsed as SmFloat
  const STRESS_DEPTH as Integer = 1280
  '' iif/index/sortby restart cost is higher; still far above production 96.
  const STRESS_EXPR as Integer = 400

  Parser_SetSupportLambdaFunctions(TRUE)
  Parser_ClearVariables()
  smBoundEvalDepthMaxOverride = 0

  smBoundEvalDepthMaxOverride = STRESS_DEPTH
  dim stressUdf as String = BuildUdfChainExpr(STRESS_DEPTH, TRUE)
  t0 = timer
  if Parser_TryEvaluateEx(stressUdf, r, rt, ia) = FALSE orelse rt <> "1" then
    elapsed = timer - t0
    print "[stress] FAIL: stress " & str(STRESS_DEPTH) & " UDF chain expected 1, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: stress " & str(STRESS_DEPTH) & " UDF chain succeeds (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  smBoundEvalDepthMaxOverride = STRESS_DEPTH
  dim stressUdfAbs as String = BuildUdfChainExpr(STRESS_DEPTH, TRUE, TRUE)
  t0 = timer
  if Parser_TryEvaluateEx(stressUdfAbs, r, rt, ia) = FALSE orelse rt <> "1" then
    elapsed = timer - t0
    print "[stress] FAIL: stress " & str(STRESS_DEPTH) & " UDF chain abs(g(x)) expected 1, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: stress " & str(STRESS_DEPTH) & " UDF chain abs(g(x)) succeeds (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  t0 = timer
  if Parser_TryEvaluateEx(BuildNestedAbsExpr(STRESS_DEPTH), r, rt, ia) = FALSE orelse rt <> "1" then
    elapsed = timer - t0
    print "[stress] FAIL: stress " & str(STRESS_DEPTH) & " nested abs expected 1, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: stress " & str(STRESS_DEPTH) & " nested abs succeeds (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if

  t0 = timer
  if Parser_TryEvaluateEx(BuildNestedParenExpr(STRESS_DEPTH), r, rt, ia) = FALSE orelse rt <> "1" then
    elapsed = timer - t0
    print "[stress] FAIL: stress " & str(STRESS_DEPTH) & " nested parens expected 1, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: stress " & str(STRESS_DEPTH) & " nested parens succeed (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if

  smBoundEvalDepthMaxOverride = STRESS_DEPTH
  dim powStress as String = "2"
  dim powI as Integer
  for powI = 1 to STRESS_EXPR
    powStress = "2**" & powStress
  next powI
  t0 = timer
  if Parser_TryEvaluateEx(powStress, r, rt, ia) then
    elapsed = timer - t0
    print "[stress] FAIL: stress " & str(STRESS_EXPR) & " nested ** expected OS ceiling, got """ & rt & """ (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    dim errPowStress as String = lcase(Parser_GetLastError())
    elapsed = timer - t0
    if instr(errPowStress, "max evaluation depth reached (96)") > 0 then
      print "[stress] PASS: stress " & str(STRESS_EXPR) & " nested ** hits the OS ceiling (" & FormatSeconds5(elapsed) & " s)"
      subPass += 1
    else
      print "[stress] FAIL: stress " & str(STRESS_EXPR) & " nested ** expected max evaluation depth, got """ & Parser_GetLastError() & """ (" & FormatSeconds5(elapsed) & " s)"
      subFail += 1
    end if
  end if

  smBoundEvalDepthMaxOverride = STRESS_EXPR
  dim stressLam as String = BuildNestedSortbyLambdaExpr(STRESS_EXPR)
  dim stressLamPass as Boolean = FALSE
  t0 = timer
  if Parser_TryEvaluateEx(stressLam, r, rt, ia) then
    if rt = "(1)" orelse rt = "1" then stressLamPass = TRUE
  end if
  elapsed = timer - t0
  if stressLamPass = FALSE then
    print "[stress] FAIL: stress " & str(STRESS_EXPR) & " nested sortby lambdas expected (1), got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    print "[stress] PASS: stress " & str(STRESS_EXPR) & " nested sortby lambdas succeed (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  '' Compare UDF key path vs inline-lambda key path at the same nest depth.
  dim stressUdfKey as String = BuildNestedSortbyUdfExpr(STRESS_EXPR)
  dim stressUdfKeyPass as Boolean = FALSE
  t0 = timer
  if Parser_TryEvaluateEx(stressUdfKey, r, rt, ia) then
    if rt = "(1)" orelse rt = "1" then stressUdfKeyPass = TRUE
  end if
  elapsed = timer - t0
  if stressUdfKeyPass = FALSE then
    print "[stress] FAIL: stress " & str(STRESS_EXPR) & " nested sortby UDFs expected (1), got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    print "[stress] PASS: stress " & str(STRESS_EXPR) & " nested sortby UDFs succeed (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  dim stressFiltLam as String = BuildNestedFilterLambdaExpr(STRESS_EXPR)
  dim stressFiltLamPass as Boolean = FALSE
  t0 = timer
  if Parser_TryEvaluateEx(stressFiltLam, r, rt, ia) then
    if rt = "(1)" orelse rt = "1" then stressFiltLamPass = TRUE
  end if
  elapsed = timer - t0
  if stressFiltLamPass = FALSE then
    print "[stress] FAIL: stress " & str(STRESS_EXPR) & " nested filter lambdas expected (1), got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    print "[stress] PASS: stress " & str(STRESS_EXPR) & " nested filter lambdas succeed (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  dim stressFiltUdf as String = BuildNestedFilterUdfExpr(STRESS_EXPR)
  dim stressFiltUdfPass as Boolean = FALSE
  t0 = timer
  if Parser_TryEvaluateEx(stressFiltUdf, r, rt, ia) then
    if rt = "(1)" orelse rt = "1" then stressFiltUdfPass = TRUE
  end if
  elapsed = timer - t0
  if stressFiltUdfPass = FALSE then
    print "[stress] FAIL: stress " & str(STRESS_EXPR) & " nested filter UDFs expected (1), got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    print "[stress] PASS: stress " & str(STRESS_EXPR) & " nested filter UDFs succeed (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  smBoundEvalDepthMaxOverride = STRESS_DEPTH
  t0 = timer
  if Parser_TryEvaluateEx(BuildNestedIifExpr(STRESS_EXPR), r, rt, ia) = FALSE orelse rt <> "1" then
    elapsed = timer - t0
    print "[stress] FAIL: stress " & str(STRESS_EXPR) & " nested iif expected 1, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: stress " & str(STRESS_EXPR) & " nested iif succeeds (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if

  t0 = timer
  if Parser_TryEvaluateEx(BuildNestedIndexExpr(STRESS_EXPR), r, rt, ia) = FALSE orelse rt <> "0" then
    elapsed = timer - t0
    print "[stress] FAIL: stress " & str(STRESS_EXPR) & " nested index expected 0, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: stress " & str(STRESS_EXPR) & " nested index succeeds (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  '' Multi-arg Call first-arg spines heap-parse, including wide extra arguments.
  smBoundEvalDepthMaxOverride = STRESS_DEPTH
  t0 = timer
  if Parser_TryEvaluateEx(BuildNestedPowCallExpr(STRESS_EXPR), r, rt, ia) = FALSE orelse rt <> "1" then
    elapsed = timer - t0
    print "[stress] FAIL: stress " & str(STRESS_EXPR) & " nested pow Call expected 1, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: stress " & str(STRESS_EXPR) & " nested pow Call succeeds (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  '' Nested unpack is a single-arg Call tower; same depth as nested abs.
  smBoundEvalDepthMaxOverride = STRESS_DEPTH
  t0 = timer
  if Parser_TryEvaluateEx(BuildNestedUnpackExpr(STRESS_DEPTH), r, rt, ia) = FALSE orelse rt <> "1" then
    elapsed = timer - t0
    print "[stress] FAIL: stress " & str(STRESS_DEPTH) & " nested unpack expected 1, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: stress " & str(STRESS_DEPTH) & " nested unpack succeeds (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  '' Wide flatten stays under the 1000-item produced cap: range(1,901) is 900 items.
  dim wideUnpack as String = BuildWideUnpackExpr()
  t0 = timer
  if Parser_TryEvaluateEx("len(" & wideUnpack & ")", r, rt, ia) = FALSE orelse rt <> "900" then
    elapsed = timer - t0
    print "[stress] FAIL: wide unpack len expected 900, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: wide unpack len -> 900 (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if

  t0 = timer
  if Parser_TryEvaluateEx("sum(" & wideUnpack & ")", r, rt, ia) = FALSE orelse rt <> "405450" then
    elapsed = timer - t0
    print "[stress] FAIL: wide unpack sum expected 405450, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: wide unpack sum -> 405450 (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  t0 = timer
  if Parser_TryEvaluateEx("uwf()=" & wideUnpack & "; sum(uwf())", r, rt, ia) = FALSE orelse rt <> "405450" then
    elapsed = timer - t0
    print "[stress] FAIL: UDF wide unpack sum expected 405450, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: UDF wide unpack sum -> 405450 (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  t0 = timer
  if Parser_TryEvaluateEx("uwfl=():" & wideUnpack & "; sum(uwfl())", r, rt, ia) = FALSE orelse rt <> "405450" then
    elapsed = timer - t0
    print "[stress] FAIL: lambda wide unpack sum expected 405450, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: lambda wide unpack sum -> 405450 (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  smBoundEvalDepthMaxOverride = STRESS_DEPTH
  t0 = timer
  if Parser_TryEvaluateEx(BuildNestedIifUnusedUnpackDiv0Expr(STRESS_EXPR), r, rt, ia) = FALSE orelse rt <> "1" then
    elapsed = timer - t0
    print "[stress] FAIL: stress " & str(STRESS_EXPR) & " nested iif unused unpack(1/0) expected 1, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: stress " & str(STRESS_EXPR) & " nested iif unused unpack(1/0) succeeds (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if

  t0 = timer
  if Parser_TryEvaluateEx(BuildNestedIifSelectedUnpackPowExpr(STRESS_EXPR), r, rt, ia) = FALSE orelse rt <> "8" then
    elapsed = timer - t0
    print "[stress] FAIL: stress " & str(STRESS_EXPR) & " nested iif selected unpack pow expected 8, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: stress " & str(STRESS_EXPR) & " nested iif selected unpack pow succeeds (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if

  t0 = timer
  if Parser_TryEvaluateEx(BuildNestedIifSoleUnpackExpr(STRESS_EXPR), r, rt, ia) = FALSE orelse rt <> "10" then
    elapsed = timer - t0
    print "[stress] FAIL: stress " & str(STRESS_EXPR) & " nested 1-arg iif unpack expected 10, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: stress " & str(STRESS_EXPR) & " nested 1-arg iif unpack succeeds (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if

  t0 = timer
  if Parser_TryEvaluateEx("upv=unpack(1,2); " & BuildNestedIifUnusedAssignedPowExpr(STRESS_EXPR), r, rt, ia) = FALSE orelse rt <> "10" then
    elapsed = timer - t0
    print "[stress] FAIL: stress " & str(STRESS_EXPR) & " nested iif unused assigned unpack expected 10, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: stress " & str(STRESS_EXPR) & " nested iif unused assigned unpack succeeds (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  '' Unselected unpack of a deep abs tower heap-nests under the elevated cap.
  smBoundEvalDepthMaxOverride = STRESS_DEPTH
  dim unselUnpack as String = "iif(1, 0, unpack(" & BuildNestedAbsExpr(STRESS_EXPR) & "))"
  t0 = timer
  if Parser_TryEvaluateEx(unselUnpack, r, rt, ia) = FALSE orelse rt <> "0" then
    elapsed = timer - t0
    print "[stress] FAIL: unselected unpack abs " & str(STRESS_EXPR) & " under override expected 0, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: unselected unpack abs " & str(STRESS_EXPR) & " under override -> 0 (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  '' T1: elevated soft-cap lifts unselected-arm nest cap (smoke locks production failure).
  '' Depth stays at 98 so the case matches the smoke overshoot; the arm heap-nests.
  const YIELD_OFF_OK as Integer = 98
  smBoundEvalDepthMaxOverride = STRESS_EXPR
  dim unselOk as String = "iif(1, 0, " & BuildNestedAbsExpr(YIELD_OFF_OK) & ")"
  t0 = timer
  if Parser_TryEvaluateEx(unselOk, r, rt, ia) = FALSE orelse rt <> "0" then
    elapsed = timer - t0
    print "[stress] FAIL: unselected abs " & str(YIELD_OFF_OK) & " under override expected 0, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: unselected abs " & str(YIELD_OFF_OK) & " under override -> 0 (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  '' T2: Basic heap-nests residual + chains under override (C++ locks OS ceiling separately).
  smBoundEvalDepthMaxOverride = STRESS_EXPR
  t0 = timer
  if Parser_TryEvaluateEx(BuildNestedAddChainExpr(STRESS_EXPR), r, rt, ia) = FALSE then
    elapsed = timer - t0
    print "[stress] FAIL: stress " & str(STRESS_EXPR) & " add-chain under override expected success, err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: stress " & str(STRESS_EXPR) & " add-chain under override succeeds (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  '' T3: HO nested UDF args under elevated cap (index-only HO hygiene).
  smBoundEvalDepthMaxOverride = STRESS_EXPR
  t0 = timer
  if Parser_TryEvaluateEx("f(x)=x; g(x)=x; filter((3,1,2), x:f(g(x))); sortby((3,1,2), x:f(g(x)))", r, rt, ia) = FALSE orelse rt <> "(1, 2, 3)" then
    elapsed = timer - t0
    print "[stress] FAIL: HO nested f(g) under override expected (1, 2, 3), got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    elapsed = timer - t0
    print "[stress] PASS: HO nested f(g) under override -> (1, 2, 3) (" & FormatSeconds5(elapsed) & " s)"
    subPass += 1
  end if
  Parser_ClearVariables()

  '' T4: deep UDF body then re-call (unique body buffer / NUL-punch integrity).
  '' Body syntax-check soft-cap; stay under production 96 for C++ parity of that path.
  const BODY_PUNCH_DEPTH as Integer = 80
  smBoundEvalDepthMaxOverride = STRESS_EXPR
  dim deepBody as String = "f(x)=" & BuildNestedAbsOnIdent(BODY_PUNCH_DEPTH, "x") & "; f(1)"
  t0 = timer
  if Parser_TryEvaluateEx(deepBody, r, rt, ia) = FALSE orelse rt <> "1" then
    elapsed = timer - t0
    print "[stress] FAIL: deep UDF body f(1) expected 1, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
    subFail += 1
  else
    if Parser_TryEvaluateEx("f(3)", r, rt, ia) = FALSE orelse rt <> "3" then
      elapsed = timer - t0
      print "[stress] FAIL: deep UDF body re-call f(3) expected 3, got """ & rt & """ err=" & Parser_GetLastError() & " (" & FormatSeconds5(elapsed) & " s)"
      subFail += 1
    else
      elapsed = timer - t0
      print "[stress] PASS: deep UDF body punch integrity under override (" & FormatSeconds5(elapsed) & " s)"
      subPass += 1
    end if
  end if
  Parser_ClearVariables()
  smBoundEvalDepthMaxOverride = 0

  g_passed += subPass
  g_failed += subFail
  print "nest-stack-stress sub-tests: passed " & str(subPass) & ", failed " & str(subFail)
  print ""
end sub

sub Main()
  print "=== SmartMath parser nest-stack stress tests ==="
  print ""
  RunNestStackStressTests()
  print "=== Result ==="
  print "Passed: " & str(g_passed)
  print "Failed: " & str(g_failed)
  if g_failed > 0 then
    end 1
  else
    end 0
  end if
end sub

RunMainAfterHostStackConsume()
