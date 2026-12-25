#include "MathParser.hpp"
#include "MathParserInternal.hpp"

#if SMARTMATH_COMPLEX_NUMBERS

#include <algorithm>
#include <cmath>
#include <limits>
#include <string>
#include <vector>

using smartmath_internal::tryExtractExactSmIntFromFloatForPromote;
using smartmath_internal::makeArrayFromScalars;
using smartmath_internal::makeScalar;
using smartmath_internal::makeScalarInt;
using smartmath_internal::makeScalarMaybeExact;
using smartmath_internal::scalarClearImaginary;
using smartmath_internal::tryApplyScalarPowSpecialPaths;
using smartmath_internal::calcRoundingFn;
using smartmath_internal::nearlyInt;
using smartmath_internal::scalarHasExactIntegerPayload;
using smartmath_internal::tryMulExactSmIntSquare;
using smartmath_internal::tryGetExactSignedIntNoSmUIntWrapScalarStrict;
using smartmath_internal::tryGetExactNonNegativeSmUIntFromScalar;
using smartmath_internal::tryQuotExactSmInt;
using smartmath_internal::tryRestoreExactUnsignedNthRoot;
using smartmath_internal::tryRestoreExactUnsignedIntPow;
using smartmath_internal::applyAbsScalarValue;
using smartmath_internal::exactCartesianComponentClear;
using smartmath_internal::exactCartesianComponentAssignFromSignedInt;
using smartmath_internal::exactCartesianComponentAssignFromSmUInt;
using smartmath_internal::tryExtractExactRealComponent;
using smartmath_internal::setScalarFromExactCartesianComponent;

using smartmath_internal::tryGetExactImagSmIntStrict;
using smartmath_internal::tryExactCartesianComponentToSmInt;
using smartmath_internal::tryExtractExactCartesianComponent;
using smartmath_internal::tryNegateExactCartesianComponent;
using smartmath_internal::setPureImaginaryFromMagnitudeScalar;
using smartmath_internal::makeScalarComplexFromFloats;
using smartmath_internal::tryRefinePowPrincipalToExactScalarResult;
using smartmath_internal::tryVerifyComplexCartesianSquareExact;
using smartmath_internal::tryRefineSqrtPrincipalToExactComplex;
using smartmath_internal::applySqrtComplexPrincipalUnary;
using smartmath_internal::complexNeedsPrincipalNegRealPow;
using smartmath_internal::setScalarComplexFromEvalRealImagParts;
using smartmath_internal::tryApplyExactComplexCartesianBinary;
using smartmath_internal::tryFoldExactComplexCartesian;
using smartmath_internal::tryAvgExactComplexFromSum;
using smartmath_internal::complexUnaryTrigCartesian;
using smartmath_internal::scalarSplitCartesianParts;
using smartmath_internal::calcRoundingFnCartesian;
using smartmath_internal::complexCartesianBinary;
using smartmath_internal::tryExtractExactImagComponent;
using smartmath_internal::tryApplyExactCartesianBinaryOp;
using smartmath_internal::scalarApplyExactImagFromCartesianComponent;
using smartmath_internal::setScalarComplexFromExactCartesian;
using smartmath_internal::tryNegateExactComplexScalar;

using smartmath::SmFloat;
using smartmath::SmInt;
using smartmath::SmUInt;
using smartmath::kAcoshLogMin;
using smartmath::kIntMax;
using smartmath::kIntMin;
using smartmath::kIntMinMag;
using smartmath::kLargeMagnitudeMin;
using smartmath::kMaxFactorialArg;
using smartmath::kTolLost0;
using smartmath::kTolLost1;
using smartmath::kTolLost3;
using smartmath::factorialInt;
using smartmath::tryRoundFloatToSmInt;
using smartmath_internal::kPi;
using smartmath_internal::kSqrtTwoPi;
using smartmath_internal::kInvLn10;
using smartmath_internal::isTrigRadiansInRange;
using smartmath_internal::calcSin;
using smartmath_internal::calcCos;
using smartmath_internal::calcAtan2Basic;
using smartmath_internal::calcHypotBasic;
using smartmath_internal::fractionalPowerResolveRootDegree;
using smartmath_internal::factorialScalarFloatFromInt;
using smartmath_internal::scalarLoadCartesian;

namespace smartmath_internal {

void complexCartesianPrincipalNthRoot(SmFloat ar, SmFloat ai, SmFloat invN, SmFloat& outR, SmFloat& outI) {
  const SmFloat nanv = std::numeric_limits<SmFloat>::quiet_NaN();
  if (!std::isfinite(ar) || !std::isfinite(ai)) {
    outR = nanv;
    outI = nanv;
    return;
  }
  const SmFloat mag = std::hypot(ar, ai);
  if (mag == 0.0) {
    outR = 0.0;
    outI = 0.0;
    return;
  }
  const SmFloat angN = calcAtan2Basic(ai, ar) * invN;
  SmFloat rmN = 0.0;
  if (std::fabs(invN - 0.5) < kTolLost3) {
    rmN = std::sqrt(mag);
  } else {
    rmN = std::exp(std::log(mag) * invN);
  }
  outR = rmN * calcCos(angN);
  outI = rmN * calcSin(angN);
}

void scalarPrincipalLnCartesian(SmFloat ar, SmFloat ai, SmFloat& outRe, SmFloat& outIm) {
  const SmFloat nanv = std::numeric_limits<SmFloat>::quiet_NaN();
  if (!std::isfinite(ar) || !std::isfinite(ai)) {
    outRe = nanv;
    outIm = nanv;
    return;
  }
  const SmFloat mag = std::hypot(ar, ai);
  if (mag == 0.0) {
    outRe = -std::numeric_limits<SmFloat>::infinity();
    outIm = 0.0;
    return;
  }
  constexpr SmFloat kAxisEps = kTolLost0;
  if (std::fabs(ai) <= kAxisEps * std::fmax(1.0, std::fabs(ar)) && ar < 0.0) {
    outRe = std::log(-ar);
    outIm = kPi;
    return;
  }
  outRe = std::log(mag);
  outIm = calcAtan2Basic(ai, ar);
}

void complexPowPrincipal(SmFloat ar, SmFloat ai, SmFloat br, SmFloat bi, SmFloat& outRe, SmFloat& outIm) {
  const SmFloat nanv = std::numeric_limits<SmFloat>::quiet_NaN();
  if (!std::isfinite(ar) || !std::isfinite(ai) || !std::isfinite(br) || !std::isfinite(bi)) {
    outRe = nanv;
    outIm = nanv;
    return;
  }
  const SmFloat mag = std::hypot(ar, ai);
  if (mag == 0.0) {
    if (br == 0.0 && bi == 0.0) {
      outRe = 1.0;
      outIm = 0.0;
    } else if (br > 0.0) {
      outRe = 0.0;
      outIm = 0.0;
    } else if (br == 0.0 && bi != 0.0) {
      outRe = 0.0;
      outIm = 0.0;
    } else {
      outRe = nanv;
      outIm = nanv;
    }
    return;
  }
  constexpr SmFloat kEps = kTolLost1;
  if (std::fabs(bi) < kEps) {
    SmInt nRootFrac = 0;
    if (fractionalPowerResolveRootDegree(br, nRootFrac)) {
      complexCartesianPrincipalNthRoot(ar, ai, 1.0 / static_cast<SmFloat>(nRootFrac), outRe, outIm);
      return;
    }
    // Range-check the float before converting: casting a huge double to SmInt is undefined behavior.
    if (std::fabs(br) < static_cast<SmFloat>(257) && std::fabs(br - std::trunc(br)) < kTolLost3) {
      const SmInt n = static_cast<SmInt>(std::trunc(br));
      if (n >= -256 && n <= 256) {
        if (n >= 0) {
          SmFloat cr = 1.0;
          SmFloat ci = 0.0;
          for (SmInt k = 0; k < n; ++k) {
            const SmFloat nr = cr * ar - ci * ai;
            const SmFloat ni = cr * ai + ci * ar;
            cr = nr;
            ci = ni;
          }
          outRe = cr;
          outIm = ci;
        } else {
          SmFloat pr = 0.0;
          SmFloat pi = 0.0;
          SmFloat cr = 1.0;
          SmFloat ci = 0.0;
          for (SmInt k = 0; k < -n; ++k) {
            const SmFloat nr = cr * ar - ci * ai;
            const SmFloat ni = cr * ai + ci * ar;
            cr = nr;
            ci = ni;
          }
          pr = cr;
          pi = ci;
          const SmFloat den = pr * pr + pi * pi;
          if (den == 0.0) {
            outRe = nanv;
            outIm = nanv;
          } else {
            outRe = pr / den;
            outIm = (-pi) / den;
          }
        }
        return;
      }
    }
  }
  const SmFloat loR = std::log(mag);
  const SmFloat loI = calcAtan2Basic(ai, ar);
  const SmFloat powRe = br * loR - bi * loI;
  const SmFloat powIm = br * loI + bi * loR;
  if (!isTrigRadiansInRange(powIm)) {
    outRe = std::numeric_limits<SmFloat>::quiet_NaN();
    outIm = std::numeric_limits<SmFloat>::quiet_NaN();
    return;
  }
  outRe = std::exp(powRe) * calcCos(powIm);
  outIm = std::exp(powRe) * calcSin(powIm);
}

void complexDivide(SmFloat numR, SmFloat numI, SmFloat denR, SmFloat denI, SmFloat& outR, SmFloat& outI) {
  // Smith divide: scale by the larger denominator part so a finite quotient stays finite.
  if (denR == 0.0 && denI == 0.0) {
    outR = std::numeric_limits<SmFloat>::quiet_NaN();
    outI = std::numeric_limits<SmFloat>::quiet_NaN();
  } else if (std::fabs(denR) >= std::fabs(denI)) {
    const SmFloat r = denI / denR;
    const SmFloat d = denR + denI * r;
    outR = (numR + numI * r) / d;
    outI = (numI - numR * r) / d;
  } else {
    const SmFloat r = denR / denI;
    const SmFloat d = denR * r + denI;
    outR = (numR * r + numI) / d;
    outI = (numI * r - numR) / d;
  }
}

void complexMultiply(SmFloat ar, SmFloat ai, SmFloat br, SmFloat bi, SmFloat& outR, SmFloat& outI) {
  if (ai == 0.0 && br == 0.0) {
    outR = 0.0;
  } else if (bi == 0.0) {
    outR = ar * br;
    if (ar == 0.0 && std::isnan(outR)) {
      outR = 0.0;
    }
  } else if (ai == 0.0) {
    outR = ar * br;
  } else if (br == 0.0) {
    outR = -ai * bi;
  } else {
    outR = ar * br - ai * bi;
  }
  if (ai == 0.0) {
    outI = ar * bi;
  } else if (bi == 0.0) {
    outI = ai * br;
  } else {
    outI = ar * bi + ai * br;
  }
}

bool complexExpCartesian(SmFloat ar, SmFloat ai, SmFloat& outR, SmFloat& outI) {
  if (!isTrigRadiansInRange(ai)) {
    return false;
  }
  const SmFloat ea = std::exp(ar);
  outR = ea * calcCos(ai);
  outI = ea * calcSin(ai);
  return true;
}

void complexPrincipalSqrt(SmFloat ar, SmFloat ai, SmFloat& outR, SmFloat& outI) {
  complexCartesianPrincipalNthRoot(ar, ai, 0.5, outR, outI);
}

void complexGamma(SmFloat zr, SmFloat zi, SmFloat& outR, SmFloat& outI) {
  const SmFloat nanv = std::numeric_limits<SmFloat>::quiet_NaN();
  if (!std::isfinite(zr) || !std::isfinite(zi)) {
    outR = nanv;
    outI = nanv;
    return;
  }
  if (zr < 0.5) {
    // The Lanczos sum below loses accuracy left of Re(z) = 0.5 (fact(-10+i) was off by 2e-3):
    // Gamma(z) = pi / (sin(pi z) Gamma(1 - z)), with sin(pi z) = sin(pi x) cosh(pi y) + i cos(pi x) sinh(pi y).
    const SmFloat sinPiR = calcSin(kPi * zr) * std::cosh(kPi * zi);
    const SmFloat sinPiI = calcCos(kPi * zr) * std::sinh(kPi * zi);
    SmFloat gR = 0.0;
    SmFloat gI = 0.0;
    complexGamma(1.0 - zr, -zi, gR, gI);
    SmFloat denR = 0.0;
    SmFloat denI = 0.0;
    complexMultiply(sinPiR, sinPiI, gR, gI, denR, denI);
    complexDivide(kPi, 0.0, denR, denI, outR, outI);
    return;
  }
  // SM_FIXED_WIDTH_BEGIN: Lanczos (g = 7, n = 9) coefficients carry about 15 digits; they set the accuracy of Gamma.
  static constexpr SmFloat kLanczosC[] = {
      0.99999999999980993,
      676.5203681218851,
      -1259.1392167224028,
      771.32342877765313,
      -176.61502916214059,
      12.507343278686905,
      -0.13857109526572012,
      9.9843695780195716e-6,
      1.5056327351493116e-7};
  // SM_FIXED_WIDTH_END
  constexpr SmFloat kG = 7.0;
  const SmFloat zmr = zr - 1.0;
  const SmFloat zmi = zi;
  SmFloat xRe = kLanczosC[0];
  SmFloat xIm = 0.0;
  for (int i = 1; i <= 8; ++i) {
    SmFloat quotR = 0.0;
    SmFloat quotI = 0.0;
    complexDivide(kLanczosC[i], 0.0, zmr + static_cast<SmFloat>(i), zmi, quotR, quotI);
    xRe += quotR;
    xIm += quotI;
  }
  const SmFloat tRe = zmr + kG + 0.5;
  const SmFloat tIm = zmi;
  SmFloat lnRe = 0.0;
  SmFloat lnIm = 0.0;
  scalarPrincipalLnCartesian(tRe, tIm, lnRe, lnIm);
  const SmFloat pwRe = zmr + 0.5;
  const SmFloat pwIm = zmi;
  SmFloat lnPowRe = 0.0;
  SmFloat lnPowIm = 0.0;
  complexMultiply(pwRe, pwIm, lnRe, lnIm, lnPowRe, lnPowIm);
  SmFloat powRe = 0.0;
  SmFloat powIm = 0.0;
  if (!complexExpCartesian(lnPowRe, lnPowIm, powRe, powIm)) {
    outR = nanv;
    outI = nanv;
    return;
  }
  SmFloat expNegPrR = 0.0;
  SmFloat expNegPrI = 0.0;
  if (!complexExpCartesian(-tRe, -tIm, expNegPrR, expNegPrI)) {
    outR = nanv;
    outI = nanv;
    return;
  }
  SmFloat prodRe = 0.0;
  SmFloat prodIm = 0.0;
  complexMultiply(kSqrtTwoPi * powRe, kSqrtTwoPi * powIm, expNegPrR, expNegPrI, prodRe, prodIm);
  complexMultiply(prodRe, prodIm, xRe, xIm, outR, outI);
}

void lnOfTwice(SmFloat ar, SmFloat ai, SmFloat& outR, SmFloat& outI) {
  scalarPrincipalLnCartesian(ar, ai, outR, outI);
  outR += std::log(2.0);
}

bool magnitudeAtLeast(SmFloat ar, SmFloat ai, SmFloat limit) {
  return std::fabs(ar) >= limit || std::fabs(ai) >= limit;
}

bool complexUnaryTrigCartesian(BuiltinFunctionId id, SmFloat ar, SmFloat ai, SmFloat& outR, SmFloat& outI) {
  const SmFloat nanv = std::numeric_limits<SmFloat>::quiet_NaN();
  if (id == BuiltinFunctionId::Sin || id == BuiltinFunctionId::Cos || id == BuiltinFunctionId::Tan ||
      id == BuiltinFunctionId::Sinh || id == BuiltinFunctionId::Cosh || id == BuiltinFunctionId::Tanh) {
    if (!isTrigRadiansInRange(ar) || !isTrigRadiansInRange(ai)) {
      return false;
    }
  } else if (!std::isfinite(ar) || !std::isfinite(ai)) {
    outR = nanv;
    outI = nanv;
    return true;
  }
  switch (id) {
    case BuiltinFunctionId::Sin:
    case BuiltinFunctionId::Cos:
    case BuiltinFunctionId::Tan: {
      const SmFloat sinAr = calcSin(ar);
      const SmFloat cosAr = calcCos(ar);
      const SmFloat sinhAi = std::sinh(ai);
      const SmFloat coshAi = std::cosh(ai);
      if (id == BuiltinFunctionId::Sin) {
        outR = sinAr * coshAi;
        outI = cosAr * sinhAi;
      } else if (id == BuiltinFunctionId::Cos) {
        outR = cosAr * coshAi;
        outI = -sinAr * sinhAi;
      } else {
        complexDivide(sinAr * coshAi, cosAr * sinhAi, cosAr * coshAi, -sinAr * sinhAi, outR, outI);
      }
      break;
    }
    case BuiltinFunctionId::Sinh:
    case BuiltinFunctionId::Cosh:
    case BuiltinFunctionId::Tanh: {
      const SmFloat sinhAr = std::sinh(ar);
      const SmFloat coshAr = std::cosh(ar);
      const SmFloat sinAi = calcSin(ai);
      const SmFloat cosAi = calcCos(ai);
      if (id == BuiltinFunctionId::Sinh) {
        outR = sinhAr * cosAi;
        outI = coshAr * sinAi;
      } else if (id == BuiltinFunctionId::Cosh) {
        outR = coshAr * cosAi;
        outI = sinhAr * sinAi;
      } else {
        complexDivide(sinhAr * cosAi, coshAr * sinAi, coshAr * cosAi, sinhAr * sinAi, outR, outI);
      }
      break;
    }
    case BuiltinFunctionId::Asinh: {
      const SmFloat z2r = ar * ar - ai * ai;
      const SmFloat z2i = 2.0 * ar * ai;
      SmFloat sqrR = 0.0;
      SmFloat sqrI = 0.0;
      complexPrincipalSqrt(z2r + 1.0, z2i, sqrR, sqrI);
      scalarPrincipalLnCartesian(ar + sqrR, ai + sqrI, outR, outI);
      break;
    }
    case BuiltinFunctionId::Acosh: {
      if (ai == 0.0 && std::isfinite(ar)) {
        if (ar <= -1.0) {
          outR = std::acosh(-ar);
          outI = kPi;
          break;
        }
        if (ar >= 1.0) {
          outR = std::acosh(ar);
          outI = 0.0;
          break;
        }
        // Real x in (-1, 1) is i*acos(x). The log formula has magnitude 1, and a hypot
        // that is 1 ulp low shows up as a real part of -2^-53.
        outR = 0.0;
        outI = std::acos(ar);
        break;
      }
      if (std::isfinite(ar) && std::isfinite(ai) && magnitudeAtLeast(ar, ai, kAcoshLogMin)) {
        lnOfTwice(ar, ai, outR, outI);
        break;
      }
      SmFloat s1r = 0.0;
      SmFloat s1i = 0.0;
      SmFloat s2r = 0.0;
      SmFloat s2i = 0.0;
      complexPrincipalSqrt(ar - 1.0, ai, s1r, s1i);
      complexPrincipalSqrt(ar + 1.0, ai, s2r, s2i);
      const SmFloat wr = s1r * s2r - s1i * s2i;
      const SmFloat wi = s1r * s2i + s1i * s2r;
      scalarPrincipalLnCartesian(ar + wr, ai + wi, outR, outI);
      break;
    }
    case BuiltinFunctionId::Atanh: {
      SmFloat quotR = 0.0;
      SmFloat quotI = 0.0;
      complexDivide(1.0 + ar, ai, 1.0 - ar, -ai, quotR, quotI);
      SmFloat lnR = 0.0;
      SmFloat lnI = 0.0;
      scalarPrincipalLnCartesian(quotR, quotI, lnR, lnI);
      outR = lnR * 0.5;
      outI = lnI * 0.5;
      break;
    }
    case BuiltinFunctionId::Asin: {
      if (ai == 0.0 && std::isfinite(ar) && std::fabs(ar) > 1.0) {
        const SmFloat ah = std::acosh(std::fabs(ar));
        const SmFloat sgn = (ar < 0.0) ? -1.0 : 1.0;
        outR = sgn * (kPi * 0.5);
        outI = -sgn * ah;
        break;
      }
      if (std::isfinite(ar) && std::isfinite(ai) && magnitudeAtLeast(ar, ai, kLargeMagnitudeMin)) {
        const bool neg = ar < 0.0;
        const SmFloat br = neg ? -ar : ar;
        const SmFloat bi = neg ? -ai : ai;
        SmFloat lr = 0.0;
        SmFloat li = 0.0;
        lnOfTwice(br, bi, lr, li);
        outR = kPi * 0.5 + li;
        outI = -lr;
        if (neg) {
          outR = -outR;
          outI = -outI;
        }
        break;
      }
      const SmFloat izR = -ai;
      const SmFloat izI = ar;
      const SmFloat z2r = ar * ar - ai * ai;
      const SmFloat z2i = 2.0 * ar * ai;
      SmFloat sqrR = 0.0;
      SmFloat sqrI = 0.0;
      complexPrincipalSqrt(1.0 - z2r, -z2i, sqrR, sqrI);
      SmFloat lnR = 0.0;
      SmFloat lnI = 0.0;
      scalarPrincipalLnCartesian(izR + sqrR, izI + sqrI, lnR, lnI);
      outR = lnI;
      outI = -lnR;
      break;
    }
    case BuiltinFunctionId::Acos: {
      SmFloat asR = 0.0;
      SmFloat asI = 0.0;
      if (!complexUnaryTrigCartesian(BuiltinFunctionId::Asin, ar, ai, asR, asI)) {
        return false;
      }
      outR = kPi / 2.0 - asR;
      outI = -asI;
      break;
    }
    case BuiltinFunctionId::Atan: {
      const SmFloat izR = -ai;
      const SmFloat izI = ar;
      SmFloat ln1mR = 0.0;
      SmFloat ln1mI = 0.0;
      SmFloat ln1pR = 0.0;
      SmFloat ln1pI = 0.0;
      scalarPrincipalLnCartesian(1.0 - izR, -izI, ln1mR, ln1mI);
      scalarPrincipalLnCartesian(1.0 + izR, izI, ln1pR, ln1pI);
      const SmFloat dR = ln1mR - ln1pR;
      const SmFloat dI = ln1mI - ln1pI;
      outR = -dI * 0.5;
      outI = dR * 0.5;
      break;
    }
    default:
      return false;
  }
  return true;
}

bool tryRefinePowPrincipalToExactScalarResult(
    const EvalValue::ScalarValue& leftS,
    const EvalValue::ScalarValue& rightS,
    SmFloat powR,
    SmFloat powI,
    EvalValue& outV) {
  constexpr SmFloat kEps = kTolLost3;
  SmFloat ar = 0.0;
  SmFloat ai = 0.0;
  SmFloat br = 0.0;
  SmFloat bi = 0.0;
  scalarLoadCartesian(leftS, ar, ai);
  scalarLoadCartesian(rightS, br, bi);
  if (std::fabs(ai) > kEps || std::fabs(bi) > kEps) {
    return false;
  }
  const SmFloat p = br;
  if (!std::isfinite(p) || !std::isfinite(powR) || !std::isfinite(powI)) {
    return false;
  }
  SmInt valueInt = 0;
  const bool hasSigned = tryGetExactSignedIntNoSmUIntWrapScalarStrict(leftS, valueInt);
  SmUInt inpU = 0;
  const bool hasUInt = tryGetExactNonNegativeSmUIntFromScalar(leftS, inpU);

  if (p > 0.0 && p < 1.0) {
    SmInt nRoot = 0;
    if (!fractionalPowerResolveRootDegree(p, nRoot)) {
      return false;
    }
    if (hasSigned && valueInt < 0) {
      if (std::fabs(powR) > kEps) {
        return false;
      }
      SmInt rootCand = 0;
      if (!tryRoundFloatToSmInt(powI, rootCand)) {
        return false;
      }
      SmInt verifyBase = valueInt;
      if (nRoot == 2 && valueInt != kIntMin) {
        verifyBase = -valueInt;
      }
      if (!tryPowVerifyRootExactValue(verifyBase, rootCand, nRoot)) {
        if (nRoot != 2 || !tryPowVerifyRootExactValue(valueInt, rootCand, nRoot)) {
          return false;
        }
      }
      setPureImaginaryFromMagnitudeScalar(outV, makeScalarInt(rootCand).scalarValue);
      return true;
    }
    if (hasSigned && valueInt >= 0) {
      if (std::fabs(powI) > kEps) {
        return false;
      }
      SmInt rootCand = 0;
      if (!tryRoundFloatToSmInt(powR, rootCand)) {
        return false;
      }
      if (!tryPowVerifyRootExactValue(valueInt, rootCand, nRoot)) {
        return false;
      }
      outV = makeScalarInt(rootCand);
      return true;
    }
    if (hasUInt) {
      if (std::fabs(powI) > kEps) {
        return false;
      }
      return tryRestoreExactUnsignedNthRoot(inpU, powR, nRoot, outV);
    }
    return false;
  }
  if (p >= 1.0) {
    SmInt nExp = 0;
    if (!tryGetSmallIntegerExponent(p, nExp)) {
      return false;
    }
    if (std::fabs(powI) > kEps) {
      return false;
    }
    if (hasSigned) {
      SmInt powResult = 0;
      if (!tryRoundFloatToSmInt(powR, powResult)) {
        return false;
      }
      SmInt recon = 0;
      if (!tryPowSmIntChecked(valueInt, nExp, recon) || recon != powResult) {
        return false;
      }
      outV = makeScalarInt(powResult);
      return true;
    }
    if (hasUInt) {
      return tryRestoreExactUnsignedIntPow(inpU, powR, nExp, outV);
    }
  }
  return false;
}

bool tryVerifyComplexCartesianSquareExact(
    SmInt rootR, SmInt rootI, SmInt expR, SmInt expI) {
  SmInt rr = 0;
  SmInt ii = 0;
  SmInt ri = 0;
  SmInt sqR = 0;
  SmInt sqI = 0;
  if (!tryMulExactSmIntSquare(rootR, rr) || !tryMulExactSmIntSquare(rootI, ii)) {
    return false;
  }
  if (!trySubSmIntChecked(rr, ii, sqR)) {
    return false;
  }
  if (!tryMulSmIntChecked(rootR, rootI, ri)) {
    return false;
  }
  if (!tryAddSmIntChecked(ri, ri, sqI)) {
    return false;
  }
  return sqR == expR && sqI == expI;
}

bool tryRefineSqrtPrincipalToExactComplex(
    const EvalValue::ScalarValue& inS,
    SmFloat sqrtR,
    SmFloat sqrtI,
    EvalValue& outV) {
  if (!std::isfinite(sqrtR) || !std::isfinite(sqrtI)) {
    return false;
  }
  ExactCartesianComponent reC{};
  ExactCartesianComponent imC{};
  if (!tryExtractExactRealComponent(inS, reC) || !tryExtractExactImagComponent(inS, imC)) {
    return false;
  }
  SmInt arI = 0;
  SmInt aiI = 0;
  if (!tryExactCartesianComponentToSmInt(reC, arI) || !tryExactCartesianComponentToSmInt(imC, aiI)) {
    return false;
  }
  SmInt rootRi = 0;
  SmInt rootIi = 0;
  if (!tryRoundFloatToSmInt(sqrtR, rootRi) || !tryRoundFloatToSmInt(sqrtI, rootIi)) {
    return false;
  }
  if (!tryVerifyComplexCartesianSquareExact(rootRi, rootIi, arI, aiI)) {
    return false;
  }
  outV = setScalarComplexFromEvalRealImagParts(makeScalarInt(rootRi), makeScalarInt(rootIi));
  return true;
}

EvalValue applySqrtComplexPrincipalUnary(const EvalValue::ScalarValue& inS) {
  SmFloat cr = 0.0;
  SmFloat ai = 0.0;
  scalarLoadCartesian(inS, cr, ai);
  if (!std::isfinite(cr) || !std::isfinite(ai)) {
    return makeScalarComplexFromFloats(
        std::numeric_limits<SmFloat>::quiet_NaN(), std::numeric_limits<SmFloat>::quiet_NaN());
  }
  const SmFloat mag = std::hypot(cr, ai);
  if (mag == 0.0) {
    return makeScalarComplexFromFloats(0.0, 0.0);
  }
  SmFloat sqrtR = 0.0;
  SmFloat sqrtI = 0.0;
  complexPrincipalSqrt(cr, ai, sqrtR, sqrtI);
  EvalValue out{};
  if (tryRefineSqrtPrincipalToExactComplex(inS, sqrtR, sqrtI, out)) {
    return out;
  }
  return makeScalarComplexFromFloats(sqrtR, sqrtI);
}

bool complexNeedsPrincipalNegRealPow(SmFloat ar, SmFloat ai, SmFloat br, SmFloat bi) {
  if (ai != 0.0 || bi != 0.0) {
    return false;
  }
  if (ar >= 0.0) {
    return false;
  }
  if (!std::isfinite(ar) || !std::isfinite(br)) {
    return false;
  }
  if (std::fabs(br - std::trunc(br)) < kTolLost3) {
    return false;
  }
  return true;
}

void complexCartesianBinary(SmFloat ar, SmFloat ai, SmFloat br, SmFloat bi, char op, SmFloat& outR,
                                          SmFloat& outI) {
  switch (op) {
    case '+':
      outR = ar + br;
      outI = ai + bi;
      break;
    case '-':
      outR = ar - br;
      outI = ai - bi;
      break;
    case '*': {
      complexMultiply(ar, ai, br, bi, outR, outI);
      break;
    }
    case '/':
      complexDivide(ar, ai, br, bi, outR, outI);
      break;
    default:
      outR = std::numeric_limits<SmFloat>::quiet_NaN();
      outI = std::numeric_limits<SmFloat>::quiet_NaN();
      break;
  }
}

bool tryExactCartesianComponentToSmInt(const ExactCartesianComponent& c, SmInt& outI) {
  if (c.hasInt) {
    outI = c.intV;
    return true;
  }
  if (c.hasUInt && c.uintV <= static_cast<SmUInt>(kIntMax)) {
    outI = static_cast<SmInt>(c.uintV);
    return true;
  }
  if (!c.hasInt && !c.hasUInt) {
    outI = 0;
    return true;
  }
  return false;
}

bool tryExtractExactCartesianComponent(bool isImag, const EvalValue::ScalarValue& sv,
                                                   ExactCartesianComponent& c) {
  if (!isImag) {
    return tryExtractExactRealComponent(sv, c);
  }
  if (sv.hasImagRenderRational()) {
    return false;
  }
  if (sv.hasImagExactSmInt()) {
    if (sv.imagExactInt == 0 && sv.imag != 0.0) {
      return false;
    }
    exactCartesianComponentAssignFromSignedInt(c, sv.imagExactInt);
    if (sv.imagExactInt < 0 && sv.hasImagExactSmUInt()) {
      c.hasUInt = true;
      c.uintV = sv.imagExactUInt;
    }
    return true;
  }
  if (sv.hasImagExactSmUInt()) {
    if (sv.imagExactUInt == 0u && sv.imag != 0.0) {
      return false;
    }
    exactCartesianComponentAssignFromSmUInt(c, sv.imagExactUInt);
    return true;
  }
  if (imagExactMetadataMatchesFloat(sv)) {
    if (sv.hasImagExactSmIntMetadata()) {
      exactCartesianComponentAssignFromSignedInt(c, sv.imagExactInt);
      if (sv.imagExactInt < 0 && sv.hasImagExactSmUIntMetadata()) {
        c.hasUInt = true;
        c.uintV = sv.imagExactUInt;
      }
      return true;
    }
    if (sv.hasImagExactSmUIntMetadata()) {
      exactCartesianComponentAssignFromSmUInt(c, sv.imagExactUInt);
      return true;
    }
  }
  if (!scalarHasNonzeroImaginaryPart(sv)) {
    exactCartesianComponentAssignFromSignedInt(c, 0);
    return true;
  }
  SmInt t = 0;
  if (tryExtractExactSmIntFromFloatForPromote(sv.imag, t)) {
    if (t == 0 && sv.imag != 0.0) {
      return false;
    }
    exactCartesianComponentAssignFromSignedInt(c, t);
    return true;
  }
  exactCartesianComponentClear(c);
  return false;
}

bool tryExtractExactImagComponent(const EvalValue::ScalarValue& sv, ExactCartesianComponent& c) {
  return tryExtractExactCartesianComponent(true, sv, c);
}

void scalarApplyExactImagFromCartesianComponent(EvalValue::ScalarValue& sv,
                                                          const ExactCartesianComponent& c) {
  sv.imag = 0.0;
  sv.imagExactInt = 0;
  sv.imagExactUInt = 0;
  sv.setImagExactSmIntValid(false);
  sv.setImagExactSmUIntValid(false);
  if (!c.hasInt && !c.hasUInt) {
    return;
  }
  if (c.hasInt) {
    sv.setImagExactSmIntValid(true);
    sv.imagExactInt = c.intV;
    sv.imag = static_cast<SmFloat>(c.intV);
    sv.setImagExactSmUIntValid(true);
    sv.imagExactUInt = c.hasUInt ? c.uintV : static_cast<SmUInt>(c.intV);
  } else {
    sv.setImagExactSmUIntValid(true);
    sv.imagExactUInt = c.uintV;
    sv.imag = static_cast<SmFloat>(c.uintV);
    if (c.uintV <= static_cast<SmUInt>(kIntMax)) {
      sv.setImagExactSmIntValid(true);
      sv.imagExactInt = static_cast<SmInt>(c.uintV);
    }
  }
}

void setScalarComplexFromExactCartesian(EvalValue& v, const ExactCartesianComponent& re,
                                                    const ExactCartesianComponent& im) {
  setScalarFromExactCartesianComponent(v, re);
  v.scalarValue.imag = 0.0;
  scalarApplyExactImagFromCartesianComponent(v.scalarValue, im);
  if (!scalarHasNonzeroImaginaryPart(v.scalarValue)) {
    scalarClearImaginary(v.scalarValue);
  }
}

bool tryApplyExactCartesianBinaryOp(bool isAdd, const ExactCartesianComponent& a,
                                                const ExactCartesianComponent& b,
                                                ExactCartesianComponent& out) {
  exactCartesianComponentClear(out);
  SmInt ai = 0;
  SmInt bi = 0;
  SmInt oi = 0;
  if (tryExactCartesianComponentToSmInt(a, ai) && tryExactCartesianComponentToSmInt(b, bi)) {
    if (isAdd) {
      if (!tryAddSmIntChecked(ai, bi, oi)) {
        return false;
      }
    } else if (!trySubSmIntChecked(ai, bi, oi)) {
      return false;
    }
    exactCartesianComponentAssignFromSignedInt(out, oi);
    return true;
  }
  if (isAdd && a.hasUInt && b.hasUInt) {
    SmUInt ou = 0;
    if (tryAddSmUIntChecked(a.uintV, b.uintV, ou)) {
      exactCartesianComponentAssignFromSmUInt(out, ou);
      return true;
    }
  }
  return false;
}

bool tryApplyExactComplexCartesianBinary(const EvalValue::ScalarValue& leftS,
                                                   const EvalValue::ScalarValue& rightS, char op,
                                                   EvalValue& outV) {
  if (leftS.hasRenderRational() || leftS.hasImagRenderRational() || rightS.hasRenderRational() ||
      rightS.hasImagRenderRational()) {
    return false;
  }
  ExactCartesianComponent lRe{};
  ExactCartesianComponent lIm{};
  ExactCartesianComponent rRe{};
  ExactCartesianComponent rIm{};
  ExactCartesianComponent oRe{};
  ExactCartesianComponent oIm{};
  if (!tryExtractExactCartesianComponent(false, leftS, lRe) ||
      !tryExtractExactCartesianComponent(true, leftS, lIm) ||
      !tryExtractExactCartesianComponent(false, rightS, rRe) ||
      !tryExtractExactCartesianComponent(true, rightS, rIm)) {
    return false;
  }
  if (op == '+') {
    if (!tryApplyExactCartesianBinaryOp(true, lRe, rRe, oRe) ||
        !tryApplyExactCartesianBinaryOp(true, lIm, rIm, oIm)) {
      return false;
    }
    setScalarComplexFromExactCartesian(outV, oRe, oIm);
    return true;
  }
  if (op == '-') {
    if (!tryApplyExactCartesianBinaryOp(false, lRe, rRe, oRe) ||
        !tryApplyExactCartesianBinaryOp(false, lIm, rIm, oIm)) {
      return false;
    }
    setScalarComplexFromExactCartesian(outV, oRe, oIm);
    return true;
  }
  if (op == '*') {
    SmInt lar = 0;
    SmInt lai = 0;
    SmInt lbr = 0;
    SmInt lbi = 0;
    SmInt p1 = 0;
    SmInt p2 = 0;
    SmInt p3 = 0;
    SmInt p4 = 0;
    SmInt oreI = 0;
    SmInt oimI = 0;
    if (!tryExactCartesianComponentToSmInt(lRe, lar) || !tryExactCartesianComponentToSmInt(lIm, lai) ||
        !tryExactCartesianComponentToSmInt(rRe, lbr) || !tryExactCartesianComponentToSmInt(rIm, lbi) ||
        !tryMulSmIntChecked(lar, lbr, p1) || !tryMulSmIntChecked(lai, lbi, p2) || !tryMulSmIntChecked(lar, lbi, p3) ||
        !tryMulSmIntChecked(lai, lbr, p4) || !trySubSmIntChecked(p1, p2, oreI) || !tryAddSmIntChecked(p3, p4, oimI)) {
      return false;
    }
    exactCartesianComponentAssignFromSignedInt(oRe, oreI);
    exactCartesianComponentAssignFromSignedInt(oIm, oimI);
    setScalarComplexFromExactCartesian(outV, oRe, oIm);
    return true;
  }
  if (op == '/') {
    SmInt lar = 0;
    SmInt lai = 0;
    SmInt lbr = 0;
    SmInt lbi = 0;
    SmInt p1 = 0;
    SmInt p2 = 0;
    SmInt p3 = 0;
    SmInt p4 = 0;
    SmInt p5 = 0;
    SmInt p6 = 0;
    SmInt numRe = 0;
    SmInt numIm = 0;
    SmInt denom = 0;
    SmInt qRe = 0;
    SmInt qIm = 0;
    if (!tryExactCartesianComponentToSmInt(lRe, lar) || !tryExactCartesianComponentToSmInt(lIm, lai) ||
        !tryExactCartesianComponentToSmInt(rRe, lbr) || !tryExactCartesianComponentToSmInt(rIm, lbi) ||
        !tryMulSmIntChecked(lar, lbr, p1) || !tryMulSmIntChecked(lai, lbi, p2) || !tryAddSmIntChecked(p1, p2, numRe) ||
        !tryMulSmIntChecked(lbr, lbr, p3) || !tryMulSmIntChecked(lbi, lbi, p4) || !tryAddSmIntChecked(p3, p4, denom) ||
        denom == 0 || !tryMulSmIntChecked(lai, lbr, p5) || !tryMulSmIntChecked(lar, lbi, p6) ||
        !trySubSmIntChecked(p5, p6, numIm) || !tryQuotExactSmInt(numRe, denom, qRe) ||
        !tryQuotExactSmInt(numIm, denom, qIm)) {
      return false;
    }
    exactCartesianComponentAssignFromSignedInt(oRe, qRe);
    exactCartesianComponentAssignFromSignedInt(oIm, qIm);
    setScalarComplexFromExactCartesian(outV, oRe, oIm);
    return true;
  }
  return false;
}

EvalValue setScalarComplexFromEvalRealImagParts(const EvalValue& rePart,
                                                                        const EvalValue& imPart) {
  ExactCartesianComponent reC{};
  ExactCartesianComponent imC{};
  if (tryExtractExactRealComponent(rePart.scalarValue, reC) &&
      tryExtractExactRealComponent(imPart.scalarValue, imC)) {
    EvalValue out{};
    setScalarComplexFromExactCartesian(out, reC, imC);
    return out;
  }
  return makeScalarComplexFromFloats(rePart.scalarValue.scalar, imPart.scalarValue.scalar);
}

void setPureImaginaryFromMagnitudeScalar(EvalValue& outV, const EvalValue::ScalarValue& magSv) {
  // Copy first: callers may pass outV.scalarValue (e.g. tight-imag suffix on a literal).
  const EvalValue::ScalarValue mag = magSv;
  outV = makeScalarInt(0);
  if (scalarHasExactIntegerPayload(mag)) {
    if (mag.hasExactSmInt()) {
      outV.scalarValue.setImagExactSmIntValid(true);
      outV.scalarValue.imagExactInt = mag.exactInt;
      if (mag.exactInt >= 0) {
        outV.scalarValue.setImagExactSmUIntValid(true);
        outV.scalarValue.imagExactUInt = static_cast<SmUInt>(mag.exactInt);
      } else {
        outV.scalarValue.setImagExactSmUIntValid(false);
        outV.scalarValue.imagExactUInt = 0;
      }
      outV.scalarValue.imag = static_cast<SmFloat>(mag.exactInt);
    } else if (mag.hasExactSmUInt()) {
      outV.scalarValue.setImagExactSmUIntValid(true);
      outV.scalarValue.imagExactUInt = mag.exactUInt;
      outV.scalarValue.imag = static_cast<SmFloat>(mag.exactUInt);
      if (mag.exactUInt <= static_cast<SmUInt>(kIntMax)) {
        outV.scalarValue.setImagExactSmIntValid(true);
        outV.scalarValue.imagExactInt = static_cast<SmInt>(mag.exactUInt);
      } else {
        outV.scalarValue.setImagExactSmIntValid(false);
        outV.scalarValue.imagExactInt = 0;
      }
    } else {
      outV.scalarValue.imag = mag.scalar;
      outV.scalarValue.setImagExactSmIntValid(false);
      outV.scalarValue.setImagExactSmUIntValid(false);
    }
  } else {
    outV.scalarValue.imag = mag.scalar;
    outV.scalarValue.setImagExactSmIntValid(false);
    outV.scalarValue.setImagExactSmUIntValid(false);
    outV.scalarValue.imagExactInt = 0;
    outV.scalarValue.imagExactUInt = 0;
  }
  scalarRepairExactMetadata(outV.scalarValue);
}

bool tryNegateExactCartesianComponent(const ExactCartesianComponent& c, ExactCartesianComponent& outC) {
  SmInt i = 0;
  if (tryExactCartesianComponentToSmInt(c, i)) {
    if (i == kIntMin) {
      return false;
    }
    exactCartesianComponentAssignFromSignedInt(outC, -i);
    return true;
  }
  if (c.hasUInt) {
    return false;
  }
  exactCartesianComponentAssignFromSignedInt(outC, 0);
  return true;
}

bool tryNegateExactComplexScalar(const EvalValue::ScalarValue& sv, EvalValue& out) {
  if (!scalarHasNonzeroImaginaryPart(sv)) {
    return false;
  }
  ExactCartesianComponent lRe{};
  ExactCartesianComponent lIm{};
  ExactCartesianComponent oRe{};
  ExactCartesianComponent oIm{};
  if (!tryExtractExactRealComponent(sv, lRe) || !tryExtractExactImagComponent(sv, lIm) ||
      !tryNegateExactCartesianComponent(lRe, oRe) || !tryNegateExactCartesianComponent(lIm, oIm)) {
    return false;
  }
  setScalarComplexFromExactCartesian(out, oRe, oIm);
  return true;
}

bool tryFoldExactComplexCartesian(const std::vector<EvalValue>& args, char op, EvalValue& out) {
  bool gotAny = false;
  EvalValue acc{};
  const auto processScalar = [&](const EvalValue::ScalarValue& s) -> bool {
    const EvalValue item = scalarFromScalarValue(s);
    if (!gotAny) {
      acc = item;
      gotAny = true;
      return true;
    }
    EvalValue next{};
    if (!tryApplyExactComplexCartesianBinary(acc.scalarValue, item.scalarValue, op, next)) {
      return false;
    }
    acc = next;
    return true;
  };
  for (const auto& a : args) {
    if (a.kind == ValueKind::Scalar) {
      if (!processScalar(a.scalarValue)) {
        return false;
      }
    } else {
      for (const auto& item : a.arr) {
        if (!processScalar(item)) {
          return false;
        }
      }
    }
  }
  if (!gotAny) {
    return false;
  }
  out = acc;
  return true;
}

bool tryAvgExactComplexFromSum(const EvalValue& sumV, std::size_t itemCount, EvalValue& out) {
  if (itemCount == 0) {
    return false;
  }
  const SmInt n = static_cast<SmInt>(itemCount);
  ExactCartesianComponent lRe{};
  ExactCartesianComponent lIm{};
  ExactCartesianComponent oRe{};
  ExactCartesianComponent oIm{};
  SmInt reI = 0;
  SmInt imI = 0;
  SmInt qRe = 0;
  SmInt qIm = 0;
  if (!tryExtractExactRealComponent(sumV.scalarValue, lRe) || !tryExtractExactImagComponent(sumV.scalarValue, lIm) ||
      !tryExactCartesianComponentToSmInt(lRe, reI) || !tryExactCartesianComponentToSmInt(lIm, imI) ||
      !tryQuotExactSmInt(reI, n, qRe) || !tryQuotExactSmInt(imI, n, qIm)) {
    return false;
  }
  exactCartesianComponentAssignFromSignedInt(oRe, qRe);
  exactCartesianComponentAssignFromSignedInt(oIm, qIm);
  setScalarComplexFromExactCartesian(out, oRe, oIm);
  return true;
}

void scalarSplitCartesianParts(const EvalValue::ScalarValue& sv, SmFloat ar, SmFloat ai,
                               EvalValue::ScalarValue& re, EvalValue::ScalarValue& im) {
  re = sv;
  re.scalar = ar;
  scalarClearImaginary(re);
  im = EvalValue::ScalarValue{};
  im.scalar = ai;
  scalarClearImaginary(im);
  if (sv.hasImagExactSmInt()) {
    im.setExactSmIntValid(true);
    im.exactInt = sv.imagExactInt;
    if (sv.hasImagExactSmUInt()) {
      im.setExactSmUIntValid(true);
      im.exactUInt = sv.imagExactUInt;
    }
  } else if (sv.hasImagExactSmUInt()) {
    im.setExactSmUIntValid(true);
    im.exactUInt = sv.imagExactUInt;
  }
}

EvalValue calcRoundingFnCartesian(
    BuiltinFunctionId rid,
    const EvalValue::ScalarValue& sv,
    SmFloat ar,
    SmFloat ai) {
  EvalValue::ScalarValue svRe;
  EvalValue::ScalarValue svIm;
  scalarSplitCartesianParts(sv, ar, ai, svRe, svIm);
  const EvalValue outRe = calcRoundingFn(rid, svRe);
  const EvalValue outIm = calcRoundingFn(rid, svIm);
  return setScalarComplexFromEvalRealImagParts(outRe, outIm);
}

constexpr const char* STR_NAN = "nan";
constexpr const char* STR_INF = "inf";
constexpr const char* STR_I = "i";

bool tryFormatComplexRationalScalar(const EvalValue::ScalarValue& sv, std::string& outText) {
  if (std::isnan(sv.scalar) || std::isnan(sv.imag)) {
    return false;
  }
  if (!sv.hasRenderRational() && !sv.hasImagRenderRational() && !sv.hasImagExactSmInt()) {
    return false;
  }
  std::string rePart;
  if (sv.hasRenderRational()) {
    rePart = formatRationalParts(sv.exactInt, sv.exactUInt);
  } else if (sv.hasExactSmInt()) {
    if (sv.exactInt != 0) {
      rePart = smartmath::intToString(sv.exactInt);
    }
  } else if (sv.scalar != 0.0) {
    return false;
  }
  std::string imTail;
  if (sv.hasImagRenderRational()) {
    const std::string rp = formatRationalParts(sv.imagExactInt, sv.imagExactUInt);
    if (sv.imagExactUInt > 1u) {
      imTail = rp + "*i";
    } else if (sv.imagExactInt == 1) {
      imTail = STR_I;
    } else if (sv.imagExactInt == -1) {
      imTail = std::string("-") + STR_I;
    } else {
      imTail = rp + STR_I;
    }
  } else if (sv.hasImagExactSmInt()) {
    const SmInt ni = sv.imagExactInt;
    if (ni == 1) {
      imTail = STR_I;
    } else if (ni == -1) {
      imTail = std::string("-") + STR_I;
    } else if (ni != 0) {
      imTail = smartmath::intToString(ni) + STR_I;
    }
  } else if (scalarHasNonzeroImaginaryPart(sv)) {
    return false;
  }
  if (imTail.empty()) {
    if (rePart.empty()) {
      rePart = "0";
    }
    outText = rePart;
    return true;
  }
  if (rePart.empty() || rePart == "0") {
    outText = imTail;
    return true;
  }
  if (!imTail.empty() && imTail[0] == '-') {
    outText = rePart + imTail;
  } else {
    outText = rePart + "+" + imTail;
  }
  return true;
}

std::string formatComplexScalarValue(const EvalValue::ScalarValue& sv, bool supportComplexNumbers) {
  std::string ratCx;
  if (tryFormatComplexRationalScalar(sv, ratCx)) {
    return ratCx;
  }
  SmFloat ar = 0.0;
  SmFloat ai = 0.0;
  scalarLoadCartesian(sv, ar, ai);
  if (std::isnan(ar) || std::isnan(ai)) {
    return STR_NAN;
  }
  EvalValue tmp = makeScalar(ar);
  tmp.scalarValue.scalarKind = sv.scalarKind;
  tmp.scalarValue.setExactSmIntValid(sv.hasExactSmInt());
  tmp.scalarValue.exactInt = sv.exactInt;
  tmp.scalarValue.setExactSmUIntValid(sv.hasExactSmUInt());
  tmp.scalarValue.exactUInt = sv.exactUInt;
  tmp.scalarValue.setDecScientificSmIntBoundHigh(sv.hasDecScientificSmIntBoundHigh());
  const std::string rePart = formatScalar(tmp, RenderBase::Dec, supportComplexNumbers);
  const SmFloat coeffAbs = std::fabs(ai);
  bool negUnit = false;
  std::string tail;
  if (std::isnan(ai)) {
    tail = std::string("nan*") + STR_I;
  } else if (std::isinf(ai)) {
    tail = (ai < 0.0) ? (std::string("-") + STR_INF + "*" + STR_I)
                        : (std::string(STR_INF) + "*" + STR_I);
  } else if (sv.hasImagExactSmInt()) {
    const SmInt ii = sv.imagExactInt;
    const SmUInt ac = (ii == kIntMin) ? kIntMinMag : static_cast<SmUInt>(ii >= 0 ? ii : -ii);
    if (ac == 1) {
      tail = STR_I;
      negUnit = ii < 0;
    } else if (ii < 0) {
      tail = std::string("-") + smartmath::intToString(ac) + STR_I;
    } else {
      tail = smartmath::intToString(ac) + STR_I;
    }
  } else if (coeffAbs == 1.0) {
    tail = STR_I;
    negUnit = ai < 0.0;
  } else if (ai < 0.0) {
    tail = std::string("-") + formatFloatFast(coeffAbs) + STR_I;
  } else {
    tail = formatFloatFast(coeffAbs) + STR_I;
  }
  const bool reZero = (sv.hasExactSmInt() && sv.exactInt == 0) || (!sv.hasExactSmInt() && ar == 0.0);
  return assembleComplexDecimalText(rePart, tail, negUnit, reZero);
}

std::string assembleComplexDecimalText(
    const std::string& rePart,
    const std::string& imagTail,
    bool negUnitImag,
    bool reZero) {
  if (reZero) {
    return negUnitImag ? (std::string("-") + imagTail) : imagTail;
  }
  if (negUnitImag) {
    return rePart + "-" + imagTail;
  }
  if (!imagTail.empty() && imagTail.front() == '-') {
    return rePart + imagTail;
  }
  return rePart + "+" + imagTail;
}

std::string formatComplexScalarWithRenderBase(
    const EvalValue::ScalarValue& sv, RenderBase base, bool asUnsigned, bool supportComplexNumbers) {
  if (!scalarHasNonzeroImaginaryPart(sv) || base == RenderBase::Dec) {
    return formatComplexScalarValue(sv, supportComplexNumbers);
  }
  SmInt im = 0;
  if (!tryGetExactImagSmIntStrict(sv, im)) {
    return formatComplexScalarValue(sv, supportComplexNumbers);
  }
  if (im == kIntMin) {
    return formatComplexScalarValue(sv, supportComplexNumbers);
  }

  EvalValue reTmp = makeScalar(0);
  SmFloat ar = 0.0;
  SmFloat ai = 0.0;
  scalarLoadCartesian(sv, ar, ai);
  (void)ai;
  reTmp.scalarValue.scalar = ar;
  reTmp.scalarValue.scalarKind = sv.scalarKind;
  reTmp.scalarValue.setExactSmIntValid(sv.hasExactSmInt());
  reTmp.scalarValue.exactInt = sv.exactInt;
  // A negative real part renders as signed magnitude, not via a two's-complement SmUInt mirror.
  reTmp.scalarValue.setExactSmUIntValid(sv.hasExactSmUInt() && !(sv.hasExactSmInt() && sv.exactInt < 0));
  reTmp.scalarValue.exactUInt = sv.exactUInt;
  reTmp.scalarValue.setDecScientificSmIntBoundHigh(sv.hasDecScientificSmIntBoundHigh());
  scalarClearImaginary(reTmp.scalarValue);
  reTmp.setRenderUnsigned(asUnsigned);
  std::string rePart = formatScalar(reTmp, base, supportComplexNumbers);

  bool negIm = false;
  SmInt absIm = 0;
  if (im >= 0) {
    absIm = im;
  } else {
    negIm = true;
    absIm = static_cast<SmInt>(-static_cast<SmInt>(im));
  }
  std::string tail;
  if (absIm == 1) {
    tail = STR_I;
  } else {
    EvalValue imTmp = makeScalarInt(absIm);
    // Imaginary coefficient stays signed magnitude; unsigned applies to the real part only.
    imTmp.setRenderUnsigned(false);
    tail = formatScalar(imTmp, base, supportComplexNumbers) + STR_I;
  }

  const bool reZero =
      (sv.hasExactSmInt() && sv.exactInt == 0) || (!sv.hasExactSmInt() && ar == 0.0);
  if (reZero) {
    return negIm ? (std::string("-") + tail) : tail;
  }
  return negIm ? (rePart + std::string("-") + tail) : (rePart + std::string("+") + tail);
}

}  // namespace smartmath_internal

using smartmath_internal::scalarPrincipalLnCartesian;
using smartmath_internal::complexMultiply;
using smartmath_internal::complexDivide;
using smartmath_internal::complexPowPrincipal;
using smartmath_internal::complexExpCartesian;
using smartmath_internal::complexPrincipalSqrt;
using smartmath_internal::complexGamma;
using smartmath_internal::scalarHasNonzeroImaginaryPart;
using smartmath_internal::isComplexUnaryTrigBuiltin;
using smartmath_internal::imagExactMetadataMatchesFloat;

namespace smartmath_internal {

void applyComplexCaretPrincipalEval(
    const EvalValue::ScalarValue& lv,
    const EvalValue::ScalarValue& rv,
    EvalValue& outS) {
  SmFloat ar = 0.0;
  SmFloat ai = 0.0;
  SmFloat br = 0.0;
  SmFloat bi = 0.0;
  scalarLoadCartesian(lv, ar, ai);
  scalarLoadCartesian(rv, br, bi);
  SmFloat powR = 0.0;
  SmFloat powI = 0.0;
  complexPowPrincipal(ar, ai, br, bi, powR, powI);
  if (tryRefinePowPrincipalToExactScalarResult(lv, rv, powR, powI, outS)) {
    return;
  }
  outS = makeScalarComplexFromFloats(powR, powI);
}

bool tryApplyComplexBinaryScalars(
    const EvalValue::ScalarValue& lv,
    const EvalValue::ScalarValue& rv,
    char op,
    EvalValue& outS,
    bool supportComplexNumbers) {
  if (!supportComplexNumbers) {
    return false;
  }
  if (op != '+' && op != '-' && op != '*' && op != '/' && op != '^') {
    return false;
  }
  SmFloat ar = 0.0;
  SmFloat ai = 0.0;
  SmFloat br = 0.0;
  SmFloat bi = 0.0;
  scalarLoadCartesian(lv, ar, ai);
  scalarLoadCartesian(rv, br, bi);
  const bool lIm = scalarHasNonzeroImaginaryPart(lv);
  const bool rIm = scalarHasNonzeroImaginaryPart(rv);
  if (op == '^') {
    EvalValue powSpecial;
    if (tryApplyScalarPowSpecialPaths(lv, rv, powSpecial)) {
      outS = std::move(powSpecial);
      return true;
    }
    if (lIm || rIm || complexNeedsPrincipalNegRealPow(ar, ai, br, bi)) {
      applyComplexCaretPrincipalEval(lv, rv, outS);
      return true;
    }
  }
  if (!lIm && !rIm) {
    return false;
  }
  if ((op == '+' || op == '-' || op == '*' || op == '/') &&
      tryApplyExactComplexCartesianBinary(lv, rv, op, outS)) {
    return true;
  }
  SmFloat floatR = 0.0;
  SmFloat floatI = 0.0;
  complexCartesianBinary(ar, ai, br, bi, op, floatR, floatI);
  outS = makeScalarComplexFromFloats(floatR, floatI);
  return true;
}

}  // namespace smartmath_internal

namespace smartmath_internal {

bool applyUnaryComplexMathOverlay(
    bool supportComplex,
    BuiltinFunctionId id,
    const EvalValue::ScalarValue& sv,
    bool& trigOutOfRange,
    bool& realUnaryOk,
    EvalValue& outV) {
  if (!supportComplex) {
    return false;
  }
  const SmFloat nanv = std::numeric_limits<SmFloat>::quiet_NaN();
  const SmFloat x = sv.scalar;
  if (scalarHasNonzeroImaginaryPart(sv)) {
    SmFloat arCx = 0.0;
    SmFloat aiCx = 0.0;
    scalarLoadCartesian(sv, arCx, aiCx);
    if (id == BuiltinFunctionId::Sqrt || id == BuiltinFunctionId::Sqr) {
      if (!std::isfinite(arCx) || !std::isfinite(aiCx)) {
        outV = makeScalarComplexFromFloats(nanv, nanv);
        return true;
      }
      if (id == BuiltinFunctionId::Sqr) {
        if (tryApplyExactComplexCartesianBinary(sv, sv, '*', outV)) {
          return true;
        }
        outV = makeScalarComplexFromFloats(arCx * arCx - aiCx * aiCx, 2.0 * arCx * aiCx);
        return true;
      }
      outV = applyUnarySqrtEval(supportComplex, sv);
      return true;
    }
    if (id == BuiltinFunctionId::Exp) {
      if (!std::isfinite(arCx) || !std::isfinite(aiCx)) {
        outV = makeScalarComplexFromFloats(nanv, nanv);
        return true;
      }
      if (!isTrigRadiansInRange(aiCx)) {
        outV = makeScalarComplexFromFloats(nanv, nanv);
        return true;
      }
      const SmFloat ea = std::exp(arCx);
      SmFloat pr = ea * calcCos(aiCx);
      SmFloat pi = ea * calcSin(aiCx);
      outV = makeScalarComplexFromFloats(pr, pi);
      return true;
    }
    if (id == BuiltinFunctionId::Ln || id == BuiltinFunctionId::Log10) {
      SmFloat loR = 0.0;
      SmFloat loI = 0.0;
      scalarPrincipalLnCartesian(arCx, aiCx, loR, loI);
      if (id == BuiltinFunctionId::Ln) {
        outV = makeScalarComplexFromFloats(loR, loI);
      } else {
        outV = makeScalarComplexFromFloats(loR * kInvLn10, loI * kInvLn10);
      }
      return true;
    }
    if (isComplexUnaryTrigBuiltin(id)) {
      SmFloat or_ = 0.0;
      SmFloat oi = 0.0;
      if (!complexUnaryTrigCartesian(id, arCx, aiCx, or_, oi)) {
        trigOutOfRange = true;
        outV = makeScalar(0);
        return true;
      }
      outV = makeScalarComplexFromFloats(or_, oi);
      return true;
    }
    realUnaryOk = false;
    outV = makeScalar(0);
    return true;
  }
  if ((id == BuiltinFunctionId::Ln || id == BuiltinFunctionId::Log10) && std::isfinite(x)) {
    if (x < 0.0) {
      if (id == BuiltinFunctionId::Ln) {
        SmFloat loR = std::log(-x);
        SmFloat loI = kPi;
        outV = makeScalarComplexFromFloats(loR, loI);
      } else {
        SmFloat loR = std::log10(-x);
        SmFloat loI = kPi * kInvLn10;
        outV = makeScalarComplexFromFloats(loR, loI);
      }
      return true;
    }
    if (x == 0.0) {
      SmFloat loR = 0.0;
      SmFloat loI = 0.0;
      scalarPrincipalLnCartesian(0.0, 0.0, loR, loI);
      if (id == BuiltinFunctionId::Ln) {
        outV = makeScalarComplexFromFloats(loR, loI);
      } else {
        outV = makeScalarComplexFromFloats(loR * kInvLn10, loI * kInvLn10);
      }
      return true;
    }
  }
  if (std::isfinite(x)) {
    const bool outOfRealDomain =
        ((id == BuiltinFunctionId::Asin || id == BuiltinFunctionId::Acos || id == BuiltinFunctionId::Atanh) &&
         std::fabs(x) > 1.0) ||
        (id == BuiltinFunctionId::Acosh && x < 1.0);
    if (outOfRealDomain) {
      SmFloat or_ = 0.0;
      SmFloat oi = 0.0;
      if (!complexUnaryTrigCartesian(id, x, 0.0, or_, oi)) {
        return false;
      }
      outV = makeScalarComplexFromFloats(or_, oi);
      return true;
    }
  }
  return false;
}

}  // namespace smartmath_internal

#endif // SMARTMATH_COMPLEX_NUMBERS
