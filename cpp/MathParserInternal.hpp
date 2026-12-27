#pragma once

#include <cmath>
#include <cstdint>
#include <limits>
#include <string>
#include <memory>
#include <unordered_map>
#include <unordered_set>
#include <vector>

#include "MathParserTypes.hpp"

#ifndef SMARTMATH_COMPLEX_NUMBERS
#define SMARTMATH_COMPLEX_NUMBERS 1
#endif

#ifndef SMARTMATH_TIME_VALUES
#define SMARTMATH_TIME_VALUES 1
#endif

#ifndef SMARTMATH_FACTORINT
#define SMARTMATH_FACTORINT 1
#endif

#ifndef SMARTMATH_LAMBDA_FUNCTIONS
#define SMARTMATH_LAMBDA_FUNCTIONS 1
#endif

namespace smartmath_internal {

  using smartmath::SmFloat;
  using smartmath::SmInt;
  using smartmath::SmUInt;
  using smartmath::kIntMax;
  using smartmath::kIntMin;
  using smartmath::kIntMinMag;
  using smartmath::kUIntMax;

  constexpr SmFloat kPi = static_cast<SmFloat>(3.1415926535897932384626433832795L);
  constexpr SmFloat kHalfPi = kPi / 2.0;
  constexpr SmFloat kQuarterPi = kPi / 4.0;
  constexpr SmFloat kSqrtTwoPi = static_cast<SmFloat>(2.506628274631000502415765284811L);  // sqrt(2*pi)
  constexpr SmFloat kInvLn10 = static_cast<SmFloat>(0.43429448190325182046017448968723710L);  // 1 / ln(10)

  bool isTrigRadiansInRange(SmFloat radians);
  SmFloat calcSin(SmFloat x);
  SmFloat calcCos(SmFloat x);
  SmFloat calcTan(SmFloat x);
  SmFloat calcAtan2Basic(SmFloat y, SmFloat x);
  SmFloat calcHypotBasic(SmFloat x, SmFloat y);
  bool fractionalPowerIsOddUnitRoot(SmFloat p, SmInt& outN);
  bool fractionalPowerResolveRootDegree(SmFloat p, SmInt& outN);
  bool tryGetSmallIntegerExponent(SmFloat p, SmInt& outN);

  enum class BuiltinFunctionId {
    Rand = 0,
    Random,
    Bin,
    Hex,
    Oct,
    Pow,
    Atan2,
    Sin,
    Cos,
    Tan,
    Asin,
    Acos,
    Atan,
    Sinh,
    Cosh,
    Tanh,
    Acosh,
    Asinh,
    Atanh,
    Exp,
    Log,
    Ln,
    Log10,
    Sqrt,
    Sqr,
    Int,
    Frac,
    Abs,
    Floor,
    Ceil,
    Trunc,
    Round,
    Sign,
    Deg,
    Rad,
    Sum,
    Median,
    Variance,
    Stddev,
    Sort,
    Sortby,
    Ratio,
    Range,
    Reverse,
    Unique,
    Unpack,
    Flat,
    Repeat,
    Len,
    Fact,
#if SMARTMATH_FACTORINT
    Factorint,
#endif
    Avg,
    Mean,
    Mod,
    Clamp,
    Hypot,
    Gcd,
    Lcm,
    Ncr,
    Npr,
    Product,
    Min,
    Max,
    Uhex,
    Uoct,
    Ubin,
    Milliseconds,
    Seconds,
    Minutes,
    Hours,
    Days,
    Real,
    Imag,
    Phase,
    Polar,
    Cart,
    Conj,
    Filter,
    Iif,
    IsInstance,
    Dec,
    Udec,
    Count
  };

  enum class ValueKind {
    Scalar,
    Array,
    FunctionRef,
    InlineLambda,
    DefinedFunction
  };

  enum class ScalarKind {
    SmFloatingPoint,
    SmInt,
    SmUInt,
    Time
  };

  enum class RenderBase {
    PlainDec = 1, // dec/udec digits; Dec keeps rational and power display
    Dec = 10,
    Hex = 16,
    Oct = 8,
    Bin = 2
  };

  struct BoundProgram;

  // Non-owning window into ``owner``. ``resolve`` fails closed on a null or out-of-range span.
  struct LambdaBodyRef {
    std::shared_ptr<const std::string> owner;
    std::size_t offset = 0;
    std::size_t length = 0;

    bool resolve(const char*& data, std::size_t& size) const {
      data = nullptr;
      size = 0;
      if (!owner) {
        return length == 0;
      }
      if (offset > owner->size() || length > owner->size() - offset) {
        return false;
      }
      const char* base = owner->data();
      if (base == nullptr && length != 0) {
        return false;
      }
      data = (base != nullptr) ? base + offset : nullptr;
      size = length;
      return true;
    }

    std::string str() const {
      const char* data = nullptr;
      std::size_t size = 0;
      if (!resolve(data, size) || data == nullptr) {
        return std::string();
      }
      return std::string(data, size);
    }
  };

  struct EvalValue {
    EvalValue();
    EvalValue(const EvalValue& other);
    EvalValue(EvalValue&& other) noexcept;
    EvalValue& operator=(const EvalValue& other);
    EvalValue& operator=(EvalValue&& other) noexcept;
    ~EvalValue();

    struct ScalarValue {
      enum : unsigned int {
        fExactSmIntValid = 0x01u,
        fExactSmUIntValid = 0x02u,
        fDecScientificSmIntBoundHigh = 0x10u,
        fImagExactSmIntValid = 0x20u,
        fImagExactSmUIntValid = 0x40u,
        fRenderRational = 0x80u,
        fImagRenderRational = 0x100u
      #if SMARTMATH_FACTORINT
        ,
        fRenderIntPower = 0x200u
      #endif
      };

      ScalarKind scalarKind = ScalarKind::SmFloatingPoint;
      /// Do not read for exact-int policy; use hasExactSmInt() / hasRenderRational().
      unsigned int flags = 0;
      SmFloat scalar = 0.0;
      /// Numerator for render-rational and exact integers; prefer hasExactSmInt() in eval paths.
      SmInt exactInt = 0;
      /// Denominator for render-rational and exact uintegers; prefer hasExactSmUInt() in eval paths.
      SmUInt exactUInt = 0;
      SmFloat imag = 0.0;
      SmInt imagExactInt = 0;
      SmUInt imagExactUInt = 0;

      bool hasExactSmIntMetadata() const { return (flags & fExactSmIntValid) != 0; }
      bool hasExactSmUIntMetadata() const { return (flags & fExactSmUIntValid) != 0; }
      bool hasImagExactSmIntMetadata() const { return (flags & fImagExactSmIntValid) != 0; }
      bool hasImagExactSmUIntMetadata() const { return (flags & fImagExactSmUIntValid) != 0; }
      /// Exact SmInt for arithmetic (not render-rational numerator storage).
      bool hasExactSmInt() const { return hasExactSmIntMetadata() && !hasRenderRational(); }
      void setExactSmIntValid(bool v) { flags = v ? (flags | fExactSmIntValid) : (flags & ~fExactSmIntValid); }
      /// Exact SmUInt for arithmetic (not render-rational denominator storage).
      bool hasExactSmUInt() const { return hasExactSmUIntMetadata() && !hasRenderRational(); }
      void setExactSmUIntValid(bool v) { flags = v ? (flags | fExactSmUIntValid) : (flags & ~fExactSmUIntValid); }
      bool hasDecScientificSmIntBoundHigh() const { return (flags & fDecScientificSmIntBoundHigh) != 0; }
      void setDecScientificSmIntBoundHigh(bool v) {
        flags = v ? (flags | fDecScientificSmIntBoundHigh) : (flags & ~fDecScientificSmIntBoundHigh);
      }
      bool hasImagExactSmInt() const { return hasImagExactSmIntMetadata() && !hasImagRenderRational(); }
      void setImagExactSmIntValid(bool v) { flags = v ? (flags | fImagExactSmIntValid) : (flags & ~fImagExactSmIntValid); }
      bool hasImagExactSmUInt() const { return hasImagExactSmUIntMetadata() && !hasImagRenderRational(); }
      void setImagExactSmUIntValid(bool v) {
        flags = v ? (flags | fImagExactSmUIntValid) : (flags & ~fImagExactSmUIntValid);
      }
      bool hasRenderRational() const { return (flags & fRenderRational) != 0; }
      void setRenderRational(bool v) { flags = v ? (flags | fRenderRational) : (flags & ~fRenderRational); }
      bool hasImagRenderRational() const { return (flags & fImagRenderRational) != 0; }
      void setImagRenderRational(bool v) {
        flags = v ? (flags | fImagRenderRational) : (flags & ~fImagRenderRational);
      }
    #if SMARTMATH_FACTORINT
      bool hasRenderIntPower() const { return (flags & fRenderIntPower) != 0; }
      void setRenderIntPower(bool v) { flags = v ? (flags | fRenderIntPower) : (flags & ~fRenderIntPower); }
    #endif
    };

    enum : unsigned int {
      fExpandArgs = 0x01u,   // Used by unpack(...): marks values for call-argument expansion.
      fRenderUnsigned = 0x02u, // For hex/oct/bin output: render negative integers as unsigned bit pattern.
      fExpandCountUnknown = 0x04u, // Unused-arm dummy: expanded call-arg count is not known yet.
      fRenderBaseMask = 0x0000FF00u, // Bit mask for packed RenderBase storage in flags.
      fRenderBaseShift = 8u // Bit shift for packed RenderBase storage in flags.
    };

    ValueKind kind = ValueKind::Scalar;
    unsigned int flags = 0;
    ScalarValue scalarValue{};
    std::vector<ScalarValue> arr;
    /// FunctionRef stores the referenced name. DefinedFunction stores the user-facing text, such as "defined f(x)".
    std::string funcRefName;
    /** Only when ``kind`` is InlineLambda (anonymous lambdas inside ``sortby``). */
    std::vector<std::string> lambdaParams;
    /// Body text is a span of a shared source buffer. The program is the syntax-check parse, reused at eval.
    LambdaBodyRef lambdaBody;
    std::shared_ptr<BoundProgram> lambdaProgram;
    /** 1-based root columns for remapping nested unary-lambda / key errors (Basic parity). */
    int unaryFuncErrorCol = 0;
    int unaryFuncBodyErrorCol = 0;
    /// When true with hex/oct/bin/dec output, format negative integers as unsigned (two's complement) bit pattern.
    bool hasExpandArgs() const { return (flags & fExpandArgs) != 0; }
    void setExpandArgs(bool v) { flags = v ? (flags | fExpandArgs) : (flags & ~fExpandArgs); }
    bool hasExpandCountUnknown() const { return (flags & fExpandCountUnknown) != 0; }
    bool hasRenderUnsigned() const { return (flags & fRenderUnsigned) != 0; }
    void setRenderUnsigned(bool v) { flags = v ? (flags | fRenderUnsigned) : (flags & ~fRenderUnsigned); }
    RenderBase getRenderBase() const {
      const unsigned int raw = (flags & fRenderBaseMask) >> fRenderBaseShift;
      return (raw == 0u) ? RenderBase::Dec : static_cast<RenderBase>(raw);
    }
    void setRenderBase(RenderBase v) {
      flags = (flags & ~fRenderBaseMask) |
              ((static_cast<unsigned int>(v) & 0xFFu) << fRenderBaseShift);
    }
  };

  EvalValue makeScalar(SmFloat v);
  EvalValue makeScalarMaybeExact(SmFloat v);
  EvalValue makeScalarInt(SmInt v);
  EvalValue makeScalarSmUInt(SmUInt v);
  EvalValue makeScalarSmUIntPreferInt(SmUInt v);

#if SMARTMATH_TIME_VALUES
  EvalValue makeScalarTimeMs(SmInt totalMs);
#endif

#if SMARTMATH_COMPLEX_NUMBERS
  EvalValue makeImaginaryUnit();
  EvalValue makeScalarComplexFromFloats(SmFloat re, SmFloat im);
#endif

  EvalValue makeArrayFromScalars(const std::vector<EvalValue>& v);
  EvalValue makeArrayFromScalarValues(const std::vector<EvalValue::ScalarValue>& v);
  EvalValue makeInlineLambdaValue(std::vector<std::string> params, LambdaBodyRef body);

  void scalarClearImaginary(EvalValue::ScalarValue& s);
  void scalarLoadCartesian(const EvalValue::ScalarValue& s, SmFloat& re, SmFloat& im);
#if SMARTMATH_COMPLEX_NUMBERS
  bool scalarHasNonzeroImaginaryPart(const EvalValue::ScalarValue& s);
  void scalarPrincipalLnCartesian(SmFloat ar, SmFloat ai, SmFloat& outRe, SmFloat& outIm);
  void complexMultiply(SmFloat ar, SmFloat ai, SmFloat br, SmFloat bi, SmFloat& outR, SmFloat& outI);
  void complexDivide(SmFloat numR, SmFloat numI, SmFloat denR, SmFloat denI, SmFloat& outR, SmFloat& outI);
  void complexPowPrincipal(SmFloat ar, SmFloat ai, SmFloat br, SmFloat bi, SmFloat& outRe, SmFloat& outIm);
  bool complexExpCartesian(SmFloat ar, SmFloat ai, SmFloat& outR, SmFloat& outI);
  void complexPrincipalSqrt(SmFloat ar, SmFloat ai, SmFloat& outR, SmFloat& outI);
  void complexGamma(SmFloat zr, SmFloat zi, SmFloat& outR, SmFloat& outI);
#endif
  SmFloat factorialScalarFloatFromInt(SmInt n);
  bool tryAddSmUIntChecked(SmUInt a, SmUInt b, SmUInt& out);
  bool tryAddSmIntChecked(SmInt a, SmInt b, SmInt& out);
  bool trySubSmIntChecked(SmInt a, SmInt b, SmInt& out);
  bool tryMulSmIntChecked(SmInt a, SmInt b, SmInt& out);
  bool tryPowSmIntChecked(SmInt base, SmInt exp, SmInt& out);
  EvalValue scalarFromScalarValue(const EvalValue::ScalarValue& sv);
  // Unary scalar-only builtins: pass through a scalar, or unwrap a length-1 array.
  bool tryNormalizeUnaryScalarInput(const EvalValue& inV, EvalValue& outScalarV);
  void scalarRepairExactMetadata(EvalValue::ScalarValue& sv);
  bool tryPowVerifyRootExactValue(SmInt valueInt, SmInt rootCand, SmInt rootDeg);
#if SMARTMATH_COMPLEX_NUMBERS
  bool imagExactMetadataMatchesFloat(const EvalValue::ScalarValue& sv);
  bool isComplexUnaryTrigBuiltin(BuiltinFunctionId id);
#endif

  enum class ExactSignedIntPolicy {
    AllowSmUIntBitReinterpret,
    NoSmUIntWrap,
    NoSmUIntWrapWithRepairAndStorageKind,
  };

  enum class ScalarExactKind : std::uint8_t {
    Signed,
    Unsigned,
  };

  struct ExactCartesianComponent {
    bool hasInt = false;
    SmInt intV = 0;
    bool hasUInt = false;
    SmUInt uintV = 0;
  };

  inline bool isWithinExactIntFromFloatRange(SmFloat v) {
    return std::isfinite(v) && std::fabs(v) <= smartmath::kMaxExactIntFromFloat;
  }

  // allowEqual true: Strict identity, |v| <= maxAbs. false: Bound H promote, |v| < maxAbs.
  inline bool tryExtractExactSmIntFromFloatBounded(SmFloat v, SmFloat maxAbs, bool allowEqual, SmInt& out) {
    if (!std::isfinite(v)) {
      return false;
    }
    if (allowEqual) {
      if (std::fabs(v) > maxAbs) {
        return false;
      }
    } else if (std::fabs(v) >= maxAbs) {
      return false;
    }
    if (!smartmath::isFloatInSmIntRange(v)) {
      return false;
    }
    const SmInt asInt = static_cast<SmInt>(v);
    if (v != static_cast<SmFloat>(asInt)) {
      return false;
    }
    out = asInt;
    return true;
  }

  inline bool tryExtractExactSmIntFromFloatStrict(SmFloat v, SmInt& out) {
    return tryExtractExactSmIntFromFloatBounded(v, smartmath::kMaxExactIntFromFloat, true, out);
  }

  // Bound H: promote a computed float to exact int only when |v| < 2^min(|mant/2|, intBits-1).
  inline bool tryExtractExactSmIntFromFloatForPromote(SmFloat v, SmInt& out) {
    return tryExtractExactSmIntFromFloatBounded(v, smartmath::kMaxExactIntFromFloatOp, false, out);
  }

  inline SmUInt gcdSmUInt(SmUInt a, SmUInt b) {
    while (b != 0u) {
      const SmUInt t = a % b;
      a = b;
      b = t;
    }
    return a;
  }

  inline SmUInt uintMagnitudeOfSmInt(SmInt v) {
    return v < 0 ? (SmUInt{0} - static_cast<SmUInt>(v)) : static_cast<SmUInt>(v);
  }

  inline void reduceSignedRational(SmInt& n, SmUInt& d) {
    const SmUInt nMag = uintMagnitudeOfSmInt(n);
    const SmUInt g = gcdSmUInt(nMag, d);
    if (g > 1u) {
      d /= g;
      const SmUInt reducedMag = nMag / g;
      if (n < 0) {
        n = (reducedMag == kIntMinMag) ? kIntMin : -static_cast<SmInt>(reducedMag);
      } else {
        n = static_cast<SmInt>(reducedMag);
      }
    }
  }

  // mag must be <= kIntMinMag (2^(kIntBits-1)).
  inline SmInt smIntFromNegatedMagnitude(SmUInt mag) {
    return mag == smartmath::kIntMinMag ? kIntMin : -static_cast<SmInt>(mag);
  }

  // CPython slice.indices(length). ``length`` is an array size and is non-negative.
  inline void normalizePythonSliceBounds(
      SmInt length,
      bool hasStart,
      SmInt startIn,
      bool hasStop,
      SmInt stopIn,
      SmInt stepIn,
      SmInt& outStart,
      SmInt& outStop) {
    const bool stepNeg = (stepIn < 0);
    SmInt startIdx;
    SmInt stopIdx;
    if (!hasStart) {
      startIdx = stepNeg ? (length - 1) : 0;
    } else {
      startIdx = startIn;
      if (startIdx < 0) {
        startIdx += length;
      }
      if (startIdx < 0) {
        startIdx = stepNeg ? -1 : 0;
      } else if (startIdx >= length) {
        startIdx = stepNeg ? (length - 1) : length;
      }
    }
    if (!hasStop) {
      stopIdx = stepNeg ? -1 : length;
    } else {
      stopIdx = stopIn;
      if (stopIdx < 0) {
        stopIdx += length;
      }
      if (stopIdx < 0) {
        stopIdx = stepNeg ? -1 : 0;
      } else if (stopIdx >= length) {
        stopIdx = stepNeg ? (length - 1) : length;
      }
    }
    outStart = startIdx;
    outStop = stopIdx;
  }

  // ``stepV`` is not zero. Start and stop are already normalized into a range that fits SmInt.
  inline SmInt estimateSliceItemCount(SmInt startV, SmInt stopV, SmInt stepV) {
    if (stepV > 0) {
      if (startV >= stopV) {
        return 0;
      }
      const SmInt dist = stopV - startV;
      return (dist - 1) / stepV + 1;
    }
    if (startV <= stopV) {
      return 0;
    }
    const SmInt dist = startV - stopV;
    const SmUInt mag = uintMagnitudeOfSmInt(stepV);
    return static_cast<SmInt>((static_cast<SmUInt>(dist - 1) / mag) + 1u);
  }

  // Negative indexes wrap. An index that does not land in ``[0, length)`` returns false.
  // ``length + idx`` runs only when the sum is inside that range, so it cannot overflow.
  inline bool tryResolveArrayIndex(SmInt length, SmInt idx, SmInt& resolved) {
    if (idx >= 0) {
      if (idx >= length) {
        return false;
      }
      resolved = idx;
      return true;
    }
    if (length > 0 && idx >= -length) {
      resolved = length + idx;
      return true;
    }
    return false;
  }

  bool nearlyInt(SmFloat v, SmInt& out);
  bool parseSmUIntFromFloat(SmFloat v, SmUInt& out);
  bool tryGetExactSignedIntFromScalarPolicy(
    const EvalValue::ScalarValue& s,
    SmInt& outI,
    ExactSignedIntPolicy policy);
  bool tryGetExactSignedIntFromScalar(const EvalValue::ScalarValue& s, SmInt& outI);
  bool tryGetExactSignedIntNoSmUIntWrapFromScalar(const EvalValue::ScalarValue& s, SmInt& outI);
  bool scalarHasExactIntegerPayload(const EvalValue::ScalarValue& s);
  bool tryMulExactSmIntSquare(SmInt i, SmInt& outSq);
  bool tryGetExactSignedIntNoSmUIntWrapScalarStrict(const EvalValue::ScalarValue& s, SmInt& outI);
  enum class ArrayIndexIntKind { Ok, NotInteger, OutOfSignedRange };
  ArrayIndexIntKind classifyArrayIndexInt(const EvalValue::ScalarValue& sIn, SmInt& outI);
  bool tryGetExactNonNegativeSmUIntFromScalar(const EvalValue::ScalarValue& s, SmUInt& outU);
  bool tryGetSignedIntFromScalar(const EvalValue::ScalarValue& s, SmInt& outI);
  bool tryGetExactSignMagnitudeFromScalar(const EvalValue::ScalarValue& s, bool& isNeg, SmUInt& mag);
  EvalValue makeScalarFromSignMagnitude(bool isNeg, SmUInt mag);
  /// Float `%` / `mod` after the integer path declines the pair.
  /// Applied: `out` set. ZeroDivisor / NumericRange: caller chooses the error text.
  /// NotApplicable: time, a nonzero imaginary part, or both operands are exact ints.
  enum class FloatModuloStatus {
    Applied,
    ZeroDivisor,
    NumericRange,
    NotApplicable
  };
  enum class BinaryScalarStep : unsigned char { Continue, DoneOk, DoneFail };
  FloatModuloStatus tryApplyFloatModulo(
      const EvalValue::ScalarValue& dividend,
      const EvalValue::ScalarValue& divisor,
      EvalValue& out);
  bool tryGetBothExactSignedIntNoSmUIntWrapFromScalars(
    const EvalValue::ScalarValue& a,
    const EvalValue::ScalarValue& b,
    SmInt& outA,
    SmInt& outB);
  bool tryGetBothExactNonNegativeSmUIntFromScalars(
    const EvalValue::ScalarValue& a,
    const EvalValue::ScalarValue& b,
    SmUInt& outA,
    SmUInt& outB);
  bool tryShiftLeftSmUIntExactOrMaybe(
    SmUInt aU,
    SmUInt bU,
    EvalValue& outV);
  bool tryMulSmUIntChecked(SmUInt a, SmUInt b, SmUInt& out);
  bool tryPowSmUIntChecked(SmUInt base, SmUInt exp, SmUInt& out);
  bool tryQuotExactSmInt(SmInt num, SmInt den, SmInt& quo);
  bool passExactAbsFloatFactorGates(SmFloat f, bool strictAbsFAboveOne);
  bool getExactRoundedIntFromFloatResult(SmFloat r, bool boundAbsResultTo2_53, SmInt& outI);
  bool verifyExactIntFloatOpResidue(
    ScalarExactKind kind,
    SmInt intSigned,
    SmUInt intUnsigned,
    SmFloat f,
    SmInt resultSigned,
    SmUInt resultUnsigned,
    bool isMultiply);
  bool verifyExactIntFloatOpCrossMultiply(
    ScalarExactKind kind,
    SmInt intSigned,
    SmUInt intUnsigned,
    SmFloat floatV,
    SmInt resultSigned,
    SmUInt resultUnsigned,
    SmInt ratA,
    SmInt ratB,
    bool isMultiply);
  bool tryPromoteExactIntFromFloatOp(
    ScalarExactKind kind,
    SmInt intSigned,
    SmUInt intUnsigned,
    SmFloat f,
    SmFloat r,
    bool isMultiply,
    EvalValue& outV);
  bool tryNearIntReciprocal(SmFloat floatV, SmFloat bound, bool useAbs, SmFloat& outRounded);
  bool tryApplyExactIntFloatOpFromFloatSide(
    ScalarExactKind kind,
    bool isMultiply,
    SmInt intSigned,
    SmUInt intUnsigned,
    SmFloat f,
    SmFloat r,
    EvalValue& outV);
  void scalarApplyReducedRationalPart(EvalValue::ScalarValue& s, bool imagPart, SmInt num,
                                          SmUInt den);
  void finishExactUIntSqrtOf(SmUInt radicandU, EvalValue& outV);
  void applySqrtScalarValue(const EvalValue::ScalarValue& sv, EvalValue& outV);
  bool tryApplySqrExactScalar(const EvalValue::ScalarValue& sv, EvalValue& outV);
  bool tryApplyHypotExactScalars(
    const EvalValue::ScalarValue& leftS,
    const EvalValue::ScalarValue& rightS,
    EvalValue& outV);
  bool tryRestoreExactUnsignedNthRoot(
    SmUInt baseU, SmFloat rootGuess, SmInt nRoot, EvalValue& outV);
  bool tryRestoreExactUnsignedIntPow(
    SmUInt baseU, SmFloat resultGuess, SmInt nExp, EvalValue& outV);
  bool tryApplyPowExactScalars(
    const EvalValue::ScalarValue& leftS,
    const EvalValue::ScalarValue& rightS,
    EvalValue& outV);
  bool tryApplyPowExactScalarsByKind(
    ScalarExactKind kind,
    SmInt valueSigned,
    SmUInt valueUnsigned,
    const EvalValue::ScalarValue& leftS,
    const EvalValue::ScalarValue& rightS,
    EvalValue& outV);
  EvalValue makeRationalReduced(SmInt num, SmUInt den);
  struct EvalContext;
  bool negateEvalValue(EvalContext& ctx, EvalValue& v);
  EvalValue applyAbsScalarValue(const EvalValue::ScalarValue& s);
  void exactCartesianComponentClear(ExactCartesianComponent& c);
  void exactCartesianComponentAssignFromSignedInt(ExactCartesianComponent& c, SmInt n);
  void exactCartesianComponentAssignFromSmUInt(ExactCartesianComponent& c, SmUInt u);
  bool tryExtractExactRealComponent(const EvalValue::ScalarValue& sv, ExactCartesianComponent& c);
  void setScalarFromExactCartesianComponent(EvalValue& v, const ExactCartesianComponent& c);
  int expandUnpackedArgs(const std::vector<EvalValue>& in, std::vector<EvalValue>& out);

#if SMARTMATH_TIME_VALUES
  SmInt timeTotalMsFromScalarValue(const EvalValue::ScalarValue& s);
#endif

#if SMARTMATH_COMPLEX_NUMBERS
  void scalarClearCartesianRenderExact(EvalValue::ScalarValue& s);
  bool tryGetExactImagSmIntStrict(const EvalValue::ScalarValue& s, SmInt& outI);
  void scalarApplyExactSmIntPart(EvalValue::ScalarValue& s, bool imagPart, SmInt n);
  bool tryExactCartesianComponentToSmInt(const ExactCartesianComponent& c, SmInt& outI);
  bool tryExtractExactCartesianComponent(bool isImag, const EvalValue::ScalarValue& sv,
                                              ExactCartesianComponent& c);
  bool tryNegateExactCartesianComponent(const ExactCartesianComponent& c, ExactCartesianComponent& outC);
  void setPureImaginaryFromMagnitudeScalar(EvalValue& outV, const EvalValue::ScalarValue& magSv);
  void complexCartesianBinary(SmFloat ar, SmFloat ai, SmFloat br, SmFloat bi, char op, SmFloat& outR,
                                   SmFloat& outI);
  bool tryExtractExactImagComponent(const EvalValue::ScalarValue& sv, ExactCartesianComponent& c);
  bool tryApplyExactCartesianBinaryOp(bool isAdd, const ExactCartesianComponent& a,
                                           const ExactCartesianComponent& b, ExactCartesianComponent& out);
  void scalarApplyExactImagFromCartesianComponent(EvalValue::ScalarValue& sv,
                                                       const ExactCartesianComponent& c);
  void setScalarComplexFromExactCartesian(EvalValue& v, const ExactCartesianComponent& re,
                                               const ExactCartesianComponent& im);
  bool tryNegateExactComplexScalar(const EvalValue::ScalarValue& sv, EvalValue& out);
#endif

  bool tryApplyRealScalarPowNegFractional(
    const EvalValue::ScalarValue& leftS,
    SmFloat p,
    EvalValue& outV);
  bool tryApplyScalarPowSpecialPaths(
    const EvalValue::ScalarValue& leftS,
    const EvalValue::ScalarValue& rightS,
    EvalValue& outV);
  EvalValue calcRoundingFn(BuiltinFunctionId id, const EvalValue::ScalarValue& s);
  /// Unary sqrt with optional complex principal branch (flag replaces MathParser session).
  EvalValue applyUnarySqrtEval(bool supportComplex, const EvalValue::ScalarValue& s);
  /// Defined in MathParser.cpp (always linked); complex-only branches use MathParserComplex.cpp helpers.
  bool tryUnaryComplexBuiltinSupport(
      bool supportComplex,
      BuiltinFunctionId id,
      const EvalValue::ScalarValue& sv,
      EvalValue& out);
#if SMARTMATH_COMPLEX_NUMBERS
  bool applyUnaryComplexMathOverlay(
      bool supportComplex,
      BuiltinFunctionId id,
      const EvalValue::ScalarValue& sv,
      bool& trigOutOfRange,
      bool& realUnaryOk,
      EvalValue& outV);
#endif
  EvalValue applyUnaryBuiltin(
      bool supportComplex,
      BuiltinFunctionId id,
      const EvalValue::ScalarValue& sv,
      bool& trigOutOfRange,
      bool& realUnaryOk);

#if SMARTMATH_COMPLEX_NUMBERS
  bool tryRefinePowPrincipalToExactScalarResult(
    const EvalValue::ScalarValue& leftS,
    const EvalValue::ScalarValue& rightS,
    SmFloat powR,
    SmFloat powI,
    EvalValue& outV);
  bool tryVerifyComplexCartesianSquareExact(
    SmInt rootR, SmInt rootI, SmInt expR, SmInt expI);
  bool tryRefineSqrtPrincipalToExactComplex(
    const EvalValue::ScalarValue& inS,
    SmFloat sqrtR,
    SmFloat sqrtI,
    EvalValue& outV);
  EvalValue applySqrtComplexPrincipalUnary(const EvalValue::ScalarValue& inS);
  bool complexNeedsPrincipalNegRealPow(SmFloat ar, SmFloat ai, SmFloat br, SmFloat bi);
  EvalValue setScalarComplexFromEvalRealImagParts(const EvalValue& rePart, const EvalValue& imPart);
  bool tryApplyExactComplexCartesianBinary(const EvalValue::ScalarValue& leftS,
                                                const EvalValue::ScalarValue& rightS, char op,
                                                EvalValue& outV);
  void applyComplexCaretPrincipalEval(
      const EvalValue::ScalarValue& lv,
      const EvalValue::ScalarValue& rv,
      EvalValue& outS);
  bool tryApplyComplexBinaryScalars(
      const EvalValue::ScalarValue& lv,
      const EvalValue::ScalarValue& rv,
      char op,
      EvalValue& outS,
      bool supportComplexNumbers);
  bool tryFoldExactComplexCartesian(const std::vector<EvalValue>& args, char op, EvalValue& out);
  bool tryAvgExactComplexFromSum(const EvalValue& sumV, std::size_t itemCount, EvalValue& out);
  bool complexUnaryTrigCartesian(BuiltinFunctionId id, SmFloat ar, SmFloat ai, SmFloat& outR, SmFloat& outI);
  void scalarSplitCartesianParts(const EvalValue::ScalarValue& sv, SmFloat ar, SmFloat ai,
                                 EvalValue::ScalarValue& re, EvalValue::ScalarValue& im);
  EvalValue calcRoundingFnCartesian(
    BuiltinFunctionId rid,
    const EvalValue::ScalarValue& sv,
    SmFloat ar,
    SmFloat ai);
#endif

#if SMARTMATH_FACTORINT
  void setFactorintTermValue(
    EvalValue::ScalarValue& sv,
    SmInt signedValueI,
    SmUInt valueU,
    bool hasUIntValue);
  void setFactorintPowerTerm(
    EvalValue::ScalarValue& sv,
    SmUInt baseU,
    int expV,
    SmInt signedValueI,
    SmUInt valueU,
    bool hasUIntValue);
  EvalValue builtinFactorint(
      EvalContext& ctx,
      const std::string& fnName,
      const std::vector<EvalValue>& args,
      bool supportComplex);
#endif

  std::string formatFloatFast(SmFloat v);
  std::string formatRationalParts(SmInt num, SmUInt den);
  bool tryFormatRationalScalar(const EvalValue::ScalarValue& sv, std::string& outText);
  std::string formatScalar(const EvalValue& v, RenderBase base, bool supportComplexNumbers);
  std::string valueToString(const EvalValue& v, RenderBase forcedBase, bool supportComplexNumbers);
  std::string valueToString(const EvalValue& v, bool supportComplexNumbers);

#if SMARTMATH_FACTORINT
  bool tryFormatIntPowerScalar(const EvalValue::ScalarValue& sv, std::string& outText);
#endif

#if SMARTMATH_COMPLEX_NUMBERS
  bool tryFormatComplexRationalScalar(const EvalValue::ScalarValue& sv, std::string& outText);
  std::string assembleComplexDecimalText(
    const std::string& rePart,
    const std::string& imagTail,
    bool negUnitImag,
    bool reZero);
  std::string formatComplexScalarValue(const EvalValue::ScalarValue& sv, bool supportComplexNumbers);
  std::string formatComplexScalarWithRenderBase(
    const EvalValue::ScalarValue& sv,
    RenderBase base,
    bool asUnsigned,
    bool supportComplexNumbers);
#endif

  enum class AggregateFoldMode : std::uint8_t { Real, Complex, Time };

  enum class CmpScalarIncompatiblePolicy {
    SetError,
    SortUniqueReturnOne,
    SortLess,
    SortGreater
  };

  bool scalarValueIsTime(const EvalValue::ScalarValue& s, bool supportTime);
  bool evalValueInvolvesTime(const EvalValue& v, bool supportTime);
#if SMARTMATH_TIME_VALUES
  /// 0 = outMs set (fits SmInt, or +/-inf saturated). 1 = finite above every time.
  /// -1 = finite below every time. 2 = NaN (outMs unchanged).
  int scalarMsForCompare(const EvalValue::ScalarValue& sv, SmInt& outMs, bool supportTime);
#endif

  enum class BuiltinCategory : std::uint8_t {
    Rand,
    ScalarBinary,
    BaseFormat,
    Pow,
    UnaryMath,
    DegRad,
    Aggregate,
    ArrayTransform,
    Repeat,
    Range,
    Sortby,
    Ratio,
    Factorial,
    Factorint,
    Mod,
    TimeUnit,
    PolarCart,
    Log,
    Filter,
    Iif,
    IsInstance,
    Unknown,
  };

  enum class UnaryScalarKind : std::uint8_t {
    None,
    PrimaryTrig,
    InverseTrig,
    HyperbolicTrig,
    InverseHyperbolicTrig,
    Exp,
    Ln,
    Log10,
    Sqrt,
    Sqr,
    Rounding,
    Frac,
    Abs,
    Sign,
    Deg,
    Rad,
  };

  enum class OperatorNameId {
    Not = 0,
    And,
    Or,
    Count
  };

  enum class BuiltinHintKind {
    None = 0,
    EmptyPar,
    MinMax,
    DotDotDot,
    ValuePower,
    YX,
    Angle,
    Value,
    ValueBase,
    N,
    ValueDivisor,
    ValueMinMax,
    XY,
    AB,
    XN,
    X,
    StartStopStep,
    ArrayFunc,
    Iif,
    IsInstance
  };

  enum class BuiltinFlags : unsigned {
    None = 0,
    Unary = 1u << 0,
    Format = 1u << 1,
    IntegerOnly = 1u << 2,
    NonCalculating = 1u << 3,
    FiniteRequired = 1u << 4,
    TrailingFormatter = 1u << 5,
  };

  constexpr BuiltinFlags operator|(BuiltinFlags a, BuiltinFlags b) noexcept {
    return static_cast<BuiltinFlags>(static_cast<unsigned>(a) | static_cast<unsigned>(b));
  }

  struct BuiltinMetaRow {
    BuiltinFlags flags;
    std::uint8_t minArgs;
    std::uint8_t maxArgs;
    BuiltinHintKind hintKind;
    BuiltinCategory category;
  };

#if SMARTMATH_LAMBDA_FUNCTIONS
  enum class LambdaBodyStop {
    WrappedParenClose,
    ArgDelim,
    TopLevelSemicolonOrEof
  };
#endif

  enum class ParseErrorId : std::uint8_t {
    UnexpectedComma,
    IndexingRequiresArray,
    MissingIndex,
    ArrayIndexMustBeScalar,
    ArrayIndexMustBeInteger,
    ArrayIndexOutOfRange,
    MissingClosingBracket,
    MissingClosingParenthesis,
    MismatchedClosingParenthesis,
    MismatchedClosingBracket,
    MismatchedClosingBrace,
    BitwiseIntegerOperands,
    ModuloIntegerOperands,
    IncompatibleOperands,
    InvalidHexLiteral,
    InvalidBinaryLiteral,
    InvalidOctalLiteral,
    InternalUnaryOp,
    InternalBinaryOp,
    InternalEvalError,
    NumericErrorInPowerOperation,
    NumericErrorInExpression,
    UserFunctionCallStackOverflow,
    MaxEvaluationDepthReached,
    InvalidNumericLiteral,
    PercentageRequiresScalarValue,
    InternalAggregateBuiltin,
    InternalScalarBinaryBuiltin,
    InternalUnaryMathBuiltin,
    UnexpectedTokenAfterExpression,
    ScalarOnlyExpressionEncounteredNon,
    ParseFailed,
    UnexpectedToken,
    UnexpectedInput,
    CannotAssignToArraySlice,
    UnexpectedColon,
    Count,
  };

  enum class CallErrorId : std::uint8_t {
    Numeric,
    AtLeastN,
    ExactCount,
    ScalarValues,
    IntegerValues,
    ScalarMinMax,
    NonNegativeInteger,
    PositiveInteger,
    RangeStepZero,
    TooManyValues,
  };

  struct AstStatement;

  struct UserFunction {
    std::string name;
    std::vector<std::string> params;
    std::string expr;
    std::vector<AstStatement> compiledProgram;
  };

  struct Expr {
    enum class Tag {
      Literal,
      Variable,
      Unary,
      Binary,
      Call,
      Index,
      Slice,
      ArrayOrParens,
      PostfixPercent,
      FunctionRef,
      TypeName
    };

    enum class BinaryOp {
      None = 0,
      LogicalOr,
      LogicalAnd,
      Modulo,
      BitAnd,
      BitOr,
      BitXor,
      ShiftLeft,
      ShiftRight,
      CmpLt,
      CmpGt,
      CmpLe,
      CmpGe,
      CmpEq,
      CmpNe,
      Add,
      Sub,
      Mul,
      Div,
      Pow
    };

    Tag tag = Tag::Literal;
    EvalValue literalValue{};
    std::string name;
    BuiltinFunctionId builtinFunctionId = BuiltinFunctionId::Count;
    const EvalValue* boundVariable = nullptr;
    BinaryOp binaryOp = BinaryOp::None;
    bool rhsIsDirectPostfixPercent = false;
    char unaryOp = 0;
    std::unique_ptr<Expr> child;
    std::unique_ptr<Expr> left;
    std::unique_ptr<Expr> right;
    std::vector<std::unique_ptr<Expr>> elements;
    /** Copied onto FunctionRef / InlineLambda EvalValues for sortby/filter remap. */
    int unaryFuncErrorCol = 0;
    int unaryFuncBodyErrorCol = 0;

    Expr() = default;
    ~Expr();
    Expr(const Expr&) = delete;
    Expr& operator=(const Expr&) = delete;
    Expr(Expr&&) noexcept = default;
    Expr& operator=(Expr&&) noexcept = default;
  };

  struct AstStatement {
    enum class Kind { FunDef, Assign, IndexAssign, Expr };
    Kind kind = Kind::Expr;
    UserFunction fun;
    std::string assignName;
    std::unique_ptr<Expr> expr;
    /// Bracket of an ``IndexAssign``: ``Index`` (right is the index) or ``Slice``.
    std::unique_ptr<Expr> indexExpr;
  };

  /// One compiled expression. Shared by every copy of the lambda value that came from this check.
  struct BoundProgram {
    std::vector<AstStatement> statements;
  };

  struct EvalContext {
    const char* p = nullptr;
    const char* start = nullptr;
    std::string sourceExpr;
    /// Snapshot of ``sourceExpr`` taken at the first lambda capture. Spans point here, not at the live string.
    std::shared_ptr<const std::string> sourceKeep;
    const char* sourceKeepBase = nullptr;
    std::size_t sourceKeepSize = 0;
    void freezeSourceKeep();
    /// False when ``begin``/``end`` are outside the frozen source. Caller then owns a private copy.
    bool captureSpan(const char* begin, const char* end, LambdaBodyRef& out) const;
    /**
     * When true, ``fail()`` may append ``at col`` (root / top-level input). Nested body
     * parses set this false so errors stay bare until remapped onto the root (Basic parity).
     */
    bool isRootInputExpr = true;
    bool parseError = false;
    std::string errorText;
    int evalDepth = 0;
    /** Nested ``parseExpression`` depth; capped so deep nests fail before native stack overflow. */
    int parseDepth = 0;
    /**
     * Soft-cap override copied from the owning ``MathParser`` (0 = production default).
     * Instance-scoped so parallel parsers do not share test overrides.
     */
    int maxEvalDepthOverride = 0;
    /** Native ``evalExpr`` recursion depth; capped independently of soft-cap override. */
    int osEvalRecursion = 0;
    /**
     * When true, nested inline-lambda syntax checks enqueue into ``deferredLambdaSyntaxQueue``
     * instead of OS-recursing (Basic ``syntaxCheckDeferNestedLambdas`` parity).
     */
    bool deferNestedLambdaSyntaxCheck = false;
    struct DeferredLambdaSyntaxCheck {
      std::vector<std::string> params;
      LambdaBodyRef body;
      std::vector<std::string> enclosingBoundNames;
      /// Lambda value inside the parent AST. Null when the check only reports errors.
      EvalValue* slot = nullptr;
    };
    /** Non-owning; set only while a parent lambda syntax-check is draining nested bodies. */
    std::vector<DeferredLambdaSyntaxCheck>* deferredLambdaSyntaxQueue = nullptr;
    /** Nesting depth of ``[...]`` while parsing; suppresses colon-time literals so ``a[1:30]`` is a slice. */
    int arrayIndexBracketDepth = 0;
    /** Nesting depth of ``(...)`` and call parentheses. */
    int parenGroupDepth = 0;
    /** ``parenGroupDepth`` at each open ``[``; parentheses outside that ``[`` do not reopen time. */
    std::vector<int> parenGroupDepthAtBracketOpen;
    void enterArrayIndexBracket() {
      parenGroupDepthAtBracketOpen.push_back(parenGroupDepth);
      ++arrayIndexBracketDepth;
    }
    void leaveArrayIndexBracket() {
      if (arrayIndexBracketDepth > 0) {
        --arrayIndexBracketDepth;
      }
      if (!parenGroupDepthAtBracketOpen.empty()) {
        parenGroupDepthAtBracketOpen.pop_back();
      }
    }
    /** True when ``:`` is slice syntax: inside ``[...]`` and not inside a ``(`` opened after that ``[``. */
    bool colonIsSliceSyntax() const {
      if (arrayIndexBracketDepth <= 0) {
        return false;
      }
      if (parenGroupDepthAtBracketOpen.empty()) {
        return parenGroupDepth == 0;
      }
      return parenGroupDepth <= parenGroupDepthAtBracketOpen.back();
    }
    /** Collected like FreeBASIC (non-fatal until end of eval). */
    std::string unknownVarsText;
    std::string unknownFuncsText;
    /** This statement referenced an unknown variable or function. */
    bool referencedUnresolvedName = false;
    /** Params of UDFs seen earlier in the program currently being compiled (not yet in userFunctions_). */
    const std::unordered_map<std::string, std::vector<std::string>>* compilingUserFunctionParams = nullptr;
    /**
     * Names assigned earlier in the program currently being compiled.
     * Assignment drops a same-named user function, including one defined in a previous evaluation.
     */
    const std::unordered_set<std::string>* compilingAssignedVariableNames = nullptr;
    /** Shared stack for the current top-level evaluate(); null outside evaluate(). */
    std::vector<std::string>* userFunctionCallStack = nullptr;
    /** Set only while parsing a UDF body for definition validation. */
    const char* validatingUserFunctionName = nullptr;
    /**
     * Parameter names in scope while syntax-checking or compiling this body.
     * A bare parameter is a variable even when the same spelling is a builtin or a user function.
     * A nested lambda binds its own parameters for that check, the same as Basic's override list.
     */
    const std::vector<std::string>* boundBodyParamNames = nullptr;
    /** Set while evaluating an inline lambda body (e.g. sortby key). */
    // Path C: set when trailing ';' was stripped. Path B: *p == ';' in trySetMissingFunctionCallError.
    bool suppressBareFunctionTailHint = false;
    /**
     * When parsing a unary lambda or named key for sortby/filter: 1-based column of the
     * key expression body start in the root input (for remapping body-local errors), else 0.
     */
    int unaryFuncBodyErrorCol = 0;
    /** 1-based column of the key argument token itself (fallback remap). */
    int unaryFuncErrorCol = 0;
    /** Body-local 1-based column captured when an inline-lambda eval fails (Basic parity). */
    int unaryLambdaEvalBodyErrorCol = 0;

    /// First error wins. Later calls leave the existing text in place.
    void fail(const std::string& msg);
    void fail(ParseErrorId id);
    void failAtColumn(const std::string& msg, int col);
    void clearParseErrorForRemap();
    void failCall(CallErrorId id, const std::string& fnName, std::size_t n = 0, std::size_t given = 0);
    void failHint(const std::string& hintText);
    void failPrefixedLiteral(char prefixChar);
    void failRecursiveUserFunction(const std::string& fnName);
    /** ``max evaluation depth reached (N)`` or ``... (N): detail`` (UDF name / ``lambda``). */
    void failMaxEvaluationDepth();
    void failMaxEvaluationDepth(const std::string& detail);
    /** OS-recursion ceiling stays 96 even when the nest override is higher. */
    void failOsEvalRecursion();
    /** Parse-nest overflow: same as ``failMaxEvaluationDepth()`` then auto ``at col`` from ``p``. */
    void failMaxEvaluationDepthAtParsePosition();
    void failMissingClosingParenLike();
    void failMissingClosingBracketAfterIndex();
    /** Leftover after a complete expression: ``]`` is a mismatched bracket, ``)`` is after-expression. */
    void failLeftoverAfterExpression(ParseErrorId fallback);

    int currentParseErrorColumn() const;
  };

  bool rejectBuiltinArgsWithComplexImaginary(
      EvalContext& ctx,
      bool supportComplex,
      const std::vector<EvalValue>& args);

  bool cmpScalarValuesForCompare(
      EvalContext* ctx,
      const EvalValue::ScalarValue& sa,
      const EvalValue::ScalarValue& sb,
      int& cmpOut,
      CmpScalarIncompatiblePolicy policy,
      bool supportComplex,
      bool supportTime);

  bool scalarSortLess(
      const EvalValue::ScalarValue& a,
      const EvalValue::ScalarValue& b,
      bool supportComplex,
      bool supportTime);

  bool lexCompareEvalValuesWalk(
      EvalContext& ctx,
      const EvalValue& a,
      const EvalValue& b,
      int& cmpOut,
      CmpScalarIncompatiblePolicy policy,
      bool treatUnorderedNan,
      bool& unorderedNanHit,
      bool supportComplex,
      bool supportTime);
  bool tryLexicographicCompareEvalValues(
      EvalContext& ctx,
      const EvalValue& a,
      const EvalValue& b,
      int& cmpOut,
      CmpScalarIncompatiblePolicy policy,
      bool supportComplex,
      bool supportTime);
  bool tryEvalComparisonOp(
      EvalContext& ctx,
      Expr::BinaryOp op,
      const EvalValue& a,
      const EvalValue& b,
      EvalValue& out,
      bool supportComplex,
      bool supportTime);

#if SMARTMATH_TIME_VALUES
  bool rejectBinaryBuiltinTimeOperands(
      EvalContext& ctx,
      const EvalValue& left,
      const EvalValue& right,
      bool supportTime);
  bool rejectNumericBinaryPowWithTime(
      EvalContext& ctx,
      const EvalValue& left,
      const EvalValue& right,
      char op,
      bool supportTime);
  EvalValue evalValueFromTimeMs(BuiltinFunctionId id, SmInt ms);
  EvalValue mapTimeUnitOverArray(
      EvalContext& ctx,
      const std::string& fnName,
      BuiltinFunctionId id,
      const EvalValue& inV,
      bool supportTime);
  bool tryApplyTimeBinaryScalars(
      EvalContext& ctx,
      const EvalValue::ScalarValue& lv,
      const EvalValue::ScalarValue& rv,
      char op,
      EvalValue& outS,
      bool supportTime,
      bool supportComplex);
#endif

  std::string stripErrorLocationSuffix(const std::string& errFull);
  std::string buildErrorSnippet(const std::string& exprText, int col);
  std::string unaryFunctionFailureMessage(const std::string& innerMsg);
  int unaryBodyErrorColumn(
      int bodyStartCol, int bodyErrorCol, const std::string& msg, const std::string& rootExpr);
  /** Point ``ctx.p`` at the first occurrence of ``name`` in ``ctx.sourceExpr`` (error-path only). */
  void pointParseCursorAtName(EvalContext& ctx, const std::string& name);
  void applyUnaryBodyRemapFailure(
      EvalContext& ctx,
      int bodyStartCol,
      int bodyErrorCol,
      int funcColFallback,
      const std::string& errFull,
      bool clearExisting);
  void remapParseErrorToUnaryFuncColumn(EvalContext& ctx, const EvalValue& keyArg);

  struct CompiledProgramState {
    std::vector<AstStatement> program;
    /** Root input text used for remapping nested body errors during evaluate(). */
    std::string rootSourceExpr;
    bool ready = false;
    bool scalarOnly = false;
    bool hasAssignments = false;
    std::size_t boundVariablesVersion = static_cast<std::size_t>(-1);
  };
}  // namespace smartmath_internal
