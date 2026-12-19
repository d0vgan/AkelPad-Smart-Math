'' Basic counterpart of cpp/tests/PerfHotPath_MathParser.cpp.
'' Same mixed-scalar expressions, flags, repeats, and report lines.
'' Basic has no addConst: myconst1/myconst2 are seeded as variables before the timed loop.
'' Usage: PerfHotPath_MathParser.exe [iterations] [repeats] [warmup] [lambda-stress]

#include once "..\Inc\MathParser.bi"

private function UIntToStr(byval n as ULongInt) as String
  return trim(str(n))
end function

private function RawCartesianToSmInt(byref c as RawCartesianScalar) as LongInt
  '' Numeric kinds stay compatible across the renamed RSK_* aliases on older Basic branches.
  select case cint(c.kind)
  case 5, 1  '' RSK_TIME, signed int
    return c.intValue
  case 2     '' unsigned int
    return cast(LongInt, c.uintValue)
  case 3     '' rational
    if c.ratDen = 0 then return 0
    return cast(LongInt, c.ratNum / c.ratDen)
  case 6     '' int power
    return c.ratNum
  case else
    return cast(LongInt, c.floatValue)
  end select
end function

private function RawScalarToSmInt(byref s as RawScalar) as LongInt
  return RawCartesianToSmInt(s.real)
end function

private function BenchResultChecksum(byref r as RawResult) as LongInt
  if RawResultHasValue(r) = FALSE then return 0
  if r.kind = RRK_SCALAR then return RawScalarToSmInt(r.scalar)
  dim sum as LongInt = 0
  dim i as Integer
  if r.kind = RRK_ARRAY then
    for i = lbound(r.arr) to ubound(r.arr)
      sum += RawScalarToSmInt(r.arr(i))
    next i
  end if
  return sum
end function

private sub SeedHotPathNames()
  dim result as SmFloat
  dim resultText as String
  dim isArray as Boolean
  Parser_ClearVariables()
  if Parser_TryEvaluateEx("myconst1=123", result, resultText, isArray) = FALSE then
    print "seed myconst1 failed: "; Parser_GetLastError()
  end if
  if Parser_TryEvaluateEx("myconst2=345", result, resultText, isArray) = FALSE then
    print "seed myconst2 failed: "; Parser_GetLastError()
  end if
end sub

private sub ApplyHotPathFlags()
  Parser_SetSupportTimeValues(FALSE)
  Parser_SetSupportLambdaFunctions(FALSE)
  Parser_SetSupportComplexNumbers(FALSE)
end sub

private function BuildHotPathExpr(byval i as ULongInt) as String
  if (i mod 10) = 0 then
    return "myconst1 / (" & UIntToStr(i) & " + 0.5)"
  elseif (i mod 3) = 0 then
    return "myconst1 + " & UIntToStr(i)
  elseif (i mod 4) = 0 then
    return "myconst1 - " & UIntToStr(i)
  elseif (i mod 5) = 0 then
    return "myconst2 | " & UIntToStr(i)
  elseif (i mod 7) = 0 then
    return "myconst2 & " & UIntToStr(i)
  elseif (i mod 11) = 0 then
    return "myconst1 << (" & UIntToStr(i) & "%63)"
  end if
  return "((myconst1 & 0xFFFF) + (myconst2 | 0x07)) << (2 + 3)"
end function

private sub SortOps(measured() as Double, byval n as Integer)
  dim i as Integer
  dim j as Integer
  dim tmp as Double
  for i = 0 to n - 2
    for j = i + 1 to n - 1
      if measured(j) < measured(i) then
        tmp = measured(i)
        measured(i) = measured(j)
        measured(j) = tmp
      end if
    next j
  next i
end sub

private sub RunLambdaFlagStressBench(byval iterations as ULongInt)
  print "=== lambda-stress (sortby/assign paths that differ by lambda flag) ==="
  print "Default hot-path expressions (myconst1 +/- i, etc.) never hit assignment or sortby key parsing,"
  print "so toggling Parser_SetSupportLambdaFunctions() there usually shows no ops/sec difference."
  print ""

  dim lambdaPass as Integer
  dim lambdaOn as Boolean
  for lambdaPass = 1 to 0 step -1
    lambdaOn = (lambdaPass <> 0)
    Parser_SetSupportTimeValues(FALSE)
    Parser_SetSupportComplexNumbers(FALSE)
    Parser_SetSupportLambdaFunctions(lambdaOn)
    SeedHotPathNames()

    dim errors as ULongInt = 0
    dim checksum as LongInt = 0
    dim raw as RawResult
    dim i as ULongInt
    dim t0 as Double = Timer
    for i = 0 to iterations - 1
      dim expr as String
      if lambdaOn then
        select case (i mod 3)
        case 0
          expr = "sortby((3,1,2), x:-x)"
        case 1
          expr = "f=x:x+2; f(3)"
        case else
          expr = "sortby((1,2), (x):(1/x))"
        end select
      else
        select case (i mod 3)
        case 0
          expr = "sortby((-3,-1,2), abs)"
        case 1
          expr = "myconst1 + 3"
        case else
          expr = "sortby((3,1,2), abs)"
        end select
      end if
      if Parser_TryEvaluateExRaw(expr, raw) = FALSE orelse RawResultHasValue(raw) = FALSE then
        errors += 1
      else
        checksum += BenchResultChecksum(raw)
      end if
    next i
    dim t1 as Double = Timer
    dim elapsedSec as Double = t1 - t0
    dim opsPerSec as Double = 0.0
    if elapsedSec > 0.0 then opsPerSec = iterations / elapsedSec

    if lambdaOn then
      print "lambda_support=true"
    else
      print "lambda_support=false"
    end if
    print "elapsed_sec: "; elapsedSec
    print "ops_per_sec: "; opsPerSec
    print "checksum: "; checksum
    print "errors: "; errors
    print ""
  next lambdaPass
end sub

dim iterations as ULongInt = 200000
dim repeats as ULongInt = 1
dim warmupRuns as ULongInt = 0
dim lambdaStress as Boolean = FALSE

if command(1) <> "" then
  dim parsedIter as ULongInt = valulng(command(1))
  if parsedIter > 0 then iterations = parsedIter
end if
if command(2) <> "" then
  dim parsedRep as ULongInt = valulng(command(2))
  if parsedRep > 0 then repeats = parsedRep
end if
if command(3) <> "" then
  warmupRuns = valulng(command(3))
end if
if command(4) = "lambda-stress" then
  lambdaStress = TRUE
elseif command(4) = "profile" then
  print "profile mode is C++-only: Basic parse and eval are one call."
  end 1
end if

if lambdaStress then
  RunLambdaFlagStressBench(iterations)
  end 0
end if

dim totalElapsedSec as Double = 0.0
dim totalOpsPerSec as Double = 0.0
dim totalErrors as ULongInt = 0
dim totalChecksum as LongInt = 0
dim totalFloatPathCount as ULongInt = 0
dim totalIntLikePathCount as ULongInt = 0
dim measuredOpsPerSec() as Double
redim measuredOpsPerSec(0 to repeats - 1)
dim measuredCount as Integer = 0

dim totalRuns as ULongInt = warmupRuns + repeats
dim runIndex as ULongInt
for runIndex = 0 to totalRuns - 1
  dim isWarmup as Boolean = (runIndex < warmupRuns)
  ApplyHotPathFlags()
  SeedHotPathNames()

  dim errors as ULongInt = 0
  dim checksum as LongInt = 0
  dim raw as RawResult
  dim i as ULongInt
  dim t0 as Double = Timer
  for i = 0 to iterations - 1
    dim expr as String = BuildHotPathExpr(i)
    if (i mod 10) = 0 then
      totalFloatPathCount += 1
    else
      totalIntLikePathCount += 1
    end if

    '' Keep this inline: the benchmark measures parser throughput, not helper wrappers.
    if Parser_TryEvaluateExRaw(expr, raw) = FALSE orelse RawResultHasValue(raw) = FALSE orelse raw.kind <> RRK_SCALAR then
      errors += 1
    else
      checksum += RawScalarToSmInt(raw.scalar)
    end if
  next i
  dim t1 as Double = Timer
  dim elapsedSec as Double = t1 - t0
  dim opsPerSec as Double = 0.0
  if elapsedSec > 0.0 then opsPerSec = iterations / elapsedSec

  print "run: "; (runIndex + 1); "/"; totalRuns;
  if isWarmup then print " (warmup)";
  print ""
  print "elapsed_sec: "; elapsedSec
  print "ops_per_sec: "; opsPerSec
  print "checksum: "; checksum
  print "errors: "; errors

  if isWarmup = FALSE then
    totalElapsedSec += elapsedSec
    totalOpsPerSec += opsPerSec
    totalChecksum += checksum
    totalErrors += errors
    measuredOpsPerSec(measuredCount) = opsPerSec
    measuredCount += 1
  end if
next runIndex

print "iterations: "; iterations
print "repeats: "; repeats
print "warmup_runs: "; warmupRuns
print "avg_elapsed_sec: "; (totalElapsedSec / repeats)
print "avg_ops_per_sec: "; (totalOpsPerSec / repeats)
if measuredCount > 0 then
  SortOps(measuredOpsPerSec(), measuredCount)
  dim medianOpsPerSec as Double
  if (measuredCount mod 2) = 1 then
    medianOpsPerSec = measuredOpsPerSec(measuredCount \ 2)
  else
    medianOpsPerSec = 0.5 * (measuredOpsPerSec((measuredCount \ 2) - 1) + measuredOpsPerSec(measuredCount \ 2))
  end if
  print "median_ops_per_sec: "; medianOpsPerSec
  print "min_ops_per_sec: "; measuredOpsPerSec(0)
  print "max_ops_per_sec: "; measuredOpsPerSec(measuredCount - 1)
end if
print "total_checksum: "; totalChecksum
print "total_errors: "; totalErrors
dim totalOps as ULongInt = iterations * (repeats + warmupRuns)
dim floatShare as Double = 0.0
dim intLikeShare as Double = 0.0
if totalOps > 0 then
  floatShare = 100.0 * totalFloatPathCount / totalOps
  intLikeShare = 100.0 * totalIntLikePathCount / totalOps
end if
print "float_path_count: "; totalFloatPathCount
print "int_like_path_count: "; totalIntLikePathCount
print "float_path_percent: "; floatShare
print "int_like_path_percent: "; intLikeShare
