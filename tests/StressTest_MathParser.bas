'' Nest-stack stress: elevated soft cap (smBoundEvalDepthMaxOverride) above production 128.
'' Run via RunStressTests.bat (not part of regular smoke).

#include once "crt.bi"
#include once "..\Inc\MathParser.bi"

common shared smBoundEvalDepthMaxOverride as Integer

dim shared g_passed as Integer = 0
dim shared g_failed as Integer = 0

'' Seconds before the dot; five fractional digits (ms + rounded us).
private function FormatSeconds5(byval secs as SmFloat) as String
  dim buf as zstring * 64
  sprintf(@buf, "%.4f", secs)
  return buf
end function

private function BuildUdfChainExpr(byval depth as Integer, byval callInnermost as Boolean) as String
  dim expr as String = ""
  dim i as Integer
  for i = 1 to depth
    if i < depth then
      expr &= "f" & str(i) & "(x)=f" & str(i + 1) & "(x); "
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

private function BuildNestedAbsExpr(byval depth as Integer) as String
  dim expr as String = "1"
  dim i as Integer
  for i = 1 to depth
    expr = "abs(" & expr & ")"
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
  '' iif/index/sortby restart cost is higher; still far above production 128.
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

Main()
