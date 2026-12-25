' Complex arithmetic (#included from MathParser.bas).
#ifndef __MATHPARSER_COMPLEX_BODY__
#define __MATHPARSER_COMPLEX_BODY__

private function TryApplyUnaryComplexMathOverlay(byval fnId as Integer, byref scalarV as ScalarValue, byref outV as EvalValue) as Boolean
  if Parser_SupportComplexNumbers = FALSE then return FALSE
  dim arU as SmFloat = 0.0
  dim aiU as SmFloat = 0.0
  ScalarLoadCartesian(scalarV, arU, aiU)
  dim x as SmFloat = arU
  if ScalarHasNonzeroImaginaryPart(scalarV) then
      if fnId = FUNC_SQRT orelse fnId = FUNC_SQR then
        if IsNaNValue(arU) orelse IsNaNValue(aiU) then
          ValueSetScalarComplexFromFloats(outV, MakeNaN(), MakeNaN())
          return TRUE
        end if
        if fnId = FUNC_SQR then
          if TryApplyExactComplexCartesianBinary(scalarV, scalarV, CHAR_ASTERISK, outV) then return TRUE
          ValueSetScalarComplexFromFloats(outV, arU * arU - aiU * aiU, 2.0 * arU * aiU)
          return TRUE
        end if
        if fnId = FUNC_SQRT then
          ApplySqrtComplexPrincipalUnary(scalarV, outV)
          return TRUE
        end if
      elseif fnId = FUNC_EXP then
        if IsNonFiniteValue(arU) orelse IsNonFiniteValue(aiU) then
          ValueSetScalarComplexFromFloats(outV, MakeNaN(), MakeNaN())
          return TRUE
        end if
        if IsTrigRadiansInRange(aiU) = FALSE then
          ValueSetScalarComplexFromFloats(outV, MakeNaN(), MakeNaN())
          return TRUE
        end if
        dim ea as SmFloat = exp(arU)
        dim prE as SmFloat = ea * CalcCos(aiU)
        dim piE as SmFloat = ea * CalcSin(aiU)
        ValueSetScalarComplexFromFloats(outV, prE, piE)
        return TRUE
      elseif fnId = FUNC_LN orelse fnId = FUNC_LOG10 then
        dim lr as SmFloat, li as SmFloat
        ScalarPrincipalLnCartesian(arU, aiU, lr, li)
        if fnId = FUNC_LN then
          ValueSetScalarComplexFromFloats(outV, lr, li)
        else
          dim invL10 as SmFloat = 1.0 / log(10.0)
          ValueSetScalarComplexFromFloats(outV, lr * invL10, li * invL10)
        end if
        return TRUE
      elseif (fnId = FUNC_SIN) orelse (fnId = FUNC_COS) orelse (fnId = FUNC_TAN) orelse _
             (fnId = FUNC_ASIN) orelse (fnId = FUNC_ACOS) orelse (fnId = FUNC_ATAN) orelse _
             (fnId = FUNC_SINH) orelse (fnId = FUNC_COSH) orelse (fnId = FUNC_TANH) orelse _
             (fnId = FUNC_ACOSH) orelse (fnId = FUNC_ASINH) orelse (fnId = FUNC_ATANH) then
        dim crT as SmFloat, ciT as SmFloat
        if ApplyUnaryComplexTrigById(fnId, arU, aiU, crT, ciT) then
          ValueSetScalarComplexFromFloats(outV, crT, ciT)
          return TRUE
        end if
      end if
    return FALSE
  end if
  if (fnId = FUNC_LN orelse fnId = FUNC_LOG10) then
    if IsNonFiniteValue(x) = FALSE then
      if x < 0.0 then
        dim lr0 as SmFloat
        dim li0 as SmFloat
        if fnId = FUNC_LN then
          lr0 = log(-x)
          li0 = FB_PI_VAL
        else
          lr0 = LibLog10(-x)
          li0 = FB_PI_VAL / log(10.0)
        end if
        ValueSetScalarComplexFromFloats(outV, lr0, li0)
        return TRUE
      elseif x = 0.0 then
        dim lrZ as SmFloat, liZ as SmFloat
        ScalarPrincipalLnCartesian(0.0, 0.0, lrZ, liZ)
        if fnId = FUNC_LN then
          ValueSetScalarComplexFromFloats(outV, lrZ, liZ)
        else
          dim invL10z as SmFloat = 1.0 / log(10.0)
          ValueSetScalarComplexFromFloats(outV, lrZ * invL10z, liZ * invL10z)
        end if
        return TRUE
      end if
    end if
  end if
  if IsNonFiniteValue(x) = FALSE then
    dim outOfRealDomain as Boolean = FALSE
    if ((fnId = FUNC_ASIN) orelse (fnId = FUNC_ACOS) orelse (fnId = FUNC_ATANH)) andalso abs(x) > 1.0 then
      outOfRealDomain = TRUE
    elseif fnId = FUNC_ACOSH andalso x < 1.0 then
      outOfRealDomain = TRUE
    end if
    if outOfRealDomain then
      dim crD as SmFloat, ciD as SmFloat
      if ApplyUnaryComplexTrigById(fnId, x, 0.0, crD, ciD) then
        ValueSetScalarComplexFromFloats(outV, crD, ciD)
        return TRUE
      end if
    end if
  end if
  return FALSE
end function

private sub ScalarComplexPowIntegerNonneg(byval ar as SmFloat, byval ai as SmFloat, byval n as SmInt, byref outR as SmFloat, byref outI as SmFloat)
  if n <= 0 then
    outR = 1.0
    outI = 0.0
    exit sub
  end if
  dim cr as SmFloat = 1.0
  dim ci as SmFloat = 0.0
  dim k as SmInt
  for k = 1 to n
    dim nr as SmFloat = cr * ar - ci * ai
    dim ni as SmFloat = cr * ai + ci * ar
    cr = nr
    ci = ni
  next k
  outR = cr
  outI = ci
end sub

'' Principal branch: ln(z) = ln|z| + i*arg(z); ln(0) -> (-inf, 0).
private sub ScalarPrincipalLnCartesian(byval ar as SmFloat, byval ai as SmFloat, byref outR as SmFloat, byref outI as SmFloat)
  if IsNaNValue(ar) orelse IsNaNValue(ai) then
    outR = MakeNaN()
    outI = MakeNaN()
    exit sub
  end if
  dim mag as SmFloat = CalcHypot(ar, ai)
  if mag = 0.0 then
    outR = -1.0 / 0.0
    outI = 0.0
    exit sub
  end if
  const axisEps as SmFloat = SM_TOL_LOST0
  dim axScale as SmFloat = abs(ar)
  if axScale < 1.0 then axScale = 1.0
  if abs(ai) <= axisEps * axScale andalso ar < 0.0 then
    outR = log(-ar)
    outI = FB_PI_VAL
    exit sub
  end if
  outR = log(mag)
  outI = CalcAtan2(ai, ar)
end sub

private sub ScalarComplexDivide(byval numR as SmFloat, byval numI as SmFloat, byval denR as SmFloat, byval denI as SmFloat, byref outR as SmFloat, byref outI as SmFloat)
  '' Smith divide: scale by the larger denominator part so a finite quotient stays finite.
  if denR = 0.0 andalso denI = 0.0 then
    outR = MakeNaN()
    outI = MakeNaN()
  elseif abs(denR) >= abs(denI) then
    dim rDen as SmFloat = denI / denR
    dim dDen as SmFloat = denR + denI * rDen
    outR = (numR + numI * rDen) / dDen
    outI = (numI - numR * rDen) / dDen
  else
    dim rDen2 as SmFloat = denR / denI
    dim dDen2 as SmFloat = denR * rDen2 + denI
    outR = (numR * rDen2 + numI) / dDen2
    outI = (numI * rDen2 - numR) / dDen2
  end if
end sub

'' Cartesian product; avoid spurious NaN from 0*inf when a factor is purely real or imaginary.
private sub ScalarComplexCartesianMul(byval ar as SmFloat, byval ai as SmFloat, byval br as SmFloat, byval bi as SmFloat, byref outR as SmFloat, byref outI as SmFloat)
  if (ai = 0.0 andalso not IsNaNValue(ai)) andalso br = 0.0 then
    outR = 0.0
  elseif bi = 0.0 then
    outR = ar * br
    if ar = 0.0 andalso IsNaNValue(outR) then outR = 0.0
  elseif (ai = 0.0 andalso not IsNaNValue(ai)) then
    outR = ar * br
  elseif br = 0.0 then
    outR = -ai * bi
  else
    outR = ar * br - ai * bi
  end if
  if (ai = 0.0 andalso not IsNaNValue(ai)) then
    outI = ar * bi
  elseif bi = 0.0 then
    outI = ai * br
  else
    outI = ar * bi + ai * br
  end if
end sub

private function ScalarComplexExpCartesian(byval ar as SmFloat, byval ai as SmFloat, byref outR as SmFloat, byref outI as SmFloat) as Boolean
  if IsTrigRadiansInRange(ai) = FALSE then return FALSE
  dim ea as SmFloat = exp(ar)
  outR = ea * CalcCos(ai)
  outI = ea * CalcSin(ai)
  return TRUE
end function

'' Principal root: (ar + ai*i)^(invN) via polar form (invN = 1/2 for sqrt, 1/n for odd unit root).
private sub ScalarComplexCartesianPrincipalNthRoot(byval ar as SmFloat, byval ai as SmFloat, byval invN as SmFloat, byref outR as SmFloat, byref outI as SmFloat)
  if IsNaNValue(ar) orelse IsNaNValue(ai) then
    outR = MakeNaN()
    outI = MakeNaN()
    exit sub
  end if
  dim mag as SmFloat = CalcHypot(ar, ai)
  if mag = 0.0 then
    outR = 0.0
    outI = 0.0
    exit sub
  end if
  dim angN as SmFloat = CalcAtan2(ai, ar) * invN
  dim rmN as SmFloat
  if abs(invN - 0.5) < SM_TOL_LOST3 then
    rmN = sqr(mag)
  else
    rmN = exp(log(mag) * invN)
  end if
  outR = rmN * CalcCos(angN)
  outI = rmN * CalcSin(angN)
end sub

private sub ScalarComplexPrincipalSqrt(byval ar as SmFloat, byval ai as SmFloat, byref outR as SmFloat, byref outI as SmFloat)
  ScalarComplexCartesianPrincipalNthRoot(ar, ai, 0.5, outR, outI)
end sub

private sub ScalarLnOfTwice(byval ar as SmFloat, byval ai as SmFloat, byref outR as SmFloat, byref outI as SmFloat)
  ScalarPrincipalLnCartesian(ar, ai, outR, outI)
  outR = outR + log(2.0)
end sub

private function MagnitudeAtLeast(byval ar as SmFloat, byval ai as SmFloat, byval limit as SmFloat) as Boolean
  return abs(ar) >= limit orelse abs(ai) >= limit
end function

private function ApplyUnaryComplexTrigById(byval fnId as Integer, byval ar as SmFloat, byval ai as SmFloat, byref outR as SmFloat, byref outI as SmFloat) as Boolean
  if IsUnaryTrigFnId(fnId) then
    if IsTrigCartesianInRange(ar, ai) = FALSE then return FALSE
  elseif IsNaNValue(ar) orelse IsNaNValue(ai) then
    outR = MakeNaN()
    outI = MakeNaN()
    return TRUE
  end if

  select case fnId
    case FUNC_SIN, FUNC_COS, FUNC_TAN
      dim sinAr as SmFloat = CalcSin(ar)
      dim cosAr as SmFloat = CalcCos(ar)
      dim sinhAi as SmFloat = sinh(ai)
      dim coshAi as SmFloat = cosh(ai)
      if fnId = FUNC_SIN then
        outR = sinAr * coshAi
        outI = cosAr * sinhAi
      elseif fnId = FUNC_COS then
        outR = cosAr * coshAi
        outI = -sinAr * sinhAi
      else
        ScalarComplexDivide(sinAr * coshAi, cosAr * sinhAi, cosAr * coshAi, -sinAr * sinhAi, outR, outI)
      end if
    case FUNC_SINH, FUNC_COSH, FUNC_TANH
      dim sinhAr as SmFloat = sinh(ar)
      dim coshAr as SmFloat = cosh(ar)
      dim sinAi as SmFloat = CalcSin(ai)
      dim cosAi as SmFloat = CalcCos(ai)
      if fnId = FUNC_SINH then
        outR = sinhAr * cosAi
        outI = coshAr * sinAi
      elseif fnId = FUNC_COSH then
        outR = coshAr * cosAi
        outI = sinhAr * sinAi
      else
        ScalarComplexDivide(sinhAr * cosAi, coshAr * sinAi, coshAr * cosAi, sinhAr * sinAi, outR, outI)
      end if
    case FUNC_ASINH
      dim z2r as SmFloat = ar * ar - ai * ai
      dim z2i as SmFloat = 2.0 * ar * ai
      dim sqrR as SmFloat
      dim sqrI as SmFloat
      ScalarComplexPrincipalSqrt(z2r + 1.0, z2i, sqrR, sqrI)
      dim sumR as SmFloat = ar + sqrR
      dim sumI as SmFloat = ai + sqrI
      ScalarPrincipalLnCartesian(sumR, sumI, outR, outI)
    case FUNC_ACOSH
      if ai = 0.0 andalso IsNonFiniteValue(ar) = FALSE then
        if ar <= -1.0 then
          outR = acosh(-ar)
          outI = FB_PI_VAL
          exit select
        end if
        if ar >= 1.0 then
          outR = acosh(ar)
          outI = 0.0
          exit select
        end if
        ' Real x in (-1, 1) is i*acos(x). The log formula has magnitude 1, and a hypot
        ' that is 1 ulp low shows up as a real part of -2^-53.
        outR = 0.0
        outI = acos(ar)
        exit select
      end if
      if IsNonFiniteValue(ar) = FALSE andalso IsNonFiniteValue(ai) = FALSE andalso MagnitudeAtLeast(ar, ai, SM_ACOSH_LOG_MIN) then
        ScalarLnOfTwice(ar, ai, outR, outI)
        exit select
      end if
      dim s1r as SmFloat, s1i as SmFloat, s2r as SmFloat, s2i as SmFloat
      ScalarComplexPrincipalSqrt(ar - 1.0, ai, s1r, s1i)
      ScalarComplexPrincipalSqrt(ar + 1.0, ai, s2r, s2i)
      dim wr as SmFloat = s1r * s2r - s1i * s2i
      dim wi as SmFloat = s1r * s2i + s1i * s2r
      ScalarPrincipalLnCartesian(ar + wr, ai + wi, outR, outI)
    case FUNC_ATANH
      dim numTr as SmFloat = 1.0 + ar
      dim numTi as SmFloat = ai
      dim denTr as SmFloat = 1.0 - ar
      dim denTi as SmFloat = -ai
      dim quotR as SmFloat
      dim quotI as SmFloat
      ScalarComplexDivide(numTr, numTi, denTr, denTi, quotR, quotI)
      dim lnR as SmFloat
      dim lnI as SmFloat
      ScalarPrincipalLnCartesian(quotR, quotI, lnR, lnI)
      outR = lnR * 0.5
      outI = lnI * 0.5
    case FUNC_ASIN
      if ai = 0.0 andalso IsNonFiniteValue(ar) = FALSE andalso abs(ar) > 1.0 then
        dim ah as SmFloat = acosh(abs(ar))
        dim signX as SmFloat = iif(ar < 0.0, -1.0, 1.0)
        outR = signX * (FB_PI_VAL * 0.5)
        outI = -signX * ah
        exit select
      end if
      if IsNonFiniteValue(ar) = FALSE andalso IsNonFiniteValue(ai) = FALSE andalso MagnitudeAtLeast(ar, ai, SM_LARGE_MAGNITUDE_MIN) then
        dim negA as Boolean = (ar < 0.0)
        dim br as SmFloat = iif(negA, -ar, ar)
        dim bi as SmFloat = iif(negA, -ai, ai)
        dim lr as SmFloat, li as SmFloat
        ScalarLnOfTwice(br, bi, lr, li)
        outR = FB_PI_VAL * 0.5 + li
        outI = -lr
        if negA then
          outR = -outR
          outI = -outI
        end if
        exit select
      end if
      dim izR as SmFloat = -ai
      dim izI as SmFloat = ar
      dim z2rA as SmFloat = ar * ar - ai * ai
      dim z2iA as SmFloat = 2.0 * ar * ai
      dim oneMz2r as SmFloat = 1.0 - z2rA
      dim oneMz2i as SmFloat = -z2iA
      dim sqrRa as SmFloat
      dim sqrIa as SmFloat
      ScalarComplexPrincipalSqrt(oneMz2r, oneMz2i, sqrRa, sqrIa)
      dim wR as SmFloat = izR + sqrRa
      dim wI as SmFloat = izI + sqrIa
      dim lnRa as SmFloat
      dim lnIa as SmFloat
      ScalarPrincipalLnCartesian(wR, wI, lnRa, lnIa)
      outR = lnIa
      outI = -lnRa
    case FUNC_ACOS
      dim asR as SmFloat
      dim asI as SmFloat
      if ApplyUnaryComplexTrigById(FUNC_ASIN, ar, ai, asR, asI) = FALSE then return FALSE
      outR = FB_PI_VAL / 2.0 - asR
      outI = -asI
    case FUNC_ATAN
      dim izr as SmFloat = -ai
      dim izi as SmFloat = ar
      dim oneMizr as SmFloat = 1.0 - izr
      dim oneMizi as SmFloat = -izi
      dim onePizr as SmFloat = 1.0 + izr
      dim onePizi as SmFloat = izi
      dim ln1mR as SmFloat
      dim ln1mI as SmFloat
      dim ln1pR as SmFloat
      dim ln1pI as SmFloat
      ScalarPrincipalLnCartesian(oneMizr, oneMizi, ln1mR, ln1mI)
      ScalarPrincipalLnCartesian(onePizr, onePizi, ln1pR, ln1pI)
      dim dR as SmFloat = ln1mR - ln1pR
      dim dI as SmFloat = ln1mI - ln1pI
      outR = -dI * 0.5
      outI = dR * 0.5
    case else
      return FALSE
  end select
  return TRUE
end function

'' Gamma(z) via Lanczos (complex); factorial(n) uses Gamma(n+1).
private function ScalarComplexGamma(byval zr as SmFloat, byval zi as SmFloat, byref outR as SmFloat, byref outI as SmFloat) as Boolean
  if IsNonFiniteValue(zr) orelse IsNonFiniteValue(zi) then
    outR = MakeNaN()
    outI = MakeNaN()
    return TRUE
  end if
  if zr < 0.5 then
    '' The Lanczos sum below loses accuracy left of Re(z) = 0.5 (fact(-10+i) was off by 2e-3):
    '' Gamma(z) = pi / (sin(pi z) Gamma(1 - z)), with sin(pi z) = sin(pi x) cosh(pi y) + i cos(pi x) sinh(pi y).
    dim sinPiR as SmFloat = CalcSin(FB_PI_VAL * zr) * cosh(FB_PI_VAL * zi)
    dim sinPiI as SmFloat = CalcCos(FB_PI_VAL * zr) * sinh(FB_PI_VAL * zi)
    dim gR as SmFloat
    dim gI as SmFloat
    if ScalarComplexGamma(1.0 - zr, -zi, gR, gI) = FALSE then return FALSE
    dim denR as SmFloat
    dim denI as SmFloat
    ScalarComplexCartesianMul(sinPiR, sinPiI, gR, gI, denR, denI)
    ScalarComplexDivide(FB_PI_VAL, 0.0, denR, denI, outR, outI)
    return TRUE
  end if
  '' SM_FIXED_WIDTH_BEGIN: Lanczos (g = 7, n = 9) coefficients carry about 15 digits; they set the accuracy of Gamma.
  static lanczosC(0 to 8) as SmFloat = { _
    0.99999999999980993, 676.5203681218851, -1259.1392167224028, 771.32342877765313, _
    -176.61502916214059, 12.507343278686905, -0.13857109526572012, 9.9843695780195716e-6, 1.5056327351493116e-7 }
  '' SM_FIXED_WIDTH_END
  const lanczosG as SmFloat = 7.0
  dim zmr as SmFloat = zr - 1.0
  dim zmi as SmFloat = zi
  dim xRe as SmFloat = lanczosC(0)
  dim xIm as SmFloat = 0.0
  dim i as Integer
  for i = 1 to 8
    dim dr as SmFloat = zmr + SmCFloat(i)
    dim di as SmFloat = zmi
    dim quotR as SmFloat
    dim quotI as SmFloat
    ScalarComplexDivide(lanczosC(i), 0.0, dr, di, quotR, quotI)
    xRe += quotR
    xIm += quotI
  next i
  dim tRe as SmFloat = zmr + lanczosG + 0.5
  dim tIm as SmFloat = zmi
  dim lnRe as SmFloat
  dim lnIm as SmFloat
  ScalarPrincipalLnCartesian(tRe, tIm, lnRe, lnIm)
  dim pwRe as SmFloat = zmr + 0.5
  dim pwIm as SmFloat = zmi
  dim lnPowRe as SmFloat
  dim lnPowIm as SmFloat
  ScalarComplexCartesianMul(pwRe, pwIm, lnRe, lnIm, lnPowRe, lnPowIm)
  dim powRe as SmFloat
  dim powIm as SmFloat
  if ScalarComplexExpCartesian(lnPowRe, lnPowIm, powRe, powIm) = FALSE then return FALSE
  dim expNegPrR as SmFloat
  dim expNegPrI as SmFloat
  if ScalarComplexExpCartesian(-tRe, -tIm, expNegPrR, expNegPrI) = FALSE then return FALSE
  dim prodRe as SmFloat
  dim prodIm as SmFloat
  ScalarComplexCartesianMul(FB_SQRT_TWO_PI_VAL * powRe, FB_SQRT_TWO_PI_VAL * powIm, expNegPrR, expNegPrI, prodRe, prodIm)
  ScalarComplexCartesianMul(prodRe, prodIm, xRe, xIm, outR, outI)
  return TRUE
end function

'' intV/uintV before flag fields: avoids x86_64 UDT padding bugs with leading Boolean/Integer sentinels.
private type ExactCartesianComponent
  intV as SmInt
  uintV as SmUInt
  hasInt as Boolean
  hasUInt as Boolean
end type

private sub ExactCartesianComponentClear(byref c as ExactCartesianComponent)
  c.hasInt = FALSE
  c.intV = 0
  c.hasUInt = FALSE
  c.uintV = 0
end sub

'' Signed SmInt with two's-complement uint companion (negative values included).
private sub ExactCartesianComponentAssignFromSignedInt(byref c as ExactCartesianComponent, byval n as SmInt)
  ExactCartesianComponentClear(c)
  c.hasInt = TRUE
  c.intV = n
  c.hasUInt = TRUE
  c.uintV = SmCUInt(n)
end sub

private sub ExactCartesianComponentAssignFromSmInt(byref c as ExactCartesianComponent, byval n as SmInt)
  ExactCartesianComponentAssignFromSignedInt(c, n)
end sub

private sub ExactCartesianComponentAssignFromSmUInt(byref c as ExactCartesianComponent, byval u as SmUInt)
  ExactCartesianComponentClear(c)
  c.hasUInt = TRUE
  c.uintV = u
  if u <= SM_INT_MAX_U then
    c.hasInt = TRUE
    c.intV = SmCInt(u)
  end if
end sub

private function TryExactCartesianComponentToSmInt(byref c as ExactCartesianComponent, byref outI as SmInt) as Boolean
  if c.hasInt then
    outI = c.intV
    return TRUE
  end if
  if c.hasUInt andalso c.uintV <= SM_INT_MAX_U then
    outI = SmCInt(c.uintV)
    return TRUE
  end if
  if c.hasInt = FALSE andalso c.hasUInt = FALSE then
    outI = 0
    return TRUE
  end if
  return FALSE
end function

private function TryExtractExactCartesianComponent(byval isImag as Boolean, byref sv as ScalarValue, byref c as ExactCartesianComponent) as Boolean
  ScalarRepairExactMetadata(sv)
  if isImag = FALSE then
    if ScalarHasRenderRational(sv) then return FALSE
    if ScalarExactSmIntValid(sv) then
      ExactCartesianComponentAssignFromSmInt(c, sv.exactInt)
      if sv.exactInt < 0 andalso ScalarExactSmUIntValid(sv) then
        c.hasUInt = TRUE
        c.uintV = sv.exactUInt
      end if
      return TRUE
    end if
    if sv.scalarStorageKind = SSK_SMINT then
      ExactCartesianComponentAssignFromSmInt(c, sv.exactInt)
      if sv.exactInt < 0 andalso sv.exactUInt <> 0 then
        c.hasUInt = TRUE
        c.uintV = sv.exactUInt
      end if
      return TRUE
    end if
    if ScalarExactSmUIntValid(sv) then
      ExactCartesianComponentAssignFromSmUInt(c, sv.exactUInt)
      return TRUE
    end if
    if sv.scalarStorageKind = SSK_SMUINT then
      ExactCartesianComponentAssignFromSmUInt(c, sv.exactUInt)
      return TRUE
    end if
    dim tRe as SmInt
    if TryGetExactSmIntFromFloatForPromote(sv.scalar, tRe) then
      ExactCartesianComponentAssignFromSmInt(c, tRe)
      return TRUE
    end if
    return FALSE
  end if

  if ScalarHasImagRenderRational(sv) then return FALSE
  if ScalarImagExactSmIntValid(sv) then
    if sv.imagExactInt = 0 andalso sv.imag <> 0.0 then return FALSE
    ExactCartesianComponentAssignFromSmInt(c, sv.imagExactInt)
    if sv.imagExactInt < 0 andalso ScalarImagExactSmUIntValid(sv) then
      c.hasUInt = TRUE
      c.uintV = sv.imagExactUInt
    end if
    return TRUE
  end if
  if ScalarImagExactSmUIntValid(sv) then
    ExactCartesianComponentAssignFromSmUInt(c, sv.imagExactUInt)
    return TRUE
  end if
  if ScalarImagExactMetadataMatchesFloat(sv) then
    if ScalarImagExactSmIntMetadataValid(sv) then
      ExactCartesianComponentAssignFromSmInt(c, sv.imagExactInt)
      if sv.imagExactInt < 0 andalso ScalarImagExactSmUIntMetadataValid(sv) then
        c.hasUInt = TRUE
        c.uintV = sv.imagExactUInt
      end if
      return TRUE
    end if
    if ScalarImagExactSmUIntMetadataValid(sv) then
      ExactCartesianComponentAssignFromSmUInt(c, sv.imagExactUInt)
      return TRUE
    end if
  end if
  if ScalarHasNonzeroImaginaryPart(sv) = FALSE then
    ExactCartesianComponentAssignFromSmInt(c, 0)
    return TRUE
  end if
  dim tIm as SmInt
  if TryGetExactSmIntFromFloatForPromote(sv.imag, tIm) then
    if tIm = 0 andalso sv.imag <> 0.0 then return FALSE
    ExactCartesianComponentAssignFromSmInt(c, tIm)
    return TRUE
  end if
  return FALSE
end function

private function TryExtractExactRealComponent(byref sv as ScalarValue, byref c as ExactCartesianComponent) as Boolean
  return TryExtractExactCartesianComponent(FALSE, sv, c)
end function

private function TryExtractExactImagComponent(byref sv as ScalarValue, byref c as ExactCartesianComponent) as Boolean
  return TryExtractExactCartesianComponent(TRUE, sv, c)
end function

private sub ValueSetScalarFromExactCartesianComponent(byref v as EvalValue, byref c as ExactCartesianComponent)
  if c.hasInt then
    ValueSetSmInt(v, c.intV)
    if c.intV < 0 andalso c.hasUInt then
      ScalarSetExactSmUIntValid(v.scalarValue, TRUE)
      v.scalarValue.exactUInt = c.uintV
    end if
  elseif c.hasUInt then
    ValueSetSmUInt(v, c.uintV)
  else
    ValueSetScalar(v, 0.0)
  end if
  ScalarClearImag(v.scalarValue)
end sub

private sub ScalarApplyExactImagFromCartesianComponent(byref sv as ScalarValue, byref c as ExactCartesianComponent)
  ScalarSetImagExactSmIntValid(sv, FALSE)
  ScalarSetImagExactSmUIntValid(sv, FALSE)
  sv.imagExactInt = 0
  sv.imagExactUInt = 0
  sv.imag = 0.0
  if c.hasInt = FALSE andalso c.hasUInt = FALSE then exit sub
  if c.hasInt then
    ScalarSetImagExactSmIntValid(sv, TRUE)
    sv.imagExactInt = c.intV
    sv.imag = SmCFloat(c.intV)
    if c.hasUInt then
      ScalarSetImagExactSmUIntValid(sv, TRUE)
      sv.imagExactUInt = c.uintV
    else
      ScalarSetImagExactSmUIntValid(sv, TRUE)
      sv.imagExactUInt = SmCUInt(c.intV)
    end if
  else
    ScalarSetImagExactSmUIntValid(sv, TRUE)
    sv.imagExactUInt = c.uintV
    sv.imag = SmCFloat(c.uintV)
    if c.uintV <= SM_INT_MAX_U then
      ScalarSetImagExactSmIntValid(sv, TRUE)
      sv.imagExactInt = SmCInt(c.uintV)
    end if
  end if
  ScalarRepairExactMetadata(sv)
end sub

private sub ValueSetScalarComplexFromExactCartesian(byref v as EvalValue, byref re as ExactCartesianComponent, byref im as ExactCartesianComponent)
  ValueSetScalarFromExactCartesianComponent(v, re)
  v.scalarValue.imag = 0.0
  ScalarApplyExactImagFromCartesianComponent(v.scalarValue, im)
  ScalarRepairExactMetadata(v.scalarValue)
  ScalarNormalizeIfPureReal(v.scalarValue)
end sub

private function TryApplyExactCartesianBinaryOp(byval isAdd as Boolean, byref a as ExactCartesianComponent, byref b as ExactCartesianComponent, byref result as ExactCartesianComponent) as Boolean
  ExactCartesianComponentClear(result)
  dim ai as SmInt, bi as SmInt, oi as SmInt
  if TryExactCartesianComponentToSmInt(a, ai) andalso TryExactCartesianComponentToSmInt(b, bi) then
    if isAdd then
      if TryAddSmInt(ai, bi, oi) = FALSE then return FALSE
    else
      if TrySubSmInt(ai, bi, oi) = FALSE then return FALSE
    end if
    ExactCartesianComponentAssignFromSmInt(result, oi)
    return TRUE
  end if
  if isAdd andalso a.hasUInt andalso b.hasUInt then
    dim ou as SmUInt
    if TryAddSmUIntChecked(a.uintV, b.uintV, ou) = FALSE then return FALSE
    ExactCartesianComponentAssignFromSmUInt(result, ou)
    return TRUE
  end if
  return FALSE
end function

'' Near-integer 1/floatV. useAbs: round(|1/f|) into positive outRounded; else round(1/f) keeping sign.

private function TryApplyExactComplexCartesianBinary(byref leftS as ScalarValue, byref rightS as ScalarValue, byval op as UByte, byref outV as EvalValue) as Boolean
  if ScalarHasRenderRational(leftS) orelse ScalarHasImagRenderRational(leftS) _
    orelse ScalarHasRenderRational(rightS) orelse ScalarHasImagRenderRational(rightS) then
    return FALSE
  end if
  dim lRe as ExactCartesianComponent
  dim lIm as ExactCartesianComponent
  dim rRe as ExactCartesianComponent
  dim rIm as ExactCartesianComponent
  dim oRe as ExactCartesianComponent
  dim oIm as ExactCartesianComponent
  if TryExtractExactCartesianComponent(FALSE, leftS, lRe) = FALSE then return FALSE
  if TryExtractExactCartesianComponent(TRUE, leftS, lIm) = FALSE then return FALSE
  if TryExtractExactCartesianComponent(FALSE, rightS, rRe) = FALSE then return FALSE
  if TryExtractExactCartesianComponent(TRUE, rightS, rIm) = FALSE then return FALSE

  if op = CHAR_PLUS then
    if TryApplyExactCartesianBinaryOp(TRUE, lRe, rRe, oRe) = FALSE then return FALSE
    if TryApplyExactCartesianBinaryOp(TRUE, lIm, rIm, oIm) = FALSE then return FALSE
    ValueSetScalarComplexFromExactCartesian(outV, oRe, oIm)
    return TRUE
  end if

  if op = CHAR_MINUS then
    if TryApplyExactCartesianBinaryOp(FALSE, lRe, rRe, oRe) = FALSE then return FALSE
    if TryApplyExactCartesianBinaryOp(FALSE, lIm, rIm, oIm) = FALSE then return FALSE
    ValueSetScalarComplexFromExactCartesian(outV, oRe, oIm)
    return TRUE
  end if

  if op = CHAR_ASTERISK then
    dim lar as SmInt, lai as SmInt, lbr as SmInt, lbi as SmInt
    dim p1 as SmInt, p2 as SmInt, p3 as SmInt, p4 as SmInt
    dim oreI as SmInt, oimI as SmInt
    if TryExactCartesianComponentToSmInt(lRe, lar) = FALSE then return FALSE
    if TryExactCartesianComponentToSmInt(lIm, lai) = FALSE then return FALSE
    if TryExactCartesianComponentToSmInt(rRe, lbr) = FALSE then return FALSE
    if TryExactCartesianComponentToSmInt(rIm, lbi) = FALSE then return FALSE
    if TryMulSmInt(lar, lbr, p1) = FALSE then return FALSE
    if TryMulSmInt(lai, lbi, p2) = FALSE then return FALSE
    if TryMulSmInt(lar, lbi, p3) = FALSE then return FALSE
    if TryMulSmInt(lai, lbr, p4) = FALSE then return FALSE
    if TrySubSmInt(p1, p2, oreI) = FALSE then return FALSE
    if TryAddSmInt(p3, p4, oimI) = FALSE then return FALSE
    ExactCartesianComponentAssignFromSmInt(oRe, oreI)
    ExactCartesianComponentAssignFromSmInt(oIm, oimI)
    ValueSetScalarComplexFromExactCartesian(outV, oRe, oIm)
    return TRUE
  end if

  if op = CHAR_DIVIDE then
    dim lar as SmInt, lai as SmInt, lbr as SmInt, lbi as SmInt
    dim p1 as SmInt, p2 as SmInt, p3 as SmInt, p4 as SmInt, p5 as SmInt, p6 as SmInt
    dim numRe as SmInt, numIm as SmInt, denom as SmInt, qRe as SmInt, qIm as SmInt
    if TryExactCartesianComponentToSmInt(lRe, lar) = FALSE then return FALSE
    if TryExactCartesianComponentToSmInt(lIm, lai) = FALSE then return FALSE
    if TryExactCartesianComponentToSmInt(rRe, lbr) = FALSE then return FALSE
    if TryExactCartesianComponentToSmInt(rIm, lbi) = FALSE then return FALSE
    if TryMulSmInt(lar, lbr, p1) = FALSE then return FALSE
    if TryMulSmInt(lai, lbi, p2) = FALSE then return FALSE
    if TryAddSmInt(p1, p2, numRe) = FALSE then return FALSE
    if TryMulSmInt(lbr, lbr, p3) = FALSE then return FALSE
    if TryMulSmInt(lbi, lbi, p4) = FALSE then return FALSE
    if TryAddSmInt(p3, p4, denom) = FALSE then return FALSE
    if denom = 0 then return FALSE
    if TryMulSmInt(lai, lbr, p5) = FALSE then return FALSE
    if TryMulSmInt(lar, lbi, p6) = FALSE then return FALSE
    if TrySubSmInt(p5, p6, numIm) = FALSE then return FALSE
    if TryQuotExactSmInt(numRe, denom, qRe) = FALSE then return FALSE
    if TryQuotExactSmInt(numIm, denom, qIm) = FALSE then return FALSE
    ExactCartesianComponentAssignFromSmInt(oRe, qRe)
    ExactCartesianComponentAssignFromSmInt(oIm, qIm)
    ValueSetScalarComplexFromExactCartesian(outV, oRe, oIm)
    return TRUE
  end if

  return FALSE
end function

private sub ValueSetScalarComplexFromEvalRealImagParts(byref outV as EvalValue, byref rePart as EvalValue, byref imPart as EvalValue)
  dim reC as ExactCartesianComponent
  dim imC as ExactCartesianComponent
  if TryExtractExactRealComponent(rePart.scalarValue, reC) andalso TryExtractExactRealComponent(imPart.scalarValue, imC) then
    ValueSetScalarComplexFromExactCartesian(outV, reC, imC)
  else
    ValueSetScalarComplexFromFloats(outV, rePart.scalar, imPart.scalar)
  end if
end sub

'' Negative real sqrt (complex mode): |x| via same sqrt policy as sqrt(|x|), then pure imaginary.
private sub ValueSetPureImaginaryFromMagnitudeScalar(byref outV as EvalValue, byref magSv as ScalarValue)
  ValueSetSmInt(outV, 0)
  if ScalarHasExactIntegerPayload(magSv) then
    if ScalarExactSmIntValid(magSv) then
      ScalarSetImagExactSmIntValid(outV.scalarValue, TRUE)
      outV.scalarValue.imagExactInt = magSv.exactInt
      if magSv.exactInt >= 0 then
        ScalarSetImagExactSmUIntValid(outV.scalarValue, TRUE)
        outV.scalarValue.imagExactUInt = SmCUInt(magSv.exactInt)
      else
        ScalarSetImagExactSmUIntValid(outV.scalarValue, FALSE)
        outV.scalarValue.imagExactUInt = 0
      end if
      outV.scalarValue.imag = SmCFloat(magSv.exactInt)
    elseif ScalarExactSmUIntValid(magSv) then
      ScalarSetImagExactSmUIntValid(outV.scalarValue, TRUE)
      outV.scalarValue.imagExactUInt = magSv.exactUInt
      outV.scalarValue.imag = SmCFloat(magSv.exactUInt)
      if magSv.exactUInt <= SM_INT_MAX_U then
        ScalarSetImagExactSmIntValid(outV.scalarValue, TRUE)
        outV.scalarValue.imagExactInt = SmCInt(magSv.exactUInt)
      else
        ScalarSetImagExactSmIntValid(outV.scalarValue, FALSE)
        outV.scalarValue.imagExactInt = 0
      end if
    else
      outV.scalarValue.imag = magSv.scalar
      ScalarSetImagExactSmIntValid(outV.scalarValue, FALSE)
      ScalarSetImagExactSmUIntValid(outV.scalarValue, FALSE)
    end if
  else
    outV.scalarValue.imag = magSv.scalar
    ScalarSetImagExactSmIntValid(outV.scalarValue, FALSE)
    ScalarSetImagExactSmUIntValid(outV.scalarValue, FALSE)
    outV.scalarValue.imagExactInt = 0
    outV.scalarValue.imagExactUInt = 0
  end if
  ScalarRepairExactMetadata(outV.scalarValue)
end sub

private sub SetEvalPureImaginaryFromRootMagnitude(byval rootCand as SmInt, byref outV as EvalValue)
  dim magV as EvalValue
  ValueSetSmInt(magV, rootCand)
  ValueSetPureImaginaryFromMagnitudeScalar(outV, magV.scalarValue)
end sub

private sub ApplySqrtNegativeRealAsPureImagComplex(byref scalarV as ScalarValue, byref outV as EvalValue)
  dim absV as EvalValue
  ApplyAbsScalarValue(scalarV, absV)
  dim magV as EvalValue
  ApplySqrtScalarValue(absV.scalarValue, magV)
  ValueSetPureImaginaryFromMagnitudeScalar(outV, magV.scalarValue)
end sub

'' Principal complex sqrt; promote to exact int complex when square verifies against exact input.
private function TryRefineSqrtPrincipalToExactComplex(byref inSv as ScalarValue, byval sqrtR as SmFloat, byval sqrtI as SmFloat, byref outV as EvalValue) as Boolean
  if IsNonFiniteValue(sqrtR) orelse IsNonFiniteValue(sqrtI) then return FALSE
  dim reC as ExactCartesianComponent
  dim imC as ExactCartesianComponent
  if TryExtractExactRealComponent(inSv, reC) = FALSE then return FALSE
  if TryExtractExactImagComponent(inSv, imC) = FALSE then return FALSE
  dim arI as SmInt
  dim aiI as SmInt
  if TryExactCartesianComponentToSmInt(reC, arI) = FALSE then return FALSE
  if TryExactCartesianComponentToSmInt(imC, aiI) = FALSE then return FALSE
  dim rootRi as SmInt
  dim rootIi as SmInt
  if TryRoundFloatToSmInt(sqrtR, rootRi) = FALSE orelse TryRoundFloatToSmInt(sqrtI, rootIi) = FALSE then return FALSE
  if TryVerifyComplexCartesianSquareExact(rootRi, rootIi, arI, aiI) = FALSE then return FALSE
  dim rePart as EvalValue
  dim imPart as EvalValue
  ValueSetSmInt(rePart, rootRi)
  ValueSetSmInt(imPart, rootIi)
  ValueSetScalarComplexFromEvalRealImagParts(outV, rePart, imPart)
  return TRUE
end function

private sub ApplyUnarySqrtEval(byref scalarV as ScalarValue, byref outV as EvalValue)
  if Parser_SupportComplexNumbers then
    dim arU as SmFloat
    dim aiU as SmFloat
    ScalarLoadCartesian(scalarV, arU, aiU)
    if ScalarHasNonzeroImaginaryPart(scalarV) then
      ApplySqrtComplexPrincipalUnary(scalarV, outV)
      exit sub
    end if
    if IsNonFiniteValue(arU) = FALSE andalso arU < 0.0 andalso aiU = 0.0 then
      ApplySqrtNegativeRealAsPureImagComplex(scalarV, outV)
      exit sub
    end if
  end if
  ApplySqrtScalarValue(scalarV, outV)
end sub

private sub ApplySqrtComplexPrincipalUnary(byref inSv as ScalarValue, byref outV as EvalValue)
  dim cr as SmFloat
  dim ci as SmFloat
  ScalarLoadCartesian(inSv, cr, ci)
  if IsNaNValue(cr) orelse IsNaNValue(ci) then
    ValueSetScalarComplexFromFloats(outV, MakeNaN(), MakeNaN())
    exit sub
  end if
  dim mag as SmFloat = CalcHypot(cr, ci)
  if mag = 0.0 then
    ValueSetScalarComplexFromFloats(outV, 0.0, 0.0)
    exit sub
  end if
  dim sqrtR as SmFloat
  dim sqrtI as SmFloat
  ScalarComplexPrincipalSqrt(cr, ci, sqrtR, sqrtI)
  if TryRefineSqrtPrincipalToExactComplex(inSv, sqrtR, sqrtI, outV) then exit sub
  ValueSetScalarComplexFromFloats(outV, sqrtR, sqrtI)
end sub

'' After principal complex **, promote to exact scalar/complex when real ** verification applies (pure real operands).
private function TryRefinePowPrincipalToExactScalarResult(byref leftS as ScalarValue, byref rightS as ScalarValue, byval powR as SmFloat, byval powI as SmFloat, byref outV as EvalValue) as Boolean
  const eps as SmFloat = SM_TOL_LOST3
  dim ar as SmFloat, ai as SmFloat, br as SmFloat, bi as SmFloat
  ScalarLoadCartesian(leftS, ar, ai)
  ScalarLoadCartesian(rightS, br, bi)
  if abs(ai) > eps orelse abs(bi) > eps then return FALSE

  dim p as SmFloat = br
  if IsNonFiniteValue(p) orelse IsNonFiniteValue(powR) orelse IsNonFiniteValue(powI) then return FALSE

  dim valueInt as SmInt
  dim hasSigned as Boolean = TryGetExactSignedIntNoSmUIntWrapScalarStrict(leftS, valueInt)
  dim inpU as SmUInt
  dim hasUInt as Boolean = TryGetExactNonNegativeSmUIntScalar(leftS, inpU)

  if p > 0.0 andalso p < 1.0 then
    dim nRoot as SmInt
    if FractionalPowerResolveRootDegree(p, nRoot) = FALSE then return FALSE
    if hasSigned andalso valueInt < 0 then
      if abs(powR) > eps then return FALSE
      dim rootCand as SmInt
      if TryRoundFloatToSmInt(powI, rootCand) = FALSE then return FALSE
      dim verifyBase as SmInt = valueInt
      if nRoot = 2 andalso valueInt <> SM_INT_MIN then verifyBase = -valueInt
      if TryPowVerifyRootExact(verifyBase, rootCand, nRoot) = FALSE then
        if nRoot <> 2 orelse TryPowVerifyRootExact(valueInt, rootCand, nRoot) = FALSE then return FALSE
      end if
      SetEvalPureImaginaryFromRootMagnitude(rootCand, outV)
      return TRUE
    elseif hasSigned andalso valueInt >= 0 then
      if abs(powI) > eps then return FALSE
      dim rootCand as SmInt
      if TryRoundFloatToSmInt(powR, rootCand) = FALSE then return FALSE
      if TryPowVerifyRootExact(valueInt, rootCand, nRoot) = FALSE then return FALSE
      ValueSetSmInt(outV, rootCand)
      return TRUE
    elseif hasUInt then
      if abs(powI) > eps then return FALSE
      return TryRestoreExactUnsignedNthRoot(inpU, powR, nRoot, outV)
    end if
    return FALSE
  end if

  if p >= 1.0 then
    dim nExp as SmInt
    if TryGetSmallIntegerExponent(p, nExp) = FALSE then return FALSE
    if abs(powI) > eps then return FALSE
    if hasSigned then
      dim powResult as SmInt
      if TryRoundFloatToSmInt(powR, powResult) = FALSE then return FALSE
      if TryPowVerifyIntExponentExact(valueInt, powResult, nExp) = FALSE then return FALSE
      ValueSetSmInt(outV, powResult)
      return TRUE
    elseif hasUInt then
      return TryRestoreExactUnsignedIntPow(inpU, powR, nExp, outV)
    end if
  end if
  return FALSE
end function

private function TryNegateExactCartesianComponent(byref c as ExactCartesianComponent, byref outC as ExactCartesianComponent) as Boolean
  dim i as SmInt
  if TryExactCartesianComponentToSmInt(c, i) then
    if i = SM_INT_MIN then return FALSE
    ExactCartesianComponentAssignFromSignedInt(outC, -i)
    return TRUE
  end if
  if c.hasUInt then return FALSE
  ExactCartesianComponentAssignFromSignedInt(outC, 0)
  return TRUE
end function

private function TryNegateExactComplexScalar(byref sv as ScalarValue, byref outV as EvalValue) as Boolean
  if ScalarHasNonzeroImaginaryPart(sv) = FALSE then return FALSE
  dim lRe as ExactCartesianComponent
  dim lIm as ExactCartesianComponent
  dim oRe as ExactCartesianComponent
  dim oIm as ExactCartesianComponent
  if TryExtractExactRealComponent(sv, lRe) = FALSE then return FALSE
  if TryExtractExactImagComponent(sv, lIm) = FALSE then return FALSE
  if TryNegateExactCartesianComponent(lRe, oRe) = FALSE then return FALSE
  if TryNegateExactCartesianComponent(lIm, oIm) = FALSE then return FALSE
  ValueSetScalarComplexFromExactCartesian(outV, oRe, oIm)
  return TRUE
end function

private sub ScalarSplitCartesianParts(byref scalarV as ScalarValue, byval ar as SmFloat, byval ai as SmFloat, byref svRe as ScalarValue, byref svIm as ScalarValue)
  svRe = scalarV
  svRe.scalar = ar
  ScalarClearImag(svRe)
  dim imOnly as ScalarValue
  imOnly.scalar = ai
  ScalarClearImag(imOnly)
  if ScalarImagExactSmIntValid(scalarV) then
    imOnly.exactIntValid = TRUE
    imOnly.exactInt = scalarV.imagExactInt
    if ScalarImagExactSmUIntValid(scalarV) then
      imOnly.exactUIntValid = TRUE
      imOnly.exactUInt = scalarV.imagExactUInt
    end if
  elseif ScalarImagExactSmUIntValid(scalarV) then
    imOnly.exactUIntValid = TRUE
    imOnly.exactUInt = scalarV.imagExactUInt
  end if
  svIm = imOnly
end sub

private sub CalcRoundingFnCartesian(byval fnId as Integer, byref scalarV as ScalarValue, byval ar as SmFloat, byval ai as SmFloat, byref outV as EvalValue)
  dim svRe as ScalarValue
  dim svImOnly as ScalarValue
  ScalarSplitCartesianParts(scalarV, ar, ai, svRe, svImOnly)
  dim outRe as EvalValue
  dim outIm as EvalValue
  calcRoundingFn(fnId, svRe, outRe)
  calcRoundingFn(fnId, svImOnly, outIm)
  ValueSetScalarComplexFromEvalRealImagParts(outV, outRe, outIm)
end sub

'' n! as SmFloat for n > FactorialMaxArg(): table built once by the same recurrence as the old run-time loop

private function ApplyUnaryComplexSupportScalars(byval fnId as Integer, byref scalarV as ScalarValue, byref outV as EvalValue) as Boolean
  dim isCxComponentUnary as Boolean = (fnId = FUNC_REAL) orelse (fnId = FUNC_IMAG) orelse (fnId = FUNC_PHASE) orelse (fnId = FUNC_POLAR) orelse (fnId = FUNC_CART) orelse (fnId = FUNC_CONJ)
  if Parser_SupportComplexNumbers = FALSE then
    if isCxComponentUnary = FALSE then return FALSE
  end if

  dim ar as SmFloat
  dim ai as SmFloat
  ScalarLoadCartesian(scalarV, ar, ai)
  if Parser_SupportComplexNumbers = FALSE andalso ScalarHasNonzeroImaginaryPart(scalarV) then return FALSE

  select case fnId
    case FUNC_REAL
      dim cRe as ExactCartesianComponent
      if TryExtractExactRealComponent(scalarV, cRe) then
        ValueSetScalarFromExactCartesianComponent(outV, cRe)
      else
        ValueSetScalar(outV, ar)
        ScalarClearImag(outV.scalarValue)
      end if
    case FUNC_IMAG
      dim cIm as ExactCartesianComponent
      if Parser_SupportComplexNumbers andalso TryExtractExactImagComponent(scalarV, cIm) then
        ValueSetScalarFromExactCartesianComponent(outV, cIm)
      else
        ValueSetScalar(outV, ai)
        ScalarClearImag(outV.scalarValue)
      end if
    case FUNC_PHASE
      ValueSetScalarMaybeExact(outV, CalcAtan2(ai, ar))
    case FUNC_POLAR
      dim polarVals(0 to 1) as ScalarValue
      dim polarMag as EvalValue
      dim polarAng as EvalValue
      ValueSetScalarMaybeExact(polarMag, CalcHypot(ar, ai))
      ValueSetScalarMaybeExact(polarAng, CalcAtan2(ai, ar))
      polarVals(0) = polarMag.scalarValue
      polarVals(1) = polarAng.scalarValue
      ValueSetArrayFromScalarValues(outV, polarVals())
    case FUNC_CART
      if Parser_SupportComplexNumbers then
        dim cReCart as ExactCartesianComponent
        dim cImCart as ExactCartesianComponent
        if TryExtractExactRealComponent(scalarV, cReCart) andalso TryExtractExactImagComponent(scalarV, cImCart) then
          ValueSetScalarComplexFromExactCartesian(outV, cReCart, cImCart)
        else
          ValueSetScalarComplexFromFloats(outV, ar, ai)
        end if
      else
        ValueSetScalarMaybeExact(outV, ar)
        ScalarClearImag(outV.scalarValue)
      end if
    case FUNC_CONJ
      if Parser_SupportComplexNumbers then
        dim cRe as ExactCartesianComponent
        dim cIm as ExactCartesianComponent
        dim cImConj as ExactCartesianComponent
        if TryExtractExactRealComponent(scalarV, cRe) andalso TryExtractExactImagComponent(scalarV, cIm) then
          if ScalarHasNonzeroImaginaryPart(scalarV) andalso TryNegateExactCartesianComponent(cIm, cImConj) = FALSE then
            ValueSetScalarComplexFromFloats(outV, ar, -ai)
          else
            if ScalarHasNonzeroImaginaryPart(scalarV) then
              ValueSetScalarComplexFromExactCartesian(outV, cRe, cImConj)
            else
              ValueSetScalarComplexFromExactCartesian(outV, cRe, cIm)
            end if
          end if
        else
          ValueSetScalarComplexFromFloats(outV, ar, -ai)
        end if
      else
        ValueSetScalarMaybeExact(outV, ar)
        ScalarClearImag(outV.scalarValue)
      end if
    case FUNC_INT, FUNC_TRUNC, FUNC_FLOOR, FUNC_CEIL, FUNC_ROUND
      if Parser_SupportComplexNumbers = FALSE then return FALSE
      CalcRoundingFnCartesian(fnId, scalarV, ar, ai, outV)
    case FUNC_FRAC
      if Parser_SupportComplexNumbers = FALSE then return FALSE
      dim svFracRe as ScalarValue
      dim svFracIm as ScalarValue
      ScalarSplitCartesianParts(scalarV, ar, ai, svFracRe, svFracIm)
      dim fracIntRe as EvalValue
      dim fracIntIm as EvalValue
      calcRoundingFn(FUNC_INT, svFracRe, fracIntRe)
      calcRoundingFn(FUNC_INT, svFracIm, fracIntIm)
      dim fracOutRe as EvalValue
      dim fracOutIm as EvalValue
      ValueSetScalar(fracOutRe, ar - fracIntRe.scalar)
      ValueSetScalar(fracOutIm, ai - fracIntIm.scalar)
      ValueSetScalarComplexFromEvalRealImagParts(outV, fracOutRe, fracOutIm)
    case FUNC_ABS
      if ScalarHasNonzeroImaginaryPart(scalarV) = FALSE then
        return ApplyAbsScalarValue(scalarV, outV)
      end if
      if Parser_SupportComplexNumbers = FALSE then return FALSE
      if IsNaNValue(ar) orelse IsNaNValue(ai) then
        ValueSetScalar(outV, MakeNaN())
      else
        ValueSetScalarMaybeExact(outV, CalcHypot(ar, ai))
      end if
    case FUNC_SIGN
      if Parser_SupportComplexNumbers = FALSE then return FALSE
      ' A real operand keeps the real sign (exact int; sign(nan) is nan, sign(+-inf) is +-1).
      if ScalarHasNonzeroImaginaryPart(scalarV) = FALSE then return FALSE
      dim mag as SmFloat = CalcHypot(ar, ai)
      dim isMagZero as Boolean = (mag = 0.0)
      if isMagZero orElse IsNaNValue(mag) orElse IsNaNValue(ar) orElse IsNaNValue(ai) then
        ValueSetScalarComplexFromFloats(outV, 0.0, 0.0)
      else
        ValueSetScalarComplexFromFloats(outV, ar / mag, ai / mag)
      end if
    case FUNC_FACT
      if Parser_SupportComplexNumbers = FALSE andalso ScalarHasNonzeroImaginaryPart(scalarV) then return FALSE
      if ai = 0.0 andalso ScalarHasNonzeroImaginaryPart(scalarV) = FALSE then
        dim nFact as SmInt
        if TryGetExactSignedIntNoSmUIntWrapScalar(scalarV, nFact) then
          if nFact < 0 then return FALSE
          if TryApplyFactorialScalarInt(nFact, outV) then return TRUE
        end if
      end if
      if Parser_SupportComplexNumbers = FALSE then return FALSE
      dim gr as SmFloat
      dim gi as SmFloat
      if ScalarComplexGamma(ar + 1.0, ai, gr, gi) = FALSE then return FALSE
      ValueSetScalarComplexFromFloats(outV, gr, gi)
    case else
      return FALSE
  end select
  return TRUE
end function

private sub ScalarComplexPowPrincipal(byval ar as SmFloat, byval ai as SmFloat, byval br as SmFloat, byval bi as SmFloat, byref outR as SmFloat, byref outI as SmFloat)
  if IsNaNValue(ar) orelse IsNaNValue(ai) orelse IsNaNValue(br) orelse IsNaNValue(bi) then
    outR = MakeNaN()
    outI = MakeNaN()
    exit sub
  end if
  dim mag as SmFloat = CalcHypot(ar, ai)
  if mag = 0.0 then
    if br = 0.0 andalso bi = 0.0 then
      outR = 1.0
      outI = 0.0
    elseif br > 0.0 then
      outR = 0.0
      outI = 0.0
    elseif br = 0.0 andalso bi <> 0.0 then
      outR = 0.0
      outI = 0.0
    else
      outR = MakeNaN()
      outI = MakeNaN()
    end if
    exit sub
  end if
  const epsPow as SmFloat = SM_TOL_LOST1
  if abs(bi) < epsPow then
    dim nRootFrac as SmInt
    if FractionalPowerResolveRootDegree(br, nRootFrac) then
      ScalarComplexCartesianPrincipalNthRoot(ar, ai, 1.0 / SmCFloat(nRootFrac), outR, outI)
      exit sub
    end if
    '' Range-check the float before converting: SmCInt(Fix(huge)) wraps to SM_INT_MIN, and abs(SM_INT_MIN) <= 256.
    if abs(br) < 257.0 andalso abs(br - Fix(br)) < SM_TOL_LOST3 then
      dim n as SmInt = SmCInt(Fix(br))
      if abs(n) <= 256 then
        if n >= 0 then
          ScalarComplexPowIntegerNonneg ar, ai, n, outR, outI
        else
          dim pr as SmFloat, pi as SmFloat
          ScalarComplexPowIntegerNonneg ar, ai, -n, pr, pi
          dim den as SmFloat = pr * pr + pi * pi
          if den = 0.0 then
            outR = MakeNaN()
            outI = MakeNaN()
          else
            outR = pr / den
            outI = (-pi) / den
          end if
        end if
        if IsNaNValue(outR) = FALSE andalso IsNaNValue(outI) = FALSE then
        end if
        exit sub
      end if
    end if
  end if
  dim loR as SmFloat = log(mag)
  dim loI as SmFloat = CalcAtan2(ai, ar)
  dim powRe as SmFloat = br * loR - bi * loI
  dim powIm as SmFloat = br * loI + bi * loR
  if IsTrigRadiansInRange(powIm) = FALSE then
    outR = MakeNaN()
    outI = MakeNaN()
    exit sub
  end if
  dim er as SmFloat = exp(powRe) * CalcCos(powIm)
  dim ei as SmFloat = exp(powRe) * CalcSin(powIm)
  outR = er
  outI = ei
end sub

private sub ApplyComplexCaretPrincipalEval(byref leftS as ScalarValue, byref rightS as ScalarValue, byref outV as EvalValue)
  if TryApplyScalarPowSpecialPaths(leftS, rightS, outV) then exit sub
  dim ar as SmFloat
  dim ai as SmFloat
  dim br as SmFloat
  dim bi as SmFloat
  ScalarLoadCartesian(leftS, ar, ai)
  ScalarLoadCartesian(rightS, br, bi)
  dim powR as SmFloat
  dim powI as SmFloat
  ScalarComplexPowPrincipal(ar, ai, br, bi, powR, powI)
  if TryRefinePowPrincipalToExactScalarResult(leftS, rightS, powR, powI, outV) then exit sub
  ValueSetScalarComplexFromFloats(outV, powR, powI)
end sub

private function ComplexNeedsPrincipalNegRealPow(byval ar as SmFloat, byval ai as SmFloat, byval br as SmFloat, byval bi as SmFloat) as Boolean
  if ai <> 0.0 orelse bi <> 0.0 then return FALSE
  if ar >= 0.0 then return FALSE
  if IsNonFiniteValue(ar) orelse IsNonFiniteValue(br) then return FALSE
  if abs(br - Fix(br)) < SM_TOL_LOST3 then return FALSE
  return TRUE
end function

private sub ScalarComplexCartesianBinary(byval ar as SmFloat, byval ai as SmFloat, byval br as SmFloat, byval bi as SmFloat, byval op as UByte, byref outR as SmFloat, byref outI as SmFloat)
  select case op
  case CHAR_PLUS
    outR = ar + br
    outI = ai + bi
  case CHAR_MINUS
    outR = ar - br
    outI = ai - bi
  case CHAR_ASTERISK
    ScalarComplexCartesianMul(ar, ai, br, bi, outR, outI)
  case CHAR_DIVIDE
    ScalarComplexDivide(ar, ai, br, bi, outR, outI)
  end select
end sub

private function ValueApplyBinaryScalarsComplex(byref leftS as ScalarValue, byref rightS as ScalarValue, byval op as UByte, byref outV as EvalValue) as Boolean
  if Parser_SupportComplexNumbers = FALSE then return FALSE
  select case op
    case CHAR_PLUS, CHAR_MINUS, CHAR_ASTERISK, CHAR_DIVIDE, CHAR_CARET
    case else
      return FALSE
  end select

  dim ar as SmFloat, ai as SmFloat, br as SmFloat, bi as SmFloat
  ScalarLoadCartesian(leftS, ar, ai)
  ScalarLoadCartesian(rightS, br, bi)

  if op = CHAR_CARET then
    ApplyComplexCaretPrincipalEval(leftS, rightS, outV)
    return TRUE
  end if

  if op = CHAR_PLUS orelse op = CHAR_MINUS orelse op = CHAR_ASTERISK orelse op = CHAR_DIVIDE then
    if TryApplyExactComplexCartesianBinary(leftS, rightS, op, outV) then return TRUE
  end if

  if op = CHAR_PLUS then
    if ScalarHasNonzeroImaginaryPart(leftS) = FALSE andalso ScalarHasNonzeroImaginaryPart(rightS) = FALSE then
      dim lr as SmInt, rr as SmInt, ssum as SmInt
      if TryGetExactSmIntScalar(leftS, lr) andalso TryGetExactSmIntScalar(rightS, rr) then
        if TryAddSmInt(lr, rr, ssum) then
          ValueSetSmInt(outV, ssum)
          return TRUE
        end if
      end if
    end if
  end if

  dim floatR as SmFloat
  dim floatI as SmFloat
  ScalarComplexCartesianBinary(ar, ai, br, bi, op, floatR, floatI)
  outV.scalarValue.flags and= not CUInt(SVF_RENDER_RATIONAL or SVF_IMAG_RENDER_RATIONAL or SVF_RENDER_INT_POWER)
  ValueSetScalarComplexFromFloats(outV, floatR, floatI)
  return TRUE
end function

'' Integer real & integer imaginary (exact or float-equal SmInt).
private function TryFormatComplexScalarByRenderBase(byref sv as ScalarValue, byval renderBase as Integer, byval asUnsigned as Boolean, byref outText as String) as Boolean
  if Parser_SupportComplexNumbers = FALSE then return FALSE
  if ScalarHasNonzeroImaginaryPart(sv) = FALSE then return FALSE
  if renderBase <> 16 andalso renderBase <> 8 andalso renderBase <> 2 andalso renderBase <> FB_RENDER_BASE_PLAIN_DEC then return FALSE

  dim svRe as ScalarValue
  svRe = sv
  ScalarClearImag(svRe)
  '' A negative real part renders as signed magnitude, not via a two's-complement SmUInt mirror.
  if ScalarExactSmIntValid(svRe) andalso svRe.exactInt < 0 then ScalarSetExactSmUIntValid(svRe, FALSE)

  dim imI as SmInt
  if ScalarImagExactSmIntValid(sv) then
    imI = sv.imagExactInt
  elseif ScalarImagExactSmUIntValid(sv) then
    if sv.imagExactUInt <= SM_INT_MAX_U then
      imI = SmCInt(sv.imagExactUInt)
    else
      return FALSE
    end if
  else
    dim ai as SmFloat = sv.imag
    if TryGetExactSmIntFromFloat(ai, imI) = FALSE then return FALSE
  end if

  dim reStr as String
  if TryFormatScalarByRenderBase(svRe, renderBase, asUnsigned, reStr) = FALSE then return FALSE

  dim absIm as SmInt
  dim negI as Boolean
  if imI >= 0 then
    absIm = imI
    negI = FALSE
  else
    if imI = SM_INT_MIN then return FALSE
    absIm = -imI
    negI = TRUE
  end if

  dim tail as String
  if absIm = 0 then '' Should not occur if ScalarHasNonzeroImaginaryPart
    tail = FB_STR_I
  elseif absIm = 1 then
    tail = FB_STR_I
  else
    dim evMag as EvalValue
    ValueSetSmInt(evMag, absIm)
    '' Imaginary coefficient stays signed magnitude; unsigned applies to the real part only.
    if TryFormatScalarByRenderBase(evMag.scalarValue, renderBase, FALSE, tail) = FALSE then return FALSE
    tail = tail & FB_STR_I
  end if

  dim ar as SmFloat = svRe.scalar
  if svRe.exactIntValid andalso svRe.exactInt = 0 then
    if negI then outText = "-" & tail else outText = tail
    return TRUE
  elseif svRe.exactIntValid = FALSE andalso ar = 0.0 then
    if negI then outText = "-" & tail else outText = tail
    return TRUE
  end if
  if negI then outText = reStr & "-" & tail else outText = reStr & "+" & tail
  return TRUE
end function

private function TryFormatComplexRationalScalar(byref sv as ScalarValue, byref outText as String) as Boolean
  if IsNaNValue(sv.scalar) orelse IsNaNValue(sv.imag) then return FALSE
  if (sv.flags and (SVF_RENDER_RATIONAL or SVF_IMAG_RENDER_RATIONAL)) = 0 _
     andalso ScalarImagExactSmIntValid(sv) = FALSE then
    return FALSE
  end if
  dim rePart as String = ""
  if (sv.flags and SVF_RENDER_RATIONAL) <> 0 then
    rePart = FormatRationalParts(sv.exactInt, sv.exactUInt)
  elseif sv.exactIntValid then
    if sv.exactInt <> 0 then rePart = ltrim(str(sv.exactInt))
  elseif sv.scalar <> 0.0 then
    return FALSE
  end if
  dim imTail as String = ""
  if (sv.flags and SVF_IMAG_RENDER_RATIONAL) <> 0 then
    dim rp as String = FormatRationalParts(sv.imagExactInt, sv.imagExactUInt)
    if sv.imagExactUInt > 1 then
      imTail = rp & "*i"
    elseif sv.imagExactInt = 1 then
      imTail = FB_STR_I
    elseif sv.imagExactInt = -1 then
      imTail = "-" & FB_STR_I
    else
      imTail = rp & FB_STR_I
    end if
  elseif ScalarImagExactSmIntValid(sv) then
    dim ni as SmInt = sv.imagExactInt
    if ni = 1 then
      imTail = FB_STR_I
    elseif ni = -1 then
      imTail = "-" & FB_STR_I
    elseif ni <> 0 then
      imTail = ltrim(str(ni)) & FB_STR_I
    end if
  elseif ScalarHasNonzeroImaginaryPart(sv) then
    return FALSE
  end if
  if imTail = "" then
    if rePart = "" then rePart = "0"
    outText = rePart
    return TRUE
  end if
  if rePart = "" orelse rePart = "0" then
    outText = imTail
    return TRUE
  end if
  if left(imTail, 1) = "-" then
    outText = rePart & imTail
  else
    outText = rePart & "+" & imTail
  end if
  return TRUE
end function

private function FormatComplexImagCoeffTail(byval ai as SmFloat, byref negUnit as Boolean) as String
  negUnit = FALSE
  if IsNaNValue(ai) then return "nan*" & FB_STR_I
  if IsInfValue(ai) then
    if ai < 0.0 then return "-" & FB_STR_INF & "*" & FB_STR_I
    return FB_STR_INF & "*" & FB_STR_I
  end if
  dim coeffAbs as SmFloat = abs(ai)
  if coeffAbs = 1.0 then
    if ai < 0.0 then negUnit = TRUE
    return FB_STR_I
  end if
  if ai < 0.0 then return "-" & FormatInexactFloatText(coeffAbs) & FB_STR_I
  return FormatInexactFloatText(coeffAbs) & FB_STR_I
end function

private function FormatComplexImagCoeffTailFromScalar(byref sv as ScalarValue, byref negUnit as Boolean) as String
  negUnit = FALSE
  if ScalarImagExactSmIntValid(sv) then
    dim ni as SmInt = sv.imagExactInt
    if ni = 1 then
      return FB_STR_I
    elseif ni = -1 then
      negUnit = TRUE
      return FB_STR_I
    elseif ni <> 0 then
      return ltrim(str(ni)) & FB_STR_I
    end if
  elseif ScalarImagExactSmUIntValid(sv) andalso sv.imagExactUInt <= SM_INT_MAX_U then
    dim ui as SmInt = SmCInt(sv.imagExactUInt)
    if ui = 1 then return FB_STR_I
    if ui = -1 then negUnit = TRUE: return FB_STR_I
    return ltrim(str(ui)) & FB_STR_I
  end if
  dim ar as SmFloat
  dim ai as SmFloat
  ScalarLoadCartesian(sv, ar, ai)
  return FormatComplexImagCoeffTail(ai, negUnit)
end function

private function TryFormatComplexScalarForRender(byref sv as ScalarValue, byval renderBase as Integer, byval renderUnsigned as Boolean, byref outText as String) as Boolean
  if Parser_SupportComplexNumbers = FALSE orelse ScalarHasNonzeroImaginaryPart(sv) = FALSE then return FALSE
  if renderBase = 0 orelse renderBase = 10 then
    if TryFormatComplexRationalScalar(sv, outText) then return TRUE
    outText = FormatComplexScalarValue(sv)
    return TRUE
  end if
  return TryFormatComplexScalarByRenderBase(sv, renderBase, renderUnsigned, outText)
end function

private function AssembleComplexDecimalText(byref rePart as String, byref imagTail as String, byval negUnitImag as Boolean, byval reZero as Boolean) as String
  if reZero then
    if negUnitImag then return "-" & imagTail
    return imagTail
  end if
  if negUnitImag then return rePart & "-" & imagTail
  if left(imagTail, 1) = "-" then return rePart & imagTail
  return rePart & "+" & imagTail
end function

private function FormatComplexScalarValue(byref sv as ScalarValue) as String
  dim ratCx as String
  if TryFormatComplexRationalScalar(sv, ratCx) then return ratCx
  dim ar as SmFloat, ai as SmFloat
  ScalarLoadCartesian(sv, ar, ai)
  if IsNaNValue(ar) orelse IsNaNValue(ai) then return "nan"
  dim rePart as String = FormatScalarRealPartPlain(sv)

  dim negUnit as Boolean
  dim tail as String = FormatComplexImagCoeffTailFromScalar(sv, negUnit)

  dim reZero as Boolean = FALSE
  if sv.exactIntValid andalso sv.exactInt = 0 then
    reZero = TRUE
  elseif sv.exactIntValid = FALSE andalso ar = 0.0 then
    reZero = TRUE
  end if

  return AssembleComplexDecimalText(rePart, tail, negUnit, reZero)
end function

private function TryFoldExactComplexCartesian(args() as EvalValue, byval op as UByte, byref outV as EvalValue) as Boolean
  dim argIdx as Integer = lbound(args)
  dim elemIdx as Integer = -1
  dim sv as ScalarValue
  dim gotAny as Boolean = FALSE
  dim accV as EvalValue
  while ArgScalarValueWalkNext(args(), argIdx, elemIdx, sv)
    dim itemV as EvalValue
    EvalScalarFromScalarValue(sv, itemV)
    if gotAny = FALSE then
      accV = itemV
      gotAny = TRUE
    else
      if TryApplyExactComplexCartesianBinary(accV.scalarValue, itemV.scalarValue, op, outV) = FALSE then return FALSE
      accV = outV
    end if
  wend
  if gotAny = FALSE then return FALSE
  outV = accV
  return TRUE
end function

private function TryAvgExactComplexFromSum(byref sumV as EvalValue, byval itemCount as SmInt, byref outV as EvalValue) as Boolean
  if itemCount <= 0 then return FALSE
  dim lRe as ExactCartesianComponent
  dim lIm as ExactCartesianComponent
  dim oRe as ExactCartesianComponent
  dim oIm as ExactCartesianComponent
  if TryExtractExactRealComponent(sumV.scalarValue, lRe) = FALSE then return FALSE
  if TryExtractExactImagComponent(sumV.scalarValue, lIm) = FALSE then return FALSE
  dim reI as SmInt, imI as SmInt, qRe as SmInt, qIm as SmInt
  if TryExactCartesianComponentToSmInt(lRe, reI) = FALSE then return FALSE
  if TryExactCartesianComponentToSmInt(lIm, imI) = FALSE then return FALSE
  if TryQuotExactSmInt(reI, itemCount, qRe) = FALSE then return FALSE
  if TryQuotExactSmInt(imI, itemCount, qIm) = FALSE then return FALSE
  ExactCartesianComponentAssignFromSmInt(oRe, qRe)
  ExactCartesianComponentAssignFromSmInt(oIm, qIm)
  ValueSetScalarComplexFromExactCartesian(outV, oRe, oIm)
  return TRUE
end function

#endif
