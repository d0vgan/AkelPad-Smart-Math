#include "MathParser.hpp"
#include "MathParserInternal.hpp"

using smartmath_internal::gcdSmUInt;
using smartmath_internal::reduceSignedRational;
using smartmath_internal::isWithinExactIntFromFloatRange;
using smartmath_internal::tryExtractExactSmIntFromFloatStrict;
using smartmath_internal::tryExtractExactSmIntFromFloatForPromote;
using smartmath_internal::makeArrayFromScalars;
using smartmath_internal::makeArrayFromScalarValues;
using smartmath_internal::makeInlineLambdaValue;
using smartmath_internal::applyUnaryBodyRemapFailure;
using smartmath_internal::pointParseCursorAtName;
using smartmath_internal::remapParseErrorToUnaryFuncColumn;
using smartmath_internal::stripErrorLocationSuffix;
using smartmath_internal::unaryBodyErrorColumn;
using smartmath_internal::makeScalar;
using smartmath_internal::makeScalarInt;
using smartmath_internal::makeScalarMaybeExact;
using smartmath_internal::makeScalarSmUInt;
using smartmath_internal::makeScalarSmUIntPreferInt;
using smartmath_internal::scalarClearImaginary;
using smartmath_internal::tryApplyRealScalarPowNegFractional;
using smartmath_internal::tryApplyScalarPowSpecialPaths;
using smartmath_internal::calcRoundingFn;
using smartmath_internal::nearlyInt;
using smartmath_internal::parseSmUIntFromFloat;
using smartmath_internal::tryGetExactSignedIntFromScalarPolicy;
using smartmath_internal::tryGetExactSignedIntFromScalar;
using smartmath_internal::tryGetExactSignedIntNoSmUIntWrapFromScalar;
using smartmath_internal::scalarHasExactIntegerPayload;
using smartmath_internal::tryMulExactSmIntSquare;
using smartmath_internal::tryGetExactSignedIntNoSmUIntWrapScalarStrict;
using smartmath_internal::ArrayIndexIntKind;
using smartmath_internal::classifyArrayIndexInt;
using smartmath_internal::normalizePythonSliceBounds;
using smartmath_internal::estimateSliceItemCount;
using smartmath_internal::tryResolveArrayIndex;
using smartmath_internal::tryGetExactNonNegativeSmUIntFromScalar;
using smartmath_internal::tryGetSignedIntFromScalar;
using smartmath_internal::tryGetExactSignMagnitudeFromScalar;
using smartmath_internal::makeScalarFromSignMagnitude;
using smartmath_internal::FloatModuloStatus;
using smartmath_internal::tryApplyFloatModulo;
using smartmath_internal::uintMagnitudeOfSmInt;
using smartmath_internal::smIntFromNegatedMagnitude;
using smartmath_internal::tryGetBothExactSignedIntNoSmUIntWrapFromScalars;
using smartmath_internal::tryGetBothExactNonNegativeSmUIntFromScalars;
using smartmath_internal::tryShiftLeftSmUIntExactOrMaybe;
using smartmath_internal::tryQuotExactSmInt;
using smartmath_internal::tryMulSmUIntChecked;
using smartmath_internal::tryPowSmUIntChecked;
using smartmath_internal::passExactAbsFloatFactorGates;
using smartmath_internal::getExactRoundedIntFromFloatResult;
using smartmath_internal::verifyExactIntFloatOpResidue;
using smartmath_internal::verifyExactIntFloatOpCrossMultiply;
using smartmath_internal::tryPromoteExactIntFromFloatOp;
using smartmath_internal::tryNearIntReciprocal;
using smartmath_internal::tryApplyExactIntFloatOpFromFloatSide;
using smartmath_internal::finishExactUIntSqrtOf;
using smartmath_internal::tryRestoreExactUnsignedNthRoot;
using smartmath_internal::tryRestoreExactUnsignedIntPow;
using smartmath_internal::scalarApplyReducedRationalPart;
using smartmath_internal::applySqrtScalarValue;
using smartmath_internal::tryApplySqrExactScalar;
using smartmath_internal::tryApplyHypotExactScalars;
using smartmath_internal::tryApplyPowExactScalars;
using smartmath_internal::tryApplyPowExactScalarsByKind;
using smartmath_internal::makeRationalReduced;
using smartmath_internal::negateEvalValue;
using smartmath_internal::applyAbsScalarValue;
using smartmath_internal::exactCartesianComponentClear;
using smartmath_internal::exactCartesianComponentAssignFromSignedInt;
using smartmath_internal::exactCartesianComponentAssignFromSmUInt;
using smartmath_internal::tryExtractExactRealComponent;
using smartmath_internal::setScalarFromExactCartesianComponent;
using smartmath_internal::expandUnpackedArgs;
using smartmath_internal::toRawResult;
using smartmath_internal::valueToString;

#if SMARTMATH_TIME_VALUES
using smartmath_internal::makeScalarTimeMs;
using smartmath_internal::timeTotalMsFromScalarValue;
using smartmath_internal::scalarMsForCompare;
#endif
using smartmath_internal::CmpScalarIncompatiblePolicy;
using smartmath_internal::scalarValueIsTime;
using smartmath_internal::evalValueInvolvesTime;
using smartmath_internal::cmpScalarValuesForCompare;
using smartmath_internal::scalarSortLess;
using smartmath_internal::lexCompareEvalValuesWalk;
using smartmath_internal::tryLexicographicCompareEvalValues;
using smartmath_internal::tryEvalComparisonOp;
#if SMARTMATH_TIME_VALUES
using smartmath_internal::rejectBinaryBuiltinTimeOperands;
using smartmath_internal::rejectNumericBinaryPowWithTime;
using smartmath_internal::evalValueFromTimeMs;
using smartmath_internal::mapTimeUnitOverArray;
using smartmath_internal::tryApplyTimeBinaryScalars;
#endif

#if SMARTMATH_COMPLEX_NUMBERS
using smartmath_internal::scalarClearCartesianRenderExact;
using smartmath_internal::tryGetExactImagSmIntStrict;
using smartmath_internal::scalarApplyExactSmIntPart;
using smartmath_internal::tryExactCartesianComponentToSmInt;
using smartmath_internal::tryExtractExactCartesianComponent;
using smartmath_internal::tryNegateExactCartesianComponent;
using smartmath_internal::setPureImaginaryFromMagnitudeScalar;
using smartmath_internal::makeImaginaryUnit;
using smartmath_internal::makeScalarComplexFromFloats;
using smartmath_internal::tryApplyComplexBinaryScalars;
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
#endif

#include <algorithm>
#include <cassert>
#include <cmath>
#include <cctype>
#include <cstdio>
#include <cstring>
#include <cstdlib>
#include <limits>
#include <numeric>
#include <unordered_set>
#include <utility>

#define BF smartmath_internal::BuiltinFlags
#define BHK smartmath_internal::BuiltinHintKind
#define BC smartmath_internal::BuiltinCategory

// Numeric type configuration (cpp/MathParserTypes.hpp): every width-specific type and limit comes from here.
using smartmath::SmFloat;
using smartmath::SmInt;
using smartmath::SmUInt;
using smartmath::isFloatInSmIntRange;
using smartmath::isFloatInSmUIntRange;
using smartmath::kAcoshLogMin;
using smartmath::kFloatDisplayDigits;
using smartmath::kFloatMantDigits;
using smartmath::kFloatSmIntBound;
using smartmath::kFloatSmUIntBound;
using smartmath::kHugeSentinel;
using smartmath::kHypotDirectMax;
using smartmath::kHypotDirectMin;
using smartmath::kIntBits;
using smartmath::kIntMax;
using smartmath::kIntMin;
using smartmath::kIntMinMag;
using smartmath::kLargeMagnitudeMin;
using smartmath::kMaxExactIntFromFloat;
using smartmath::kMaxFactorialArg;
using smartmath::kMaxPow10ExponentOfInt;
using smartmath::kMaxShift;
using smartmath::kRadixDigitBufLen;
using smartmath::kTolLost0;
using smartmath::kTolLost1;
using smartmath::kTolLost2;
using smartmath::kTolLost3;
using smartmath::kTolLost6;
using smartmath::kUIntDigits10;
using smartmath::kUIntMax;
using smartmath::factorialInt;
using smartmath::pow10SmUInt;
using smartmath::tryRoundFloatToSmInt;
using smartmath::tryRoundFloatToSmUInt;
using smartmath_internal::isTrigRadiansInRange;
using smartmath_internal::calcSin;
using smartmath_internal::calcCos;
using smartmath_internal::calcTan;
using smartmath_internal::calcAtan2Basic;
using smartmath_internal::calcHypotBasic;
using smartmath_internal::fractionalPowerIsOddUnitRoot;
using smartmath_internal::fractionalPowerResolveRootDegree;
using smartmath_internal::tryGetSmallIntegerExponent;
using smartmath_internal::factorialScalarFloatFromInt;
using smartmath_internal::scalarLoadCartesian;
using smartmath_internal::tryAddSmUIntChecked;
using smartmath_internal::tryAddSmIntChecked;
using smartmath_internal::trySubSmIntChecked;
using smartmath_internal::tryMulSmIntChecked;
using smartmath_internal::tryPowSmIntChecked;
using smartmath_internal::scalarFromScalarValue;
using smartmath_internal::tryNormalizeUnaryScalarInput;
using smartmath_internal::scalarRepairExactMetadata;
using smartmath_internal::tryPowVerifyRootExactValue;
#if SMARTMATH_COMPLEX_NUMBERS
using smartmath_internal::scalarHasNonzeroImaginaryPart;
using smartmath_internal::imagExactMetadataMatchesFloat;
using smartmath_internal::isComplexUnaryTrigBuiltin;
using smartmath_internal::scalarPrincipalLnCartesian;
using smartmath_internal::complexMultiply;
using smartmath_internal::complexDivide;
using smartmath_internal::complexPowPrincipal;
using smartmath_internal::complexExpCartesian;
using smartmath_internal::complexPrincipalSqrt;
using smartmath_internal::complexGamma;
#endif

namespace {

constexpr SmFloat K_UNIT_ROOT_EXPONENT_TOL = kTolLost0;
constexpr SmFloat K_HYPOT_DIRECT_MAX = kHypotDirectMax;
constexpr SmFloat K_HYPOT_DIRECT_MIN = kHypotDirectMin;
using smartmath_internal::kPi;
using smartmath_internal::kHalfPi;
using smartmath_internal::kQuarterPi;
using smartmath_internal::kSqrtTwoPi;
using smartmath_internal::kInvLn10;
constexpr SmFloat kTrigMaxAbsRadians = kMaxExactIntFromFloat;  // 2^mantissa (2^53 for binary64)
// Bound-body / expression-nest soft cap on the heap nest stack. Mirrored in Basic
// as BOUND_EVAL_DEPTH_MAX. Production default 96; tests may raise via per-parser override.
constexpr int kMaxEvalDepth = 96;
// Hard ceiling on native evalExpr recursion; never raised by soft-cap override.
constexpr int kMaxOsEvalRecursion = kMaxEvalDepth;

static int maxEvalDepthEffective(const smartmath_internal::EvalContext& ctx) {
  return ctx.maxEvalDepthOverride > 0 ? ctx.maxEvalDepthOverride : kMaxEvalDepth;
}

static void seedEvalDepthOverride(smartmath_internal::EvalContext& ctx, int overrideDepth) {
  ctx.maxEvalDepthOverride = overrideDepth > 0 ? overrideDepth : 0;
}
constexpr std::uint8_t kBuiltinArityUnbounded = 255;

using smartmath_internal::BuiltinFunctionId;
using smartmath_internal::UnaryScalarKind;

// Defined later in this TU; used by clamp / unique hash before the definition site.
int cmpRealScalars(const smartmath_internal::EvalValue::ScalarValue& sa,
                   const smartmath_internal::EvalValue::ScalarValue& sb);

const smartmath_internal::BuiltinMetaRow kBuiltinMeta[] = {
    { BF::NonCalculating, 0, 0, BHK::EmptyPar, BC::Rand },  // Rand
    { BF::FiniteRequired, 2, 2, BHK::MinMax, BC::ScalarBinary },  // Random
    { BF::Format | BF::NonCalculating | BF::TrailingFormatter, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::BaseFormat },  // Bin
    { BF::Format | BF::NonCalculating | BF::TrailingFormatter, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::BaseFormat },  // Hex
    { BF::Format | BF::NonCalculating | BF::TrailingFormatter, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::BaseFormat },  // Oct
    { BF::None, 2, 2, BHK::ValuePower, BC::Pow },  // Pow
    { BF::None, 2, 2, BHK::YX, BC::ScalarBinary },  // Atan2
    { BF::Unary, 1, 1, BHK::Angle, BC::UnaryMath },  // Sin
    { BF::Unary, 1, 1, BHK::Angle, BC::UnaryMath },  // Cos
    { BF::Unary, 1, 1, BHK::Angle, BC::UnaryMath },  // Tan
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Asin
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Acos
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Atan
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Sinh
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Cosh
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Tanh
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Acosh
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Asinh
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Atanh
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Exp
    { BF::None, 2, 2, BHK::ValueBase, BC::Log },  // Log
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Ln
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Log10
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Sqrt
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Sqr
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Int
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Frac
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Abs
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Floor
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Ceil
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Trunc
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Round
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Sign
    { BF::TrailingFormatter, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::DegRad },  // Deg
    { BF::TrailingFormatter, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::DegRad },  // Rad
    { BF::None, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::Aggregate },  // Sum
    { BF::None, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::Aggregate },  // Median
    { BF::None, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::Aggregate },  // Variance
    { BF::None, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::Aggregate },  // Stddev
    { BF::NonCalculating, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::ArrayTransform },  // Sort
    { BF::NonCalculating, 2, 2, BHK::ArrayFunc, BC::Sortby },  // Sortby
    { BF::Unary, 1, 1, BHK::Value, BC::Ratio },  // Ratio
    { BF::NonCalculating, 2, 3, BHK::StartStopStep, BC::Range },  // Range
    { BF::NonCalculating, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::ArrayTransform },  // Reverse
    { BF::NonCalculating, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::ArrayTransform },  // Unique
    { BF::NonCalculating, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::ArrayTransform },  // Unpack
    { BF::NonCalculating, 0, kBuiltinArityUnbounded, BHK::DotDotDot, BC::ArrayTransform },  // Flat
    { BF::NonCalculating, 2, 2, BHK::XN, BC::Repeat },  // Repeat
    { BF::NonCalculating, 0, kBuiltinArityUnbounded, BHK::X, BC::ArrayTransform },  // Len
    { BF::Unary | BF::IntegerOnly, 1, 1, BHK::N, BC::Factorial },  // Fact
#if SMARTMATH_FACTORINT
    { BF::Unary | BF::IntegerOnly, 1, 1, BHK::N, BC::Factorint },  // Factorint
#endif
    { BF::None, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::Aggregate },  // Avg
    { BF::None, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::Aggregate },  // Mean
    { BF::None, 2, 2, BHK::ValueDivisor, BC::Mod },  // Mod
    { BF::None, 3, 3, BHK::ValueMinMax, BC::ScalarBinary },  // Clamp
    { BF::None, 2, 2, BHK::XY, BC::ScalarBinary },  // Hypot
    { BF::IntegerOnly, 2, 2, BHK::AB, BC::ScalarBinary },  // Gcd
    { BF::IntegerOnly, 2, 2, BHK::AB, BC::ScalarBinary },  // Lcm
    { BF::IntegerOnly, 2, 2, BHK::AB, BC::ScalarBinary },  // Ncr
    { BF::IntegerOnly, 2, 2, BHK::AB, BC::ScalarBinary },  // Npr
    { BF::None, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::Aggregate },  // Product
    { BF::None, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::Aggregate },  // Min
    { BF::None, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::Aggregate },  // Max
    { BF::Format | BF::NonCalculating | BF::TrailingFormatter, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::BaseFormat },  // Uhex
    { BF::Format | BF::NonCalculating | BF::TrailingFormatter, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::BaseFormat },  // Uoct
    { BF::Format | BF::NonCalculating | BF::TrailingFormatter, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::BaseFormat },  // Ubin
    { BF::None, 1, 1, BHK::Value, BC::TimeUnit },  // Milliseconds
    { BF::None, 1, 1, BHK::Value, BC::TimeUnit },  // Seconds
    { BF::None, 1, 1, BHK::Value, BC::TimeUnit },  // Minutes
    { BF::None, 1, 1, BHK::Value, BC::TimeUnit },  // Hours
    { BF::None, 1, 1, BHK::Value, BC::TimeUnit },  // Days
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Real
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Imag
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Phase
    { BF::Unary, 1, 1, BHK::Value, BC::PolarCart },  // Polar
    { BF::None, 1, 2, BHK::Value, BC::PolarCart },  // Cart
    { BF::Unary, 1, 1, BHK::Value, BC::UnaryMath },  // Conj
    { BF::NonCalculating, 2, 2, BHK::ArrayFunc, BC::Filter },  // Filter
    { BF::None, 3, 3, BHK::Iif, BC::Iif },  // Iif
    { BF::None, 2, 2, BHK::IsInstance, BC::IsInstance },  // IsInstance
    { BF::Format | BF::NonCalculating | BF::TrailingFormatter, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::BaseFormat },  // Dec
    { BF::Format | BF::NonCalculating | BF::TrailingFormatter, 1, kBuiltinArityUnbounded, BHK::DotDotDot, BC::BaseFormat },  // Udec
};
#undef BC
#undef BHK
#undef BF

static_assert(
  sizeof(kBuiltinMeta) / sizeof(kBuiltinMeta[0]) ==
    static_cast<std::size_t>(BuiltinFunctionId::Count),
  "kBuiltinMeta size mismatch");

constexpr UnaryScalarKind kUnaryScalarKind[static_cast<std::size_t>(BuiltinFunctionId::Count)] = {
  /* Rand..Atan2 */ UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None,
  UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None,
  /* Sin..Tan */ UnaryScalarKind::PrimaryTrig, UnaryScalarKind::PrimaryTrig, UnaryScalarKind::PrimaryTrig,
  /* Asin..Atan */ UnaryScalarKind::InverseTrig, UnaryScalarKind::InverseTrig, UnaryScalarKind::InverseTrig,
  /* Sinh..Tanh */ UnaryScalarKind::HyperbolicTrig, UnaryScalarKind::HyperbolicTrig, UnaryScalarKind::HyperbolicTrig,
  /* Acosh..Atanh */ UnaryScalarKind::InverseHyperbolicTrig, UnaryScalarKind::InverseHyperbolicTrig, UnaryScalarKind::InverseHyperbolicTrig,
  /* Exp */ UnaryScalarKind::Exp,
  /* Log */ UnaryScalarKind::None,
  /* Ln Log10 Sqrt Sqr */ UnaryScalarKind::Ln, UnaryScalarKind::Log10, UnaryScalarKind::Sqrt, UnaryScalarKind::Sqr,
  /* Int Frac Abs */ UnaryScalarKind::Rounding, UnaryScalarKind::Frac, UnaryScalarKind::Abs,
  /* Floor Ceil Trunc Round */ UnaryScalarKind::Rounding, UnaryScalarKind::Rounding, UnaryScalarKind::Rounding, UnaryScalarKind::Rounding,
  /* Sign Deg Rad */ UnaryScalarKind::Sign, UnaryScalarKind::Deg, UnaryScalarKind::Rad,
  /* Sum..Len (14) */ UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None,
  UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None,
  UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None,
  UnaryScalarKind::None, UnaryScalarKind::None,
  /* Fact */ UnaryScalarKind::None,
#if SMARTMATH_FACTORINT
  /* Factorint */ UnaryScalarKind::None,
#endif
  /* Avg..Conj */ UnaryScalarKind::None, UnaryScalarKind::None,
  UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None,
  UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None,
  UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None,
  UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None,
  UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None,
  UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None, UnaryScalarKind::None,
  /* Filter */ UnaryScalarKind::None,
  /* Iif */ UnaryScalarKind::None,
  /* IsInstance */ UnaryScalarKind::None,
  /* Dec Udec */ UnaryScalarKind::None, UnaryScalarKind::None,
};

static_assert(
  sizeof(kUnaryScalarKind) / sizeof(kUnaryScalarKind[0]) ==
    static_cast<std::size_t>(BuiltinFunctionId::Count),
  "kUnaryScalarKind size mismatch");

const char* parserSpaceEmptyPtr() {
  static const char kEmpty[] = "";
  return kEmpty;
}

bool isParserSpaceByte(char c) {
  return c == ' ' || c == '\t' || c == '\r' || c == '\n';
}

const char* skipAsciiSpacesPtr(const char* p) {
  if (p == nullptr) {
    return parserSpaceEmptyPtr();
  }
  while (*p && isParserSpaceByte(*p)) {
    ++p;
  }
  return p;
}

bool localIsIdentStart(char c) {
  return std::isalpha(static_cast<unsigned char>(c)) || c == '_';
}

bool localIsIdentChar(char c) {
  return std::isalnum(static_cast<unsigned char>(c)) || c == '_';
}

const char* endOfIdentTokenPtr(const char* p) {
  if (p == nullptr) {
    return parserSpaceEmptyPtr();
  }
  if (!localIsIdentStart(*p)) {
    return p;
  }
  ++p;
  while (localIsIdentChar(*p)) {
    ++p;
  }
  return p;
}

bool peekIdentFollowedByChar(const char* p, char ch) {
  p = skipAsciiSpacesPtr(endOfIdentTokenPtr(p));
  return *p == ch;
}

// A parenthesized primary still needs the heap tower when the group is
// unmatched, or when it wraps a nested call/index/group and has no top-level
// infix or comma. ``((a) + (b))`` is ordinary recursive descent; parseNestTower
// still owns the nest-limit error.
bool parenGroupMayStartNestTower(const char* openParen) {
  const char* p = openParen + 1;
  int depth = 0;
  bool sawInnerNest = false;
  bool sawAtom = false;
  for (; *p != '\0'; ++p) {
    const char c = *p;
    if (c == ' ' || c == '\t' || c == '\r' || c == '\n') {
      continue;
    }
    if (c == '(' || c == '[') {
      sawInnerNest = true;
      sawAtom = true;
      ++depth;
      continue;
    }
    if (c == ')' || c == ']') {
      if (depth == 0) {
        return sawInnerNest;
      }
      --depth;
      continue;
    }
    if (depth == 0) {
      if (!sawAtom) {
        if (c == '+' || c == '-' || c == '~') {
          continue;
        }
      } else if (c == ',' || c == '+' || c == '-' || c == '*' || c == '/' || c == '%' ||
                 c == '&' || c == '|' || c == '^' || c == '<' || c == '>' || c == '=' ||
                 c == '!' || c == '~') {
        return false;
      }
      sawAtom = true;
    }
  }
  return true;
}

// Cheap reject in front of parseNestTower. False means this primary cannot
// be a single-child tower, so recursive descent can parse it unchanged.
bool primaryMayStartNestTower(const char* p) {
  if (p == nullptr) {
    return false;
  }
  p = skipAsciiSpacesPtr(p);
  if (*p == '(') {
    return parenGroupMayStartNestTower(p);
  }
  if (!localIsIdentStart(*p)) {
    return false;
  }
  p = skipAsciiSpacesPtr(endOfIdentTokenPtr(p));
  return *p == '(' || *p == '[';
}

bool peekIdentFollowedByAssignEquals(const char* p) {
  p = skipAsciiSpacesPtr(endOfIdentTokenPtr(p));
  return *p == '=' && p[1] != '=';
}

// ``name [ ... ] =`` at the start of a statement. The matching ``]`` closes the
// opening bracket; a following ``==`` stays a comparison.
bool peekIdentFollowedByIndexThenAssignEquals(const char* p) {
  p = skipAsciiSpacesPtr(endOfIdentTokenPtr(p));
  if (*p != '[') {
    return false;
  }
  int depth = 0;
  while (*p != '\0') {
    if (*p == '[') {
      ++depth;
    } else if (*p == ']') {
      --depth;
      if (depth == 0) {
        ++p;
        p = skipAsciiSpacesPtr(p);
        return *p == '=' && p[1] != '=';
      }
    }
    ++p;
  }
  return false;
}

#if SMARTMATH_LAMBDA_FUNCTIONS
bool peekUnwrappedLambdaParamsThenColon(const char* p) {
  p = skipAsciiSpacesPtr(p);
  if (!localIsIdentStart(*p)) {
    return false;
  }
  p = skipAsciiSpacesPtr(endOfIdentTokenPtr(p));
  while (*p == ',') {
    p = skipAsciiSpacesPtr(p + 1);
    if (!localIsIdentStart(*p)) {
      return false;
    }
    p = skipAsciiSpacesPtr(endOfIdentTokenPtr(p));
  }
  return *p == ':';
}

bool peekParenParamListThenColon(const char* p) {
  p = skipAsciiSpacesPtr(p);
  if (*p != '(') {
    return false;
  }
  p = skipAsciiSpacesPtr(p + 1);
  if (*p == ')') {
    p = skipAsciiSpacesPtr(p + 1);
    return *p == ':';
  }
  if (!localIsIdentStart(*p)) {
    return false;
  }
  for (;;) {
    p = skipAsciiSpacesPtr(endOfIdentTokenPtr(p));
    if (*p == ',') {
      p = skipAsciiSpacesPtr(p + 1);
      if (!localIsIdentStart(*p)) {
        return false;
      }
      continue;
    }
    if (*p == ')') {
      p = skipAsciiSpacesPtr(p + 1);
      return *p == ':';
    }
    return false;
  }
}

enum class LambdaRhsPeek { No, Yes, DepthExceeded };

LambdaRhsPeek peekRhsMayBeLambdaSyntaxAt(const char* p, int maxDepth) {
  // Iterative leading-'(' walk with the nest soft-cap (no native recursion).
  int depth = 0;
  for (;;) {
    p = skipAsciiSpacesPtr(p);
    if (*p != '(') {
      break;
    }
    // (x,y):body, ():body, or one extra grouping paren around those forms
    if (peekParenParamListThenColon(p)) {
      return LambdaRhsPeek::Yes;
    }
    ++depth;
    if (depth >= maxDepth) {
      return LambdaRhsPeek::DepthExceeded;
    }
    ++p;
  }
  // x:body, x,y:body, x,y,z:body
  return peekUnwrappedLambdaParamsThenColon(p) ? LambdaRhsPeek::Yes : LambdaRhsPeek::No;
}

// true = looks like lambda; false = not lambda. DepthExceeded fails ctx (check parseError).
bool peekRhsIsLambdaOrFail(smartmath_internal::EvalContext& ctx, const char* p) {
  const LambdaRhsPeek st = peekRhsMayBeLambdaSyntaxAt(p, maxEvalDepthEffective(ctx));
  if (st == LambdaRhsPeek::DepthExceeded) {
    ctx.failMaxEvaluationDepth();
    return false;
  }
  return st == LambdaRhsPeek::Yes;
}
#endif

constexpr const char* STR_NAN = "nan";
constexpr const char* STR_NEG_INF = "-inf";
constexpr const char* STR_INF = "inf";
constexpr const char* STR_HEX_DIGITS_LOWER = "0123456789abcdef";
constexpr const char* STR_HEX_DIGITS_UPPER = "0123456789ABCDEF";
constexpr const char* STR_COMMA = ", ";
constexpr const char* STR_PI = "pi";
constexpr const char* STR_E = "e";
constexpr const char* STR_I = "i";
constexpr const char* STR_ANS = "ans";
constexpr const char* STR_RAND = "rand";
constexpr const char* STR_RANDOM = "random";
constexpr const char* STR_BIN = "bin";
constexpr const char* STR_HEX = "hex";
constexpr const char* STR_OCT = "oct";
constexpr const char* STR_POW = "pow";
constexpr const char* STR_ATAN2 = "atan2";
constexpr const char* STR_SIN = "sin";
constexpr const char* STR_COS = "cos";
constexpr const char* STR_TAN = "tan";
constexpr const char* STR_ASIN = "asin";
constexpr const char* STR_ARCSIN = "arcsin";
constexpr const char* STR_ACOS = "acos";
constexpr const char* STR_ARCCOS = "arccos";
constexpr const char* STR_ATAN = "atan";
constexpr const char* STR_ARCTAN = "arctan";
constexpr const char* STR_SINH = "sinh";
constexpr const char* STR_COSH = "cosh";
constexpr const char* STR_TANH = "tanh";
constexpr const char* STR_ACOSH = "acosh";
constexpr const char* STR_ASINH = "asinh";
constexpr const char* STR_ATANH = "atanh";
constexpr const char* STR_EXP = "exp";
constexpr const char* STR_LOG = "log";
constexpr const char* STR_LN = "ln";
constexpr const char* STR_LOG10 = "log10";
constexpr const char* STR_SQRT = "sqrt";
constexpr const char* STR_SQR = "sqr";
constexpr const char* STR_INT = "int";
constexpr const char* STR_FRAC = "frac";
constexpr const char* STR_FRACT = "fract";
constexpr const char* STR_ABS = "abs";
constexpr const char* STR_FLOOR = "floor";
constexpr const char* STR_CEIL = "ceil";
constexpr const char* STR_TRUNC = "trunc";
constexpr const char* STR_ROUND = "round";
constexpr const char* STR_SIGN = "sign";
constexpr const char* STR_DEG = "deg";
constexpr const char* STR_RAD = "rad";
constexpr const char* STR_SUM = "sum";
constexpr const char* STR_MEDIAN = "median";
constexpr const char* STR_VARIANCE = "variance";
constexpr const char* STR_STDDEV = "stddev";
constexpr const char* STR_SORT = "sort";
constexpr const char* STR_SORTBY = "sortby";
constexpr const char* STR_FILTER = "filter";
constexpr const char* STR_IIF = "iif";
constexpr const char* STR_PAR_CONDITION_COMMA_TRUE_COMMA_FALSE = "(condition, expr_if_true, expr_if_false)";
constexpr const char* STR_ISINSTANCE = "isinstance";
constexpr const char* STR_PAR_VALUE_COMMA_TYPE = "(value, type)";
constexpr const char* STR_FLOAT = "float";
constexpr const char* STR_TIME = "time";
constexpr const char* STR_COMPLEX = "complex";
constexpr const char* STR_ARRAY = "array";
constexpr const char* STR_LIST = "list";
constexpr const char* STR_UNKNOWN_TYPE_NAME_COLON = "unknown type name: ";
constexpr const char* STR_PAR_EXPECTS_A_TYPE_NAME = "() expects a type name";
constexpr const char* STR_RATIO = "ratio";
constexpr const char* STR_RANGE = "range";
constexpr const char* STR_SORTED = "sorted";
constexpr const char* STR_SORTBY_EXPECTS_ONE_FUNCTION = "sortby expects exactly one function";
constexpr const char* STR_SORTBY_EXPECTS_UNARY_FUNCTION = "sortby expects a function that takes 1 parameter";
constexpr const char* STR_SORTBY_KEY_MUST_BE_SCALAR_OR_ARRAY = "sortby key function must return a scalar or an array";
constexpr const char* STR_FILTER_EXPECTS_ONE_FUNCTION = "filter expects exactly one function";
constexpr const char* STR_FILTER_EXPECTS_UNARY_FUNCTION = "filter expects a function that takes 1 parameter";
constexpr const char* STR_FILTER_PREDICATE_MUST_BE_SCALAR_OR_ARRAY = "filter predicate must return a scalar or an array";
constexpr const char* STR_PAR_ARRAY_COMMA_FUNC = "(array, func)";
constexpr SmFloat RATIO_APPROX_EPS = kTolLost1;
constexpr SmInt RATIO_MAX_DENOMINATOR = 10000000;
// Denominators, semiconvergent products (h * q) and 1 / RATIO_MAX_DENOMINATOR must be exact in SmInt and SmFloat.
static_assert(RATIO_MAX_DENOMINATOR < kIntMax / 8 && static_cast<SmFloat>(RATIO_MAX_DENOMINATOR) < kMaxExactIntFromFloat,
              "RATIO_MAX_DENOMINATOR must fit SmInt and be exact in SmFloat");
constexpr int RATIO_MAX_POWER10_EXP = kMaxPow10ExponentOfInt;
constexpr int RATIO_SEMICONV_LINEAR_THRESH = 64;
// Cap on continued-fraction terms; the denominator limit stops the expansion much earlier.
constexpr int RATIO_MAX_CF_TERMS = 64;
constexpr const char* STR_REVERSE = "reverse";
constexpr const char* STR_REVERSED = "reversed";
constexpr const char* STR_UNIQUE = "unique";
constexpr const char* STR_UNPACK = "unpack";
constexpr const char* STR_FLAT = "flat";
constexpr const char* STR_REPEAT = "repeat";
constexpr const char* STR_LEN = "len";
constexpr const char* STR_LENGTH = "length";
constexpr const char* STR_FACT = "fact";
#if SMARTMATH_FACTORINT
constexpr const char* STR_FACTORINT = "factorint";
#endif
constexpr const char* STR_FACTORIAL = "factorial";
constexpr const char* STR_AVG = "avg";
constexpr const char* STR_MEAN = "mean";
constexpr const char* STR_MOD = "mod";
constexpr const char* STR_CLAMP = "clamp";
constexpr const char* STR_HYPOT = "hypot";
constexpr const char* STR_GCD = "gcd";
constexpr const char* STR_LCM = "lcm";
constexpr const char* STR_NCR = "ncr";
constexpr const char* STR_NPR = "npr";
constexpr const char* STR_PRODUCT = "product";
constexpr const char* STR_PROD = "prod";
constexpr const char* STR_MIN = "min";
constexpr const char* STR_MAX = "max";
constexpr const char* STR_UHEX = "uhex";
constexpr const char* STR_UOCT = "uoct";
constexpr const char* STR_UBIN = "ubin";
constexpr const char* STR_DEC = "dec";
constexpr const char* STR_UDEC = "udec";
constexpr const char* STR_MILLISECONDS = "milliseconds";
constexpr const char* STR_SECONDS = "seconds";
constexpr const char* STR_MINUTES = "minutes";
constexpr const char* STR_HOURS = "hours";
constexpr const char* STR_DAYS = "days";
constexpr const char* STR_REAL = "real";
constexpr const char* STR_IMAG = "imag";
constexpr const char* STR_PHASE = "phase";
constexpr const char* STR_POLAR = "polar";
constexpr const char* STR_CART = "cart";
constexpr const char* STR_CONJ = "conj";
constexpr const char* STR_MILLISECOND = "millisecond";
constexpr const char* STR_SECOND = "second";
constexpr const char* STR_MINUTE = "minute";
constexpr const char* STR_HOUR = "hour";
constexpr const char* STR_DAY = "day";
constexpr const char* STR_NOT = "not";
constexpr const char* STR_AND = "and";
constexpr const char* STR_OR = "or";
constexpr const char* STR_HINT_PREFIX = "function: ";
constexpr const char* STR_PAR_EMPTY = "()";
constexpr const char* STR_PAR_MIN_COMMA_MAX = "(min, max)";
constexpr const char* STR_PAR_VALUE_COMMA_POWER = "(value, power)";
constexpr const char* STR_PAR_Y_COMMA_X = "(y, x)";
constexpr const char* STR_PAR_ANGLE = "(angle)";
constexpr const char* STR_PAR_VALUE = "(value)";
constexpr const char* STR_PAR_VALUE_COMMA_BASE = "(value, base)";
constexpr const char* STR_PAR_N = "(n)";
constexpr const char* STR_PAR_VALUE_COMMA_DIVISOR = "(value, divisor)";
constexpr const char* STR_PAR_VALUE_COMMA_MIN_COMMA_MAX = "(value, min, max)";
constexpr const char* STR_PAR_X_COMMA_Y = "(x, y)";
constexpr const char* STR_PAR_A_COMMA_B = "(a, b)";
constexpr const char* STR_PAR_N_COMMA_R = "(n, r)";
constexpr const char* STR_PAR_X_COMMA_N = "(x, n)";
constexpr const char* STR_PAR_X = "(x)";
constexpr const char* STR_PAR_START_COMMA_STOP_COMMA_STEP = "(start, stop [, step])";
constexpr const char* STR_PAR_STEP_MUST_NOT_BE_ZERO = "() step must not be zero";
constexpr const char* STR_PAR_PRODUCES_TOO_MANY_VALUES = "() produces too many values";
constexpr int BUILTIN_MAX_PRODUCED_ITEMS = 1000;
constexpr const char* STR_PAR_DOTDOTDOT = "(...)";
constexpr const char* STR_UNEXPECTED_TOKEN = "unexpected token";
constexpr const char* STR_INCOMPATIBLE_OPERANDS = "incompatible operands";
constexpr const char* STR_EXPLICIT_FLOAT_FRAC_SUFFIX = ".0";
constexpr const char* STR_PREFIX_HEX = "0x";
constexpr const char* STR_PREFIX_OCT = "0o";
constexpr const char* STR_PREFIX_BIN = "0b";
constexpr const char* STR_EMPTY_STATEMENT = "empty statement";
constexpr const char* STR_EXPRESSION_IS_TOO_LONG = "expression is too long";
constexpr std::size_t kParserMaxExprLen = 32760;
constexpr const char* STR_UNEXPECTED_COMMA = "unexpected comma";
constexpr const char* STR_UNEXPECTED_COLON = "unexpected colon";
constexpr const char* STR_MISSING_CLOSING_PARENTHESIS = "missing closing parenthesis";
constexpr const char* STR_INVALID_HEX_LITERAL = "invalid hex literal";
constexpr const char* STR_INVALID_BINARY_LITERAL = "invalid binary literal";
constexpr const char* STR_INVALID_OCTAL_LITERAL = "invalid octal literal";
constexpr const char* STR_INVALID_NUMERIC_LITERAL = "invalid numeric literal";
constexpr const char* STR_MISSING_INDEX = "missing index";
constexpr const char* STR_MISSING_CLOSING_BRACKET = "missing closing bracket";
constexpr const char* STR_MISMATCHED_CLOSING_PARENTHESIS = "mismatched closing parenthesis";
constexpr const char* STR_MISMATCHED_CLOSING_BRACKET = "mismatched closing bracket";
constexpr const char* STR_MISMATCHED_CLOSING_BRACE = "mismatched closing brace";
constexpr const char* STR_LT_EQ = "<=";
constexpr const char* STR_GT_EQ = ">=";
constexpr const char* STR_EQ_EQ = "==";
constexpr const char* STR_NOT_EQ = "!=";
constexpr const char* STR_LT_GT = "<>";
constexpr const char* STR_DUPLICATE_PARAMETER_NAME_COLON = "duplicate parameter name: ";
constexpr const char* STR_RESERVED_CONSTANT_NAME_COLON = "reserved constant name: ";
constexpr const char* STR_RESERVED_FUNCTION_NAME_COLON = "reserved function name: ";
constexpr const char* STR_RESERVED_FUNCTION_PARAM_NAME_COLON = "reserved function name can't be a param name: ";
constexpr const char* STR_RESERVED_BUILTIN_VARIABLE_NAME_COLON = "reserved built-in variable name: ";
constexpr const char* STR_RECURSIVE_USER_FUNCTION_CALL_COLON = "recursive function call: ";
constexpr const char* STR_UNEXPECTED_TOKEN_AFTER_EXPRESSION = "unexpected token after expression";
constexpr const char* STR_SCALAR_ONLY_EXPRESSION_ENCOUNTERED_NON = "scalar-only expression encountered non-scalar value";
constexpr const char* STR_BITWISE_OPERANDS_MUST_BE_INTEGER_VALUES = "bitwise operands must be integer values";
constexpr const char* STR_INTERNAL_UNARY_OP = "internal unary op";
constexpr const char* STR_MODULO_OPERANDS_MUST_BE_INTEGER_VALUES = "modulo operands must be integer values";
constexpr const char* STR_NUMERIC_ERROR_IN_POWER_OPERATION = "numeric error in power operation";
constexpr const char* STR_NUMERIC_ERROR_IN_EXPRESSION = "numeric error in expression";
constexpr const char* STR_INTERNAL_BINARY_OP = "internal binary op";
constexpr const char* STR_INTERNAL_EVAL_ERROR = "internal eval error";
constexpr const char* STR_PERCENTAGE_REQUIRES_SCALAR_VALUE = "percentage requires scalar value";
constexpr const char* STR_TIME_LITERAL_EMPTY_SEGMENT = "time literal: empty segment between colons";
constexpr const char* STR_TIME_LITERAL_INVALID_SEGMENT = "time literal: invalid segment";
constexpr const char* STR_TIME_LITERAL_VALUE_OUT_OF_RANGE = "time literal: value out of range";
constexpr const char* STR_TIME_COMPACT_EXPECTED_UNIT = "compact time literal: expected unit suffix";
constexpr const char* STR_TIME_COMPACT_UNIT_ORDER = "compact time literal: unit order or duplicate unit";
constexpr const char* STR_TIME_COMPACT_INVALID_SUFFIX = "compact time literal: invalid suffix";
constexpr const char* STR_TIME_NON_FINITE = "time value: non-finite operand";
constexpr const char* STR_TIME_ARRAY_MIXED = "time values cannot be mixed with non-time values";
constexpr const char* STR_TIME_EXPECTS_TIME_ARG = "() expects a time value";
constexpr const char* STR_INDEXING_REQUIRES_AN_ARRAY_VALUE = "indexing requires an array value";
constexpr const char* STR_ARRAY_INDEX_MUST_BE_A_SCALAR = "array index must be a scalar integer";
constexpr const char* STR_ARRAY_INDEX_MUST_BE_AN_INTEGER = "array index must be an integer";
constexpr const char* STR_ARRAY_INDEX_IS_OUT_OF_RANGE = "array index is out of range";
constexpr const char* STR_CANNOT_ASSIGN_TO_AN_ARRAY_SLICE = "cannot assign to an array slice";
constexpr const char* STR_SLICE_STEP_MUST_NOT_BE_ZERO = "slice step must not be zero";
constexpr const char* STR_PAR_EXPECTS_AT_LEAST = "() expects at least ";
constexpr const char* STR_ARGUMENT = " argument";
constexpr const char* STR_ARGUMENTS = " arguments";
constexpr const char* STR_INTERNAL_ERROR_IN_AGGREGATE_BUILTIN = "internal error in aggregate builtin";
constexpr const char* STR_PAR_EXPECTS_INTEGER_VALUES = "() expects integer values";
constexpr const char* STR_NUMERIC_ERROR_IN = "numeric error in ";
constexpr const char* STR_PAR = "()";
constexpr const char* STR_PAR_EXPECTS_SCALAR_MIN_SLASH = "() expects scalar min/max";
constexpr const char* STR_PAR_EXPECTS_SCALAR_VALUES = "() expects scalar values";
constexpr const char* STR_INTERNAL_ERROR_IN_SCALAR_BINARY_BUILTIN = "internal error in scalar binary builtin";
constexpr const char* STR_PAR_EXPECTS_A_NON_DASH = "() expects a non-negative integer";
constexpr const char* STR_PAR_EXPECTS_A_POSITIVE_INTEGER = "() expects a positive integer";
constexpr const char* STR_INTERNAL_ERROR_IN_UNARY_MATH_BUILTIN = "internal error in unary math builtin";
constexpr const char* STR_PAR_EXPECTS = "() expects ";
constexpr const char* STR_ARGUMENT_PAR_S = " argument(s)";
constexpr const char* STR_ARGUMENT_PAR_S_COMMA = " argument(s), ";
constexpr const char* STR_GIVEN = " given";
constexpr const char* STR_MAX_EVALUATION_DEPTH_REACHED = "max evaluation depth reached";
constexpr const char* STR_USER_FUNCTION_CALL_STACK_OVERFLOW = "function call stack overflow";
constexpr const char* STR_FAILED_TO_PARSE_USER_FUNCTION_BODY = "failed to parse user function body";
constexpr const char* STR_FUNCTION_BODY_IS_EMPTY = "function body is empty";
constexpr const char* STR_UNEXPECTED_INPUT = "unexpected characters";
constexpr const char* STR_PARSE_FAILED = "parse failed";
constexpr const char* STR_NOTHING_COMPILED_SEMICOLON_CALL_COMPILE_PAR = "nothing compiled; call compile() first";
constexpr const char* STR_UNKNOWN_VARIABLE_COLON = "unknown variable: ";
constexpr const char* STR_DEFINED = "defined ";
constexpr const char* STR_USER_DEFINED_FUNCTION_COLON = "user-defined function: ";
constexpr const char* STR_SEMICOLON_UNKNOWN_FUNCTION_COLON = "; unknown function: ";
constexpr const char* STR_UNKNOWN_FUNCTION_COLON = "unknown function: ";
constexpr const char* STR_INVALID_USER_FUNCTION_EXPRESSION = "invalid user function expression";
constexpr const char* STR_UNEXPECTED_CONTENT_AFTER_FUNCTION_DEFINITION = "unexpected content after function definition";

bool identAsciiEqualsLower(const std::string& body, std::size_t i0, std::size_t len, const std::string& bLower) {
  if (len != bLower.size()) {
    return false;
  }
  for (std::size_t k = 0; k < bLower.size(); ++k) {
    if (std::tolower(static_cast<unsigned char>(body[i0 + k])) != static_cast<unsigned char>(bLower[k])) {
      return false;
    }
  }
  return true;
}

bool udfBodyCallsDefinedFunction(const std::string& body, const std::string& fnNameLower) {
  if (fnNameLower.empty()) {
    return false;
  }
  const std::size_t n = body.size();
  std::size_t i = 0;
  while (i < n) {
    unsigned char ch = static_cast<unsigned char>(body[i]);
    const bool identStart = std::isalpha(ch) != 0 || ch == '_';
    if (!identStart) {
      ++i;
      continue;
    }
    const std::size_t i0 = i;
    ++i;
    while (i < n) {
      ch = static_cast<unsigned char>(body[i]);
      if (std::isalnum(ch) != 0 || ch == '_') {
        ++i;
      } else {
        break;
      }
    }
    if (identAsciiEqualsLower(body, i0, i - i0, fnNameLower)) {
      std::size_t j = i;
      while (j < n && isParserSpaceByte(body[j])) {
        ++j;
      }
      if (j < n && body[j] == '(') {
        return true;
      }
    }
  }
  return false;
}

// Uniform value in [0, 1) with a full mantissa: std::rand() yields only 15 bits on MSVC (RAND_MAX = 32767),
// and rand() / RAND_MAX can reach 1, which would let random(a, b) return b.
constexpr unsigned randMaxBitCount() {
  unsigned bits = 0;
  for (std::uintmax_t m = static_cast<std::uintmax_t>(RAND_MAX); m != 0; m >>= 1U) {
    ++bits;
  }
  return bits;
}

SmFloat randomUnitScalar() {
  using Acc = std::uintmax_t;
  constexpr unsigned kMantissaBits = static_cast<unsigned>(std::numeric_limits<SmFloat>::digits);
  constexpr unsigned kBitsPerDraw = randMaxBitCount();
  static_assert(kMantissaBits <= static_cast<unsigned>(std::numeric_limits<Acc>::digits),
                "randomUnitScalar accumulator is too narrow");
  constexpr Acc kDrawMask = (static_cast<Acc>(1) << kBitsPerDraw) - 1;
  Acc acc = 0;
  unsigned have = 0U;
  while (have < kMantissaBits) {
    const unsigned take = (kMantissaBits - have < kBitsPerDraw) ? (kMantissaBits - have) : kBitsPerDraw;
    const Acc draw = static_cast<Acc>(std::rand()) & kDrawMask;
    acc = (acc << take) | (draw >> (kBitsPerDraw - take));
    have += take;
  }
  return std::ldexp(static_cast<SmFloat>(acc), -static_cast<int>(kMantissaBits));
}

int parseDigitForRadix(char c, unsigned int radix) {
  int d = -1;
  if (c >= '0' && c <= '9') d = c - '0';
  else if (c >= 'a' && c <= 'f') d = 10 + (c - 'a');
  else if (c >= 'A' && c <= 'F') d = 10 + (c - 'A');
  if (d < 0 || static_cast<unsigned int>(d) >= radix) {
    return -1;
  }
  return d;
}

bool tryParsePrefixedSmUIntLiteral(const char* p, char prefixLower, unsigned int radix, const char*& outEnd, SmUInt& outValue) {
  if (p[0] != '0') {
    return false;
  }
  const char px = static_cast<char>(std::tolower(static_cast<unsigned char>(p[1])));
  if (px != prefixLower) {
    return false;
  }

  const char* cur = p + 2;
  SmUInt u = 0;
  int digits = 0;
  while (*cur) {
    const int d = parseDigitForRadix(*cur, radix);
    if (d < 0) {
      break;
    }
    const SmUInt ud = static_cast<SmUInt>(d);
    const SmUInt base = static_cast<SmUInt>(radix);
    if (u > ((kUIntMax - ud) / base)) {
      return false;
    }
    u = (u * base) + ud;
    ++cur;
    ++digits;
  }
  if (digits == 0) {
    return false;
  }
  outEnd = cur;
  outValue = u;
  return true;
}

// Helper: Convert a digit array to SmUInt with overflow checking
inline bool digitsToSmUInt(const unsigned char* digits, int digitCount, SmUInt& outValue) {
  SmUInt value = 0;
  for (int i = 0; i < digitCount; ++i) {
    const unsigned char digit = digits[i];
    if (value > (kUIntMax - digit) / 10u) {
      return false;
    }
    value = value * 10 + digit;
  }
  outValue = value;
  return true;
}

bool tryParseInputNumberAsInteger(const char* numStart, const char* numEnd, SmUInt& outValue) {

  if (!numStart || !numEnd || numStart >= numEnd) {
    return false;
  }

  const char* p = numStart;
  if (*p == '+') {
    ++p;
  }
  if (p >= numEnd || *p == '-') {
    return false;
  }

  constexpr int MaxDigits = 128;
  unsigned char digits[MaxDigits];
  int storedDigitCount = 0;
  int intDigitCount = 0;
  int fracDigits = 0;
  bool intPartStarted = false;
  bool hasDigit = false;

  while (p < numEnd && *p >= '0' && *p <= '9') {
    const int digit = *p - '0';
    hasDigit = true;
    if (digit != 0) {
      intPartStarted = true;
    }
    if (intPartStarted) {
      if (storedDigitCount < MaxDigits) {
        digits[storedDigitCount++] = static_cast<unsigned char>(digit);
      } else {
        return false;
      }
      ++intDigitCount;
    }
    ++p;
  }

  if (p < numEnd && *p == '.') {
    ++p;
    intPartStarted = true;
    while (p < numEnd && *p >= '0' && *p <= '9') {
      const int digit = *p - '0';
      hasDigit = true;
      if (storedDigitCount < MaxDigits) {
        digits[storedDigitCount++] = static_cast<unsigned char>(digit);
      } else if (digit != 0) {
        return false;
      }
      ++fracDigits;
      ++p;
    }
  }

  if (!hasDigit) {
    return false;
  }

  if (storedDigitCount == 0) {
    outValue = 0;
    return true;
  }

  int exponent = 0;
  bool exponentNegative = false;
  if (p < numEnd && (*p == 'e' || *p == 'E')) {
    ++p;
    if (p < numEnd && (*p == '+' || *p == '-')) {
      exponentNegative = (*p == '-');
      ++p;
    }
    if (p >= numEnd || *p < '0' || *p > '9') {
      return false;
    }

    int exponentDigits = 0;
    while (p < numEnd && *p >= '0' && *p <= '9') {
      const int digit = *p - '0';
      if (digit != 0 || exponentDigits != 0) {
        if (++exponentDigits > 2) {
          return false; // exponent is too large
        }
        exponent = exponent * 10 + digit;
      }
      ++p;
    }
    if (exponentNegative) {
      exponent = -exponent;
    }
  }

  if (p != numEnd) {
    return false;
  }

  const int significantDigits = intDigitCount + fracDigits;
  const int adjust = exponent - fracDigits;

  if (adjust >= 0) {
    if (significantDigits + adjust > kUIntDigits10) {
      return false;
    }

    SmUInt value = 0;
    if (!digitsToSmUInt(digits, storedDigitCount, value)) {
      return false;
    }

    if (adjust > 0) {
      if (value > kUIntMax / pow10SmUInt(adjust)) {
        return false;
      }
      value *= pow10SmUInt(adjust);
    }

    outValue = value;
    return true;
  }

  const int divisor = -adjust;
  if (divisor > storedDigitCount) {
    return false;
  }
  for (int i = storedDigitCount - divisor; i < storedDigitCount; ++i) {
    if (digits[i] != 0) {
      return false;
    }
  }

  const int resultDigitCount = storedDigitCount - divisor;
  if (resultDigitCount == 0) {
    outValue = 0;
    return true;
  }

  SmUInt value = 0;
  if (!digitsToSmUInt(digits, resultDigitCount, value)) {
    return false;
  }

  outValue = value;
  return true;
}

// Callers must not pass operands whose gcd is 2^63 (e.g. kIntMin with 0); use gcdSmUInt on magnitudes.
SmInt gcdSmInt(SmInt a, SmInt b) {
  return static_cast<SmInt>(gcdSmUInt(uintMagnitudeOfSmInt(a), uintMagnitudeOfSmInt(b)));
}

bool tryLcmSmUInt(SmUInt a, SmUInt b, SmUInt& out) {
  if (a == 0u || b == 0u) {
    out = 0u;
    return true;
  }
  const SmUInt g = gcdSmUInt(a, b);
  const SmUInt a1 = a / g;
  if (a1 > (kUIntMax / b)) {
    return false;
  }
  out = a1 * b;
  return true;
}

bool tryQuotExactSmUInt(SmUInt num, SmUInt den, SmUInt& quo) {
  if (den == 0u) {
    return false;
  }
  quo = num / den;
  SmUInt prod = 0;
  if (!tryMulSmUIntChecked(quo, den, prod)) {
    return false;
  }
  return prod == num;
}

bool tryComputeNprSmUInt(SmUInt n, SmUInt r, SmUInt& out) {
  if (r > n) return false;
  SmUInt acc = 1;
  for (SmUInt i = 0; i < r; ++i) {
    if (!tryMulSmUIntChecked(acc, n - i, acc)) return false;
  }
  out = acc;
  return true;
}

bool tryComputeNcrSmUInt(SmUInt n, SmUInt r, SmUInt& out) {
  if (r > n) return false;
  SmUInt rEff = r;
  if ((n - rEff) < rEff) rEff = (n - rEff);
  SmUInt acc = 1;
  for (SmUInt i = 1; i <= rEff; ++i) {
    SmUInt num = (n - rEff) + i;
    SmUInt den = i;
    const SmUInt g1 = gcdSmUInt(num, den);
    num /= g1;
    den /= g1;
    const SmUInt g2 = gcdSmUInt(acc, den);
    acc /= g2;
    den /= g2;
    if (den != 1u) return false;
    if (!tryMulSmUIntChecked(acc, num, acc)) return false;
  }
  out = acc;
  return true;
}

// n! as SmFloat for 0 <= n <= kFactorialFloatMaxFiniteArg (170 for binary64), built by the same recurrence the old
// run-time loop used: exact SmInt factorials up to kMaxFactorialArg, then one multiplication per step.
constexpr int factorialFloatMaxFiniteArg() {
  SmFloat d = static_cast<SmFloat>(smartmath::detail::kFactorialIntTableData.v[kMaxFactorialArg]);
  int i = kMaxFactorialArg;
  while (d <= std::numeric_limits<SmFloat>::max() / static_cast<SmFloat>(i + 1)) {
    d *= static_cast<SmFloat>(i + 1);
    ++i;
  }
  return i;
}
constexpr int kFactorialFloatMaxFiniteArg = factorialFloatMaxFiniteArg();

struct FactorialFloatTable {
  SmFloat v[kFactorialFloatMaxFiniteArg + 1];
  constexpr FactorialFloatTable() : v() {
    for (int i = 0; i <= kMaxFactorialArg; ++i) {
      v[i] = static_cast<SmFloat>(smartmath::detail::kFactorialIntTableData.v[i]);
    }
    for (int i = kMaxFactorialArg + 1; i <= kFactorialFloatMaxFiniteArg; ++i) {
      v[i] = v[i - 1] * static_cast<SmFloat>(i);
    }
  }
};
constexpr FactorialFloatTable kFactorialFloatTable{};

// Precondition: n > kMaxFactorialArg (the exact SmInt table covers the rest). Above the largest finite factorial
// the result is +inf.

// Significant digits to print for a finite nonzero v: kFloatDigits10 (15 for double) when that already round-trips
// ("1e+23" instead of "9.999999999999999e+022"), else kFloatDisplayDigits (16). Never 17: 0.1+0.2 keeps printing 0.3.
// Magnitudes in [10^kFloatDigits10, 10^(kFloatDigits10+1)) keep the wider form so the fixed/exponent choice of the
// general format does not change.
int floatDisplayDigits(SmFloat v) {
  constexpr SmFloat kBandLow = smartmath::pow10Float(smartmath::kFloatDigits10);
  constexpr SmFloat kBandHigh = smartmath::pow10Float(smartmath::kFloatDigits10 + 1);
  const SmFloat a = std::fabs(v);
  if (a >= kBandLow && a < kBandHigh) {
    return kFloatDisplayDigits;
  }
  char buf[kFloatDisplayDigits + 32];
  const int n = smartmath::snprintfFloatE(buf, sizeof(buf), smartmath::kFloatDigits10 - 1, v);
  if (n > 0 && n < static_cast<int>(sizeof(buf)) && smartmath::parseFloatPrefix(buf, nullptr) == v) {
    return smartmath::kFloatDigits10;
  }
  return kFloatDisplayDigits;
}

std::string formatScientificFull(SmFloat v) {
  // Up to kFloatDisplayDigits (16 for double) significant digits, trailing mantissa zeros removed, exponent at least 3 digits.
  // Prefer the 15-digit form when it round-trips (same rule as floatDisplayDigits) so the probe snprintf is the result.
  char buf[kFloatDisplayDigits + 32];
  constexpr SmFloat kBandLow = smartmath::pow10Float(smartmath::kFloatDigits10);
  constexpr SmFloat kBandHigh = smartmath::pow10Float(smartmath::kFloatDigits10 + 1);
  const SmFloat a = std::fabs(v);
  int digits = kFloatDisplayDigits;
  if (!(a >= kBandLow && a < kBandHigh)) {
    const int n15 = smartmath::snprintfFloatE(buf, sizeof(buf), smartmath::kFloatDigits10 - 1, v);
    if (n15 > 0 && n15 < static_cast<int>(sizeof(buf)) && smartmath::parseFloatPrefix(buf, nullptr) == v) {
      digits = smartmath::kFloatDigits10;
    }
  }
  const int n = (digits == smartmath::kFloatDigits10)
                    ? static_cast<int>(std::strlen(buf))
                    : smartmath::snprintfFloatE(buf, sizeof(buf), digits - 1, v);
  if (n <= 0 || n >= static_cast<int>(sizeof(buf))) return "0";
  std::string text(buf, static_cast<std::size_t>(n));
  for (char& ch : text) {
    if (ch == 'E') ch = 'e';
  }
  const std::size_t expPos = text.find('e');
  if (expPos == std::string::npos) return text;
  std::string mantissa = text.substr(0, expPos);
  const std::size_t dotPos = mantissa.find('.');
  if (dotPos != std::string::npos) {
    while (!mantissa.empty() && mantissa.back() == '0') mantissa.pop_back();
    if (!mantissa.empty() && mantissa.back() == '.') mantissa.pop_back();
  }
  std::string exponent = text.substr(expPos + 1);
  char expSign = '+';
  std::size_t expIndex = 0;
  if (!exponent.empty() && (exponent[0] == '+' || exponent[0] == '-')) {
    expSign = exponent[0];
    expIndex = 1;
  }
  while (expIndex < exponent.size() && exponent[expIndex] == '0') ++expIndex;
  std::string expDigits = (expIndex < exponent.size()) ? exponent.substr(expIndex) : std::string();
  if (expDigits.empty()) expDigits = "0";
  constexpr std::size_t kMinExpDigits = 3;
  if (expDigits.size() < kMinExpDigits) {
    expDigits.insert(0, kMinExpDigits - expDigits.size(), '0');
  }
  return mantissa + "e" + expSign + expDigits;
}

// Decimal display of the float just above 2^(kIntBits-1) ("9.223372036854778e+018" for double): the deliberate
// display of the +-2^(kIntBits-1) float results flagged with DecScientificSmIntBoundHigh.
const std::string& posSmIntBoundDecText() {
  static const std::string text =
      formatScientificFull(std::nextafter(kFloatSmIntBound, std::numeric_limits<SmFloat>::infinity()));
  return text;
}

const std::string& negSmIntBoundDecText() {
  static const std::string text = "-" + posSmIntBoundDecText();
  return text;
}

bool generalFormatHidesFraction(const std::string& text) {
  return text.find('.') == std::string::npos && text.find('e') == std::string::npos &&
         text.find('E') == std::string::npos;
}

std::string formatUnsignedBase(SmUInt u, unsigned base, const char* prefix, bool uppercase) {
  static constexpr const char* kDigitsLo = STR_HEX_DIGITS_LOWER;
  static constexpr const char* kDigitsHi = STR_HEX_DIGITS_UPPER;
  const char* digits = uppercase ? kDigitsHi : kDigitsLo;

  char tmp[kRadixDigitBufLen];
  int pos = 0;
  if (u == 0) {
    tmp[pos++] = '0';
  } else {
    while (u > 0) {
      tmp[pos++] = digits[u % base];
      u /= base;
    }
  }

  std::string out(prefix);
  out.reserve(out.size() + static_cast<std::size_t>(pos));
  const std::size_t digitsCount = static_cast<std::size_t>(pos);
  for (std::size_t i = 0; i < digitsCount; ++i) {
    out.push_back(tmp[digitsCount - 1 - i]);
  }
  return out;
}

unsigned renderBaseRadix(int baseCode) {
  if (baseCode == 16) return 16U;
  if (baseCode == 8) return 8U;
  if (baseCode == static_cast<int>(smartmath_internal::RenderBase::PlainDec) ||
      baseCode == static_cast<int>(smartmath_internal::RenderBase::Dec)) {
    return 10U;
  }
  return 2U;
}

const char* renderBasePrefix(int baseCode) {
  if (baseCode == 16) return STR_PREFIX_HEX;
  if (baseCode == 8) return STR_PREFIX_OCT;
  if (baseCode == static_cast<int>(smartmath_internal::RenderBase::PlainDec) ||
      baseCode == static_cast<int>(smartmath_internal::RenderBase::Dec)) {
    return "";
  }
  return STR_PREFIX_BIN;
}

bool renderBaseUppercase(int baseCode) {
  return baseCode == 16;
}

std::string formatUnsignedForRenderBase(SmUInt u, int baseCode) {
  return formatUnsignedBase(u, renderBaseRadix(baseCode), renderBasePrefix(baseCode), renderBaseUppercase(baseCode));
}

std::string formatSignedMagnitudeForRenderBase(
    SmInt iv,
    int baseCode,
    bool asUnsigned) {
  if (asUnsigned) {
    return formatUnsignedForRenderBase(static_cast<SmUInt>(iv), baseCode);
  }
  SmUInt mag = 0;
  if (iv < 0) {
    if (iv == kIntMin) {
      mag = kIntMinMag;
    } else {
      mag = static_cast<SmUInt>(-iv);
    }
    return "-" + formatUnsignedForRenderBase(mag, baseCode);
  }
  return formatUnsignedForRenderBase(static_cast<SmUInt>(iv), baseCode);
}

std::string stripLineComments(const std::string& s) {
  for (std::size_t i = 0; i < s.size(); ++i) {
    if (s[i] == '#') {
      return s.substr(0, i);
    }
    if (s[i] == '/' && (i + 1) < s.size() && s[i + 1] == '/') {
      return s.substr(0, i);
    }
  }
  return s;
}

bool parseSourceHasLineComment(const char* text, std::size_t len) {
  for (std::size_t i = 0; i < len; ++i) {
    if (text[i] == '#') {
      return true;
    }
    if (text[i] == '/' && (i + 1) < len && text[i + 1] == '/') {
      return true;
    }
  }
  return false;
}

bool parseSourceNeedsTrailingSemicolonStrip(const char* text, std::size_t len) {
  if (len == 0) {
    return false;
  }
  std::size_t end = len;
  while (end > 0 && isParserSpaceByte(text[end - 1])) {
    --end;
  }
  return end > 0 && text[end - 1] == ';';
}

bool identHasDigitOrUnderscore(const char* begin, const char* end) {
  for (const char* q = begin; q < end; ++q) {
    const unsigned char c = static_cast<unsigned char>(*q);
    if (c == '_' || (c >= '0' && c <= '9')) {
      return true;
    }
  }
  return false;
}

void assignLowerIdentFromRange(std::string& out, const char* begin, const char* end) {
  out.clear();
  if (begin == nullptr || end == nullptr || end < begin) {
    return;
  }
  out.reserve(static_cast<std::size_t>(end - begin));
  for (const char* q = begin; q < end; ++q) {
    const unsigned char c = static_cast<unsigned char>(*q);
    if (c >= 'A' && c <= 'Z') {
      out.push_back(static_cast<char>(c + ('a' - 'A')));
    } else {
      out.push_back(*q);
    }
  }
}

SmInt bitwiseShiftLeftDefined(SmInt value, unsigned int shiftCount) {
  const SmUInt u = static_cast<SmUInt>(value);
  const SmUInt shifted = u << shiftCount;
  if (shifted <= static_cast<SmUInt>(kIntMax)) {
    return static_cast<SmInt>(shifted);
  }
  const SmUInt magnitude = (~shifted) + 1u;
  if (magnitude == kIntMinMag) {
    return kIntMin;
  }
  return -static_cast<SmInt>(magnitude);
}

SmInt bitwiseShiftRightDefined(SmInt value, unsigned int shiftCount) {
  // Arithmetic right shift; the shift count is in [0, kMaxShift]. Signed `>>` is implementation-defined
  // (not undefined) and arithmetic on every supported compiler; MathParserTypes.hpp static_asserts it.
  return value >> shiftCount;
}

void appendUniqueName(std::string& listText, const std::string& n) {
  // The stored list uses STR_COMMA (", "), so the uniqueness fence must use
  // that same separator. A bare "," fence misses later names and can append them twice.
  const std::string token = std::string(STR_COMMA) + listText + STR_COMMA;
  const std::string needle = std::string(STR_COMMA) + n + STR_COMMA;
  if (token.find(needle) != std::string::npos) {
    return;
  }
  if (listText.empty()) {
    listText = n;
  } else {
    listText += STR_COMMA;
    listText += n;
  }
}

void mergeUnknownNameList(std::string& dest, const std::string& src) {
  if (src.empty()) {
    return;
  }
  std::size_t i = 0;
  while (i < src.size()) {
    while (i < src.size() && (src[i] == ' ' || src[i] == ',')) {
      ++i;
    }
    if (i >= src.size()) {
      break;
    }
    std::size_t j = i;
    while (j < src.size() && src[j] != ',') {
      ++j;
    }
    std::string token = src.substr(i, j - i);
    while (!token.empty() && isParserSpaceByte(token.front())) {
      token.erase(token.begin());
    }
    while (!token.empty() && isParserSpaceByte(token.back())) {
      token.pop_back();
    }
    if (!token.empty()) {
      appendUniqueName(dest, token);
    }
    i = j;
  }
}

std::string pad2DigitsInt(SmInt n) {
  if (n < 0) {
    n = 0;
  }
  if (n >= 100) {
    return smartmath::intToString(n);
  }
  if (n >= 10) {
    return std::string(1, static_cast<char>('0' + (n / 10))) + std::string(1, static_cast<char>('0' + (n % 10)));
  }
  return std::string("0") + std::string(1, static_cast<char>('0' + (n % 10)));
}

#if SMARTMATH_TIME_VALUES
bool tryRoundHalfUpFloatToSmInt(SmFloat x, SmInt& out) {
  if (!std::isfinite(x)) {
    return false;
  }
  // x - floor(x) is exact, unlike floor(x + 0.5), which rounds 0.49999999999999994 up to 1.
  const SmFloat ax = std::fabs(x);
  SmFloat rAbs = std::floor(ax);
  if (ax - rAbs >= static_cast<SmFloat>(0.5)) {
    rAbs += static_cast<SmFloat>(1);
  }
  const SmFloat r = (x >= 0) ? rAbs : -rAbs;
  if (r < -kFloatSmIntBound || r >= kFloatSmIntBound) {
    return false;
  }
  out = static_cast<SmInt>(r);
  return true;
}

// For values already known to be in SmInt range; returns 0 otherwise.
SmInt roundHalfUpFloatToSmInt(SmFloat x) {
  SmInt r = 0;
  return tryRoundHalfUpFloatToSmInt(x, r) ? r : 0;
}

// False when the seconds field in milliseconds does not fit SmInt (1:9300000000000000 must not wrap to 0).
bool trySecondsFieldToMsRounded(SmInt wholeSec, const std::string& fracDigits, SmInt& outMs) {
  SmFloat d = static_cast<SmFloat>(wholeSec);
  if (!fracDigits.empty()) {
    const std::string s = std::string("0.") + fracDigits;
    char* end = nullptr;
    const SmFloat fd = smartmath::parseFloatPrefix(s.c_str(), &end);
    if (end == s.c_str() || !std::isfinite(fd)) {
      outMs = 0;
      return true;
    }
    d += fd;
  }
  return tryRoundHalfUpFloatToSmInt(d * 1000.0, outMs);
}

bool tryAddTimeMsChecked(SmInt a, SmInt b, SmInt& outMs) {
  return tryAddSmIntChecked(a, b, outMs);
}

bool trySubTimeMsChecked(SmInt a, SmInt b, SmInt& outMs) {
  return trySubSmIntChecked(a, b, outMs);
}

bool tryProductCoeffUnitMs(SmInt coeff, SmInt factor, SmInt& outDelta) {
  if (coeff == 0 || factor == 0) {
    outDelta = 0;
    return true;
  }
  if (coeff > 0 && factor > 0) {
    if (coeff > kIntMax / factor) {
      return false;
    }
  } else {
    return false;
  }
  outDelta = coeff * factor;
  return true;
}

/** Parse `[litStart,litEnd)` as MM:SS, HH:MM:SS, or DD:HH:MM:SS (optional fractional last field). */
bool parseTimeLiteralStringToMs(const char* litStart, const char* litEnd, SmInt& outMs, const char*& err) {
  err = nullptr;
  if (!litStart || !litEnd || litStart >= litEnd) {
    err = STR_TIME_LITERAL_INVALID_SEGMENT;
    return false;
  }
  const int n = static_cast<int>(litEnd - litStart);
  if (n <= 0) {
    err = STR_TIME_LITERAL_INVALID_SEGMENT;
    return false;
  }
  std::vector<int> colonPos;
  colonPos.reserve(8);
  for (int i = 0; i < n; ++i) {
    if (litStart[i] == ':') {
      if (colonPos.size() > 6U) {
        err = STR_TIME_LITERAL_INVALID_SEGMENT;
        return false;
      }
      colonPos.push_back(i);
    }
  }
  const int segCount = static_cast<int>(colonPos.size()) + 1;
  if (segCount < 2 || segCount > 4) {
    err = STR_TIME_LITERAL_INVALID_SEGMENT;
    return false;
  }

  SmInt d = 0, h = 0, m = 0;
  SmInt lastWhole = 0;
  std::string fracPart;
  int getSegStart = 0;
  for (int si = 0; si < segCount; ++si) {
    const int segEnd =
        (si < static_cast<int>(colonPos.size())) ? (colonPos[static_cast<std::size_t>(si)] - 1) : (n - 1);
    if (segEnd < getSegStart) {
      err = STR_TIME_LITERAL_EMPTY_SEGMENT;
      return false;
    }
    const char* segPtr = litStart + getSegStart;
    const char* segEndPtr = litStart + segEnd + 1;
    if (segPtr >= segEndPtr) {
      err = STR_TIME_LITERAL_EMPTY_SEGMENT;
      return false;
    }
    const char* wholeEndPtr = segEndPtr;
    fracPart.clear();
    if (si == segCount - 1) {
      for (const char* t = segPtr; t < segEndPtr; ++t) {
        if (*t == '.') {
          wholeEndPtr = t;
          fracPart.assign(t + 1, segEndPtr);
          break;
        }
      }
    }
    if (wholeEndPtr == segPtr) {
      err = STR_TIME_LITERAL_EMPTY_SEGMENT;
      return false;
    }
    for (const char* t = segPtr; t < wholeEndPtr; ++t) {
      if (*t < '0' || *t > '9') {
        err = STR_TIME_LITERAL_INVALID_SEGMENT;
        return false;
      }
    }
    for (char ch : fracPart) {
      if (ch < '0' || ch > '9') {
        err = STR_TIME_LITERAL_INVALID_SEGMENT;
        return false;
      }
    }
    SmUInt uv = 0;
    for (const char* t = segPtr; t < wholeEndPtr; ++t) {
      const int dig = *t - '0';
      if (uv > (kUIntMax - static_cast<SmUInt>(dig)) / 10u) {
        err = STR_TIME_LITERAL_INVALID_SEGMENT;
        return false;
      }
      uv = uv * 10u + static_cast<SmUInt>(dig);
    }
    if (uv > static_cast<SmUInt>(kIntMax)) {
      err = STR_TIME_LITERAL_INVALID_SEGMENT;
      return false;
    }
    lastWhole = static_cast<SmInt>(uv);
    if (si < segCount - 1) {
      switch (segCount) {
        case 2:
          if (si == 0) m = lastWhole;
          break;
        case 3:
          if (si == 0) h = lastWhole;
          if (si == 1) m = lastWhole;
          break;
        case 4:
          if (si == 0) d = lastWhole;
          if (si == 1) h = lastWhole;
          if (si == 2) m = lastWhole;
          break;
        default: break;
      }
    }
    getSegStart = segEnd + 2;
  }

  SmInt secMs = 0;
  if (!trySecondsFieldToMsRounded(lastWhole, fracPart, secMs)) {
    err = STR_TIME_LITERAL_VALUE_OUT_OF_RANGE;
    return false;
  }
  SmFloat t = 0.0;
  switch (segCount) {
    case 2:
      t = static_cast<SmFloat>(m) * 60000.0 + static_cast<SmFloat>(secMs);
      break;
    case 3:
      t = (static_cast<SmFloat>(h) * 3600.0 + static_cast<SmFloat>(m) * 60.0) * 1000.0 + static_cast<SmFloat>(secMs);
      break;
    case 4:
      t = ((static_cast<SmFloat>(d) * 24.0 + static_cast<SmFloat>(h)) * 3600.0 + static_cast<SmFloat>(m) * 60.0) * 1000.0 +
          static_cast<SmFloat>(secMs);
      break;
    default:
      err = STR_TIME_LITERAL_INVALID_SEGMENT;
      return false;
  }
  if (!std::isfinite(t)) {
    err = STR_TIME_LITERAL_VALUE_OUT_OF_RANGE;
    return false;
  }
  if (!tryRoundHalfUpFloatToSmInt(t, outMs)) {
    err = STR_TIME_LITERAL_VALUE_OUT_OF_RANGE;
    return false;
  }
  return true;
}

std::string formatTimeCanonicalFromMs(SmInt totalMs) {
  const bool neg = (totalMs < 0);
  SmUInt rU = 0;
  if (neg) {
    if (totalMs == kIntMin) {
      rU = kIntMinMag;
    } else {
      rU = static_cast<SmUInt>(-totalMs);
    }
  } else {
    rU = static_cast<SmUInt>(totalMs);
  }
  SmInt msPart = static_cast<SmInt>(rU % 1000u);
  rU /= 1000u;
  SmInt sPart = static_cast<SmInt>(rU % 60u);
  rU /= 60u;
  SmInt mPart = static_cast<SmInt>(rU % 60u);
  rU /= 60u;
  SmInt hPart = static_cast<SmInt>(rU % 24u);
  rU /= 24u;
  const SmUInt dPart = rU;
  std::string body;
  if (dPart > 0u) {
    body = smartmath::uintToString(dPart) + ":" + pad2DigitsInt(hPart) + ":" + pad2DigitsInt(mPart) + ":" + pad2DigitsInt(sPart);
  } else if (hPart > 0) {
    body = pad2DigitsInt(hPart) + ":" + pad2DigitsInt(mPart) + ":" + pad2DigitsInt(sPart);
  } else {
    body = pad2DigitsInt(mPart) + ":" + pad2DigitsInt(sPart);
  }
  if (msPart != 0) {
    body.push_back('.');
    body.push_back(static_cast<char>('0' + (msPart / 100)));
    body.push_back(static_cast<char>('0' + ((msPart / 10) % 10)));
    body.push_back(static_cast<char>('0' + (msPart % 10)));
  }
  if (neg) {
    return std::string("-") + body;
  }
  return body;
}

std::string constructTimeArrayMixedError(const std::string& name, bool isFn = true) {
  std::string err(name);
  if (isFn) {
    err += STR_PAR;
  }
  err += ": ";
  err += STR_TIME_ARRAY_MIXED;
  return err;
}
#endif

std::string toLower(std::string s) {
  std::transform(s.begin(), s.end(), s.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
  return s;
}

std::string trim(const std::string& s) {
  std::size_t l = 0;
  while (l < s.size() && isParserSpaceByte(s[l])) {
    ++l;
  }
  std::size_t r = s.size();
  while (r > l && isParserSpaceByte(s[r - 1])) {
    --r;
  }
  return s.substr(l, r - l);
}

bool bodyRangeIsEffectivelyEmpty(const char* data, std::size_t size) {
  if (data == nullptr) {
    return size == 0;
  }
  std::size_t left = 0;
  while (left < size && isParserSpaceByte(data[left])) {
    ++left;
  }
  std::size_t right = size;
  while (right > left && isParserSpaceByte(data[right - 1])) {
    --right;
  }
  if (left == right) {
    return true;
  }
  if ((right - left) < 2 || data[left] != '(' || data[right - 1] != ')') {
    return false;
  }
  for (std::size_t i = left + 1; i + 1 < right; ++i) {
    if (!isParserSpaceByte(data[i])) {
      return false;
    }
  }
  return true;
}

// Empty-body reject shared by named UDF definition, inline lambda, and HO lambda compile.
const char* emptyCallableBodyErrorTextIfEmpty(const char* data, std::size_t size) {
  return bodyRangeIsEffectivelyEmpty(data, size) ? STR_FUNCTION_BODY_IS_EMPTY : nullptr;
}

const char* emptyCallableBodyErrorTextIfEmpty(const std::string& bodyExpr) {
  return emptyCallableBodyErrorTextIfEmpty(bodyExpr.data(), bodyExpr.size());
}

bool failIfBodyEffectivelyEmpty(
    smartmath_internal::EvalContext& ctx,
    const char* data,
    std::size_t size) {
  if (const char* err = emptyCallableBodyErrorTextIfEmpty(data, size)) {
    ctx.fail(err);
    return true;
  }
  return false;
}

// Shared callable call-entry checks (UDF vs lambda keep their own check order).
bool failExactCallableArity(
    smartmath_internal::EvalContext& ctx,
    const std::string& displayName,
    std::size_t argc,
    std::size_t expectedArity) {
  if (argc != expectedArity) {
    ctx.failCall(smartmath_internal::CallErrorId::ExactCount, displayName, expectedArity, argc);
    return true;
  }
  return false;
}

bool validateCallArity(
    smartmath_internal::EvalContext& ctx,
    const std::string& fnName,
    uint8_t minArgs,
    uint8_t maxArgs,
    const std::size_t argc) {
  if (minArgs == maxArgs) {
    if (argc != minArgs) {
      pointParseCursorAtName(ctx, fnName);
      ctx.failCall(smartmath_internal::CallErrorId::ExactCount, fnName, minArgs, argc);
      return false;
    }
    return true;
  }
  if (argc < minArgs) {
    pointParseCursorAtName(ctx, fnName);
    ctx.failCall(smartmath_internal::CallErrorId::AtLeastN, fnName, minArgs);
    return false;
  }
  if (maxArgs != kBuiltinArityUnbounded && argc > maxArgs) {
    pointParseCursorAtName(ctx, fnName);
    ctx.failCall(smartmath_internal::CallErrorId::ExactCount, fnName, maxArgs, argc);
    return false;
  }
  return true;
}

bool failCallableEvalDepth(
    smartmath_internal::EvalContext& ctx,
    const std::string& displayName,
    int evalDepth) {
  if (evalDepth >= maxEvalDepthEffective(ctx)) {
    ctx.failMaxEvaluationDepth(displayName);
    return true;
  }
  return false;
}

bool isNumericLiteralStart(char c) {
  return std::isdigit(static_cast<unsigned char>(c)) || c == '.';
}

void skipSpaces(const char*& p) {
  if (p == nullptr) {
    return;
  }
  while (*p && isParserSpaceByte(*p)) {
    ++p;
  }
}

std::string consumeLowerIdentToken(const char*& p) {
  if (p == nullptr || !localIsIdentStart(*p)) {
    return std::string();
  }
  const char* start = p++;
  while (localIsIdentChar(*p)) {
    ++p;
  }
  const char* const end = p;
  std::string out;
  assignLowerIdentFromRange(out, start, end);
  return out;
}

bool consumeKeyword(const char*& p, const char* kw) {
  skipSpaces(p);
  std::size_t n = 0;
  while (kw[n] != '\0') {
    const unsigned char a = static_cast<unsigned char>(p[n]);
    const unsigned char b = static_cast<unsigned char>(kw[n]);
    if (a == '\0' || std::tolower(a) != std::tolower(b)) return false;
    ++n;
  }
  if (localIsIdentChar(p[n])) return false;
  p += n;
  return true;
}

#if SMARTMATH_COMPLEX_NUMBERS
bool isTightImagUnitSuffixAt(const char* p) {
  if (*p != 'i' && *p != 'I') {
    return false;
  }
  const unsigned char next = static_cast<unsigned char>(p[1]);
  return !(std::isalnum(next) || next == '_');
}
#endif

bool tryPowFloatGuess(SmInt valueInt, SmFloat baseScalar, SmFloat p, SmFloat& outR) {
  if (valueInt >= 0 || p <= 0.0 || p >= 1.0) {
    outR = std::pow(baseScalar, p);
    return std::isfinite(outR);
  }
  SmInt nRoot = 0;
  if (!fractionalPowerIsOddUnitRoot(p, nRoot)) {
    outR = std::pow(baseScalar, p);
    return std::isfinite(outR);
  }
  const SmFloat magD = (valueInt == kIntMin)
    ? kFloatSmIntBound
    : static_cast<SmFloat>(-valueInt);
  const SmFloat rootMag = std::pow(magD, p);
  if (!std::isfinite(rootMag)) {
    return false;
  }
  outR = -rootMag;
  return true;
}

constexpr SmFloat kExactIntFloatEps = kTolLost3;

bool relCloseExactIntFloat(SmFloat a, SmFloat b) {
  const SmFloat scale = std::max(static_cast<SmFloat>(1), std::fabs(b));
  return std::fabs(a - b) <= kExactIntFloatEps * scale;
}

bool tryRecoverReducedRationalFromFloatAbs(SmFloat fAbs, SmInt& outNum, SmInt& outDen) {
  constexpr SmInt kMaxB = 4096;
  static_assert(kMaxB < kIntMax / 8 && static_cast<SmFloat>(kMaxB) < kMaxExactIntFromFloat, "kMaxB must fit SmInt and be exact in SmFloat");
  if (!(fAbs > 0) || !std::isfinite(fAbs)) {
    return false;
  }
  // Continued fraction (O(log) steps). Convergents are the best approximations under a denominator bound,
  // so this matches the old 1..4096 scan for every recoverable exact float factor.
  const SmFloat scale = std::max(static_cast<SmFloat>(1), fAbs);
  const SmFloat tol = kExactIntFloatEps * scale;
  SmInt p0 = 0;
  SmInt p1 = 1;
  SmInt q0 = 1;
  SmInt q1 = 0;
  SmFloat frac = fAbs;
  SmInt bestA = 0;
  SmInt bestB = 0;
  SmFloat bestErr = kHugeSentinel;
  for (int term = 0; term < 64; ++term) {
    SmFloat ipart = 0;
    const SmFloat t = std::modf(frac, &ipart);
    const SmInt a = static_cast<SmInt>(ipart);
    if (a < 0) {
      break;
    }
    if (p1 > 0 && a > (kIntMax - p0) / p1) {
      break;
    }
    if (q1 > 0 && a > (kIntMax - q0) / q1) {
      break;
    }
    const SmInt p = a * p1 + p0;
    const SmInt q = a * q1 + q0;
    if (q <= 0 || q > kMaxB) {
      break;
    }
    const SmFloat approx = static_cast<SmFloat>(p) / static_cast<SmFloat>(q);
    const SmFloat err = std::fabs(fAbs - approx);
    if (err < bestErr) {
      bestErr = err;
      bestA = p;
      bestB = q;
      if (err <= tol) {
        break;
      }
    }
    if (!(t > 0) || t <= kExactIntFloatEps) {
      break;
    }
    frac = static_cast<SmFloat>(1) / t;
    p0 = p1;
    p1 = p;
    q0 = q1;
    q1 = q;
  }
  if (bestA < 1 || bestB < 1 || bestErr > tol) {
    return false;
  }
  const SmInt g = gcdSmInt(bestA, bestB);
  outNum = bestA / g;
  outDen = bestB / g;
  return true;
}

using smartmath_internal::BuiltinCategory;
using smartmath_internal::BuiltinFlags;
using smartmath_internal::BuiltinHintKind;
using smartmath_internal::CallErrorId;
using smartmath_internal::EvalContext;
using smartmath_internal::EvalValue;
using smartmath_internal::Expr;
using smartmath_internal::OperatorNameId;
using smartmath_internal::ParseErrorId;
using smartmath_internal::RenderBase;
using smartmath_internal::ScalarExactKind;
using smartmath_internal::ScalarKind;
using smartmath_internal::UserFunction;
using smartmath_internal::ValueKind;

// value * 2^shiftCount: exact SmInt when it fits, otherwise a float (same as the SmUInt overflow path).
EvalValue makeScalarShiftLeftSmInt(SmInt value, unsigned int shiftCount) {
  const SmInt lo = bitwiseShiftRightDefined(kIntMin, shiftCount);
  const SmInt hi = bitwiseShiftRightDefined(kIntMax, shiftCount);
  if (value < lo || value > hi) {
    return makeScalar(std::ldexp(static_cast<SmFloat>(value), static_cast<int>(shiftCount)));
  }
  return makeScalarInt(bitwiseShiftLeftDefined(value, shiftCount));
}

EvalValue scalarFromArrayAt(const EvalValue& arrV, std::size_t idx) {
  return scalarFromScalarValue(arrV.arr[idx]);
}

SmFloat scalarNumericReal(const EvalValue::ScalarValue& s) {
  EvalValue::ScalarValue sv = s;
  scalarRepairExactMetadata(sv);
  if (sv.hasRenderRational()) {
    if (std::isfinite(sv.scalar) && sv.scalar != 0.0) {
      return sv.scalar;
    }
    if (sv.exactUInt == 0u) {
      return sv.scalar;
    }
    return static_cast<SmFloat>(sv.exactInt) / static_cast<SmFloat>(sv.exactUInt);
  }
  if (sv.hasExactSmInt()) {
    return static_cast<SmFloat>(sv.exactInt);
  }
  if (sv.scalarKind == ScalarKind::SmInt) {
    return static_cast<SmFloat>(sv.exactInt);
  }
  if (sv.hasExactSmUInt()) {
    return static_cast<SmFloat>(sv.exactUInt);
  }
  if (sv.scalarKind == ScalarKind::SmUInt) {
    return static_cast<SmFloat>(sv.exactUInt);
  }
  return sv.scalar;
}

#if SMARTMATH_COMPLEX_NUMBERS

SmFloat scalarNumericImag(const EvalValue::ScalarValue& s) {
  EvalValue::ScalarValue sv = s;
  scalarRepairExactMetadata(sv);
  if (sv.hasImagRenderRational()) {
    if (std::isfinite(sv.imag) && sv.imag != 0.0) {
      return sv.imag;
    }
    if (sv.imagExactUInt == 0u) {
      return sv.imag;
    }
    return static_cast<SmFloat>(sv.imagExactInt) / static_cast<SmFloat>(sv.imagExactUInt);
  }
  if (sv.hasImagExactSmInt() || sv.hasImagExactSmUInt()) {
    if (!imagExactMetadataMatchesFloat(sv)) {
      return sv.imag;
    }
  }
  if (sv.hasImagExactSmInt()) {
    return static_cast<SmFloat>(sv.imagExactInt);
  }
  if (sv.hasImagExactSmUInt()) {
    return static_cast<SmFloat>(sv.imagExactUInt);
  }
  return sv.imag;
}

bool evalValueHasNonzeroImaginary(const EvalValue& v) {
  if (v.kind == ValueKind::Scalar) {
    return scalarHasNonzeroImaginaryPart(v.scalarValue);
  }
  for (const auto& el : v.arr) {
    if (scalarHasNonzeroImaginaryPart(el)) {
      return true;
    }
  }
  return false;
}
#endif

bool isTruthy(const EvalValue& v) {
  if (v.kind == ValueKind::Array) {
    return !v.arr.empty();
  }
  const EvalValue::ScalarValue& sv = v.scalarValue;
  SmFloat re = 0.0;
  SmFloat im = 0.0;
  scalarLoadCartesian(sv, re, im);
  if (std::isnan(re) || std::isnan(im)) {
    return false;
  }
  return std::fabs(re) > 0.0 || std::fabs(im) > 0.0;
}

EvalValue applyLogicalAndOr(Expr::BinaryOp op, const EvalValue& l, const EvalValue& r) {
  const bool value = (op == Expr::BinaryOp::LogicalOr) ? (isTruthy(l) || isTruthy(r))
                                                       : (isTruthy(l) && isTruthy(r));
  return makeScalarInt(value ? 1 : 0);
}

bool isPureSmFloatingScalarPair(const EvalValue::ScalarValue& a, const EvalValue::ScalarValue& b) {
  if (a.scalarKind != ScalarKind::SmFloatingPoint || b.scalarKind != ScalarKind::SmFloatingPoint ||
      a.hasExactSmInt() || a.hasExactSmUInt() || b.hasExactSmInt() || b.hasExactSmUInt()) {
    return false;
  }
#if SMARTMATH_COMPLEX_NUMBERS
  if (scalarHasNonzeroImaginaryPart(a) || scalarHasNonzeroImaginaryPart(b)) {
    return false;
  }
#endif
  return true;
}

bool applyBinary(SmFloat a, SmFloat b, char op, SmFloat& out) {
  switch (op) {
    case '+': out = a + b; return true;
    case '-': out = a - b; return true;
    case '*': out = a * b; return true;
    case '/':
      if (b == 0.0) {
        if (std::isnan(a) || a == 0.0) {
          out = std::numeric_limits<SmFloat>::quiet_NaN();
        } else {
          const bool neg = std::signbit(a) != std::signbit(b);
          out = neg ? -std::numeric_limits<SmFloat>::infinity() : std::numeric_limits<SmFloat>::infinity();
        }
        return true;
      }
      out = a / b;
      return true;
    case '^': out = std::pow(a, b); return true;
    default: break;
  }
  return false;
}

template <typename ScalarFn>
EvalValue mapUnaryEvalValue(const EvalValue& in, ScalarFn&& applyScalar) {
  if (in.kind == ValueKind::Scalar) {
    return applyScalar(in.scalarValue);
  }
  std::vector<EvalValue> outVals;
  outVals.reserve(in.arr.size());
  for (const auto& e : in.arr) {
    outVals.emplace_back(applyScalar(e));
  }
  return makeArrayFromScalars(outVals);
}

template <typename Visitor>
std::size_t forEachCallArgScalarValuesPtr(const EvalValue* args, std::size_t argc, Visitor&& visit) {
  std::size_t count = 0;
  for (std::size_t i = 0; i < argc; ++i) {
    if (args[i].kind == ValueKind::Scalar) {
      visit(args[i].scalarValue);
      ++count;
    } else {
      for (const auto& item : args[i].arr) {
        visit(item);
        ++count;
      }
    }
  }
  return count;
}

template <typename Visitor>
std::size_t forEachCallArgScalarValues(const std::vector<EvalValue>& args, Visitor&& visit) {
  return forEachCallArgScalarValuesPtr(args.data(), args.size(), std::forward<Visitor>(visit));
}

std::size_t countFlattenedScalars(const EvalValue* args, std::size_t argc) {
  return forEachCallArgScalarValuesPtr(args, argc, [](const EvalValue::ScalarValue&) {});
}

std::size_t countFlattenedScalars(const std::vector<EvalValue>& args) {
  return countFlattenedScalars(args.data(), args.size());
}

void appendFlattenedEvalValue(const EvalValue& a, std::vector<EvalValue>& out) {
  if (a.kind == ValueKind::Scalar) {
    out.emplace_back(a);
    return;
  }
  for (const auto& item : a.arr) {
    out.emplace_back(scalarFromScalarValue(item));
  }
}

// Flattens argc values starting at args without copying them into a temporary vector first.
bool flattenArgsToScalars(const EvalValue* args, std::size_t argc, std::vector<EvalValue>& out) {
  out.clear();
  out.reserve(countFlattenedScalars(args, argc));
  for (std::size_t i = 0; i < argc; ++i) {
    appendFlattenedEvalValue(args[i], out);
  }
  return !out.empty();
}

void copyArgToFlatEvalValues(const EvalValue& a, std::vector<EvalValue>& out) {
  out.clear();
  if (a.kind == ValueKind::Array) {
    out.reserve(a.arr.size());
  }
  appendFlattenedEvalValue(a, out);
}

bool flattenArgsToScalars(const std::vector<EvalValue>& args, std::vector<EvalValue>& out) {
  return flattenArgsToScalars(args.data(), args.size(), out);
}

bool flattenArgsToScalarValues(const EvalValue* args, std::size_t argc, std::vector<EvalValue::ScalarValue>& out) {
  out.clear();
  out.reserve(countFlattenedScalars(args, argc));
  forEachCallArgScalarValuesPtr(args, argc, [&](const EvalValue::ScalarValue& s) { out.push_back(s); });
  return !out.empty();
}

bool tryApplyExactSmUIntBinaryScalarOp(
    char op,
    SmUInt lu,
    SmUInt ru,
    EvalValue& outS) {
  if (op == '+') {
    SmUInt outU = 0;
    if (tryAddSmUIntChecked(lu, ru, outU)) {
      outS = makeScalarSmUInt(outU);
      return true;
    }
  } else if (op == '-') {
    if (lu >= ru) {
      outS = makeScalarSmUInt(lu - ru);
      return true;
    }
  } else if (op == '*') {
    SmUInt outU = 0;
    if (tryMulSmUIntChecked(lu, ru, outU)) {
      outS = makeScalarSmUInt(outU);
      return true;
    }
  } else if (op == '/') {
    SmUInt quoU = 0;
    if (tryQuotExactSmUInt(lu, ru, quoU)) {
      outS = makeScalarSmUInt(quoU);
      return true;
    }
  }
  return false;
}

bool argsContainNonFinite(const std::vector<EvalValue>& args) {
  bool found = false;
  forEachCallArgScalarValues(args, [&](const EvalValue::ScalarValue& s) {
    if (!found && !std::isfinite(s.scalar)) {
      found = true;
    }
  });
  return found;
}

bool argsContainNonFiniteCartesian(const std::vector<EvalValue>& args) {
  bool found = false;
  forEachCallArgScalarValues(args, [&](const EvalValue::ScalarValue& s) {
    if (found) {
      return;
    }
    if (!std::isfinite(s.scalar)) {
      found = true;
      return;
    }
#if SMARTMATH_COMPLEX_NUMBERS
    if (!std::isfinite(scalarNumericImag(s))) {
      found = true;
    }
#endif
  });
  return found;
}

EvalValue::ScalarValue clampScalarValue(
    const EvalValue::ScalarValue& s,
    const EvalValue::ScalarValue& minSv,
    const EvalValue::ScalarValue& maxSv) {
  const SmFloat v = scalarNumericReal(s);
  const SmFloat minS = minSv.scalar;
  const SmFloat maxS = maxSv.scalar;

  if (std::isnan(v)) {
    if (!std::isnan(minS)) {
      return minSv;
    }
    return s;
  }

  if (!std::isnan(minS) && cmpRealScalars(s, minSv) <= 0) {
    return minSv;
  }

  if (!std::isnan(maxS) && cmpRealScalars(s, maxSv) > 0) {
    return maxSv;
  }

  if (std::isnan(maxS) && !std::isnan(minS) && cmpRealScalars(s, minSv) > 0) {
    return makeScalar(std::numeric_limits<SmFloat>::quiet_NaN()).scalarValue;
  }

  return s;
}

bool isIneligibleUnaryBuiltin(BuiltinFunctionId id) {
  switch (id) {
    case BuiltinFunctionId::Rand:
    case BuiltinFunctionId::Pow:
    case BuiltinFunctionId::Atan2:
    case BuiltinFunctionId::Hypot:
    case BuiltinFunctionId::Gcd:
    case BuiltinFunctionId::Lcm:
    case BuiltinFunctionId::Ncr:
    case BuiltinFunctionId::Npr:
    case BuiltinFunctionId::Mod:
    case BuiltinFunctionId::Clamp:
    case BuiltinFunctionId::Log:
    case BuiltinFunctionId::Random:
    case BuiltinFunctionId::Iif:
    case BuiltinFunctionId::IsInstance:
      return true;
    default:
      return false;
  }
}

const std::vector<std::string>& functionNames() {
  // refer to: BuiltinFunctionId
  static const std::vector<std::string> kNames = {
      STR_RAND,         STR_RANDOM,   STR_BIN,       STR_HEX,    STR_OCT,     STR_POW,
      STR_ATAN2,        STR_SIN,      STR_COS,       STR_TAN,    STR_ASIN,    STR_ACOS,
      STR_ATAN,         STR_SINH,     STR_COSH,      STR_TANH,   STR_ACOSH,   STR_ASINH,
      STR_ATANH,        STR_EXP,      STR_LOG,       STR_LN,     STR_LOG10,   STR_SQRT,
      STR_SQR,          STR_INT,      STR_FRAC,      STR_ABS,    STR_FLOOR,   STR_CEIL,
      STR_TRUNC,        STR_ROUND,    STR_SIGN,      STR_DEG,    STR_RAD,     STR_SUM,
      STR_MEDIAN,       STR_VARIANCE, STR_STDDEV,    STR_SORT,   STR_SORTBY,  STR_RATIO,
      STR_RANGE,        STR_REVERSE,  STR_UNIQUE,    STR_UNPACK, STR_FLAT,    STR_REPEAT,
      STR_LEN,          STR_FACT,
#if SMARTMATH_FACTORINT
      STR_FACTORINT,
#endif
                        STR_AVG,      STR_MEAN,    STR_MOD,
      STR_CLAMP,        STR_HYPOT,    STR_GCD,       STR_LCM,    STR_NCR,     STR_NPR,
      STR_PRODUCT,      STR_MIN,      STR_MAX,       STR_UHEX,   STR_UOCT,    STR_UBIN,
      STR_MILLISECONDS, STR_SECONDS,  STR_MINUTES,   STR_HOURS,  STR_DAYS,    STR_REAL,
      STR_IMAG,         STR_PHASE,    STR_POLAR,     STR_CART,   STR_CONJ,          STR_FILTER,
      STR_IIF,      STR_ISINSTANCE, STR_DEC,       STR_UDEC
  };
  return kNames;
}

const std::unordered_map<std::string, BuiltinFunctionId>& functionNameToId() {
  static const std::unordered_map<std::string, BuiltinFunctionId> kByName = [] {
    std::unordered_map<std::string, BuiltinFunctionId> m;
    m.reserve(functionNames().size() + 9u);
    for (std::size_t i = 0; i < functionNames().size(); ++i) {
      m.emplace(functionNames()[i], static_cast<BuiltinFunctionId>(i));
    }
    m.emplace(STR_ARCSIN, BuiltinFunctionId::Asin);
    m.emplace(STR_ARCCOS, BuiltinFunctionId::Acos);
    m.emplace(STR_ARCTAN, BuiltinFunctionId::Atan);
    m.emplace(STR_FRACT, BuiltinFunctionId::Frac);
    m.emplace(STR_SORTED, BuiltinFunctionId::Sort);
    m.emplace(STR_REVERSED, BuiltinFunctionId::Reverse);
    m.emplace(STR_FACTORIAL, BuiltinFunctionId::Fact);
    m.emplace(STR_PROD, BuiltinFunctionId::Product);
    m.emplace(STR_LENGTH, BuiltinFunctionId::Len);
    return m;
  }();
  return kByName;
}

const std::vector<std::string>& operatorNames() {
  // refer to: OperatorNameId
  static const std::vector<std::string> kNames = {STR_NOT, STR_AND, STR_OR};
  return kNames;
}

const std::string& getFunctionName(BuiltinFunctionId id) {
  return functionNames().at(static_cast<std::size_t>(id));
}

const std::string& opName(OperatorNameId id) {
  return operatorNames().at(static_cast<std::size_t>(id));
}

bool tryGetBuiltinFunctionId(const std::string& nameText, BuiltinFunctionId& outId) {
  const auto& byName = functionNameToId();
  auto it = byName.find(nameText);
  if (it == byName.end()) {
    return false;
  }
  outId = it->second;
  return true;
}

BuiltinHintKind getBuiltinHintKind(BuiltinFunctionId id) {
  if (id >= BuiltinFunctionId::Count) {
    return BuiltinHintKind::None;
  }
  return kBuiltinMeta[static_cast<std::size_t>(id)].hintKind;
}

std::string getBuiltinFunctionMissingCallHint(BuiltinFunctionId id) {
  const BuiltinHintKind kind = getBuiltinHintKind(id);
  if (kind == BuiltinHintKind::None) return "";
  const std::string& fnName = getFunctionName(id);
  switch (kind) {
    case BuiltinHintKind::EmptyPar: return fnName + STR_PAR_EMPTY;
    case BuiltinHintKind::MinMax: return fnName + STR_PAR_MIN_COMMA_MAX;
    case BuiltinHintKind::DotDotDot: return fnName + STR_PAR_DOTDOTDOT;
    case BuiltinHintKind::ValuePower: return fnName + STR_PAR_VALUE_COMMA_POWER;
    case BuiltinHintKind::YX: return fnName + STR_PAR_Y_COMMA_X;
    case BuiltinHintKind::Angle: return fnName + STR_PAR_ANGLE;
    case BuiltinHintKind::Value: return fnName + STR_PAR_VALUE;
    case BuiltinHintKind::ValueBase: return fnName + STR_PAR_VALUE_COMMA_BASE;
    case BuiltinHintKind::N: return fnName + STR_PAR_N;
    case BuiltinHintKind::ValueDivisor: return fnName + STR_PAR_VALUE_COMMA_DIVISOR;
    case BuiltinHintKind::ValueMinMax: return fnName + STR_PAR_VALUE_COMMA_MIN_COMMA_MAX;
    case BuiltinHintKind::XY: return fnName + STR_PAR_X_COMMA_Y;
    case BuiltinHintKind::XN: return fnName + STR_PAR_X_COMMA_N;
    case BuiltinHintKind::X: return fnName + STR_PAR_X;
    case BuiltinHintKind::StartStopStep: return fnName + STR_PAR_START_COMMA_STOP_COMMA_STEP;
    case BuiltinHintKind::AB:
      if (id == BuiltinFunctionId::Ncr || id == BuiltinFunctionId::Npr) return fnName + STR_PAR_N_COMMA_R;
      return fnName + STR_PAR_A_COMMA_B;
    case BuiltinHintKind::ArrayFunc:
      return fnName + STR_PAR_ARRAY_COMMA_FUNC;
    case BuiltinHintKind::Iif:
      return fnName + STR_PAR_CONDITION_COMMA_TRUE_COMMA_FALSE;
    case BuiltinHintKind::IsInstance:
      return fnName + STR_PAR_VALUE_COMMA_TYPE;
    default: return "";
  }
}

bool isOpKeyword(const std::string& nameText, OperatorNameId id) {
  return nameText == opName(id);
}

bool isLogicalBinaryOperatorKeyword(const std::string& nameText) {
  return isOpKeyword(nameText, OperatorNameId::And) || isOpKeyword(nameText, OperatorNameId::Or);
}

bool isReservedFunctionName(const std::string& nameText) {
  BuiltinFunctionId id = BuiltinFunctionId::Count;
  return tryGetBuiltinFunctionId(nameText, id)
      || isOpKeyword(nameText, OperatorNameId::Not)
      || isLogicalBinaryOperatorKeyword(nameText);
}

BuiltinCategory getBuiltinCategory(BuiltinFunctionId id) {
  if (id >= BuiltinFunctionId::Count) {
    return BuiltinCategory::Unknown;
  }
  return kBuiltinMeta[static_cast<std::size_t>(id)].category;
}

BuiltinFlags getBuiltinFlags(BuiltinFunctionId id) {
  if (id >= BuiltinFunctionId::Count) {
    return BuiltinFlags::None;
  }
  return kBuiltinMeta[static_cast<std::size_t>(id)].flags;
}

bool hasBuiltinFlag(BuiltinFunctionId id, BuiltinFlags flag) {
  const unsigned combined = static_cast<unsigned>(getBuiltinFlags(id));
  const unsigned mask = static_cast<unsigned>(flag);
  return (combined & mask) == mask;
}

bool isTrailingFormatterFunctionName(const std::string& nameText) {
  BuiltinFunctionId id = BuiltinFunctionId::Count;
  if (!tryGetBuiltinFunctionId(nameText, id)) {
    return false;
  }
  return hasBuiltinFlag(id, BuiltinFlags::TrailingFormatter);
}

std::string buildUnknownVariableErrorText(const std::string& unknownVarsText) {
  return STR_UNKNOWN_VARIABLE_COLON + unknownVarsText;
}

std::string buildUnknownFunctionErrorText(const std::string& unknownFuncsText) {
  return STR_UNKNOWN_FUNCTION_COLON + unknownFuncsText;
}

void appendUnknownFunctionErrorText(std::string& errorText, const std::string& unknownFuncsText) {
  errorText += STR_SEMICOLON_UNKNOWN_FUNCTION_COLON + unknownFuncsText;
}

bool evalHasUnknownNames(const EvalContext& ctx) {
  return !ctx.unknownVarsText.empty() || !ctx.unknownFuncsText.empty();
}

std::string buildUnknownNameErrorText(
    const std::string& unknownVarsText,
    const std::string& unknownFuncsText) {
  if (!unknownVarsText.empty()) {
    std::string errorText = buildUnknownVariableErrorText(unknownVarsText);
    if (!unknownFuncsText.empty()) {
      appendUnknownFunctionErrorText(errorText, unknownFuncsText);
    }
    return errorText;
  }
  if (!unknownFuncsText.empty()) {
    return buildUnknownFunctionErrorText(unknownFuncsText);
  }
  return "";
}

bool exprIsDirectPostfixPercent(const Expr& e) {
  if (e.tag == Expr::Tag::PostfixPercent) {
    return true;
  }
  if (e.tag == Expr::Tag::Unary && e.child) {
    return exprIsDirectPostfixPercent(*e.child);
  }
  if (e.tag == Expr::Tag::ArrayOrParens && e.elements.size() == 1U && e.elements[0]) {
    return exprIsDirectPostfixPercent(*e.elements[0]);
  }
  return false;
}

std::unique_ptr<Expr> makeBinaryExpr(
    std::unique_ptr<Expr> left,
    std::unique_ptr<Expr> right,
    Expr::BinaryOp op,
    bool setPercentFlag) {
  auto out = std::make_unique<Expr>();
  out->tag = Expr::Tag::Binary;
  out->binaryOp = op;
  out->left = std::move(left);
  out->right = std::move(right);
  if (setPercentFlag) {
    out->rhsIsDirectPostfixPercent = exprIsDirectPostfixPercent(*out->right);
  }
  return out;
}

std::unique_ptr<Expr> makePostfixPercentExpr(std::unique_ptr<Expr> child) {
  auto w = std::make_unique<Expr>();
  w->tag = Expr::Tag::PostfixPercent;
  w->child = std::move(child);
  return w;
}

std::unique_ptr<Expr> makeCallExpr(
    std::string name,
    BuiltinFunctionId id,
    std::vector<std::unique_ptr<Expr>> args) {
  auto call = std::make_unique<Expr>();
  call->tag = Expr::Tag::Call;
  call->name = std::move(name);
  call->builtinFunctionId = id;
  call->elements = std::move(args);
  return call;
}

std::unique_ptr<Expr> makeIndexExpr(std::unique_ptr<Expr> base, std::unique_ptr<Expr> index) {
  auto w = std::make_unique<Expr>();
  w->tag = Expr::Tag::Index;
  w->left = std::move(base);
  w->right = std::move(index);
  return w;
}

bool isComparisonBinaryOp(Expr::BinaryOp op) {
  return op == Expr::BinaryOp::CmpLt || op == Expr::BinaryOp::CmpGt ||
         op == Expr::BinaryOp::CmpLe || op == Expr::BinaryOp::CmpGe ||
         op == Expr::BinaryOp::CmpEq || op == Expr::BinaryOp::CmpNe;
}

bool evalComparisonByOp(Expr::BinaryOp op, int cmp) {
  switch (op) {
    case Expr::BinaryOp::CmpLt: return cmp < 0;
    case Expr::BinaryOp::CmpGt: return cmp > 0;
    case Expr::BinaryOp::CmpLe: return cmp <= 0;
    case Expr::BinaryOp::CmpGe: return cmp >= 0;
    case Expr::BinaryOp::CmpEq: return cmp == 0;
    case Expr::BinaryOp::CmpNe: return cmp != 0;
    default: return false;
  }
}

bool evalComparisonTruthWhenUnorderedNan(Expr::BinaryOp op) {
  switch (op) {
    case Expr::BinaryOp::CmpNe:
      return true;
    default:
      return false;
  }
}

void applyBuiltinFormatRenderMeta(BuiltinFunctionId id, EvalValue& out) {
  if (id == BuiltinFunctionId::Hex || id == BuiltinFunctionId::Uhex) {
    out.setRenderBase(RenderBase::Hex);
  } else if (id == BuiltinFunctionId::Oct || id == BuiltinFunctionId::Uoct) {
    out.setRenderBase(RenderBase::Oct);
  } else if (id == BuiltinFunctionId::Dec || id == BuiltinFunctionId::Udec) {
    out.setRenderBase(RenderBase::PlainDec);
  } else {
    out.setRenderBase(RenderBase::Bin);
  }
  out.setRenderUnsigned(
      id == BuiltinFunctionId::Uhex || id == BuiltinFunctionId::Uoct || id == BuiltinFunctionId::Ubin ||
      id == BuiltinFunctionId::Udec);
}

void clearBaseFormatIntPowerDisplay(EvalValue& v) {
#if SMARTMATH_FACTORINT
  if (v.kind == ValueKind::Array) {
    for (std::size_t i = 0; i < v.arr.size(); ++i) {
      v.arr[i].setRenderIntPower(false);
    }
  } else if (v.kind == ValueKind::Scalar) {
    v.scalarValue.setRenderIntPower(false);
  }
#else
  (void)v;
#endif
}

bool getBuiltinArity(BuiltinFunctionId id, uint8_t& minArgs, uint8_t& maxArgs) {
  if (id >= BuiltinFunctionId::Count) {
    return false;
  }
  if (hasBuiltinFlag(id, BuiltinFlags::Unary)) {
    minArgs = 1;
    maxArgs = 1;
    return true;
  }
  const auto& row = kBuiltinMeta[static_cast<std::size_t>(id)];
  minArgs = row.minArgs;
  maxArgs = row.maxArgs;
  return true;
}

bool tryApplyExactIntegerDivisionFromQuotient(
    const EvalValue::ScalarValue& leftS,
    const EvalValue::ScalarValue& rightS,
    SmFloat r,
    EvalValue& outV) {
  if (!std::isfinite(r)) {
    return false;
  }
  SmUInt aU = 0;
  SmUInt bU = 0;
  if (tryGetExactNonNegativeSmUIntFromScalar(leftS, aU) && tryGetExactNonNegativeSmUIntFromScalar(rightS, bU)) {
    if (bU == 0u) {
      return false;
    }
    const SmFloat rq = std::round(r);
    if (!isWithinExactIntFromFloatRange(rq) || rq < 0.0) {
      return false;
    }
    const SmUInt qU = static_cast<SmUInt>(rq);
    if (static_cast<SmFloat>(qU) != rq) {
      return false;
    }
    SmUInt prodU = 0;
    if (!tryMulSmUIntChecked(qU, bU, prodU) || prodU != aU) {
      return false;
    }
    outV = makeScalarSmUInt(qU);
    return true;
  }
  SmInt aI = 0;
  SmInt bI = 0;
  if (tryGetExactSignedIntNoSmUIntWrapFromScalar(leftS, aI) &&
      tryGetExactSignedIntNoSmUIntWrapFromScalar(rightS, bI)) {
    if (bI == 0) {
      return false;
    }
    const SmFloat rq = std::round(r);
    if (!isWithinExactIntFromFloatRange(rq)) {
      return false;
    }
    const SmInt qI = static_cast<SmInt>(rq);
    if (static_cast<SmFloat>(qI) != rq) {
      return false;
    }
    SmInt prodI = 0;
    if (!tryMulSmIntChecked(qI, bI, prodI) || prodI != aI) {
      return false;
    }
    outV = makeScalarInt(qI);
    return true;
  }

  SmUInt intU = 0;
  if (tryGetExactNonNegativeSmUIntFromScalar(leftS, intU) && !scalarHasExactIntegerPayload(rightS)) {
    if (tryApplyExactIntFloatOpFromFloatSide(ScalarExactKind::Unsigned, false, 0, intU, rightS.scalar, r,
                                             outV)) {
      return true;
    }
  }

  SmInt intI = 0;
  if (tryGetExactSignedIntNoSmUIntWrapFromScalar(leftS, intI) && !scalarHasExactIntegerPayload(rightS)) {
    if (tryApplyExactIntFloatOpFromFloatSide(ScalarExactKind::Signed, false, intI, 0u, rightS.scalar, r, outV)) {
      return true;
    }
  }

  return false;
}

bool tryApplyExactIntegerMultiplicationFromProduct(
    const EvalValue::ScalarValue& leftS,
    const EvalValue::ScalarValue& rightS,
    SmFloat r,
    EvalValue& outV) {
  if (!std::isfinite(r)) {
    return false;
  }
  SmUInt intU = 0;
  if (tryGetExactNonNegativeSmUIntFromScalar(leftS, intU) && !scalarHasExactIntegerPayload(rightS)) {
    if (tryApplyExactIntFloatOpFromFloatSide(ScalarExactKind::Unsigned, true, 0, intU, rightS.scalar, r, outV)) {
      return true;
    }
  } else if (tryGetExactNonNegativeSmUIntFromScalar(rightS, intU) && !scalarHasExactIntegerPayload(leftS)) {
    if (tryApplyExactIntFloatOpFromFloatSide(ScalarExactKind::Unsigned, true, 0, intU, leftS.scalar, r, outV)) {
      return true;
    }
  }

  SmInt intI = 0;
  if (tryGetExactSignedIntNoSmUIntWrapFromScalar(leftS, intI) && !scalarHasExactIntegerPayload(rightS)) {
    if (tryApplyExactIntFloatOpFromFloatSide(ScalarExactKind::Signed, true, intI, 0u, rightS.scalar, r, outV)) {
      return true;
    }
  } else if (tryGetExactSignedIntNoSmUIntWrapFromScalar(rightS, intI) && !scalarHasExactIntegerPayload(leftS)) {
    if (tryApplyExactIntFloatOpFromFloatSide(ScalarExactKind::Signed, true, intI, 0u, leftS.scalar, r, outV)) {
      return true;
    }
  }

  return false;
}

void finishGcdLcmFromMagnitudes(SmUInt aU, SmUInt bU, bool doLcm, bool preferSmInt, EvalValue& outV) {
  if (aU == 0u && bU == 0u) {
    outV = makeScalarInt(0);
    return;
  }
  SmUInt mag = 0;
  if (!doLcm) {
    mag = gcdSmUInt(aU, bU);
  } else if (!tryLcmSmUInt(aU, bU, mag)) {
    const SmUInt g = gcdSmUInt(aU, bU);
    outV = makeScalar(static_cast<SmFloat>(aU / g) * static_cast<SmFloat>(bU));
    return;
  }
  outV = preferSmInt ? makeScalarSmUIntPreferInt(mag) : makeScalarSmUInt(mag);
}

int tryApplyGcdLcmScalars(
    const EvalValue::ScalarValue& a,
    const EvalValue::ScalarValue& b,
    bool doLcm,
    EvalValue& outV) {
  SmUInt aU = 0;
  SmUInt bU = 0;
  if (tryGetExactNonNegativeSmUIntFromScalar(a, aU) && tryGetExactNonNegativeSmUIntFromScalar(b, bU)) {
    finishGcdLcmFromMagnitudes(aU, bU, doLcm, false, outV);
    return 0;
  }
  bool aNeg = false;
  bool bNeg = false;
  if (!tryGetExactSignMagnitudeFromScalar(a, aNeg, aU) || !tryGetExactSignMagnitudeFromScalar(b, bNeg, bU)) {
    return 1;
  }
  finishGcdLcmFromMagnitudes(aU, bU, doLcm, true, outV);
  return 0;
}

template <typename ScalarFn>
EvalValue mapBinaryBroadcast(
    const EvalValue& left,
    const EvalValue& right,
    ScalarFn&& scalarFn,
    bool& ok) {
  if (left.kind == ValueKind::Scalar && right.kind == ValueKind::Scalar) {
    EvalValue outS;
    ok = scalarFn(left.scalarValue, right.scalarValue, outS);
    return ok ? outS : makeScalar(0);
  }
  if (left.kind == ValueKind::Array && right.kind == ValueKind::Array) {
    if (left.arr.size() != right.arr.size()) {
      ok = false;
      return makeScalar(0);
    }
    std::vector<EvalValue> out;
    out.reserve(left.arr.size());
    for (std::size_t i = 0; i < left.arr.size(); ++i) {
      EvalValue outS;
      if (!scalarFn(left.arr[i], right.arr[i], outS)) {
        ok = false;
        return makeScalar(0);
      }
      out.emplace_back(std::move(outS));
    }
    return makeArrayFromScalars(out);
  }
  if (left.kind == ValueKind::Array) {
    std::vector<EvalValue> out;
    out.reserve(left.arr.size());
    for (std::size_t i = 0; i < left.arr.size(); ++i) {
      EvalValue outS;
      if (!scalarFn(left.arr[i], right.scalarValue, outS)) {
        ok = false;
        return makeScalar(0);
      }
      out.emplace_back(std::move(outS));
    }
    return makeArrayFromScalars(out);
  }
  std::vector<EvalValue> out;
  out.reserve(right.arr.size());
  for (std::size_t i = 0; i < right.arr.size(); ++i) {
    EvalValue outS;
    if (!scalarFn(left.scalarValue, right.arr[i], outS)) {
      ok = false;
      return makeScalar(0);
    }
    out.emplace_back(std::move(outS));
  }
  return makeArrayFromScalars(out);
}

EvalValue applyGcdLcmEvalValues(const EvalValue& a, const EvalValue& b, bool doLcm, int& status) {
  if (a.kind == ValueKind::Scalar && b.kind == ValueKind::Scalar) {
    EvalValue out = makeScalar(0);
    status = tryApplyGcdLcmScalars(a.scalarValue, b.scalarValue, doLcm, out);
    return out;
  }
  bool ok = true;
  const auto applyPair = [&](const EvalValue::ScalarValue& leftS, const EvalValue::ScalarValue& rightS, EvalValue& outS) -> bool {
    status = tryApplyGcdLcmScalars(leftS, rightS, doLcm, outS);
    return status == 0;
  };
  EvalValue result = mapBinaryBroadcast(a, b, applyPair, ok);
  if (!ok && status == 0) {
    status = 3;
  }
  return result;
}

void ddTwoSum(SmFloat a, SmFloat b, SmFloat& hi, SmFloat& lo) {
  hi = a + b;
  const SmFloat bb = hi - a;
  lo = (a - (hi - bb)) + (b - bb);
}

// SM_FIXED_WIDTH_BEGIN: exact product for IEEE binary64 (53-bit mantissa) using 64-bit integer arithmetic.
// Fixed widths on purpose; used only when SmFloat has a 53-bit mantissa (see ddMulExact).
void ddMulExactBinary64(double a, double b, double& hi, double& lo) {
  if (a == 0.0 || b == 0.0 || !std::isfinite(a) || !std::isfinite(b)) {
    hi = a * b;
    lo = 0.0;
    return;
  }
  const double sign = ((a < 0.0) != (b < 0.0)) ? -1.0 : 1.0;
  int ea = 0;
  int eb = 0;
  const double af = std::frexp(std::fabs(a), &ea);
  const double bf = std::frexp(std::fabs(b), &eb);
  const std::uint64_t ai = static_cast<std::uint64_t>(std::ldexp(af, 53));
  const std::uint64_t bi = static_cast<std::uint64_t>(std::ldexp(bf, 53));
  const std::uint64_t a0 = ai & 0xffffffffu;
  const std::uint64_t a1 = ai >> 32;
  const std::uint64_t b0 = bi & 0xffffffffu;
  const std::uint64_t b1 = bi >> 32;
  const std::uint64_t p00 = a0 * b0;
  const std::uint64_t p01 = a0 * b1;
  const std::uint64_t p10 = a1 * b0;
  const std::uint64_t p11 = a1 * b1;
  const std::uint64_t mid = (p00 >> 32) + (p01 & 0xffffffffu) + (p10 & 0xffffffffu);
  const std::uint64_t plo = (p00 & 0xffffffffu) | ((mid & 0xffffffffu) << 32);
  const std::uint64_t phi = p11 + (p01 >> 32) + (p10 >> 32) + (mid >> 32);
  auto bitLength64 = [](std::uint64_t x) {
    int n = 0;
    if ((x >> 32) != 0u) { n += 32; x >>= 32; }
    if ((x >> 16) != 0u) { n += 16; x >>= 16; }
    if ((x >> 8) != 0u) { n += 8; x >>= 8; }
    if ((x >> 4) != 0u) { n += 4; x >>= 4; }
    if ((x >> 2) != 0u) { n += 2; x >>= 2; }
    if ((x >> 1) != 0u) { n += 2; }
    else if (x != 0u) { n += 1; }
    return n;
  };
  const int bits = (phi != 0u) ? bitLength64(phi) + 64 : bitLength64(plo);
  int shift = bits > 53 ? bits - 53 : 0;
  std::uint64_t top = (shift == 0) ? plo : ((plo >> shift) | (phi << (64 - shift)));
  if (shift > 0) {
    const bool roundBit = ((plo >> (shift - 1)) & 1ull) != 0ull;
    const bool sticky = shift > 1 && (plo & ((1ull << (shift - 1)) - 1ull)) != 0ull;
    if (roundBit && (sticky || (top & 1ull) != 0ull)) {
      top += 1ull;
      if (top == (1ull << 53)) {
        top >>= 1;
        shift += 1;
      }
    }
  }
  const std::uint64_t subLo = top << shift;
  const std::uint64_t subHi = (shift == 0) ? 0ull : (top >> (64 - shift));
  const std::uint64_t remLo = plo - subLo;
  const std::uint64_t borrow = (plo < subLo) ? 1ull : 0ull;
  const std::uint64_t remHi = phi - subHi - borrow;
  long long remS = 0;
  if (remHi == 0ull) {
    remS = static_cast<long long>(remLo);
  } else if (remLo != 0ull) {
    remS = -static_cast<long long>((~remLo) + 1ull);
  }
  const int exp = ea + eb - 106 + shift;
  hi = std::ldexp(sign * static_cast<double>(top), exp);
  lo = (remS == 0) ? 0.0 : std::ldexp(sign * static_cast<double>(remS), exp - shift);
}
// SM_FIXED_WIDTH_END

// Exact product for any binary SmFloat (Veltkamp split + Dekker two-product): hi = RN(a*b), hi + lo == a*b.
void ddMulExactDekker(SmFloat a, SmFloat b, SmFloat& hi, SmFloat& lo) {
  hi = a * b;
  lo = static_cast<SmFloat>(0);
  if (a == 0 || b == 0 || !std::isfinite(a) || !std::isfinite(b) || !std::isfinite(hi)) {
    return;
  }
  const SmFloat ca = smartmath::kVeltkampSplitFactor * a;
  const SmFloat cb = smartmath::kVeltkampSplitFactor * b;
  if (!std::isfinite(ca) || !std::isfinite(cb)) {
    return;
  }
  const SmFloat ah = ca - (ca - a);
  const SmFloat al = a - ah;
  const SmFloat bh = cb - (cb - b);
  const SmFloat bl = b - bh;
  const SmFloat err = (((ah * bh - hi) + ah * bl) + al * bh) + al * bl;
  if (std::isfinite(err)) {
    lo = err;
  }
}

// Dispatch is a template so that the binary64 branch is only instantiated when SmFloat has a 53-bit mantissa.
template <typename F>
void ddMulExactBy(F a, F b, F& hi, F& lo, std::true_type) {
  double hd = 0.0;  // SM_FIXED_WIDTH
  double ld = 0.0;  // SM_FIXED_WIDTH
  ddMulExactBinary64(static_cast<double>(a), static_cast<double>(b), hd, ld);  // SM_FIXED_WIDTH
  hi = static_cast<F>(hd);
  lo = static_cast<F>(ld);
}

template <typename F>
void ddMulExactBy(F a, F b, F& hi, F& lo, std::false_type) {
  ddMulExactDekker(a, b, hi, lo);
}

void ddMulExact(SmFloat a, SmFloat b, SmFloat& hi, SmFloat& lo) {
  ddMulExactBy(a, b, hi, lo, std::integral_constant<bool, smartmath::kFloatHasBinary64Mantissa>());
}

void ddScale(SmFloat& hi, SmFloat& lo, SmFloat b) {
  SmFloat p1 = 0.0;
  SmFloat p0 = 0.0;
  ddMulExact(hi, b, p1, p0);
  if (!std::isfinite(p1)) {
    hi = p1;
    lo = 0.0;
    return;
  }
  SmFloat q1 = 0.0;
  SmFloat q0 = 0.0;
  ddMulExact(lo, b, q1, q0);
  SmFloat s1 = 0.0;
  SmFloat s0 = 0.0;
  ddTwoSum(p0, q1, s1, s0);
  SmFloat t1 = 0.0;
  SmFloat t0 = 0.0;
  ddTwoSum(s1, q0, t1, t0);
  s0 += t0;
  SmFloat r1 = 0.0;
  SmFloat r0 = 0.0;
  ddTwoSum(p1, t1, r1, r0);
  r0 += s0;
  ddTwoSum(r1, r0, hi, lo);
}

void ddDiv(SmFloat& hi, SmFloat& lo, SmFloat b) {
  const SmFloat qhi = hi / b;
  SmFloat p1 = 0.0;
  SmFloat p0 = 0.0;
  ddMulExact(qhi, b, p1, p0);
  const SmFloat rem = ((hi - p1) - p0) + lo;
  ddTwoSum(qhi, rem / b, hi, lo);
}

SmFloat nprProductFloat(SmFloat n, SmUInt r) {
  SmFloat hi = 1.0;
  SmFloat lo = 0.0;
  for (SmUInt i = 0; i < r; ++i) {
    ddScale(hi, lo, n - static_cast<SmFloat>(i));
    if (!std::isfinite(hi)) {
      break;
    }
  }
  return hi;
}

SmFloat ncrProductFloat(SmFloat n, SmUInt r) {
  SmFloat hi = 1.0;
  SmFloat lo = 0.0;
  const SmFloat rd = static_cast<SmFloat>(r);
  for (SmUInt i = 1; i <= r; ++i) {
    const SmFloat factor = n - rd + static_cast<SmFloat>(i);
    int eh = 0;
    int ef = 0;
    (void)std::frexp(hi, &eh);
    (void)std::frexp(factor, &ef);
    int scale = 0;
    if (eh + ef > smartmath::kFloatMaxExp2 - 44) {
      scale = eh + ef - (smartmath::kFloatMaxExp2 - 124);
      hi = std::ldexp(hi, -scale);
      lo = std::ldexp(lo, -scale);
    }
    ddScale(hi, lo, factor);
    if (!std::isfinite(hi)) {
      break;
    }
    ddDiv(hi, lo, static_cast<SmFloat>(i));
    if (scale != 0) {
      hi = std::ldexp(hi, scale);
      lo = std::ldexp(lo, scale);
    }
    if (!std::isfinite(hi)) {
      break;
    }
  }
  return hi;
}

bool tryApplyNcrNprScalar(
    const EvalValue::ScalarValue& nS,
    const EvalValue::ScalarValue& rS,
    bool doPerm,
    EvalValue& outS,
    int& status) {
  bool nNeg = false;
  bool rNeg = false;
  SmUInt nU = 0;
  SmUInt rU = 0;
  if (!tryGetExactSignMagnitudeFromScalar(nS, nNeg, nU) || !tryGetExactSignMagnitudeFromScalar(rS, rNeg, rU)) {
    status = 1;
    return false;
  }
  if (rNeg) {
    status = 2;
    return false;
  }
  if (rU == 0u) {
    status = 0;
    outS = makeScalarInt(1);
    return true;
  }
  if (!nNeg && rU > nU) {
    status = 0;
    outS = makeScalarInt(0);
    return true;
  }
  if (!nNeg) {
    SmUInt exact = 0;
    if (doPerm ? tryComputeNprSmUInt(nU, rU, exact) : tryComputeNcrSmUInt(nU, rU, exact)) {
      status = 0;
      outS = makeScalarSmUIntPreferInt(exact);
      return true;
    }
    status = 0;
    const SmFloat nD = static_cast<SmFloat>(nU);
    if (doPerm) {
      outS = makeScalar(nprProductFloat(nD, rU));
    } else {
      SmUInt rEff = rU;
      if ((nU - rU) < rEff) {
        rEff = nU - rU;
      }
      outS = makeScalar(ncrProductFloat(nD, rEff));
    }
    return true;
  }
  if (doPerm) {
    if (nU <= static_cast<SmUInt>(kIntMax)) {
      SmInt acc = 1;
      SmInt term = -static_cast<SmInt>(nU);
      bool exact = true;
      for (SmUInt i = 0; i < rU; ++i) {
        if (!tryMulSmIntChecked(acc, term, acc)) {
          exact = false;
          break;
        }
        if (i + 1u == rU) {
          break;
        }
        if (term == kIntMin) {
          exact = false;
          break;
        }
        --term;
      }
      if (exact) {
        status = 0;
        outS = makeScalarInt(acc);
        return true;
      }
    }
    status = 0;
    outS = makeScalar(nprProductFloat(-static_cast<SmFloat>(nU), rU));
    return true;
  }
  if (rU <= kUIntMax - nU) {
    const SmUInt top = nU + rU - 1u;
    SmUInt comb = 0;
    if (tryComputeNcrSmUInt(top, rU, comb)) {
      status = 0;
      if ((rU & 1u) == 0u) {
        outS = makeScalarSmUIntPreferInt(comb);
      } else if (comb <= static_cast<SmUInt>(kIntMax)) {
        outS = makeScalarInt(-static_cast<SmInt>(comb));
      } else {
        outS = makeScalar(-static_cast<SmFloat>(comb));
      }
      return true;
    }
  }
  status = 0;
  outS = makeScalar(ncrProductFloat(-static_cast<SmFloat>(nU), rU));
  return true;
}

EvalValue applyNcrNprEvalValues(
    const EvalValue& n,
    const EvalValue& r,
    bool doPerm,
    int& status) {
  bool ok = true;
  const auto applyPair = [&](const EvalValue::ScalarValue& nS, const EvalValue::ScalarValue& rS,
                             EvalValue& outS) -> bool {
    return tryApplyNcrNprScalar(nS, rS, doPerm, outS, status);
  };
  EvalValue result = mapBinaryBroadcast(n, r, applyPair, ok);
  if (!ok && status == 0) {
    status = 3;
  }
  return result;
}

bool tryApplyModScalars(
    EvalContext& ctx,
    const std::string& fnName,
    const EvalValue::ScalarValue& aS,
    const EvalValue::ScalarValue& bS,
    EvalValue& outS) {
  if (aS.hasExactSmUInt() && bS.hasExactSmUInt() && (!aS.hasExactSmInt() || !bS.hasExactSmInt())) {
    if (bS.exactUInt == 0u) {
      ctx.failCall(CallErrorId::Numeric, fnName);
      return false;
    }
    outS = makeScalarSmUInt(aS.exactUInt % bS.exactUInt);
    return true;
  }
  bool aNeg = false;
  bool bNeg = false;
  SmUInt aMag = 0;
  SmUInt bMag = 0;
  if (tryGetExactSignMagnitudeFromScalar(aS, aNeg, aMag) && tryGetExactSignMagnitudeFromScalar(bS, bNeg, bMag)) {
    if (bMag == 0u) {
      ctx.failCall(CallErrorId::Numeric, fnName);
      return false;
    }
    outS = makeScalarFromSignMagnitude(aNeg, aMag % bMag);
    return true;
  }
  const FloatModuloStatus floatMod = tryApplyFloatModulo(aS, bS, outS);
  if (floatMod == FloatModuloStatus::Applied) {
    return true;
  }
  if (floatMod == FloatModuloStatus::ZeroDivisor || floatMod == FloatModuloStatus::NumericRange) {
    ctx.failCall(CallErrorId::Numeric, fnName);
    return false;
  }
  ctx.fail(ParseErrorId::ModuloIntegerOperands);
  return false;
}

EvalValue mapBinaryBuiltinMathFunction(
    const EvalValue& left,
    const EvalValue& right,
    BuiltinFunctionId id,
    bool& ok,
    bool supportComplexNumbers) {
  ok = true;
  const bool isLog = (id == BuiltinFunctionId::Log);
  SmFloat (*binaryFn)(SmFloat, SmFloat) = nullptr;
  if (!isLog) {
    if (id == BuiltinFunctionId::Atan2) {
      binaryFn = std::atan2;
    } else if (id == BuiltinFunctionId::Hypot) {
      binaryFn = calcHypotBasic;
    } else {
      ok = false;
      return makeScalar(0);
    }
  }

  auto applyScalarValue = [&](const EvalValue::ScalarValue& l, const EvalValue::ScalarValue& r, EvalValue& outS) -> bool {
#if SMARTMATH_COMPLEX_NUMBERS
    if (supportComplexNumbers && id == BuiltinFunctionId::Hypot &&
        (scalarHasNonzeroImaginaryPart(l) || scalarHasNonzeroImaginaryPart(r))) {
      SmFloat ar = 0.0;
      SmFloat ai = 0.0;
      SmFloat br = 0.0;
      SmFloat bi = 0.0;
      scalarLoadCartesian(l, ar, ai);
      scalarLoadCartesian(r, br, bi);
      if (!std::isfinite(ar) || !std::isfinite(ai) || !std::isfinite(br) || !std::isfinite(bi)) {
        outS = makeScalar(std::numeric_limits<SmFloat>::quiet_NaN());
        return true;
      }
      const SmFloat ml = std::hypot(ar, ai);
      const SmFloat mr = std::hypot(br, bi);
      outS = makeScalarMaybeExact(std::hypot(ml, mr));
      return true;
    }
#endif
    SmFloat outD = 0.0;
    if (isLog) {
#if SMARTMATH_COMPLEX_NUMBERS
      if (!supportComplexNumbers) {
#endif
        if (l.scalar <= 0.0 || r.scalar <= 0.0 || r.scalar == 1.0) {
          return false;
        }
        outD = std::log(l.scalar) / std::log(r.scalar);
        outS = makeScalarMaybeExact(outD);
        return true;
#if SMARTMATH_COMPLEX_NUMBERS
      }
      SmFloat ar = 0.0;
      SmFloat ai = 0.0;
      SmFloat br = 0.0;
      SmFloat bi = 0.0;
      scalarLoadCartesian(l, ar, ai);
      scalarLoadCartesian(r, br, bi);
      const bool pureReal =
          !scalarHasNonzeroImaginaryPart(l) && !scalarHasNonzeroImaginaryPart(r) && ai == 0.0 && bi == 0.0;
      if (pureReal && ar > 0.0 && br > 0.0 && br != 1.0) {
        outD = std::log(ar) / std::log(br);
        outS = makeScalarMaybeExact(outD);
        return true;
      }
      if (!std::isfinite(ar) || !std::isfinite(ai) || !std::isfinite(br) || !std::isfinite(bi)) {
        outS = makeScalarComplexFromFloats(
            std::numeric_limits<SmFloat>::quiet_NaN(), std::numeric_limits<SmFloat>::quiet_NaN());
        return true;
      }
      // Same domain errors as real-only log: log of 0, base 0, base 1.
      if ((ar == 0.0 && ai == 0.0) || (br == 0.0 && bi == 0.0) || (br == 1.0 && bi == 0.0)) {
        return false;
      }
      SmFloat lnr = 0.0;
      SmFloat lni = 0.0;
      SmFloat rnr = 0.0;
      SmFloat rni = 0.0;
      scalarPrincipalLnCartesian(ar, ai, lnr, lni);
      scalarPrincipalLnCartesian(br, bi, rnr, rni);
      const SmFloat den = rnr * rnr + rni * rni;
      if (den == 0.0) {
        outS = makeScalarComplexFromFloats(
            std::numeric_limits<SmFloat>::quiet_NaN(), std::numeric_limits<SmFloat>::quiet_NaN());
        return true;
      }
      SmFloat outRe = (lnr * rnr + lni * rni) / den;
      SmFloat outIm = (lni * rnr - lnr * rni) / den;
      outS = makeScalarComplexFromFloats(outRe, outIm);
      return true;
#endif
    }
    if (id == BuiltinFunctionId::Hypot) {
      EvalValue hv;
      if (tryApplyHypotExactScalars(l, r, hv)) {
        outS = hv;
        return true;
      }
    }
    outD = binaryFn(l.scalar, r.scalar);
    outS = makeScalarMaybeExact(outD);
    return true;
  };

  return mapBinaryBroadcast(left, right, applyScalarValue, ok);
}

EvalValue builtinApplyClamp(
    EvalContext& ctx,
    const EvalValue& valueV,
    const EvalValue& minV,
    const EvalValue& maxV,
    bool supportComplexNumbers,
    bool supportTimeValues) {
  if (minV.kind != ValueKind::Scalar || maxV.kind != ValueKind::Scalar) {
    ctx.failCall(CallErrorId::ScalarMinMax, getFunctionName(BuiltinFunctionId::Clamp));
    return makeScalar(0);
  }
#if SMARTMATH_TIME_VALUES
  auto scalarIsTimeKind = [](const EvalValue::ScalarValue& s) {
    return s.scalarKind == ScalarKind::Time;
  };
  bool timeHit = false;
  if (supportTimeValues) {
    if (valueV.kind != ValueKind::Scalar) {
      for (const auto& item : valueV.arr) {
        if (scalarIsTimeKind(item)) {
          timeHit = true;
          break;
        }
      }
    } else {
      timeHit = scalarIsTimeKind(valueV.scalarValue);
    }
    timeHit = timeHit || scalarIsTimeKind(minV.scalarValue) || scalarIsTimeKind(maxV.scalarValue);
  }
  if (timeHit) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return makeScalar(0);
  }
#endif
#if SMARTMATH_COMPLEX_NUMBERS
  if (supportComplexNumbers &&
      (evalValueHasNonzeroImaginary(valueV) || evalValueHasNonzeroImaginary(minV) ||
          evalValueHasNonzeroImaginary(maxV))) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return makeScalar(0);
  }
#endif
  if (valueV.kind != ValueKind::Scalar && valueV.kind != ValueKind::Array) {
    ctx.failCall(CallErrorId::Numeric, getFunctionName(BuiltinFunctionId::Clamp));
    return makeScalar(0);
  }
  const EvalValue::ScalarValue& minSv = minV.scalarValue;
  const EvalValue::ScalarValue& maxSv = maxV.scalarValue;
  return mapUnaryEvalValue(valueV, [&minSv, &maxSv](const EvalValue::ScalarValue& s) -> EvalValue {
    return scalarFromScalarValue(clampScalarValue(s, minSv, maxSv));
  });
}

// Builtins are lowercase a-z except names with digits (atan2, log10). Skip hash lookup for other idents with digit/_ (e.g. myconst1).
bool identMayBeBareBuiltinName(const char* begin, const char* end) {
  if (!identHasDigitOrUnderscore(begin, end)) {
    return true;
  }
  std::string low;
  assignLowerIdentFromRange(low, begin, end);
  BuiltinFunctionId bid = BuiltinFunctionId::Count;
  return tryGetBuiltinFunctionId(low, bid);
}

bool identMayBeBareBuiltinName(const std::string& ident) {
  return identMayBeBareBuiltinName(ident.data(), ident.data() + ident.size());
}

int cmpSignMagnitude(bool aNeg, SmUInt aMag, bool bNeg, SmUInt bMag);

bool tryAbsDiffSignMagnitude(bool aNeg, SmUInt aMag, bool bNeg, SmUInt bMag, SmUInt& dist) {
  if (aNeg == bNeg) {
    dist = (aMag >= bMag) ? (aMag - bMag) : (bMag - aMag);
    return true;
  }
  return tryAddSmUIntChecked(aMag, bMag, dist);
}

// Returns 0 for an empty span, or kUIntMax when the distance does not fit SmUInt.
SmUInt estimateRangeItemCountSignMag(
    bool startNeg, SmUInt startMag, bool stopNeg, SmUInt stopMag, bool stepNeg, SmUInt stepMag) {
  const int startVsStop = cmpSignMagnitude(startNeg, startMag, stopNeg, stopMag);
  if (!stepNeg) {
    if (startVsStop >= 0) {
      return 0;
    }
  } else if (startVsStop <= 0) {
    return 0;
  }
  SmUInt dist = 0;
  if (!tryAbsDiffSignMagnitude(startNeg, startMag, stopNeg, stopMag, dist)) {
    return kUIntMax;
  }
  if (dist == 0u || stepMag == 0u) {
    return 0;
  }
  return (dist - 1u) / stepMag + 1u;
}

bool tryAddSignMagnitudeStep(bool& curNeg, SmUInt& curMag, bool stepNeg, SmUInt stepMag) {
  if (!stepNeg) {
    if (!curNeg) {
      return tryAddSmUIntChecked(curMag, stepMag, curMag);
    }
    if (stepMag <= curMag) {
      curMag -= stepMag;
      if (curMag == 0u) {
        curNeg = false;
      }
      return true;
    }
    curNeg = false;
    curMag = stepMag - curMag;
    return true;
  }
  if (curNeg) {
    return tryAddSmUIntChecked(curMag, stepMag, curMag);
  }
  if (stepMag <= curMag) {
    curMag -= stepMag;
    return true;
  }
  curNeg = true;
  curMag = stepMag - curMag;
  return curMag <= kIntMinMag;
}

int netRoundParenDepthBetween(const char* lo, const char* hiExclusive) {
  int d = 0;
  for (const char* q = lo; q < hiExclusive; ++q) {
    if (*q == '(') {
      ++d;
    } else if (*q == ')') {
      --d;
    }
  }
  return d;
}

enum class NumericLiteralRoute { Plain, ColonTime, CompactTime };

bool isDecimalRadixPrefixedAt(const char* p) {
  if (p[0] != '0') {
    return false;
  }
  const char px = static_cast<char>(std::tolower(static_cast<unsigned char>(p[1])));
  return px == 'x' || px == 'b' || px == 'o';
}

#if SMARTMATH_TIME_VALUES
bool scanColonTimeLiteralEnd(const char* p0, const char*& outEnd) {
  if (*p0 < '0' || *p0 > '9' || isDecimalRadixPrefixedAt(p0)) {
    return false;
  }
  const char* q = p0;
  bool hasColon = false;
  while ((*q >= '0' && *q <= '9') || *q == ':' || *q == '.') {
    if (*q == ':') {
      hasColon = true;
    }
    ++q;
  }
  if (!hasColon) {
    return false;
  }
  outEnd = q;
  return true;
}

bool peekCompactTimeSuffixAfterDigitRun(const char* digitEnd) {
  if (digitEnd == nullptr) {
    return false;
  }
  const char* r = digitEnd;
  while (*r == ' ' || *r == '\t') {
    ++r;
  }
  if (*r == 'm' && r[1] == 's') {
    return true;
  }
  if (*r == 'd' || *r == 'h' || *r == 's') {
    return true;
  }
  if (*r == 'm') {
    return true;
  }
  return false;
}
#endif

const char* advancePastOptionalFraction(const char* q) {
  if (*q == '.') {
    ++q;
    while (*q >= '0' && *q <= '9') {
      ++q;
    }
  }
  return q;
}

NumericLiteralRoute classifyNumericLiteralRoute(
    const char* p,
    bool colonIsSliceSyntax = false) {
  if (*p < '0' || *p > '9') {
    return NumericLiteralRoute::Plain;
  }
  if (isDecimalRadixPrefixedAt(p)) {
    return NumericLiteralRoute::Plain;
  }
  const char* q = p;
  while (*q >= '0' && *q <= '9') {
    ++q;
  }
  q = advancePastOptionalFraction(q);
  if (*q == 'e' || *q == 'E') {
    ++q;
    if (*q == '+' || *q == '-') {
      ++q;
    }
    while (*q >= '0' && *q <= '9') {
      ++q;
    }
  }
  if (*q != ':') {
    const char* digitEnd = p;
    while (*digitEnd >= '0' && *digitEnd <= '9') {
      ++digitEnd;
    }
#if SMARTMATH_TIME_VALUES
    if (peekCompactTimeSuffixAfterDigitRun(digitEnd)) {
      return NumericLiteralRoute::CompactTime;
    }
#endif
    return NumericLiteralRoute::Plain;
  }
  // Inside ``[...]``, a ``:`` is slice syntax unless a ``(`` opened after that ``[``.
  // ``(a[1:30])`` stays a slice; ``a[(1:30)]`` still parses ``1:30`` as time.
  if (colonIsSliceSyntax) {
    return NumericLiteralRoute::Plain;
  }
#if SMARTMATH_TIME_VALUES
  const char* colonEnd = nullptr;
  if (scanColonTimeLiteralEnd(p, colonEnd)) {
    return NumericLiteralRoute::ColonTime;
  }
#endif
  return NumericLiteralRoute::Plain;
}

const char* scanDecimalNumericLiteralEnd(const char* p) {
  if (!p || !*p) {
    return p;
  }
  if (*p == '+') {
    ++p;
  }
  const char* q = p;
  bool anyDigit = false;
  while (*q >= '0' && *q <= '9') {
    anyDigit = true;
    ++q;
  }
  if (*q == '.') {
    const char* afterFrac = advancePastOptionalFraction(q);
    if (afterFrac != q) {
      anyDigit = true;
      q = afterFrac;
    }
  }
  if (*q == 'e' || *q == 'E') {
    const char* e = q + 1;
    if (*e == '+' || *e == '-') {
      ++e;
    }
    if (*e >= '0' && *e <= '9') {
      while (*e >= '0' && *e <= '9') {
        ++e;
      }
      q = e;
    }
  }
  return anyDigit ? q : p;
}

// Midpoint of lower <= upper without overflow: opposite signs cannot overflow when added, same signs use the half distance.
SmFloat floatMidpoint(SmFloat lower, SmFloat upper) {
  if ((lower < 0) != (upper < 0)) {
    return (lower + upper) / static_cast<SmFloat>(2);
  }
  return lower + (upper - lower) / static_cast<SmFloat>(2);
}

constexpr int kRatioWideLimbs = 8;
constexpr int kRatioWideLimbBits = kIntBits;

struct RatioWide {
  SmUInt limb[kRatioWideLimbs];
};

void ratioWideClear(RatioWide& w) {
  for (int i = 0; i < kRatioWideLimbs; ++i) {
    w.limb[i] = 0;
  }
}

void ratioWideFromSmUInt(RatioWide& w, SmUInt v) {
  ratioWideClear(w);
  w.limb[0] = v;
}

bool ratioWideIsZero(const RatioWide& w) {
  for (int i = 0; i < kRatioWideLimbs; ++i) {
    if (w.limb[i] != 0) {
      return false;
    }
  }
  return true;
}

int ratioWideCmp(const RatioWide& a, const RatioWide& b) {
  for (int i = kRatioWideLimbs - 1; i >= 0; --i) {
    if (a.limb[i] < b.limb[i]) {
      return -1;
    }
    if (a.limb[i] > b.limb[i]) {
      return 1;
    }
  }
  return 0;
}

void ratioWideMulSmUIntFull(SmUInt a, SmUInt b, SmUInt& lo, SmUInt& hi) {
  const int half = kRatioWideLimbBits / 2;
  const SmUInt mask = (static_cast<SmUInt>(1) << half) - 1u;
  const SmUInt a0 = a & mask;
  const SmUInt a1 = a >> half;
  const SmUInt b0 = b & mask;
  const SmUInt b1 = b >> half;
  const SmUInt p00 = a0 * b0;
  const SmUInt p01 = a0 * b1;
  const SmUInt p10 = a1 * b0;
  const SmUInt p11 = a1 * b1;
  const SmUInt mid = (p00 >> half) + (p01 & mask) + (p10 & mask);
  lo = (p00 & mask) | ((mid & mask) << half);
  hi = p11 + (p01 >> half) + (p10 >> half) + (mid >> half);
}

bool ratioWideMulSmUInt(RatioWide& w, SmUInt m) {
  SmUInt carry = 0;
  for (int i = 0; i < kRatioWideLimbs; ++i) {
    SmUInt lo = 0;
    SmUInt hi = 0;
    ratioWideMulSmUIntFull(w.limb[i], m, lo, hi);
    const SmUInt sum = lo + carry;
    const SmUInt carryFromAdd = (sum < lo) ? 1u : 0u;
    w.limb[i] = sum;
    carry = hi + carryFromAdd;
  }
  return carry == 0;
}

bool ratioWideShl(RatioWide& w, int bits) {
  if (bits < 0) {
    return false;
  }
  while (bits >= kRatioWideLimbBits) {
    for (int i = kRatioWideLimbs - 1; i > 0; --i) {
      w.limb[i] = w.limb[i - 1];
    }
    w.limb[0] = 0;
    bits -= kRatioWideLimbBits;
    if (w.limb[kRatioWideLimbs - 1] != 0 && bits > 0) {
      return false;
    }
  }
  if (bits == 0) {
    return true;
  }
  SmUInt carry = 0;
  const int remain = kRatioWideLimbBits - bits;
  for (int i = 0; i < kRatioWideLimbs; ++i) {
    const SmUInt nextCarry = w.limb[i] >> remain;
    w.limb[i] = (w.limb[i] << bits) | carry;
    carry = nextCarry;
  }
  return carry == 0;
}

void ratioWideAbsDiff(RatioWide& out, const RatioWide& a, const RatioWide& b) {
  const RatioWide& hi = (ratioWideCmp(a, b) >= 0) ? a : b;
  const RatioWide& lo = (ratioWideCmp(a, b) >= 0) ? b : a;
  SmUInt borrow = 0;
  for (int i = 0; i < kRatioWideLimbs; ++i) {
    const SmUInt sub = lo.limb[i] + borrow;
    const SmUInt nextBorrow = (hi.limb[i] < sub || sub < lo.limb[i]) ? 1u : 0u;
    out.limb[i] = hi.limb[i] - sub;
    borrow = nextBorrow;
  }
}

bool ratioWideFromFloatSignificand(RatioWide& w, SmFloat frac) {
  ratioWideClear(w);
  SmFloat t = frac;
  for (int i = 0; i < kFloatMantDigits; ++i) {
    t = std::ldexp(t, 1);
    const bool bit = t >= static_cast<SmFloat>(1);
    if (bit) {
      t -= static_cast<SmFloat>(1);
    }
    if (!ratioWideShl(w, 1)) {
      return false;
    }
    if (bit) {
      w.limb[0] |= static_cast<SmUInt>(1);
    }
  }
  return !ratioWideIsZero(w);
}

bool ratioExactAbsError(SmFloat v, SmInt p, SmUInt q, RatioWide& err) {
  ratioWideClear(err);
  if (q == 0 || p < 0) {
    return false;
  }
  int exp = 0;
  const SmFloat frac = std::frexp(v, &exp);
  const int k = exp - kFloatMantDigits;
  RatioWide left;
  RatioWide right;
  if (!ratioWideFromFloatSignificand(left, frac)) {
    return false;
  }
  if (!ratioWideMulSmUInt(left, q)) {
    return false;
  }
  ratioWideFromSmUInt(right, static_cast<SmUInt>(p));
  if (k >= 0) {
    if (!ratioWideShl(left, k)) {
      return false;
    }
  } else if (!ratioWideShl(right, -k)) {
    return false;
  }
  ratioWideAbsDiff(err, left, right);
  return true;
}

bool ratioExactErrLess(SmFloat v, SmInt p1, SmUInt q1, SmInt p2, SmUInt q2) {
  RatioWide e1;
  RatioWide e2;
  if (!ratioExactAbsError(v, p1, q1, e1) || !ratioExactAbsError(v, p2, q2, e2)) {
    return false;
  }
  if (!ratioWideMulSmUInt(e1, q2) || !ratioWideMulSmUInt(e2, q1)) {
    return false;
  }
  return ratioWideCmp(e1, e2) < 0;
}

bool tryRatioCfTerm(SmInt a, SmInt p0, SmInt p1, SmInt q0, SmInt q1, SmInt& p, SmInt& q) {
  SmInt ap = 0;
  SmInt aq = 0;
  if (a < 0) {
    return false;
  }
  if (!tryMulSmIntChecked(a, p1, ap) || !tryAddSmIntChecked(ap, p0, p)) {
    return false;
  }
  if (!tryMulSmIntChecked(a, q1, aq) || !tryAddSmIntChecked(aq, q0, q)) {
    return false;
  }
  return q > 0;
}

bool tryRatioSemiconvergent(SmInt p1, SmInt q1, SmInt p0, SmInt q0, SmInt h, SmInt& p, SmInt& q) {
  SmInt hp = 0;
  SmInt hq = 0;
  if (h < 0) {
    return false;
  }
  // Intermediate fractions toward the next convergent: (h * p1 + p0) / (h * q1 + q0).
  if (!tryMulSmIntChecked(h, p1, hp) || !tryAddSmIntChecked(hp, p0, p)) {
    return false;
  }
  if (!tryMulSmIntChecked(h, q1, hq) || !tryAddSmIntChecked(hq, q0, q)) {
    return false;
  }
  return q > 0;
}

struct RatioRationalSearch {
  const SmFloat v;
  SmInt bestP = 0;
  SmUInt bestQ = 1;
  bool haveBest = false;

  explicit RatioRationalSearch(SmFloat vIn) : v(vIn) {}

  bool consider(SmInt p, SmUInt q) {
    if (q == 0 || q > static_cast<SmUInt>(RATIO_MAX_DENOMINATOR) || p < 0) {
      return false;
    }
    RatioWide err;
    if (!ratioExactAbsError(v, p, q, err)) {
      return false;
    }
    if (!haveBest || ratioExactErrLess(v, p, q, bestP, bestQ)) {
      bestP = p;
      bestQ = q;
      haveBest = true;
      return ratioWideIsZero(err);
    }
    return false;
  }

  bool semiconvergentAbsNumLess(SmInt p1, SmInt q1, SmInt p0, SmInt q0, SmInt h1,
                                SmInt h2) const {
    SmInt qh1 = 0;
    SmInt qh2 = 0;
    SmInt ph1 = 0;
    SmInt ph2 = 0;
    if (!tryRatioSemiconvergent(p1, q1, p0, q0, h1, ph1, qh1) ||
        !tryRatioSemiconvergent(p1, q1, p0, q0, h2, ph2, qh2)) {
      return false;
    }
    return ratioExactErrLess(v, ph1, static_cast<SmUInt>(qh1), ph2, static_cast<SmUInt>(qh2));
  }

  void scanSemiconvergentRange(SmInt p1, SmInt q1, SmInt p0, SmInt q0, SmInt hMax) {
    if (hMax < 0) {
      return;
    }
    if (hMax <= RATIO_SEMICONV_LINEAR_THRESH) {
      for (SmInt h = 0; h <= hMax; ++h) {
        SmInt p = 0;
        SmInt q = 0;
        if (!tryRatioSemiconvergent(p1, q1, p0, q0, h, p, q)) {
          return;
        }
        if (consider(p, static_cast<SmUInt>(q))) {
          return;
        }
      }
      return;
    }
    SmInt lo = 0;
    SmInt hi = hMax;
    if (consider(p1, static_cast<SmUInt>(q1))) {
      return;
    }
    while (hi - lo > 2) {
      const SmInt span = hi - lo;
      const SmInt m1 = lo + span / 3;
      const SmInt m2 = hi - span / 3;
      if (semiconvergentAbsNumLess(p1, q1, p0, q0, m1, m2)) {
        hi = m2;
      } else {
        lo = m1;
      }
    }
    for (SmInt h = lo; h <= hi; ++h) {
      SmInt p = 0;
      SmInt q = 0;
      if (!tryRatioSemiconvergent(p1, q1, p0, q0, h, p, q)) {
        return;
      }
      if (consider(p, static_cast<SmUInt>(q))) {
        return;
      }
    }
  }
};

bool tryExactPower10Rational(SmFloat v, RatioRationalSearch& search) {
  for (int k = 1; k <= RATIO_MAX_POWER10_EXP; ++k) {
    const SmUInt denPow = pow10SmUInt(k);
    const SmFloat scaled = v * static_cast<SmFloat>(denPow);
    SmInt n = 0;
    if (!tryRoundFloatToSmInt(scaled, n) || n == 0) {
      continue;
    }
    SmFloat scaleErr = RATIO_APPROX_EPS * std::fabs(scaled);
    if (scaleErr < RATIO_APPROX_EPS) {
      scaleErr = RATIO_APPROX_EPS;
    }
    if (std::fabs(scaled - static_cast<SmFloat>(n)) > scaleErr) {
      continue;
    }
    const SmInt denPowLong = static_cast<SmInt>(denPow);
    const SmInt g = gcdSmInt(n, denPowLong);
    const SmInt candNum = n / g;
    const SmUInt candDen = static_cast<SmUInt>(denPowLong / g);
    if (candDen == 0) {
      continue;
    }
    RatioWide err;
    if (!ratioExactAbsError(v, candNum, candDen, err)) {
      continue;
    }
    if (!search.haveBest || ratioExactErrLess(v, candNum, candDen, search.bestP, search.bestQ)) {
      search.bestP = candNum;
      search.bestQ = candDen;
      search.haveBest = true;
      if (ratioWideIsZero(err)) {
        return true;
      }
    }
  }
  return false;
}

bool tryApproximateRational(SmFloat x, SmInt& num, SmUInt& den) {
  if (std::isnan(x) || std::isinf(x)) {
    return false;
  }
  const bool neg = x < 0.0;
  const SmFloat v = std::fabs(x);
  SmFloat scale = v;
  if (scale < 1.0) {
    scale = 1.0;
  }
  const SmFloat tol = RATIO_APPROX_EPS * scale;
  if (v < tol) {
    num = 0;
    den = 1;
    return true;
  }
  RatioRationalSearch search(v);
  SmInt p0 = 0;
  SmInt p1 = 1;
  SmInt q0 = 1;
  SmInt q1 = 0;
  SmFloat frac = v;
  for (int i = 0; i < RATIO_MAX_CF_TERMS; ++i) {
    SmFloat ipart = 0.0;
    const SmFloat t = std::modf(frac, &ipart);
    const SmInt a = static_cast<SmInt>(ipart);
    SmInt p = 0;
    SmInt q = 0;
    if (!tryRatioCfTerm(a, p0, p1, q0, q1, p, q)) {
      break;
    }
    if (q > RATIO_MAX_DENOMINATOR) {
      if (q1 > 0 && q0 > 0) {
        const SmInt hMax = (RATIO_MAX_DENOMINATOR - q0) / q1;
        search.scanSemiconvergentRange(p1, q1, p0, q0, hMax);
      }
      break;
    }
    if (search.consider(p, static_cast<SmUInt>(q))) {
      break;
    }
    if (t <= RATIO_APPROX_EPS) {
      break;
    }
    frac = 1.0 / t;
    p0 = p1;
    p1 = p;
    q0 = q1;
    q1 = q;
  }
  if (v <= 1.0 / static_cast<SmFloat>(RATIO_MAX_DENOMINATOR)) {
    tryExactPower10Rational(v, search);
  }
  if (search.bestP == 0) {
    num = 0;
    den = 1;
    return true;
  }
  const SmInt g = gcdSmInt(search.bestP, static_cast<SmInt>(search.bestQ));
  num = search.bestP / g;
  den = static_cast<SmUInt>(static_cast<SmInt>(search.bestQ) / g);
  if (neg) {
    num = -num;
  }
  return true;
}

void setBinaryBuiltinBroadcastFailure(
    EvalContext& ctx,
    const std::string& fnName,
    const EvalValue& left,
    const EvalValue& right,
    int pairStatus) {
  if (pairStatus == 1) {
    ctx.failCall(CallErrorId::IntegerValues, fnName);
    return;
  }
  const bool mismatchedLengths = left.kind == ValueKind::Array &&
                                 right.kind == ValueKind::Array &&
                                 left.arr.size() != right.arr.size();
  if (pairStatus == 3 || mismatchedLengths) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return;
  }
  if (!ctx.parseError && ctx.errorText.empty()) {
    ctx.failCall(CallErrorId::Numeric, fnName);
  }
}

bool isReservedBuiltinConstantName(const std::string& nameText, bool supportTimeValues) {
  if (nameText == STR_PI || nameText == STR_E || nameText == STR_INF || nameText == STR_NAN) {
    return true;
  }
  return supportTimeValues &&
         (nameText == STR_MILLISECOND || nameText == STR_SECOND || nameText == STR_MINUTE ||
          nameText == STR_HOUR || nameText == STR_DAY);
}

bool reservedConstantIdent(
    const std::string& ident,
    bool supportComplexNumbers,
    bool supportTimeValues) {
#if SMARTMATH_COMPLEX_NUMBERS
  if (supportComplexNumbers && toLower(ident) == STR_I) {
    return true;
  }
#else
  (void)supportComplexNumbers;
#endif
  return isReservedBuiltinConstantName(ident, supportTimeValues);
}

std::string validateParameterNames(
    const std::vector<std::string>& fnParams,
    bool supportComplexNumbers,
    bool supportTimeValues) {
  std::unordered_map<std::string, bool> seen;
  for (const auto& p : fnParams) {
    if (seen.find(p) != seen.end()) {
      return std::string(STR_DUPLICATE_PARAMETER_NAME_COLON) + p;
    }
    if (p == STR_ANS) {
      return std::string(STR_RESERVED_BUILTIN_VARIABLE_NAME_COLON) + p;
    }
    if (reservedConstantIdent(p, supportComplexNumbers, supportTimeValues)) {
      return std::string(STR_RESERVED_CONSTANT_NAME_COLON) + p;
    }
    if (isReservedFunctionName(p)) {
      return std::string(STR_RESERVED_FUNCTION_PARAM_NAME_COLON) + p;
    }
    seen[p] = true;
  }
  return "";
}

bool isReservedBuiltinVariableNameForUserFunctionDefinition(const std::string& fnName) {
  std::string lowered = fnName;
  std::transform(lowered.begin(), lowered.end(), lowered.begin(), [](unsigned char c) {
    return static_cast<char>(std::tolower(c));
  });
  return lowered == STR_ANS;
}

bool isPercentPostfixContext(const char* p) {
  if (p == nullptr || *p != '%') {
    return false;
  }
  const char* q = p + 1;
  while (*q && isParserSpaceByte(*q)) {
    ++q;
  }
  if (*q == '\0') return true;
  if (*q == ')' || *q == ']' || *q == '}' || *q == ',' || *q == ';') return true;
  if (*q == '+' || *q == '-' || *q == '*' || *q == '/' || *q == '^') return true;
  if (*q == '<' || *q == '>' || *q == '=' || *q == '!') return true;
  if (*q == '&' || *q == '|') return true;
  return false;
}

bool percentTailStartsPower(const char* percentPtr) {
  if (!isPercentPostfixContext(percentPtr)) {
    return false;
  }
  const char* q = percentPtr + 1;
  while (*q && isParserSpaceByte(*q)) {
    ++q;
  }
  return q[0] == '*' && q[1] == '*';
}

// Three-way compare of two sign-magnitude integers (zero is never negative).
int cmpSignMagnitude(bool aNeg, SmUInt aMag, bool bNeg, SmUInt bMag) {
  if (aMag == 0u) {
    aNeg = false;
  }
  if (bMag == 0u) {
    bNeg = false;
  }
  if (aNeg != bNeg) {
    return aNeg ? -1 : 1;
  }
  const int c = (aMag < bMag) ? -1 : ((aMag > bMag) ? 1 : 0);
  return aNeg ? -c : c;
}

// Exact three-way compare of an integer (sign-magnitude) with a float that is not NaN.
int cmpSignMagnitudeWithFloat(bool neg, SmUInt mag, SmFloat f) {
  if (mag == 0u) {
    neg = false;
  }
  const SmFloat fa = std::fabs(f);
  const bool fNeg = (f < 0) && (fa != 0);
  if (neg != fNeg) {
    return neg ? -1 : 1;
  }
  int c = 0;
  if (fa >= smartmath::kFloatSmUIntBound) {
    c = -1;  // |f| exceeds every SmUInt magnitude (this includes infinity)
  } else {
    const SmFloat fl = std::floor(fa);
    const SmUInt u = static_cast<SmUInt>(fl);
    if (mag < u) {
      c = -1;
    } else if (mag > u) {
      c = 1;
    } else if (fa > fl) {
      c = -1;
    }
  }
  return neg ? -c : c;
}

// Real three-way compare, neither operand NaN. SmFloat is exact only below 2^mantissa; at or above it the exact
// SmInt/SmUInt metadata decides, so 9007199254740993 > 9007199254740992 and uintmax - 1 < uintmax.
int cmpRealScalars(const smartmath_internal::EvalValue::ScalarValue& sa, const smartmath_internal::EvalValue::ScalarValue& sb) {
  if (std::fabs(sa.scalar) >= smartmath::kMaxExactIntFromFloat || std::fabs(sb.scalar) >= smartmath::kMaxExactIntFromFloat) {
    bool aNeg = false;
    bool bNeg = false;
    SmUInt aMag = 0;
    SmUInt bMag = 0;
    const bool aExact = tryGetExactSignMagnitudeFromScalar(sa, aNeg, aMag);
    const bool bExact = tryGetExactSignMagnitudeFromScalar(sb, bNeg, bMag);
    if (aExact && bExact) {
      return cmpSignMagnitude(aNeg, aMag, bNeg, bMag);
    }
    if (aExact) {
      return cmpSignMagnitudeWithFloat(aNeg, aMag, sb.scalar);
    }
    if (bExact) {
      return -cmpSignMagnitudeWithFloat(bNeg, bMag, sa.scalar);
    }
  }
  return (sa.scalar < sb.scalar) ? -1 : ((sa.scalar > sb.scalar) ? 1 : 0);
}

bool scalarHasNanForCompare(const smartmath_internal::EvalValue::ScalarValue& s, bool supportComplex) {
#if SMARTMATH_COMPLEX_NUMBERS
  if (supportComplex) {
    SmFloat re = 0.0;
    SmFloat im = 0.0;
    scalarLoadCartesian(s, re, im);
    return std::isnan(re) || std::isnan(im);
  }
#else
  (void)supportComplex;
#endif
  return std::isnan(s.scalar);
}

// One Cartesian part as a real scalar for cmpRealScalars (keeps exact metadata; does not invent it).
smartmath_internal::EvalValue::ScalarValue scalarProxyCartesianPartForCompare(
    const smartmath_internal::EvalValue::ScalarValue& src,
    bool imagPart) {
  const bool hasInt = imagPart ? src.hasImagExactSmInt() : src.hasExactSmInt();
  const bool hasUInt = imagPart ? src.hasImagExactSmUInt() : src.hasExactSmUInt();
  smartmath_internal::EvalValue::ScalarValue out =
      makeScalar(imagPart ? src.imag : src.scalar).scalarValue;
  if (hasInt) {
    out.setExactSmIntValid(true);
    out.exactInt = imagPart ? src.imagExactInt : src.exactInt;
    out.scalarKind = ScalarKind::SmInt;
  }
  if (hasUInt) {
    out.setExactSmUIntValid(true);
    out.exactUInt = imagPart ? src.imagExactUInt : src.exactUInt;
    if (!hasInt) {
      out.scalarKind = ScalarKind::SmUInt;
    }
  }
  return out;
}

smartmath_internal::EvalValue::ScalarValue scalarProxyRealPartForCompare(
    const smartmath_internal::EvalValue::ScalarValue& src) {
  return scalarProxyCartesianPartForCompare(src, false);
}

#if SMARTMATH_COMPLEX_NUMBERS
smartmath_internal::EvalValue::ScalarValue scalarProxyImagPartForCompare(
    const smartmath_internal::EvalValue::ScalarValue& src) {
  return scalarProxyCartesianPartForCompare(src, true);
}

void cmpComplexScalarsViaRealParts(
    const smartmath_internal::EvalValue::ScalarValue& sa,
    const smartmath_internal::EvalValue::ScalarValue& sb,
    int& cmpOut) {
  SmFloat ar = 0.0;
  SmFloat ai = 0.0;
  SmFloat br = 0.0;
  SmFloat bi = 0.0;
  scalarLoadCartesian(sa, ar, ai);
  scalarLoadCartesian(sb, br, bi);
  if (std::isnan(ar) || std::isnan(ai) || std::isnan(br) || std::isnan(bi)) {
    cmpOut = 1;
    return;
  }
  const smartmath_internal::EvalValue::ScalarValue aRe = scalarProxyRealPartForCompare(sa);
  const smartmath_internal::EvalValue::ScalarValue bRe = scalarProxyRealPartForCompare(sb);
  cmpOut = cmpRealScalars(aRe, bRe);
  if (cmpOut != 0) {
    return;
  }
  const smartmath_internal::EvalValue::ScalarValue aIm = scalarProxyImagPartForCompare(sa);
  const smartmath_internal::EvalValue::ScalarValue bIm = scalarProxyImagPartForCompare(sb);
  cmpOut = cmpRealScalars(aIm, bIm);
}
#endif

bool assignCheckedBodySource(
    smartmath_internal::EvalContext& bodyCtx,
    const smartmath_internal::LambdaBodyRef& body) {
  const char* data = nullptr;
  std::size_t size = 0;
  if (!body.resolve(data, size) || (size != 0 && data == nullptr)) {
    bodyCtx.fail(STR_FAILED_TO_PARSE_USER_FUNCTION_BODY);
    return false;
  }
  if (size == 0) {
    bodyCtx.sourceExpr.clear();
  } else {
    bodyCtx.sourceExpr.assign(data, size);
  }
  bodyCtx.sourceKeep.reset();
  bodyCtx.sourceKeepBase = nullptr;
  bodyCtx.sourceKeepSize = 0;
  return true;
}

std::shared_ptr<smartmath_internal::BoundProgram> makeBoundProgramFromExpr(
    std::unique_ptr<smartmath_internal::Expr> parsed) {
  if (!parsed) {
    return nullptr;
  }
  auto prog = std::make_shared<smartmath_internal::BoundProgram>();
  smartmath_internal::AstStatement st;
  st.kind = smartmath_internal::AstStatement::Kind::Expr;
  st.expr = std::move(parsed);
  prog->statements.push_back(std::move(st));
  return prog;
}

void publishCheckedLambdaProgram(smartmath_internal::EvalValue* slot, std::unique_ptr<smartmath_internal::Expr> parsed) {
  if (slot == nullptr || !parsed) {
    return;
  }
  slot->lambdaProgram = makeBoundProgramFromExpr(std::move(parsed));
}

bool isInstanceTypeName(const std::string& typeName) {
  return typeName == STR_INT || typeName == STR_FLOAT || typeName == STR_TIME || typeName == STR_COMPLEX ||
         typeName == STR_ARRAY || typeName == STR_LIST;
}

bool valueIsInstanceOfType(const smartmath_internal::EvalValue& v, const std::string& typeName, bool supportComplex,
                           bool supportTime) {
  if (v.kind == smartmath_internal::ValueKind::Array) {
    return typeName == STR_ARRAY || typeName == STR_LIST;
  }
  if (v.kind != smartmath_internal::ValueKind::Scalar) {
    return false;
  }
#if SMARTMATH_COMPLEX_NUMBERS
  if (supportComplex && scalarHasNonzeroImaginaryPart(v.scalarValue)) {
    return typeName == STR_COMPLEX;
  }
#else
  (void)supportComplex;
#endif
  if (supportTime && v.scalarValue.scalarKind == smartmath_internal::ScalarKind::Time) {
    return typeName == STR_TIME;
  }
  if (scalarHasExactIntegerPayload(v.scalarValue)) {
    return typeName == STR_INT;
  }
  return typeName == STR_FLOAT;
}

constexpr int kPrecOr = 2;
constexpr int kPrecAnd = 4;
constexpr int kPrecNot = 6;
constexpr int kPrecCmp = 8;
constexpr int kPrecBitOr = 10;
constexpr int kPrecBitXor = 12;
constexpr int kPrecBitAnd = 14;
constexpr int kPrecShift = 16;
constexpr int kPrecAdd = 18;
constexpr int kPrecMul = 20;
constexpr int kModeExpr = 0;
constexpr int kModeUnary = 1;
constexpr int kModePostfix = 2;

bool peekKeywordNoConsume(const char* p, const char* kw) {
  if (p == nullptr || kw == nullptr) {
    return false;
  }
  std::size_t n = 0;
  while (kw[n] != '\0') {
    const unsigned char a = static_cast<unsigned char>(p[n]);
    const unsigned char b = static_cast<unsigned char>(kw[n]);
    if (a == '\0' || std::tolower(a) != std::tolower(b)) {
      return false;
    }
    ++n;
  }
  return !localIsIdentChar(p[n]);
}

// Structural Expr/program queries (cpp-class-design): not MathParser session state.
bool exprIsScalarOnly(const smartmath_internal::Expr& e) {
  using Expr = smartmath_internal::Expr;
  using ValueKind = smartmath_internal::ValueKind;
  switch (e.tag) {
    case Expr::Tag::Literal:
      if (e.literalValue.kind == ValueKind::InlineLambda) {
        return false;
      }
#if SMARTMATH_COMPLEX_NUMBERS
      if (e.literalValue.kind == ValueKind::Scalar &&
          scalarHasNonzeroImaginaryPart(e.literalValue.scalarValue)) {
        return false;
      }
#endif
      return true;
    case Expr::Tag::Variable:
      return true;
    case Expr::Tag::Unary:
    case Expr::Tag::PostfixPercent:
      return e.child ? exprIsScalarOnly(*e.child) : false;
    case Expr::Tag::Binary:
      return e.left && e.right && exprIsScalarOnly(*e.left) && exprIsScalarOnly(*e.right);
    case Expr::Tag::ArrayOrParens:
      if (e.elements.size() != 1U) return false;
      return exprIsScalarOnly(*e.elements[0]);
    case Expr::Tag::Call:
    case Expr::Tag::Index:
    case Expr::Tag::Slice:
    case Expr::Tag::FunctionRef:
      return false;
    default:
      return false;
  }
}

bool programIsScalarOnly(const std::vector<smartmath_internal::AstStatement>& program) {
  using AstStatement = smartmath_internal::AstStatement;
  for (const auto& st : program) {
    if (st.kind == AstStatement::Kind::FunDef || st.kind == AstStatement::Kind::IndexAssign) {
      return false;
    }
    if (!st.expr || !exprIsScalarOnly(*st.expr)) {
      return false;
    }
  }
  return true;
}

bool tryApplyPostfixPercent(EvalContext& ctx, EvalValue& v, bool supportTimeValues, bool supportComplexNumbers) {
#if SMARTMATH_TIME_VALUES
  if (supportTimeValues && v.scalarValue.scalarKind == ScalarKind::Time) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return false;
  }
#else
  (void)supportTimeValues;
#endif
#if SMARTMATH_COMPLEX_NUMBERS
  if (supportComplexNumbers && scalarHasNonzeroImaginaryPart(v.scalarValue)) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return false;
  }
#else
  (void)supportComplexNumbers;
#endif
  v = makeScalarMaybeExact(v.scalarValue.scalar / 100.0);
  return true;
}

// IEEE unordered NaN for comparison ops (not sort). Pure time vs time is never NaN;
// time vs a NaN numeric still counts as unordered.
bool scalarPairHasUnorderedNan(const EvalValue::ScalarValue& a, const EvalValue::ScalarValue& b,
                               bool supportComplex) {
#if SMARTMATH_TIME_VALUES
  const bool ta = a.scalarKind == ScalarKind::Time;
  const bool tb = b.scalarKind == ScalarKind::Time;
  if (ta && tb) {
    return false;
  }
  if (ta) {
    return scalarHasNanForCompare(b, supportComplex);
  }
  if (tb) {
    return scalarHasNanForCompare(a, supportComplex);
  }
#endif
#if SMARTMATH_COMPLEX_NUMBERS
  if (supportComplex) {
    SmFloat ar = 0.0;
    SmFloat ai = 0.0;
    SmFloat br = 0.0;
    SmFloat bi = 0.0;
    scalarLoadCartesian(a, ar, ai);
    scalarLoadCartesian(b, br, bi);
    return std::isnan(ar) || std::isnan(ai) || std::isnan(br) || std::isnan(bi);
  }
#else
  (void)supportComplex;
#endif
  return std::isnan(a.scalar) || std::isnan(b.scalar);
}

bool tryGetSingleBuiltinHoCall(
    const std::vector<smartmath_internal::AstStatement>& program,
    const smartmath_internal::Expr*& outCall,
    smartmath_internal::BuiltinFunctionId& outId) {
  using AstStatement = smartmath_internal::AstStatement;
  using Expr = smartmath_internal::Expr;
  using BuiltinFunctionId = smartmath_internal::BuiltinFunctionId;
  if (program.size() != 1 || program[0].kind != AstStatement::Kind::Expr || !program[0].expr) {
    return false;
  }
  if (program[0].expr->tag != Expr::Tag::Call) {
    return false;
  }
  outCall = program[0].expr.get();
  outId = outCall->builtinFunctionId;
  if (outId == BuiltinFunctionId::Count) {
    if (!tryGetBuiltinFunctionId(outCall->name, outId)) {
      return false;
    }
  }
  return outId == BuiltinFunctionId::Sortby || outId == BuiltinFunctionId::Filter;
}

using UniqueEvalValue = smartmath_internal::EvalValue;
using UniqueScalarValue = smartmath_internal::EvalValue::ScalarValue;

// Bit-pattern hash of SmFloat into SmUInt. Equal widths: identity (same as memcpy).
// Mixed widths (e.g. double/uint32): fold successive SmUInt-sized limbs with xor.
SmUInt uniqueHashKeyFromFloat(SmFloat v) {
  if (v == 0.0) {
    return 0;
  }
  unsigned char raw[sizeof(SmFloat)];
  std::memcpy(raw, &v, sizeof(SmFloat));
  SmUInt h = 0;
  for (std::size_t off = 0; off < sizeof(SmFloat); off += sizeof(SmUInt)) {
    SmUInt chunk = 0;
    const std::size_t n =
        (sizeof(SmFloat) - off < sizeof(SmUInt)) ? (sizeof(SmFloat) - off) : sizeof(SmUInt);
    std::memcpy(&chunk, raw + off, n);
    h ^= chunk;
  }
  return h;
}

SmUInt uniqueHashKeyFromSignMagnitude(bool isNeg, SmUInt mag) {
  if (mag == 0u) {
    return 0;
  }
  return isNeg ? (mag ^ static_cast<SmUInt>(0x9e3779b9u)) : mag;
}

SmUInt uniqueHashKeyMix(SmUInt h1, SmUInt h2) {
  return h1 ^ (h2 + static_cast<SmUInt>(0x9e3779b9u) + (h1 << 6) + (h1 >> 2));
}

SmUInt uniqueHashKeyFromRealScalar(const UniqueScalarValue& sv) {
  bool isNeg = false;
  SmUInt mag = 0;
  if (std::fabs(sv.scalar) >= smartmath::kMaxExactIntFromFloat &&
      tryGetExactSignMagnitudeFromScalar(sv, isNeg, mag)) {
    return uniqueHashKeyFromSignMagnitude(isNeg, mag);
  }
  return uniqueHashKeyFromFloat(sv.scalar);
}

#if SMARTMATH_COMPLEX_NUMBERS
SmUInt uniqueHashKeyFromImagScalar(const UniqueScalarValue& sv) {
  return uniqueHashKeyFromRealScalar(scalarProxyImagPartForCompare(sv));
}
#endif

bool uniqueIsNanBearing(const UniqueEvalValue& ev) {
  SmFloat re = 0.0;
  SmFloat im = 0.0;
  scalarLoadCartesian(ev.scalarValue, re, im);
  return std::isnan(re) || std::isnan(im);
}

SmUInt uniqueHashKeyFromScalarValue(const UniqueScalarValue& sv) {
  return uniqueHashKeyFromRealScalar(sv);
}

// A time hashes as its exact millisecond sign-magnitude. A number keeps the
// real key mixed with a domain tag, so unique does not merge a time with a number.
SmUInt uniqueHashKeyForTimeDomain(const UniqueScalarValue& sv, bool supportTime) {
#if SMARTMATH_TIME_VALUES
  if (scalarValueIsTime(sv, supportTime)) {
    const SmInt ms = timeTotalMsFromScalarValue(sv);
    if (ms < 0) {
      return uniqueHashKeyFromSignMagnitude(true, uintMagnitudeOfSmInt(ms));
    }
    if (ms == 0) {
      return 0;
    }
    return uniqueHashKeyFromSignMagnitude(false, static_cast<SmUInt>(ms));
  }
#else
  (void)supportTime;
#endif
  return uniqueHashKeyMix(uniqueHashKeyFromRealScalar(sv), static_cast<SmUInt>(0x6a09e667u));
}

// One hashed unique walk. KeyOf picks the domain key; hash matches confirm with compare.
template <typename Key, typename Hash, typename KeyOf, typename Cmp>
void dedupUniqueHashedWalk(
    std::vector<UniqueEvalValue>& values,
    bool supportTime,
    KeyOf&& keyOf,
    Cmp&& cmpScalar) {
  bool seenNan = false;
  std::unordered_map<Key, std::vector<std::size_t>, Hash> buckets;
  buckets.reserve(values.size() * 2 + 1);
  std::vector<UniqueEvalValue> out;
  out.reserve(values.size());
  for (const auto& ev : values) {
    if (uniqueIsNanBearing(ev)) {
      // unique keeps one NaN. nan != nan remains false.
      if (!seenNan) {
        seenNan = true;
        out.push_back(ev);
      }
      continue;
    }
    const Key key = keyOf(ev);
    std::vector<std::size_t>& bucket = buckets[key];
    bool seen = false;
    for (const std::size_t prevIdx : bucket) {
      // A time and a number stay distinct even when compare treats the number as seconds.
      if (scalarValueIsTime(ev.scalarValue, supportTime) !=
          scalarValueIsTime(out[prevIdx].scalarValue, supportTime)) {
        continue;
      }
      // Hash equality is not value equality. A small real's IEEE bit key can
      // equal a large exact integer's magnitude key.
      int cmpDup = 0;
      if (cmpScalar(ev.scalarValue, out[prevIdx].scalarValue, cmpDup) && cmpDup == 0) {
        seen = true;
        break;
      }
    }
    if (!seen) {
      bucket.push_back(out.size());
      out.push_back(ev);
    }
  }
  values = std::move(out);
}

// Cmp: (sa, sb, cmpOut) -> bool; sets cmpOut; true when compare succeeded for unique equality.
template <typename Cmp>
void dedupUniqueInPlace(
    std::vector<UniqueEvalValue>& values,
    bool supportComplex,
    bool supportTime,
    Cmp&& cmpScalar) {
#if SMARTMATH_COMPLEX_NUMBERS
  bool useComplexDedup = false;
  if (supportComplex) {
    for (const auto& ev : values) {
      if (scalarHasNonzeroImaginaryPart(ev.scalarValue)) {
        useComplexDedup = true;
        break;
      }
    }
  }
  if (useComplexDedup) {
    // Exact-int-aware keys; candidates that share a bucket are confirmed with the shared compare.
    struct CartesianKey {
      SmUInt re;
      SmUInt im;
      bool operator==(const CartesianKey& o) const { return re == o.re && im == o.im; }
    };
    struct CartesianKeyHash {
      std::size_t operator()(const CartesianKey& k) const {
        return static_cast<std::size_t>(
            k.re ^ (k.im + static_cast<SmUInt>(0x9e3779b9u) + (k.re << 6) + (k.re >> 2)));
      }
    };
    dedupUniqueHashedWalk<CartesianKey, CartesianKeyHash>(
        values, supportTime,
        [](const UniqueEvalValue& ev) {
          return CartesianKey{uniqueHashKeyFromRealScalar(ev.scalarValue),
                              uniqueHashKeyFromImagScalar(ev.scalarValue)};
        },
        cmpScalar);
    return;
  }
#else
  (void)supportComplex;
#endif
  bool useTimeDedup = false;
#if SMARTMATH_TIME_VALUES
  if (supportTime) {
    for (const auto& ev : values) {
      if (scalarValueIsTime(ev.scalarValue, supportTime)) {
        useTimeDedup = true;
        break;
      }
    }
  }
#endif
  dedupUniqueHashedWalk<SmUInt, std::hash<SmUInt>>(
      values, supportTime,
      [useTimeDedup, supportTime](const UniqueEvalValue& ev) {
        return useTimeDedup ? uniqueHashKeyForTimeDomain(ev.scalarValue, supportTime)
                            : uniqueHashKeyFromScalarValue(ev.scalarValue);
      },
      cmpScalar);
}

// Stable like Python's sorted(): equal values (1 and 1.0, 0 and -0) keep their input order.
template <typename CmpLess>
void sortScalarsInPlace(std::vector<UniqueEvalValue>& values, CmpLess&& less) {
  std::vector<std::size_t> order(values.size());
  for (std::size_t i = 0; i < order.size(); ++i) {
    order[i] = i;
  }
  std::stable_sort(order.begin(), order.end(), [&](std::size_t lhs, std::size_t rhs) {
    return less(values[lhs].scalarValue, values[rhs].scalarValue);
  });
  std::vector<UniqueEvalValue> sorted;
  sorted.reserve(values.size());
  for (const std::size_t idx : order) {
    sorted.emplace_back(std::move(values[idx]));
  }
  values = std::move(sorted);
}

}  // namespace

// Heap-walk AST teardown. A deep abs/paren/Call tower, or a nest of checked
// lambda programs hanging off InlineLambda literals, must not OS-recurse
// through unique_ptr / shared_ptr member destruction when the host stack is
// already partly consumed. Hot-path trees stay on an 8-slot inline worklist;
// the heap vector is used only when that frontier spills.
namespace {

constexpr std::size_t kExprTeardownInline = 8;

struct ExprTeardownWorklist {
  std::unique_ptr<smartmath_internal::Expr> inlineSlots[kExprTeardownInline];
  std::size_t inlineCount = 0;
  std::vector<std::unique_ptr<smartmath_internal::Expr>> spilled;
  bool usingSpill = false;

  bool empty() const { return usingSpill ? spilled.empty() : inlineCount == 0; }

  void push(std::unique_ptr<smartmath_internal::Expr>& slot) {
    if (!slot) {
      return;
    }
    if (!usingSpill && inlineCount < kExprTeardownInline) {
      inlineSlots[inlineCount++] = std::move(slot);
      return;
    }
    if (!usingSpill) {
      spilled.reserve(kExprTeardownInline * 2u);
      for (std::size_t i = 0; i < inlineCount; ++i) {
        spilled.push_back(std::move(inlineSlots[i]));
      }
      inlineCount = 0;
      usingSpill = true;
    }
    spilled.push_back(std::move(slot));
  }

  std::unique_ptr<smartmath_internal::Expr> pop() {
    if (usingSpill) {
      std::unique_ptr<smartmath_internal::Expr> node = std::move(spilled.back());
      spilled.pop_back();
      return node;
    }
    --inlineCount;
    return std::move(inlineSlots[inlineCount]);
  }
};

bool exprOwnsHeapForTeardown(const smartmath_internal::Expr& node) {
  if (node.child || node.left || node.right || !node.elements.empty()) {
    return true;
  }
  return node.literalValue.lambdaProgram && node.literalValue.lambdaProgram.use_count() == 1;
}

void enqueueBoundProgramExprs(smartmath_internal::BoundProgram& prog, ExprTeardownWorklist& pending) {
  for (auto& st : prog.statements) {
    pending.push(st.expr);
    pending.push(st.indexExpr);
    for (auto& inner : st.fun.compiledProgram) {
      pending.push(inner.expr);
      pending.push(inner.indexExpr);
    }
  }
}

void stealExprOwnedHeap(smartmath_internal::Expr& node, ExprTeardownWorklist& pending) {
  pending.push(node.child);
  pending.push(node.left);
  pending.push(node.right);
  for (auto& element : node.elements) {
    pending.push(element);
  }
  if (node.literalValue.lambdaProgram && node.literalValue.lambdaProgram.use_count() == 1) {
    std::shared_ptr<smartmath_internal::BoundProgram> prog = std::move(node.literalValue.lambdaProgram);
    enqueueBoundProgramExprs(*prog, pending);
  }
}

void destroyOwnedExprForest(ExprTeardownWorklist& pending) {
  while (!pending.empty()) {
    std::unique_ptr<smartmath_internal::Expr> node = pending.pop();
    stealExprOwnedHeap(*node, pending);
  }
}

}  // namespace

smartmath_internal::Expr::~Expr() {
  if (!exprOwnsHeapForTeardown(*this)) {
    return;
  }
  ExprTeardownWorklist pending;
  stealExprOwnedHeap(*this, pending);
  destroyOwnedExprForest(pending);
}

namespace smartmath_internal {

bool isTrigRadiansInRange(SmFloat radians) {
  if (!std::isfinite(radians)) {
    return false;
  }
  return std::fabs(radians) < kTrigMaxAbsRadians;
}

bool tryMultipleQuotient(SmFloat x, SmFloat x_mult, SmFloat& outN)
{
  if (x_mult == 0.0) {
    return false;
  }
  const SmFloat q = x / x_mult;
  if (!std::isfinite(q)) {
    return false;
  }
  const SmFloat n = std::round(q);
  // Tiny |x| is not a multiple (sin(1e-10) stays 1e-10); the rest must agree to a few ulps of N, which covers
  // pi, rad(180), N*pi but not decimal approximations such as 3.14159265359.
  // The residual is fma(-n, x_mult, x): q - round(q) loses a fraction once ulp(q) exceeds the tolerance.
  // Half an ulp of |n|*|x_mult| is at most |n|*epsilon*|x_mult|/2. Above that the 1e-9 cap cannot
  // prove the multiple (for pi/2, |n| >= 9007200).
  if (n == 0.0) {
    return false;
  }
  const SmFloat tolQ = std::min(static_cast<SmFloat>(16) * std::numeric_limits<SmFloat>::epsilon() * std::fabs(n), kTolLost6);
  const SmFloat resid = std::fma(-n, x_mult, x);
  if (!std::isfinite(resid) || std::fabs(resid) > tolQ * std::fabs(x_mult)) {
    return false;
  }
  if (std::fabs(n) * (std::numeric_limits<SmFloat>::epsilon() * static_cast<SmFloat>(0.5)) > tolQ) {
    return false;
  }
  outN = n;
  return true;
}

bool isMultipleOf(SmFloat x, SmFloat x_mult)
{
  SmFloat n = 0.0;
  return tryMultipleQuotient(x, x_mult, n);
}

bool tryTrigHalfPiQuotient(SmFloat x, SmInt& outK) {
  SmFloat q = 0.0;
  if (!tryMultipleQuotient(x, kHalfPi, q)) {
    return false;
  }
  if (!std::isfinite(q) || std::fabs(q) >= kTrigMaxAbsRadians) {
    return false;
  }
  outK = static_cast<SmInt>(q);
  return true;
}

bool tryTrigQuarterPiQuotient(SmFloat x, SmInt& outK) {
  SmFloat q = 0.0;
  if (!tryMultipleQuotient(x, kQuarterPi, q)) {
    return false;
  }
  if (!std::isfinite(q) || std::fabs(q) >= kTrigMaxAbsRadians) {
    return false;
  }
  outK = static_cast<SmInt>(q);
  return true;
}

SmFloat calcSin(SmFloat x)
{
  if (x == 0.0) {
    return 0.0;
  }
  if (!std::isfinite(x)) {
    return std::sin(x);
  }
  if (isMultipleOf(x, kPi)) {
    return 0.0;
  }
  SmInt k = 0;
  if (tryTrigHalfPiQuotient(x, k)) {
    SmInt r = k % 4;
    if (r < 0) {
      r += 4;
    }
    if (r == 1) {
      return 1.0;
    }
    if (r == 3) {
      return -1.0;
    }
    return 0.0;
  }
  return std::sin(x);
}

SmFloat calcCos(SmFloat x)
{
  if (!std::isfinite(x)) {
    return std::cos(x);
  }
  // Mirror sin's half-pi snap: multiples of pi/2 map to exact 0, +-1 (cos(n*pi) = (-1)^n).
  SmInt k = 0;
  if (tryTrigHalfPiQuotient(x, k)) {
    SmInt r = k % 4;
    if (r < 0) {
      r += 4;
    }
    if (r == 0) {
      return 1.0;
    }
    if (r == 2) {
      return -1.0;
    }
    return 0.0;
  }
  return std::cos(x);
}

SmFloat calcTan(SmFloat x)
{
  if (x == 0.0) {
    return 0.0;
  }
  if (!std::isfinite(x)) {
    return std::tan(x);
  }
  if (isMultipleOf(x, kPi)) {
    return 0.0;
  }
  SmInt k = 0;
  if (tryTrigHalfPiQuotient(x, k) && (k % 2) != 0) {
    return (k > 0) ? std::numeric_limits<SmFloat>::infinity()
                   : -std::numeric_limits<SmFloat>::infinity();
  }
  if (tryTrigQuarterPiQuotient(x, k) && (k % 2) != 0) {
    SmInt r = k % 4;
    if (r < 0) {
      r += 4;
    }
    if (r == 1) {
      return 1.0;
    }
    if (r == 3) {
      return -1.0;
    }
  }
  return std::tan(x);
}

SmFloat calcAtan2Basic(SmFloat y, SmFloat x) {
  if (x > 0.0) {
    return std::atan(y / x);
  }
  if (x < 0.0) {
    if (y >= 0.0) {
      return std::atan(y / x) + kPi;
    }
    return std::atan(y / x) - kPi;
  }
  if (y > 0.0) {
    return kPi / 2.0;
  }
  if (y < 0.0) {
    return -kPi / 2.0;
  }
  return 0.0;
}

SmFloat calcHypotBasic(SmFloat x, SmFloat y) {
  SmFloat ax = std::fabs(x);
  SmFloat ay = std::fabs(y);
  if (ax < ay) std::swap(ax, ay);
  if (ay == 0.0 || !std::isfinite(ax)) return ax + ay;
  // Squares stay in range here; outside it scale by the larger part to avoid overflow/underflow.
  if (ax <= K_HYPOT_DIRECT_MAX && ay >= K_HYPOT_DIRECT_MIN) return std::sqrt((ax * ax) + (ay * ay));
  const SmFloat t = ay / ax;
  return ax * std::sqrt(1.0 + t * t);
}

bool fractionalPowerIsOddUnitRoot(SmFloat p, SmInt& outN) {
  if (p <= 0.0 || p >= 1.0) {
    return false;
  }
  const SmFloat inv = 1.0 / p;
  // Any odd n whose reciprocal is still the closest SmFloat. 2^mantissa is the last exact integer SmFloat.
  if (inv < 2.0 || inv > kMaxExactIntFromFloat) {
    return false;
  }
  if (!tryRoundFloatToSmInt(inv, outN) || outN < 2) {
    return false;
  }
  // Only the double nearest 1/n qualifies; 0.33333334 is not a cube root.
  if (std::fabs(p * static_cast<SmFloat>(outN) - 1.0) > K_UNIT_ROOT_EXPONENT_TOL) {
    return false;
  }
  return (outN % 2) != 0;
}

bool fractionalPowerResolveRootDegree(SmFloat p, SmInt& outN) {
  if (fractionalPowerIsOddUnitRoot(p, outN)) {
    return true;
  }
  if (p == 0.5) {
    outN = 2;
    return true;
  }
  return false;
}

bool tryGetSmallIntegerExponent(SmFloat p, SmInt& outN) {
  if (!(p >= 0.0 && p <= static_cast<SmFloat>(kMaxShift)) || p != std::floor(p)) {
    return false;
  }
  outN = static_cast<SmInt>(p);
  return true;
}

bool tryAddSmUIntChecked(SmUInt a, SmUInt b, SmUInt& out) {
  const SmUInt s = a + b;
  if (s < a) {
    return false;
  }
  out = s;
  return true;
}

bool tryAddSmIntChecked(SmInt a, SmInt b, SmInt& out) {
  if ((b > 0 && a > kIntMax - b) ||
      (b < 0 && a < kIntMin - b)) {
    return false;
  }
  out = a + b;
  return true;
}

bool tryMulSmIntChecked(SmInt a, SmInt b, SmInt& out) {
  if (a == 0 || b == 0) {
    out = 0;
    return true;
  }
  if (a == -1) {
    if (b == kIntMin) return false;
    out = -b;
    return true;
  }
  if (b == -1) {
    if (a == kIntMin) return false;
    out = -a;
    return true;
  }
  if (a > 0) {
    if (b > 0) {
      if (a > kIntMax / b) return false;
    } else {
      if (b < kIntMin / a) return false;
    }
  } else {
    if (b > 0) {
      if (a < kIntMin / b) return false;
    } else {
      if (a != 0 && b < kIntMax / a) return false;
    }
  }
  out = a * b;
  return true;
}

bool tryPowSmIntChecked(SmInt base, SmInt exp, SmInt& out) {
  if (exp < 0) {
    return false;
  }
  SmInt r = 1;
  SmInt b = base;
  SmInt e = exp;
  while (e > 0) {
    if ((e & 1) != 0 && !tryMulSmIntChecked(r, b, r)) {
      return false;
    }
    e >>= 1;
    if (e > 0 && !tryMulSmIntChecked(b, b, b)) {
      return false;
    }
  }
  out = r;
  return true;
}

SmFloat factorialScalarFloatFromInt(SmInt n) {
  if (n <= kFactorialFloatMaxFiniteArg) {
    return kFactorialFloatTable.v[n];
  }
  return std::numeric_limits<SmFloat>::infinity();
}

std::string formatFloatFast(SmFloat v) {
  // General format, kFloatDisplayDigits (16 for double) significant digits, exponent at least 3 digits (Basic str() parity).
  // A non-exact float whose general form has no fraction is marked so it is not read as an exact int:
  // magnitude above 2^53 uses scientific form; a smaller magnitude keeps the digits and appends ".0".
  if (std::isnan(v)) return STR_NAN;
  if (std::isinf(v)) return (v < 0.0) ? STR_NEG_INF : STR_INF;
  if (v == 0.0) return "0";
  char buf[kFloatDisplayDigits + 32];
  const int n = smartmath::snprintfFloatG(buf, sizeof(buf), floatDisplayDigits(v), v);
  if (n <= 0 || n >= static_cast<int>(sizeof(buf))) return "0";
  const char* expMark = std::strchr(buf, 'e');
  std::string text;
  if (expMark == nullptr) {
    text.assign(buf, static_cast<std::size_t>(n));
  } else {
    const char* expDigits = expMark + 2;
    const std::size_t expDigitCount = std::strlen(expDigits);
    constexpr std::size_t kMinExpDigits = 3;
    if (expDigitCount >= kMinExpDigits) {
      text.assign(buf, static_cast<std::size_t>(n));
    } else {
      text.assign(buf, static_cast<std::size_t>(expDigits - buf));
      text.append(kMinExpDigits - expDigitCount, '0');
      text.append(expDigits);
    }
  }
  if (!generalFormatHidesFraction(text)) return text;
  if (std::fabs(v) > kMaxExactIntFromFloat) return formatScientificFull(v);
  text += STR_EXPLICIT_FLOAT_FRAC_SUFFIX;
  return text;
}

bool trySubSmIntChecked(SmInt a, SmInt b, SmInt& out) {
  if ((b < 0 && a > kIntMax + b) ||
      (b > 0 && a < kIntMin + b)) {
    return false;
  }
  out = a - b;
  return true;
}

EvalValue scalarFromScalarValue(const EvalValue::ScalarValue& sv) {
  EvalValue out = makeScalar(sv.scalar);
  out.scalarValue.scalarKind = sv.scalarKind;
  out.scalarValue.setExactSmIntValid(sv.hasExactSmInt());
  out.scalarValue.exactInt = sv.exactInt;
  out.scalarValue.setExactSmUIntValid(sv.hasExactSmUInt());
  out.scalarValue.exactUInt = sv.exactUInt;
  out.scalarValue.setDecScientificSmIntBoundHigh(sv.hasDecScientificSmIntBoundHigh());
  out.scalarValue.imag = sv.imag;
  out.scalarValue.imagExactInt = sv.imagExactInt;
  out.scalarValue.imagExactUInt = sv.imagExactUInt;
  out.scalarValue.setImagExactSmIntValid(sv.hasImagExactSmInt());
  out.scalarValue.setImagExactSmUIntValid(sv.hasImagExactSmUInt());
  out.scalarValue.setRenderRational(sv.hasRenderRational());
  out.scalarValue.setImagRenderRational(sv.hasImagRenderRational());
#if SMARTMATH_FACTORINT
  out.scalarValue.setRenderIntPower(sv.hasRenderIntPower());
#endif
  return out;
}

bool tryNormalizeUnaryScalarInput(const EvalValue& inV, EvalValue& outScalarV) {
  if (inV.kind == ValueKind::Scalar) {
    outScalarV = inV;
    return true;
  }
  if (inV.kind == ValueKind::Array && inV.arr.size() == 1U) {
    outScalarV = scalarFromScalarValue(inV.arr[0]);
    return true;
  }
  return false;
}

void scalarRepairExactMetadata(EvalValue::ScalarValue& sv) {
  switch (sv.scalarKind) {
    case ScalarKind::SmInt:
      sv.setExactSmIntValid(true);
      if (sv.exactInt >= 0) {
        sv.setExactSmUIntValid(true);
        sv.exactUInt = static_cast<SmUInt>(sv.exactInt);
      } else if (sv.exactUInt != 0u) {
        sv.setExactSmUIntValid(true);
      } else {
        sv.setExactSmUIntValid(false);
        sv.exactUInt = 0;
      }
      break;
    case ScalarKind::SmUInt:
      sv.setExactSmUIntValid(true);
      if (sv.exactUInt <= static_cast<SmUInt>(kIntMax)) {
        sv.setExactSmIntValid(true);
        sv.exactInt = static_cast<SmInt>(sv.exactUInt);
      } else {
        sv.setExactSmIntValid(false);
        sv.exactInt = 0;
      }
      break;
    default:
      if (sv.hasRenderRational()) {
        sv.setExactSmIntValid(true);
        sv.setExactSmUIntValid(true);
      } else {
        sv.setExactSmIntValid(false);
        sv.setExactSmUIntValid(false);
      }
      break;
  }
#if SMARTMATH_COMPLEX_NUMBERS
#if SMARTMATH_FACTORINT
  if (!sv.hasRenderIntPower()) {
#endif
    if (!sv.hasImagExactSmInt() && sv.imagExactInt != 0) {
      SmInt tIm = 0;
      if (tryExtractExactSmIntFromFloatStrict(sv.imag, tIm) && tIm == sv.imagExactInt) {
        sv.setImagExactSmIntValid(true);
        if (sv.imagExactInt >= 0) {
          sv.setImagExactSmUIntValid(true);
          sv.imagExactUInt = static_cast<SmUInt>(sv.imagExactInt);
        }
      }
    } else if (!sv.hasImagExactSmUInt() && sv.imagExactUInt != 0u) {
      SmInt tIm = 0;
      if (tryExtractExactSmIntFromFloatStrict(sv.imag, tIm) &&
          static_cast<SmUInt>(tIm) == sv.imagExactUInt) {
        sv.setImagExactSmUIntValid(true);
        if (sv.imagExactUInt <= static_cast<SmUInt>(kIntMax)) {
          sv.setImagExactSmIntValid(true);
          sv.imagExactInt = static_cast<SmInt>(sv.imagExactUInt);
        }
      }
    }
#if SMARTMATH_FACTORINT
  }
#endif
#endif
}

#if SMARTMATH_COMPLEX_NUMBERS

bool imagExactMetadataMatchesFloat(const EvalValue::ScalarValue& sv) {
  SmInt t = 0;
  if (!tryExtractExactSmIntFromFloatStrict(sv.imag, t)) {
    return false;
  }
  if (sv.hasImagExactSmIntMetadata() && t == sv.imagExactInt) {
    return true;
  }
  if (sv.hasImagExactSmUIntMetadata() && static_cast<SmUInt>(t) == sv.imagExactUInt) {
    return true;
  }
  return false;
}

bool scalarHasNonzeroImaginaryPart(const EvalValue::ScalarValue& s) {
  if (s.imag != 0.0) {
    return true;
  }
  return s.hasImagExactSmInt() && s.imagExactInt != 0;
}
#endif

void scalarLoadCartesian(const EvalValue::ScalarValue& s, SmFloat& re, SmFloat& im) {
  re = scalarNumericReal(s);
#if SMARTMATH_COMPLEX_NUMBERS
  im = scalarNumericImag(s);
#else
  im = 0.0;
#endif
}

#if SMARTMATH_COMPLEX_NUMBERS
bool isComplexUnaryTrigBuiltin(BuiltinFunctionId id) {
  switch (id) {
    case BuiltinFunctionId::Sin:
    case BuiltinFunctionId::Cos:
    case BuiltinFunctionId::Tan:
    case BuiltinFunctionId::Asin:
    case BuiltinFunctionId::Acos:
    case BuiltinFunctionId::Atan:
    case BuiltinFunctionId::Sinh:
    case BuiltinFunctionId::Cosh:
    case BuiltinFunctionId::Tanh:
    case BuiltinFunctionId::Acosh:
    case BuiltinFunctionId::Asinh:
    case BuiltinFunctionId::Atanh:
      return true;
    default:
      return false;
  }
}
#endif

bool tryPowVerifyRootExactValue(SmInt valueInt, SmInt rootCand, SmInt rootDeg) {
  if (rootDeg < 2) {
    return false;
  }
  if (valueInt < 0 && (rootDeg % 2) == 0) {
    return false;
  }
  if (rootCand >= 0 && valueInt >= 0) {
    SmUInt reconU = 0;
    if (!tryPowSmUIntChecked(static_cast<SmUInt>(rootCand), static_cast<SmUInt>(rootDeg), reconU)) {
      return false;
    }
    return reconU == static_cast<SmUInt>(valueInt);
  }
  SmInt reconI = 0;
  if (!tryPowSmIntChecked(rootCand, rootDeg, reconI)) {
    return false;
  }
  return reconI == valueInt;
}

EvalValue::EvalValue() = default;
EvalValue::EvalValue(const EvalValue& other) = default;
EvalValue::EvalValue(EvalValue&& other) noexcept = default;
EvalValue& EvalValue::operator=(const EvalValue& other) = default;
EvalValue& EvalValue::operator=(EvalValue&& other) noexcept = default;
#if SMARTMATH_LAMBDA_FUNCTIONS
EvalValue::~EvalValue() {
  if (lambdaProgram && lambdaProgram.use_count() == 1) {
    std::shared_ptr<BoundProgram> prog = std::move(lambdaProgram);
    ExprTeardownWorklist pending;
    enqueueBoundProgramExprs(*prog, pending);
    destroyOwnedExprForest(pending);
  }
}
#else
EvalValue::~EvalValue() = default;
#endif

void EvalContext::freezeSourceKeep() {
  if (sourceKeep && sourceExpr.c_str() == sourceKeepBase && sourceExpr.size() == sourceKeepSize) {
    return;
  }
  sourceKeep = std::make_shared<const std::string>(sourceExpr);
  sourceKeepBase = sourceExpr.c_str();
  sourceKeepSize = sourceExpr.size();
}

bool EvalContext::captureSpan(const char* begin, const char* end, LambdaBodyRef& out) const {
  out = LambdaBodyRef();
  if (begin == nullptr || end == nullptr || end < begin || !sourceKeep) {
    return false;
  }
  if (sourceExpr.c_str() != sourceKeepBase || sourceExpr.size() != sourceKeepSize) {
    return false;
  }
  if (sourceKeep->size() != sourceKeepSize) {
    return false;
  }
  const char* const base = sourceKeepBase;
  const char* const limit = base + sourceKeepSize;
  if (begin < base || end > limit) {
    return false;
  }
  const std::size_t offset = static_cast<std::size_t>(begin - base);
  const std::size_t length = static_cast<std::size_t>(end - begin);
  if (offset > sourceKeep->size() || length > sourceKeep->size() - offset) {
    return false;
  }
  out.owner = sourceKeep;
  out.offset = offset;
  out.length = length;
  const char* check = nullptr;
  std::size_t checkSize = 0;
  return out.resolve(check, checkSize);
}

bool nearlyInt(SmFloat v, SmInt& out) {
  if (!std::isfinite(v)) {
    return false;
  }
  if (std::fabs(v) > kMaxExactIntFromFloat) {
    return false;
  }
  const SmFloat r = std::round(v);
  if (std::fabs(v - r) > kTolLost3) {
    return false;
  }
  if (!isFloatInSmIntRange(r)) {
    return false;
  }
  out = static_cast<SmInt>(r);
  return true;
}

bool tryGetExactSignedIntFromScalarPolicy(
    const EvalValue::ScalarValue& sIn,
    SmInt& outI,
    ExactSignedIntPolicy policy) {
  if (sIn.scalarKind == ScalarKind::Time) {
    return false;
  }
#if SMARTMATH_COMPLEX_NUMBERS
  if (scalarHasNonzeroImaginaryPart(sIn)) {
    return false;
  }
#endif
  EvalValue::ScalarValue s = sIn;
  if (policy == ExactSignedIntPolicy::NoSmUIntWrapWithRepairAndStorageKind) {
    scalarRepairExactMetadata(s);
  }
  if (s.hasExactSmInt()) {
    outI = s.exactInt;
    return true;
  }
  if (s.hasExactSmUInt()) {
    if (policy == ExactSignedIntPolicy::AllowSmUIntBitReinterpret) {
      static_assert(sizeof(SmInt) == sizeof(SmUInt), "SmInt/SmUInt size mismatch");
      SmUInt bits = s.exactUInt;
      std::memcpy(&outI, &bits, sizeof(bits));
      return true;
    }
    if (s.exactUInt <= static_cast<SmUInt>(kIntMax)) {
      outI = static_cast<SmInt>(s.exactUInt);
      return true;
    }
    return false;
  }
  if (policy == ExactSignedIntPolicy::NoSmUIntWrapWithRepairAndStorageKind) {
    if (s.scalarKind == ScalarKind::SmInt) {
      outI = s.exactInt;
      return true;
    }
    if (s.scalarKind == ScalarKind::SmUInt &&
        s.exactUInt <= static_cast<SmUInt>(kIntMax)) {
      outI = static_cast<SmInt>(s.exactUInt);
      return true;
    }
  }
  return false;
}

#if SMARTMATH_COMPLEX_NUMBERS
bool tryGetExactImagSmIntStrict(const EvalValue::ScalarValue& s, SmInt& out) {
  if (s.hasImagExactSmInt()) {
    out = s.imagExactInt;
    return true;
  }
  return tryExtractExactSmIntFromFloatStrict(s.imag, out);
}
#endif

bool scalarHasExactIntegerPayload(const EvalValue::ScalarValue& sv) {
  if (sv.scalarKind == ScalarKind::Time) {
    return false;
  }
  return sv.hasExactSmInt() || sv.hasExactSmUInt() || sv.scalarKind == ScalarKind::SmInt ||
         sv.scalarKind == ScalarKind::SmUInt;
}

bool tryMulExactSmIntSquare(SmInt i, SmInt& outSq) {
  SmUInt u = 0;
  if (i >= 0) {
    u = static_cast<SmUInt>(i);
  } else if (i == kIntMin) {
    return false;
  } else {
    u = static_cast<SmUInt>(-i);
  }
  SmUInt sqU = 0;
  if (!tryMulSmUIntChecked(u, u, sqU) ||
      sqU > static_cast<SmUInt>(kIntMax)) {
    return false;
  }
  outSq = static_cast<SmInt>(sqU);
  return true;
}

bool tryGetExactSignedIntNoSmUIntWrapScalarStrict(const EvalValue::ScalarValue& s, SmInt& outI) {
  return tryGetExactSignedIntFromScalarPolicy(
      s, outI, ExactSignedIntPolicy::NoSmUIntWrapWithRepairAndStorageKind);
}

ArrayIndexIntKind classifyArrayIndexInt(const EvalValue::ScalarValue& sIn, SmInt& outI) {
#if SMARTMATH_COMPLEX_NUMBERS
  if (scalarHasNonzeroImaginaryPart(sIn)) {
    return ArrayIndexIntKind::NotInteger;
  }
#endif
  EvalValue::ScalarValue s = sIn;
  scalarRepairExactMetadata(s);
  if (s.scalarKind == ScalarKind::SmInt) {
    outI = s.exactInt;
    return ArrayIndexIntKind::Ok;
  }
  if (s.scalarKind == ScalarKind::SmUInt) {
    if (s.exactUInt > static_cast<SmUInt>(kIntMax)) {
      return ArrayIndexIntKind::OutOfSignedRange;
    }
    outI = static_cast<SmInt>(s.exactUInt);
    return ArrayIndexIntKind::Ok;
  }
  return ArrayIndexIntKind::NotInteger;
}

void finishExactUIntSqrtOf(SmUInt radicandU, EvalValue& outV) {
  const SmFloat r = std::sqrt(static_cast<SmFloat>(radicandU));
  SmUInt n = 0;
  SmUInt sq = 0;
  if (tryRoundFloatToSmUInt(r, n) && tryMulSmUIntChecked(n, n, sq) && sq == radicandU) {
    outV = makeScalarSmUIntPreferInt(n);
  } else {
    outV = makeScalarMaybeExact(r);
  }
}

void applySqrtScalarValue(const EvalValue::ScalarValue& sv, EvalValue& outV) {
  EvalValue::ScalarValue s = sv;
  scalarRepairExactMetadata(s);
  const SmFloat r = std::sqrt(scalarNumericReal(s));
  if (!scalarHasExactIntegerPayload(s)) {
    outV = makeScalarMaybeExact(r);
    return;
  }
  if (!std::isfinite(r)) {
    outV = makeScalar(r);
    return;
  }
  SmUInt inpU = 0;
  if (!tryGetExactNonNegativeSmUIntFromScalar(s, inpU)) {
    outV = makeScalarMaybeExact(r);
    return;
  }
  finishExactUIntSqrtOf(inpU, outV);
}

bool tryApplySqrExactScalar(const EvalValue::ScalarValue& sv, EvalValue& outV) {
  EvalValue::ScalarValue s = sv;
  scalarRepairExactMetadata(s);
  if (!scalarHasExactIntegerPayload(s)) {
    return false;
  }
  SmInt i = 0;
  if (tryGetExactSignedIntNoSmUIntWrapScalarStrict(s, i)) {
    SmInt sq = 0;
    if (tryMulExactSmIntSquare(i, sq)) {
      outV = makeScalarInt(sq);
      return true;
    }
  } else {
    SmUInt u = 0;
    if (tryGetExactNonNegativeSmUIntFromScalar(s, u)) {
      SmUInt sqU = 0;
      if (tryMulSmUIntChecked(u, u, sqU)) {
        outV = makeScalarSmUIntPreferInt(sqU);
        return true;
      }
    }
  }
  return false;
}

static void finishHypotFromExactSumSqU(SmUInt sumSqU, EvalValue& outV) {
  finishExactUIntSqrtOf(sumSqU, outV);
}

bool tryApplyHypotExactScalars(
    const EvalValue::ScalarValue& leftS,
    const EvalValue::ScalarValue& rightS,
    EvalValue& outV) {
  EvalValue::ScalarValue l = leftS;
  EvalValue::ScalarValue r = rightS;
  scalarRepairExactMetadata(l);
  scalarRepairExactMetadata(r);
  if (!scalarHasExactIntegerPayload(l) || !scalarHasExactIntegerPayload(r)) {
    return false;
  }
  SmInt la = 0;
  SmInt lb = 0;
  if (tryGetExactSignedIntNoSmUIntWrapScalarStrict(l, la) &&
      tryGetExactSignedIntNoSmUIntWrapScalarStrict(r, lb)) {
    // Zero leg: |other| with metadata (avoids square overflow for large exact ints).
    if (la == 0) {
      outV = makeScalarSmUIntPreferInt(uintMagnitudeOfSmInt(lb));
      return true;
    }
    if (lb == 0) {
      outV = makeScalarSmUIntPreferInt(uintMagnitudeOfSmInt(la));
      return true;
    }
    SmInt aa = 0;
    SmInt bb = 0;
    SmInt sumSq = 0;
    if (tryMulExactSmIntSquare(la, aa) && tryMulExactSmIntSquare(lb, bb) && tryAddSmIntChecked(aa, bb, sumSq)) {
      if (sumSq < 0) {
        return false;
      }
      finishHypotFromExactSumSqU(static_cast<SmUInt>(sumSq), outV);
      return true;
    }
    return false;
  }
  SmUInt ua = 0;
  SmUInt ub = 0;
  if (tryGetExactNonNegativeSmUIntFromScalar(l, ua) && tryGetExactNonNegativeSmUIntFromScalar(r, ub)) {
    if (ua == 0u) {
      outV = makeScalarSmUIntPreferInt(ub);
      return true;
    }
    if (ub == 0u) {
      outV = makeScalarSmUIntPreferInt(ua);
      return true;
    }
    SmUInt aaU = 0;
    SmUInt bbU = 0;
    SmUInt sumSqU = 0;
    if (tryMulSmUIntChecked(ua, ua, aaU) && tryMulSmUIntChecked(ub, ub, bbU) &&
        tryAddSmUIntChecked(aaU, bbU, sumSqU)) {
      finishHypotFromExactSumSqU(sumSqU, outV);
      return true;
    }
  }
  return false;
}

bool tryRestoreExactUnsignedNthRoot(
    SmUInt baseU, SmFloat rootGuess, SmInt nRoot, EvalValue& outV) {
  SmUInt n = 0;
  SmUInt sq = 0;
  if (!tryRoundFloatToSmUInt(rootGuess, n) ||
      !tryPowSmUIntChecked(n, static_cast<SmUInt>(nRoot), sq) || sq != baseU) {
    return false;
  }
  outV = makeScalarSmUIntPreferInt(n);
  return true;
}

bool tryRestoreExactUnsignedIntPow(
    SmUInt baseU, SmFloat resultGuess, SmInt nExp, EvalValue& outV) {
  SmUInt powResult = 0;
  SmUInt recon = 0;
  if (!tryRoundFloatToSmUInt(resultGuess, powResult) ||
      !tryPowSmUIntChecked(baseU, static_cast<SmUInt>(nExp), recon) || recon != powResult) {
    return false;
  }
  outV = makeScalarSmUIntPreferInt(powResult);
  return true;
}

bool tryApplyPowExactScalarsByKind(
    ScalarExactKind kind,
    SmInt valueSigned,
    SmUInt valueUnsigned,
    const EvalValue::ScalarValue& leftS,
    const EvalValue::ScalarValue& rightS,
    EvalValue& outV) {
  const bool isSigned = (kind == ScalarExactKind::Signed);
  if (isSigned) {
    if (valueSigned == 1) {
      outV = makeScalarInt(1);
      return true;
    }
  } else if (valueUnsigned == 1u) {
    outV = makeScalarInt(1);
    return true;
  }
  const SmFloat p = rightS.scalar;
  if (!std::isfinite(p)) {
    return false;
  }
  if (p == 0.0) {
    outV = makeScalarInt(1);
    return true;
  }
  SmFloat r = 0.0;
  if (isSigned) {
    if (!tryPowFloatGuess(valueSigned, leftS.scalar, p, r)) {
      return false;
    }
  } else {
    r = std::pow(leftS.scalar, p);
    if (!std::isfinite(r)) {
      return false;
    }
  }
  if (p > 0.0 && p < 1.0) {
    SmInt nRoot = 0;
    SmInt rInt = 0;
    if (fractionalPowerResolveRootDegree(p, nRoot)) {
      if (isSigned) {
        if (!tryRoundFloatToSmInt(r, rInt)) {
          return false;
        }
        if (tryPowVerifyRootExactValue(valueSigned, rInt, nRoot)) {
          outV = makeScalarInt(rInt);
          return true;
        }
      } else if (tryRestoreExactUnsignedNthRoot(valueUnsigned, r, nRoot, outV)) {
        return true;
      }
    }
    return false;
  }
  SmInt nExp = 0;
  if (p >= 1.0 && tryGetSmallIntegerExponent(p, nExp)) {
    if (isSigned) {
      SmInt rInt = 0;
      SmInt recon = 0;
      if (tryRoundFloatToSmInt(r, rInt) && tryPowSmIntChecked(valueSigned, nExp, recon) && recon == rInt) {
        outV = makeScalarInt(rInt);
        return true;
      }
    } else if (tryRestoreExactUnsignedIntPow(valueUnsigned, r, nExp, outV)) {
      return true;
    }
  }
  return false;
}

bool tryRecoverLargeSignedOddRoot(SmInt valueInt, SmFloat p, EvalValue& outV, bool& decided) {
  decided = false;
  if (!std::isfinite(p) || !(p > 0.0 && p < 1.0)) {
    return false;
  }
  SmInt nRoot = 0;
  if (!fractionalPowerIsOddUnitRoot(p, nRoot)) {
    return false;
  }
  const bool isMin = valueInt == kIntMin;
  const bool neg = valueInt < 0;
  const SmUInt mag = isMin ? kIntMinMag : static_cast<SmUInt>(neg ? -valueInt : valueInt);
  if (!isMin && smartmath::isMagBelowExactFloatLimit(mag)) {
    return false;
  }
  decided = true;
  const SmFloat magD = isMin ? kFloatSmIntBound : static_cast<SmFloat>(mag);
  const SmFloat rootMag = std::pow(magD, p);
  SmUInt rU = 0;
  SmUInt recon = 0;
  if (!std::isfinite(rootMag) || rootMag < 0.0 || !tryRoundFloatToSmUInt(rootMag, rU) ||
      !tryPowSmUIntChecked(rU, static_cast<SmUInt>(nRoot), recon) || recon != mag) {
    return false;
  }
  if (neg) {
    if (rU <= static_cast<SmUInt>(kIntMax)) {
      outV = makeScalarInt(-static_cast<SmInt>(rU));
    } else {
      outV = makeScalar(-static_cast<SmFloat>(rU));
    }
  } else {
    outV = makeScalarSmUIntPreferInt(rU);
  }
  return true;
}

bool tryApplyPowExactScalars(
    const EvalValue::ScalarValue& leftS,
    const EvalValue::ScalarValue& rightS,
    EvalValue& outV) {
#if SMARTMATH_COMPLEX_NUMBERS
  if (scalarHasNonzeroImaginaryPart(leftS) || scalarHasNonzeroImaginaryPart(rightS)) {
    return false;
  }
#endif
  if (leftS.scalarKind == ScalarKind::Time) {
    return false;
  }
  SmInt valueInt = 0;
  if (tryGetExactSignedIntNoSmUIntWrapScalarStrict(leftS, valueInt)) {
    bool oddRootDecided = false;
    if (tryRecoverLargeSignedOddRoot(valueInt, rightS.scalar, outV, oddRootDecided)) {
      return true;
    }
    if (oddRootDecided) {
      return false;
    }
    // Signed path only when |base| is exact in SmFloat (mantissa-limited). Larger exact
    // nonnegative bases fall through to the SmUInt reconstruct path (Basic parity).
    if (valueInt != kIntMin) {
      const SmUInt mag = (valueInt >= 0) ? static_cast<SmUInt>(valueInt)
                                                : static_cast<SmUInt>(-valueInt);
      if (smartmath::isMagBelowExactFloatLimit(mag)) {
        return tryApplyPowExactScalarsByKind(
            ScalarExactKind::Signed, valueInt, 0u, leftS, rightS, outV);
      }
    }
  }
  SmUInt inpU = 0;
  if (tryGetExactNonNegativeSmUIntFromScalar(leftS, inpU)) {
    return tryApplyPowExactScalarsByKind(
        ScalarExactKind::Unsigned, 0, inpU, leftS, rightS, outV);
  }
  return false;
}

bool tryApplyRealScalarPowNegFractional(
    const EvalValue::ScalarValue& leftS,
    SmFloat p,
    EvalValue& outV) {
  SmInt nRoot = 0;
  if (!fractionalPowerIsOddUnitRoot(p, nRoot)) {
    return false;
  }
  SmFloat ar = 0.0;
  SmFloat ai = 0.0;
  scalarLoadCartesian(leftS, ar, ai);
  if (ai != 0.0 || ar >= 0.0) {
    return false;
  }
  SmInt valueInt = 0;
  if (tryGetExactSignedIntNoSmUIntWrapScalarStrict(leftS, valueInt)) {
    if (valueInt != kIntMin) {
      SmFloat realR = 0.0;
      if (tryPowFloatGuess(valueInt, leftS.scalar, p, realR)) {
        outV = makeScalarMaybeExact(realR);
        return true;
      }
    }
  }
  const SmFloat rootMag = std::pow(-ar, p);
  if (!std::isfinite(rootMag)) {
    return false;
  }
  outV = makeScalarMaybeExact(-rootMag);
  return true;
}

bool tryApplyScalarPowSpecialPaths(
    const EvalValue::ScalarValue& leftS,
    const EvalValue::ScalarValue& rightS,
    EvalValue& outV) {
  if (tryApplyPowExactScalars(leftS, rightS, outV)) {
    return true;
  }
  return tryApplyRealScalarPowNegFractional(leftS, rightS.scalar, outV);
}

bool tryGetExactSignedIntFromScalar(const EvalValue::ScalarValue& s, SmInt& outI) {
  return tryGetExactSignedIntFromScalarPolicy(
      s, outI, ExactSignedIntPolicy::AllowSmUIntBitReinterpret);
}

bool tryGetExactSignedIntNoSmUIntWrapFromScalar(const EvalValue::ScalarValue& s, SmInt& outI) {
  return tryGetExactSignedIntFromScalarPolicy(s, outI, ExactSignedIntPolicy::NoSmUIntWrap);
}

bool tryGetExactNonNegativeSmUIntFromScalar(const EvalValue::ScalarValue& s, SmUInt& outU) {
  if (s.scalarKind == ScalarKind::Time) {
    return false;
  }
#if SMARTMATH_COMPLEX_NUMBERS
  if (scalarHasNonzeroImaginaryPart(s)) {
    return false;
  }
#endif
  EvalValue::ScalarValue sv = s;
  scalarRepairExactMetadata(sv);
  if (sv.hasExactSmUInt() || sv.scalarKind == ScalarKind::SmUInt) {
    outU = sv.exactUInt;
    return true;
  }
  if (sv.hasExactSmInt() && sv.exactInt >= 0) {
    outU = static_cast<SmUInt>(sv.exactInt);
    return true;
  }
  if (sv.scalarKind == ScalarKind::SmInt && sv.exactInt >= 0) {
    outU = static_cast<SmUInt>(sv.exactInt);
    return true;
  }
  return false;
}

bool tryGetBothExactSignedIntNoSmUIntWrapFromScalars(
    const EvalValue::ScalarValue& a,
    const EvalValue::ScalarValue& b,
    SmInt& outA,
    SmInt& outB) {
  return tryGetExactSignedIntNoSmUIntWrapFromScalar(a, outA) &&
         tryGetExactSignedIntNoSmUIntWrapFromScalar(b, outB);
}

bool tryGetBothExactNonNegativeSmUIntFromScalars(
    const EvalValue::ScalarValue& a,
    const EvalValue::ScalarValue& b,
    SmUInt& outA,
    SmUInt& outB) {
  return tryGetExactNonNegativeSmUIntFromScalar(a, outA) &&
         tryGetExactNonNegativeSmUIntFromScalar(b, outB);
}

bool tryShiftLeftSmUIntExactOrMaybe(
    SmUInt aU,
    SmUInt bU,
    EvalValue& outV) {
  if (bU > static_cast<SmUInt>(kMaxShift)) return false;
  if (bU > 0u && aU > (kUIntMax >> bU)) {
    outV = makeScalar(std::ldexp(static_cast<SmFloat>(aU), static_cast<int>(bU)));
    return true;
  }
  outV = makeScalarSmUInt(aU << bU);
  return true;
}

bool tryGetSignedIntFromScalar(const EvalValue::ScalarValue& s, SmInt& outI) {
  if (s.scalarKind == ScalarKind::Time) {
    return false;
  }
  if (tryGetExactSignedIntFromScalar(s, outI)) {
    return true;
  }
  return tryExtractExactSmIntFromFloatStrict(s.scalar, outI);
}

bool tryGetExactSignMagnitudeFromScalar(const EvalValue::ScalarValue& s, bool& isNeg, SmUInt& mag) {
  if (tryGetExactNonNegativeSmUIntFromScalar(s, mag)) {
    isNeg = false;
    return true;
  }
  SmInt i = 0;
  if (!tryGetSignedIntFromScalar(s, i)) {
    return false;
  }
  isNeg = i < 0;
  mag = uintMagnitudeOfSmInt(i);
  return true;
}

EvalValue makeScalarFromSignMagnitude(bool isNeg, SmUInt mag) {
  if (isNeg && mag != 0u) {
    return makeScalarInt(smIntFromNegatedMagnitude(mag));
  }
  return makeScalarSmUIntPreferInt(mag);
}

namespace {

bool scalarImagBlocksFloatModulo(const EvalValue::ScalarValue& s) {
  if (s.imag != 0.0) {
    return true;
  }
  return s.hasImagExactSmInt() && s.imagExactInt != 0;
}

SmFloat smFloatFromExactMag(bool isNeg, SmUInt mag) {
  SmFloat f = static_cast<SmFloat>(mag);
  if (isNeg) {
    f = -f;
  }
  return f;
}

}  // namespace

FloatModuloStatus tryApplyFloatModulo(
    const EvalValue::ScalarValue& dividend,
    const EvalValue::ScalarValue& divisor,
    EvalValue& out) {
  if (dividend.scalarKind == ScalarKind::Time || divisor.scalarKind == ScalarKind::Time) {
    return FloatModuloStatus::NotApplicable;
  }
  if (scalarImagBlocksFloatModulo(dividend) || scalarImagBlocksFloatModulo(divisor)) {
    return FloatModuloStatus::NotApplicable;
  }

  const bool dividendNan = std::isnan(dividend.scalar);
  const bool divisorNan = std::isnan(divisor.scalar);
  if (dividendNan || divisorNan) {
    out = makeScalar(std::numeric_limits<SmFloat>::quiet_NaN());
    return FloatModuloStatus::Applied;
  }
  if (std::isinf(dividend.scalar)) {
    out = makeScalar(std::numeric_limits<SmFloat>::quiet_NaN());
    return FloatModuloStatus::Applied;
  }
  if (std::isinf(divisor.scalar)) {
    out = EvalValue{};
    out.kind = ValueKind::Scalar;
    out.scalarValue = dividend;
    return FloatModuloStatus::Applied;
  }

  bool aNeg = false;
  bool bNeg = false;
  SmUInt aMag = 0;
  SmUInt bMag = 0;
  const bool aExact = tryGetExactSignMagnitudeFromScalar(dividend, aNeg, aMag);
  const bool bExact = tryGetExactSignMagnitudeFromScalar(divisor, bNeg, bMag);
  if (aExact && bExact) {
    return FloatModuloStatus::NotApplicable;
  }

  const bool divisorZero = bExact ? (bMag == 0u) : (divisor.scalar == 0.0);
  if (divisorZero) {
    return FloatModuloStatus::ZeroDivisor;
  }

  // Same cutoff as sin: |v| >= 2^53 has lost low integer bits, exact int or float.
  if (aExact) {
    if (!smartmath::isMagBelowExactFloatLimit(aMag)) {
      return FloatModuloStatus::NumericRange;
    }
  } else if (std::fabs(dividend.scalar) >= smartmath::kMaxExactIntFromFloat) {
    return FloatModuloStatus::NumericRange;
  }
  if (bExact) {
    if (!smartmath::isMagBelowExactFloatLimit(bMag)) {
      return FloatModuloStatus::NumericRange;
    }
  } else if (std::fabs(divisor.scalar) >= smartmath::kMaxExactIntFromFloat) {
    return FloatModuloStatus::NumericRange;
  }

  const SmFloat af = aExact ? smFloatFromExactMag(aNeg, aMag) : dividend.scalar;
  const SmFloat bf = bExact ? smFloatFromExactMag(bNeg, bMag) : divisor.scalar;
  out = makeScalarMaybeExact(std::fmod(af, bf));
  return FloatModuloStatus::Applied;
}

bool parseSmUIntFromFloat(SmFloat v, SmUInt& out) {
  if (!isWithinExactIntFromFloatRange(v) || v < 0.0) {
    return false;
  }
  if (!isFloatInSmUIntRange(v)) {
    return false;
  }
  const SmUInt u = static_cast<SmUInt>(v);
  if (v != static_cast<SmFloat>(u)) {
    return false;
  }
  out = u;
  return true;
}

EvalValue makeScalar(SmFloat v) {
  EvalValue out;
  out.kind = ValueKind::Scalar;
  out.scalarValue.scalarKind = ScalarKind::SmFloatingPoint;
  out.scalarValue.scalar = v;
  out.scalarValue.setExactSmIntValid(false);
  out.scalarValue.exactInt = 0;
  out.scalarValue.setExactSmUIntValid(false);
  out.scalarValue.exactUInt = 0;
  out.scalarValue.setDecScientificSmIntBoundHigh(false);
  out.scalarValue.imag = 0.0;
  out.scalarValue.imagExactInt = 0;
  out.scalarValue.imagExactUInt = 0;
  out.scalarValue.setImagExactSmIntValid(false);
  out.scalarValue.setImagExactSmUIntValid(false);
  return out;
}

#if SMARTMATH_COMPLEX_NUMBERS
void scalarClearCartesianRenderExact(EvalValue::ScalarValue& s) {
  s.setRenderRational(false);
  s.setImagRenderRational(false);
  s.setExactSmUIntValid(false);
  s.setImagExactSmUIntValid(false);
}
#endif

void scalarClearImaginary(EvalValue::ScalarValue& s) {
  s.imag = 0.0;
  s.imagExactInt = 0;
  s.imagExactUInt = 0;
  s.setImagExactSmIntValid(false);
  s.setImagExactSmUIntValid(false);
}

#if SMARTMATH_COMPLEX_NUMBERS
void scalarApplyExactSmIntPart(EvalValue::ScalarValue& s, bool imagPart, SmInt n) {
  if (imagPart) {
    s.imag = static_cast<SmFloat>(n);
    s.imagExactInt = n;
    s.setImagExactSmIntValid(true);
    if (n >= 0) {
      s.setImagExactSmUIntValid(true);
      s.imagExactUInt = static_cast<SmUInt>(n);
    } else {
      s.setImagExactSmUIntValid(false);
      s.imagExactUInt = 0;
    }
    s.setImagRenderRational(false);
  } else {
    s.scalar = static_cast<SmFloat>(n);
    s.scalarKind = ScalarKind::SmInt;
    s.exactInt = n;
    s.setExactSmIntValid(true);
    if (n >= 0) {
      s.setExactSmUIntValid(true);
      s.exactUInt = static_cast<SmUInt>(n);
    } else {
      s.setExactSmUIntValid(false);
      s.exactUInt = 0;
    }
    s.setRenderRational(false);
  }
}
#endif

void scalarApplyReducedRationalPart(EvalValue::ScalarValue& s, bool imagPart, SmInt num,
                                                SmUInt den) {
  SmInt n = num;
  SmUInt d = den;
  reduceSignedRational(n, d);
#if SMARTMATH_COMPLEX_NUMBERS
  if (imagPart) {
    if (d == 1u) {
      s.imag = static_cast<SmFloat>(n);
      s.imagExactInt = n;
      s.setImagExactSmIntValid(true);
      if (n >= 0) {
        s.setImagExactSmUIntValid(true);
        s.imagExactUInt = static_cast<SmUInt>(n);
      } else {
        s.setImagExactSmUIntValid(false);
        s.imagExactUInt = 0;
      }
      s.setImagRenderRational(false);
    } else {
      s.imagExactInt = n;
      s.setImagExactSmIntValid(true);
      s.imagExactUInt = d;
      s.setImagExactSmUIntValid(true);
      s.setImagRenderRational(true);
    }
    return;
  }
#else
  (void)imagPart;
#endif
  if (d == 1u) {
    s.scalar = static_cast<SmFloat>(n);
    s.scalarKind = ScalarKind::SmInt;
    s.exactInt = n;
    s.setExactSmIntValid(true);
    if (n >= 0) {
      s.setExactSmUIntValid(true);
      s.exactUInt = static_cast<SmUInt>(n);
    } else {
      s.setExactSmUIntValid(false);
      s.exactUInt = 0;
    }
    s.setRenderRational(false);
  } else {
    s.exactInt = n;
    s.setExactSmIntValid(true);
    s.exactUInt = d;
    s.setExactSmUIntValid(true);
    s.setRenderRational(true);
  }
}

#if SMARTMATH_COMPLEX_NUMBERS
EvalValue makeImaginaryUnit() {
  EvalValue out = makeScalarComplexFromFloats(0.0, 1.0);
  out.scalarValue.scalarKind = ScalarKind::SmInt;
  out.scalarValue.setExactSmIntValid(true);
  out.scalarValue.exactInt = 0;
  out.scalarValue.setExactSmUIntValid(true);
  out.scalarValue.exactUInt = 0;
  out.scalarValue.setImagExactSmIntValid(true);
  out.scalarValue.imagExactInt = 1;
  out.scalarValue.setImagExactSmUIntValid(true);
  out.scalarValue.imagExactUInt = 1u;
  out.scalarValue.scalar = 0.0;
  out.scalarValue.imag = 1.0;
  return out;
}

EvalValue makeScalarComplexFromFloats(SmFloat re, SmFloat im) {
  if (std::isnan(re) && std::isnan(im)) {
    return makeScalar(std::numeric_limits<SmFloat>::quiet_NaN());
  }
  EvalValue out = makeScalar(re);
  out.scalarValue.setRenderRational(false);
  out.scalarValue.setImagRenderRational(false);
#if SMARTMATH_FACTORINT
  out.scalarValue.setRenderIntPower(false);
#endif
  out.scalarValue.imag = im;
  out.scalarValue.setImagExactSmIntValid(false);
  out.scalarValue.setImagExactSmUIntValid(false);
  out.scalarValue.imagExactInt = 0;
  out.scalarValue.imagExactUInt = 0;
  SmInt tri = 0;
  SmInt tii = 0;
  if (tryExtractExactSmIntFromFloatForPromote(re, tri)) {
    out.scalarValue.scalarKind = ScalarKind::SmInt;
    out.scalarValue.setExactSmIntValid(true);
    out.scalarValue.exactInt = tri;
    if (tri >= 0) {
      out.scalarValue.setExactSmUIntValid(true);
      out.scalarValue.exactUInt = static_cast<SmUInt>(tri);
    } else {
      out.scalarValue.setExactSmUIntValid(false);
      out.scalarValue.exactUInt = 0;
    }
  }
  if (tryExtractExactSmIntFromFloatForPromote(im, tii)) {
    out.scalarValue.setImagExactSmIntValid(true);
    out.scalarValue.imagExactInt = tii;
    if (tii >= 0) {
      out.scalarValue.setImagExactSmUIntValid(true);
      out.scalarValue.imagExactUInt = static_cast<SmUInt>(tii);
    } else {
      out.scalarValue.setImagExactSmUIntValid(false);
      out.scalarValue.imagExactUInt = 0;
    }
  }
  if (!scalarHasNonzeroImaginaryPart(out.scalarValue)) {
    scalarClearImaginary(out.scalarValue);
  }
  return out;
}
#endif

void exactCartesianComponentClear(ExactCartesianComponent& c) {
  c.hasInt = false;
  c.intV = 0;
  c.hasUInt = false;
  c.uintV = 0;
}

void exactCartesianComponentAssignFromSignedInt(ExactCartesianComponent& c, SmInt n) {
  exactCartesianComponentClear(c);
  c.hasInt = true;
  c.intV = n;
  c.hasUInt = true;
  c.uintV = static_cast<SmUInt>(n);
}

void exactCartesianComponentAssignFromSmUInt(ExactCartesianComponent& c, SmUInt u) {
  exactCartesianComponentClear(c);
  c.hasUInt = true;
  c.uintV = u;
  if (u <= static_cast<SmUInt>(kIntMax)) {
    c.hasInt = true;
    c.intV = static_cast<SmInt>(u);
  }
}

bool tryExtractExactRealComponent(const EvalValue::ScalarValue& sv, ExactCartesianComponent& c) {
  if (sv.hasRenderRational()) {
    return false;
  }
  if (sv.hasExactSmInt()) {
    exactCartesianComponentAssignFromSignedInt(c, sv.exactInt);
    if (sv.exactInt < 0 && sv.hasExactSmUInt()) {
      c.hasUInt = true;
      c.uintV = sv.exactUInt;
    }
    return true;
  }
  if (sv.hasExactSmUInt()) {
    exactCartesianComponentAssignFromSmUInt(c, sv.exactUInt);
    return true;
  }
  SmInt t = 0;
  if (tryExtractExactSmIntFromFloatForPromote(sv.scalar, t)) {
    exactCartesianComponentAssignFromSignedInt(c, t);
    return true;
  }
  exactCartesianComponentClear(c);
  return false;
}

void setScalarFromExactCartesianComponent(EvalValue& v, const ExactCartesianComponent& c) {
  v.kind = ValueKind::Scalar;
  if (c.hasInt) {
    v.scalarValue.scalarKind = ScalarKind::SmInt;
    v.scalarValue.scalar = static_cast<SmFloat>(c.intV);
    v.scalarValue.setExactSmIntValid(true);
    v.scalarValue.exactInt = c.intV;
    if (c.intV >= 0) {
      v.scalarValue.setExactSmUIntValid(true);
      v.scalarValue.exactUInt = static_cast<SmUInt>(c.intV);
    } else if (c.hasUInt) {
      v.scalarValue.setExactSmUIntValid(true);
      v.scalarValue.exactUInt = c.uintV;
    } else {
      v.scalarValue.setExactSmUIntValid(false);
      v.scalarValue.exactUInt = 0;
    }
  } else if (c.hasUInt) {
    v.scalarValue.scalarKind = ScalarKind::SmUInt;
    v.scalarValue.scalar = static_cast<SmFloat>(c.uintV);
    v.scalarValue.setExactSmUIntValid(true);
    v.scalarValue.exactUInt = c.uintV;
    if (c.uintV <= static_cast<SmUInt>(kIntMax)) {
      v.scalarValue.setExactSmIntValid(true);
      v.scalarValue.exactInt = static_cast<SmInt>(c.uintV);
    } else {
      v.scalarValue.setExactSmIntValid(false);
      v.scalarValue.exactInt = 0;
    }
  } else {
    v.scalarValue.scalarKind = ScalarKind::SmFloatingPoint;
    v.scalarValue.scalar = 0.0;
    v.scalarValue.setExactSmIntValid(false);
    v.scalarValue.setExactSmUIntValid(false);
  }
  v.scalarValue.setDecScientificSmIntBoundHigh(false);
  scalarClearImaginary(v.scalarValue);
}

bool tryQuotExactSmInt(SmInt num, SmInt den, SmInt& quo) {
  if (den == 0 || (den == -1 && num == kIntMin)) {
    return false;
  }
  quo = num / den;
  return quo * den == num;
}

bool tryMulSmUIntChecked(SmUInt a, SmUInt b, SmUInt& out) {
  if (b != 0u && a > (kUIntMax / b)) {
    return false;
  }
  out = a * b;
  return true;
}

bool tryPowSmUIntChecked(SmUInt base, SmUInt exp, SmUInt& out) {
  SmUInt r = 1;
  SmUInt b = base;
  SmUInt e = exp;
  while (e > 0u) {
    if ((e & 1u) != 0u && !tryMulSmUIntChecked(r, b, r)) {
      return false;
    }
    e >>= 1;
    if (e > 0u && !tryMulSmUIntChecked(b, b, b)) {
      return false;
    }
  }
  out = r;
  return true;
}

bool passExactAbsFloatFactorGates(SmFloat f, bool strictAbsFAboveOne) {
  if (!std::isfinite(f) || f == 0.0) {
    return false;
  }
  if (strictAbsFAboveOne) {
    if (std::fabs(f) <= 1.0) {
      return false;
    }
  } else if (std::fabs(f) < 1.0) {
    return false;
  }
  SmInt tmp = 0;
  return !nearlyInt(f, tmp);
}

bool getExactRoundedIntFromFloatResult(SmFloat r, bool boundAbsResultTo2_53, SmInt& outI) {
  const SmFloat rounded = std::round(r);
  if (!isWithinExactIntFromFloatRange(rounded)) {
    return false;
  }
  const SmInt roundedI = static_cast<SmInt>(rounded);
  if (static_cast<SmFloat>(roundedI) != r || roundedI == 0) {
    return false;
  }
  if (boundAbsResultTo2_53 && std::fabs(static_cast<SmFloat>(roundedI)) > kMaxExactIntFromFloat) {
    return false;
  }
  outI = roundedI;
  return true;
}

bool verifyExactIntFloatOpResidue(
    ScalarExactKind kind,
    SmInt intSigned,
    SmUInt intUnsigned,
    SmFloat f,
    SmInt resultSigned,
    SmUInt resultUnsigned,
    bool isMultiply) {
  if (kind == ScalarExactKind::Signed) {
    if (isMultiply) {
      return relCloseExactIntFloat(
          static_cast<SmFloat>(resultSigned) - static_cast<SmFloat>(intSigned) * f, 0.0);
    }
    return relCloseExactIntFloat(
        static_cast<SmFloat>(intSigned) - static_cast<SmFloat>(resultSigned) * f, 0.0);
  }
  if (isMultiply) {
    return relCloseExactIntFloat(
        static_cast<SmFloat>(resultUnsigned) - static_cast<SmFloat>(intUnsigned) * f, 0.0);
  }
  return relCloseExactIntFloat(
      static_cast<SmFloat>(intUnsigned) - static_cast<SmFloat>(resultUnsigned) * f, 0.0);
}

bool verifyExactIntFloatOpCrossMultiply(
    ScalarExactKind kind,
    SmInt intSigned,
    SmUInt intUnsigned,
    SmFloat floatV,
    SmInt resultSigned,
    SmUInt resultUnsigned,
    SmInt ratA,
    SmInt ratB,
    bool isMultiply) {
  if (kind == ScalarExactKind::Signed) {
    const SmInt signF = floatV < 0.0 ? -1 : 1;
    SmInt resultSignedScaled = 0;
    SmInt lhs = 0;
    SmInt rhs = 0;
    if (!tryMulSmIntChecked(resultSigned, signF, resultSignedScaled)) {
      return false;
    }
    if (isMultiply) {
      if (!tryMulSmIntChecked(resultSignedScaled, ratB, lhs) || !tryMulSmIntChecked(intSigned, ratA, rhs)) {
        return false;
      }
    } else if (!tryMulSmIntChecked(resultSignedScaled, ratA, lhs) || !tryMulSmIntChecked(intSigned, ratB, rhs)) {
      return false;
    }
    return lhs == rhs;
  }
  SmUInt lhs = 0;
  SmUInt rhs = 0;
  if (isMultiply) {
    if (!tryMulSmUIntChecked(resultUnsigned, static_cast<SmUInt>(ratB), lhs) ||
        !tryMulSmUIntChecked(intUnsigned, static_cast<SmUInt>(ratA), rhs)) {
      return false;
    }
  } else if (!tryMulSmUIntChecked(resultUnsigned, static_cast<SmUInt>(ratA), lhs) ||
             !tryMulSmUIntChecked(intUnsigned, static_cast<SmUInt>(ratB), rhs)) {
    return false;
  }
  return lhs == rhs;
}

bool tryPromoteExactIntFromFloatOp(
    ScalarExactKind kind,
    SmInt intSigned,
    SmUInt intUnsigned,
    SmFloat f,
    SmFloat r,
    bool isMultiply,
    EvalValue& outV) {
  if (!passExactAbsFloatFactorGates(f, isMultiply)) {
    return false;
  }
  if (kind == ScalarExactKind::Signed) {
    if (std::fabs(static_cast<SmFloat>(intSigned)) > kMaxExactIntFromFloat) {
      return false;
    }
  } else if (f < 0.0 || static_cast<SmFloat>(intUnsigned) > kMaxExactIntFromFloat) {
    return false;
  }
  SmInt resultSigned = 0;
  if (!getExactRoundedIntFromFloatResult(r, isMultiply, resultSigned)) {
    return false;
  }
  SmUInt resultUnsigned = 0;
  if (kind == ScalarExactKind::Unsigned) {
    if (resultSigned < 0) {
      return false;
    }
    resultUnsigned = static_cast<SmUInt>(resultSigned);
    if (isMultiply && static_cast<SmFloat>(resultUnsigned) > kMaxExactIntFromFloat) {
      return false;
    }
  }
  if (!verifyExactIntFloatOpResidue(
          kind, intSigned, intUnsigned, f, resultSigned, resultUnsigned, isMultiply)) {
    return false;
  }
  SmInt ratA = 0;
  SmInt ratB = 0;
  if (!tryRecoverReducedRationalFromFloatAbs(std::fabs(f), ratA, ratB)) {
    return false;
  }
  if (!verifyExactIntFloatOpCrossMultiply(
          kind, intSigned, intUnsigned, f, resultSigned, resultUnsigned, ratA, ratB, isMultiply)) {
    return false;
  }
  if (kind == ScalarExactKind::Signed) {
    outV = makeScalarInt(resultSigned);
  } else {
    outV = makeScalarSmUInt(resultUnsigned);
  }
  return true;
}

bool tryNearIntReciprocal(SmFloat floatV, SmFloat bound, bool useAbs, SmFloat& outRounded) {
  constexpr SmFloat kEps = kTolLost3;
  const SmFloat inv = 1.0 / floatV;
  const SmFloat target = useAbs ? std::fabs(inv) : inv;
  const SmFloat rounded = std::round(target);
  if (std::fabs(rounded) <= 1.0 || std::fabs(rounded) >= bound) {
    return false;
  }
  if (std::fabs(target - rounded) >
      kEps * std::max(static_cast<SmFloat>(1), std::fabs(target))) {
    return false;
  }
  outRounded = rounded;
  return true;
}

bool tryApplyExactIntFloatOpFromFloatSide(
    ScalarExactKind kind,
    bool isMultiply,
    SmInt intSigned,
    SmUInt intUnsigned,
    SmFloat f,
    SmFloat r,
    EvalValue& outV) {
  if (!std::isfinite(f) || f == 0.0) {
    return false;
  }
  SmInt tmp = 0;
  SmFloat invRound = 0.0;

  if (kind == ScalarExactKind::Unsigned) {
    if (isMultiply) {
      if (f <= 0.0) {
        return false;
      }
      if (f < 1.0 && !nearlyInt(f, tmp)) {
        if (tryNearIntReciprocal(f, kFloatSmUIntBound, false, invRound) && invRound > 1.0) {
          const SmUInt nU = static_cast<SmUInt>(invRound);
          if (nU != 0u && (intUnsigned % nU) == 0u) {
            outV = makeScalarSmUInt(intUnsigned / nU);
            return true;
          }
        }
      }
      return tryPromoteExactIntFromFloatOp(
          ScalarExactKind::Unsigned, 0, intUnsigned, f, r, true, outV);
    }
    if (std::fabs(f) < 1.0 && !nearlyInt(f, tmp)) {
      if (tryNearIntReciprocal(f, kFloatSmUIntBound, false, invRound)) {
        if (invRound > 0.0) {
          const SmUInt nU = static_cast<SmUInt>(invRound);
          SmUInt qU = 0;
          if (tryMulSmUIntChecked(intUnsigned, nU, qU)) {
            outV = makeScalarSmUInt(qU);
            return true;
          }
        } else if (invRound < 0.0) {
          const SmUInt nU = static_cast<SmUInt>(-invRound);
          SmUInt qU = 0;
          if (tryMulSmUIntChecked(intUnsigned, nU, qU) &&
              qU <= static_cast<SmUInt>(kIntMax)) {
            outV = makeScalarInt(-static_cast<SmInt>(qU));
            return true;
          }
        }
      }
    }
    return tryPromoteExactIntFromFloatOp(
        ScalarExactKind::Unsigned, 0, intUnsigned, f, r, false, outV);
  }

  if (isMultiply) {
    if (std::fabs(f) < 1.0) {
      if (nearlyInt(f, tmp)) {
        return false;
      }
      if (!tryNearIntReciprocal(f, kFloatSmIntBound, true, invRound)) {
        return false;
      }
      const SmInt nI = static_cast<SmInt>(invRound);
      if (nI <= 1 || (intSigned % nI) != 0) {
        return false;
      }
      SmInt qI = intSigned / nI;
      if (f < 0.0) {
        if (qI == kIntMin) {
          return false;
        }
        qI = -qI;
      }
      outV = makeScalarInt(qI);
      return true;
    }
    return tryPromoteExactIntFromFloatOp(
        ScalarExactKind::Signed, intSigned, 0u, f, r, true, outV);
  }

  if (std::fabs(f) < 1.0 && !nearlyInt(f, tmp)) {
    if (tryNearIntReciprocal(f, kFloatSmIntBound, false, invRound)) {
      const SmInt nI = static_cast<SmInt>(invRound);
      SmInt qI = 0;
      if (tryMulSmIntChecked(intSigned, nI, qI)) {
        outV = makeScalarInt(qI);
        return true;
      }
      if (intSigned >= 0 && nI > 0) {
        const SmUInt nU = static_cast<SmUInt>(nI);
        SmUInt qU = 0;
        if (tryMulSmUIntChecked(static_cast<SmUInt>(intSigned), nU, qU)) {
          outV = makeScalarSmUInt(qU);
          return true;
        }
      }
    }
  }
  return tryPromoteExactIntFromFloatOp(
      ScalarExactKind::Signed, intSigned, 0u, f, r, false, outV);
}

EvalValue makeScalarMaybeExact(SmFloat v) {
  EvalValue out = makeScalar(v);
  SmInt asInt = 0;
  if (tryExtractExactSmIntFromFloatForPromote(v, asInt)) {
    out.scalarValue.scalarKind = ScalarKind::SmInt;
    out.scalarValue.setExactSmIntValid(true);
    out.scalarValue.exactInt = asInt;
    if (asInt >= 0) {
      out.scalarValue.setExactSmUIntValid(true);
      out.scalarValue.exactUInt = static_cast<SmUInt>(asInt);
    }
  }
  return out;
}

EvalValue makeScalarInt(SmInt v) {
  EvalValue out;
  out.kind = ValueKind::Scalar;
  out.scalarValue.scalarKind = ScalarKind::SmInt;
  out.scalarValue.scalar = static_cast<SmFloat>(v);
  out.scalarValue.setExactSmIntValid(true);
  out.scalarValue.exactInt = v;
  out.scalarValue.setExactSmUIntValid(v >= 0);
  out.scalarValue.exactUInt = (v >= 0) ? static_cast<SmUInt>(v) : 0;
  out.scalarValue.setDecScientificSmIntBoundHigh(false);
  out.scalarValue.imag = 0.0;
  out.scalarValue.imagExactInt = 0;
  out.scalarValue.imagExactUInt = 0;
  out.scalarValue.setImagExactSmIntValid(false);
  out.scalarValue.setImagExactSmUIntValid(false);
  return out;
}

EvalValue makeScalarSmUInt(SmUInt v) {
  EvalValue out;
  out.kind = ValueKind::Scalar;
  out.scalarValue.scalarKind = ScalarKind::SmUInt;
  out.scalarValue.scalar = static_cast<SmFloat>(v);
  out.scalarValue.setExactSmUIntValid(true);
  out.scalarValue.exactUInt = v;
  if (v <= static_cast<SmUInt>(kIntMax)) {
    out.scalarValue.setExactSmIntValid(true);
    out.scalarValue.exactInt = static_cast<SmInt>(v);
  } else {
    out.scalarValue.setExactSmIntValid(false);
    out.scalarValue.exactInt = 0;
  }
  out.scalarValue.setDecScientificSmIntBoundHigh(false);
  out.scalarValue.imag = 0.0;
  out.scalarValue.imagExactInt = 0;
  out.scalarValue.imagExactUInt = 0;
  out.scalarValue.setImagExactSmIntValid(false);
  out.scalarValue.setImagExactSmUIntValid(false);
  return out;
}

EvalValue makeScalarSmUIntPreferInt(SmUInt v) {
  if (v <= static_cast<SmUInt>(kIntMax)) {
    return makeScalarInt(static_cast<SmInt>(v));
  }
  return makeScalarSmUInt(v);
}

#if SMARTMATH_TIME_VALUES
EvalValue makeScalarTimeMs(SmInt totalMs) {
  EvalValue out;
  out.kind = ValueKind::Scalar;
  out.scalarValue.scalarKind = ScalarKind::Time;
  out.scalarValue.scalar = static_cast<SmFloat>(totalMs) / 1000.0;
  out.scalarValue.exactInt = totalMs;
  out.scalarValue.setExactSmIntValid(false);
  out.scalarValue.setExactSmUIntValid(false);
  out.scalarValue.setDecScientificSmIntBoundHigh(false);
  out.scalarValue.imag = 0.0;
  out.scalarValue.imagExactInt = 0;
  out.scalarValue.imagExactUInt = 0;
  out.scalarValue.setImagExactSmIntValid(false);
  out.scalarValue.setImagExactSmUIntValid(false);
  return out;
}

SmInt timeTotalMsFromScalarValue(const EvalValue::ScalarValue& s) {
  return s.exactInt;
}
#endif

EvalValue makeArrayFromScalars(const std::vector<EvalValue>& v) {
  EvalValue out;
  out.kind = ValueKind::Array;
  out.scalarValue.scalarKind = ScalarKind::SmFloatingPoint;
  out.arr.resize(v.size());
  for (std::size_t i = 0; i < v.size(); ++i) {
    out.arr[i] = v[i].scalarValue;
  }
  return out;
}

EvalValue makeArrayFromScalarValues(const std::vector<EvalValue::ScalarValue>& v) {
  EvalValue out;
  out.kind = ValueKind::Array;
  out.scalarValue.scalarKind = ScalarKind::SmFloatingPoint;
  out.arr = v;
  return out;
}

int expandUnpackedArgs(const std::vector<EvalValue>& in, std::vector<EvalValue>& out) {
  out.clear();
  std::size_t reserveCount = 0;
  bool hasExpandMarkers = false;
  for (const auto& arg : in) {
    if (arg.hasExpandArgs()) hasExpandMarkers = true;
    if (arg.hasExpandArgs() && arg.kind == ValueKind::Array) reserveCount += arg.arr.size();
    else reserveCount += 1;
  }
  if (!hasExpandMarkers) {
    return 0;
  }
  out.reserve(reserveCount);

  for (const auto& arg : in) {
    if (!arg.hasExpandArgs()) {
      out.emplace_back(arg);
      continue;
    }
    if (arg.kind == ValueKind::Array) {
      for (const auto& item : arg.arr) {
        out.emplace_back(scalarFromScalarValue(item));
      }
    } else {
      EvalValue copy = arg;
      copy.setExpandArgs(false);
      out.emplace_back(std::move(copy));
    }
  }
  return static_cast<int>(out.size());
}

bool negateEvalValue(EvalContext& ctx, EvalValue& v) {
  if (v.kind == ValueKind::Array) {
    std::vector<EvalValue> elems;
    elems.reserve(v.arr.size());
    for (std::size_t i = 0; i < v.arr.size(); ++i) {
      EvalValue elem = scalarFromArrayAt(v, i);
      if (!negateEvalValue(ctx, elem)) {
        return false;
      }
      elems.emplace_back(std::move(elem));
    }
    v = makeArrayFromScalars(elems);
    return true;
  }
#if SMARTMATH_TIME_VALUES
  if (v.scalarValue.scalarKind == ScalarKind::Time) {
    const SmInt ms = timeTotalMsFromScalarValue(v.scalarValue);
    if (ms == kIntMin) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return false;
    }
    v = makeScalarTimeMs(-ms);
    return true;
  }
#endif
#if SMARTMATH_COMPLEX_NUMBERS
  if (scalarHasNonzeroImaginaryPart(v.scalarValue)) {
    EvalValue exactNeg{};
    if (tryNegateExactComplexScalar(v.scalarValue, exactNeg)) {
      v = std::move(exactNeg);
      return true;
    }
    SmFloat re = 0.0;
    SmFloat im = 0.0;
    scalarLoadCartesian(v.scalarValue, re, im);
    v = makeScalarComplexFromFloats(-re, -im);
    return true;
  }
#endif
  if (v.scalarValue.hasDecScientificSmIntBoundHigh()) {
    const SmFloat p63 = kFloatSmIntBound;
    if (v.scalarValue.scalar == p63) {
      v = makeScalarInt(kIntMin);
      return true;
    }
    if (v.scalarValue.scalar == -p63) {
      v = makeScalarSmUInt(kIntMinMag);
      return true;
    }
  }
  if (v.scalarValue.hasExactSmInt()) {
    const SmInt x = v.scalarValue.exactInt;
    if (x == kIntMin) {
      v = makeScalarSmUInt(kIntMinMag);
      return true;
    }
    v = makeScalarInt(-x);
    return true;
  }
  if (v.scalarValue.hasExactSmUInt()) {
    const SmUInt u = v.scalarValue.exactUInt;
    if (u == 0) {
      v = makeScalarInt(0);
      return true;
    }
    if (u == kIntMinMag) {
      v = makeScalarInt(kIntMin);
      return true;
    }
    if (u <= static_cast<SmUInt>(kIntMax)) {
      v = makeScalarInt(-static_cast<SmInt>(u));
      return true;
    }
    v = makeScalarMaybeExact(-static_cast<SmFloat>(u));
    return true;
  }
  v = makeScalarMaybeExact(-v.scalarValue.scalar);
  return true;
}

#if SMARTMATH_LAMBDA_FUNCTIONS
EvalValue makeInlineLambdaValue(std::vector<std::string> params, LambdaBodyRef body) {
  EvalValue v;
  v.kind = ValueKind::InlineLambda;
  v.lambdaParams = std::move(params);
  v.lambdaBody = std::move(body);
  return v;
}
#endif

EvalValue makeRationalReduced(SmInt num, SmUInt den) {
  EvalValue out = makeScalarMaybeExact(static_cast<SmFloat>(num) / static_cast<SmFloat>(den));
  scalarApplyReducedRationalPart(out.scalarValue, false, num, den);
  return out;
}

EvalValue applyAbsScalarValue(const EvalValue::ScalarValue& s) {
  const SmFloat x = s.scalar;
  if (std::isnan(x)) {
    return makeScalar(std::numeric_limits<SmFloat>::quiet_NaN());
  }
  if (s.hasExactSmUInt() && !s.hasExactSmInt()) {
    return makeScalarSmUInt(s.exactUInt);
  }
  if (s.hasExactSmInt()) {
    if (s.exactInt >= 0) {
      return makeScalarInt(s.exactInt);
    }
    if (s.exactInt == kIntMin) {
      return makeScalarSmUInt(kIntMinMag);
    }
    return makeScalarInt(-s.exactInt);
  }
  if (s.hasExactSmUInt()) {
    return makeScalarSmUInt(s.exactUInt);
  }
  return makeScalarMaybeExact(std::fabs(x));
}

SmFloat applyRoundingOpFloat(BuiltinFunctionId id, SmFloat x) {
  switch (id) {
    case BuiltinFunctionId::Floor:
      return std::floor(x);
    case BuiltinFunctionId::Ceil:
      return std::ceil(x);
    case BuiltinFunctionId::Trunc:
    case BuiltinFunctionId::Int:
      return std::trunc(x);
    case BuiltinFunctionId::Round:
      return std::round(x);
    default:
      return x;
  }
}

EvalValue calcRoundingFn(BuiltinFunctionId id, const EvalValue::ScalarValue& s)
{
  const SmFloat x = s.scalar;
  if (!std::isfinite(x))
    return makeScalar(x);

  if (s.hasExactSmUInt())
    return makeScalarSmUInt(s.exactUInt);

  if (s.hasExactSmInt())
    return makeScalarInt(s.exactInt);

  if (x > kMaxExactIntFromFloat || x < -kMaxExactIntFromFloat)
  {
    const SmFloat p63 = kFloatSmIntBound;
    // [-2^63, 2^63): kIntMax is not a double, so do not convert it (clang -Wimplicit-const-int-float-conversion).
    if (x < p63 && x >= -p63)
      return makeScalarInt(static_cast<SmInt>(x));

    const SmFloat p64 = kFloatSmUIntBound;
    if (x >= 0.0 && x < p64 && x == std::trunc(x)) {
      const SmUInt u = static_cast<SmUInt>(x);
      if (static_cast<SmFloat>(u) == x)
        return makeScalarSmUInt(u);
    }

    return makeScalar(applyRoundingOpFloat(id, x));
  }

  return makeScalarInt(static_cast<SmInt>(applyRoundingOpFloat(id, x)));
}

std::string formatRationalParts(SmInt num, SmUInt den) {
  if (num == 0) {
    return "0";
  }
  if (den == 1u) {
    return smartmath::intToString(num);
  }
  return smartmath::intToString(num) + "/" + smartmath::uintToString(den);
}

bool tryFormatRationalScalar(const EvalValue::ScalarValue& sv, std::string& outText) {
  if (!sv.hasRenderRational()) {
    return false;
  }
  const SmInt num = sv.exactInt;
  const SmUInt den = sv.exactUInt;
  if (den == 0u) {
    return false;
  }
  outText = formatRationalParts(num, den);
  return true;
}

#if SMARTMATH_FACTORINT
std::string formatIntPowerParts(SmInt baseV, SmUInt expV) {
  if (expV <= 1u) {
    return smartmath::intToString(baseV);
  }
  return smartmath::intToString(baseV) + "**" + smartmath::uintToString(expV);
}

bool tryFormatIntPowerScalar(const EvalValue::ScalarValue& sv, std::string& outText) {
  if (!sv.hasRenderIntPower() || sv.imagExactUInt <= 1u) {
    return false;
  }
  outText = formatIntPowerParts(sv.imagExactInt, sv.imagExactUInt);
  return true;
}
#endif

std::string formatScalar(const EvalValue& v, RenderBase base, bool supportComplexNumbers) {
  const int baseCode = static_cast<int>(base);
  const SmFloat dval = v.scalarValue.scalar;
#if SMARTMATH_TIME_VALUES
  if (v.scalarValue.scalarKind == ScalarKind::Time) {
    return formatTimeCanonicalFromMs(timeTotalMsFromScalarValue(v.scalarValue));
  }
#endif
#if SMARTMATH_COMPLEX_NUMBERS
  if (supportComplexNumbers && scalarHasNonzeroImaginaryPart(v.scalarValue)) {
    if (base == RenderBase::Dec) {
      std::string ratCx;
      if (tryFormatComplexRationalScalar(v.scalarValue, ratCx)) {
        return ratCx;
      }
    }
    if (base != RenderBase::Dec) {
      return formatComplexScalarWithRenderBase(v.scalarValue, base, v.hasRenderUnsigned(), supportComplexNumbers);
    }
    return formatComplexScalarValue(v.scalarValue, supportComplexNumbers);
  }
#endif
  if (base == RenderBase::Dec) {
    std::string ratText;
    if (tryFormatRationalScalar(v.scalarValue, ratText)) {
      return ratText;
    }
#if SMARTMATH_FACTORINT
    std::string powText;
    if (tryFormatIntPowerScalar(v.scalarValue, powText)) {
      return powText;
    }
#endif
  }
  if (base == RenderBase::Dec) {
    if (v.scalarValue.hasExactSmInt()) {
      return smartmath::intToString(v.scalarValue.exactInt);
    }
    if (v.scalarValue.hasExactSmUInt()) {
      return smartmath::uintToString(v.scalarValue.exactUInt);
    }
    const SmFloat p63 = kFloatSmIntBound;
    if (v.scalarValue.hasDecScientificSmIntBoundHigh()) {
      if (dval == p63) {
        return posSmIntBoundDecText();
      }
      if (dval == -p63) {
        return negSmIntBoundDecText();
      }
    }
    return formatFloatFast(dval);
  }

  SmUInt u = 0;
  if (v.scalarValue.hasExactSmUInt()) {
    u = v.scalarValue.exactUInt;
  } else if (v.scalarValue.hasExactSmInt() && v.scalarValue.exactInt >= 0) {
    u = static_cast<SmUInt>(v.scalarValue.exactInt);
  } else if (v.scalarValue.hasExactSmInt() && v.scalarValue.exactInt < 0) {
    const SmInt iv = v.scalarValue.exactInt;
    return formatSignedMagnitudeForRenderBase(iv, baseCode, v.hasRenderUnsigned());
  } else if (!parseSmUIntFromFloat(dval, u)) {
    return formatScalar(v, RenderBase::Dec, supportComplexNumbers);
  }

  return formatUnsignedForRenderBase(u, baseCode);
}

std::string valueToString(const EvalValue& v, RenderBase forcedBase, bool supportComplexNumbers) {
  if (v.kind == ValueKind::DefinedFunction) {
    return v.funcRefName;
  }
  if (v.kind == ValueKind::Scalar) {
    return formatScalar(v, forcedBase, supportComplexNumbers);
  }
  if (v.kind == ValueKind::InlineLambda) {
    return "";
  }
  std::string out = "(";
  for (std::size_t i = 0; i < v.arr.size(); ++i) {
    if (i) out += STR_COMMA;
    EvalValue e = scalarFromScalarValue(v.arr[i]);
    e.setRenderUnsigned(v.hasRenderUnsigned());
    out += formatScalar(e, forcedBase, supportComplexNumbers);
  }
  out += ")";
  return out;
}

std::string valueToString(const EvalValue& v, bool supportComplexNumbers) {
  return valueToString(v, v.getRenderBase(), supportComplexNumbers);
}

std::string stripErrorLocationSuffix(const std::string& errFull) {
  const std::size_t posAt = errFull.find(" at ");
  if (posAt != std::string::npos) {
    return errFull.substr(0, posAt);
  }
  return errFull;
}

bool isUtf8ContinuationByte(unsigned char b) {
  return (b & 0xC0u) == 0x80u;
}

// Candidate lead for a UTF-8 character covering 1-based atPos: walk back over at most 3 continuation bytes.
int utf8LeadCandidateAt(const unsigned char* p, int atPos) {
  int lead = atPos;
  int walked = 0;
  while (lead > 1 && isUtf8ContinuationByte(p[lead - 1]) && walked < 3) {
    --lead;
    ++walked;
  }
  return lead;
}

// Length of a valid UTF-8 character at 1-based atPos, or 0 when the bytes are not a valid sequence.
int validUtf8CharLenAtPtr(const unsigned char* p, int n, int atPos) {
  if (p == nullptr || atPos < 1 || atPos > n) {
    return 0;
  }
  const unsigned char b0 = p[atPos - 1];
  int need = 0;
  if (b0 <= 0x7Fu) {
    return 1;
  }
  if (b0 >= 0xC2u && b0 <= 0xDFu) {
    need = 2;
  } else if (b0 >= 0xE0u && b0 <= 0xEFu) {
    need = 3;
  } else if (b0 >= 0xF0u && b0 <= 0xF4u) {
    need = 4;
  } else {
    return 0;
  }
  if (atPos + need - 1 > n) {
    return 0;
  }
  for (int i = 1; i < need; ++i) {
    if (!isUtf8ContinuationByte(p[atPos - 1 + i])) {
      return 0;
    }
  }
  const unsigned char b1 = p[atPos];
  if (b0 == 0xE0u && b1 < 0xA0u) {
    return 0;
  }
  if (b0 == 0xEDu && b1 > 0x9Fu) {
    return 0;
  }
  if (b0 == 0xF0u && b1 < 0x90u) {
    return 0;
  }
  if (b0 == 0xF4u && b1 > 0x8Fu) {
    return 0;
  }
  return need;
}

// If 1-based atPos is covered by a valid UTF-8 character, set lead/seqEnd and return true.
bool findValidUtf8CharCovering(const unsigned char* p, int n, int atPos, int& lead, int& seqEnd) {
  if (p == nullptr || atPos < 1 || atPos > n) {
    return false;
  }
  lead = utf8LeadCandidateAt(p, atPos);
  const int seqLen = validUtf8CharLenAtPtr(p, n, lead);
  if (seqLen <= 0) {
    return false;
  }
  seqEnd = lead + seqLen - 1;
  return atPos >= lead && atPos <= seqEnd;
}

// If inclusive 1-based endPos splits a valid UTF-8 character, extend through that character.
// Invalid or incomplete trailing bytes keep the original cut.
int extendEndPosThroughValidUtf8(const std::string& s, int endPos) {
  const int n = static_cast<int>(s.size());
  if (endPos < 1 || endPos >= n) {
    return endPos;
  }
  const unsigned char* p = reinterpret_cast<const unsigned char*>(s.data());
  // Fast path: the next byte is not a continuation, so endPos is not inside a multi-byte character.
  if (!isUtf8ContinuationByte(p[endPos])) {
    return endPos;
  }
  int lead = 0;
  int seqEnd = 0;
  if (!findValidUtf8CharCovering(p, n, endPos, lead, seqEnd)) {
    return endPos;
  }
  if (seqEnd > endPos) {
    return seqEnd;
  }
  return endPos;
}

// If inclusive 1-based startPos splits a valid UTF-8 character, retreat to that character's lead.
// Invalid or incomplete leading bytes keep the original cut.
int retreatStartPosThroughValidUtf8(const std::string& s, int startPos) {
  const int n = static_cast<int>(s.size());
  if (startPos <= 1 || startPos > n) {
    return startPos;
  }
  const unsigned char* p = reinterpret_cast<const unsigned char*>(s.data());
  // Fast path: this byte is not a continuation, so startPos is not inside a multi-byte character.
  if (!isUtf8ContinuationByte(p[startPos - 1])) {
    return startPos;
  }
  int lead = 0;
  int seqEnd = 0;
  if (!findValidUtf8CharCovering(p, n, startPos, lead, seqEnd)) {
    return startPos;
  }
  if (lead < startPos) {
    return lead;
  }
  return startPos;
}

std::string buildErrorSnippet(const std::string& exprText, int col) {
  if (exprText.empty()) {
    return std::string();
  }
  int exprLen = static_cast<int>(exprText.size());
  if (col < 1) {
    col = 1;
  }
  if (col > exprLen + 1) {
    col = exprLen + 1;
  }
  const int leftSpan = 18;
  const int rightSpan = 18;
  int startPos = col - leftSpan;
  int endPos = col + rightSpan;
  if (startPos < 1) {
    startPos = 1;
  }
  if (endPos > exprLen) {
    endPos = exprLen;
  }
  if (endPos < startPos) {
    endPos = startPos;
  }
  startPos = retreatStartPosThroughValidUtf8(exprText, startPos);
  endPos = extendEndPosThroughValidUtf8(exprText, endPos);
  const std::string snippet = exprText.substr(static_cast<std::size_t>(startPos - 1),
                                              static_cast<std::size_t>(endPos - startPos + 1));
  int markerPos = col - startPos + 1;
  if (markerPos < 1) {
    markerPos = 1;
  }
  if (markerPos > static_cast<int>(snippet.size()) + 1) {
    markerPos = static_cast<int>(snippet.size()) + 1;
  }
  return snippet.substr(0, static_cast<std::size_t>(markerPos - 1)) + '|' +
         snippet.substr(static_cast<std::size_t>(markerPos - 1));
}

int EvalContext::currentParseErrorColumn() const {
  if (sourceExpr.empty() || !p) {
    return 0;
  }
  const char* const base = sourceExpr.c_str();
  const char* const end = base + sourceExpr.size();
  if (p < base || p > end) {
    return 0;
  }
  // 1-based index within ``sourceExpr``.
  return static_cast<int>(p - base) + 1;
}

bool messageIsFunctionHint(const std::string& msg) {
  return msg.compare(0, std::char_traits<char>::length(STR_HINT_PREFIX), STR_HINT_PREFIX) == 0 ||
         msg.compare(0, std::char_traits<char>::length(STR_USER_DEFINED_FUNCTION_COLON),
                     STR_USER_DEFINED_FUNCTION_COLON) == 0;
}

void EvalContext::fail(const std::string& msg) {
  if (parseError) {
    return;
  }
  parseError = true;
  // Signature hints are not location diagnostics (Basic Parser_IsFunctionHintError).
  if (messageIsFunctionHint(msg) || messageIsFunctionHint(stripErrorLocationSuffix(msg))) {
    errorText = stripErrorLocationSuffix(msg);
    return;
  }
  // Already located (e.g. remapped body error, or re-fail of a child context message).
  if (msg.find(" at ") != std::string::npos) {
    errorText = msg;
    return;
  }
  // Nested body contexts stay message-only; remap helpers call failAtColumn on the root.
  if (!isRootInputExpr) {
    errorText = msg;
    return;
  }
  const int col = currentParseErrorColumn();
  if (col <= 0 || sourceExpr.empty()) {
    errorText = msg;
    return;
  }
  errorText = msg + " at col " + std::to_string(col) + ":  " + buildErrorSnippet(sourceExpr, col);
}

void EvalContext::failAtColumn(const std::string& msg, int col) {
  if (parseError) {
    return;
  }
  parseError = true;
  const std::string bare = stripErrorLocationSuffix(msg);
  if (messageIsFunctionHint(bare) || sourceExpr.empty() || col <= 0) {
    errorText = bare;
    return;
  }
  errorText = bare + " at col " + std::to_string(col) + ":  " + buildErrorSnippet(sourceExpr, col);
}

void EvalContext::clearParseErrorForRemap() {
  parseError = false;
  errorText.clear();
}

std::string unaryFunctionFailureMessage(const std::string& innerMsg) {
  if (innerMsg.empty()) {
    return STR_INCOMPATIBLE_OPERANDS;
  }
  if (innerMsg.find(STR_USER_DEFINED_FUNCTION_COLON) != std::string::npos) {
    return innerMsg;
  }
  if (innerMsg.find(STR_HINT_PREFIX) != std::string::npos) {
    return innerMsg;
  }
  return innerMsg;
}

int unaryBodyErrorColumn(
    const int bodyStartCol,
    const int bodyErrorCol,
    const std::string& msg,
    const std::string& rootExpr) {
  if (bodyStartCol <= 0 || bodyErrorCol <= 0) {
    return 0;
  }
  int col = bodyStartCol + bodyErrorCol - 1;
  const std::size_t uvPos = msg.find(STR_UNKNOWN_VARIABLE_COLON);
  if (uvPos != std::string::npos) {
    std::string uvName = msg.substr(uvPos + std::char_traits<char>::length(STR_UNKNOWN_VARIABLE_COLON));
    while (!uvName.empty() && isParserSpaceByte(uvName.front())) {
      uvName.erase(uvName.begin());
    }
    while (!uvName.empty() && isParserSpaceByte(uvName.back())) {
      uvName.pop_back();
    }
    if (!uvName.empty() && !rootExpr.empty() && bodyStartCol <= static_cast<int>(rootExpr.size())) {
      const std::size_t found = rootExpr.find(uvName, static_cast<std::size_t>(bodyStartCol - 1));
      if (found != std::string::npos) {
        col = static_cast<int>(found) + 1;
      }
    }
  }
  return col;
}

void pointParseCursorAtName(EvalContext& ctx, const std::string& name) {
  if (ctx.sourceExpr.empty() || name.empty()) {
    return;
  }
  const std::size_t pos = ctx.sourceExpr.find(name);
  if (pos == std::string::npos) {
    return;
  }
  const char* const base = ctx.sourceExpr.c_str();
  const char* const at = base + pos;
  const char* const end = base + ctx.sourceExpr.size();
  if (at >= base && at <= end) {
    ctx.p = at;
  }
}

void applyUnaryBodyRemapFailure(
    EvalContext& ctx,
    const int bodyStartCol,
    const int bodyErrorCol,
    const int funcColFallback,
    const std::string& errFull,
    const bool clearExisting) {
  std::string msg = unaryFunctionFailureMessage(stripErrorLocationSuffix(errFull));
  if (msg.empty()) {
    msg = STR_FAILED_TO_PARSE_USER_FUNCTION_BODY;
  }
  int col = unaryBodyErrorColumn(bodyStartCol, bodyErrorCol, msg, ctx.sourceExpr);
  if (col <= 0 && funcColFallback > 0) {
    col = funcColFallback;
  }
  if (col <= 0) {
    // Remap path: keep the existing error text. Compile-time lambda path: still report bare msg.
    if (!clearExisting) {
      ctx.fail(msg);
    }
    return;
  }
  if (clearExisting) {
    ctx.clearParseErrorForRemap();
  }
  ctx.failAtColumn(msg, col);
}

void remapParseErrorToUnaryFuncColumn(EvalContext& ctx, const EvalValue& keyArg) {
  const int bodyErr = ctx.unaryLambdaEvalBodyErrorCol;
  ctx.unaryLambdaEvalBodyErrorCol = 0;
  applyUnaryBodyRemapFailure(
      ctx,
      keyArg.unaryFuncBodyErrorCol,
      bodyErr,
      keyArg.unaryFuncErrorCol,
      ctx.errorText,
      true);
}

void EvalContext::fail(ParseErrorId id) {
  if (id == ParseErrorId::MaxEvaluationDepthReached) {
    failMaxEvaluationDepth();
    return;
  }
  static const char* const texts[static_cast<std::size_t>(ParseErrorId::Count)] = {
      STR_UNEXPECTED_COMMA,
      STR_INDEXING_REQUIRES_AN_ARRAY_VALUE,
      STR_MISSING_INDEX,
      STR_ARRAY_INDEX_MUST_BE_A_SCALAR,
      STR_ARRAY_INDEX_MUST_BE_AN_INTEGER,
      STR_ARRAY_INDEX_IS_OUT_OF_RANGE,
      STR_MISSING_CLOSING_BRACKET,
      STR_MISSING_CLOSING_PARENTHESIS,
      STR_MISMATCHED_CLOSING_PARENTHESIS,
      STR_MISMATCHED_CLOSING_BRACKET,
      STR_MISMATCHED_CLOSING_BRACE,
      STR_BITWISE_OPERANDS_MUST_BE_INTEGER_VALUES,
      STR_MODULO_OPERANDS_MUST_BE_INTEGER_VALUES,
      STR_INCOMPATIBLE_OPERANDS,
      STR_INVALID_HEX_LITERAL,
      STR_INVALID_BINARY_LITERAL,
      STR_INVALID_OCTAL_LITERAL,
      STR_INTERNAL_UNARY_OP,
      STR_INTERNAL_BINARY_OP,
      STR_INTERNAL_EVAL_ERROR,
      STR_NUMERIC_ERROR_IN_POWER_OPERATION,
      STR_NUMERIC_ERROR_IN_EXPRESSION,
      STR_USER_FUNCTION_CALL_STACK_OVERFLOW,
      STR_MAX_EVALUATION_DEPTH_REACHED,
      STR_INVALID_NUMERIC_LITERAL,
      STR_PERCENTAGE_REQUIRES_SCALAR_VALUE,
      STR_INTERNAL_ERROR_IN_AGGREGATE_BUILTIN,
      STR_INTERNAL_ERROR_IN_SCALAR_BINARY_BUILTIN,
      STR_INTERNAL_ERROR_IN_UNARY_MATH_BUILTIN,
      STR_UNEXPECTED_TOKEN_AFTER_EXPRESSION,
      STR_SCALAR_ONLY_EXPRESSION_ENCOUNTERED_NON,
      STR_PARSE_FAILED,
      STR_UNEXPECTED_TOKEN,
      STR_UNEXPECTED_INPUT,
      STR_CANNOT_ASSIGN_TO_AN_ARRAY_SLICE,
      STR_UNEXPECTED_COLON,
  };
  fail(texts[static_cast<std::size_t>(id)]);
}

void EvalContext::failCall(CallErrorId id, const std::string& fnName, std::size_t n, std::size_t given) {
  switch (id) {
    case CallErrorId::Numeric:
      fail(STR_NUMERIC_ERROR_IN + fnName + STR_PAR);
      return;
    case CallErrorId::AtLeastN:
      fail(fnName + STR_PAR_EXPECTS_AT_LEAST + std::to_string(n) + (n == 1 ? STR_ARGUMENT : STR_ARGUMENTS));
      return;
    case CallErrorId::ExactCount:
      fail(fnName + STR_PAR_EXPECTS + std::to_string(n) + STR_ARGUMENT_PAR_S_COMMA + std::to_string(given) +
           STR_GIVEN);
      return;
    case CallErrorId::ScalarValues:
      fail(fnName + STR_PAR_EXPECTS_SCALAR_VALUES);
      return;
    case CallErrorId::IntegerValues:
      fail(fnName + STR_PAR_EXPECTS_INTEGER_VALUES);
      return;
    case CallErrorId::ScalarMinMax:
      fail(fnName + STR_PAR_EXPECTS_SCALAR_MIN_SLASH);
      return;
    case CallErrorId::NonNegativeInteger:
      fail(fnName + STR_PAR_EXPECTS_A_NON_DASH);
      return;
    case CallErrorId::PositiveInteger:
      fail(fnName + STR_PAR_EXPECTS_A_POSITIVE_INTEGER);
      return;
    case CallErrorId::RangeStepZero:
      fail(fnName + STR_PAR_STEP_MUST_NOT_BE_ZERO);
      return;
    case CallErrorId::TooManyValues:
      fail(fnName + STR_PAR_PRODUCES_TOO_MANY_VALUES);
      return;
  }
}

void EvalContext::failHint(const std::string& hintText) {
  fail(STR_HINT_PREFIX + hintText);
}

void EvalContext::failPrefixedLiteral(char prefixChar) {
  switch (prefixChar) {
    case 'x':
    case 'X':
      fail(ParseErrorId::InvalidHexLiteral);
      return;
    case 'b':
    case 'B':
      fail(ParseErrorId::InvalidBinaryLiteral);
      return;
    case 'o':
    case 'O':
      fail(ParseErrorId::InvalidOctalLiteral);
      return;
    default:
      fail(ParseErrorId::InvalidNumericLiteral);
      return;
  }
}

void EvalContext::failRecursiveUserFunction(const std::string& fnName) {
  fail(STR_RECURSIVE_USER_FUNCTION_CALL_COLON + fnName);
}

void EvalContext::failMaxEvaluationDepth() {
  failMaxEvaluationDepth(std::string());
}

void EvalContext::failMaxEvaluationDepth(const std::string& detail) {
  const int lim = maxEvalDepthOverride > 0 ? maxEvalDepthOverride : kMaxEvalDepth;
  std::string msg = std::string(STR_MAX_EVALUATION_DEPTH_REACHED) + " (" + std::to_string(lim) + ")";
  if (!detail.empty()) {
    msg += ": ";
    msg += detail;
  }
  fail(msg);
}

void EvalContext::failMaxEvaluationDepthAtParsePosition() {
  // ``fail()`` appends ``at col`` when ``p`` lies in ``sourceExpr``.
  failMaxEvaluationDepth();
}

void EvalContext::failOsEvalRecursion() {
  fail(std::string(STR_MAX_EVALUATION_DEPTH_REACHED) + " (" +
       std::to_string(kMaxOsEvalRecursion) + ")");
}

void EvalContext::failMissingClosingParenLike() {
  const unsigned char c = static_cast<unsigned char>(*p);
  if (*p == ':') {
    // ``(uu:vv)`` is a grouped expression, not a slice ``a[uu:vv]`` and not a time literal.
    fail(ParseErrorId::UnexpectedColon);
  } else if (localIsIdentStart(*p) || std::isdigit(c) || *p == '.') {
    fail(ParseErrorId::UnexpectedToken);
  } else {
    fail(ParseErrorId::MissingClosingParenthesis);
  }
}

void EvalContext::failMissingClosingBracketAfterIndex() {
  if (*p == ')') {
    fail(ParseErrorId::MismatchedClosingParenthesis);
  } else if (*p == '}') {
    fail(ParseErrorId::MismatchedClosingBrace);
  } else {
    fail(ParseErrorId::MissingClosingBracket);
  }
}

void EvalContext::failLeftoverAfterExpression(ParseErrorId fallback) {
  if (*p == ']') {
    fail(ParseErrorId::MismatchedClosingBracket);
  } else if (*p == ')') {
    fail(ParseErrorId::UnexpectedTokenAfterExpression);
  } else if (*p == ':') {
    fail(ParseErrorId::UnexpectedColon);
  } else {
    fail(fallback);
  }
}

}  // namespace smartmath_internal

#if SMARTMATH_TIME_VALUES
void MathParser::installTimeUnitVariables() {
  setVariable(STR_MILLISECOND, makeScalarTimeMs(1));
  setVariable(STR_SECOND, makeScalarTimeMs(1000));
  setVariable(STR_MINUTE, makeScalarTimeMs(60000));
  setVariable(STR_HOUR, makeScalarTimeMs(3600000));
  setVariable(STR_DAY, makeScalarTimeMs(86400000));
}

void MathParser::eraseTimeUnitVariables() {
  removeVariableByName(STR_MILLISECOND);
  removeVariableByName(STR_SECOND);
  removeVariableByName(STR_MINUTE);
  removeVariableByName(STR_HOUR);
  removeVariableByName(STR_DAY);
}
#endif

MathParser::MathParser() {
  assert(functionNames().size() == static_cast<std::size_t>(BuiltinFunctionId::Count));
  assert(operatorNames().size() == static_cast<std::size_t>(OperatorNameId::Count));
  addConst(STR_PI, kPi);
  addConst(STR_E, std::exp(static_cast<SmFloat>(1)));
  addConst(STR_INF, std::numeric_limits<SmFloat>::infinity());
  addConst(STR_NAN, std::numeric_limits<SmFloat>::quiet_NaN());
#if SMARTMATH_TIME_VALUES
  installTimeUnitVariables();
#endif
  setVariable(STR_ANS, makeScalarInt(0));
}

bool MathParser::isReservedConstantIdent(const std::string& ident) const {
  return reservedConstantIdent(ident, getSupportComplexNumbers(), getSupportTimeValues());
}

std::string MathParser::getReservedIdentifierError(const std::string& ident) const {
  if (isReservedFunctionName(ident)) {
    return std::string(STR_RESERVED_FUNCTION_NAME_COLON) + ident;
  }
  if (isReservedConstantIdent(ident)) {
    return std::string(STR_RESERVED_CONSTANT_NAME_COLON) + ident;
  }
  return "";
}

bool MathParser::isBareFunctionNameAtExpressionTail(EvalContext& ctx) const {
  if (!ctx.p) {
    return false;
  }
  skipSpaces(ctx.p);
  return *ctx.p == '\0';
}

bool MathParser::trySetBareFunctionImmediateCloserError(
    EvalContext& ctx,
    const char* identStart) const {
  if (!ctx.p || !identStart || !ctx.start || identStart != ctx.start) {
    return false;
  }
  switch (*ctx.p) {
    case ')':
      ctx.fail(ParseErrorId::MismatchedClosingParenthesis);
      return true;
    case ']':
      ctx.fail(ParseErrorId::MismatchedClosingBracket);
      return true;
    case '}':
      ctx.fail(ParseErrorId::MismatchedClosingBrace);
      return true;
    default:
      return false;
  }
}

bool MathParser::identIsBareFunctionOrUdfName(const std::string& ident, const EvalContext& ctx) const {
  BuiltinFunctionId bid = BuiltinFunctionId::Count;
  if (tryGetBuiltinFunctionId(ident, bid)) {
    return true;
  }
  if (ctx.compilingAssignedVariableNames
      && ctx.compilingAssignedVariableNames->find(ident) != ctx.compilingAssignedVariableNames->end()) {
    return false;
  }
  if (findUserFunction(ident)) {
    return true;
  }
  if (ctx.compilingUserFunctionParams) {
    return ctx.compilingUserFunctionParams->find(ident) != ctx.compilingUserFunctionParams->end();
  }
  return false;
}

bool MathParser::trimmedStmtIsBareFunctionOrUdfName(const std::string& stmt) const {
  return trimmedStmtIsBareFunctionOrUdfName(stmt.data(), stmt.data() + stmt.size());
}

bool MathParser::trimmedStmtIsBareFunctionOrUdfName(const char* begin, const char* end) const {
  while (begin < end && isParserSpaceByte(*begin)) {
    ++begin;
  }
  while (end > begin && isParserSpaceByte(end[-1])) {
    --end;
  }
  if (begin >= end || !localIsIdentStart(*begin)) {
    return false;
  }
  const char* identEnd = begin + 1;
  while (identEnd < end && localIsIdentChar(*identEnd)) {
    ++identEnd;
  }
  if (identEnd != end) {
    return false;
  }
  std::string ident;
  assignLowerIdentFromRange(ident, begin, identEnd);
  EvalContext ctx;
  return identIsBareFunctionOrUdfName(ident, ctx);
}

bool MathParser::stripTrailingSemicolonsForTopLevelInput(std::string& s) const {
  bool strippedAny = false;
  for (;;) {
    while (!s.empty() && isParserSpaceByte(s.back())) {
      s.pop_back();
    }
    if (!s.empty() && s.back() == ';') {
      const std::string beforeSemi = trim(std::string(s.data(), s.size() - 1));
      if (trimmedStmtIsBareFunctionOrUdfName(beforeSemi)) {
        return strippedAny;
      }
      // Keep trailing ';' on multi-statement input so the last segment stays semicolon-terminated.
      if (beforeSemi.find(';') != std::string::npos) {
        return strippedAny;
      }
      s.pop_back();
      strippedAny = true;  // Path C: stripped trailing ';' hides semicolon from the parse buffer.
      continue;
    }
    break;
  }
  return strippedAny;
}

bool MathParser::tryHandleBareFunctionNameCommonTail(
    EvalContext& ctx,
    const std::string& ident,
    const char* identStartForCloser) const {
  // evaluate() has no parse cursor. Indexing a function name reaches this path
  // after the variable lookup fails; do not dereference a null ctx.p.
  if (!ctx.p) {
    ctx.fail(buildUnknownVariableErrorText(ident));
    return true;
  }
  skipSpaces(ctx.p);
  if (*ctx.p == ';') {
    ctx.fail(ParseErrorId::UnexpectedToken);
    return true;
  }
  if (!isBareFunctionNameAtExpressionTail(ctx)) {
    if (identStartForCloser != nullptr
        && trySetBareFunctionImmediateCloserError(ctx, identStartForCloser)) {
      return true;
    }
    ctx.fail(buildUnknownVariableErrorText(ident));
    return true;
  }
  return false;
}

bool MathParser::trySetMissingFunctionCallError(
    EvalContext& ctx,
    const std::string& ident,
    const char* identStartForCloser) const {
  BuiltinFunctionId bid = BuiltinFunctionId::Count;
  if (!tryGetBuiltinFunctionId(ident, bid)) {
    return false;
  }
  if (tryHandleBareFunctionNameCommonTail(ctx, ident, identStartForCloser)) {
    return true;
  }
  if (ctx.suppressBareFunctionTailHint) {
    ctx.fail(buildUnknownVariableErrorText(ident));
    return true;
  }
  std::string hint = getBuiltinFunctionMissingCallHint(bid);
  if (!hint.empty()) ctx.failHint(hint);
  else ctx.failHint(ident + STR_PAR_DOTDOTDOT);
  return true;
}

bool MathParser::trySetIncompleteOpenedFunctionCallHint(
    EvalContext& ctx,
    const std::string& ident) const {
  if (ctx.suppressBareFunctionTailHint) {
    return false;
  }
  if (!isBareFunctionNameAtExpressionTail(ctx)) {
    return false;
  }
  if (identMayBeBareBuiltinName(ident) && trySetMissingFunctionCallError(ctx, ident)) {
    return true;
  }
  if ((!userFunctionIndex_.empty() || ctx.compilingUserFunctionParams != nullptr)
      && trySetBareUserFunctionNameError(ctx, ident, nullptr)) {
    return true;
  }
  return false;
}

std::string formatUserFunctionSignature(const smartmath_internal::UserFunction& uf) {
  std::string sig = uf.name + "(";
  for (std::size_t i = 0; i < uf.params.size(); ++i) {
    if (i > 0) {
      sig += STR_COMMA;
    }
    sig += uf.params[i];
  }
  sig += ")";
  return sig;
}

bool MathParser::trySetBareUserFunctionNameError(
    EvalContext& ctx,
    const std::string& ident,
    const char* identStart) const {
  if (ctx.compilingAssignedVariableNames
      && ctx.compilingAssignedVariableNames->find(ident) != ctx.compilingAssignedVariableNames->end()) {
    return false;
  }
  const UserFunction* uf = findUserFunction(ident);
  const std::vector<std::string>* compilingParams = nullptr;
  if (ctx.compilingUserFunctionParams) {
    const auto it = ctx.compilingUserFunctionParams->find(ident);
    if (it != ctx.compilingUserFunctionParams->end()) {
      compilingParams = &it->second;
    }
  }
  if (!uf && !compilingParams) {
    return false;
  }
  if (tryHandleBareFunctionNameCommonTail(ctx, ident, identStart)) {
    return true;
  }
  if (ctx.suppressBareFunctionTailHint
      || (ctx.validatingUserFunctionName != nullptr && ident == ctx.validatingUserFunctionName)
      || (ctx.userFunctionCallStack != nullptr && !ctx.userFunctionCallStack->empty()
          && ctx.userFunctionCallStack->back() == ident)) {
    ctx.fail(buildUnknownVariableErrorText(ident));
    return true;
  }
  // Prefer the in-program definition: a previous evaluation may still hold the old signature.
  if (compilingParams) {
    UserFunction stub;
    stub.name = ident;
    stub.params = *compilingParams;
    ctx.fail(std::string(STR_USER_DEFINED_FUNCTION_COLON) + formatUserFunctionSignature(stub));
  } else {
    ctx.fail(std::string(STR_USER_DEFINED_FUNCTION_COLON) + formatUserFunctionSignature(*uf));
  }
  return true;
}

bool MathParser::finishSubEvalFromCompiledProgram(EvalContext& parent, EvalContext& sub) const {
  if (sub.referencedUnresolvedName || !sub.unknownVarsText.empty() || !sub.unknownFuncsText.empty()) {
    parent.referencedUnresolvedName = true;
  }
  if (!sub.unknownVarsText.empty()) {
    // No body-local cursor on AST eval; unknown-var remap uses root Instr from body start col.
    if (parent.unaryLambdaEvalBodyErrorCol <= 0) {
      parent.unaryLambdaEvalBodyErrorCol = 1;
    }
    parent.fail(buildUnknownVariableErrorText(sub.unknownVarsText));
    return false;
  }
  if (sub.parseError) {
    parent.fail(sub.errorText);
    return false;
  }
  mergeUnknownNameList(parent.unknownVarsText, sub.unknownVarsText);
  mergeUnknownNameList(parent.unknownFuncsText, sub.unknownFuncsText);
  return true;
}

bool finishCallableBodyParse(EvalContext& ctx, std::unique_ptr<Expr>& parsed) {
  if (ctx.parseError || !parsed) {
    if (ctx.errorText.empty()) {
      ctx.fail(STR_FAILED_TO_PARSE_USER_FUNCTION_BODY);
    }
    return false;
  }
  skipSpaces(ctx.p);
  if (*ctx.p != '\0') {
    if (*ctx.p == ':') {
      ctx.fail(ParseErrorId::UnexpectedColon);
    } else {
      ctx.fail(ParseErrorId::UnexpectedInput);
    }
    return false;
  }
  return true;
}

bool MathParser::tryCompileExprToProgram(
    const std::string& expr,
    EvalContext& parentCtx,
    const std::vector<std::string>* boundBodyParamNames,
    std::vector<AstStatement>& outProgram) {
  EvalContext parseCtx;
  parseCtx.maxEvalDepthOverride = parentCtx.maxEvalDepthOverride;
  parseCtx.sourceExpr = expr;
  parseCtx.p = parseCtx.sourceExpr.c_str();
  parseCtx.isRootInputExpr = false;
  parseCtx.compilingUserFunctionParams = parentCtx.compilingUserFunctionParams;
  parseCtx.compilingAssignedVariableNames = parentCtx.compilingAssignedVariableNames;
  parseCtx.boundBodyParamNames = boundBodyParamNames;
  parseCtx.suppressBareFunctionTailHint = true;
  parseCtx.parseDepth = parentCtx.parseDepth;
  // Bodies are expressions, same as definition checking. ``name=expr`` stays a comparison.
  skipSpaces(parseCtx.p);
  parseCtx.start = parseCtx.p;
  auto ex = parseExpression(parseCtx);
  if (!finishCallableBodyParse(parseCtx, ex)) {
    parentCtx.unaryLambdaEvalBodyErrorCol = parseCtx.currentParseErrorColumn();
    parentCtx.fail(parseCtx.errorText.empty() ? STR_FAILED_TO_PARSE_USER_FUNCTION_BODY : parseCtx.errorText);
    return false;
  }
  outProgram.clear();
  AstStatement st;
  st.kind = AstStatement::Kind::Expr;
  st.expr = std::move(ex);
  outProgram.emplace_back(std::move(st));
  return true;
}

bool MathParser::handleUnknownIdentifier(EvalContext& ctx, const std::string& ident, std::string& unknownList) const {
  if (isLogicalBinaryOperatorKeyword(ident)) {
    ctx.fail(ParseErrorId::UnexpectedToken);
    return true;
  }
  if (!ident.empty()) {
    if (identMayBeBareBuiltinName(ident) && trySetMissingFunctionCallError(ctx, ident)) {
      return true;
    }
    if ((!userFunctionIndex_.empty() || ctx.compilingUserFunctionParams != nullptr)
        && trySetBareUserFunctionNameError(ctx, ident, nullptr)) {
      return true;
    }
  }
  appendUniqueName(unknownList, ident);
  ctx.referencedUnresolvedName = true;
  return false;
}

bool MathParser::tryResolveVariableValue(
    const Expr& e,
    const std::unordered_map<std::string, EvalValue>* scopedVars,
    EvalValue& out) const {
  if (scopedVars) {
    auto it = scopedVars->find(e.name);
    if (it != scopedVars->end()) {
      out = it->second;
      return true;
    }
  }
  if (e.boundVariable != nullptr) {
    out = *e.boundVariable;
    return true;
  }
  auto it = variables_.find(e.name);
  if (it != variables_.end()) {
    out = it->second;
    return true;
  }
  return false;
}

std::string MathParser::validateUserFunctionDefinitionNames(
    const std::string& fnName,
    const std::vector<std::string>& fnParams) const {
  if (isReservedBuiltinVariableNameForUserFunctionDefinition(fnName)) {
    return std::string(STR_RESERVED_BUILTIN_VARIABLE_NAME_COLON) + fnName;
  }
  const std::string reservedErr = getReservedIdentifierError(fnName);
  if (!reservedErr.empty()) {
    return reservedErr;
  }
  return validateParameterNames(fnParams, getSupportComplexNumbers(), getSupportTimeValues());
}

std::string MathParser::getUserFunctionDefinitionErrorText(
    const std::string& fnName,
    const std::vector<std::string>& fnParams,
    const std::string& fnExpr,
    const bool evaluateBody,
    std::shared_ptr<smartmath_internal::BoundProgram>* outProgram,
    const std::unordered_set<std::string>* compilingAssignedVariableNames,
    const std::unordered_map<std::string, std::vector<std::string>>* compilingUserFunctionParams) {
  if (outProgram != nullptr) {
    outProgram->reset();
  }
  const std::string udfNameErr = validateUserFunctionDefinitionNames(fnName, fnParams);
  if (!udfNameErr.empty()) {
    return udfNameErr;
  }
  if (const char* emptyBodyErr = emptyCallableBodyErrorTextIfEmpty(fnExpr)) {
    return emptyBodyErr;
  }
  if (udfBodyCallsDefinedFunction(fnExpr, fnName)) {
    return STR_RECURSIVE_USER_FUNCTION_CALL_COLON + fnName;
  }
  EvalContext bodyCtx;
  seedEvalDepthOverride(bodyCtx, maxEvalDepthOverride_);
  std::unordered_map<std::string, std::vector<std::string>> validatingUserFunctionParams;
  if (compilingUserFunctionParams != nullptr) {
    validatingUserFunctionParams = *compilingUserFunctionParams;
  }
  validatingUserFunctionParams[fnName] = fnParams;
  bodyCtx.compilingUserFunctionParams = &validatingUserFunctionParams;
  bodyCtx.compilingAssignedVariableNames = compilingAssignedVariableNames;
  bodyCtx.validatingUserFunctionName = fnName.c_str();
  bodyCtx.boundBodyParamNames = &fnParams;
  std::unique_ptr<Expr> ex;
  if (!tryParseSyntaxCheckedExpression(bodyCtx, fnExpr, evaluateBody, ex)) {
    if (!bodyCtx.errorText.empty()) {
      return bodyCtx.errorText;
    }
    return STR_FAILED_TO_PARSE_USER_FUNCTION_BODY;
  }
  if (outProgram != nullptr && ex) {
    *outProgram = makeBoundProgramFromExpr(std::move(ex));
  }
  // Unknown names stay non-fatal, matching Basic: a later statement may define them.
  return "";
}

bool MathParser::tryParseSyntaxCheckedExpression(
    EvalContext& bodyCtx,
    const std::string& source,
    const bool checkCallShapes,
    std::unique_ptr<Expr>& out) {
  bodyCtx.sourceExpr = source;
  bodyCtx.p = bodyCtx.sourceExpr.c_str();
  bodyCtx.isRootInputExpr = false;
  skipSpaces(bodyCtx.p);
  bodyCtx.start = bodyCtx.p;
  out = parseExpression(bodyCtx);
  if (!finishCallableBodyParse(bodyCtx, out)) {
    return false;
  }
  if (!checkCallShapes) {
    return true;
  }
  bodyCtx.parseError = false;
  bodyCtx.errorText.clear();
  bodyCtx.unknownVarsText.clear();
  bodyCtx.unknownFuncsText.clear();
  if (!checkUnevaluatedCallShapes(bodyCtx, *out, nullptr)) {
    if (bodyCtx.errorText.empty()) {
      bodyCtx.fail(STR_FAILED_TO_PARSE_USER_FUNCTION_BODY);
    }
    return false;
  }
  return true;
}

bool MathParser::trySetUserFunctionDefinitionError(
    EvalContext& ctx,
    const std::string& fnName,
    const std::vector<std::string>& fnParams,
    const std::string& fnExpr) {
  // Match Basic: check body call shapes at compile, including earlier definitions
  // in the same program. Unused iif arms still defer ordinary call arity.
  const std::string err = getUserFunctionDefinitionErrorText(
      fnName, fnParams, fnExpr, true, nullptr, ctx.compilingAssignedVariableNames,
      ctx.compilingUserFunctionParams);
  if (err.empty()) {
    return false;
  }
  ctx.fail(err.c_str());
  return true;
}

std::string MathParser::validateAssignmentTargetName(const std::string& ident) const {
  return getReservedIdentifierError(ident);
}

bool MathParser::trySetUnknownNameError(const EvalContext& ctx) {
  lastError_ = buildUnknownNameErrorText(ctx.unknownVarsText, ctx.unknownFuncsText);
  return !lastError_.empty();
}

bool MathParser::tryAppendParsedExpressionStatement(
    EvalContext& ctx,
    std::vector<AstStatement>& out) {
  auto ex = parseExpression(ctx);
  if (ctx.parseError || !ex) {
    return false;
  }
  AstStatement st;
  st.kind = AstStatement::Kind::Expr;
  st.expr = std::move(ex);
  out.emplace_back(std::move(st));
  return true;
}

bool MathParser::tryAppendFunctionDefinitionStatement(EvalContext& ctx, std::vector<AstStatement>& out) {
  std::string fnName;
  std::vector<std::string> fnParams;
  std::string fnExpr;
  if (!parseFunctionDefinition(ctx, fnName, fnParams, fnExpr)) {
    return false;
  }
  if (trySetUserFunctionDefinitionError(ctx, fnName, fnParams, fnExpr)) {
    return false;
  }
  AstStatement st;
  st.kind = AstStatement::Kind::FunDef;
  st.fun = UserFunction{fnName, fnParams, fnExpr};
  out.emplace_back(std::move(st));
  return true;
}

#if SMARTMATH_LAMBDA_FUNCTIONS
bool tryParseLambdaRhsAfterEquals(
    smartmath_internal::EvalContext& ctx,
    std::vector<std::string>& outParams,
    std::string& outExpr);
#endif

bool MathParser::tryAppendAssignOrExpressionStatement(EvalContext& ctx, std::vector<AstStatement>& out) {
  const char* assignSave = ctx.p;
  if (peekIdentFollowedByAssignEquals(assignSave)) {
    std::string ident = consumeLowerIdentToken(ctx.p);
    skipSpaces(ctx.p);
    if (*ctx.p == '=' && ctx.p[1] != '=') {
      const std::string assignNameErr = validateAssignmentTargetName(ident);
      if (!assignNameErr.empty()) {
        ctx.fail(assignNameErr);
        return false;
      }
      ++ctx.p;
      const char* afterEq = ctx.p;
#if SMARTMATH_LAMBDA_FUNCTIONS
      if (getSupportLambdaFunctions()) {
        std::vector<std::string> lamParams;
        std::string lamBody;
        if (peekRhsIsLambdaOrFail(ctx, afterEq)) {
          if (tryParseLambdaRhsAfterEquals(ctx, lamParams, lamBody)) {
            if (trySetUserFunctionDefinitionError(ctx, ident, lamParams, lamBody)) {
              return false;
            }
            AstStatement st;
            st.kind = AstStatement::Kind::FunDef;
            st.fun = UserFunction{ident, lamParams, lamBody};
            out.emplace_back(std::move(st));
            return true;
          }
        } else if (ctx.parseError) {
          return false;
        }
      } else {
        if (peekRhsIsLambdaOrFail(ctx, afterEq)) {
          ctx.fail(ParseErrorId::UnexpectedToken);
          return false;
        }
        if (ctx.parseError) {
          return false;
        }
      }
#endif
      ctx.p = afterEq;
      auto ex = parseExpression(ctx);
      if (ctx.parseError || !ex) {
        return false;
      }
      AstStatement st;
      st.kind = AstStatement::Kind::Assign;
      st.assignName = std::move(ident);
      st.expr = std::move(ex);
      out.emplace_back(std::move(st));
      return true;
    }
    ctx.p = assignSave;
  }
  if (peekIdentFollowedByIndexThenAssignEquals(assignSave)) {
    ctx.p = assignSave;
    std::string ident = consumeLowerIdentToken(ctx.p);
    const std::string assignNameErr = validateAssignmentTargetName(ident);
    if (!assignNameErr.empty()) {
      ctx.fail(assignNameErr);
      return false;
    }
    skipSpaces(ctx.p);
    auto bracket = parseOneBracket(ctx, nullptr);
    if (ctx.parseError || !bracket) {
      return false;
    }
    skipSpaces(ctx.p);
    if (*ctx.p != '=' || ctx.p[1] == '=') {
      ctx.fail(ParseErrorId::UnexpectedToken);
      return false;
    }
    ++ctx.p;
    auto ex = parseExpression(ctx);
    if (ctx.parseError || !ex) {
      return false;
    }
    AstStatement st;
    st.kind = AstStatement::Kind::IndexAssign;
    st.assignName = std::move(ident);
    st.indexExpr = std::move(bracket);
    st.expr = std::move(ex);
    out.emplace_back(std::move(st));
    return true;
  }
  return tryAppendParsedExpressionStatement(ctx, out);
}

bool MathParser::consumeProgramStatementSeparator(EvalContext& ctx) {
  skipSpaces(ctx.p);
  if (*ctx.p == ';') {
    ++ctx.p;
    return true;
  }
  if (*ctx.p == '\0') {
    return false;
  }
  ctx.failLeftoverAfterExpression(ParseErrorId::UnexpectedTokenAfterExpression);
  return false;
}

bool hasExprParseFailure(
    const smartmath_internal::EvalContext& ctx,
    const std::unique_ptr<smartmath_internal::Expr>& node) {
  return ctx.parseError || !node;
}

#if SMARTMATH_TIME_VALUES
namespace smartmath_internal {

bool rejectBinaryBuiltinTimeOperands(
    EvalContext& ctx,
    const EvalValue& left,
    const EvalValue& right,
    bool supportTime) {
  if (evalValueInvolvesTime(left, supportTime) || evalValueInvolvesTime(right, supportTime)) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return true;
  }
  return false;
}

}  // namespace smartmath_internal
#endif

namespace {

bool rejectSmIntBinaryOperands(
    smartmath_internal::EvalContext& ctx,
    bool supportTime,
    bool supportComplex,
    const smartmath_internal::EvalValue& left,
    const smartmath_internal::EvalValue& right,
    const bool isModulo) {
#if SMARTMATH_TIME_VALUES
  if (smartmath_internal::evalValueInvolvesTime(left, supportTime) ||
      smartmath_internal::evalValueInvolvesTime(right, supportTime)) {
    if (isModulo) {
      ctx.fail(smartmath_internal::ParseErrorId::ModuloIntegerOperands);
    } else {
      ctx.fail(smartmath_internal::ParseErrorId::IncompatibleOperands);
    }
    return true;
  }
#else
  (void)supportTime;
#endif
#if SMARTMATH_COMPLEX_NUMBERS
  if (supportComplex &&
      (evalValueHasNonzeroImaginary(left) || evalValueHasNonzeroImaginary(right))) {
    ctx.fail(smartmath_internal::ParseErrorId::IncompatibleOperands);
    return true;
  }
#else
  (void)supportComplex;
#endif
  return false;
}

}  // namespace

namespace smartmath_internal {

bool scalarValueIsTime(const EvalValue::ScalarValue& s, bool supportTime) {
#if SMARTMATH_TIME_VALUES
  return supportTime && s.scalarKind == ScalarKind::Time;
#else
  (void)s;
  (void)supportTime;
  return false;
#endif
}

bool evalValueInvolvesTime(const EvalValue& v, bool supportTime) {
#if SMARTMATH_TIME_VALUES
  if (!supportTime) {
    return false;
  }
  if (v.kind != ValueKind::Scalar) {
    for (const auto& item : v.arr) {
      if (scalarValueIsTime(item, supportTime)) {
        return true;
      }
    }
    return false;
  }
  return scalarValueIsTime(v.scalarValue, supportTime);
#else
  (void)v;
  (void)supportTime;
  return false;
#endif
}

#if SMARTMATH_TIME_VALUES
int scalarMsForCompare(const EvalValue::ScalarValue& sv, SmInt& outMs, bool supportTime) {
  if (scalarValueIsTime(sv, supportTime)) {
    outMs = timeTotalMsFromScalarValue(sv);
    return 0;
  }
  if (std::isnan(sv.scalar)) {
    return 2;
  }
  // inf saturates. A finite magnitude whose millisecond product overflows does not.
  if (std::isinf(sv.scalar)) {
    outMs = (sv.scalar > 0.0) ? smartmath::kIntMax : smartmath::kIntMin;
    return 0;
  }
  const SmFloat ms = sv.scalar * 1000.0;
  if (tryRoundHalfUpFloatToSmInt(ms, outMs)) {
    return 0;
  }
  if (ms < 0.0) {
    return -1;
  }
  return 1;
}
#endif

bool rejectBuiltinArgsWithComplexImaginary(
    EvalContext& ctx,
    bool supportComplex,
    const std::vector<EvalValue>& args) {
  if (!supportComplex) {
    return false;
  }
#if SMARTMATH_COMPLEX_NUMBERS
  for (const auto& v : args) {
    if (evalValueHasNonzeroImaginary(v)) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return true;
    }
  }
#else
  (void)ctx;
  (void)args;
#endif
  return false;
}

}  // namespace smartmath_internal

#if SMARTMATH_TIME_VALUES
namespace smartmath_internal {

bool rejectNumericBinaryPowWithTime(
    EvalContext& ctx,
    const EvalValue& left,
    const EvalValue& right,
    const char op,
    bool supportTime) {
  if (op == '^' && supportTime &&
      (evalValueInvolvesTime(left, supportTime) || evalValueInvolvesTime(right, supportTime))) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return true;
  }
  return false;
}

}  // namespace smartmath_internal
#endif

// File-local builtin helpers demoted from MathParser (cpp-class-design cluster 5).
using smartmath_internal::AggregateFoldMode;
using smartmath_internal::BuiltinFunctionId;
using smartmath_internal::CallErrorId;
using smartmath_internal::EvalContext;
using smartmath_internal::EvalValue;
using smartmath_internal::ExactCartesianComponent;
using smartmath_internal::ParseErrorId;
using smartmath_internal::ValueKind;

EvalValue builtinUnaryMath(
    EvalContext& ctx,
    const std::string& fnName,
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args,
    bool supportComplex,
    bool supportTime);

EvalValue builtinMapBinaryTwoArg(
    EvalContext& ctx,
    const std::string& fnName,
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args,
    const bool rejectComplexOperands,
    const bool numericErrorOnMapFailure,
    const bool supportComplex,
    const bool supportTime) {
#if SMARTMATH_TIME_VALUES
  if (rejectBinaryBuiltinTimeOperands(ctx, args[0], args[1], supportTime)) {
    return makeScalar(0);
  }
#else
  (void)supportTime;
#endif
#if SMARTMATH_COMPLEX_NUMBERS
  if (rejectComplexOperands && rejectBuiltinArgsWithComplexImaginary(ctx, supportComplex, args)) {
    return makeScalar(0);
  }
#else
  (void)supportComplex;
#endif
  bool ok = false;
  EvalValue out = mapBinaryBuiltinMathFunction(args[0], args[1], id, ok, supportComplex);
  if (!ok) {
    if (!ctx.parseError) {
      setBinaryBuiltinBroadcastFailure(ctx, fnName, args[0], args[1], numericErrorOnMapFailure ? 2 : 3);
    }
    return makeScalar(0);
  }
  return out;
}

bool acceptProducedItemCount(EvalContext& ctx, const std::string& fnName, SmUInt count) {
  if (count > static_cast<SmUInt>(BUILTIN_MAX_PRODUCED_ITEMS)) {
    ctx.failCall(CallErrorId::TooManyValues, fnName);
    return false;
  }
  return true;
}

bool tryConsumeCommaArgSeparator(smartmath_internal::EvalContext& ctx, bool& hasComma) {
  hasComma = false;
  if (*ctx.p != ',') {
    return true;
  }
  hasComma = true;
  ++ctx.p;
  skipSpaces(ctx.p);
  if (*ctx.p == ')' || *ctx.p == ',') {
    ctx.fail(ParseErrorId::UnexpectedComma);
    return false;
  }
  return true;
}

bool MathParser::parseParenthesizedExprList(
    EvalContext& ctx,
    std::vector<std::unique_ptr<Expr>>& outValues) {
  skipSpaces(ctx.p);
  if (*ctx.p == ')') {
    return true;
  }
  while (true) {
    outValues.emplace_back(parseExpression(ctx));
    if (ctx.parseError) {
      return false;
    }
    skipSpaces(ctx.p);
    bool hasComma = false;
    if (!tryConsumeCommaArgSeparator(ctx, hasComma)) {
      return false;
    }
    if (!hasComma) {
      return true;
    }
  }
}

namespace smartmath_internal {

EvalValue applyUnarySqrtEval(bool supportComplex, const EvalValue::ScalarValue& s) {
#if SMARTMATH_COMPLEX_NUMBERS
  if (supportComplex) {
    if (scalarHasNonzeroImaginaryPart(s)) {
      return applySqrtComplexPrincipalUnary(s);
    }
    const SmFloat x = s.scalar;
    if (std::isfinite(x) && x < 0.0) {
      EvalValue absV = applyAbsScalarValue(s);
      EvalValue magV;
      applySqrtScalarValue(absV.scalarValue, magV);
      EvalValue out{};
      setPureImaginaryFromMagnitudeScalar(out, magV.scalarValue);
      return out;
    }
  }
#else
  (void)supportComplex;
#endif
  EvalValue sqrtOut;
  applySqrtScalarValue(s, sqrtOut);
  return sqrtOut;
}

}  // namespace smartmath_internal

std::string MathParser::getError() const {
  return lastError_;
}

std::string MathParser::getResult() const {
  if (!lastError_.empty() || !hasResult_) {
    return "";
  }
  return valueToString(lastResult_, getSupportComplexNumbers());
}

std::string MathParser::getResultWithBase(RenderBase base) const {
  if (!lastError_.empty() || !hasResult_) {
    return "";
  }
  return valueToString(lastResult_, base, getSupportComplexNumbers());
}

std::string MathParser::getResultAsHex() const {
  return getResultWithBase(RenderBase::Hex);
}

std::string MathParser::getResultAsDec() const {
  return getResultWithBase(RenderBase::Dec);
}

std::string MathParser::getResultAsOct() const {
  return getResultWithBase(RenderBase::Oct);
}

std::string MathParser::getResultAsBin() const {
  return getResultWithBase(RenderBase::Bin);
}

MathParser::RawResult MathParser::getRawResult() const {
  if (!lastError_.empty() || !hasResult_) {
    return RawResult{};
  }
  return toRawResult(lastResult_);
}

void MathParser::setSupportComplexNumbers(bool enabled) {
#if SMARTMATH_COMPLEX_NUMBERS
  if (supportComplexNumbers_ == enabled) {
    return;
  }
  supportComplexNumbers_ = enabled;
  if (enabled) {
    setVariable(STR_I, makeImaginaryUnit());
  } else {
    removeVariableByName(STR_I);
  }
#else
  (void)enabled;
  return;
#endif
}

bool MathParser::getSupportComplexNumbers() const {
#if SMARTMATH_COMPLEX_NUMBERS
  return supportComplexNumbers_;
#else
  return false;
#endif
}

void MathParser::setSupportTimeValues(bool enabled) {
#if SMARTMATH_TIME_VALUES
  if (supportTimeValues_ == enabled) {
    return;
  }
  supportTimeValues_ = enabled;
  if (enabled) {
    installTimeUnitVariables();
  } else {
    eraseTimeUnitVariables();
  }
#else
  (void)enabled;
#endif
}

bool MathParser::getSupportTimeValues() const {
#if SMARTMATH_TIME_VALUES
  return supportTimeValues_;
#else
  return false;
#endif
}

void MathParser::setSupportLambdaFunctions(bool enabled) {
#if SMARTMATH_LAMBDA_FUNCTIONS
  supportLambdaFunctions_ = enabled;
#else
  (void)enabled;
#endif
}

void MathParser::setMaxEvalDepthOverride(int depth) {
  maxEvalDepthOverride_ = depth > 0 ? depth : 0;
}

int MathParser::getMaxEvalDepthOverride() const {
  return maxEvalDepthOverride_;
}

bool MathParser::getSupportLambdaFunctions() const {
#if SMARTMATH_LAMBDA_FUNCTIONS
  return supportLambdaFunctions_;
#else
  return false;
#endif
}

void MathParser::addConst(const std::string& constName, SmInt intValue) {
  EvalValue v = makeScalarInt(intValue);
  setVariable(toLower(constName), v);
}

void MathParser::addConst(const std::string& constName, SmFloat dblValue) {
  EvalValue v = makeScalar(dblValue);
  setVariable(toLower(constName), v);
}

namespace smartmath_internal {

bool cmpScalarValuesForCompare(
    EvalContext* ctx,
    const EvalValue::ScalarValue& sa,
    const EvalValue::ScalarValue& sb,
    int& cmpOut,
    CmpScalarIncompatiblePolicy policy,
    bool supportComplex,
    bool supportTime) {
#if SMARTMATH_TIME_VALUES
  const bool ta = scalarValueIsTime(sa, supportTime);
  const bool tb = scalarValueIsTime(sb, supportTime);
#else
  const bool ta = false;
  const bool tb = false;
  (void)supportTime;
#endif
#if SMARTMATH_COMPLEX_NUMBERS
  const bool ha = supportComplex && scalarHasNonzeroImaginaryPart(sa);
  const bool hb = supportComplex && scalarHasNonzeroImaginaryPart(sb);
  if ((ha || hb) && (ta || tb)) {
    if (policy == CmpScalarIncompatiblePolicy::SetError && ctx != nullptr) {
      ctx->fail(ParseErrorId::IncompatibleOperands);
    }
    cmpOut = (policy == CmpScalarIncompatiblePolicy::SortUniqueReturnOne) ? 1 : 0;
    return policy == CmpScalarIncompatiblePolicy::SortUniqueReturnOne;
  }
#else
  (void)supportComplex;
#endif
#if SMARTMATH_TIME_VALUES
  if (ta || tb) {
    const bool aNan = !ta && scalarHasNanForCompare(sa, supportComplex);
    const bool bNan = !tb && scalarHasNanForCompare(sb, supportComplex);
    if (aNan || bNan) {
      if (policy == CmpScalarIncompatiblePolicy::SortLess) {
        if (aNan) {
          cmpOut = bNan ? 0 : -1;
        } else {
          cmpOut = 1;
        }
      } else if (policy == CmpScalarIncompatiblePolicy::SortGreater) {
        if (bNan) {
          cmpOut = aNan ? 0 : 1;
        } else {
          cmpOut = -1;
        }
      } else {
        // Ops / unique: unordered NaN -> cmp 0 (unique short-circuits NaN earlier).
        cmpOut = (policy == CmpScalarIncompatiblePolicy::SortUniqueReturnOne) ? 1 : 0;
      }
      return true;
    }
    SmInt ams = 0;
    SmInt bms = 0;
    int aClass = 0;
    int bClass = 0;
    if (ta) {
      ams = timeTotalMsFromScalarValue(sa);
    } else {
      aClass = scalarMsForCompare(sa, ams, supportTime);
      if (aClass == 2) {
        ams = 0;
        aClass = 0;
      }
    }
    if (tb) {
      bms = timeTotalMsFromScalarValue(sb);
    } else {
      bClass = scalarMsForCompare(sb, bms, supportTime);
      if (bClass == 2) {
        bms = 0;
        bClass = 0;
      }
    }
    if (aClass != bClass) {
      cmpOut = (aClass > bClass) ? 1 : -1;
      return true;
    }
    if (ams < bms) {
      cmpOut = -1;
    } else if (ams > bms) {
      cmpOut = 1;
    } else {
      cmpOut = 0;
    }
    return true;
  }
#endif
#if SMARTMATH_COMPLEX_NUMBERS
  if (ha || hb) {
    cmpComplexScalarsViaRealParts(sa, sb, cmpOut);
    return true;
  }
#endif
  if (policy == CmpScalarIncompatiblePolicy::SortLess || policy == CmpScalarIncompatiblePolicy::SortGreater) {
    const bool aNan = std::isnan(sa.scalar);
    const bool bNan = std::isnan(sb.scalar);
    if (policy == CmpScalarIncompatiblePolicy::SortLess) {
      if (aNan) {
        cmpOut = bNan ? 0 : -1;
        return true;
      }
      if (bNan) {
        cmpOut = 1;
        return true;
      }
    } else {
      if (bNan) {
        cmpOut = aNan ? 0 : 1;
        return true;
      }
      if (aNan) {
        cmpOut = -1;
        return true;
      }
    }
  }
  if (std::isnan(sa.scalar) || std::isnan(sb.scalar)) {
    // Unordered operands keep the plain float result (0); comparison operators test for NaN before calling this.
    cmpOut = 0;
    return true;
  }
  cmpOut = cmpRealScalars(sa, sb);
  return true;
}

bool scalarSortLess(
    const EvalValue::ScalarValue& a,
    const EvalValue::ScalarValue& b,
    bool supportComplex,
    bool supportTime) {
  int cmp = 0;
  cmpScalarValuesForCompare(
      nullptr, a, b, cmp, CmpScalarIncompatiblePolicy::SortLess, supportComplex, supportTime);
  return cmp < 0;
}

}  // namespace smartmath_internal

#if SMARTMATH_TIME_VALUES
namespace smartmath_internal {

EvalValue evalValueFromTimeMs(BuiltinFunctionId id, SmInt ms) {
  if (id == BuiltinFunctionId::Milliseconds) {
    return makeScalarInt(ms);
  }
  if (id == BuiltinFunctionId::Seconds) {
    return makeScalarMaybeExact(static_cast<SmFloat>(ms) / 1000.0);
  }
  if (id == BuiltinFunctionId::Minutes) {
    return makeScalarMaybeExact(static_cast<SmFloat>(ms) / 60000.0);
  }
  if (id == BuiltinFunctionId::Hours) {
    return makeScalarMaybeExact(static_cast<SmFloat>(ms) / 3600000.0);
  }
  return makeScalarMaybeExact(static_cast<SmFloat>(ms) / 86400000.0);
}

EvalValue mapTimeUnitOverArray(
    EvalContext& ctx,
    const std::string& fnName,
    BuiltinFunctionId id,
    const EvalValue& inV,
    bool supportTime) {
  if (inV.kind != ValueKind::Array) {
    return makeScalar(0);
  }
  std::vector<EvalValue> outs;
  outs.reserve(inV.arr.size());
  for (const auto& item : inV.arr) {
    if (!scalarValueIsTime(item, supportTime)) {
      ctx.fail(fnName + STR_TIME_EXPECTS_TIME_ARG);
      return makeScalar(0);
    }
    outs.push_back(evalValueFromTimeMs(id, timeTotalMsFromScalarValue(item)));
  }
  return makeArrayFromScalars(outs);
}

}  // namespace smartmath_internal
#endif

void MathParser::setVariable(const std::string& name, const EvalValue& value) {
  auto it = variables_.find(name);
  if (it != variables_.end()) {
    it->second = value;
    return;
  }
  variables_.emplace(name, value);
  ++variablesVersion_;
}

void MathParser::removeVariableByName(const std::string& name) {
  if (variables_.erase(name) != 0) {
    ++variablesVersion_;
  }
}

void MathParser::removeUserFunctionByName(const std::string& name) {
  auto it = userFunctionIndex_.find(name);
  if (it == userFunctionIndex_.end()) {
    return;
  }
  const std::size_t idx = it->second;
  const std::size_t last = userFunctions_.size() - 1;
  if (idx != last) {
    userFunctions_[idx] = std::move(userFunctions_[last]);
    userFunctionIndex_[userFunctions_[idx].name] = idx;
  }
  userFunctions_.pop_back();
  userFunctionIndex_.erase(it);
}

void MathParser::normalizeCallArgs(std::vector<EvalValue>& args) {
  std::vector<EvalValue> scratchExpandedArgs;
  if (expandUnpackedArgs(args, scratchExpandedArgs) > 0) {
    args.swap(scratchExpandedArgs);
  }
}

#if SMARTMATH_TIME_VALUES
namespace smartmath_internal {

bool tryApplyTimeBinaryScalars(
    EvalContext& ctx,
    const EvalValue::ScalarValue& lv,
    const EvalValue::ScalarValue& rv,
    char op,
    EvalValue& outS,
    bool supportTime,
    bool supportComplex) {
  if (!supportTime) {
    return false;
  }
  const bool lt = scalarValueIsTime(lv, supportTime);
  const bool rt = scalarValueIsTime(rv, supportTime);
  if (!lt && !rt) {
    return false;
  }
#if SMARTMATH_COMPLEX_NUMBERS
  if (supportComplex) {
    if ((!lt && scalarHasNonzeroImaginaryPart(lv)) || (!rt && scalarHasNonzeroImaginaryPart(rv))) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return true;
    }
  }
#else
  (void)supportComplex;
#endif
  if (op != '+' && op != '-' && op != '*' && op != '/') {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return true;
  }
  if ((!lt && !std::isfinite(lv.scalar)) || (!rt && !std::isfinite(rv.scalar))) {
    ctx.fail(STR_TIME_NON_FINITE);
    return true;
  }
  SmInt lms = 0;
  SmInt rms = 0;
  if (lt) {
    lms = timeTotalMsFromScalarValue(lv);
  } else if (!tryRoundHalfUpFloatToSmInt(lv.scalar * 1000.0, lms)) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return true;
  }
  if (rt) {
    rms = timeTotalMsFromScalarValue(rv);
  } else if (!tryRoundHalfUpFloatToSmInt(rv.scalar * 1000.0, rms)) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return true;
  }
  if (op == '+') {
    SmInt o = 0;
    if (!tryAddTimeMsChecked(lms, rms, o)) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return true;
    }
    outS = makeScalarTimeMs(o);
    return true;
  }
  if (op == '-') {
    SmInt o = 0;
    if (!trySubTimeMsChecked(lms, rms, o)) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return true;
    }
    outS = makeScalarTimeMs(o);
    return true;
  }
  if (op == '*') {
    if (lt && rt) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return true;
    }
    const SmInt baseMs = lt ? lms : rms;
    const SmFloat mult = lt ? rv.scalar : lv.scalar;
    if (!std::isfinite(mult)) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return true;
    }
    SmInt o = 0;
    if (!tryRoundHalfUpFloatToSmInt(static_cast<SmFloat>(baseMs) * mult, o)) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return true;
    }
    outS = makeScalarTimeMs(o);
    return true;
  }
  if (lt && rt) {
    if (rms == 0) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return true;
    }
    const SmFloat ratio = (static_cast<SmFloat>(lms) / 1000.0) / (static_cast<SmFloat>(rms) / 1000.0);
    if (!std::isfinite(ratio)) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return true;
    }
    outS = makeScalarMaybeExact(ratio);
    return true;
  }
  if (lt && !rt) {
    if (rv.scalar == 0.0) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return true;
    }
    const SmFloat td = (static_cast<SmFloat>(lms) / 1000.0) / rv.scalar;
    SmInt o = 0;
    if (!tryRoundHalfUpFloatToSmInt(td * 1000.0, o)) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return true;
    }
    outS = makeScalarTimeMs(o);
    return true;
  }
  ctx.fail(ParseErrorId::IncompatibleOperands);
  return true;
}

}  // namespace smartmath_internal
#endif

inline bool tryApplyCheckedAddSubMulOrSignedSmUIntPromote(
    char op,
    SmInt li,
    SmInt ri,
    EvalValue& outS) {
  if (op != '+' && op != '-' && op != '*') {
    return false;
  }
  SmInt outI = 0;
  const bool okInt =
      (op == '*') ? tryMulSmIntChecked(li, ri, outI) :
      (op == '+') ? tryAddSmIntChecked(li, ri, outI) :
                    trySubSmIntChecked(li, ri, outI);
  if (okInt) {
    outS = makeScalarInt(outI);
    return true;
  }
  if (op == '*') {
    // SmInt mul overflowed: product of magnitudes may still fit SmUInt
    // (INT_MIN*(-1), neg*neg -> 2^63, and both-nonneg above INT_MAX).
    SmUInt prodMag = 0;
    if (!tryMulSmUIntChecked(uintMagnitudeOfSmInt(li), uintMagnitudeOfSmInt(ri), prodMag)) {
      return false;
    }
    const bool negResult = (li < 0) != (ri < 0);
    if (!negResult) {
      outS = makeScalarSmUIntPreferInt(prodMag);
      return true;
    }
    // Negative product: only when it still fits SmInt (incl. INT_MIN).
    if (prodMag <= static_cast<SmUInt>(kIntMax) || prodMag == kIntMinMag) {
      outS = makeScalarFromSignMagnitude(true, prodMag);
      return true;
    }
    return false;
  }
  if (op == '-') {
    // e.g. 0-INT_MIN / INT_MAX-(-1) -> +2^63 as SmUInt (same spirit as unary -INT_MIN).
    if (ri < 0 && li >= 0) {
      SmUInt sumU = 0;
      if (tryAddSmUIntChecked(static_cast<SmUInt>(li), uintMagnitudeOfSmInt(ri), sumU)) {
        outS = makeScalarSmUIntPreferInt(sumU);
        return true;
      }
    }
    return false;
  }
  if (li >= 0 && ri >= 0 && op == '+') {
    SmUInt outU = 0;
    if (tryAddSmUIntChecked(static_cast<SmUInt>(li), static_cast<SmUInt>(ri), outU)) {
      outS = makeScalarSmUInt(outU);
      return true;
    }
  }
  return false;
}

inline bool tryApplySmUIntAddOrMul(char op, SmUInt lu, SmUInt ru, EvalValue& outS) {
  if (op != '+' && op != '*') {
    return false;
  }
  SmUInt outU = 0;
  const bool ok = (op == '+') ? tryAddSmUIntChecked(lu, ru, outU) : tryMulSmUIntChecked(lu, ru, outU);
  if (!ok) {
    return false;
  }
  outS = makeScalarSmUInt(outU);
  return true;
}

inline bool tryApplyExactNonNegSmUIntAddOrMul(
    char op,
    const EvalValue::ScalarValue& lv,
    const EvalValue::ScalarValue& rv,
    EvalValue& outS) {
  SmUInt lu = 0;
  SmUInt ru = 0;
  if (!tryGetBothExactNonNegativeSmUIntFromScalars(lv, rv, lu, ru)) {
    return false;
  }
  return tryApplySmUIntAddOrMul(op, lu, ru, outS);
}

#if SMARTMATH_TIME_VALUES
smartmath_internal::BinaryScalarStep binaryScalarTryTime(
    smartmath_internal::EvalContext& ctx,
    char op,
    const smartmath_internal::EvalValue::ScalarValue& lv,
    const smartmath_internal::EvalValue::ScalarValue& rv,
    smartmath_internal::EvalValue& outS,
    bool supportTimeValues,
    bool supportComplexNumbers) {
  if (supportTimeValues) {
    smartmath_internal::EvalValue outTime;
    if (tryApplyTimeBinaryScalars(
            ctx,
            lv,
            rv,
            op,
            outTime,
            supportTimeValues,
            supportComplexNumbers)) {
      if (ctx.parseError) {
        return smartmath_internal::BinaryScalarStep::DoneFail;
      }
      outS = std::move(outTime);
      return smartmath_internal::BinaryScalarStep::DoneOk;
    }
  }
  return smartmath_internal::BinaryScalarStep::Continue;
}
#endif

smartmath_internal::BinaryScalarStep binaryScalarTryPowSpecial(
    char op,
    const smartmath_internal::EvalValue::ScalarValue& lv,
    const smartmath_internal::EvalValue::ScalarValue& rv,
    smartmath_internal::EvalValue& outS) {
  if (op == '^') {
    smartmath_internal::EvalValue powSpecial;
    if (tryApplyScalarPowSpecialPaths(lv, rv, powSpecial)) {
      outS = std::move(powSpecial);
      return smartmath_internal::BinaryScalarStep::DoneOk;
    }
  }
  return smartmath_internal::BinaryScalarStep::Continue;
}

#if SMARTMATH_COMPLEX_NUMBERS
smartmath_internal::BinaryScalarStep binaryScalarTryComplex(
    char op,
    const smartmath_internal::EvalValue::ScalarValue& lv,
    const smartmath_internal::EvalValue::ScalarValue& rv,
    smartmath_internal::EvalValue& outS,
    bool supportComplexNumbers) {
  smartmath_internal::EvalValue outComplex;
  if (tryApplyComplexBinaryScalars(lv, rv, op, outComplex, supportComplexNumbers)) {
    outS = std::move(outComplex);
    return smartmath_internal::BinaryScalarStep::DoneOk;
  }
  return smartmath_internal::BinaryScalarStep::Continue;
}
#endif

smartmath_internal::BinaryScalarStep binaryScalarTryPureFloat(
    char op,
    const smartmath_internal::EvalValue::ScalarValue& lv,
    const smartmath_internal::EvalValue::ScalarValue& rv,
    smartmath_internal::EvalValue& outS) {
  if (isPureSmFloatingScalarPair(lv, rv)) {
    SmFloat outD = 0.0;
    if (!applyBinary(lv.scalar, rv.scalar, op, outD)) {
      return smartmath_internal::BinaryScalarStep::DoneFail;
    }
    outS = makeScalarMaybeExact(outD);
    return smartmath_internal::BinaryScalarStep::DoneOk;
  }
  return smartmath_internal::BinaryScalarStep::Continue;
}

smartmath_internal::BinaryScalarStep binaryScalarTryExactPaths(
    char op,
    const smartmath_internal::EvalValue::ScalarValue& lv,
    const smartmath_internal::EvalValue::ScalarValue& rv,
    smartmath_internal::EvalValue& outS) {
    if (lv.hasExactSmUInt() && rv.hasExactSmUInt()
        && (!lv.hasExactSmInt() || !rv.hasExactSmInt())) {
      if (tryApplyExactSmUIntBinaryScalarOp(op, lv.exactUInt, rv.exactUInt, outS)) {
        return smartmath_internal::BinaryScalarStep::DoneOk;
      }
    }

    SmInt li = 0;
    SmInt ri = 0;
    const bool leftExactInt = tryGetExactSignedIntNoSmUIntWrapFromScalar(lv, li);
    const bool rightExactInt = tryGetExactSignedIntNoSmUIntWrapFromScalar(rv, ri);
    SmUInt lu = 0;
    SmUInt ru = 0;
    if (op == '^' && tryGetBothExactNonNegativeSmUIntFromScalars(lv, rv, lu, ru)) {
      SmUInt outU = 0;
      if (tryPowSmUIntChecked(lu, ru, outU)) {
        outS = makeScalarSmUInt(outU);
        return smartmath_internal::BinaryScalarStep::DoneOk;
      }
    }
    if (op == '^' && leftExactInt && li < 0 && tryGetExactNonNegativeSmUIntFromScalar(rv, ru)) {
      const SmUInt baseMag = (li == kIntMin)
        ? kIntMinMag
        : static_cast<SmUInt>(-li);
      SmUInt powMag = 0;
      if (tryPowSmUIntChecked(baseMag, ru, powMag)) {
        if ((ru & 1u) == 0u) {
          outS = makeScalarSmUInt(powMag);
          return smartmath_internal::BinaryScalarStep::DoneOk;
        }
        if (powMag <= kIntMinMag) {
          outS = (powMag == kIntMinMag)
            ? makeScalarInt(kIntMin)
            : makeScalarInt(-static_cast<SmInt>(powMag));
          return smartmath_internal::BinaryScalarStep::DoneOk;
        }
      }
    }
    if (leftExactInt && rightExactInt) {
      if (op == '-' && li == kIntMin && ri == 1) {
        outS = makeScalar(-kFloatSmIntBound); outS.scalarValue.setDecScientificSmIntBoundHigh(true);
        return smartmath_internal::BinaryScalarStep::DoneOk;
      }
      if (tryApplyCheckedAddSubMulOrSignedSmUIntPromote(op, li, ri, outS)) {
        return smartmath_internal::BinaryScalarStep::DoneOk;
      }
      SmInt outI = 0;
      if (op == '^' && tryPowSmIntChecked(li, ri, outI)) {
        outS = makeScalarInt(outI);
        return smartmath_internal::BinaryScalarStep::DoneOk;
      }
      if (op == '/' && tryQuotExactSmInt(li, ri, outI)) {
        outS = makeScalarInt(outI);
        return smartmath_internal::BinaryScalarStep::DoneOk;
      }
      if (op == '/' && ri == -1 && li == kIntMin) {
        outS = makeScalarSmUInt(kIntMinMag);
        return smartmath_internal::BinaryScalarStep::DoneOk;
      }
    }

    if (tryApplyExactNonNegSmUIntAddOrMul(op, lv, rv, outS)) {
      return smartmath_internal::BinaryScalarStep::DoneOk;
    }
    if (op == '/') {
      lu = 0;
      ru = 0;
      if (tryGetBothExactNonNegativeSmUIntFromScalars(lv, rv, lu, ru) &&
          tryApplyExactSmUIntBinaryScalarOp(op, lu, ru, outS)) {
        return smartmath_internal::BinaryScalarStep::DoneOk;
      }
    }
    if (op == '+' && lv.hasExactSmInt() && lv.exactInt == kIntMax && !rv.hasExactSmInt() &&
        !rv.hasExactSmUInt() && std::fabs(rv.scalar - 0.5) < kTolLost3) {
      outS = makeScalar(kFloatSmIntBound); outS.scalarValue.setDecScientificSmIntBoundHigh(true);
      return smartmath_internal::BinaryScalarStep::DoneOk;
    }
    if (op == '+' && rv.hasExactSmInt() && rv.exactInt == kIntMax && !lv.hasExactSmInt() &&
        !lv.hasExactSmUInt() && std::fabs(lv.scalar - 0.5) < kTolLost3) {
      outS = makeScalar(kFloatSmIntBound); outS.scalarValue.setDecScientificSmIntBoundHigh(true);
      return smartmath_internal::BinaryScalarStep::DoneOk;
    }
  return smartmath_internal::BinaryScalarStep::Continue;
}

smartmath_internal::BinaryScalarStep binaryScalarTryFloatFallback(
    char op,
    const smartmath_internal::EvalValue::ScalarValue& lv,
    const smartmath_internal::EvalValue::ScalarValue& rv,
    smartmath_internal::EvalValue& outS,
    bool supportComplexNumbers) {
#if SMARTMATH_COMPLEX_NUMBERS
  if (supportComplexNumbers && (scalarHasNonzeroImaginaryPart(lv) || scalarHasNonzeroImaginaryPart(rv))) {
    return smartmath_internal::BinaryScalarStep::DoneFail;
  }
#else
  (void)supportComplexNumbers;
#endif
  SmFloat outD = 0;
  if (!applyBinary(lv.scalar, rv.scalar, op, outD)) {
    return smartmath_internal::BinaryScalarStep::DoneFail;
  }
  if (op == '*') {
    smartmath_internal::EvalValue exactMul{};
    if (tryApplyExactIntegerMultiplicationFromProduct(lv, rv, outD, exactMul)) {
      outS = std::move(exactMul);
      return smartmath_internal::BinaryScalarStep::DoneOk;
    }
  }
  if (op == '/') {
    smartmath_internal::EvalValue exactDiv{};
    if (tryApplyExactIntegerDivisionFromQuotient(lv, rv, outD, exactDiv)) {
      outS = std::move(exactDiv);
      return smartmath_internal::BinaryScalarStep::DoneOk;
    }
  }
  outS = makeScalarMaybeExact(outD);
  return smartmath_internal::BinaryScalarStep::DoneOk;
}

bool tryCombineBinaryScalars(
    smartmath_internal::EvalContext& ctx,
    char op,
    const smartmath_internal::EvalValue::ScalarValue& lv,
    const smartmath_internal::EvalValue::ScalarValue& rv,
    smartmath_internal::EvalValue& outS,
    bool supportTimeValues,
    bool supportComplexNumbers) {
  // Ordered strategy chain: first DoneOk/DoneFail wins; Continue falls through.
  smartmath_internal::BinaryScalarStep step = smartmath_internal::BinaryScalarStep::Continue;
#if SMARTMATH_TIME_VALUES
  step = binaryScalarTryTime(ctx, op, lv, rv, outS, supportTimeValues, supportComplexNumbers);
  if (step != smartmath_internal::BinaryScalarStep::Continue) {
    return step == smartmath_internal::BinaryScalarStep::DoneOk;
  }
#else
  (void)supportTimeValues;
#endif
  step = binaryScalarTryPowSpecial(op, lv, rv, outS);
  if (step != smartmath_internal::BinaryScalarStep::Continue) {
    return step == smartmath_internal::BinaryScalarStep::DoneOk;
  }
#if SMARTMATH_COMPLEX_NUMBERS
  step = binaryScalarTryComplex(op, lv, rv, outS, supportComplexNumbers);
  if (step != smartmath_internal::BinaryScalarStep::Continue) {
    return step == smartmath_internal::BinaryScalarStep::DoneOk;
  }
#endif
  step = binaryScalarTryPureFloat(op, lv, rv, outS);
  if (step != smartmath_internal::BinaryScalarStep::Continue) {
    return step == smartmath_internal::BinaryScalarStep::DoneOk;
  }
  step = binaryScalarTryExactPaths(op, lv, rv, outS);
  if (step != smartmath_internal::BinaryScalarStep::Continue) {
    return step == smartmath_internal::BinaryScalarStep::DoneOk;
  }
  step = binaryScalarTryFloatFallback(op, lv, rv, outS, supportComplexNumbers);
  return step == smartmath_internal::BinaryScalarStep::DoneOk;
}

MathParser::EvalValue MathParser::mapBinary(EvalContext& ctx, const EvalValue& a, const EvalValue& b, char op, bool& ok) const {
  ok = true;
  return mapBinaryBroadcast(
      a,
      b,
      [this, &ctx, op](const EvalValue::ScalarValue& lv, const EvalValue::ScalarValue& rv, EvalValue& outS) -> bool {
        return tryCombineBinaryScalars(
            ctx, op, lv, rv, outS, getSupportTimeValues(), getSupportComplexNumbers());
      },
      ok);
}

bool tryConsumeParenthesizedIdentList(
    smartmath_internal::EvalContext& ctx, std::vector<std::string>& outParams, bool quiet) {
  outParams.clear();
  if (*ctx.p != '(') {
    return false;
  }
  ++ctx.p;
  skipSpaces(ctx.p);
  if (*ctx.p == ')') {
    ++ctx.p;
    return true;
  }
  while (true) {
    if (!localIsIdentStart(*ctx.p)) {
      if (!quiet) {
        ctx.fail(ParseErrorId::UnexpectedToken);
      }
      return false;
    }
    outParams.emplace_back(consumeLowerIdentToken(ctx.p));
    skipSpaces(ctx.p);
    if (*ctx.p == ',') {
      ++ctx.p;
      skipSpaces(ctx.p);
      continue;
    }
    if (*ctx.p == ')') {
      ++ctx.p;
      return true;
    }
    if (!quiet) {
      ctx.fail(ParseErrorId::UnexpectedToken);
    }
    return false;
  }
}

bool MathParser::parseFunctionDefinition(
    EvalContext& ctx,
    std::string& outName,
    std::vector<std::string>& outParams,
    std::string& outExpr) const {
  const char* save = ctx.p;
  skipSpaces(ctx.p);

  if (!localIsIdentStart(*ctx.p)) {
    ctx.p = save;
    return false;
  }
  std::string fnName = consumeLowerIdentToken(ctx.p);
  skipSpaces(ctx.p);
  if (*ctx.p != '(') {
    ctx.p = save;
    return false;
  }
  std::vector<std::string> params;
  if (!tryConsumeParenthesizedIdentList(ctx, params, true)) {
    ctx.p = save;
    return false;
  }
  skipSpaces(ctx.p);
  // UDF: name(params)=body - single '=' only; do not treat first '=' of '==' as UDF starter.
  if (*ctx.p != '=') {
    ctx.p = save;
    return false;
  }
  // Safe: *ctx.p is '=' here, so ctx.p[1] is at worst the terminating '\0' on a c_str() buffer.
  if (ctx.p[1] == '=') {
    ctx.p = save;
    return false;
  }
  ++ctx.p;
  skipSpaces(ctx.p);

  outName = fnName;
  outParams = std::move(params);
  const char* exprStart = ctx.p;
  while (*ctx.p && *ctx.p != ';') {
    ++ctx.p;
  }
  outExpr = trim(std::string(exprStart, static_cast<std::size_t>(ctx.p - exprStart)));
  if (outExpr.empty()) {
    ctx.p = save;
    return false;
  }
  return true;
}

#if SMARTMATH_LAMBDA_FUNCTIONS
bool lambdaBodyConsume(
    smartmath_internal::EvalContext& ctx,
    smartmath_internal::LambdaBodyRef& outBody,
    smartmath_internal::LambdaBodyStop stop,
    const char* lambdaArgStart) {
  outBody = smartmath_internal::LambdaBodyRef();
  const char* const begin = ctx.p;
  if (begin == nullptr) {
    return false;
  }
  int g = 0;
  while (*ctx.p) {
    const char c = *ctx.p;
    if (g == 0 &&
        ((stop == smartmath_internal::LambdaBodyStop::WrappedParenClose && c == ')') ||
         (stop == smartmath_internal::LambdaBodyStop::TopLevelSemicolonOrEof && c == ';') ||
         (stop == smartmath_internal::LambdaBodyStop::ArgDelim && (c == ',' || c == ')') &&
          lambdaArgStart != nullptr && netRoundParenDepthBetween(lambdaArgStart, ctx.p) == 0))) {
      break;
    }
    switch (c) {
      case '(':
      case '[':
      case '{':
        ++g;
        break;
      case ')':
      case ']':
      case '}':
        --g;
        if (g < 0) {
          return false;
        }
        break;
      default:
        break;
    }
    ++ctx.p;
  }
  const char* const end = ctx.p;
  if (end == nullptr || end < begin) {
    return false;
  }
  ctx.freezeSourceKeep();
  if (!ctx.captureSpan(begin, end, outBody)) {
    const std::size_t n = static_cast<std::size_t>(end - begin);
    if (n == 0) {
      outBody.owner = std::make_shared<const std::string>();
    } else {
      outBody.owner = std::make_shared<const std::string>(begin, n);
    }
    outBody.offset = 0;
    outBody.length = outBody.owner ? outBody.owner->size() : 0;
  }
  const char* check = nullptr;
  std::size_t checkSize = 0;
  if (!outBody.resolve(check, checkSize)) {
    return false;
  }
  return stop == smartmath_internal::LambdaBodyStop::TopLevelSemicolonOrEof ||
         stop == smartmath_internal::LambdaBodyStop::ArgDelim ||
         (stop == smartmath_internal::LambdaBodyStop::WrappedParenClose && *ctx.p == ')');
}

bool tryConsumeLambdaParameterList(
    smartmath_internal::EvalContext& ctx,
    std::vector<std::string>& outParams,
    bool quiet) {
  outParams.clear();
  skipSpaces(ctx.p);
  if (*ctx.p == '(') {
    return tryConsumeParenthesizedIdentList(ctx, outParams, quiet);
  }
  if (!localIsIdentStart(*ctx.p)) {
    return false;
  }
  outParams.emplace_back(consumeLowerIdentToken(ctx.p));
  skipSpaces(ctx.p);
  while (*ctx.p == ',') {
    ++ctx.p;
    skipSpaces(ctx.p);
    if (!localIsIdentStart(*ctx.p)) {
      if (!quiet) {
        ctx.fail(ParseErrorId::UnexpectedToken);
      }
      return false;
    }
    outParams.emplace_back(consumeLowerIdentToken(ctx.p));
    skipSpaces(ctx.p);
  }
  return true;
}

bool tryParseLambdaInnerUnwrappedSuffix(
    smartmath_internal::EvalContext& ctx,
    std::vector<std::string>& outParams,
    smartmath_internal::LambdaBodyRef& outBody,
    smartmath_internal::LambdaBodyStop bodyStop,
    const char* lambdaArgStart,
    bool quiet) {
  if (!tryConsumeLambdaParameterList(ctx, outParams, quiet)) {
    return false;
  }
  skipSpaces(ctx.p);
  if (*ctx.p != ':') {
    return false;
  }
  ++ctx.p;
  skipSpaces(ctx.p);
  // Mirror Basic: once the unary key column is armed, record where the body text begins.
  if (ctx.unaryFuncErrorCol > 0) {
    ctx.unaryFuncBodyErrorCol = ctx.currentParseErrorColumn();
  }
  return lambdaBodyConsume(ctx, outBody, bodyStop, lambdaArgStart);
}

bool tryParseWrappedParenLambdaSuffix(
    smartmath_internal::EvalContext& ctx,
    std::vector<std::string>& outParams,
    smartmath_internal::LambdaBodyRef& outBody,
    smartmath_internal::LambdaBodyStop bodyStop,
    bool quiet) {
  const char* const saveOuter = ctx.p;
  if (*ctx.p != '(') {
    return false;
  }
  if (!peekRhsIsLambdaOrFail(ctx, ctx.p + 1)) {
    return false;
  }
  ++ctx.p;
  if (!tryParseLambdaInnerUnwrappedSuffix(ctx, outParams, outBody, bodyStop, nullptr, quiet)) {
    ctx.p = saveOuter;
    return false;
  }
  skipSpaces(ctx.p);
  if (*ctx.p != ')') {
    ctx.p = saveOuter;
    return false;
  }
  ++ctx.p;
  skipSpaces(ctx.p);
  return true;
}

bool tryParseLambdaRhsAfterEquals(
    smartmath_internal::EvalContext& ctx,
    std::vector<std::string>& outParams,
    std::string& outExpr) {
  const char* const saveOuter = ctx.p;
  if (!peekRhsIsLambdaOrFail(ctx, saveOuter)) {
    return false;
  }
  smartmath_internal::LambdaBodyRef body;
  skipSpaces(ctx.p);
  if (tryParseWrappedParenLambdaSuffix(
          ctx, outParams, body, smartmath_internal::LambdaBodyStop::WrappedParenClose, true)) {
    if (*ctx.p == '\0' || *ctx.p == ';') {
      outExpr = body.str();
      return true;
    }
    ctx.p = saveOuter;
    outParams.clear();
    body = smartmath_internal::LambdaBodyRef();
  }
  skipSpaces(ctx.p);
  if (!tryParseLambdaInnerUnwrappedSuffix(
          ctx, outParams, body, smartmath_internal::LambdaBodyStop::TopLevelSemicolonOrEof, nullptr, true)) {
    return false;
  }
  skipSpaces(ctx.p);
  if (!(*ctx.p == '\0' || *ctx.p == ';')) {
    return false;
  }
  outExpr = body.str();
  return true;
}

std::vector<std::string> enclosingParamNamesThen(
    const std::vector<std::string>* enclosing,
    const std::vector<std::string>& own) {
  std::vector<std::string> names;
  if (enclosing != nullptr) {
    names = *enclosing;
  }
  names.insert(names.end(), own.begin(), own.end());
  return names;
}

bool MathParser::drainDeferredLambdaSyntaxChecks(
    EvalContext& ctx,
    const smartmath_internal::LambdaBodyRef& firstBody,
    const std::vector<std::string>& firstBoundNames,
    const int savedBodyCol,
    const int savedFuncCol,
    EvalValue* slot) {
  auto initCtx = [&](EvalContext& out, const std::vector<std::string>* boundNames,
                     std::vector<EvalContext::DeferredLambdaSyntaxCheck>* queue) {
    out.maxEvalDepthOverride = ctx.maxEvalDepthOverride;
    out.suppressBareFunctionTailHint = true;
    out.compilingUserFunctionParams = ctx.compilingUserFunctionParams;
    out.compilingAssignedVariableNames = ctx.compilingAssignedVariableNames;
    out.validatingUserFunctionName = ctx.validatingUserFunctionName;
    out.boundBodyParamNames = boundNames;
    // Iterative nested checks (queue) avoid OS recursion; evalDepth still soft-caps runtime.
    // parseDepth is per body (not a global nest-of-lambdas counter).
    out.parseDepth = 0;
    out.deferNestedLambdaSyntaxCheck = true;
    out.deferredLambdaSyntaxQueue = queue;
  };
  auto parseOne = [&](EvalContext& bodyCtx, const smartmath_internal::LambdaBodyRef& body,
                      std::unique_ptr<Expr>& out) -> bool {
    if (!assignCheckedBodySource(bodyCtx, body)) {
      return false;
    }
    std::string owned = bodyCtx.sourceExpr;
    return tryParseSyntaxCheckedExpression(bodyCtx, owned, true, out);
  };

  std::vector<EvalContext::DeferredLambdaSyntaxCheck> deferred;
  EvalContext bodyCtx;
  initCtx(bodyCtx, &firstBoundNames, &deferred);
  std::unique_ptr<Expr> parsed;
  if (!parseOne(bodyCtx, firstBody, parsed)) {
    ctx.unaryFuncBodyErrorCol = savedBodyCol;
    ctx.unaryFuncErrorCol = savedFuncCol;
    applyUnaryBodyRemapFailure(
        ctx,
        savedBodyCol,
        bodyCtx.currentParseErrorColumn(),
        savedFuncCol,
        bodyCtx.errorText,
        false);
    return false;
  }
  publishCheckedLambdaProgram(slot, std::move(parsed));
  for (std::size_t qi = 0; qi < deferred.size(); ++qi) {
    // Copy before parseOne: a nested lambda check can push_back and reallocate deferred.
    const EvalContext::DeferredLambdaSyntaxCheck item = deferred[qi];
    const std::vector<std::string> nestedBound =
        enclosingParamNamesThen(&item.enclosingBoundNames, item.params);
    EvalContext nestedCtx;
    initCtx(nestedCtx, &nestedBound, &deferred);
    std::unique_ptr<Expr> nestedParsed;
    if (!parseOne(nestedCtx, item.body, nestedParsed)) {
      ctx.unaryFuncBodyErrorCol = savedBodyCol;
      ctx.unaryFuncErrorCol = savedFuncCol;
      applyUnaryBodyRemapFailure(
          ctx,
          savedBodyCol,
          nestedCtx.currentParseErrorColumn(),
          savedFuncCol,
          nestedCtx.errorText,
          false);
      return false;
    }
    publishCheckedLambdaProgram(item.slot, std::move(nestedParsed));
  }
  ctx.unaryFuncBodyErrorCol = savedBodyCol;
  ctx.unaryFuncErrorCol = savedFuncCol;
  return true;
}

std::unique_ptr<MathParser::Expr> MathParser::makeUnaryInlineLambdaExpr(
    EvalContext& ctx,
    std::vector<std::string>&& params,
    smartmath_internal::LambdaBodyRef body,
    const char* expectsUnaryFunction,
    const bool syntaxCheckBody) {
  const std::string nameErr =
      validateParameterNames(params, getSupportComplexNumbers(), getSupportTimeValues());
  if (!nameErr.empty()) {
    ctx.fail(nameErr);
    return nullptr;
  }
  if (params.size() != 1U) {
    ctx.fail(expectsUnaryFunction);
    return nullptr;
  }
  const char* bodyData = nullptr;
  std::size_t bodySize = 0;
  if (!body.resolve(bodyData, bodySize)) {
    ctx.fail(STR_FAILED_TO_PARSE_USER_FUNCTION_BODY);
    return nullptr;
  }
  if (failIfBodyEffectivelyEmpty(ctx, bodyData, bodySize)) {
    return nullptr;
  }
  auto lit = std::make_unique<Expr>();
  lit->tag = Expr::Tag::Literal;
  lit->literalValue = makeInlineLambdaValue(std::move(params), std::move(body));
  lit->literalValue.unaryFuncErrorCol = ctx.unaryFuncErrorCol;
  lit->literalValue.unaryFuncBodyErrorCol = ctx.unaryFuncBodyErrorCol;
  lit->unaryFuncErrorCol = ctx.unaryFuncErrorCol;
  lit->unaryFuncBodyErrorCol = ctx.unaryFuncBodyErrorCol;
  if (syntaxCheckBody) {
    const int savedBodyCol = ctx.unaryFuncBodyErrorCol;
    const int savedFuncCol = ctx.unaryFuncErrorCol;
    if (ctx.deferNestedLambdaSyntaxCheck && ctx.deferredLambdaSyntaxQueue != nullptr) {
      EvalContext::DeferredLambdaSyntaxCheck item;
      item.params = lit->literalValue.lambdaParams;
      item.body = lit->literalValue.lambdaBody;
      item.slot = &lit->literalValue;
      if (ctx.boundBodyParamNames != nullptr) {
        item.enclosingBoundNames = *ctx.boundBodyParamNames;
      }
      ctx.deferredLambdaSyntaxQueue->push_back(std::move(item));
    } else {
      const std::vector<std::string> boundNames =
          enclosingParamNamesThen(ctx.boundBodyParamNames, lit->literalValue.lambdaParams);
      if (!drainDeferredLambdaSyntaxChecks(
              ctx, lit->literalValue.lambdaBody, boundNames, savedBodyCol, savedFuncCol,
              &lit->literalValue)) {
        return nullptr;
      }
    }
  }
  return lit;
}

std::unique_ptr<MathParser::Expr> MathParser::tryParseUnaryLambdaOrFunctionRef(
    EvalContext& ctx,
    const char* expectsOneFunction,
    const char* expectsUnaryFunction) {
  ctx.parseError = false;
  ctx.errorText.clear();
  const char* const save = ctx.p;
  skipSpaces(ctx.p);

  if (*ctx.p == '(') {
    if (peekRhsIsLambdaOrFail(ctx, ctx.p + 1)) {
      std::vector<std::string> params;
      smartmath_internal::LambdaBodyRef body;
      if (tryParseWrappedParenLambdaSuffix(ctx, params, body, LambdaBodyStop::WrappedParenClose, true)) {
        if (*ctx.p == ',' || *ctx.p == ')' || *ctx.p == '\0') {
          return makeUnaryInlineLambdaExpr(
              ctx, std::move(params), std::move(body), expectsUnaryFunction, *ctx.p != '\0');
        }
      }
    } else if (ctx.parseError) {
      return nullptr;
    }
  }

  ctx.p = save;
  skipSpaces(ctx.p);
  if (!peekRhsIsLambdaOrFail(ctx, ctx.p)) {
    if (ctx.parseError) {
      return nullptr;
    }
    return parseUnaryFunctionRef(ctx, expectsOneFunction, expectsUnaryFunction);
  }

  std::vector<std::string> params;
  smartmath_internal::LambdaBodyRef body;
  if (!tryParseLambdaInnerUnwrappedSuffix(
          ctx, params, body, LambdaBodyStop::ArgDelim, save, true)) {
    ctx.p = save;
    return parseUnaryFunctionRef(ctx, expectsOneFunction, expectsUnaryFunction);
  }
  skipSpaces(ctx.p);
  if (*ctx.p == ',' || *ctx.p == ')' || *ctx.p == '\0') {
    return makeUnaryInlineLambdaExpr(
        ctx, std::move(params), std::move(body), expectsUnaryFunction, *ctx.p != '\0');
  }
  ctx.p = save;
  return parseUnaryFunctionRef(ctx, expectsOneFunction, expectsUnaryFunction);
}
#endif

std::unique_ptr<MathParser::Expr> MathParser::parseUnaryFunctionArg(
    EvalContext& ctx,
    const char* expectsOneFunction,
    const char* expectsUnaryFunction) {
#if SMARTMATH_LAMBDA_FUNCTIONS
  if (getSupportLambdaFunctions()) {
    return tryParseUnaryLambdaOrFunctionRef(ctx, expectsOneFunction, expectsUnaryFunction);
  }
#endif
  return parseUnaryFunctionRefOnly(ctx, expectsOneFunction, expectsUnaryFunction);
}

std::unique_ptr<MathParser::Expr> MathParser::parseUnaryFunctionRefOnly(
    EvalContext& ctx,
    const char* expectsOneFunction,
    const char* expectsUnaryFunction) {
  ctx.parseError = false;
  ctx.errorText.clear();
  skipSpaces(ctx.p);
#if SMARTMATH_LAMBDA_FUNCTIONS
  if (peekRhsIsLambdaOrFail(ctx, ctx.p)) {
    ctx.fail(ParseErrorId::UnexpectedToken);
    return nullptr;
  }
  if (ctx.parseError) {
    return nullptr;
  }
#endif
  return parseUnaryFunctionRef(ctx, expectsOneFunction, expectsUnaryFunction);
}

#if SMARTMATH_COMPLEX_NUMBERS
std::unique_ptr<MathParser::Expr> MathParser::wrapExprWithTightImagSuffixIfPresent(
    EvalContext& ctx,
    std::unique_ptr<Expr> expr) {
  if (!getSupportComplexNumbers() || !expr || !isTightImagUnitSuffixAt(ctx.p)) {
    return expr;
  }
  ++ctx.p;
  if (expr->tag == Expr::Tag::Literal) {
    setPureImaginaryFromMagnitudeScalar(expr->literalValue, expr->literalValue.scalarValue);
    return expr;
  }
  auto imagLit = std::make_unique<Expr>();
  imagLit->tag = Expr::Tag::Literal;
  imagLit->literalValue = makeImaginaryUnit();
  return makeBinaryExpr(std::move(expr), std::move(imagLit), Expr::BinaryOp::Mul, false);
}
#endif

bool identIsBoundBodyParam(const smartmath_internal::EvalContext& ctx, const std::string& ident);

MathParser::NestTowerStatus MathParser::parseNestTower(EvalContext& ctx, std::unique_ptr<Expr>& out) {
  // Single-child towers (abs(...), ((...)), iif(1, ..., 0), a[a[...]]) and multi-arg
  // Call spines, including wide extra arguments and unused iif arms, are parsed on a
  // heap vector. Infix, slices, and a failed extra-arg tower still rewind to recursive descent.
  // Depth matches the simultaneous parseExpression peak: the caller's parseExpression already
  // counted this level; each further wrapper counts one; a bare literal leaf does not, so a
  // tower of exactly maxDepth wrappers succeeds (Basic nest cap) and maxDepth+1 fails.
  // Unmatched towers that finish the leaf and then see a missing closer report that closer.
  // The nest cap wins only when it fires while opening the next wrapper.
  if (!primaryMayStartNestTower(ctx.p)) {
    return NestTowerStatus::NotTower;
  }
  const char* const savedP = ctx.p;
  const int savedDepth = ctx.parseDepth;
  const int savedBrackets = ctx.arrayIndexBracketDepth;
  const int savedParens = ctx.parenGroupDepth;
  const std::vector<int> savedBracketParenDepths = ctx.parenGroupDepthAtBracketOpen;
  const bool savedParseError = ctx.parseError;
  const std::string savedErrorText = ctx.errorText;
  const auto restoreCursor = [&]() {
    ctx.p = savedP;
    ctx.parseDepth = savedDepth;
    ctx.arrayIndexBracketDepth = savedBrackets;
    ctx.parenGroupDepth = savedParens;
    ctx.parenGroupDepthAtBracketOpen = savedBracketParenDepths;
    ctx.parseError = savedParseError;
    ctx.errorText = savedErrorText;
  };
  const auto restoreDepth = [&]() {
    ctx.parseDepth = savedDepth;
    ctx.arrayIndexBracketDepth = savedBrackets;
    ctx.parenGroupDepth = savedParens;
    ctx.parenGroupDepthAtBracketOpen = savedBracketParenDepths;
  };
  const auto isMaxDepthError = [&]() -> bool {
    return ctx.parseError &&
           ctx.errorText.find(STR_MAX_EVALUATION_DEPTH_REACHED) != std::string::npos;
  };
  const auto abandonAsOrdinaryParse = [&]() -> NestTowerStatus {
    if (isMaxDepthError()) {
      restoreDepth();
      return NestTowerStatus::Error;
    }
    restoreCursor();
    return NestTowerStatus::NotTower;
  };

  enum class FrameKind { Call, CallExtra, Paren, Index };
  struct Frame {
    FrameKind kind = FrameKind::Call;
    std::string name;
    BuiltinFunctionId builtin = BuiltinFunctionId::Count;
    std::unique_ptr<Expr> base;
    std::unique_ptr<Expr> firstArg;
    std::vector<std::unique_ptr<Expr>> extras;
  };
  std::vector<Frame> frames;

  const auto pushNestedDepth = [&]() -> bool {
    if (ctx.parseDepth >= maxEvalDepthEffective(ctx)) {
      ctx.failMaxEvaluationDepthAtParsePosition();
      return false;
    }
    ++ctx.parseDepth;
    return true;
  };

  const auto parseSimpleAtom = [&](std::unique_ptr<Expr>& atom) -> bool {
    skipSpaces(ctx.p);
    if (isNumericLiteralStart(*ctx.p)) {
      bool allowTightImag = true;
      atom = parsePrimaryNumericLiteral(ctx, allowTightImag);
      return !ctx.parseError && atom != nullptr;
    }
    if (!localIsIdentStart(*ctx.p)) {
      return false;
    }
    const char* identStart = ctx.p;
    const char* identEnd = ctx.p + 1;
    while (localIsIdentChar(*identEnd)) {
      ++identEnd;
    }
    const char* after = identEnd;
    while (*after != '\0' && isParserSpaceByte(*after)) {
      ++after;
    }
    if (*after == '(' || *after == '[') {
      return false;
    }
    std::string ident;
    assignLowerIdentFromRange(ident, identStart, identEnd);
    // Bare builtins and user functions are errors the ordinary primary reports
    // (iif's untaken arm still has to reject ``sin``). A plain variable stays an atom.
    if (identIsBareFunctionOrUdfName(ident, ctx)) {
      return false;
    }
    ctx.p = identEnd;
    atom = std::make_unique<Expr>();
    atom->tag = Expr::Tag::Variable;
    atom->name = std::move(ident);
    return true;
  };

  const auto closerAfterAtom = [](char c) -> bool {
    return c == ')' || c == ']' || c == ',' || c == '\0' || c == ';';
  };

  enum class TowerClose { Ok, Error, NotTower };
  const auto finishTowerParen = [&]() -> TowerClose {
    if (*ctx.p == ')') {
      ++ctx.p;
      --ctx.parenGroupDepth;
      return TowerClose::Ok;
    }
    if (*ctx.p == '\0' || *ctx.p == ']' || *ctx.p == '}') {
      ctx.failMissingClosingParenLike();
      return TowerClose::Error;
    }
    return TowerClose::NotTower;
  };
  const auto makeTowerCall = [](Frame& fr, std::unique_ptr<Expr> firstArg) {
    std::vector<std::unique_ptr<Expr>> args;
    args.reserve(1U + fr.extras.size());
    args.push_back(std::move(firstArg));
    for (auto& extra : fr.extras) {
      args.push_back(std::move(extra));
    }
    return makeCallExpr(std::move(fr.name), fr.builtin, std::move(args));
  };

  bool hardError = false;
  std::unique_ptr<Expr> leaf;
  // Wide extra args restart the open/leaf/close cycle on the heap.
  for (;;) {
  hardError = false;
  bool reopenOpen = false;
  while (!hardError) {
    skipSpaces(ctx.p);
    if (*ctx.p == '(') {
      const char* const open = ctx.p;
      ++ctx.p;
      skipSpaces(ctx.p);
      if (*ctx.p == ')') {
        ctx.p = open;
        break;
      }
      if (!frames.empty() && !pushNestedDepth()) {
        hardError = true;
        break;
      }
      if (frames.empty()) {
        // This '(' is the current parseExpression; its depth was already counted.
      }
      ++ctx.parenGroupDepth;
      Frame fr;
      fr.kind = FrameKind::Paren;
      frames.push_back(std::move(fr));
      continue;
    }
    if (localIsIdentStart(*ctx.p)) {
      const char* identStart = ctx.p;
      const char* identEnd = ctx.p + 1;
      while (localIsIdentChar(*identEnd)) {
        ++identEnd;
      }
      const char* after = identEnd;
      while (*after != '\0' && isParserSpaceByte(*after)) {
        ++after;
      }
      if (*after != '(' && *after != '[') {
        break;
      }
      std::string ident;
      assignLowerIdentFromRange(ident, identStart, identEnd);
      // ``not`` / ``and`` / ``or`` are operators, not calls: ``(not (0))`` is logical not.
      if (*after == '(' &&
          (isOpKeyword(ident, OperatorNameId::Not) || isLogicalBinaryOperatorKeyword(ident))) {
        break;
      }
      if (*after == '(' && (ident == STR_SORTBY || ident == STR_FILTER || ident == STR_ISINSTANCE)) {
        break;
      }
      if (*after == '(') {
        const char* inner = after + 1;
        while (*inner != '\0' && isParserSpaceByte(*inner)) {
          ++inner;
        }
        if (*inner == ')') {
          // Zero-arg call (rand(), hours(), f()) stays on recursive descent for arity errors.
          break;
        }
      }
      if (*after == '[') {
        const char* inner = after + 1;
        while (*inner != '\0' && isParserSpaceByte(*inner)) {
          ++inner;
        }
        if (*inner == ':') {
          // Slices are not a single-index tower.
          break;
        }
      }
      if (*after == '(') {
        ctx.p = after + 1;
        if (!frames.empty() && !pushNestedDepth()) {
          hardError = true;
          break;
        }
        ++ctx.parenGroupDepth;
        Frame fr;
        fr.kind = FrameKind::Call;
        fr.name = std::move(ident);
        BuiltinFunctionId id = BuiltinFunctionId::Count;
        if (tryGetBuiltinFunctionId(fr.name, id)) {
          fr.builtin = id;
        }
        frames.push_back(std::move(fr));
        continue;
      }
      ctx.p = after;
      if (!identIsBoundBodyParam(ctx, ident)) {
        if (identMayBeBareBuiltinName(ident) && trySetMissingFunctionCallError(ctx, ident, identStart)) {
          hardError = true;
          break;
        }
        if ((!userFunctionIndex_.empty() || ctx.compilingUserFunctionParams != nullptr)
            && trySetBareUserFunctionNameError(ctx, ident, identStart)) {
          hardError = true;
          break;
        }
      }
      ctx.p = after + 1;
      ctx.enterArrayIndexBracket();
      if (!frames.empty() && !pushNestedDepth()) {
        hardError = true;
        break;
      }
      Frame fr;
      fr.kind = FrameKind::Index;
      auto base = std::make_unique<Expr>();
      base->tag = Expr::Tag::Variable;
      base->name = std::move(ident);
      fr.base = std::move(base);
      frames.push_back(std::move(fr));
      continue;
    }
    break;
  }

  if (hardError) {
    restoreDepth();
    return NestTowerStatus::Error;
  }
  if (frames.empty()) {
    restoreCursor();
    return NestTowerStatus::NotTower;
  }

  {
    const char* const leafStart = ctx.p;
    std::unique_ptr<Expr> simple;
    // The innermost wrapper is already counted in parseDepth. A wide leaf
    // (``1+0``, ``1+2``) must parse at that depth so 96 wrappers still succeed
    // and a missing closer is reported before the nest cap.
    const auto parseTowerLeaf = [&]() -> std::unique_ptr<Expr> {
      skipSpaces(ctx.p);
      return parsePrecedence(ctx, kPrecOr, kModeExpr);
    };
    if (parseSimpleAtom(simple)) {
      skipSpaces(ctx.p);
      if (closerAfterAtom(*ctx.p)) {
        leaf = std::move(simple);
      } else {
        ctx.p = leafStart;
        if (ctx.parseError) {
          return abandonAsOrdinaryParse();
        }
        leaf = parseTowerLeaf();
      }
    } else {
      ctx.p = leafStart;
      if (ctx.parseError) {
        return abandonAsOrdinaryParse();
      }
      leaf = parseTowerLeaf();
    }
    if (ctx.parseError || !leaf) {
      return abandonAsOrdinaryParse();
    }
  }

  while (!frames.empty()) {
    skipSpaces(ctx.p);
    // Index only: frames.push_back on a wide extra arg would dangle a Frame&.
    const std::size_t fi = frames.size() - 1U;
    if (frames[fi].kind == FrameKind::Paren) {
      if (*ctx.p == ',') {
        restoreCursor();
        return NestTowerStatus::NotTower;
      }
      // First available error: the closer is already missing. Do not rewind into
      // ordinary parse, which can hit the nest cap before reporting the closer.
      const TowerClose closed = finishTowerParen();
      if (closed == TowerClose::Error) {
        restoreDepth();
        return NestTowerStatus::Error;
      }
      if (closed != TowerClose::Ok) {
        restoreCursor();
        return NestTowerStatus::NotTower;
      }
      frames.pop_back();
      continue;
    }
    if (frames[fi].kind == FrameKind::CallExtra) {
      if (frames.size() < 2 || frames[frames.size() - 2].kind != FrameKind::Call) {
        restoreCursor();
        return NestTowerStatus::NotTower;
      }
      frames[frames.size() - 2].extras.push_back(std::move(leaf));
      frames.pop_back();
      continue;
    }
    if (frames[fi].kind == FrameKind::Call) {
      if (*ctx.p == ',' || !frames[fi].extras.empty()) {
        if (frames[fi].firstArg == nullptr) {
          frames[fi].firstArg = std::move(leaf);
        }
        while (*ctx.p == ',') {
          ++ctx.p;
          skipSpaces(ctx.p);
          std::unique_ptr<Expr> extra;
          const char* const extraStart = ctx.p;
          if (parseSimpleAtom(extra)) {
            skipSpaces(ctx.p);
            if (closerAfterAtom(*ctx.p)) {
              frames[fi].extras.push_back(std::move(extra));
              continue;
            }
          }
          if (ctx.parseError) {
            restoreDepth();
            return NestTowerStatus::Error;
          }
          ctx.p = extraStart;
          Frame extraFr;
          extraFr.kind = FrameKind::CallExtra;
          frames.push_back(std::move(extraFr));
          reopenOpen = true;
          break;
        }
        if (reopenOpen) {
          break;
        }
        const TowerClose closed = finishTowerParen();
        if (closed == TowerClose::Error) {
          restoreDepth();
          return NestTowerStatus::Error;
        }
        if (closed != TowerClose::Ok) {
          restoreCursor();
          return NestTowerStatus::NotTower;
        }
        leaf = makeTowerCall(frames[fi], std::move(frames[fi].firstArg));
        frames.pop_back();
        continue;
      }
      const TowerClose closed = finishTowerParen();
      if (closed == TowerClose::Error) {
        restoreDepth();
        return NestTowerStatus::Error;
      }
      if (closed != TowerClose::Ok) {
        restoreCursor();
        return NestTowerStatus::NotTower;
      }
      leaf = makeTowerCall(frames[fi], std::move(leaf));
      frames.pop_back();
      continue;
    }
    if (frames[fi].kind == FrameKind::Index) {
      if (*ctx.p != ']') {
        if (*ctx.p == '\0' || *ctx.p == ')' || *ctx.p == '}') {
          ctx.failMissingClosingBracketAfterIndex();
          restoreDepth();
          return NestTowerStatus::Error;
        }
        restoreCursor();
        return NestTowerStatus::NotTower;
      }
      ++ctx.p;
      ctx.leaveArrayIndexBracket();
      leaf = makeIndexExpr(std::move(frames[fi].base), std::move(leaf));
      frames.pop_back();
      continue;
    }
    ctx.fail(ParseErrorId::InternalEvalError);
    restoreDepth();
    return NestTowerStatus::Error;
  }
  if (reopenOpen) {
    continue;
  }
  break;
  }

  restoreDepth();
  out = std::move(leaf);
  return NestTowerStatus::Parsed;
}

std::unique_ptr<MathParser::Expr> MathParser::parsePrimary(EvalContext& ctx) {
  {
    std::unique_ptr<Expr> tower;
    const NestTowerStatus st = parseNestTower(ctx, tower);
    if (st == NestTowerStatus::Error) {
      return nullptr;
    }
    if (st == NestTowerStatus::Parsed) {
      tower = parseTrailingIndexes(ctx, std::move(tower));
      if (ctx.parseError || !tower) {
        return nullptr;
      }
#if SMARTMATH_COMPLEX_NUMBERS
      return wrapExprWithTightImagSuffixIfPresent(ctx, std::move(tower));
#else
      return tower;
#endif
    }
  }
  skipSpaces(ctx.p);
  std::unique_ptr<Expr> prim;
  bool allowTightImag = true;
  if (*ctx.p == '(') {
    prim = parsePrimaryParenthesized(ctx);
  } else if (isNumericLiteralStart(*ctx.p)) {
    prim = parsePrimaryNumericLiteral(ctx, allowTightImag);
  } else if (localIsIdentStart(*ctx.p)) {
    prim = parsePrimaryIdentifierOrCall(ctx);
  } else {
    ctx.fail(ParseErrorId::UnexpectedToken);
    return nullptr;
  }
  if (ctx.parseError || !prim) {
    return nullptr;
  }
  prim = parseTrailingIndexes(ctx, std::move(prim));
  if (ctx.parseError || !prim) {
    return nullptr;
  }
#if SMARTMATH_COMPLEX_NUMBERS
  if (allowTightImag) {
    return wrapExprWithTightImagSuffixIfPresent(ctx, std::move(prim));
  }
#else
  (void)allowTightImag;
#endif
  return prim;
}

std::unique_ptr<MathParser::Expr> MathParser::parsePrimaryParenthesized(EvalContext& ctx) {
  ++ctx.p;
  ++ctx.parenGroupDepth;
  struct ParenDepthGuard {
    EvalContext& ctx;
    explicit ParenDepthGuard(EvalContext& c) : ctx(c) {}
    ~ParenDepthGuard() { --ctx.parenGroupDepth; }
  } parenGuard(ctx);
  skipSpaces(ctx.p);
  if (*ctx.p == ')') {
    ++ctx.p;
    auto emptyArr = std::make_unique<Expr>();
    emptyArr->tag = Expr::Tag::ArrayOrParens;
    return emptyArr;
  }
  std::vector<std::unique_ptr<Expr>> values;
  if (!parseParenthesizedExprList(ctx, values)) {
    return nullptr;
  }
  if (*ctx.p != ')') {
    ctx.failMissingClosingParenLike();
    return nullptr;
  }
  ++ctx.p;
  if (values.size() == 1) {
    return std::move(values[0]);
  }
  auto arr = std::make_unique<Expr>();
  arr->tag = Expr::Tag::ArrayOrParens;
  arr->elements = std::move(values);
  return arr;
}

#if SMARTMATH_TIME_VALUES
bool MathParser::tryParseScalarTimeLiteral(EvalContext& ctx, EvalValue& out) const {
  if (!getSupportTimeValues()) {
    return false;
  }
  if (ctx.colonIsSliceSyntax()) {
    return false;
  }
  const char* p0 = ctx.p;
  const char* q = nullptr;
  if (!scanColonTimeLiteralEnd(p0, q)) {
    return false;
  }
  const char* timeErr = nullptr;
  SmInt ms = 0;
  if (!parseTimeLiteralStringToMs(p0, q, ms, timeErr)) {
    if (timeErr != nullptr) {
      ctx.fail(timeErr);
    }
    return false;
  }
  ctx.p = q;
  out = makeScalarTimeMs(ms);
  return true;
}

bool MathParser::tryParseCompactSuffixTimeLiteral(EvalContext& ctx, EvalValue& out) const {
  if (!getSupportTimeValues()) {
    return false;
  }
  const char* const pSave = ctx.p;
  if (*ctx.p < '0' || *ctx.p > '9' || isDecimalRadixPrefixedAt(ctx.p)) {
    return false;
  }
  SmInt totalMs = 0;
  int lastUnitRank = -1;
  int comps = 0;
  const char* lastUnitStart = ctx.p;
  while (true) {
    if (*ctx.p < '0' || *ctx.p > '9') {
      break;
    }
    SmUInt uv = 0;
    while (*ctx.p >= '0' && *ctx.p <= '9') {
      const int dig = *ctx.p - '0';
      if (uv > (kUIntMax - static_cast<SmUInt>(dig)) / 10u) {
        ctx.p = pSave;
        if (comps > 0) {
          ctx.fail(STR_TIME_LITERAL_VALUE_OUT_OF_RANGE);
        }
        return false;
      }
      uv = uv * 10u + static_cast<SmUInt>(dig);
      ++ctx.p;
    }
    skipSpaces(ctx.p);
    lastUnitStart = ctx.p;
    int ur = -1;
    SmInt fac = 0;
    if (ctx.p[0] == 'm' && ctx.p[1] == 's') {
      ur = 4;
      fac = 1;
      ctx.p += 2;
    } else if (ctx.p[0] == 'd') {
      ur = 0;
      fac = 86400000;
      ++ctx.p;
    } else if (ctx.p[0] == 'h') {
      ur = 1;
      fac = 3600000;
      ++ctx.p;
    } else if (ctx.p[0] == 'm') {
      ur = 2;
      fac = 60000;
      ++ctx.p;
    } else if (ctx.p[0] == 's') {
      ur = 3;
      fac = 1000;
      ++ctx.p;
    } else {
      if (comps == 0) {
        ctx.p = pSave;
        return false;
      }
      ctx.p = pSave;
      ctx.fail(STR_TIME_COMPACT_EXPECTED_UNIT);
      return false;
    }
    if (ur <= lastUnitRank) {
      ctx.p = pSave;
      ctx.fail(STR_TIME_COMPACT_UNIT_ORDER);
      return false;
    }
    lastUnitRank = ur;
    if (uv > static_cast<SmUInt>(kIntMax)) {
      ctx.p = pSave;
      ctx.fail(STR_TIME_LITERAL_VALUE_OUT_OF_RANGE);
      return false;
    }
    const SmInt cf = static_cast<SmInt>(uv);
    SmInt dlt = 0;
    if (!tryProductCoeffUnitMs(cf, fac, dlt)) {
      ctx.p = pSave;
      ctx.fail(STR_TIME_LITERAL_VALUE_OUT_OF_RANGE);
      return false;
    }
    // Exact SmInt sum. The float time-add path cannot hold every coefficient that fits SmInt.
    if (!tryAddSmIntChecked(totalMs, dlt, totalMs)) {
      ctx.p = pSave;
      ctx.fail(STR_TIME_LITERAL_VALUE_OUT_OF_RANGE);
      return false;
    }
    ++comps;
    skipSpaces(ctx.p);
  }
  if (comps <= 0) {
    ctx.p = pSave;
    return false;
  }
  skipSpaces(ctx.p);
  const unsigned char c2 = static_cast<unsigned char>(*ctx.p);
  if (c2 >= static_cast<unsigned char>('a') && c2 <= static_cast<unsigned char>('z')) {
    const bool kwOk = peekKeywordNoConsume(ctx.p, STR_AND) || peekKeywordNoConsume(ctx.p, STR_OR) ||
        peekKeywordNoConsume(ctx.p, STR_NOT);
    if (!kwOk) {
      // A spelled-out unit constant (1day, 2 hour) keeps the specific hint. Any other word (2 sin(1), 2 min(1,2))
      // is not a time literal: rewind so the generic parser reports it.
      const bool unitWord = peekKeywordNoConsume(lastUnitStart, STR_SECOND) ||
          peekKeywordNoConsume(lastUnitStart, STR_MINUTE) || peekKeywordNoConsume(lastUnitStart, STR_HOUR) ||
          peekKeywordNoConsume(lastUnitStart, STR_DAY);
      ctx.p = pSave;
      if (unitWord) {
        ctx.fail(STR_TIME_COMPACT_INVALID_SUFFIX);
      }
      return false;
    }
  }
  out = makeScalarTimeMs(totalMs);
  return true;
}
#endif

std::unique_ptr<MathParser::Expr> MathParser::parsePrimaryNumericLiteral(EvalContext& ctx, bool& allowTightImag) {
  allowTightImag = true;
  auto emitNumericLiteral = [&](EvalValue litV) -> std::unique_ptr<Expr> {
    auto lit = std::make_unique<Expr>();
    lit->tag = Expr::Tag::Literal;
    lit->literalValue = std::move(litV);
    return lit;
  };

  const char* parsedEnd = nullptr;
  SmUInt parsedUInt = 0;
  if (ctx.p[0] == '0') {
    const char px = static_cast<char>(std::tolower(static_cast<unsigned char>(ctx.p[1])));
    unsigned int radix = 0U;
    if (px == 'x') {
      radix = 16U;
    } else if (px == 'b') {
      radix = 2U;
    } else if (px == 'o') {
      radix = 8U;
    }
    if (radix != 0U) {
      if (!tryParsePrefixedSmUIntLiteral(ctx.p, px, radix, parsedEnd, parsedUInt)) {
        ctx.failPrefixedLiteral(px);
        return nullptr;
      }
      ctx.p = parsedEnd;
      if (parsedUInt > static_cast<SmUInt>(kIntMax)) {
        return emitNumericLiteral(makeScalarSmUInt(parsedUInt));
      }
      return emitNumericLiteral(makeScalarInt(static_cast<SmInt>(parsedUInt)));
    }
  }
#if SMARTMATH_TIME_VALUES
  if (getSupportTimeValues()) {
    switch (classifyNumericLiteralRoute(ctx.p, ctx.colonIsSliceSyntax())) {
      case NumericLiteralRoute::ColonTime: {
        EvalValue timeLit;
        if (tryParseScalarTimeLiteral(ctx, timeLit)) {
          auto lit = std::make_unique<Expr>();
          lit->tag = Expr::Tag::Literal;
          lit->literalValue = std::move(timeLit);
          allowTightImag = false;
          return lit;
        }
        if (ctx.parseError) {
          return nullptr;
        }
        break;
      }
      case NumericLiteralRoute::CompactTime: {
        EvalValue compactLit;
        if (tryParseCompactSuffixTimeLiteral(ctx, compactLit)) {
          auto lit = std::make_unique<Expr>();
          lit->tag = Expr::Tag::Literal;
          lit->literalValue = std::move(compactLit);
          allowTightImag = false;
          return lit;
        }
        if (ctx.parseError) {
          return nullptr;
        }
        break;
      }
      case NumericLiteralRoute::Plain:
        break;
    }
  }
#endif
  const char* const numStart = ctx.p;
  const char* const numEnd = scanDecimalNumericLiteralEnd(numStart);
  if (numEnd == numStart) {
    if (*numStart == '.') {
      ctx.fail(ParseErrorId::UnexpectedToken);
    } else {
      ctx.fail(ParseErrorId::InvalidNumericLiteral);
    }
    return nullptr;
  }

  // Digit-exact integer forms (1, 1.0, 1.0e2, 0.123e4) - including a written '.' or exponent -
  // keep full SmUInt/SmInt provenance. Bound H MaybeExact is only for computed float results.
  if (tryParseInputNumberAsInteger(numStart, numEnd, parsedUInt)) {
    ctx.p = numEnd;
    return emitNumericLiteral(makeScalarSmUIntPreferInt(parsedUInt));
  }

  char* end = nullptr;
  const SmFloat d = smartmath::parseFloatPrefix(numStart, &end);
  if (end == numStart) {
    if (*numStart == '.') {
      ctx.fail(ParseErrorId::UnexpectedToken);
    } else {
      ctx.fail(ParseErrorId::InvalidNumericLiteral);
    }
    return nullptr;
  }
  if ((*end == 'e' || *end == 'E')) {
    const char* pExp = end + 1;
    if (*pExp == '+' || *pExp == '-') {
      ++pExp;
    }
    if (!std::isdigit(static_cast<unsigned char>(*pExp))) {
      ctx.fail(ParseErrorId::UnexpectedToken);
      return nullptr;
    }
  }
  ctx.p = end;
  return emitNumericLiteral(makeScalar(d));
}

std::unique_ptr<MathParser::Expr> MathParser::parseIsInstanceCall(EvalContext& ctx) {
  const std::string fnName = getFunctionName(BuiltinFunctionId::IsInstance);
  skipSpaces(ctx.p);
  if (*ctx.p == ')') {
    ++ctx.p;
    ctx.failCall(CallErrorId::ExactCount, fnName, 2, 0);
    return nullptr;
  }
  if (*ctx.p == ',') {
    ctx.fail(ParseErrorId::UnexpectedComma);
    return nullptr;
  }
  auto value = parseExpression(ctx);
  if (ctx.parseError || !value) {
    return nullptr;
  }
  skipSpaces(ctx.p);
  bool hasComma = false;
  if (!tryConsumeCommaArgSeparator(ctx, hasComma)) {
    return nullptr;
  }
  if (!hasComma) {
    if (*ctx.p != ')') {
      ctx.failMissingClosingParenLike();
      return nullptr;
    }
    ++ctx.p;
    ctx.failCall(CallErrorId::ExactCount, fnName, 2, 1);
    return nullptr;
  }
  skipSpaces(ctx.p);
  if (!localIsIdentStart(*ctx.p)) {
    ctx.fail(fnName + STR_PAR_EXPECTS_A_TYPE_NAME);
    return nullptr;
  }
  const char* identStart = ctx.p;
  const char* identEnd = ctx.p + 1;
  while (localIsIdentChar(*identEnd)) {
    ++identEnd;
  }
  ctx.p = identEnd;
  std::string typeName;
  assignLowerIdentFromRange(typeName, identStart, identEnd);
  skipSpaces(ctx.p);
  if (*ctx.p != ')' && *ctx.p != ',') {
    ctx.fail(fnName + STR_PAR_EXPECTS_A_TYPE_NAME);
    return nullptr;
  }
  if (!isInstanceTypeName(typeName)) {
    ctx.fail(std::string(STR_UNKNOWN_TYPE_NAME_COLON) + typeName);
    return nullptr;
  }
  std::size_t argc = 2;
  while (true) {
    skipSpaces(ctx.p);
    hasComma = false;
    if (!tryConsumeCommaArgSeparator(ctx, hasComma)) {
      return nullptr;
    }
    if (!hasComma) {
      break;
    }
    auto extra = parseExpression(ctx);
    if (ctx.parseError || !extra) {
      return nullptr;
    }
    ++argc;
  }
  if (*ctx.p != ')') {
    ctx.failMissingClosingParenLike();
    return nullptr;
  }
  ++ctx.p;
  if (argc != 2) {
    ctx.failCall(CallErrorId::ExactCount, fnName, 2, argc);
    return nullptr;
  }
  auto typeExpr = std::make_unique<Expr>();
  typeExpr->tag = Expr::Tag::TypeName;
  typeExpr->name = std::move(typeName);
  std::vector<std::unique_ptr<Expr>> args;
  args.push_back(std::move(value));
  args.push_back(std::move(typeExpr));
  return makeCallExpr(fnName, BuiltinFunctionId::IsInstance, std::move(args));
}

bool identIsBoundBodyParam(const smartmath_internal::EvalContext& ctx, const std::string& ident) {
  const std::vector<std::string>* names = ctx.boundBodyParamNames;
  if (names == nullptr) {
    return false;
  }
  for (const std::string& name : *names) {
    if (name == ident) {
      return true;
    }
  }
  return false;
}

std::unique_ptr<MathParser::Expr> MathParser::parsePrimaryIdentifierOrCall(EvalContext& ctx) {
  const char* identStart = ctx.p;
  if (!localIsIdentStart(*ctx.p)) {
    ctx.fail(ParseErrorId::UnexpectedToken);
    return nullptr;
  }
  const char* identEnd = ctx.p + 1;
  while (localIsIdentChar(*identEnd)) {
    ++identEnd;
  }
  ctx.p = identEnd;
  skipSpaces(ctx.p);
  if (*ctx.p != '(') {
    if (!identMayBeBareBuiltinName(identStart, identEnd) && userFunctionIndex_.empty()
        && ctx.compilingUserFunctionParams == nullptr
        && ctx.compilingAssignedVariableNames == nullptr) {
      auto v = std::make_unique<Expr>();
      v->tag = Expr::Tag::Variable;
      assignLowerIdentFromRange(v->name, identStart, identEnd);
      return v;
    }
    std::string ident;
    assignLowerIdentFromRange(ident, identStart, identEnd);
    if (identIsBoundBodyParam(ctx, ident)) {
      auto v = std::make_unique<Expr>();
      v->tag = Expr::Tag::Variable;
      v->name = std::move(ident);
      return v;
    }
    if (identMayBeBareBuiltinName(ident) && trySetMissingFunctionCallError(ctx, ident, identStart)) {
      return nullptr;
    }
    if ((!userFunctionIndex_.empty() || ctx.compilingUserFunctionParams != nullptr)
        && trySetBareUserFunctionNameError(ctx, ident, identStart)) {
      return nullptr;
    }
    auto v = std::make_unique<Expr>();
    v->tag = Expr::Tag::Variable;
    v->name = std::move(ident);
    return v;
  }
  std::string ident;
  assignLowerIdentFromRange(ident, identStart, identEnd);
  ++ctx.p;
  ++ctx.parenGroupDepth;
  struct ParenDepthGuard {
    EvalContext& ctx;
    explicit ParenDepthGuard(EvalContext& c) : ctx(c) {}
    ~ParenDepthGuard() { --ctx.parenGroupDepth; }
  } parenGuard(ctx);
  skipSpaces(ctx.p);
  if (trySetIncompleteOpenedFunctionCallHint(ctx, ident)) {
    return nullptr;
  }
  if (ident == STR_ISINSTANCE) {
    return parseIsInstanceCall(ctx);
  }
  std::vector<std::unique_ptr<Expr>> args;
  const bool isSortbyCall = (ident == STR_SORTBY);
  const bool isFilterCall = (ident == STR_FILTER);
  if (isSortbyCall || isFilterCall) {
    const char* expectsOne = isFilterCall ? STR_FILTER_EXPECTS_ONE_FUNCTION : STR_SORTBY_EXPECTS_ONE_FUNCTION;
    const char* expectsUnary = isFilterCall ? STR_FILTER_EXPECTS_UNARY_FUNCTION : STR_SORTBY_EXPECTS_UNARY_FUNCTION;
    if (!parseUnaryFunctionCallArguments(ctx, args, expectsOne, expectsUnary)) {
      return nullptr;
    }
  } else if (!parseParenthesizedExprList(ctx, args)) {
    return nullptr;
  }
  if (*ctx.p != ')') {
    ctx.failMissingClosingParenLike();
    return nullptr;
  }
  ++ctx.p;
  BuiltinFunctionId id = BuiltinFunctionId::Count;
  tryGetBuiltinFunctionId(ident, id);
  return makeCallExpr(std::move(ident), id, std::move(args));
}

std::unique_ptr<MathParser::Expr> MathParser::parseOneBracket(EvalContext& ctx, std::unique_ptr<Expr> base) {
  ++ctx.p;
  ctx.enterArrayIndexBracket();
  skipSpaces(ctx.p);
  if (*ctx.p == ']') {
    ctx.leaveArrayIndexBracket();
    ctx.fail(ParseErrorId::MissingIndex);
    return nullptr;
  }

  bool hasStart = false;
  bool hasStop = false;
  bool hasStep = false;
  std::unique_ptr<Expr> startExpr;
  std::unique_ptr<Expr> stopExpr;
  std::unique_ptr<Expr> stepExpr;
  // Called after the second slice ':'; leaves ctx.p on the closing ']'.
  const auto parseSliceStepAfterColon = [&]() -> bool {
    skipSpaces(ctx.p);
    if (*ctx.p == ']') {
      hasStep = false;
      return true;
    }
    stepExpr = parseExpression(ctx);
    if (ctx.parseError || !stepExpr) {
      ctx.leaveArrayIndexBracket();
      return false;
    }
    hasStep = true;
    skipSpaces(ctx.p);
    if (*ctx.p != ']') {
      ctx.leaveArrayIndexBracket();
      ctx.failMissingClosingBracketAfterIndex();
      return false;
    }
    return true;
  };

  if (*ctx.p == ':') {
    hasStart = false;
    ++ctx.p;
  } else {
    startExpr = parseExpression(ctx);
    if (ctx.parseError || !startExpr) {
      ctx.leaveArrayIndexBracket();
      return nullptr;
    }
    hasStart = true;
    skipSpaces(ctx.p);
    if (*ctx.p == ':') {
      ++ctx.p;
    } else if (*ctx.p == ']') {
      ++ctx.p;
      ctx.leaveArrayIndexBracket();
      return makeIndexExpr(std::move(base), std::move(startExpr));
    } else {
      ctx.leaveArrayIndexBracket();
      ctx.failMissingClosingBracketAfterIndex();
      return nullptr;
    }
  }

  // Slice form: [start:stop:step] with any bound omitted.
  skipSpaces(ctx.p);
  if (*ctx.p == ']') {
    hasStop = false;
    hasStep = false;
  } else if (*ctx.p == ':') {
    hasStop = false;
    ++ctx.p;
    if (!parseSliceStepAfterColon()) {
      return nullptr;
    }
  } else {
    stopExpr = parseExpression(ctx);
    if (ctx.parseError || !stopExpr) {
      ctx.leaveArrayIndexBracket();
      return nullptr;
    }
    hasStop = true;
    skipSpaces(ctx.p);
    if (*ctx.p == ':') {
      ++ctx.p;
      if (!parseSliceStepAfterColon()) {
        return nullptr;
      }
    } else if (*ctx.p == ']') {
      hasStep = false;
    } else {
      ctx.leaveArrayIndexBracket();
      ctx.failMissingClosingBracketAfterIndex();
      return nullptr;
    }
  }

  ++ctx.p;
  ctx.leaveArrayIndexBracket();
  auto w = std::make_unique<Expr>();
  w->tag = Expr::Tag::Slice;
  w->left = std::move(base);
  w->elements.resize(3);
  if (hasStart) {
    w->elements[0] = std::move(startExpr);
  }
  if (hasStop) {
    w->elements[1] = std::move(stopExpr);
  }
  if (hasStep) {
    w->elements[2] = std::move(stepExpr);
  }
  return w;
}

std::unique_ptr<MathParser::Expr> MathParser::parseTrailingIndexes(EvalContext& ctx, std::unique_ptr<Expr> prim) {
  while (true) {
    const char* const saved = ctx.p;
    skipSpaces(ctx.p);
    if (*ctx.p != '[') {
      ctx.p = saved;
      break;
    }
    prim = parseOneBracket(ctx, std::move(prim));
    if (!prim) {
      return nullptr;
    }
  }
  return prim;
}

std::unique_ptr<MathParser::Expr> MathParser::parsePrecedence(EvalContext& ctx, int minPrec, int operandMode) {
  if (ctx.p == nullptr) {
    ctx.fail(ParseErrorId::UnexpectedToken);
    return nullptr;
  }
  const int maxDepth = maxEvalDepthEffective(ctx);
  auto wrapNot = [](std::unique_ptr<Expr> inner) -> std::unique_ptr<Expr> {
    if (!inner) {
      return nullptr;
    }
    auto u = std::make_unique<Expr>();
    u->tag = Expr::Tag::Unary;
    u->unaryOp = 'N';
    u->child = std::move(inner);
    return u;
  };

  if (operandMode == kModePostfix) {
    auto prim = parsePrecedence(ctx, 0, kModeUnary);
    if (hasExprParseFailure(ctx, prim)) {
      return nullptr;
    }
    skipSpaces(ctx.p);
    if (ctx.p == nullptr || !isPercentPostfixContext(ctx.p)) {
      return prim;
    }
    ++ctx.p;
    return makePostfixPercentExpr(std::move(prim));
  }

  if (operandMode == kModeUnary) {
    std::vector<char> ops;
    for (;;) {
      skipSpaces(ctx.p);
      if (ctx.p == nullptr) {
        ctx.fail(ParseErrorId::UnexpectedToken);
        return nullptr;
      }
      char opCh = 0;
      if (*ctx.p == '+') {
        opCh = '+';
      } else if (*ctx.p == '-') {
        opCh = '-';
      } else if (*ctx.p == '~') {
        opCh = '~';
      } else if (*ctx.p == '!' && ctx.p[1] != '=') {
        opCh = 'N';
      } else {
        break;
      }
      if (static_cast<int>(ops.size()) >= maxDepth) {
        ctx.failMaxEvaluationDepthAtParsePosition();
        return nullptr;
      }
      ++ctx.p;
      ops.push_back(opCh);
    }

    std::unique_ptr<Expr> inner;
    if (consumeKeyword(ctx.p, opName(OperatorNameId::Not).c_str())) {
      if (static_cast<int>(ops.size()) >= maxDepth) {
        ctx.failMaxEvaluationDepthAtParsePosition();
        return nullptr;
      }
      int notCount = 0;
      for (;;) {
        skipSpaces(ctx.p);
        if (!consumeKeyword(ctx.p, opName(OperatorNameId::Not).c_str())) {
          break;
        }
        ++notCount;
        if (notCount > maxDepth) {
          ctx.failMaxEvaluationDepthAtParsePosition();
          return nullptr;
        }
      }
      inner = parsePrecedence(ctx, kPrecCmp, kModeExpr);
      if (ctx.parseError || !inner) {
        return nullptr;
      }
      for (int i = 0; i < notCount; ++i) {
        inner = wrapNot(std::move(inner));
      }
      inner = wrapNot(std::move(inner));
    } else {
      inner = parsePrimary(ctx);
      if (ctx.parseError || !inner) {
        return nullptr;
      }
      skipSpaces(ctx.p);
      // `%` immediately before `**` is the base: `2%**3` is `(2%)**3`.
      // A trailing `%` stays outside this body: `2**3%` is `(2**3)%`.
      if (ctx.p != nullptr && percentTailStartsPower(ctx.p)) {
        ++ctx.p;
        inner = makePostfixPercentExpr(std::move(inner));
        skipSpaces(ctx.p);
      }
      if (ctx.p != nullptr && ctx.p[0] == '*' && ctx.p[1] == '*') {
        if (ctx.parseDepth >= maxDepth) {
          ctx.failMaxEvaluationDepthAtParsePosition();
          return nullptr;
        }
        ctx.p += 2;
        struct ParseDepthGuard {
          EvalContext& ctx;
          explicit ParseDepthGuard(EvalContext& c) : ctx(c) { ++ctx.parseDepth; }
          ~ParseDepthGuard() { --ctx.parseDepth; }
        } powerDepthGuard(ctx);
        auto right = parsePrecedence(ctx, 0, kModeUnary);
        if (ctx.parseError || !right) {
          return nullptr;
        }
        auto pow = std::make_unique<Expr>();
        pow->tag = Expr::Tag::Binary;
        pow->binaryOp = Expr::BinaryOp::Pow;
        pow->left = std::move(inner);
        pow->right = std::move(right);
        inner = std::move(pow);
      }
    }
    if (!inner) {
      return nullptr;
    }
    for (auto it = ops.rbegin(); it != ops.rend(); ++it) {
      if (*it == '+') {
        continue;
      }
      auto u = std::make_unique<Expr>();
      u->tag = Expr::Tag::Unary;
      u->unaryOp = *it;
      u->child = std::move(inner);
      inner = std::move(u);
    }
    return inner;
  }

  std::unique_ptr<Expr> left;
  int notCount = 0;
  if (minPrec <= kPrecNot) {
    for (;;) {
      skipSpaces(ctx.p);
      if (ctx.p == nullptr || !consumeKeyword(ctx.p, opName(OperatorNameId::Not).c_str())) {
        break;
      }
      ++notCount;
      if (notCount > maxDepth) {
        ctx.failMaxEvaluationDepthAtParsePosition();
        return nullptr;
      }
    }
  }
  if (notCount > 0) {
    left = parsePrecedence(ctx, kPrecCmp, kModeExpr);
    if (ctx.parseError || !left) {
      return nullptr;
    }
    for (int i = 0; i < notCount; ++i) {
      left = wrapNot(std::move(left));
    }
  } else {
    left = parsePrecedence(ctx, 0, kModePostfix);
    if (hasExprParseFailure(ctx, left)) {
      return nullptr;
    }
  }

  struct SeenInfix {
    int prec = 0;
    Expr::BinaryOp op = Expr::BinaryOp::None;
    int advance = 0;
    bool keyword = false;
    OperatorNameId keywordId = OperatorNameId::And;
  };
  auto peekInfix = [](const char* p) -> SeenInfix {
    SeenInfix s;
    if (p == nullptr) {
      return s;
    }
    if (p[0] == '|' && p[1] == '|') {
      s.prec = kPrecOr;
      s.op = Expr::BinaryOp::LogicalOr;
      s.advance = 2;
      return s;
    }
    if (peekKeywordNoConsume(p, opName(OperatorNameId::Or).c_str())) {
      s.prec = kPrecOr;
      s.op = Expr::BinaryOp::LogicalOr;
      s.keyword = true;
      s.keywordId = OperatorNameId::Or;
      return s;
    }
    if (p[0] == '&' && p[1] == '&') {
      s.prec = kPrecAnd;
      s.op = Expr::BinaryOp::LogicalAnd;
      s.advance = 2;
      return s;
    }
    if (peekKeywordNoConsume(p, opName(OperatorNameId::And).c_str())) {
      s.prec = kPrecAnd;
      s.op = Expr::BinaryOp::LogicalAnd;
      s.keyword = true;
      s.keywordId = OperatorNameId::And;
      return s;
    }
    if (p[0] == '<' && p[1] == '<') {
      s.prec = kPrecShift;
      s.op = Expr::BinaryOp::ShiftLeft;
      s.advance = 2;
      return s;
    }
    if (p[0] == '>' && p[1] == '>') {
      s.prec = kPrecShift;
      s.op = Expr::BinaryOp::ShiftRight;
      s.advance = 2;
      return s;
    }
    if (p[0] == '<' && p[1] == '=') {
      s.prec = kPrecCmp;
      s.op = Expr::BinaryOp::CmpLe;
      s.advance = 2;
      return s;
    }
    if (p[0] == '>' && p[1] == '=') {
      s.prec = kPrecCmp;
      s.op = Expr::BinaryOp::CmpGe;
      s.advance = 2;
      return s;
    }
    if (p[0] == '=' && p[1] == '=') {
      s.prec = kPrecCmp;
      s.op = Expr::BinaryOp::CmpEq;
      s.advance = 2;
      return s;
    }
    if ((p[0] == '!' && p[1] == '=') || (p[0] == '<' && p[1] == '>')) {
      s.prec = kPrecCmp;
      s.op = Expr::BinaryOp::CmpNe;
      s.advance = 2;
      return s;
    }
    if (p[0] == '=') {
      s.prec = kPrecCmp;
      s.op = Expr::BinaryOp::CmpEq;
      s.advance = 1;
      return s;
    }
    if (p[0] == '<') {
      s.prec = kPrecCmp;
      s.op = Expr::BinaryOp::CmpLt;
      s.advance = 1;
      return s;
    }
    if (p[0] == '>') {
      s.prec = kPrecCmp;
      s.op = Expr::BinaryOp::CmpGt;
      s.advance = 1;
      return s;
    }
    if (p[0] == '|') {
      s.prec = kPrecBitOr;
      s.op = Expr::BinaryOp::BitOr;
      s.advance = 1;
      return s;
    }
    if (p[0] == '^') {
      s.prec = kPrecBitXor;
      s.op = Expr::BinaryOp::BitXor;
      s.advance = 1;
      return s;
    }
    if (p[0] == '&') {
      s.prec = kPrecBitAnd;
      s.op = Expr::BinaryOp::BitAnd;
      s.advance = 1;
      return s;
    }
    if (p[0] == '+') {
      s.prec = kPrecAdd;
      s.op = Expr::BinaryOp::Add;
      s.advance = 1;
      return s;
    }
    if (p[0] == '-') {
      s.prec = kPrecAdd;
      s.op = Expr::BinaryOp::Sub;
      s.advance = 1;
      return s;
    }
    if (p[0] == '*' && p[1] != '*') {
      s.prec = kPrecMul;
      s.op = Expr::BinaryOp::Mul;
      s.advance = 1;
      return s;
    }
    if (p[0] == '/') {
      s.prec = kPrecMul;
      s.op = Expr::BinaryOp::Div;
      s.advance = 1;
      return s;
    }
    if (p[0] == '%') {
      s.prec = kPrecMul;
      s.op = Expr::BinaryOp::Modulo;
      s.advance = 1;
      return s;
    }
    if (p[0] == '(') {
      s.prec = kPrecMul;
      s.op = Expr::BinaryOp::Mul;
      s.advance = 0;
      return s;
    }
    return s;
  };

  int chainCount[kPrecMul + 1] = {};
  while (true) {
    if (ctx.parseError || !left) {
      return nullptr;
    }
    skipSpaces(ctx.p);
    if (ctx.p == nullptr) {
      ctx.fail(ParseErrorId::UnexpectedToken);
      return nullptr;
    }
    const SeenInfix seen = peekInfix(ctx.p);
    if (seen.prec < minPrec || seen.prec > kPrecMul) {
      break;
    }
    if (seen.keyword) {
      if (!consumeKeyword(ctx.p, opName(seen.keywordId).c_str())) {
        break;
      }
    } else if (seen.advance > 0) {
      ctx.p += seen.advance;
    }
    if (chainCount[seen.prec] >= maxDepth) {
      ctx.failMaxEvaluationDepthAtParsePosition();
      return nullptr;
    }
    auto right = parsePrecedence(ctx, seen.prec + 1, kModeExpr);
    if (ctx.parseError || !right) {
      return nullptr;
    }
    const bool percentFlag = (seen.op == Expr::BinaryOp::Add || seen.op == Expr::BinaryOp::Sub);
    left = makeBinaryExpr(std::move(left), std::move(right), seen.op, percentFlag);
    ++chainCount[seen.prec];
  }
  return left;
}

std::unique_ptr<MathParser::Expr> MathParser::parseExpression(EvalContext& ctx) {
  // Cap expression nesting with the same limit as bound-body eval depth so a chain of
  // nested calls (e.g. sortby lambdas) fails cleanly instead of overflowing the C stack
  // when frames are large (/Od, /analyze).
  if (ctx.parseDepth >= maxEvalDepthEffective(ctx)) {
    ctx.failMaxEvaluationDepthAtParsePosition();
    return nullptr;
  }
  struct ParseDepthGuard {
    EvalContext& ctx;
    explicit ParseDepthGuard(EvalContext& c) : ctx(c) { ++ctx.parseDepth; }
    ~ParseDepthGuard() { --ctx.parseDepth; }
  } parseDepthGuard(ctx);
  skipSpaces(ctx.p);
  // Statement start is fixed by the statement parser after skipSpaces.
  // A nested expression must not move it, or a bare name before ')' inside an
  // argument is reported as a mismatched closer.
  return parsePrecedence(ctx, kPrecOr, kModeExpr);
}

bool MathParser::tryAppendTrailingFormatterSugarStatement(
    EvalContext& ctx,
    std::vector<AstStatement>& out,
    bool& handled) {
  handled = false;
  if (out.empty() || !localIsIdentStart(*ctx.p)) {
    return true;
  }
  const char* sugarStart = ctx.p;
  const char* q = ctx.p + 1;
  while (localIsIdentChar(*q)) {
    ++q;
  }
  const std::string ident = toLower(std::string(sugarStart, static_cast<std::size_t>(q - sugarStart)));
  if (!isTrailingFormatterFunctionName(ident)) {
    return true;
  }
  const char* sugarEnd = q;
  while (*sugarEnd != '\0' && isParserSpaceByte(*sugarEnd)) {
    ++sugarEnd;
  }
  bool sugarOk = false;
  if (*sugarEnd == ';' || *sugarEnd == '\0') {
    sugarOk = true;
  } else if (*sugarEnd == '(') {
    const char* r = sugarEnd + 1;
    while (*r != '\0' && isParserSpaceByte(*r)) {
      ++r;
    }
    if (*r == ')') {
      ++r;
      while (*r != '\0' && isParserSpaceByte(*r)) {
        ++r;
      }
      if (*r == ';' || *r == '\0') {
        sugarOk = true;
        sugarEnd = r;
      }
    }
  }
  if (!sugarOk) {
    return true;
  }
  BuiltinFunctionId id = BuiltinFunctionId::Count;
  tryGetBuiltinFunctionId(ident, id);
  auto ansExpr = std::make_unique<Expr>();
  ansExpr->tag = Expr::Tag::Variable;
  ansExpr->name = STR_ANS;
  std::vector<std::unique_ptr<Expr>> args;
  args.emplace_back(std::move(ansExpr));
  AstStatement st;
  st.kind = AstStatement::Kind::Expr;
  st.expr = makeCallExpr(ident, id, std::move(args));
  out.emplace_back(std::move(st));
  ctx.p = sugarEnd;
  handled = true;
  return true;
}

bool MathParser::tryCompileSingleExpressionProgram(EvalContext& ctx, std::vector<AstStatement>& out) {
  out.clear();
  ctx.compilingUserFunctionParams = nullptr;
  ctx.compilingAssignedVariableNames = nullptr;
  skipSpaces(ctx.p);
  if (*ctx.p == '\0') {
    return false;
  }
  if (*ctx.p == ';') {
    ctx.fail(STR_EMPTY_STATEMENT);
    return false;
  }
  if (std::strchr(ctx.p, ';') != nullptr) {
    return false;
  }
  ctx.start = ctx.p;
  if (peekIdentFollowedByChar(ctx.p, '(')) {
    return false;
  }
  bool statementHandled = false;
  if (!tryAppendTrailingFormatterSugarStatement(ctx, out, statementHandled)) {
    return false;
  }
  if (!statementHandled && !tryAppendAssignOrExpressionStatement(ctx, out)) {
    return false;
  }
  skipSpaces(ctx.p);
  if (!ctx.parseError && *ctx.p != '\0') {
    // Match Basic statement leftover: ``)`` / ``]`` have their own texts; "2 sin(1)", "2b" stay unexpected token.
    ctx.failLeftoverAfterExpression(ParseErrorId::UnexpectedToken);
    return false;
  }
  return !ctx.parseError && !out.empty();
}

bool MathParser::parseProgram(EvalContext& ctx, std::vector<AstStatement>& out) {
  out.clear();
  std::unique_ptr<std::unordered_map<std::string, std::vector<std::string>>> compilingUserFunctionParams;
  std::unordered_set<std::string> compilingAssignedVariableNames;
  ctx.compilingUserFunctionParams = nullptr;
  ctx.compilingAssignedVariableNames = &compilingAssignedVariableNames;
  const auto clearCompileNameViews = [&]() {
    ctx.compilingUserFunctionParams = nullptr;
    ctx.compilingAssignedVariableNames = nullptr;
  };
  while (true) {
    skipSpaces(ctx.p);
    if (*ctx.p == '\0') {
      break;
    }
    if (*ctx.p == ';') {
      ctx.fail(STR_EMPTY_STATEMENT);
      clearCompileNameViews();
      return false;
    }
    ctx.start = ctx.p;
    const std::size_t stmtBefore = out.size();
    const char* save = ctx.p;
    if (peekIdentFollowedByChar(save, '(') && tryAppendFunctionDefinitionStatement(ctx, out)) {
      // handled above
    } else {
      ctx.p = save;
      skipSpaces(ctx.p);
      bool statementHandled = false;
      if (!tryAppendTrailingFormatterSugarStatement(ctx, out, statementHandled)) {
        clearCompileNameViews();
        return false;
      }
      if (!statementHandled) {
        if (!tryAppendAssignOrExpressionStatement(ctx, out)) {
          clearCompileNameViews();
          return false;
        }
      }
    }
    if (out.size() > stmtBefore) {
      if (out.back().kind == AstStatement::Kind::FunDef) {
        if (!compilingUserFunctionParams) {
          compilingUserFunctionParams = std::make_unique<std::unordered_map<std::string, std::vector<std::string>>>();
          ctx.compilingUserFunctionParams = compilingUserFunctionParams.get();
        }
        (*compilingUserFunctionParams)[out.back().fun.name] = out.back().fun.params;
        compilingAssignedVariableNames.erase(out.back().fun.name);
      } else if (out.back().kind == AstStatement::Kind::Assign) {
        compilingAssignedVariableNames.insert(out.back().assignName);
        if (compilingUserFunctionParams) {
          compilingUserFunctionParams->erase(out.back().assignName);
        }
      }
    }
    if (consumeProgramStatementSeparator(ctx)) continue;
    if (*ctx.p == '\0') break;
    clearCompileNameViews();
    return false;
  }
  clearCompileNameViews();
  return true;
}

void bindExprVariableRefs(
    smartmath_internal::Expr& e,
    bool hasAssignments,
    const std::unordered_map<std::string, smartmath_internal::EvalValue>& variables) {
  // Assignment-free programs store pointers into variables_. Those pointers stay
  // valid while keys are not inserted or erased. Updating an existing key (ans)
  // is in place. A new key or erase bumps variablesVersion_, and prepareEvaluate
  // rebinds before the next evaluate.
  if (e.tag == smartmath_internal::Expr::Tag::Variable) {
    if (hasAssignments) {
      e.boundVariable = nullptr;
      return;
    }
    auto it = variables.find(e.name);
    e.boundVariable = (it != variables.end()) ? &it->second : nullptr;
    return;
  }
  if (e.child) {
    bindExprVariableRefs(*e.child, hasAssignments, variables);
  }
  if (e.left) {
    bindExprVariableRefs(*e.left, hasAssignments, variables);
  }
  if (e.right) {
    bindExprVariableRefs(*e.right, hasAssignments, variables);
  }
  for (auto& item : e.elements) {
    if (item) {
      bindExprVariableRefs(*item, hasAssignments, variables);
    }
  }
}

void MathParser::bindCompiledVariableRefs(CompiledProgramState& state) {
  for (auto& st : state.program) {
    if (st.expr) {
      bindExprVariableRefs(*st.expr, state.hasAssignments, variables_);
    }
    if (st.indexExpr) {
      bindExprVariableRefs(*st.indexExpr, state.hasAssignments, variables_);
    }
  }
  state.boundVariablesVersion = variablesVersion_;
}

MathParser::EvalValue MathParser::evalUnaryExpr(
    const Expr& e,
    EvalContext& ctx,
    const std::unordered_map<std::string, EvalValue>* scopedVars,
    bool scalarOnlyMode) {
  const auto evalChild = [&](const Expr& childExpr) -> EvalValue {
    return scalarOnlyMode ? evalExprScalar(childExpr, ctx, scopedVars) : evalExpr(childExpr, ctx, scopedVars);
  };

  if (e.unaryOp == '+') {
    return evalChild(*e.child);
  }

  EvalValue v = evalChild(*e.child);
  if (ctx.parseError) {
    return v;
  }

  if (!applyUnaryOpToValue(ctx, e.unaryOp, v)) {
    return makeScalar(0);
  }
  return v;
}

bool MathParser::applyUnaryOpToValue(EvalContext& ctx, char unaryOp, EvalValue& v) const {
  if (unaryOp == '+') {
    return true;
  }
  if (unaryOp == '-') {
    return negateEvalValue(ctx, v);
  }
  if (unaryOp == 'N') {
    v = makeScalarInt(isTruthy(v) ? 0 : 1);
    return true;
  }
  if (unaryOp == '~') {
#if SMARTMATH_COMPLEX_NUMBERS
    if (getSupportComplexNumbers() && evalValueHasNonzeroImaginary(v)) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return false;
    }
#endif
    v = evalSmIntBinaryOp(ctx, v, makeScalarInt(-1), Expr::BinaryOp::BitXor);
    return !ctx.parseError;
  }
  ctx.fail(ParseErrorId::InternalUnaryOp);
  return false;
}

bool MathParser::tryScaleRhsByDirectPostfixPercent(
    EvalContext& ctx,
    Expr::BinaryOp op,
    bool rhsIsDirectPostfixPercent,
    const EvalValue& left,
    EvalValue& right) const {
  if (!rhsIsDirectPostfixPercent ||
      (op != Expr::BinaryOp::Add && op != Expr::BinaryOp::Sub)) {
    return true;
  }
  EvalValue scaled = evalMappedBinaryOp(ctx, Expr::BinaryOp::Mul, left, right);
  if (ctx.parseError) {
    return false;
  }
  right = std::move(scaled);
  return true;
}

MathParser::EvalValue MathParser::evalMappedBinaryOp(
    EvalContext& ctx,
    Expr::BinaryOp op,
    const EvalValue& left,
    const EvalValue& right) const {
  const char opChar = (op == Expr::BinaryOp::Pow) ? '^' :
                      (op == Expr::BinaryOp::Mul) ? '*' :
                      (op == Expr::BinaryOp::Div) ? '/' :
                      (op == Expr::BinaryOp::Add) ? '+' : '-';
#if SMARTMATH_TIME_VALUES
  if (rejectNumericBinaryPowWithTime(ctx, left, right, opChar, getSupportTimeValues())) {
    return makeScalar(0);
  }
#endif
  bool ok = false;
  EvalValue out = mapBinary(ctx, left, right, opChar, ok);
  if (ok) {
    return out;
  }

  if (ctx.parseError) {
    return makeScalar(0);
  }

  if (left.kind == ValueKind::Array && right.kind == ValueKind::Array && left.arr.size() != right.arr.size()) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
  } else if (op == Expr::BinaryOp::Pow) {
    ctx.fail(ParseErrorId::NumericErrorInPowerOperation);
  } else {
    ctx.fail(ParseErrorId::NumericErrorInExpression);
  }
  return makeScalar(0);
}

enum class ExactSmUIntBitwiseGate {
  OnlyWhenNotBothExactSmInt,
  WheneverBothExactSmUInt
};

inline bool applyIntBitwiseOrModulo(
    EvalContext& ctx,
    Expr::BinaryOp op,
    const EvalValue::ScalarValue& lv,
    const EvalValue::ScalarValue& rv,
    ExactSmUIntBitwiseGate gate,
    bool reportIntegerOperandError,
    EvalValue& outS) {
  const bool isModulo = (op == Expr::BinaryOp::Modulo);
  if (op == Expr::BinaryOp::ShiftLeft) {
    SmUInt aU = 0;
    SmUInt bU = 0;
    if (tryGetBothExactNonNegativeSmUIntFromScalars(lv, rv, aU, bU)) {
      if (!tryShiftLeftSmUIntExactOrMaybe(aU, bU, outS)) {
        ctx.fail(ParseErrorId::IncompatibleOperands);
        return false;
      }
      return true;
    }
  }

  const bool uintGateOpen =
      (gate == ExactSmUIntBitwiseGate::WheneverBothExactSmUInt) ||
      (!lv.hasExactSmInt() || !rv.hasExactSmInt());
  if (lv.hasExactSmUInt() && rv.hasExactSmUInt() && uintGateOpen) {
    const SmUInt aU = lv.exactUInt;
    const SmUInt bU = rv.exactUInt;
    if (isModulo) {
      if (bU == 0) {
        ctx.fail(ParseErrorId::IncompatibleOperands);
        return false;
      }
      outS = makeScalarSmUInt(aU % bU);
      return true;
    }
    if ((op == Expr::BinaryOp::ShiftLeft || op == Expr::BinaryOp::ShiftRight) && bU > static_cast<SmUInt>(kMaxShift)) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return false;
    }
    if (op == Expr::BinaryOp::ShiftLeft) {
      if (!tryShiftLeftSmUIntExactOrMaybe(aU, bU, outS)) {
        ctx.fail(ParseErrorId::IncompatibleOperands);
        return false;
      }
      return true;
    }
    if (op == Expr::BinaryOp::ShiftRight) {
      outS = makeScalarSmUInt(aU >> bU);
      return true;
    }
    if (op == Expr::BinaryOp::BitAnd) {
      outS = makeScalarSmUInt(aU & bU);
      return true;
    }
    if (op == Expr::BinaryOp::BitOr) {
      outS = makeScalarSmUInt(aU | bU);
      return true;
    }
    if (op == Expr::BinaryOp::BitXor) {
      outS = makeScalarSmUInt(aU ^ bU);
      return true;
    }
  }

  if (isModulo) {
    bool aNeg = false, bNeg = false;
    SmUInt aMag = 0, bMag = 0;
    if (tryGetExactSignMagnitudeFromScalar(lv, aNeg, aMag) && tryGetExactSignMagnitudeFromScalar(rv, bNeg, bMag)) {
      if (bMag == 0u) {
        ctx.fail(ParseErrorId::IncompatibleOperands);
        return false;
      }
      outS = makeScalarFromSignMagnitude(aNeg, aMag % bMag);
      return true;
    }
    const FloatModuloStatus floatMod = tryApplyFloatModulo(lv, rv, outS);
    if (floatMod == FloatModuloStatus::Applied) {
      return true;
    }
    if (floatMod == FloatModuloStatus::ZeroDivisor) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return false;
    }
    if (floatMod == FloatModuloStatus::NumericRange) {
      ctx.fail(ParseErrorId::NumericErrorInExpression);
      return false;
    }
    if (reportIntegerOperandError) {
      ctx.fail(ParseErrorId::ModuloIntegerOperands);
    }
    return false;
  }
  SmInt a = 0, b = 0;
  if (!tryGetSignedIntFromScalar(lv, a) || !tryGetSignedIntFromScalar(rv, b)) {
    if (reportIntegerOperandError) {
      ctx.fail(ParseErrorId::BitwiseIntegerOperands);
    }
    return false;
  }
  if ((op == Expr::BinaryOp::ShiftLeft || op == Expr::BinaryOp::ShiftRight) && (b < 0 || b > kMaxShift)) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return false;
  }
  if (op == Expr::BinaryOp::ShiftLeft) {
    outS = makeScalarShiftLeftSmInt(a, static_cast<unsigned int>(b));
    return true;
  }
  const SmInt out = (op == Expr::BinaryOp::BitAnd) ? (a & b) :
                        (op == Expr::BinaryOp::BitOr) ? (a | b) :
                        (op == Expr::BinaryOp::BitXor) ? (a ^ b) :
                                                         bitwiseShiftRightDefined(a, static_cast<unsigned int>(b));
  outS = makeScalarInt(out);
  return true;
}

MathParser::EvalValue MathParser::evalSmIntBinaryOp(
    EvalContext& ctx,
    const EvalValue& left,
    const EvalValue& right,
    Expr::BinaryOp op) const {
  const bool isModulo = (op == Expr::BinaryOp::Modulo);
  if (rejectSmIntBinaryOperands(
          ctx, getSupportTimeValues(), getSupportComplexNumbers(), left, right, isModulo)) {
    return makeScalar(0);
  }
  const auto setIntegerOperandError = [&]() {
    if (isModulo) ctx.fail(ParseErrorId::ModuloIntegerOperands);
    else ctx.fail(ParseErrorId::BitwiseIntegerOperands);
  };
  const auto applyOp = [&](const EvalValue::ScalarValue& lv, const EvalValue::ScalarValue& rv, EvalValue& outS) -> bool {
    return applyIntBitwiseOrModulo(
        ctx, op, lv, rv, ExactSmUIntBitwiseGate::WheneverBothExactSmUInt, false, outS);
  };
  if (left.kind == ValueKind::Array && right.kind == ValueKind::Array && left.arr.size() != right.arr.size()) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return makeScalar(0);
  }
  bool ok = true;
  EvalValue out = mapBinaryBroadcast(left, right, applyOp, ok);
  if (!ok && !ctx.parseError) {
    setIntegerOperandError();
    return makeScalar(0);
  }
  return out;
}

struct OsRecursionGuard {
  EvalContext& ctx;
  bool armed = false;
  explicit OsRecursionGuard(EvalContext& c) : ctx(c) {
    if (ctx.osEvalRecursion >= kMaxOsEvalRecursion) {
      ctx.failOsEvalRecursion();
      return;
    }
    ++ctx.osEvalRecursion;
    armed = true;
  }
  ~OsRecursionGuard() {
    if (armed) {
      --ctx.osEvalRecursion;
    }
  }
  OsRecursionGuard(const OsRecursionGuard&) = delete;
  OsRecursionGuard& operator=(const OsRecursionGuard&) = delete;
};

MathParser::EvalValue MathParser::evalExprScalar(
    const Expr& e,
    EvalContext& ctx,
    const std::unordered_map<std::string, EvalValue>* scopedVars) {
  // Same fixed OS-recursion ceiling as evalExpr (scalar-only programs skip evalExpr).
  OsRecursionGuard osGuard{ctx};
  if (!osGuard.armed) {
    return makeScalar(0);
  }

  EvalContext* depthCtx = nullptr;
  if (e.tag == Expr::Tag::Unary || e.tag == Expr::Tag::Binary || e.tag == Expr::Tag::Index ||
      e.tag == Expr::Tag::Slice) {
    if (ctx.evalDepth >= maxEvalDepthEffective(ctx)) {
      ctx.failMaxEvaluationDepth();
      return makeScalar(0);
    }
    ++ctx.evalDepth;
    depthCtx = &ctx;
  }
  struct EvalDepthClear {
    EvalContext* c;
    ~EvalDepthClear() {
      if (c != nullptr) {
        --c->evalDepth;
      }
    }
  } evalDepthClear{depthCtx};

  switch (e.tag) {
    case Expr::Tag::Literal:
      return e.literalValue;
    case Expr::Tag::Variable: {
      EvalValue out = makeScalar(0);
      if (!tryResolveVariableValue(e, scopedVars, out)) {
        (void)handleUnknownIdentifier(ctx, e.name, ctx.unknownVarsText);
        return makeScalar(0);
      }
      if (out.kind != ValueKind::Scalar) {
        ctx.fail(ParseErrorId::ScalarOnlyExpressionEncounteredNon);
        return makeScalar(0);
      }
      return out;
    }
    case Expr::Tag::Unary:
      return evalUnaryExpr(e, ctx, scopedVars, true);
    case Expr::Tag::PostfixPercent: {
      EvalValue v = evalExprScalar(*e.child, ctx, scopedVars);
      if (ctx.parseError) return v;
      if (!tryApplyPostfixPercent(ctx, v, getSupportTimeValues(), getSupportComplexNumbers())) {
        return makeScalar(0);
      }
      return v;
    }
    case Expr::Tag::ArrayOrParens:
      return evalExprScalar(*e.elements[0], ctx, scopedVars);
    case Expr::Tag::Binary: {
      EvalValue l = evalExprScalar(*e.left, ctx, scopedVars);
      if (ctx.parseError) return l;
      EvalValue r = evalExprScalar(*e.right, ctx, scopedVars);
      if (ctx.parseError) return r;
      switch (e.binaryOp) {
        case Expr::BinaryOp::LogicalOr:
        case Expr::BinaryOp::LogicalAnd:
          return applyLogicalAndOr(e.binaryOp, l, r);
        case Expr::BinaryOp::Modulo:
        case Expr::BinaryOp::BitAnd:
        case Expr::BinaryOp::BitOr:
        case Expr::BinaryOp::BitXor:
        case Expr::BinaryOp::ShiftLeft:
        case Expr::BinaryOp::ShiftRight: {
#if SMARTMATH_COMPLEX_NUMBERS
          if (getSupportComplexNumbers() &&
              (evalValueHasNonzeroImaginary(l) || evalValueHasNonzeroImaginary(r))) {
            ctx.fail(ParseErrorId::IncompatibleOperands);
            return makeScalar(0);
          }
#endif
          EvalValue outS;
          if (!applyIntBitwiseOrModulo(
                  ctx, e.binaryOp, l.scalarValue, r.scalarValue,
                  ExactSmUIntBitwiseGate::OnlyWhenNotBothExactSmInt, true, outS)) {
            return makeScalar(0);
          }
          return outS;
        }
        case Expr::BinaryOp::CmpLt:
        case Expr::BinaryOp::CmpGt:
        case Expr::BinaryOp::CmpLe:
        case Expr::BinaryOp::CmpGe:
        case Expr::BinaryOp::CmpEq:
        case Expr::BinaryOp::CmpNe: {
#if SMARTMATH_TIME_VALUES
          const bool lTime = scalarValueIsTime(l.scalarValue, getSupportTimeValues());
          const bool rTime = scalarValueIsTime(r.scalarValue, getSupportTimeValues());
#else
          const bool lTime = false;
          const bool rTime = false;
#endif
#if SMARTMATH_COMPLEX_NUMBERS
          const bool lIm = getSupportComplexNumbers() && scalarHasNonzeroImaginaryPart(l.scalarValue);
          const bool rIm = getSupportComplexNumbers() && scalarHasNonzeroImaginaryPart(r.scalarValue);
#else
          const bool lIm = false;
          const bool rIm = false;
#endif
          const bool orderingOp = e.binaryOp == Expr::BinaryOp::CmpLt || e.binaryOp == Expr::BinaryOp::CmpLe ||
                                  e.binaryOp == Expr::BinaryOp::CmpGt || e.binaryOp == Expr::BinaryOp::CmpGe;
          if (orderingOp && (lIm || rIm)) {
            ctx.fail(ParseErrorId::IncompatibleOperands);
            return makeScalar(0);
          }
          if ((lIm || rIm) && (lTime || rTime)) {
            ctx.fail(ParseErrorId::IncompatibleOperands);
            return makeScalar(0);
          }
          EvalValue cmpOut;
          if (!tryEvalComparisonOp(
                  ctx,
                  e.binaryOp,
                  l,
                  r,
                  cmpOut,
                  getSupportComplexNumbers(),
                  getSupportTimeValues())) {
            return makeScalar(0);
          }
          return cmpOut;
        }
        case Expr::BinaryOp::Pow:
          return evalMappedBinaryOp(ctx, e.binaryOp, l, r);
        case Expr::BinaryOp::Mul:
        case Expr::BinaryOp::Div:
        case Expr::BinaryOp::Add:
        case Expr::BinaryOp::Sub: {
          if (!tryScaleRhsByDirectPostfixPercent(
                  ctx, e.binaryOp, e.rhsIsDirectPostfixPercent, l, r)) {
            return makeScalar(0);
          }

          if (l.kind == ValueKind::Scalar && r.kind == ValueKind::Scalar) {
            const char opCh = (e.binaryOp == Expr::BinaryOp::Mul) ? '*' :
                              (e.binaryOp == Expr::BinaryOp::Div) ? '/' :
                              (e.binaryOp == Expr::BinaryOp::Add) ? '+' : '-';
            EvalValue combined;
            if (tryCombineBinaryScalars(
                    ctx,
                    opCh,
                    l.scalarValue,
                    r.scalarValue,
                    combined,
                    getSupportTimeValues(),
                    getSupportComplexNumbers())) {
              return combined;
            }
            if (!ctx.parseError) {
              ctx.fail(ParseErrorId::NumericErrorInExpression);
            }
            return makeScalar(0);
          }
          return evalMappedBinaryOp(ctx, e.binaryOp, l, r);
        }
        default:
          ctx.fail(ParseErrorId::InternalBinaryOp);
          return makeScalar(0);
      }
    }
    default:
      ctx.fail(ParseErrorId::InternalEvalError);
      return makeScalar(0);
  }
}

namespace {

struct UnevalShape {
  bool expandArgs = false;
  bool expandCountUnknown = false;
  bool isArray = false;
  std::size_t arrayLen = 0;
};

UnevalShape unevalShapeFromValue(const EvalValue& v) {
  UnevalShape s;
  s.expandArgs = v.hasExpandArgs();
  s.expandCountUnknown = v.hasExpandCountUnknown();
  if (v.kind == ValueKind::Array) {
    s.isArray = true;
    s.arrayLen = v.arr.size();
  }
  return s;
}

bool unevalFlattenCount(const UnevalShape& s, std::size_t& count) {
  if (s.expandCountUnknown) {
    return false;
  }
  count = s.isArray ? s.arrayLen : 1u;
  return true;
}

bool unevalCallArgExpandedCount(const UnevalShape& s, std::size_t& count) {
  if (!s.expandArgs) {
    count = 1u;
    return true;
  }
  if (s.expandCountUnknown) {
    return false;
  }
  if (s.isArray) {
    count = (s.arrayLen == 0u) ? 1u : s.arrayLen;
    return true;
  }
  count = 1u;
  return true;
}

UnevalShape unevalUnpackShape(const std::vector<UnevalShape>& args) {
  UnevalShape out;
  out.expandArgs = true;
  bool countUnknown = args.empty();
  std::size_t flat = 0;
  for (const UnevalShape& arg : args) {
    std::size_t n = 0;
    if (!unevalFlattenCount(arg, n)) {
      countUnknown = true;
      break;
    }
    flat += n;
  }
  if (countUnknown) {
    out.expandCountUnknown = true;
    return out;
  }
  if (args.size() == 1u) {
    if (args[0].isArray && args[0].arrayLen == 1u) {
      return out;
    }
    out.isArray = args[0].isArray;
    out.arrayLen = args[0].arrayLen;
    return out;
  }
  if (flat == 0u) {
    out.isArray = true;
    out.arrayLen = 0u;
  } else if (flat > 1u) {
    out.isArray = true;
    out.arrayLen = flat;
  }
  return out;
}

} // namespace

bool MathParser::exprMayYieldExpandArgs(
    const Expr& e,
    const std::unordered_map<std::string, EvalValue>* scopedVars) const {
  // Same sole-iif rule as Basic: evaluate only when the argument can be unpack-formed.
  switch (e.tag) {
    case Expr::Tag::Literal:
    case Expr::Tag::TypeName:
      return false;
    case Expr::Tag::Variable: {
      EvalValue resolved;
      if (tryResolveVariableValue(e, scopedVars, resolved)) {
        return true;
      }
      return !isReservedConstantIdent(e.name);
    }
    case Expr::Tag::Unary:
      return false;
    case Expr::Tag::Binary:
      return e.left ? exprMayYieldExpandArgs(*e.left, scopedVars) : false;
    case Expr::Tag::PostfixPercent:
      return e.child ? exprMayYieldExpandArgs(*e.child, scopedVars) : false;
    case Expr::Tag::ArrayOrParens:
      if (e.elements.size() != 1u || !e.elements[0]) {
        return false;
      }
      return exprMayYieldExpandArgs(*e.elements[0], scopedVars);
    case Expr::Tag::Call:
      if (e.builtinFunctionId == BuiltinFunctionId::Unpack ||
          e.builtinFunctionId == BuiltinFunctionId::Iif) {
        return true;
      }
      if (e.builtinFunctionId != BuiltinFunctionId::Count) {
        return false;
      }
      return true;
    case Expr::Tag::Index:
    case Expr::Tag::Slice:
    case Expr::Tag::FunctionRef:
      return true;
    default:
      return true;
  }
}

bool MathParser::checkUnevaluatedCallShapes(
    EvalContext& ctx,
    const Expr& e,
    const std::unordered_map<std::string, EvalValue>* scopedVars,
    const bool rootIsIifArm) const {
  // Explicit heap stack: an unevaluated iif arm can be a deep tower (/analyze, host stack).
  // Soft-cap slots mirror Basic unselected-arm EXPR nest charging.
  struct Item {
    const Expr* expr = nullptr;
    bool childrenDone = false;
    bool chargedDepth = false;
    bool insideIifArm = false;
  };
  const auto countsTowardUnevalDepth = [](const Expr& node) -> bool {
    if (node.tag == Expr::Tag::Unary && node.child) {
      return true;
    }
    if (node.tag == Expr::Tag::Index && node.left && node.right) {
      return true;
    }
    if (node.tag == Expr::Tag::Call && !node.elements.empty()) {
      return true;
    }
    return false;
  };
  const int savedDepth = ctx.evalDepth;
  std::vector<Item> stack;
  std::unordered_map<const Expr*, UnevalShape> shapes;
  stack.push_back(Item{&e, false, false, rootIsIifArm});
  const auto childShape = [&](const Expr* child) -> UnevalShape {
    if (child == nullptr) {
      return UnevalShape{};
    }
    const auto it = shapes.find(child);
    return (it == shapes.end()) ? UnevalShape{} : it->second;
  };
  const auto knownExpandedArgc = [&](const Expr& call, std::size_t& argc) -> bool {
    argc = 0;
    for (const auto& ch : call.elements) {
      std::size_t n = 0;
      if (!unevalCallArgExpandedCount(childShape(ch.get()), n)) {
        return false;
      }
      argc += n;
    }
    return true;
  };
  while (!stack.empty()) {
    Item& top = stack.back();
    const Expr* cur = top.expr;
    if (!top.childrenDone) {
      top.childrenDone = true;
      if (countsTowardUnevalDepth(*cur)) {
        if (ctx.evalDepth >= maxEvalDepthEffective(ctx)) {
          ctx.failMaxEvaluationDepth();
          ctx.evalDepth = savedDepth;
          return false;
        }
        ++ctx.evalDepth;
        top.chargedDepth = true;
      }
      const bool iifArms =
          cur->tag == Expr::Tag::Call && cur->builtinFunctionId == BuiltinFunctionId::Iif &&
          cur->elements.size() == 3u;
      // Copy before push_back: a later reallocation would dangle `top`.
      const bool insideIifArm = top.insideIifArm;
      for (std::size_t ci = cur->elements.size(); ci-- > 0;) {
        if (cur->elements[ci]) {
          const bool childInArm = insideIifArm || (iifArms && ci > 0u);
          stack.push_back(Item{cur->elements[ci].get(), false, false, childInArm});
        }
      }
      if (cur->right) {
        stack.push_back(Item{cur->right.get(), false, false, insideIifArm});
      }
      if (cur->left) {
        stack.push_back(Item{cur->left.get(), false, false, insideIifArm});
      }
      if (cur->child) {
        stack.push_back(Item{cur->child.get(), false, false, insideIifArm});
      }
      continue;
    }
    UnevalShape shape;
    if (cur->tag == Expr::Tag::Variable) {
      EvalValue resolved;
      if (tryResolveVariableValue(*cur, scopedVars, resolved)) {
        shape = unevalShapeFromValue(resolved);
      } else if (!isReservedConstantIdent(cur->name)) {
        shape.expandCountUnknown = true;
      }
    } else if (cur->tag == Expr::Tag::Unary && cur->unaryOp == '+' && cur->child) {
      shape = childShape(cur->child.get());
    } else if (cur->tag == Expr::Tag::ArrayOrParens) {
      if (cur->elements.size() == 1u && cur->elements[0]) {
        shape = childShape(cur->elements[0].get());
      } else {
        shape.isArray = true;
        bool flatKnown = true;
        std::size_t flat = 0;
        for (const auto& ch : cur->elements) {
          std::size_t n = 0;
          if (!ch || !unevalFlattenCount(childShape(ch.get()), n)) {
            flatKnown = false;
            break;
          }
          flat += n;
        }
        if (!flatKnown) {
          shape.expandCountUnknown = true;
        } else {
          shape.arrayLen = flat;
        }
      }
    } else if (cur->tag == Expr::Tag::Call && cur->builtinFunctionId == BuiltinFunctionId::Unpack) {
      std::vector<UnevalShape> argShapes;
      argShapes.reserve(cur->elements.size());
      for (const auto& ch : cur->elements) {
        argShapes.push_back(childShape(ch.get()));
      }
      shape = unevalUnpackShape(argShapes);
    } else if (cur->tag == Expr::Tag::Call && cur->builtinFunctionId == BuiltinFunctionId::Iif) {
      if (cur->elements.size() == 3u) {
        const UnevalShape trueArm = childShape(cur->elements[1].get());
        const UnevalShape falseArm = childShape(cur->elements[2].get());
        if (trueArm.expandArgs || falseArm.expandArgs || trueArm.expandCountUnknown ||
            falseArm.expandCountUnknown) {
          shape.expandArgs = true;
          shape.expandCountUnknown = true;
        }
      }
    }
    std::size_t expandedArgc = cur->elements.size();
    const bool argcKnown =
        (cur->tag != Expr::Tag::Call) || knownExpandedArgc(*cur, expandedArgc);
    const bool charged = top.chargedDepth;
    const bool insideIifArm = top.insideIifArm;
    stack.pop_back();
    if (charged) {
      --ctx.evalDepth;
    }
    if (ctx.parseError) {
      ctx.evalDepth = savedDepth;
      return false;
    }
    shapes[cur] = shape;
    if (cur->tag != Expr::Tag::Call) {
      continue;
    }
    if (insideIifArm && cur->builtinFunctionId != BuiltinFunctionId::Iif) {
      continue;
    }
    if (cur->builtinFunctionId == BuiltinFunctionId::Iif) {
      if (cur->elements.size() == 1u) {
        const UnevalShape sole = childShape(cur->elements[0].get());
        if (sole.expandCountUnknown) {
          continue;
        }
        std::size_t soleCount = 1u;
        if (unevalCallArgExpandedCount(sole, soleCount)) {
          if (soleCount != 3u &&
              !validateCallArity(ctx, getFunctionName(BuiltinFunctionId::Iif), 3, 3, soleCount)) {
            ctx.evalDepth = savedDepth;
            return false;
          }
        } else if (!sole.expandArgs &&
                   !validateCallArity(ctx, getFunctionName(BuiltinFunctionId::Iif), 3, 3, 1)) {
          ctx.evalDepth = savedDepth;
          return false;
        }
        continue;
      }
      if (!validateCallArity(
              ctx, getFunctionName(BuiltinFunctionId::Iif), 3, 3, cur->elements.size())) {
        ctx.evalDepth = savedDepth;
        return false;
      }
      continue;
    }
    if (!argcKnown) {
      continue;
    }
    if (cur->builtinFunctionId != BuiltinFunctionId::Count) {
      uint8_t minArgs = 0;
      uint8_t maxArgs = 0;
      if (!getBuiltinArity(cur->builtinFunctionId, minArgs, maxArgs)) {
        continue;
      }
      if (!validateCallArity(
              ctx, getFunctionName(cur->builtinFunctionId), minArgs, maxArgs, expandedArgc)) {
        ctx.evalDepth = savedDepth;
        return false;
      }
      continue;
    }
    std::size_t expectedArity = 0;
    bool foundUdf = false;
    if (const UserFunction* uf = findUserFunction(cur->name)) {
      expectedArity = uf->params.size();
      foundUdf = true;
    } else if (ctx.compilingUserFunctionParams) {
      const auto it = ctx.compilingUserFunctionParams->find(cur->name);
      if (it != ctx.compilingUserFunctionParams->end()) {
        expectedArity = it->second.size();
        foundUdf = true;
      }
    }
    if (!foundUdf) {
      continue;
    }
    if (expectedArity != expandedArgc) {
      pointParseCursorAtName(ctx, cur->name);
      ctx.failCall(CallErrorId::ExactCount, cur->name, expectedArity, expandedArgc);
      ctx.evalDepth = savedDepth;
      return false;
    }
  }
  ctx.evalDepth = savedDepth;
  return !ctx.parseError;
}

static bool tryUnwrapSingleExpandArg(EvalContext& ctx, EvalValue& value, const std::string& fnName) {
  if (!value.hasExpandArgs()) {
    return true;
  }
  const std::size_t nItems = (value.kind == ValueKind::Array) ? value.arr.size() : 1u;
  if (nItems != 1u) {
    ctx.failCall(CallErrorId::ExactCount, fnName, 2, nItems + 1u);
    return false;
  }
  if (value.kind == ValueKind::Array) {
    value = scalarFromArrayAt(value, 0);
  }
  return true;
}

MathParser::EvalValue MathParser::evalIsInstance(
    EvalContext& ctx,
    const Expr& e,
    const std::unordered_map<std::string, EvalValue>* scopedVars) {
  if (e.elements.size() != 2 || !e.elements[0] || !e.elements[1] ||
      e.elements[1]->tag != Expr::Tag::TypeName) {
    ctx.fail(ParseErrorId::InternalEvalError);
    return makeScalar(0);
  }
  EvalValue value = evalExpr(*e.elements[0], ctx, scopedVars);
  if (ctx.parseError) {
    return value;
  }
  if (!tryUnwrapSingleExpandArg(ctx, value, getFunctionName(BuiltinFunctionId::IsInstance))) {
    return makeScalar(0);
  }
  const bool match = valueIsInstanceOfType(
      value, e.elements[1]->name, getSupportComplexNumbers(), getSupportTimeValues());
  return makeScalarInt(match ? 1 : 0);
}

static bool exprContinuesNestSpine(const smartmath_internal::Expr& e) {
  // Size-1 ArrayOrParens is transparent (parse usually unwraps; residual wrappers still spine).
  if (e.tag == smartmath_internal::Expr::Tag::ArrayOrParens && e.elements.size() == 1U && e.elements[0]) {
    return exprContinuesNestSpine(*e.elements[0]);
  }
  if (e.tag == smartmath_internal::Expr::Tag::Unary && e.child) {
    return true;
  }
  if (e.tag == smartmath_internal::Expr::Tag::Index && e.left && e.right) {
    return true;
  }
  if (e.tag == smartmath_internal::Expr::Tag::Call && !e.elements.empty() && e.elements[0]) {
    return true;
  }
  return false;
}

static bool exprUsesNestSpine(const smartmath_internal::Expr& e) {
  if (e.tag == smartmath_internal::Expr::Tag::Unary && e.child) {
    return true;
  }
  if (e.tag == smartmath_internal::Expr::Tag::Index && e.left && e.right) {
    return true;
  }
  if (e.tag != smartmath_internal::Expr::Tag::Call || e.elements.empty() || !e.elements[0]) {
    return false;
  }
  if (e.builtinFunctionId == BuiltinFunctionId::Iif) {
    return e.elements.size() == 1 || e.elements.size() == 3;
  }
  if (e.elements.size() == 1) {
    return true;
  }
  if (e.builtinFunctionId == BuiltinFunctionId::IsInstance) {
    return false;
  }
  return e.builtinFunctionId == BuiltinFunctionId::Unpack || exprContinuesNestSpine(*e.elements[0]);
}

static bool tryClassifyIndexValue(EvalContext& ctx, const EvalValue& idxv, SmInt& idx) {
  if (idxv.kind != ValueKind::Scalar) {
    ctx.fail(ParseErrorId::ArrayIndexMustBeScalar);
    return false;
  }
  const ArrayIndexIntKind idxKind = classifyArrayIndexInt(idxv.scalarValue, idx);
  if (idxKind != ArrayIndexIntKind::Ok) {
    ctx.fail(idxKind == ArrayIndexIntKind::OutOfSignedRange
                 ? ParseErrorId::ArrayIndexOutOfRange
                 : ParseErrorId::ArrayIndexMustBeInteger);
    return false;
  }
  return true;
}

static bool tryResolveIndexedArray(EvalContext& ctx, const EvalValue& base, SmInt idx, SmInt& realIdx) {
  if (base.kind != ValueKind::Array) {
    ctx.fail(ParseErrorId::IndexingRequiresArray);
    return false;
  }
  if (!tryResolveArrayIndex(static_cast<SmInt>(base.arr.size()), idx, realIdx)) {
    ctx.fail(ParseErrorId::ArrayIndexOutOfRange);
    return false;
  }
  return true;
}

static bool tryResolveIndexValue(
    EvalContext& ctx, const EvalValue& base, const EvalValue& idxv, EvalValue& out) {
  SmInt idx = 0;
  if (!tryClassifyIndexValue(ctx, idxv, idx)) {
    return false;
  }
  SmInt realIdx = 0;
  if (!tryResolveIndexedArray(ctx, base, idx, realIdx)) {
    return false;
  }
  out = scalarFromArrayAt(base, static_cast<std::size_t>(realIdx));
  return true;
}

bool MathParser::snapshotIndexBase(
    const Expr& indexNode,
    EvalContext& ctx,
    const std::unordered_map<std::string, EvalValue>* scopedVars,
    EvalValue& baseStore) {
  // Snapshot a variable base before evaluating the index. A UDF/assign in the index
  // can insert into variables_ and rehash; never keep a map/boundVariable pointer across
  // that eval (and do not re-use boundVariable afterward).
  if (indexNode.left->tag == Expr::Tag::Variable) {
    if (scopedVars != nullptr) {
      const auto it = scopedVars->find(indexNode.left->name);
      if (it != scopedVars->end()) {
        baseStore = it->second;
        return true;
      }
    }
    if (indexNode.left->boundVariable != nullptr) {
      baseStore = *indexNode.left->boundVariable;
      return true;
    }
    const auto it = variables_.find(indexNode.left->name);
    if (it != variables_.end()) {
      baseStore = it->second;
      return true;
    }
  }
  baseStore = evalExpr(*indexNode.left, ctx, scopedVars);
  return !ctx.parseError;
}

MathParser::EvalValue MathParser::evalNestSpine(
    const Expr& root,
    EvalContext& ctx,
    const std::unordered_map<std::string, EvalValue>* scopedVars) {
  // Unary, Call, iif, and index towers share one heap walk. Nested extra-arg and
  // iif-condition spines stay on a resume stack so unpack(1, iif(...), 20) cannot
  // OS-recurse. User-function calls are not charged here: evalUserFunctionCall
  // already counts them, so f(x)=abs(g(x)) stays one soft-cap slot per hop.
  const int savedDepth = ctx.evalDepth;
  int localDepth = savedDepth;
  const auto charge = [&]() -> bool {
    if (localDepth >= maxEvalDepthEffective(ctx)) {
      ctx.failMaxEvaluationDepth();
      return false;
    }
    ++localDepth;
    return true;
  };
  const auto restoreDepth = [&]() { ctx.evalDepth = savedDepth; };

  struct SpineStep {
    const Expr* node = nullptr;
    bool indexBaseReady = false;
    EvalValue indexBase;
  };
  enum class ResumeKind { IifCond, FlatCallArg, ExtraCallArg };
  enum class UnwindStatus { Finished, Nested, Error };
  struct Resume {
    ResumeKind kind = ResumeKind::FlatCallArg;
    const Expr* node = nullptr;
    std::size_t argIndex = 0;
    std::size_t unwindIndex = 0;
    int localDepth = 0;
    std::vector<EvalValue> args;
    std::vector<SpineStep> steps;
  };

  std::vector<SpineStep> steps;
  std::vector<Resume> resumes;
  const Expr* cur = &root;
  EvalValue spineValue;
  bool haveSpineValue = false;
  EvalValue v;
  bool failed = false;

  const auto failInternal = [&]() {
    ctx.fail(ParseErrorId::InternalEvalError);
    failed = true;
  };

  const auto startNested = [&](Resume resume, const Expr& nested) {
    resume.steps = std::move(steps);
    resume.localDepth = localDepth;
    resumes.push_back(std::move(resume));
    steps.clear();
    cur = &nested;
    haveSpineValue = false;
    ctx.evalDepth = localDepth;
  };

  const auto applyOneArgIif = [&](EvalValue packed) -> bool {
    std::vector<EvalValue> args;
    args.push_back(std::move(packed));
    normalizeCallArgs(args);
    if (args.size() != 3) {
      ctx.failCall(CallErrorId::ExactCount, getFunctionName(BuiltinFunctionId::Iif), 3, args.size());
      return false;
    }
    v = isTruthy(args[0]) ? std::move(args[1]) : std::move(args[2]);
    return true;
  };

  const auto continueWalkAfterIifCond = [&](const Expr& iifNode, const EvalValue& cond) -> bool {
    const bool takeTrue = isTruthy(cond);
    const Expr& other = takeTrue ? *iifNode.elements[2] : *iifNode.elements[1];
    const Expr& selected = takeTrue ? *iifNode.elements[1] : *iifNode.elements[2];
    if (!checkUnevaluatedCallShapes(ctx, other, scopedVars, true)) {
      return false;
    }
    cur = &selected;
    haveSpineValue = false;
    return true;
  };

  const auto finishRemainingArgs = [&](Resume& resume) -> UnwindStatus {
    while (resume.argIndex < resume.node->elements.size()) {
      if (!resume.node->elements[resume.argIndex]) {
        failInternal();
        return UnwindStatus::Error;
      }
      if (exprUsesNestSpine(*resume.node->elements[resume.argIndex])) {
        const Expr& nested = *resume.node->elements[resume.argIndex];
        startNested(std::move(resume), nested);
        return UnwindStatus::Nested;
      }
      resume.args.emplace_back(evalExpr(*resume.node->elements[resume.argIndex], ctx, scopedVars));
      if (ctx.parseError) {
        return UnwindStatus::Error;
      }
      ++resume.argIndex;
    }
    const bool userCall = (resume.node->builtinFunctionId == BuiltinFunctionId::Count);
    ctx.evalDepth = userCall ? savedDepth : localDepth;
    v = evalFunctionCall(
        ctx, resume.node->name, std::move(resume.args), resume.node->builtinFunctionId, scopedVars);
    if (ctx.parseError) {
      return UnwindStatus::Error;
    }
    return UnwindStatus::Finished;
  };

  const auto unwindFrom = [&](std::size_t fromIndex) -> UnwindStatus {
    std::size_t unwindIndex = fromIndex;
    while (unwindIndex > 0) {
      --unwindIndex;
      const SpineStep& stepSlot = steps[unwindIndex];
      const Expr* step = stepSlot.node;
      if (step == nullptr) {
        failInternal();
        return UnwindStatus::Error;
      }
      if (step->tag == Expr::Tag::Unary) {
        if (!applyUnaryOpToValue(ctx, step->unaryOp, v)) {
          return UnwindStatus::Error;
        }
        continue;
      }
      if (step->tag == Expr::Tag::Call && step->builtinFunctionId == BuiltinFunctionId::Iif &&
          step->elements.size() == 1) {
        if (!applyOneArgIif(std::move(v))) {
          return UnwindStatus::Error;
        }
        continue;
      }
      if (step->tag == Expr::Tag::Call) {
        const bool userCall = (step->builtinFunctionId == BuiltinFunctionId::Count);
        ctx.evalDepth = userCall ? savedDepth : localDepth;
        Resume resume;
        resume.kind = ResumeKind::ExtraCallArg;
        resume.node = step;
        resume.argIndex = 1;
        resume.unwindIndex = unwindIndex;
        resume.args.reserve(step->elements.size());
        resume.args.push_back(std::move(v));
        const UnwindStatus argStatus = finishRemainingArgs(resume);
        if (argStatus != UnwindStatus::Finished) {
          return argStatus;
        }
        continue;
      }
      ctx.evalDepth = localDepth;
      EvalValue baseStore = stepSlot.indexBase;
      if (!stepSlot.indexBaseReady) {
        baseStore = evalExpr(*step->left, ctx, scopedVars);
        if (ctx.parseError) {
          return UnwindStatus::Error;
        }
      }
      if (evalHasUnknownNames(ctx)) {
        return UnwindStatus::Error;
      }
      if (!tryResolveIndexValue(ctx, baseStore, v, v)) {
        return UnwindStatus::Error;
      }
    }
    return UnwindStatus::Finished;
  };

  for (;;) {
    while (cur != nullptr) {
      if (cur->tag == Expr::Tag::Unary && cur->child) {
        if (!charge()) {
          restoreDepth();
          return makeScalar(0);
        }
        steps.push_back(SpineStep{cur, false, {}});
        const Expr* next = cur->child.get();
        if (next == nullptr) {
          restoreDepth();
          ctx.fail(ParseErrorId::InternalEvalError);
          return makeScalar(0);
        }
        cur = next;
        continue;
      }
      if (cur->tag == Expr::Tag::Call && cur->builtinFunctionId == BuiltinFunctionId::Iif &&
          cur->elements.size() == 1 && cur->elements[0]) {
        if (!charge()) {
          restoreDepth();
          return makeScalar(0);
        }
        if (!exprMayYieldExpandArgs(*cur->elements[0], scopedVars)) {
          ctx.failCall(CallErrorId::ExactCount, getFunctionName(BuiltinFunctionId::Iif), 3, 1);
          restoreDepth();
          return makeScalar(0);
        }
        steps.push_back(SpineStep{cur, false, {}});
        cur = cur->elements[0].get();
        continue;
      }
      if (cur->tag == Expr::Tag::Call && cur->builtinFunctionId == BuiltinFunctionId::Iif &&
          cur->elements.size() == 3 && cur->elements[0] && cur->elements[1] && cur->elements[2]) {
        if (!charge()) {
          restoreDepth();
          return makeScalar(0);
        }
        ctx.evalDepth = localDepth;
        if (exprUsesNestSpine(*cur->elements[0])) {
          Resume resume;
          resume.kind = ResumeKind::IifCond;
          resume.node = cur;
          startNested(std::move(resume), *cur->elements[0]);
          continue;
        }
        EvalValue cond = evalExpr(*cur->elements[0], ctx, scopedVars);
        if (ctx.parseError) {
          restoreDepth();
          return cond;
        }
        if (!continueWalkAfterIifCond(*cur, cond)) {
          restoreDepth();
          return makeScalar(0);
        }
        continue;
      }
      // Single-arg Calls, or multi-arg Calls whose first arg continues a nest spine
      // (e.g. pow(pow(...), c)). iif is handled above. isinstance stays on evalExpr.
      if (cur->tag == Expr::Tag::Call && !cur->elements.empty() && cur->elements[0] &&
          !(cur->builtinFunctionId == BuiltinFunctionId::Iif) &&
          !(cur->builtinFunctionId == BuiltinFunctionId::IsInstance) &&
          (cur->elements.size() == 1 || exprContinuesNestSpine(*cur->elements[0]))) {
        const bool userCall = (cur->builtinFunctionId == BuiltinFunctionId::Count);
        if (!userCall && !charge()) {
          restoreDepth();
          return makeScalar(0);
        }
        steps.push_back(SpineStep{cur, false, {}});
        const Expr* next = cur->elements[0].get();
        if (next == nullptr) {
          restoreDepth();
          ctx.fail(ParseErrorId::InternalEvalError);
          return makeScalar(0);
        }
        cur = next;
        continue;
      }
      // Multi-arg Calls whose first arg is not a spine still heap-evaluate every argument
      // so unpack(1, iif(...), 20) does not OS-recurse through nested iif.
      if (cur->tag == Expr::Tag::Call && cur->elements.size() >= 2 &&
          !(cur->builtinFunctionId == BuiltinFunctionId::Iif) &&
          !(cur->builtinFunctionId == BuiltinFunctionId::IsInstance)) {
        const bool userCall = (cur->builtinFunctionId == BuiltinFunctionId::Count);
        if (!userCall && !charge()) {
          restoreDepth();
          return makeScalar(0);
        }
        ctx.evalDepth = userCall ? savedDepth : localDepth;
        Resume resume;
        resume.kind = ResumeKind::FlatCallArg;
        resume.node = cur;
        resume.args.reserve(cur->elements.size());
        const UnwindStatus argStatus = finishRemainingArgs(resume);
        if (argStatus == UnwindStatus::Error) {
          restoreDepth();
          return makeScalar(0);
        }
        if (argStatus == UnwindStatus::Nested) {
          continue;
        }
        spineValue = std::move(v);
        haveSpineValue = true;
        break;
      }
      if (cur->tag == Expr::Tag::Index && cur->left && cur->right) {
        if (!charge()) {
          restoreDepth();
          return makeScalar(0);
        }
        SpineStep indexStep;
        indexStep.node = cur;
        ctx.evalDepth = localDepth;
        if (!snapshotIndexBase(*cur, ctx, scopedVars, indexStep.indexBase)) {
          restoreDepth();
          return makeScalar(0);
        }
        indexStep.indexBaseReady = true;
        steps.push_back(std::move(indexStep));
        const Expr* next = cur->right.get();
        if (next == nullptr) {
          restoreDepth();
          ctx.fail(ParseErrorId::InternalEvalError);
          return makeScalar(0);
        }
        cur = next;
        continue;
      }
      break;
    }

    if (cur == nullptr && !haveSpineValue) {
      restoreDepth();
      ctx.fail(ParseErrorId::InternalEvalError);
      return makeScalar(0);
    }
    ctx.evalDepth = localDepth;
    v = haveSpineValue ? spineValue : evalExpr(*cur, ctx, scopedVars);
    if (ctx.parseError) {
      restoreDepth();
      return v;
    }

    const UnwindStatus walked = unwindFrom(steps.size());
    if (walked == UnwindStatus::Error || failed) {
      restoreDepth();
      return makeScalar(0);
    }
    if (walked == UnwindStatus::Nested) {
      continue;
    }

    bool restartWalk = false;
    while (!resumes.empty()) {
      Resume resume = std::move(resumes.back());
      resumes.pop_back();
      steps = std::move(resume.steps);
      localDepth = resume.localDepth;
      ctx.evalDepth = localDepth;
      if (resume.node == nullptr) {
        restoreDepth();
        ctx.fail(ParseErrorId::InternalEvalError);
        return makeScalar(0);
      }
      if (resume.kind == ResumeKind::IifCond) {
        if (resume.node->elements.size() != 3 || !resume.node->elements[1] || !resume.node->elements[2]) {
          restoreDepth();
          ctx.fail(ParseErrorId::InternalEvalError);
          return makeScalar(0);
        }
        if (!continueWalkAfterIifCond(*resume.node, v)) {
          restoreDepth();
          return makeScalar(0);
        }
        restartWalk = true;
        break;
      }
      resume.args.push_back(std::move(v));
      ++resume.argIndex;
      const UnwindStatus argStatus = finishRemainingArgs(resume);
      if (argStatus == UnwindStatus::Error || failed) {
        restoreDepth();
        return makeScalar(0);
      }
      if (argStatus == UnwindStatus::Nested) {
        restartWalk = true;
        break;
      }
      const std::size_t continueUnwind =
          (resume.kind == ResumeKind::ExtraCallArg) ? resume.unwindIndex : steps.size();
      const UnwindStatus unwound = unwindFrom(continueUnwind);
      if (unwound == UnwindStatus::Error || failed) {
        restoreDepth();
        return makeScalar(0);
      }
      if (unwound == UnwindStatus::Nested) {
        restartWalk = true;
        break;
      }
    }
    if (restartWalk) {
      continue;
    }
    restoreDepth();
    return v;
  }
}

MathParser::EvalValue MathParser::evalExpr(
    const Expr& e,
    EvalContext& ctx,
    const std::unordered_map<std::string, EvalValue>* scopedVars) {
  // Fixed OS-recursion ceiling (independent of soft-cap override).
  OsRecursionGuard osGuard{ctx};
  if (!osGuard.armed) {
    return makeScalar(0);
  }

  if (exprUsesNestSpine(e)) {
    return evalNestSpine(e, ctx, scopedVars);
  }
  // Soft-cap for residual recursive AST walks (``**`` spines, flat left-assoc chains).
  const bool countsTowardEvalDepth = e.tag == Expr::Tag::Unary || e.tag == Expr::Tag::Binary ||
                                     e.tag == Expr::Tag::Index || e.tag == Expr::Tag::Slice;
  EvalContext* depthCtx = nullptr;
  if (countsTowardEvalDepth) {
    if (ctx.evalDepth >= maxEvalDepthEffective(ctx)) {
      ctx.failMaxEvaluationDepth();
      return makeScalar(0);
    }
    ++ctx.evalDepth;
    depthCtx = &ctx;
  }
  struct EvalDepthClear {
    EvalContext* c;
    ~EvalDepthClear() {
      if (c != nullptr) {
        --c->evalDepth;
      }
    }
  } evalDepthClear{depthCtx};

  switch (e.tag) {
    case Expr::Tag::Literal:
      return e.literalValue;
    case Expr::Tag::Variable: {
      EvalValue out = makeScalar(0);
      if (tryResolveVariableValue(e, scopedVars, out)) {
        return out;
      }
      (void)handleUnknownIdentifier(ctx, e.name, ctx.unknownVarsText);
      return makeScalar(0);
    }
    case Expr::Tag::FunctionRef: {
      EvalValue out;
      out.kind = ValueKind::FunctionRef;
      out.funcRefName = e.name;
      out.unaryFuncErrorCol = e.unaryFuncErrorCol;
      out.unaryFuncBodyErrorCol = e.unaryFuncBodyErrorCol;
      return out;
    }
    case Expr::Tag::Unary:
      return evalUnaryExpr(e, ctx, scopedVars, false);
    case Expr::Tag::PostfixPercent: {
      EvalValue v = evalExpr(*e.child, ctx, scopedVars);
      if (ctx.parseError) {
        return v;
      }
      if (v.kind != ValueKind::Scalar) {
        ctx.fail(ParseErrorId::PercentageRequiresScalarValue);
        return makeScalar(0);
      }
      if (!tryApplyPostfixPercent(ctx, v, getSupportTimeValues(), getSupportComplexNumbers())) {
        return makeScalar(0);
      }
      return v;
    }
    case Expr::Tag::ArrayOrParens: {
      std::vector<EvalValue> flatVals;
      flatVals.reserve(e.elements.size());
      for (const auto& ch : e.elements) {
        EvalValue a = evalExpr(*ch, ctx, scopedVars);
        if (ctx.parseError) {
          return makeScalar(0);
        }
        if (a.kind == ValueKind::Scalar) {
          flatVals.emplace_back(std::move(a));
        } else {
          if (a.arr.empty()) {
            continue;
          }
          for (const auto& item : a.arr) {
            flatVals.emplace_back(scalarFromScalarValue(item));
          }
        }
      }
      if (flatVals.empty()) {
        return makeArrayFromScalars({});
      }
#if SMARTMATH_TIME_VALUES
      bool anyTimeArr = false;
      bool anyNonTimeArr = false;
      for (const auto& fv : flatVals) {
        if (fv.kind != ValueKind::Scalar) {
          continue;
        }
        if (scalarValueIsTime(fv.scalarValue, getSupportTimeValues())) {
          anyTimeArr = true;
        } else {
          anyNonTimeArr = true;
        }
      }
      if (anyTimeArr && anyNonTimeArr) {
        ctx.fail(constructTimeArrayMixedError("array literal", false));
        return makeScalar(0);
      }
#endif
      return makeArrayFromScalars(flatVals);
    }
    case Expr::Tag::Call: {
      if (e.builtinFunctionId == BuiltinFunctionId::Iif) {
        // 1-arg and 3-arg iif already took evalNestSpine.
        ctx.failCall(CallErrorId::ExactCount, getFunctionName(BuiltinFunctionId::Iif), 3, e.elements.size());
        return makeScalar(0);
      }
      if (e.builtinFunctionId == BuiltinFunctionId::IsInstance) {
        return evalIsInstance(ctx, e, scopedVars);
      }
      std::vector<EvalValue> args;
      args.reserve(e.elements.size());
      for (const auto& ch : e.elements) {
        args.emplace_back(ch && exprUsesNestSpine(*ch) ? evalNestSpine(*ch, ctx, scopedVars)
                                                       : evalExpr(*ch, ctx, scopedVars));
        if (ctx.parseError) {
          return makeScalar(0);
        }
      }
      return evalFunctionCall(ctx, e.name, std::move(args), e.builtinFunctionId, scopedVars);
    }
    case Expr::Tag::Index: {
      EvalValue baseStore;
      if (!snapshotIndexBase(e, ctx, scopedVars, baseStore)) {
        return baseStore;
      }
      EvalValue idxv = evalExpr(*e.right, ctx, scopedVars);
      if (ctx.parseError) return idxv;
      const EvalValue& base = baseStore;
      if (evalHasUnknownNames(ctx)) {
        return makeScalar(0);
      }
      EvalValue indexed;
      if (!tryResolveIndexValue(ctx, base, idxv, indexed)) {
        return makeScalar(0);
      }
      return indexed;
    }
    case Expr::Tag::Slice: {
      EvalValue base = evalExpr(*e.left, ctx, scopedVars);
      if (ctx.parseError) return base;

      SliceBoundValues bounds;
      if (!tryEvalSliceBounds(ctx, e, scopedVars, bounds)) {
        return makeScalar(0);
      }
      if (evalHasUnknownNames(ctx)) {
        return makeScalar(0);
      }
      if (base.kind != ValueKind::Array) {
        ctx.fail(ParseErrorId::IndexingRequiresArray);
        return makeScalar(0);
      }

      const SmInt length = static_cast<SmInt>(base.arr.size());
      SmInt normStart = 0;
      SmInt normStop = 0;
      normalizePythonSliceBounds(
          length, bounds.hasStart, bounds.startIdx, bounds.hasStop, bounds.stopIdx, bounds.stepIdx,
          normStart, normStop);
      const SmInt outCount = estimateSliceItemCount(normStart, normStop, bounds.stepIdx);
      if (outCount <= 0) {
        return makeArrayFromScalars({});
      }
      EvalValue sliced;
      sliced.kind = ValueKind::Array;
      sliced.scalarValue.scalarKind = ScalarKind::SmFloatingPoint;
      sliced.arr.resize(static_cast<std::size_t>(outCount));
      SmInt cur = normStart;
      for (SmInt i = 0; i < outCount; ++i) {
        sliced.arr[static_cast<std::size_t>(i)] = base.arr[static_cast<std::size_t>(cur)];
        if (i + 1 < outCount) {
          cur += bounds.stepIdx;
        }
      }
      return sliced;
    }
    case Expr::Tag::Binary:
      return evalExprBinary(e, ctx, scopedVars);
    default:
      break;
  }
  ctx.fail(ParseErrorId::InternalEvalError);
  return makeScalar(0);
}
MathParser::EvalValue MathParser::evalExprBinary(
    const Expr& e,
    EvalContext& ctx,
    const std::unordered_map<std::string, EvalValue>* scopedVars) {
      enum class BinaryEvalStatus {
        Ok,
        LeftError,
        RightError
      };
      const auto evalBinaryOperands = [&](EvalValue& leftOut, EvalValue& rightOut) -> BinaryEvalStatus {
        leftOut = evalExpr(*e.left, ctx, scopedVars);
        if (ctx.parseError) {
          return BinaryEvalStatus::LeftError;
        }
        rightOut = evalExpr(*e.right, ctx, scopedVars);
        return ctx.parseError ? BinaryEvalStatus::RightError : BinaryEvalStatus::Ok;
      };
      if (e.binaryOp == Expr::BinaryOp::LogicalOr || e.binaryOp == Expr::BinaryOp::LogicalAnd) {
        EvalValue l = makeScalar(0), r = makeScalar(0);
        const BinaryEvalStatus evalStatus = evalBinaryOperands(l, r);
        if (evalStatus != BinaryEvalStatus::Ok) {
          return (evalStatus == BinaryEvalStatus::LeftError) ? l : r;
        }
        return applyLogicalAndOr(e.binaryOp, l, r);
      }
      if (e.binaryOp == Expr::BinaryOp::Modulo || e.binaryOp == Expr::BinaryOp::BitAnd ||
          e.binaryOp == Expr::BinaryOp::BitOr || e.binaryOp == Expr::BinaryOp::BitXor ||
          e.binaryOp == Expr::BinaryOp::ShiftLeft || e.binaryOp == Expr::BinaryOp::ShiftRight) {
        EvalValue l = makeScalar(0), r = makeScalar(0);
        if (evalBinaryOperands(l, r) != BinaryEvalStatus::Ok) {
          return makeScalar(0);
        }
        return evalSmIntBinaryOp(ctx, l, r, e.binaryOp);
      }
      if (isComparisonBinaryOp(e.binaryOp)) {
        EvalValue l = evalExpr(*e.left, ctx, scopedVars);
        if (ctx.parseError) return makeScalar(0);
        EvalValue r = evalExpr(*e.right, ctx, scopedVars);
        if (ctx.parseError) return makeScalar(0);
#if SMARTMATH_COMPLEX_NUMBERS
        if (getSupportComplexNumbers()) {
          const bool orderingOp = e.binaryOp == Expr::BinaryOp::CmpLt || e.binaryOp == Expr::BinaryOp::CmpLe ||
                                  e.binaryOp == Expr::BinaryOp::CmpGt || e.binaryOp == Expr::BinaryOp::CmpGe;
          if (orderingOp && (evalValueHasNonzeroImaginary(l) || evalValueHasNonzeroImaginary(r))) {
            ctx.fail(ParseErrorId::IncompatibleOperands);
            return makeScalar(0);
          }
#if SMARTMATH_TIME_VALUES
          if ((evalValueHasNonzeroImaginary(l) || evalValueHasNonzeroImaginary(r)) &&
              (evalValueInvolvesTime(l, getSupportTimeValues()) || evalValueInvolvesTime(r, getSupportTimeValues()))) {
            ctx.fail(ParseErrorId::IncompatibleOperands);
            return makeScalar(0);
          }
#endif
        }
#endif
        EvalValue cmpOut;
        if (!tryEvalComparisonOp(
                ctx,
                e.binaryOp,
                l,
                r,
                cmpOut,
                getSupportComplexNumbers(),
                getSupportTimeValues())) {
          return makeScalar(0);
        }
        return cmpOut;
      }
      EvalValue l = evalExpr(*e.left, ctx, scopedVars);
      if (ctx.parseError) {
        return l;
      }
      EvalValue r = evalExpr(*e.right, ctx, scopedVars);
      if (ctx.parseError) {
        return r;
      }
      if (!tryScaleRhsByDirectPostfixPercent(
              ctx, e.binaryOp, e.rhsIsDirectPostfixPercent, l, r)) {
        return makeScalar(0);
      }
      if (e.binaryOp == Expr::BinaryOp::Pow) {
        return evalMappedBinaryOp(ctx, e.binaryOp, l, r);
      }
      if (e.binaryOp == Expr::BinaryOp::Mul || e.binaryOp == Expr::BinaryOp::Div ||
          e.binaryOp == Expr::BinaryOp::Add || e.binaryOp == Expr::BinaryOp::Sub) {
        return evalMappedBinaryOp(ctx, e.binaryOp, l, r);
      }
      ctx.fail(ParseErrorId::InternalBinaryOp);
      return makeScalar(0);
    }


bool MathParser::tryEvalSliceBounds(
    EvalContext& ctx,
    const Expr& slice,
    const std::unordered_map<std::string, EvalValue>* scopedVars,
    SliceBoundValues& bounds) {
  const auto evalOptionalBound = [&](std::size_t slot, bool& hasBound, SmInt& outBound) -> bool {
    hasBound = (slot < slice.elements.size() && slice.elements[slot] != nullptr);
    if (!hasBound) {
      outBound = 0;
      return true;
    }
    const EvalValue bv = evalExpr(*slice.elements[slot], ctx, scopedVars);
    if (ctx.parseError) {
      return false;
    }
    if (evalHasUnknownNames(ctx)) {
      outBound = 0;
      return true;
    }
    return tryClassifyIndexValue(ctx, bv, outBound);
  };

  bounds = SliceBoundValues{};
  if (!evalOptionalBound(0, bounds.hasStart, bounds.startIdx) || ctx.parseError) {
    return false;
  }
  if (!evalOptionalBound(1, bounds.hasStop, bounds.stopIdx) || ctx.parseError) {
    return false;
  }
  if (!evalOptionalBound(2, bounds.hasStep, bounds.stepIdx) || ctx.parseError) {
    return false;
  }
  if (evalHasUnknownNames(ctx)) {
    return false;
  }
  if (!bounds.hasStep) {
    bounds.stepIdx = 1;
  }
  if (bounds.hasStep && bounds.stepIdx == 0) {
    ctx.fail(STR_SLICE_STEP_MUST_NOT_BE_ZERO);
    return false;
  }
  return true;
}

bool MathParser::tryEvalElementAssign(EvalContext& ctx, const AstStatement& st, EvalValue& out, bool commitAns) {
  const auto unresolved = [&ctx]() {
    return ctx.parseError || !ctx.unknownVarsText.empty() || !ctx.unknownFuncsText.empty();
  };
  auto found = variables_.find(st.assignName);
  if (found == variables_.end()) {
    appendUniqueName(ctx.unknownVarsText, st.assignName);
    ctx.referencedUnresolvedName = true;
    return false;
  }
  EvalValue& slot = found->second;
  if (slot.kind != ValueKind::Array) {
    ctx.fail(ParseErrorId::IndexingRequiresArray);
    return false;
  }
  if (!st.indexExpr) {
    ctx.fail(ParseErrorId::InternalEvalError);
    return false;
  }

  SmInt resolved = 0;
  if (st.indexExpr->tag == Expr::Tag::Slice) {
    SliceBoundValues bounds;
    if (!tryEvalSliceBounds(ctx, *st.indexExpr, nullptr, bounds)) {
      return false;
    }
    if (unresolved()) {
      return false;
    }
    ctx.fail(ParseErrorId::CannotAssignToArraySlice);
    return false;
  }

  if (st.indexExpr->tag != Expr::Tag::Index || !st.indexExpr->right) {
    ctx.fail(ParseErrorId::InternalEvalError);
    return false;
  }
  const EvalValue idxv = evalExpr(*st.indexExpr->right, ctx, nullptr);
  if (unresolved()) {
    return false;
  }
  SmInt idx = 0;
  if (!tryClassifyIndexValue(ctx, idxv, idx)) {
    return false;
  }
  if (!tryResolveIndexedArray(ctx, slot, idx, resolved)) {
    return false;
  }

  if (!st.expr) {
    ctx.fail(ParseErrorId::InternalEvalError);
    return false;
  }
  const EvalValue rhs = evalExpr(*st.expr, ctx, nullptr);
  if (unresolved()) {
    return false;
  }
  if (rhs.kind != ValueKind::Scalar && rhs.kind != ValueKind::Array) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return false;
  }

#if SMARTMATH_TIME_VALUES
  if (!(rhs.kind == ValueKind::Array && rhs.arr.empty())) {
    bool baseAllTime = !slot.arr.empty();
    bool baseAllNonTime = !slot.arr.empty();
    for (const auto& item : slot.arr) {
      if (scalarValueIsTime(item, getSupportTimeValues())) {
        baseAllNonTime = false;
      } else {
        baseAllTime = false;
      }
    }
    const auto rejects = [&](bool rhsTime) {
      return (baseAllTime && !rhsTime) || (baseAllNonTime && rhsTime);
    };
    bool mixed = false;
    if (rhs.kind == ValueKind::Scalar) {
      mixed = rejects(scalarValueIsTime(rhs.scalarValue, getSupportTimeValues()));
    } else {
      for (const auto& item : rhs.arr) {
        if (rejects(scalarValueIsTime(item, getSupportTimeValues()))) {
          mixed = true;
          break;
        }
      }
    }
    if (mixed) {
      ctx.fail(STR_TIME_ARRAY_MIXED);
      return false;
    }
  }
#endif

  const std::size_t at = static_cast<std::size_t>(resolved);
  if (rhs.kind == ValueKind::Scalar) {
    slot.arr[at] = rhs.scalarValue;
  } else {
    const std::size_t oldLen = slot.arr.size();
    EvalValue updated;
    updated.kind = ValueKind::Array;
    updated.scalarValue.scalarKind = ScalarKind::SmFloatingPoint;
    updated.arr.reserve(oldLen - 1 + rhs.arr.size());
    updated.arr.insert(updated.arr.end(), slot.arr.begin(), slot.arr.begin() + static_cast<std::ptrdiff_t>(at));
    updated.arr.insert(updated.arr.end(), rhs.arr.begin(), rhs.arr.end());
    updated.arr.insert(updated.arr.end(), slot.arr.begin() + static_cast<std::ptrdiff_t>(at + 1), slot.arr.end());
    slot = std::move(updated);
  }
  out = slot;
  if (commitAns && !ctx.referencedUnresolvedName) {
    setVariable(STR_ANS, out);
  }
  return true;
}

bool takePreparedUserFunctionProgram(
    smartmath_internal::UserFunction& uf,
    std::shared_ptr<smartmath_internal::BoundProgram>& prepared) {
  if (!prepared || prepared.use_count() != 1 || prepared->statements.empty()) {
    return false;
  }
  uf.compiledProgram = std::move(prepared->statements);
  return true;
}

MathParser::EvalValue MathParser::runCompiledProgram(
    EvalContext& ctx,
    const std::vector<AstStatement>& program,
    const std::unordered_map<std::string, EvalValue>* scopedVars,
    bool scalarOnlyMode,
    bool commitAns) {
  EvalValue out = makeScalarInt(0);
  const auto evalIntoOut = [&](const Expr& ex) {
    if (!scalarOnlyMode) {
      out = evalExpr(ex, ctx, scopedVars);
      return;
    }
    out = evalExprScalar(ex, ctx, scopedVars);
    // Compile time cannot know that a variable holds an array. Retry on the general path.
    if (ctx.parseError && ctx.errorText == STR_SCALAR_ONLY_EXPRESSION_ENCOUNTERED_NON) {
      ctx.parseError = false;
      ctx.errorText.clear();
      out = evalExpr(ex, ctx, scopedVars);
    }
  };
  for (const auto& st : program) {
    ctx.referencedUnresolvedName = false;
    if (st.kind == AstStatement::Kind::FunDef) {
      std::shared_ptr<smartmath_internal::BoundProgram> prepared;
      const std::string udfErr =
          getUserFunctionDefinitionErrorText(st.fun.name, st.fun.params, st.fun.expr, true, &prepared);
      if (!udfErr.empty()) {
        ctx.fail(udfErr);
        return out;
      }
      UserFunction definedFn{st.fun.name, st.fun.params, st.fun.expr};
      if (!takePreparedUserFunctionProgram(definedFn, prepared)) {
        ctx.fail(ParseErrorId::InternalEvalError);
        return out;
      }
      upsertUserFunction(std::move(definedFn));
      EvalValue defined;
      defined.kind = ValueKind::DefinedFunction;
      defined.funcRefName = std::string(STR_DEFINED) + formatUserFunctionSignature(st.fun);
      out = std::move(defined);
    } else if (st.kind == AstStatement::Kind::Assign) {
      evalIntoOut(*st.expr);
      if (ctx.parseError || !ctx.unknownVarsText.empty() || !ctx.unknownFuncsText.empty()) {
        return out;
      }
      removeUserFunctionByName(st.assignName);
      setVariable(st.assignName, out);
      if (commitAns && !ctx.referencedUnresolvedName) {
        setVariable(STR_ANS, out);
      }
    } else if (st.kind == AstStatement::Kind::IndexAssign) {
      if (!tryEvalElementAssign(ctx, st, out, commitAns)) {
        return out;
      }
    } else {
      evalIntoOut(*st.expr);
      if (ctx.parseError) {
        return out;
      }
      if (commitAns && !ctx.referencedUnresolvedName) {
        setVariable(STR_ANS, out);
      }
    }
  }
  return out;
}

bool MathParser::validateBuiltinCallArity(
    EvalContext& ctx,
    const std::string& fnName,
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args) const {
  uint8_t minArgs = 0;
  uint8_t maxArgs = 0;
  if (!getBuiltinArity(id, minArgs, maxArgs)) {
    return true;
  }
  return validateCallArity(ctx, fnName, minArgs, maxArgs, args.size());
}

bool MathParser::validateIntegerRepresentableArgs(
    EvalContext& ctx,
    const std::string& fnName,
    const std::vector<EvalValue>& args,
    bool allowNonFiniteForFormat) const {
  const auto validateScalar = [&](const EvalValue::ScalarValue& s) -> bool {
    if (!std::isfinite(s.scalar)) {
      return allowNonFiniteForFormat;
    }
    if (!(s.hasExactSmInt() || s.hasExactSmUInt())) {
      SmInt signedV = 0;
      if (!tryGetSignedIntFromScalar(s, signedV)) {
        ctx.failCall(CallErrorId::IntegerValues, fnName);
        return false;
      }
    }
#if SMARTMATH_COMPLEX_NUMBERS
    if (getSupportComplexNumbers() && scalarHasNonzeroImaginaryPart(s)) {
      SmFloat ai = 0.0;
      SmFloat ar = 0.0;
      scalarLoadCartesian(s, ar, ai);
      (void)ar;
      if (!std::isfinite(ai)) {
        if (!allowNonFiniteForFormat) {
          ctx.failCall(CallErrorId::IntegerValues, fnName);
          return false;
        }
        return true;
      }
      if (s.hasImagExactSmInt()) {
        return true;
      }
      SmInt tmp = 0;
      if (!tryExtractExactSmIntFromFloatStrict(ai, tmp)) {
        ctx.failCall(CallErrorId::IntegerValues, fnName);
        return false;
      }
    }
#endif
    return true;
  };
  bool ok = true;
  forEachCallArgScalarValues(args, [&](const EvalValue::ScalarValue& s) {
    if (!ok) {
      return;
    }
    if (!validateScalar(s)) {
      ok = false;
    }
  });
  if (!ok) {
    ctx.failCall(CallErrorId::IntegerValues, fnName);
    return false;
  }
  return true;
}

bool MathParser::validateBuiltinArgs(
    EvalContext& ctx,
    const std::string& fnName,
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args) const {
  if (hasBuiltinFlag(id, BuiltinFlags::Format)) {
#if SMARTMATH_TIME_VALUES
    for (const EvalValue& arg : args) {
      if (evalValueInvolvesTime(arg, getSupportTimeValues())) {
        ctx.failCall(CallErrorId::IntegerValues, fnName);
        return false;
      }
    }
#endif
    return validateIntegerRepresentableArgs(ctx, fnName, args, true);
  }
  if (hasBuiltinFlag(id, BuiltinFlags::IntegerOnly)) {
    // fact(inf) with complex support is Gamma, which returns nan. A finite non-integer still fails here.
#if SMARTMATH_COMPLEX_NUMBERS
    if (id == BuiltinFunctionId::Fact && getSupportComplexNumbers() && argsContainNonFinite(args)) {
      return true;
    }
#endif
    return validateIntegerRepresentableArgs(ctx, fnName, args, false);
  }
  if (hasBuiltinFlag(id, BuiltinFlags::NonCalculating)) {
    return true;
  }
  if (hasBuiltinFlag(id, BuiltinFlags::FiniteRequired) && argsContainNonFiniteCartesian(args)) {
    ctx.failCall(CallErrorId::Numeric, fnName);
    return false;
  }
  return true;
}

EvalValue builtinUnpack(EvalContext& ctx, const std::vector<EvalValue>& args) {
  const auto markExpanded = [](EvalValue v) {
    v.setExpandArgs(true);
    return v;
  };
  if (args.size() == 1) {
    if (args[0].kind == ValueKind::Array && args[0].arr.size() == 1) {
      return markExpanded(scalarFromScalarValue(args[0].arr[0]));
    }
    return markExpanded(args[0]);
  }
  std::vector<EvalValue> elems;
  if (!flattenArgsToScalars(args, elems)) {
    if (!args.empty()) {
      return markExpanded(makeArrayFromScalars({}));
    }
    ctx.failCall(CallErrorId::AtLeastN, getFunctionName(BuiltinFunctionId::Unpack), 1);
    return makeScalar(0);
  }
  if (elems.size() == 1) {
    return markExpanded(elems[0]);
  }
  return markExpanded(makeArrayFromScalars(elems));
}

EvalValue builtinLen(
    EvalContext& /*ctx*/,
    const std::vector<EvalValue>& args) {
  return makeScalarInt(static_cast<SmInt>(countFlattenedScalars(args)));
}

EvalValue builtinRepeat(
    EvalContext& ctx,
    const std::string& fnName,
    const std::vector<EvalValue>& args,
    bool supportComplex,
    bool supportTime) {
#if !SMARTMATH_TIME_VALUES
  (void)supportTime;
#endif
#if !SMARTMATH_COMPLEX_NUMBERS
  (void)supportComplex;
#endif
  std::vector<EvalValue> vals;
  copyArgToFlatEvalValues(args[0], vals);
  const bool emptyArray = vals.empty() && args[0].kind == ValueKind::Array;
  if (vals.empty() && !emptyArray) {
    ctx.failCall(CallErrorId::AtLeastN, fnName, 1);
    return makeScalar(0);
  }

  const EvalValue& countArg = args[1];
  if (countArg.kind == ValueKind::Array
#if SMARTMATH_TIME_VALUES
      || evalValueInvolvesTime(countArg, supportTime)
#endif
#if SMARTMATH_COMPLEX_NUMBERS
      || (supportComplex && evalValueHasNonzeroImaginary(countArg))
#endif
  ) {
    ctx.failCall(CallErrorId::IntegerValues, fnName);
    return makeScalar(0);
  }

  SmInt n = 0;
  const bool countFitsSmInt = tryGetExactSignedIntNoSmUIntWrapFromScalar(countArg.scalarValue, n);
  SmUInt countMag = 0;
  const bool countIsUint = !countFitsSmInt && tryGetExactNonNegativeSmUIntFromScalar(countArg.scalarValue, countMag);
  if (!countFitsSmInt && !countIsUint) {
    ctx.failCall(CallErrorId::IntegerValues, fnName);
    return makeScalar(0);
  }
  if ((countFitsSmInt && n <= 0) || (countIsUint && countMag == 0u)) {
    ctx.failCall(CallErrorId::PositiveInteger, fnName);
    return makeScalar(0);
  }
  if (emptyArray) {
    return makeArrayFromScalars({});
  }
  if (countIsUint) {
    ctx.failCall(CallErrorId::TooManyValues, fnName);
    return makeScalar(0);
  }

  const std::size_t blockSize = vals.size();
  SmUInt estimated = 0;
  if (!tryMulSmUIntChecked(static_cast<SmUInt>(blockSize), static_cast<SmUInt>(n), estimated)) {
    ctx.failCall(CallErrorId::TooManyValues, fnName);
    return makeScalar(0);
  }
  if (!acceptProducedItemCount(ctx, fnName, estimated)) {
    return makeScalar(0);
  }

  const std::size_t totalSize = static_cast<std::size_t>(estimated);
  std::vector<EvalValue> out;
  out.reserve(totalSize);
  for (SmInt rep = 0; rep < n; ++rep) {
    for (const auto& item : vals) {
      out.push_back(item);
    }
  }
  return makeArrayFromScalars(out);
}

EvalValue builtinRange(
    EvalContext& ctx,
    const std::string& fnName,
    const std::vector<EvalValue>& args,
    bool supportComplex,
    bool supportTime) {
  const auto tryGetRangeIntegerScalarArg =
      [supportComplex, supportTime](const EvalValue& v, bool& isNeg, SmUInt& mag) -> bool {
    if (v.kind == ValueKind::Array) {
      return false;
    }
#if SMARTMATH_TIME_VALUES
    if (evalValueInvolvesTime(v, supportTime)) {
      return false;
    }
#else
    (void)supportTime;
#endif
#if SMARTMATH_COMPLEX_NUMBERS
    if (supportComplex && evalValueHasNonzeroImaginary(v)) {
      return false;
    }
#else
    (void)supportComplex;
#endif
    return tryGetExactSignMagnitudeFromScalar(v.scalarValue, isNeg, mag);
  };

  bool startNeg = false;
  bool stopNeg = false;
  bool stepNeg = false;
  SmUInt startMag = 0;
  SmUInt stopMag = 0;
  SmUInt stepMag = 1;
  if (!tryGetRangeIntegerScalarArg(args[0], startNeg, startMag) ||
      !tryGetRangeIntegerScalarArg(args[1], stopNeg, stopMag)) {
    ctx.failCall(CallErrorId::IntegerValues, fnName);
    return makeScalar(0);
  }
  if (args.size() >= 3U) {
    if (!tryGetRangeIntegerScalarArg(args[2], stepNeg, stepMag)) {
      ctx.failCall(CallErrorId::IntegerValues, fnName);
      return makeScalar(0);
    }
  }

  if (stepMag == 0u) {
    ctx.failCall(CallErrorId::RangeStepZero, fnName);
    return makeScalar(0);
  }

  const SmUInt estimated =
      estimateRangeItemCountSignMag(startNeg, startMag, stopNeg, stopMag, stepNeg, stepMag);
  if (estimated == 0u) {
    return makeArrayFromScalars({});
  }
  if (!acceptProducedItemCount(ctx, fnName, estimated)) {
    return makeScalar(0);
  }

  const std::size_t count = static_cast<std::size_t>(estimated);
  std::vector<EvalValue> out;
  out.reserve(count);
  bool curNeg = startNeg;
  SmUInt curMag = startMag;
  for (std::size_t i = 0; i < count; ++i) {
    out.push_back(makeScalarFromSignMagnitude(curNeg, curMag));
    if (i + 1U < count) {
      if (!tryAddSignMagnitudeStep(curNeg, curMag, stepNeg, stepMag)) {
        ctx.failCall(CallErrorId::TooManyValues, fnName);
        return makeScalar(0);
      }
    }
  }
  return makeArrayFromScalars(out);
}

template <typename IntT, typename ReadFn, typename AddFn, typename MakeFn>
bool tryFoldExactSumMinMax(
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args,
    ReadFn read,
    AddFn add,
    MakeFn make,
    EvalValue& out) {
  bool ok = true;
  IntT acc = 0;
  bool hasMm = false;
  IntT mm = 0;
  const bool wantMin = (id == BuiltinFunctionId::Min);
  const bool isSum = (id == BuiltinFunctionId::Sum);
  forEachCallArgScalarValues(args, [&](const EvalValue::ScalarValue& s) {
    IntT v = 0;
    (void)read(s, v);
    if (isSum) {
      IntT next = 0;
      if (!add(acc, v, next)) {
        ok = false;
      }
      acc = next;
    } else if (!hasMm || (wantMin ? (v < mm) : (v > mm))) {
      mm = v;
      hasMm = true;
    }
  });
  if (!ok) {
    return false;
  }
  out = isSum ? make(acc) : make(mm);
  return true;
}

// Neumaier compensated step for sum/avg; the compensation is only applied when finite so Inf/NaN follow the plain sum.
inline void neumaierAccumulate(SmFloat& sum, SmFloat& comp, SmFloat v) {
  const SmFloat t = sum + v;
  if (std::fabs(sum) >= std::fabs(v)) {
    comp += (sum - t) + v;
  } else {
    comp += (v - t) + sum;
  }
  sum = t;
}

inline SmFloat neumaierResult(SmFloat sum, SmFloat comp) {
  return (comp != 0.0 && std::isfinite(comp)) ? (sum + comp) : sum;
}

// avg/mean of an exact integer sum: 1 = exact quotient in outExact, 2 = float quotient in outFloat, 0 = not exact.
int tryExactAvgFromIntegerSum(
    const EvalValue::ScalarValue& sumS, std::size_t n, EvalValue& outExact, SmFloat& outFloat) {
  bool isNeg = false;
  SmUInt mag = 0;
  if (n == 0U || !tryGetExactSignMagnitudeFromScalar(sumS, isNeg, mag)) {
    return 0;
  }
  const SmUInt d = static_cast<SmUInt>(n);
  if ((mag % d) == 0U) {
    outExact = makeScalarFromSignMagnitude(isNeg, mag / d);
    return 1;
  }
  const SmFloat f = static_cast<SmFloat>(mag) / static_cast<SmFloat>(d);
  outFloat = isNeg ? -f : f;
  return 2;
}

// Middle of two exact integers lo <= hi (sign-magnitude, overflow-free): exact when the difference is even, else x.5 as float.
bool tryExactIntegerMidpoint(
    const EvalValue::ScalarValue& lo,
    const EvalValue::ScalarValue& hi,
    EvalValue& outExact,
    SmFloat& outFloat,
    bool& isExact) {
  bool loNeg = false;
  bool hiNeg = false;
  SmUInt loMag = 0;
  SmUInt hiMag = 0;
  if (!tryGetExactSignMagnitudeFromScalar(lo, loNeg, loMag) || !tryGetExactSignMagnitudeFromScalar(hi, hiNeg, hiMag)) {
    return false;
  }
  bool midNeg = false;
  SmUInt midMag = 0;
  SmUInt diff = 0;
  if (loNeg == hiNeg) {
    const SmUInt nearMag = loNeg ? hiMag : loMag;
    const SmUInt farMag = loNeg ? loMag : hiMag;
    midNeg = loNeg;
    diff = farMag - nearMag;
    midMag = nearMag + diff / 2U;
  } else if (hiMag >= loMag) {
    diff = hiMag - loMag;
    midMag = diff / 2U;
  } else {
    midNeg = true;
    diff = loMag - hiMag;
    midMag = diff / 2U;
  }
  if ((diff & 1U) != 0U) {
    const SmFloat f = static_cast<SmFloat>(midMag) + 0.5;
    outFloat = midNeg ? -f : f;
    isExact = false;
  } else {
    outExact = makeScalarFromSignMagnitude(midNeg, midMag);
    isExact = true;
  }
  return true;
}

#if SMARTMATH_COMPLEX_NUMBERS
EvalValue foldAggregateComplex(
    EvalContext& ctx,
    const std::string& fnName,
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args,
    std::size_t itemCount) {
  const auto forEachArgScalarValue = [&](const auto& fn) -> std::size_t {
    return forEachCallArgScalarValues(args, fn);
  };
  if (args.size() == 1 && args[0].kind == ValueKind::Scalar) {
    return args[0];
  }
  const char foldOp = (id == BuiltinFunctionId::Product) ? '*' : '+';
  EvalValue folded{};
  if (tryFoldExactComplexCartesian(args, foldOp, folded)) {
    if (id == BuiltinFunctionId::Avg || id == BuiltinFunctionId::Mean) {
      EvalValue avg{};
      if (tryAvgExactComplexFromSum(folded, itemCount, avg)) {
        return avg;
      }
      SmFloat ar = 0.0;
      SmFloat ai = 0.0;
      scalarLoadCartesian(folded.scalarValue, ar, ai);
      ar /= static_cast<SmFloat>(itemCount);
      ai /= static_cast<SmFloat>(itemCount);
      return makeScalarComplexFromFloats(ar, ai);
    }
    return folded;
  }
  SmFloat ar = 0.0;
  SmFloat ai = 0.0;
  if (id == BuiltinFunctionId::Product) {
    ar = 1.0;
    ai = 0.0;
  }
  SmFloat br = 0.0;
  SmFloat bi = 0.0;
  forEachArgScalarValue([&](const EvalValue::ScalarValue& s) {
    scalarLoadCartesian(s, br, bi);
    if (id == BuiltinFunctionId::Product) {
      // A later 0 or sign change still applies after Inf (Inf*0 is NaN).
      complexMultiply(ar, ai, br, bi, ar, ai);
    } else {
      ar += br;
      ai += bi;
    }
  });
  if (id == BuiltinFunctionId::Avg || id == BuiltinFunctionId::Mean) {
    ar /= static_cast<SmFloat>(itemCount);
    ai /= static_cast<SmFloat>(itemCount);
  }
  return makeScalarComplexFromFloats(ar, ai);
}
#endif

#if SMARTMATH_TIME_VALUES
// Even time median: half away from zero on the exact millisecond pair, overflow-safe.
SmInt timeMsEvenMidpointHalfAway(SmInt lo, SmInt hi) {
  if (lo == hi) {
    return lo;
  }
  const bool loNeg = lo < 0;
  const bool hiNeg = hi < 0;
  const SmUInt loMag = uintMagnitudeOfSmInt(lo);
  const SmUInt hiMag = uintMagnitudeOfSmInt(hi);
  SmUInt d = 0;
  if (loNeg == hiNeg) {
    d = (hiMag >= loMag) ? (hiMag - loMag) : (loMag - hiMag);
    SmUInt halfSame = d / 2u;
    if ((d & 1u) != 0u) {
      ++halfSame;
    }
    return loNeg ? (lo - static_cast<SmInt>(halfSame)) : (lo + static_cast<SmInt>(halfSame));
  }
  if (hiMag >= loMag) {
    d = hiMag - loMag;
    SmUInt halfPos = d / 2u;
    if ((d & 1u) != 0u) {
      ++halfPos;
    }
    return static_cast<SmInt>(halfPos);
  }
  d = loMag - hiMag;
  SmUInt halfNeg = d / 2u;
  if ((d & 1u) != 0u) {
    ++halfNeg;
  }
  return (halfNeg == kIntMinMag) ? kIntMin : -static_cast<SmInt>(halfNeg);
}

EvalValue foldAggregateTime(
    EvalContext& ctx,
    const std::string& fnName,
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args,
    std::size_t itemCount,
    bool supportComplex,
    bool supportTime) {
  const auto forEachArgScalarValue = [&](const auto& fn) -> std::size_t {
    return forEachCallArgScalarValues(args, fn);
  };
  if (id == BuiltinFunctionId::Median) {
    std::vector<EvalValue::ScalarValue> timeVals;
    bool okM = true;
    forEachArgScalarValue([&](const EvalValue::ScalarValue& s) {
      if (!okM) {
        return;
      }
      if (!scalarValueIsTime(s, supportTime)) {
        ctx.fail(constructTimeArrayMixedError(fnName));
        okM = false;
        return;
      }
      timeVals.push_back(s);
    });
    if (!okM) {
      return makeScalar(0);
    }
    std::sort(
        timeVals.begin(),
        timeVals.end(),
        [supportComplex, supportTime](const EvalValue::ScalarValue& lhs, const EvalValue::ScalarValue& rhs) {
          return scalarSortLess(lhs, rhs, supportComplex, supportTime);
        });
    const std::size_t hiTime = timeVals.size() / 2U;
    if ((timeVals.size() % 2U) == 1U) {
      return makeScalarTimeMs(timeTotalMsFromScalarValue(timeVals[hiTime]));
    }
    return makeScalarTimeMs(timeMsEvenMidpointHalfAway(
        timeTotalMsFromScalarValue(timeVals[hiTime - 1U]),
        timeTotalMsFromScalarValue(timeVals[hiTime])));
  }

  SmInt accMs = 0;
  bool accInit = false;
  bool okAgg = true;
  forEachArgScalarValue([&](const EvalValue::ScalarValue& s) {
    if (!okAgg) {
      return;
    }
    if (!scalarValueIsTime(s, supportTime)) {
      ctx.fail(constructTimeArrayMixedError(fnName));
      okAgg = false;
      return;
    }
    const SmInt curMs = timeTotalMsFromScalarValue(s);
    if (id == BuiltinFunctionId::Min) {
      if (!accInit || curMs < accMs) {
        accMs = curMs;
      }
      accInit = true;
    } else if (id == BuiltinFunctionId::Max) {
      if (!accInit || curMs > accMs) {
        accMs = curMs;
      }
      accInit = true;
    } else {
      SmInt nacc = 0;
      if (!tryAddTimeMsChecked(accMs, curMs, nacc)) {
        ctx.fail(ParseErrorId::IncompatibleOperands);
        okAgg = false;
        return;
      }
      accMs = nacc;
    }
  });
  if (!okAgg) {
    return makeScalar(0);
  }
  if (id == BuiltinFunctionId::Avg || id == BuiltinFunctionId::Mean) {
    const SmFloat avgD = static_cast<SmFloat>(accMs) / static_cast<SmFloat>(itemCount);
    return makeScalarTimeMs(roundHalfUpFloatToSmInt(avgD));
  }
  return makeScalarTimeMs(accMs);
}
#endif


// ---- foldAggregateReal helpers (behavior-preserving extract) ----

bool tryFinishAvgFromExactIntegerSum(const EvalValue& foldedSum, std::size_t nn, EvalValue& out) {
  EvalValue avgExact;
  SmFloat avgFloat = 0.0;
  const int avgKind = tryExactAvgFromIntegerSum(foldedSum.scalarValue, nn, avgExact, avgFloat);
  if (avgKind == 1) {
    out = std::move(avgExact);
    return true;
  }
  if (avgKind == 2) {
    out = makeScalarMaybeExact(avgFloat);
    return true;
  }
  return false;
}

template <typename ForEachScalarValueFn>
bool tryFoldAggregateExactIntegerFamily(
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args,
    const ForEachScalarValueFn& forEachArgScalarValue,
    EvalValue& out) {
  const bool isAvg = (id == BuiltinFunctionId::Avg || id == BuiltinFunctionId::Mean);
  const BuiltinFunctionId foldId = isAvg ? BuiltinFunctionId::Sum : id;
  bool allNnU = true;
  bool allSwI = true;
  bool anyNonInteger = false;
  const auto classify = [&](const EvalValue::ScalarValue& s) {
    SmUInt u = 0;
    SmInt i = 0;
    const bool nnU = tryGetExactNonNegativeSmUIntFromScalar(s, u);
    const bool swI = tryGetExactSignedIntNoSmUIntWrapFromScalar(s, i);
    if (!nnU && !swI) {
      anyNonInteger = true;
      return;
    }
    if (!nnU) {
      allNnU = false;
    }
    if (!swI) {
      allSwI = false;
    }
  };
  const std::size_t nn = forEachArgScalarValue(classify);
  if (!anyNonInteger && id == BuiltinFunctionId::Product) {
    bool ok = true;
    SmUInt productMag = 1;
    bool isNegativeProduct = false;
    forEachArgScalarValue([&](const EvalValue::ScalarValue& s) {
      if (!ok) {
        return;
      }
      SmUInt termMag = 0;
      if (!tryGetExactNonNegativeSmUIntFromScalar(s, termMag)) {
        SmInt termI = 0;
        if (!tryGetExactSignedIntNoSmUIntWrapFromScalar(s, termI)) {
          ok = false;
          return;
        }
        if (termI < 0) {
          isNegativeProduct = !isNegativeProduct;
          termMag = (termI == kIntMin)
            ? kIntMinMag
            : static_cast<SmUInt>(-termI);
        } else {
          termMag = static_cast<SmUInt>(termI);
        }
      }
      SmUInt next = 0;
      if (!tryMulSmUIntChecked(productMag, termMag, next)) {
        ok = false;
        return;
      }
      productMag = next;
    });
    if (ok) {
      if (isNegativeProduct) {
        if (productMag <= kIntMinMag) {
          out = (productMag == kIntMinMag)
            ? makeScalarInt(kIntMin)
            : makeScalarInt(-static_cast<SmInt>(productMag));
          return true;
        }
      } else {
        out = makeScalarSmUInt(productMag);
        return true;
      }
    }
  } else if (!anyNonInteger && allNnU) {
    EvalValue folded;
    if (tryFoldExactSumMinMax<SmUInt>(
            foldId, args,
            [](const EvalValue::ScalarValue& s, SmUInt& u) {
              return tryGetExactNonNegativeSmUIntFromScalar(s, u);
            },
            [](SmUInt a, SmUInt b, SmUInt& o) {
              return tryAddSmUIntChecked(a, b, o);
            },
            [](SmUInt u) { return makeScalarSmUInt(u); },
            folded)) {
      if (!isAvg) {
        out = std::move(folded);
        return true;
      }
      return tryFinishAvgFromExactIntegerSum(folded, nn, out);
    }
  } else if (!anyNonInteger && allSwI) {
    EvalValue folded;
    if (tryFoldExactSumMinMax<SmInt>(
            foldId, args,
            [](const EvalValue::ScalarValue& s, SmInt& i) {
              return tryGetExactSignedIntNoSmUIntWrapFromScalar(s, i);
            },
            [](SmInt a, SmInt b, SmInt& o) {
              return tryAddSmIntChecked(a, b, o);
            },
            [](SmInt i) { return makeScalarInt(i); },
            folded)) {
      if (!isAvg) {
        out = std::move(folded);
        return true;
      }
      return tryFinishAvgFromExactIntegerSum(folded, nn, out);
    }
  }
  return false;
}

template <typename ForEachScalarValueFn>
EvalValue foldAggregateRealMinMax(
    BuiltinFunctionId id,
    const ForEachScalarValueFn& forEachArgScalarValue) {
  const bool wantMin = (id == BuiltinFunctionId::Min);
  const auto hasExactIntegerMetadata = [](const EvalValue::ScalarValue& sv) {
    if (sv.hasRenderRational()) {
      return false;
    }
    return sv.hasExactSmInt() || sv.hasExactSmUInt();
  };
  const auto shouldPreferOnTie = [&](const EvalValue::ScalarValue& winnerSv,
                                     const EvalValue::ScalarValue& candidateSv) {
    if (!hasExactIntegerMetadata(candidateSv)) {
      return false;
    }
    if (hasExactIntegerMetadata(winnerSv)) {
      return false;
    }
    return true;
  };
  EvalValue::ScalarValue winnerSv{};
  bool hasWinner = false;
  bool hasNonNanWinner = false;
  forEachArgScalarValue([&](const EvalValue::ScalarValue& s) {
    const SmFloat v = scalarNumericReal(s);
    if (std::isnan(v)) {
      if (!hasNonNanWinner && !hasWinner) {
        winnerSv = s;
        hasWinner = true;
      }
      return;
    }
    if (!hasWinner || std::isnan(scalarNumericReal(winnerSv))) {
      winnerSv = s;
      hasWinner = true;
      hasNonNanWinner = true;
      return;
    }
    const int cmp = cmpRealScalars(s, winnerSv);
    if ((wantMin && cmp < 0) || (!wantMin && cmp > 0)) {
      winnerSv = s;
      hasNonNanWinner = true;
    } else if (cmp == 0) {
      if (shouldPreferOnTie(winnerSv, s)) {
        winnerSv = s;
      }
    }
  });
  return scalarFromScalarValue(winnerSv);
}

template <typename ForEachScalarFn>
EvalValue foldAggregateRealFloatSumProductAvg(
    BuiltinFunctionId id,
    std::size_t itemCount,
    const ForEachScalarFn& forEachArgScalar) {
  SmFloat acc = 0.0;
  if (id == BuiltinFunctionId::Product) {
    acc = 1.0;
    // A later 0 or sign change still applies after Inf (Inf*0 is NaN).
    forEachArgScalar([&](SmFloat v) { acc *= v; });
  } else {
    acc = 0.0;
    SmFloat comp = 0.0;
    forEachArgScalar([&](SmFloat v) { neumaierAccumulate(acc, comp, v); });
    acc = neumaierResult(acc, comp);
  }

  if (id == BuiltinFunctionId::Avg || id == BuiltinFunctionId::Mean) {
    acc /= static_cast<SmFloat>(itemCount);
  }
  return makeScalarMaybeExact(acc);
}

EvalValue foldAggregateReal(
    EvalContext& ctx,
    const std::string& fnName,
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args,
    std::size_t itemCount,
    bool supportComplex,
    bool supportTime) {
  const auto forEachArgScalar = [&](const auto& fn) -> std::size_t {
    return forEachCallArgScalarValues(args, [&](const EvalValue::ScalarValue& sv) { fn(sv.scalar); });
  };
  const auto forEachArgScalarValue = [&](const auto& fn) -> std::size_t {
    return forEachCallArgScalarValues(args, fn);
  };
  if (id == BuiltinFunctionId::Sum || id == BuiltinFunctionId::Product || id == BuiltinFunctionId::Min ||
      id == BuiltinFunctionId::Max || id == BuiltinFunctionId::Avg || id == BuiltinFunctionId::Mean) {
    if (args.size() == 1 && args[0].kind == ValueKind::Scalar) {
      return args[0];
    }
    {
      EvalValue exactOut;
      if (tryFoldAggregateExactIntegerFamily(id, args, forEachArgScalarValue, exactOut)) {
        return exactOut;
      }
    }
    if (id == BuiltinFunctionId::Min || id == BuiltinFunctionId::Max) {
      return foldAggregateRealMinMax(id, forEachArgScalarValue);
    }
    return foldAggregateRealFloatSumProductAvg(id, itemCount, forEachArgScalar);
  }

  switch (id) {
    case BuiltinFunctionId::Median: {
      if (args.size() == 1U) {
        const EvalValue& single = args.front();
        if (single.kind == ValueKind::Scalar) {
          return single;
        }
        if (single.arr.size() == 1U) {
          return scalarFromArrayAt(single, 0);
        }
      }
      std::vector<EvalValue::ScalarValue> vals;
      forEachArgScalarValue([&](const EvalValue::ScalarValue& s) { vals.push_back(s); });
      if (vals.empty()) {
        ctx.failCall(CallErrorId::AtLeastN, fnName, 1);
        return makeScalar(0);
      }
      for (const EvalValue::ScalarValue& s : vals) {
        if (std::isnan(s.scalar)) {
          return makeScalar(s.scalar);
        }
      }
      std::sort(
          vals.begin(),
          vals.end(),
          [supportComplex, supportTime](const EvalValue::ScalarValue& lhs, const EvalValue::ScalarValue& rhs) {
            return scalarSortLess(lhs, rhs, supportComplex, supportTime);
          });
      const std::size_t hiIdx = vals.size() / 2U;
      if ((vals.size() % 2U) == 1U) {
        return scalarFromScalarValue(vals[hiIdx]);
      }
      EvalValue midExact;
      SmFloat midFloat = 0.0;
      bool midIsExact = false;
      if (tryExactIntegerMidpoint(vals[hiIdx - 1U], vals[hiIdx], midExact, midFloat, midIsExact)) {
        return midIsExact ? midExact : makeScalarMaybeExact(midFloat);
      }
      return makeScalarMaybeExact(floatMidpoint(vals[hiIdx - 1U].scalar, vals[hiIdx].scalar));
    }
    case BuiltinFunctionId::Variance:
    case BuiltinFunctionId::Stddev: {
#if SMARTMATH_TIME_VALUES
      if (std::any_of(args.begin(), args.end(), [supportTime](const EvalValue& v) { return evalValueInvolvesTime(v, supportTime); })) {
        ctx.fail(ParseErrorId::IncompatibleOperands);
        return makeScalar(0);
      }
#endif
      // Welford single-pass accumulation for better stability and fewer passes.
      SmFloat mean = 0.0;
      SmFloat m2 = 0.0;
      std::size_t n = 0;
      forEachArgScalar([&](SmFloat v) {
        ++n;
        const SmFloat delta = v - mean;
        mean += delta / static_cast<SmFloat>(n);
        const SmFloat delta2 = v - mean;
        m2 += delta * delta2;
      });
      if (n == 0) {
        ctx.failCall(CallErrorId::AtLeastN, fnName, 1);
        return makeScalar(0);
      }
      SmFloat var = m2 / static_cast<SmFloat>(n);
      if (id == BuiltinFunctionId::Variance) {
        return makeScalar(var);
      }
      return makeScalar(std::sqrt(var));
    }
    default:
      break;
  }
  ctx.fail(ParseErrorId::InternalAggregateBuiltin);
  return makeScalar(0);
}

EvalValue aggregateFoldByMode(
    EvalContext& ctx,
    const std::string& fnName,
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args,
    AggregateFoldMode mode,
    bool supportComplex,
    bool supportTime) {
#if !SMARTMATH_COMPLEX_NUMBERS
  (void)supportComplex;
#endif
#if !SMARTMATH_TIME_VALUES
  (void)supportTime;
#endif
  if (args.empty()) {
    ctx.failCall(CallErrorId::AtLeastN, fnName, 1);
    return makeScalar(0);
  }
  const std::size_t itemCount = countFlattenedScalars(args);
  if (itemCount == 0) {
    return makeArrayFromScalars({});
  }
  switch (mode) {
#if SMARTMATH_COMPLEX_NUMBERS
  case AggregateFoldMode::Complex:
    return foldAggregateComplex(ctx, fnName, id, args, itemCount);
#endif
#if SMARTMATH_TIME_VALUES
  case AggregateFoldMode::Time:
    return foldAggregateTime(ctx, fnName, id, args, itemCount, supportComplex, supportTime);
#endif
  case AggregateFoldMode::Real:
  default:
    return foldAggregateReal(ctx, fnName, id, args, itemCount, supportComplex, supportTime);
  }
}

EvalValue builtinAggregateFamily(
    EvalContext& ctx,
    const std::string& fnName,
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args,
    bool supportComplex,
    bool supportTime) {
#if SMARTMATH_TIME_VALUES
  const bool anyTimeAgg =
      std::any_of(args.begin(), args.end(), [supportTime](const EvalValue& v) { return evalValueInvolvesTime(v, supportTime); });
  if (anyTimeAgg && id == BuiltinFunctionId::Product) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return makeScalar(0);
  }
#else
  const bool anyTimeAgg = false;
  (void)supportTime;
#endif
#if SMARTMATH_COMPLEX_NUMBERS
  if (supportComplex) {
    const bool anyComplex = std::any_of(
        args.begin(), args.end(),
        [](const EvalValue& v) { return evalValueHasNonzeroImaginary(v); });
    if (anyComplex) {
#if SMARTMATH_TIME_VALUES
      if (anyTimeAgg) {
        ctx.fail(ParseErrorId::IncompatibleOperands);
        return makeScalar(0);
      }
#endif
      if (id == BuiltinFunctionId::Min || id == BuiltinFunctionId::Max || id == BuiltinFunctionId::Median ||
          id == BuiltinFunctionId::Variance || id == BuiltinFunctionId::Stddev) {
        ctx.fail(ParseErrorId::IncompatibleOperands);
        return makeScalar(0);
      }
      if (id == BuiltinFunctionId::Sum || id == BuiltinFunctionId::Product || id == BuiltinFunctionId::Avg ||
          id == BuiltinFunctionId::Mean) {
        return aggregateFoldByMode(
            ctx, fnName, id, args, AggregateFoldMode::Complex, supportComplex, supportTime);
      }
    }
  }
#else
  (void)supportComplex;
#endif
#if SMARTMATH_TIME_VALUES
  if (anyTimeAgg) {
    if (id == BuiltinFunctionId::Variance || id == BuiltinFunctionId::Stddev) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return makeScalar(0);
    }
    if (id == BuiltinFunctionId::Sum || id == BuiltinFunctionId::Min || id == BuiltinFunctionId::Max ||
        id == BuiltinFunctionId::Avg || id == BuiltinFunctionId::Mean || id == BuiltinFunctionId::Median) {
      return aggregateFoldByMode(
          ctx, fnName, id, args, AggregateFoldMode::Time, supportComplex, supportTime);
    }
  }
#endif
  return aggregateFoldByMode(ctx, fnName, id, args, AggregateFoldMode::Real, supportComplex, supportTime);
}

bool MathParser::isEligibleUnaryFunctionName(
    const std::string& funcName,
    std::string& outErr,
    const char* expectsUnaryFunction) const {
  const std::string lowFn = toLower(funcName);
  BuiltinFunctionId fnId = BuiltinFunctionId::Count;
  if (tryGetBuiltinFunctionId(lowFn, fnId)) {
    if (isIneligibleUnaryBuiltin(fnId)) {
      outErr = expectsUnaryFunction;
      return false;
    }
    return true;
  }
  const UserFunction* uf = findUserFunction(lowFn);
  if (!uf) {
    if (variables_.find(lowFn) != variables_.end()) {
      outErr = expectsUnaryFunction;
      return false;
    }
    outErr = std::string(STR_UNKNOWN_FUNCTION_COLON) + funcName;
    return false;
  }
  if (uf->params.size() != 1U) {
    outErr = expectsUnaryFunction;
    return false;
  }
  return true;
}

namespace smartmath_internal {

bool lexCompareEvalValuesWalk(
    EvalContext& ctx,
    const EvalValue& a,
    const EvalValue& b,
    int& cmpOut,
    CmpScalarIncompatiblePolicy policy,
    bool treatUnorderedNan,
    bool& unorderedNanHit,
    bool supportComplex,
    bool supportTime) {
  unorderedNanHit = false;
#if SMARTMATH_COMPLEX_NUMBERS
  if (!supportComplex) {
    if (evalValueHasNonzeroImaginary(a) || evalValueHasNonzeroImaginary(b)) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      cmpOut = 0;
      return false;
    }
  }
#else
  (void)supportComplex;
#endif
  const auto refAt = [](const EvalValue& v, std::size_t i) -> const EvalValue::ScalarValue& {
    return (v.kind == ValueKind::Scalar) ? v.scalarValue : v.arr[i];
  };
  const std::size_t na = (a.kind == ValueKind::Scalar) ? 1U : a.arr.size();
  const std::size_t nb = (b.kind == ValueKind::Scalar) ? 1U : b.arr.size();
  const std::size_t n = (na < nb) ? na : nb;
  for (std::size_t i = 0; i < n; ++i) {
    const EvalValue::ScalarValue& lsv = refAt(a, i);
    const EvalValue::ScalarValue& rsv = refAt(b, i);
    if (treatUnorderedNan && scalarPairHasUnorderedNan(lsv, rsv, supportComplex)) {
      unorderedNanHit = true;
      cmpOut = 0;
      return true;
    }
    int c = 0;
    if (!cmpScalarValuesForCompare(&ctx, lsv, rsv, c, policy, supportComplex, supportTime)) {
      cmpOut = 0;
      return false;
    }
    if (ctx.parseError) {
      cmpOut = 0;
      return false;
    }
    if (c != 0) {
      cmpOut = c;
      return true;
    }
  }
  if (na < nb) {
    cmpOut = -1;
  } else if (na > nb) {
    cmpOut = 1;
  } else {
    cmpOut = 0;
  }
  return true;
}

bool tryLexicographicCompareEvalValues(
    EvalContext& ctx,
    const EvalValue& a,
    const EvalValue& b,
    int& cmpOut,
    CmpScalarIncompatiblePolicy policy,
    bool supportComplex,
    bool supportTime) {
  bool unorderedNanHit = false;
  return lexCompareEvalValuesWalk(
      ctx, a, b, cmpOut, policy, false, unorderedNanHit, supportComplex, supportTime);
}

bool tryEvalComparisonOp(
    EvalContext& ctx,
    Expr::BinaryOp op,
    const EvalValue& a,
    const EvalValue& b,
    EvalValue& out,
    bool supportComplex,
    bool supportTime) {
  int cmp = 0;
  bool unorderedNanHit = false;
  if (!lexCompareEvalValuesWalk(
          ctx,
          a,
          b,
          cmp,
          CmpScalarIncompatiblePolicy::SetError,
          true,
          unorderedNanHit,
          supportComplex,
          supportTime)) {
    return false;
  }
  if (unorderedNanHit) {
    out = makeScalarInt(evalComparisonTruthWhenUnorderedNan(op) ? 1 : 0);
    return true;
  }
  out = makeScalarInt(evalComparisonByOp(op, cmp) ? 1 : 0);
  return true;
}

}  // namespace smartmath_internal

bool MathParser::sortbyStableSortIndicesFromKeys(
    EvalContext& ctx,
    const std::vector<EvalValue>& sortKeys,
    std::vector<int>& orderIdx) const {
  const int count = static_cast<int>(sortKeys.size());
  orderIdx.resize(static_cast<std::size_t>(count));
  for (int i = 0; i < count; ++i) {
    orderIdx[static_cast<std::size_t>(i)] = i;
  }
  if (count <= 1) {
    return true;
  }
  // Stable merge sort over the index array (O(n log n) comparisons; the old insertion sort was O(n^2)). A failed
  // comparison (keys that cannot be ordered) stops the sort and reports false; the first failure keeps its error.
  const bool supportComplex = getSupportComplexNumbers();
  const bool supportTime = getSupportTimeValues();
  bool compareFailed = false;
  std::stable_sort(
      orderIdx.begin(),
      orderIdx.end(),
      [&ctx, &sortKeys, &compareFailed, supportComplex, supportTime](int lhs, int rhs) {
        if (compareFailed) {
          return false;
        }
        int cmp = 0;
        if (!tryLexicographicCompareEvalValues(
                ctx,
                sortKeys[static_cast<std::size_t>(lhs)],
                sortKeys[static_cast<std::size_t>(rhs)],
                cmp,
                CmpScalarIncompatiblePolicy::SortLess,
                supportComplex,
                supportTime)) {
          compareFailed = true;
          return false;
        }
        return cmp < 0;
      });
  if (compareFailed) {
    return false;
  }
  return true;
}

bool tryBuiltinRatioScalar(
    EvalContext& ctx,
    const EvalValue::ScalarValue& sv,
    EvalValue& outV,
    bool supportComplex,
    bool supportTime) {
#if SMARTMATH_TIME_VALUES
  if (scalarValueIsTime(sv, supportTime)) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return false;
  }
#else
  (void)supportTime;
#endif
  SmFloat ar = 0.0;
  SmFloat ai = 0.0;
  scalarLoadCartesian(sv, ar, ai);
  if (std::isnan(ar) || std::isnan(ai)) {
    if (std::isnan(ar)) {
      if (std::isnan(ai) || std::fabs(ai) < RATIO_APPROX_EPS) {
        outV = makeScalar(std::numeric_limits<SmFloat>::quiet_NaN());
        return true;
      }
    }
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return false;
  }
#if SMARTMATH_COMPLEX_NUMBERS
  if (!scalarHasNonzeroImaginaryPart(sv)) {
    if (std::isinf(ar)) {
      outV = makeScalar(ar);
      return true;
    }
    if (std::isinf(ai)) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return false;
    }
  }
  if (supportComplex && scalarHasNonzeroImaginaryPart(sv)) {
    SmInt numR = 0;
    SmUInt denR = 1;
    SmInt numI = 0;
    SmUInt denI = 1;
    ExactCartesianComponent reC;
    SmFloat aiScale = std::fabs(ai);
    if (aiScale < 1.0) {
      aiScale = 1.0;
    }
    SmFloat arScale = std::fabs(ar);
    if (arScale < 1.0) {
      arScale = 1.0;
    }
    outV = scalarFromScalarValue(sv);
    if (sv.hasRenderRational() || sv.hasImagRenderRational()) {
      return true;
    }
    scalarClearCartesianRenderExact(outV.scalarValue);
    if (sv.hasImagExactSmInt() && imagExactMetadataMatchesFloat(sv)) {
      scalarApplyExactSmIntPart(outV.scalarValue, true, sv.imagExactInt);
    } else if (std::fabs(ai) >= RATIO_APPROX_EPS * aiScale && std::fabs(ai) <= kMaxExactIntFromFloat) {
      if (!tryApproximateRational(ai, numI, denI)) {
        ctx.fail(ParseErrorId::IncompatibleOperands);
        return false;
      }
      scalarApplyReducedRationalPart(outV.scalarValue, true, numI, denI);
    }
    if (tryExtractExactRealComponent(sv, reC) && tryExactCartesianComponentToSmInt(reC, numR)) {
      scalarApplyExactSmIntPart(outV.scalarValue, false, numR);
    } else if (std::fabs(ar) >= RATIO_APPROX_EPS * arScale && std::fabs(ar) <= kMaxExactIntFromFloat) {
      if (!tryApproximateRational(ar, numR, denR)) {
        ctx.fail(ParseErrorId::IncompatibleOperands);
        return false;
      }
      scalarApplyReducedRationalPart(outV.scalarValue, false, numR, denR);
    } else if (sv.hasExactSmInt()) {
      scalarApplyExactSmIntPart(outV.scalarValue, false, sv.exactInt);
    }
    return true;
  }
#else
  (void)supportComplex;
  if (std::isinf(ar)) {
    outV = makeScalar(ar);
    return true;
  }
#endif
  if (sv.hasExactSmInt()) {
    outV = makeScalarInt(sv.exactInt);
    return true;
  }
  if (sv.hasExactSmUInt()) {
    outV = makeScalarSmUInt(sv.exactUInt);
    return true;
  }
  SmFloat arScale0 = std::fabs(ar);
  if (arScale0 < 1.0) {
    arScale0 = 1.0;
  }
  if (std::fabs(ar) < RATIO_APPROX_EPS * arScale0) {
    outV = makeScalarMaybeExact(0.0);
    return true;
  }
  {
    EvalValue maybeNear = makeScalarMaybeExact(ar);
    if (maybeNear.scalarValue.hasExactSmInt() || maybeNear.scalarValue.hasExactSmUInt()) {
      outV = maybeNear;
      return true;
    }
  }
  if (std::fabs(ar) > kMaxExactIntFromFloat) {
    outV = makeScalar(ar);
    return true;
  }
  SmInt num = 0;
  SmUInt den = 1;
  if (!tryApproximateRational(ar, num, den)) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return false;
  }
  if (den == 1u) {
    outV = makeScalarInt(num);
  } else {
    outV = makeRationalReduced(num, den);
  }
  return true;
}

EvalValue builtinRatio(
    EvalContext& ctx,
    const std::string& fnName,
    const std::vector<EvalValue>& args,
    bool supportComplex,
    bool supportTime) {
  EvalContext sub;
  std::vector<EvalValue> flat;
  if (!flattenArgsToScalars(&args[0], 1, flat)) {
    if (!args.empty() && args[0].kind == ValueKind::Array) {
      return makeArrayFromScalars({});
    }
    ctx.failCall(CallErrorId::AtLeastN, fnName, 1);
    return makeScalar(0);
  }
  if (flat.size() == 1U && args[0].kind == ValueKind::Scalar) {
    EvalValue out = makeScalar(0);
    if (!tryBuiltinRatioScalar(sub, flat[0].scalarValue, out, supportComplex, supportTime)) {
      if (sub.parseError) {
        ctx.fail(ParseErrorId::IncompatibleOperands);
      }
      return makeScalar(0);
    }
    return out;
  }
  std::vector<EvalValue::ScalarValue> wrapped;
  wrapped.reserve(flat.size());
  for (const auto& item : flat) {
    EvalValue tmp = makeScalar(0);
    if (!tryBuiltinRatioScalar(sub, item.scalarValue, tmp, supportComplex, supportTime)) {
      if (sub.parseError) {
        ctx.fail(ParseErrorId::IncompatibleOperands);
      }
      return makeScalar(0);
    }
    wrapped.push_back(tmp.scalarValue);
  }
  return makeArrayFromScalarValues(wrapped);
}

bool MathParser::prepareUnaryCallableScalars(
    EvalContext& ctx,
    const std::string& fnName,
    const EvalValue& dataArg,
    const EvalValue& fnArg,
    const char* expectsOneFunction,
    const char* expectsUnaryFunction,
    std::vector<EvalValue::ScalarValue>& vals,
    bool& isLambda,
    bool& emptyArray) const {
  emptyArray = false;
  isLambda = (fnArg.kind == ValueKind::InlineLambda);
  const bool isRef = (fnArg.kind == ValueKind::FunctionRef);
  if (!isLambda && !isRef) {
    if (fnArg.kind == ValueKind::Array) {
      ctx.fail(expectsOneFunction);
    } else {
      ctx.fail(expectsUnaryFunction);
    }
    return false;
  }
  if (isRef) {
    std::string errText;
    if (!isEligibleUnaryFunctionName(fnArg.funcRefName, errText, expectsUnaryFunction)) {
      ctx.fail(errText.c_str());
      return false;
    }
  }
  if (!flattenArgsToScalarValues(&dataArg, 1, vals)) {
    if (dataArg.kind == ValueKind::Array) {
      emptyArray = true;
      return false;
    }
    ctx.failCall(CallErrorId::AtLeastN, fnName, 1);
    return false;
  }
  return true;
}

bool MathParser::tryResolveUserFunctionForCall(
    EvalContext& ctx,
    const std::string& fnName,
    std::size_t argc,
    std::vector<std::string>* callStack,
    UserFunction*& outUf) {
  outUf = findUserFunction(fnName);
  if (!outUf) {
    appendUniqueName(ctx.unknownFuncsText, fnName);
    ctx.referencedUnresolvedName = true;
    return false;
  }
  if (failExactCallableArity(ctx, fnName, argc, outUf->params.size())) {
    return false;
  }
  for (const std::string& active : *callStack) {
    if (active == fnName) {
      ctx.failRecursiveUserFunction(fnName);
      return false;
    }
  }
  if (callStack->size() >= static_cast<std::size_t>(maxEvalDepthEffective(ctx))) {
    ctx.fail(ParseErrorId::UserFunctionCallStackOverflow);
    return false;
  }
  return true;
}

bool MathParser::ensureHoLambdaProgram(
    EvalContext& ctx,
    const EvalValue& fnArg,
    const EvalValue::ScalarValue& elem,
    const std::unordered_map<std::string, EvalValue>* parentScopedVars,
    LambdaProgramCache& cache) {
#if !SMARTMATH_LAMBDA_FUNCTIONS
  (void)ctx;
  (void)fnArg;
  (void)elem;
  (void)parentScopedVars;
  (void)cache;
  return false;
#else
  static const std::string kLambda = "lambda";
  // HO unary always supplies one element; arity must match lambda params.
  if (failExactCallableArity(ctx, kLambda, 1u, fnArg.lambdaParams.size())) {
    return false;
  }
  if (!cache.localVarsReady) {
    if (parentScopedVars != nullptr) {
      cache.localVars = *parentScopedVars;
    } else {
      cache.localVars.clear();
    }
    cache.localVarsReady = true;
  }
  cache.localVars[fnArg.lambdaParams[0]] = scalarFromScalarValue(elem);
  if (cache.ready) {
    return true;
  }
  if (fnArg.lambdaProgram && !fnArg.lambdaProgram->statements.empty()) {
    return true;
  }
  const char* bodyData = nullptr;
  std::size_t bodySize = 0;
  if (!fnArg.lambdaBody.resolve(bodyData, bodySize) || (bodySize != 0 && bodyData == nullptr)) {
    ctx.fail(STR_FAILED_TO_PARSE_USER_FUNCTION_BODY);
    return false;
  }
  if (failIfBodyEffectivelyEmpty(ctx, bodyData, bodySize)) {
    return false;
  }
  const std::string trimmedBody = trim(std::string(bodyData, bodySize));
  std::vector<std::string> enclosingNames;
  if (parentScopedVars != nullptr) {
    enclosingNames.reserve(parentScopedVars->size());
    for (const auto& kv : *parentScopedVars) {
      enclosingNames.push_back(kv.first);
    }
  }
  const std::vector<std::string> boundNames = enclosingParamNamesThen(
      parentScopedVars != nullptr ? &enclosingNames : nullptr, fnArg.lambdaParams);
  std::vector<AstStatement> compiledBody;
  if (!tryCompileExprToProgram(trimmedBody, ctx, &boundNames, compiledBody)) {
    return false;
  }
  cache.program = std::move(compiledBody);
  cache.ready = true;
  return true;
#endif
}

MathParser::EvalValue MathParser::evalBuiltinHoUnary(
    EvalContext& ctx,
    HoUnaryOp op,
    const std::string& fnName,
    const std::vector<EvalValue>& args,
    const std::unordered_map<std::string, EvalValue>* scopedVars) {
  // Refresh from the session in case a nested/sub context omitted the copy.
  seedEvalDepthOverride(ctx, maxEvalDepthOverride_);
  const char* expectsOne =
      (op == HoUnaryOp::Sortby) ? STR_SORTBY_EXPECTS_ONE_FUNCTION : STR_FILTER_EXPECTS_ONE_FUNCTION;
  const char* expectsUnary =
      (op == HoUnaryOp::Sortby) ? STR_SORTBY_EXPECTS_UNARY_FUNCTION : STR_FILTER_EXPECTS_UNARY_FUNCTION;

  bool isLambda = false;
  bool emptyArray = false;
  std::vector<EvalValue::ScalarValue> vals;
  if (!prepareUnaryCallableScalars(
          ctx, fnName, args[0], args[1], expectsOne, expectsUnary, vals, isLambda, emptyArray)) {
    if (emptyArray) {
      return makeArrayFromScalars({});
    }
    return makeScalar(0);
  }

  struct HoUnaryFrame {
    HoUnaryOp op = HoUnaryOp::Sortby;
    std::string fnName;
    const char* expectsOne = nullptr;
    const char* expectsUnary = nullptr;
    std::vector<EvalValue::ScalarValue> vals;
    std::size_t index = 0;
    EvalValue fnArg;
    bool isLambda = false;
    std::vector<EvalValue> keys;
    std::vector<EvalValue::ScalarValue> kept;
    LambdaProgramCache cache;
    int evalDepth = 0;
    const std::unordered_map<std::string, EvalValue>* callableParentScope = nullptr;
    std::unordered_map<std::string, EvalValue> scopeStorage;
    bool popUdfNameOnComplete = false;
  };

  std::vector<std::string> localUserFunctionCallStack;
  std::vector<std::string>* const callStack =
      ctx.userFunctionCallStack ? ctx.userFunctionCallStack : &localUserFunctionCallStack;

  // unique_ptr: LambdaProgramCache holds move-only AstStatement programs.
  std::vector<std::unique_ptr<HoUnaryFrame>> stack;
  stack.reserve(16);
  {
    auto root = std::make_unique<HoUnaryFrame>();
    root->op = op;
    root->fnName = fnName;
    root->expectsOne = expectsOne;
    root->expectsUnary = expectsUnary;
    root->vals = std::move(vals);
    root->fnArg = args[1];
    root->isLambda = isLambda;
    root->evalDepth = ctx.evalDepth;
    root->callableParentScope = scopedVars;
    if (root->op == HoUnaryOp::Sortby) {
      root->keys.resize(root->vals.size());
    }
    stack.push_back(std::move(root));
  }

  EvalValue completedChild = makeScalar(0);
  bool haveChild = false;

  auto failRemapped = [&](HoUnaryFrame& fr) -> EvalValue {
    remapParseErrorToUnaryFuncColumn(ctx, fr.fnArg);
    return makeScalar(0);
  };

  auto acceptChild = [&](HoUnaryFrame& fr, EvalValue&& child) -> bool {
    if (fr.op == HoUnaryOp::Sortby) {
      if (child.kind == ValueKind::FunctionRef || child.kind == ValueKind::InlineLambda ||
          (child.kind != ValueKind::Scalar && child.kind != ValueKind::Array)) {
        ctx.fail(STR_SORTBY_KEY_MUST_BE_SCALAR_OR_ARRAY);
        return false;
      }
      fr.keys[fr.index] = std::move(child);
    } else {
      if (child.kind != ValueKind::Scalar && child.kind != ValueKind::Array) {
        ctx.fail(STR_FILTER_PREDICATE_MUST_BE_SCALAR_OR_ARRAY);
        return false;
      }
      if (isTruthy(child)) {
        fr.kept.push_back(fr.vals[fr.index]);
      }
    }
    fr.index += 1;
    return true;
  };

  auto finishFrame = [&](HoUnaryFrame& fr, EvalValue& out) -> bool {
    if (fr.op == HoUnaryOp::Sortby) {
      std::vector<int> order;
      if (!sortbyStableSortIndicesFromKeys(ctx, fr.keys, order)) {
        return false;
      }
      std::vector<EvalValue::ScalarValue> sorted(fr.vals.size());
      for (std::size_t i = 0; i < fr.vals.size(); ++i) {
        sorted[i] = fr.vals[static_cast<std::size_t>(order[i])];
      }
      out = makeArrayFromScalarValues(sorted);
      return true;
    }
    out = makeArrayFromScalarValues(fr.kept);
    return true;
  };

  auto pushNestedHoFromCall = [&](std::size_t parentIdx, const Expr& callExpr, BuiltinFunctionId hoId,
                                  const std::unordered_map<std::string, EvalValue>* argScope,
                                  bool popUdfOnComplete) -> bool {
    HoUnaryFrame& parent = *stack[parentIdx];
    EvalContext sub;
    sub.maxEvalDepthOverride = ctx.maxEvalDepthOverride;
    sub.evalDepth = parent.evalDepth + 1;
    sub.userFunctionCallStack = callStack;
    sub.suppressBareFunctionTailHint = true;
    std::vector<EvalValue> callArgs;
    callArgs.reserve(callExpr.elements.size());
    for (const auto& ch : callExpr.elements) {
      callArgs.emplace_back(evalExpr(*ch, sub, argScope));
      if (sub.parseError) {
        finishSubEvalFromCompiledProgram(ctx, sub);
        return false;
      }
    }
    if (!finishSubEvalFromCompiledProgram(ctx, sub)) {
      return false;
    }
    normalizeCallArgs(callArgs);

    const std::string& innerName = getFunctionName(hoId);
    if (!validateBuiltinArgs(ctx, innerName, hoId, callArgs) ||
        !validateBuiltinCallArity(ctx, innerName, hoId, callArgs)) {
      return false;
    }
    const char* innerOne =
        (hoId == BuiltinFunctionId::Sortby) ? STR_SORTBY_EXPECTS_ONE_FUNCTION : STR_FILTER_EXPECTS_ONE_FUNCTION;
    const char* innerUnary =
        (hoId == BuiltinFunctionId::Sortby) ? STR_SORTBY_EXPECTS_UNARY_FUNCTION : STR_FILTER_EXPECTS_UNARY_FUNCTION;
    bool innerLambda = false;
    bool innerEmpty = false;
    std::vector<EvalValue::ScalarValue> innerVals;
    if (!prepareUnaryCallableScalars(
            ctx, innerName, callArgs[0], callArgs[1], innerOne, innerUnary, innerVals, innerLambda, innerEmpty)) {
      if (innerEmpty) {
        completedChild = makeArrayFromScalars({});
        haveChild = true;
        if (popUdfOnComplete && !callStack->empty()) {
          callStack->pop_back();
        }
        return true;
      }
      return false;
    }

    const int parentDepth = stack[parentIdx]->evalDepth;
    auto child = std::make_unique<HoUnaryFrame>();
    child->op = (hoId == BuiltinFunctionId::Sortby) ? HoUnaryOp::Sortby : HoUnaryOp::Filter;
    child->fnName = innerName;
    child->expectsOne = innerOne;
    child->expectsUnary = innerUnary;
    child->vals = std::move(innerVals);
    child->fnArg = std::move(callArgs[1]);
    child->isLambda = innerLambda;
    child->evalDepth = parentDepth + 1;
    child->scopeStorage = argScope != nullptr ? *argScope : std::unordered_map<std::string, EvalValue>{};
    child->callableParentScope = &child->scopeStorage;
    child->popUdfNameOnComplete = popUdfOnComplete;
    if (child->op == HoUnaryOp::Sortby) {
      child->keys.resize(child->vals.size());
    }
    stack.push_back(std::move(child));
    return true;
  };

  while (!stack.empty()) {
    const std::size_t frIdx = stack.size() - 1;

    if (haveChild) {
      if (!acceptChild(*stack[frIdx], std::move(completedChild))) {
        return failRemapped(*stack[frIdx]);
      }
      haveChild = false;
    }

    if (stack[frIdx]->index >= stack[frIdx]->vals.size()) {
      EvalValue done = makeScalar(0);
      if (!finishFrame(*stack[frIdx], done)) {
        return failRemapped(*stack[frIdx]);
      }
      if (stack[frIdx]->popUdfNameOnComplete && !callStack->empty()) {
        callStack->pop_back();
      }
      stack.pop_back();
      if (stack.empty()) {
        return done;
      }
      completedChild = std::move(done);
      haveChild = true;
      continue;
    }

    // Index-only across push_back: no long-lived HoUnaryFrame& / elem refs.
    const EvalValue::ScalarValue elem = stack[frIdx]->vals[stack[frIdx]->index];

#if SMARTMATH_LAMBDA_FUNCTIONS
    if (stack[frIdx]->isLambda) {
      static const std::string kLambda = "lambda";
      if (failCallableEvalDepth(ctx, kLambda, stack[frIdx]->evalDepth)) {
        return failRemapped(*stack[frIdx]);
      }
      if (!ensureHoLambdaProgram(ctx, stack[frIdx]->fnArg, elem, stack[frIdx]->callableParentScope,
                                 stack[frIdx]->cache)) {
        return failRemapped(*stack[frIdx]);
      }
      const std::vector<AstStatement>* prog = nullptr;
      if (stack[frIdx]->fnArg.lambdaProgram && !stack[frIdx]->fnArg.lambdaProgram->statements.empty()) {
        prog = &stack[frIdx]->fnArg.lambdaProgram->statements;
      } else if (stack[frIdx]->cache.ready && !stack[frIdx]->cache.program.empty()) {
        prog = &stack[frIdx]->cache.program;
      }
      if (prog == nullptr) {
        ctx.fail(STR_FAILED_TO_PARSE_USER_FUNCTION_BODY);
        return failRemapped(*stack[frIdx]);
      }
      const Expr* hoCall = nullptr;
      BuiltinFunctionId hoId = BuiltinFunctionId::Count;
      if (tryGetSingleBuiltinHoCall(*prog, hoCall, hoId)) {
        if (hoCall == nullptr ||
            !pushNestedHoFromCall(frIdx, *hoCall, hoId, &stack[frIdx]->cache.localVars, false)) {
          return failRemapped(*stack[frIdx]);
        }
        continue;
      }
      const int savedDepth = ctx.evalDepth;
      ctx.evalDepth = stack[frIdx]->evalDepth;
      EvalValue leaf = runBoundProgram(ctx, *prog, &stack[frIdx]->cache.localVars, true);
      ctx.evalDepth = savedDepth;
      if (ctx.parseError) {
        return failRemapped(*stack[frIdx]);
      }
      completedChild = std::move(leaf);
      haveChild = true;
      continue;
    }
#endif

    // FunctionRef: builtin unary or UDF (possibly nested sortby/filter body).
    const std::string refName = stack[frIdx]->fnArg.funcRefName;
    BuiltinFunctionId fnId = BuiltinFunctionId::Count;
    bool isBuiltin = false;
    bool isRestricted = false;
    if (stack[frIdx]->cache.refResolved) {
      isBuiltin = stack[frIdx]->cache.refIsBuiltin;
      fnId = stack[frIdx]->cache.refFnId;
      isRestricted = stack[frIdx]->cache.refIsRestricted;
    } else {
      isBuiltin = tryGetBuiltinFunctionId(toLower(refName), fnId);
      if (isBuiltin) {
        const BuiltinCategory cat = getBuiltinCategory(fnId);
        isRestricted =
            (cat == BuiltinCategory::Sortby || cat == BuiltinCategory::Ratio || cat == BuiltinCategory::Filter);
      }
      stack[frIdx]->cache.refResolved = true;
      stack[frIdx]->cache.refIsBuiltin = isBuiltin;
      stack[frIdx]->cache.refFnId = fnId;
      stack[frIdx]->cache.refIsRestricted = isRestricted;
    }

    if (isBuiltin) {
      if (isRestricted) {
        ctx.fail(stack[frIdx]->expectsUnary);
        return failRemapped(*stack[frIdx]);
      }
      const int savedDepth = ctx.evalDepth;
      ctx.evalDepth = stack[frIdx]->evalDepth;
      std::vector<EvalValue> callArgs;
      callArgs.push_back(scalarFromScalarValue(elem));
      EvalValue out =
          evalFunctionCall(ctx, refName, std::move(callArgs), fnId, stack[frIdx]->callableParentScope);
      ctx.evalDepth = savedDepth;
      if (ctx.parseError) {
        return failRemapped(*stack[frIdx]);
      }
      if (out.kind != ValueKind::Scalar && out.kind != ValueKind::Array) {
        ctx.fail(stack[frIdx]->expectsUnary);
        return failRemapped(*stack[frIdx]);
      }
      completedChild = std::move(out);
      haveChild = true;
      continue;
    }

    // UDF path: trampoline when the body is a single sortby/filter call.
    if (failCallableEvalDepth(ctx, refName, stack[frIdx]->evalDepth)) {
      return failRemapped(*stack[frIdx]);
    }
    UserFunction* cur = nullptr;
    if (!tryResolveUserFunctionForCall(ctx, refName, 1u, callStack, cur)) {
      return failRemapped(*stack[frIdx]);
    }
    // cur points into userFunctions_. The table is not grown or swap-erased while
    // this element call is running.
    if (cur->compiledProgram.empty()) {
      ctx.fail(ParseErrorId::InternalEvalError);
      return failRemapped(*stack[frIdx]);
    }

    std::unordered_map<std::string, EvalValue> udfLocals;
    udfLocals.reserve(cur->params.size());
    for (std::size_t i = 0; i < cur->params.size(); ++i) {
      udfLocals.emplace(cur->params[i], scalarFromScalarValue(elem));
    }

    const Expr* hoCall = nullptr;
    BuiltinFunctionId hoId = BuiltinFunctionId::Count;
    if (tryGetSingleBuiltinHoCall(cur->compiledProgram, hoCall, hoId)) {
      callStack->push_back(refName);
      if (!pushNestedHoFromCall(frIdx, *hoCall, hoId, &udfLocals, true)) {
        if (!callStack->empty()) {
          callStack->pop_back();
        }
        return failRemapped(*stack[frIdx]);
      }
      continue;
    }

    const int savedDepth = ctx.evalDepth;
    ctx.evalDepth = stack[frIdx]->evalDepth;
    ctx.userFunctionCallStack = callStack;
    callStack->push_back(refName);
    EvalValue leaf = runBoundProgram(ctx, cur->compiledProgram, &udfLocals, false);
    if (!callStack->empty()) {
      callStack->pop_back();
    }
    ctx.evalDepth = savedDepth;
    if (ctx.parseError) {
      return failRemapped(*stack[frIdx]);
    }
    completedChild = std::move(leaf);
    haveChild = true;
  }

  ctx.fail(ParseErrorId::InternalEvalError);
  return makeScalar(0);
}

MathParser::EvalValue MathParser::builtinSortby(
    EvalContext& ctx,
    const std::string& fnName,
    const std::vector<EvalValue>& args,
    const std::unordered_map<std::string, EvalValue>* scopedVars) {
  return evalBuiltinHoUnary(ctx, HoUnaryOp::Sortby, fnName, args, scopedVars);
}

std::unique_ptr<MathParser::Expr> MathParser::parseUnaryFunctionRef(
    EvalContext& ctx,
    const char* expectsOneFunction,
    const char* expectsUnaryFunction) {
  skipSpaces(ctx.p);
  if (*ctx.p == '(') {
    auto parsed = parseExpression(ctx);
    if (ctx.parseError || !parsed) {
      return nullptr;
    }
    if (parsed->tag == Expr::Tag::ArrayOrParens) {
      ctx.fail(expectsOneFunction);
      return nullptr;
    }
    ctx.fail(expectsUnaryFunction);
    return nullptr;
  }
  if (!localIsIdentStart(*ctx.p)) {
    ctx.fail(expectsUnaryFunction);
    return nullptr;
  }
  const char* start = ctx.p;
  ++ctx.p;
  while (localIsIdentChar(*ctx.p)) {
    ++ctx.p;
  }
  const std::string nameText(start, static_cast<std::size_t>(ctx.p - start));
  skipSpaces(ctx.p);
  if (*ctx.p == ':') {
    ctx.fail(ParseErrorId::UnexpectedToken);
    return nullptr;
  }
  if (*ctx.p == '(') {
    ctx.fail(expectsOneFunction);
    return nullptr;
  }
  auto ref = std::make_unique<Expr>();
  ref->tag = Expr::Tag::FunctionRef;
  ref->name = toLower(nameText);
  ref->unaryFuncErrorCol = ctx.unaryFuncErrorCol;
  ref->unaryFuncBodyErrorCol = ctx.unaryFuncBodyErrorCol;
  return ref;
}

bool MathParser::parseUnaryFunctionCallArguments(
    EvalContext& ctx,
    std::vector<std::unique_ptr<Expr>>& outArgs,
    const char* expectsOneFunction,
    const char* expectsUnaryFunction) {
  skipSpaces(ctx.p);
  if (*ctx.p == ',') {
    ctx.fail(ParseErrorId::UnexpectedComma);
    return false;
  }
  if (*ctx.p == ')') {
    ctx.fail(expectsUnaryFunction);
    return false;
  }
  auto first = parseExpression(ctx);
  if (ctx.parseError || !first) {
    return false;
  }
  outArgs.push_back(std::move(first));
  skipSpaces(ctx.p);
  bool hasComma = false;
  if (!tryConsumeCommaArgSeparator(ctx, hasComma)) {
    return false;
  }
  if (!hasComma) {
    ctx.fail(expectsUnaryFunction);
    return false;
  }
  ctx.unaryFuncErrorCol = ctx.currentParseErrorColumn();
  ctx.unaryFuncBodyErrorCol = 0;
  auto keyArg = parseUnaryFunctionArg(ctx, expectsOneFunction, expectsUnaryFunction);
  if (ctx.parseError || !keyArg) {
    ctx.unaryFuncErrorCol = 0;
    ctx.unaryFuncBodyErrorCol = 0;
    return false;
  }
  keyArg->unaryFuncErrorCol = ctx.unaryFuncErrorCol;
  keyArg->unaryFuncBodyErrorCol = ctx.unaryFuncBodyErrorCol;
  if (keyArg->tag == Expr::Tag::Literal) {
    keyArg->literalValue.unaryFuncErrorCol = ctx.unaryFuncErrorCol;
    keyArg->literalValue.unaryFuncBodyErrorCol = ctx.unaryFuncBodyErrorCol;
  }
  ctx.unaryFuncErrorCol = 0;
  ctx.unaryFuncBodyErrorCol = 0;
  outArgs.push_back(std::move(keyArg));
  skipSpaces(ctx.p);
  if (!tryConsumeCommaArgSeparator(ctx, hasComma)) {
    return false;
  }
  if (hasComma) {
    ctx.fail(expectsOneFunction);
    return false;
  }
  return true;
}

MathParser::EvalValue MathParser::builtinFilter(
    EvalContext& ctx,
    const std::string& fnName,
    const std::vector<EvalValue>& args,
    const std::unordered_map<std::string, EvalValue>* scopedVars) {
  return evalBuiltinHoUnary(ctx, HoUnaryOp::Filter, fnName, args, scopedVars);
}

EvalValue builtinSortFamily(
    EvalContext& ctx,
    const std::string& fnName,
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args,
    bool supportComplex,
    bool supportTime) {
  if (id == BuiltinFunctionId::Flat && args.empty()) {
    return makeArrayFromScalars({});
  }

  const auto cmpUniqueEq = [supportComplex, supportTime](const EvalValue::ScalarValue& a,
                                                        const EvalValue::ScalarValue& b,
                                                        int& cmpOut) -> bool {
    return cmpScalarValuesForCompare(
        nullptr,
        a,
        b,
        cmpOut,
        CmpScalarIncompatiblePolicy::SortUniqueReturnOne,
        supportComplex,
        supportTime);
  };
  const auto sortLess = [supportComplex, supportTime](const EvalValue::ScalarValue& a,
                                                      const EvalValue::ScalarValue& b) {
    return scalarSortLess(a, b, supportComplex, supportTime);
  };

#if SMARTMATH_COMPLEX_NUMBERS
  if (supportComplex && id == BuiltinFunctionId::Sort &&
      std::any_of(args.begin(), args.end(), [](const EvalValue& v) { return evalValueHasNonzeroImaginary(v); })) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return makeScalar(0);
  }
#endif
#if SMARTMATH_TIME_VALUES
  if (id == BuiltinFunctionId::Sort && supportTime &&
      std::any_of(args.begin(), args.end(), [supportTime](const EvalValue& v) { return evalValueInvolvesTime(v, supportTime); })) {
    bool okTimeSort = true;
    forEachCallArgScalarValues(args, [&](const EvalValue::ScalarValue& s) {
      if (!okTimeSort) {
        return;
      }
      if (!scalarValueIsTime(s, supportTime)) {
        ctx.fail(constructTimeArrayMixedError(fnName));
        okTimeSort = false;
      }
    });
    if (!okTimeSort) {
      return makeScalar(0);
    }
  }
#endif

  auto applyTransform = [&](std::vector<EvalValue>& flat) {
    if (id == BuiltinFunctionId::Sort) {
      sortScalarsInPlace(flat, sortLess);
    } else if (id == BuiltinFunctionId::Reverse) {
      std::reverse(flat.begin(), flat.end());
    } else if (id == BuiltinFunctionId::Unique) {
      dedupUniqueInPlace(flat, supportComplex, supportTime, cmpUniqueEq);
    }
  };

  if (args.size() == 1) {
    const EvalValue& a = args[0];
    if (a.kind == ValueKind::Scalar) {
      return makeArrayFromScalars(std::vector<EvalValue>{a});
    }
    std::vector<EvalValue> out;
    copyArgToFlatEvalValues(a, out);
    if (out.empty()) {
      if (a.kind == ValueKind::Array) {
        return makeArrayFromScalars({});
      }
      ctx.failCall(CallErrorId::AtLeastN, fnName, 1);
      return makeScalar(0);
    }
    if (id == BuiltinFunctionId::Flat) {
      return makeArrayFromScalars(out);
    }
    applyTransform(out);
    return makeArrayFromScalars(out);
  }

  std::vector<EvalValue> flat;
  if (!flattenArgsToScalars(args, flat)) {
    if (!args.empty()) {
      return makeArrayFromScalars({});
    }
    ctx.failCall(CallErrorId::AtLeastN, fnName, 1);
    return makeScalar(0);
  }
  applyTransform(flat);
  return makeArrayFromScalars(flat);
}

EvalValue builtinTimeUnit(
    EvalContext& ctx,
    const std::string& fnName,
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args,
    bool supportTime) {
  if (!supportTime) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return makeScalar(0);
  }
#if SMARTMATH_TIME_VALUES
  const EvalValue& a0 = args[0];
  if (a0.kind == ValueKind::Scalar) {
    if (!scalarValueIsTime(a0.scalarValue, supportTime)) {
      ctx.fail(fnName + STR_TIME_EXPECTS_TIME_ARG);
      return makeScalar(0);
    }
    return evalValueFromTimeMs(id, timeTotalMsFromScalarValue(a0.scalarValue));
  }
  if (a0.kind == ValueKind::Array) {
    return mapTimeUnitOverArray(ctx, fnName, id, a0, supportTime);
  }
  ctx.fail(fnName + STR_TIME_EXPECTS_TIME_ARG);
#endif
  return makeScalar(0);
}

EvalValue builtinBaseFormat(
    EvalContext& /*ctx*/,
    const std::string& /*fnName*/,
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args) {
  EvalValue out;
  if (args.size() == 1) {
    out = args[0];
  } else {
    std::vector<EvalValue> elems;
    if (!flattenArgsToScalars(args, elems)) {
      out = makeArrayFromScalars({});
    } else {
      out = makeArrayFromScalars(elems);
    }
  }
  applyBuiltinFormatRenderMeta(id, out);
  clearBaseFormatIntPowerDisplay(out);
  return out;
}

EvalValue builtinPow(
    EvalContext& ctx,
    const std::vector<EvalValue>& args,
    bool supportComplex,
    bool supportTime) {
  const std::string fnName = getFunctionName(BuiltinFunctionId::Pow);
#if SMARTMATH_TIME_VALUES
  if (rejectBinaryBuiltinTimeOperands(ctx, args[0], args[1], supportTime)) {
    return makeScalar(0);
  }
#else
  (void)supportTime;
#endif
  bool ok = true;
  EvalValue out = mapBinaryBroadcast(
      args[0],
      args[1],
      [&ctx, supportTime, supportComplex](
          const EvalValue::ScalarValue& lv, const EvalValue::ScalarValue& rv, EvalValue& outS) -> bool {
        return tryCombineBinaryScalars(ctx, '^', lv, rv, outS, supportTime, supportComplex);
      },
      ok);
  if (!ok) {
    if (!ctx.parseError) {
      setBinaryBuiltinBroadcastFailure(ctx, fnName, args[0], args[1], 2);
    }
    return makeScalar(0);
  }
  return out;
}

EvalValue builtinScalarBinaryFamily(
    EvalContext& ctx,
    const std::string& fnName,
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args,
    bool supportComplex,
    bool supportTime) {
  if (id == BuiltinFunctionId::Atan2) {
    return builtinMapBinaryTwoArg(ctx, fnName, id, args, true, false, supportComplex, supportTime);
  }
  if (id == BuiltinFunctionId::Hypot) {
    return builtinMapBinaryTwoArg(ctx, fnName, id, args, false, true, supportComplex, supportTime);
  }

  if (id == BuiltinFunctionId::Clamp) {
    return builtinApplyClamp(ctx, args[0], args[1], args[2], supportComplex, supportTime);
  }

  if (id == BuiltinFunctionId::Gcd || id == BuiltinFunctionId::Lcm || id == BuiltinFunctionId::Ncr ||
      id == BuiltinFunctionId::Npr) {
#if SMARTMATH_COMPLEX_NUMBERS
    if (rejectBuiltinArgsWithComplexImaginary(ctx, supportComplex, args)) {
      return makeScalar(0);
    }
#endif
    int pairStatus = 0;
    EvalValue out;
    if (id == BuiltinFunctionId::Gcd || id == BuiltinFunctionId::Lcm) {
      out = applyGcdLcmEvalValues(args[0], args[1], id == BuiltinFunctionId::Lcm, pairStatus);
    } else {
      out = applyNcrNprEvalValues(args[0], args[1], id == BuiltinFunctionId::Npr, pairStatus);
    }
    if (pairStatus != 0) {
      setBinaryBuiltinBroadcastFailure(ctx, fnName, args[0], args[1], pairStatus);
      return makeScalar(0);
    }
    return out;
  }

  const bool hasNonScalarArg = std::any_of(args.begin(), args.end(), [](const EvalValue& v) {
    return v.kind != ValueKind::Scalar;
  });
  if (hasNonScalarArg) {
    ctx.failCall(CallErrorId::ScalarValues, fnName);
    return makeScalar(0);
  }
  switch (id) {
    case BuiltinFunctionId::Random:
#if SMARTMATH_COMPLEX_NUMBERS
      if (rejectBuiltinArgsWithComplexImaginary(ctx, supportComplex, args)) {
        return makeScalar(0);
      }
#endif
      return makeScalarMaybeExact(
          args[0].scalarValue.scalar + (args[1].scalarValue.scalar - args[0].scalarValue.scalar) *
              randomUnitScalar());
    default:
      break;
  }
  ctx.fail(ParseErrorId::InternalScalarBinaryBuiltin);
  return makeScalar(0);
}

EvalValue builtinRand(EvalContext& /*ctx*/, const std::vector<EvalValue>& /*args*/) {
  return makeScalar(randomUnitScalar());
}

EvalValue builtinModCall(EvalContext& ctx, const std::vector<EvalValue>& args, bool supportComplex) {
  const std::string fnName = getFunctionName(BuiltinFunctionId::Mod);
#if SMARTMATH_TIME_VALUES
  if (evalValueInvolvesTime(args[0], true) || evalValueInvolvesTime(args[1], true)) {
    ctx.fail(ParseErrorId::ModuloIntegerOperands);
    return makeScalar(0);
  }
#endif
#if SMARTMATH_COMPLEX_NUMBERS
  if (rejectBuiltinArgsWithComplexImaginary(ctx, supportComplex, args)) {
    return makeScalar(0);
  }
#else
  (void)supportComplex;
#endif
  bool ok = true;
  const auto applyPair = [&](const EvalValue::ScalarValue& aS, const EvalValue::ScalarValue& bS,
                             EvalValue& outS) -> bool {
    return tryApplyModScalars(ctx, fnName, aS, bS, outS);
  };
  EvalValue out = mapBinaryBroadcast(args[0], args[1], applyPair, ok);
  if (!ok) {
    if (ctx.errorText.empty() && !ctx.parseError) {
      setBinaryBuiltinBroadcastFailure(ctx, fnName, args[0], args[1], 2);
    }
    return makeScalar(0);
  }
  return out;
}

bool tryApplyFactorialRealNonNegative(const EvalValue::ScalarValue& sv, EvalValue& out) {
  bool isNeg = false;
  SmUInt mag = 0;
  if (tryGetExactSignMagnitudeFromScalar(sv, isNeg, mag)) {
    if (isNeg) {
      return false;
    }
    if (mag > static_cast<SmUInt>(kIntMax)) {
      out = makeScalar(std::numeric_limits<SmFloat>::infinity());
      return true;
    }
    const SmInt n = static_cast<SmInt>(mag);
    if (n <= kMaxFactorialArg) {
      out = makeScalarInt(factorialInt(static_cast<int>(n)));
      return true;
    }
    out = makeScalar(factorialScalarFloatFromInt(n));
    return true;
  }
  SmInt n = 0;
  if (!nearlyInt(sv.scalar, n) || n < 0) {
    return false;
  }
  if (n <= kMaxFactorialArg) {
    out = makeScalarInt(factorialInt(static_cast<int>(n)));
    return true;
  }
  out = makeScalar(factorialScalarFloatFromInt(n));
  return true;
}

EvalValue builtinFactorial(
    EvalContext& ctx,
    const std::string& fnName,
    const std::vector<EvalValue>& args,
    bool supportComplex,
    bool supportTime) {
  (void)supportComplex;
  (void)supportTime;
#if SMARTMATH_COMPLEX_NUMBERS
  if (supportComplex) {
    const auto isNegativeIntegerFact = [](const EvalValue::ScalarValue& s) {
      if (scalarHasNonzeroImaginaryPart(s)) {
        return false;
      }
      SmInt n = 0;
      return tryGetExactSignedIntNoSmUIntWrapFromScalar(s, n) && n < 0;
    };
    bool negativeInteger = false;
    if (args[0].kind == ValueKind::Array) {
      for (const auto& elem : args[0].arr) {
        if (isNegativeIntegerFact(elem)) {
          negativeInteger = true;
          break;
        }
      }
    } else if (args[0].kind == ValueKind::Scalar) {
      negativeInteger = isNegativeIntegerFact(args[0].scalarValue);
    }
    if (negativeInteger) {
      ctx.failCall(CallErrorId::NonNegativeInteger, fnName);
      return makeScalar(0);
    }
    return builtinUnaryMath(ctx, fnName, BuiltinFunctionId::Fact, args, supportComplex, supportTime);
  }
#endif
  if (args[0].kind == ValueKind::Array) {
    if (args[0].arr.empty()) {
      return makeArrayFromScalars({});
    }
    std::vector<EvalValue> outVals;
    outVals.reserve(args[0].arr.size());
    for (const auto& elem : args[0].arr) {
      EvalValue one;
      if (!tryApplyFactorialRealNonNegative(elem, one)) {
        ctx.failCall(CallErrorId::NonNegativeInteger, fnName);
        return makeScalar(0);
      }
      outVals.push_back(std::move(one));
    }
    return makeArrayFromScalars(std::move(outVals));
  }
  EvalValue out;
  if (args[0].kind != ValueKind::Scalar || !tryApplyFactorialRealNonNegative(args[0].scalarValue, out)) {
    ctx.failCall(CallErrorId::NonNegativeInteger, fnName);
    return makeScalar(0);
  }
  return out;
}

EvalValue builtinDegRad(
    EvalContext& ctx,
    const std::string& fnName,
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args,
    bool supportComplex) {
  (void)supportComplex;
#if SMARTMATH_COMPLEX_NUMBERS
  if (rejectBuiltinArgsWithComplexImaginary(ctx, supportComplex, args)) {
    return makeScalar(0);
  }
#endif
  const bool toDeg = (id == BuiltinFunctionId::Deg);
  const auto convertAngle = [toDeg](const EvalValue::ScalarValue& s) -> EvalValue {
    const SmFloat x = s.scalar;
    return makeScalarMaybeExact(toDeg ? (x * 180.0 / kPi) : (x * kPi / 180.0));
  };
  if (args.size() == 1) {
    return mapUnaryEvalValue(args[0], convertAngle);
  }
  std::vector<EvalValue> inVals;
  if (!flattenArgsToScalars(args, inVals)) {
    return makeArrayFromScalars({});
  }
  std::vector<EvalValue> outVals;
  outVals.reserve(inVals.size());
  for (const auto& item : inVals) {
    outVals.emplace_back(convertAngle(item.scalarValue));
  }
  return makeArrayFromScalars(outVals);
}

EvalValue builtinPolarCart(
    EvalContext& ctx,
    const std::string& fnName,
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args,
    bool supportComplex) {
  const auto cartFromPolarScalars = [&](SmFloat rMag, SmFloat rAng) -> EvalValue {
#if SMARTMATH_COMPLEX_NUMBERS
    if (!supportComplex && std::fabs(rAng) > kTolLost1) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return makeScalar(0);
    }
    return makeScalarComplexFromFloats(rMag * calcCos(rAng), rMag * calcSin(rAng));
#else
    (void)supportComplex;
    if (std::fabs(rAng) > kTolLost1) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return makeScalar(0);
    }
    return makeScalarMaybeExact(rMag);
#endif
  };
  // Shared by cart((r,angle)) and cart(r,angle): both parts must be real scalars.
  const auto cartFromRealPolarPair = [&](const EvalValue::ScalarValue& rMagSv,
                                         const EvalValue::ScalarValue& rAngSv) -> EvalValue {
#if SMARTMATH_COMPLEX_NUMBERS
    if (scalarHasNonzeroImaginaryPart(rMagSv) || scalarHasNonzeroImaginaryPart(rAngSv)) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return makeScalar(0);
    }
#endif
    return cartFromPolarScalars(rMagSv.scalar, rAngSv.scalar);
  };

  if (id == BuiltinFunctionId::Polar) {
    EvalValue polarIn = makeScalar(0);
    if (!tryNormalizeUnaryScalarInput(args[0], polarIn)) {
      ctx.failCall(CallErrorId::ScalarValues, fnName);
      return makeScalar(0);
    }
    EvalValue outS = makeScalar(0);
    if (!smartmath_internal::tryUnaryComplexBuiltinSupport(
            supportComplex, BuiltinFunctionId::Polar, polarIn.scalarValue, outS)) {
      ctx.failCall(CallErrorId::Numeric, fnName);
      return makeScalar(0);
    }
    return outS;
  }

  if (args.size() == 1U) {
    // Scalar or 1-element array: same unwrap as polar, then cart identity (keep imag).
    // Do not treat a lone array element as polar magnitude with angle 0 (drops imag).
    EvalValue cartIn = makeScalar(0);
    if (tryNormalizeUnaryScalarInput(args[0], cartIn)) {
      EvalValue outS = makeScalar(0);
      if (!smartmath_internal::tryUnaryComplexBuiltinSupport(
              supportComplex, BuiltinFunctionId::Cart, cartIn.scalarValue, outS)) {
        ctx.failCall(CallErrorId::Numeric, fnName);
        return makeScalar(0);
      }
      return outS;
    }
    if (args[0].kind == ValueKind::Array && args[0].arr.size() == 2U) {
      return cartFromRealPolarPair(args[0].arr[0], args[0].arr[1]);
    }
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return makeScalar(0);
  }
  if (args.size() == 2U) {
    if (args[0].kind != ValueKind::Scalar || args[1].kind != ValueKind::Scalar) {
      ctx.fail(ParseErrorId::IncompatibleOperands);
      return makeScalar(0);
    }
    return cartFromRealPolarPair(args[0].scalarValue, args[1].scalarValue);
  }
  ctx.fail(ParseErrorId::IncompatibleOperands);
  return makeScalar(0);
}

namespace smartmath_internal {

// Always linked from MathParser.cpp so COMPLEX=0 builds can omit MathParserComplex.cpp.
bool tryUnaryComplexBuiltinSupport(
    bool supportComplex,
    BuiltinFunctionId id,
    const EvalValue::ScalarValue& sv,
    EvalValue& out) {
  const bool isCxComponentUnary =
      id == BuiltinFunctionId::Real || id == BuiltinFunctionId::Imag || id == BuiltinFunctionId::Phase ||
      id == BuiltinFunctionId::Polar || id == BuiltinFunctionId::Cart || id == BuiltinFunctionId::Conj;
#if SMARTMATH_COMPLEX_NUMBERS
  if (!supportComplex && !isCxComponentUnary) {
    return false;
  }
#else
  (void)supportComplex;
  if (!isCxComponentUnary) {
    return false;
  }
#endif
  SmFloat ar = 0.0;
  SmFloat ai = 0.0;
  scalarLoadCartesian(sv, ar, ai);
#if SMARTMATH_COMPLEX_NUMBERS
  if (!supportComplex && scalarHasNonzeroImaginaryPart(sv)) {
    return false;
  }
#endif
  switch (id) {
    case BuiltinFunctionId::Real: {
      ExactCartesianComponent cRe{};
      if (tryExtractExactRealComponent(sv, cRe)) {
        setScalarFromExactCartesianComponent(out, cRe);
      } else {
        out = makeScalarMaybeExact(ar);
        scalarClearImaginary(out.scalarValue);
      }
      return true;
    }
    case BuiltinFunctionId::Imag: {
#if SMARTMATH_COMPLEX_NUMBERS
      if (supportComplex) {
        ExactCartesianComponent cIm{};
        if (tryExtractExactImagComponent(sv, cIm)) {
          setScalarFromExactCartesianComponent(out, cIm);
        } else {
          out = makeScalar(ai);
          scalarClearImaginary(out.scalarValue);
        }
        return true;
      }
#endif
      out = makeScalar(ai);
      scalarClearImaginary(out.scalarValue);
      return true;
    }
    case BuiltinFunctionId::Phase:
      out = makeScalarMaybeExact(calcAtan2Basic(ai, ar));
      return true;
    case BuiltinFunctionId::Polar: {
      std::vector<EvalValue> elems;
      elems.emplace_back(makeScalarMaybeExact(calcHypotBasic(ar, ai)));
      elems.emplace_back(makeScalarMaybeExact(calcAtan2Basic(ai, ar)));
      out = makeArrayFromScalars(elems);
      return true;
    }
    case BuiltinFunctionId::Cart: {
#if SMARTMATH_COMPLEX_NUMBERS
      if (supportComplex) {
        ExactCartesianComponent cReCart{};
        ExactCartesianComponent cImCart{};
        if (tryExtractExactRealComponent(sv, cReCart) && tryExtractExactImagComponent(sv, cImCart)) {
          setScalarComplexFromExactCartesian(out, cReCart, cImCart);
        } else {
          out = makeScalarComplexFromFloats(ar, ai);
        }
        return true;
      }
#endif
      out = makeScalarMaybeExact(ar);
      scalarClearImaginary(out.scalarValue);
      return true;
    }
    case BuiltinFunctionId::Conj: {
#if SMARTMATH_COMPLEX_NUMBERS
      if (supportComplex) {
        ExactCartesianComponent cRe{};
        ExactCartesianComponent cIm{};
        ExactCartesianComponent cImConj{};
        if (tryExtractExactRealComponent(sv, cRe) && tryExtractExactImagComponent(sv, cIm)) {
          if (scalarHasNonzeroImaginaryPart(sv) && !tryNegateExactCartesianComponent(cIm, cImConj)) {
            out = makeScalarComplexFromFloats(ar, -ai);
          } else if (scalarHasNonzeroImaginaryPart(sv)) {
            setScalarComplexFromExactCartesian(out, cRe, cImConj);
          } else {
            setScalarComplexFromExactCartesian(out, cRe, cIm);
          }
        } else {
          out = makeScalarComplexFromFloats(ar, -ai);
        }
        return true;
      }
#endif
      out = makeScalarMaybeExact(ar);
      scalarClearImaginary(out.scalarValue);
      return true;
    }
#if SMARTMATH_COMPLEX_NUMBERS
    case BuiltinFunctionId::Int:
    case BuiltinFunctionId::Trunc:
    case BuiltinFunctionId::Floor:
    case BuiltinFunctionId::Ceil:
    case BuiltinFunctionId::Round:
      out = calcRoundingFnCartesian(id, sv, ar, ai);
      return true;
    case BuiltinFunctionId::Frac: {
      EvalValue::ScalarValue svFracRe;
      EvalValue::ScalarValue svFracIm;
      scalarSplitCartesianParts(sv, ar, ai, svFracRe, svFracIm);
      const EvalValue fracIntRe = calcRoundingFn(BuiltinFunctionId::Int, svFracRe);
      const EvalValue fracIntIm = calcRoundingFn(BuiltinFunctionId::Int, svFracIm);
      EvalValue fRe = makeScalar(ar - fracIntRe.scalarValue.scalar);
      EvalValue fIm = makeScalar(ai - fracIntIm.scalarValue.scalar);
      out = setScalarComplexFromEvalRealImagParts(fRe, fIm);
      return true;
    }
    case BuiltinFunctionId::Abs:
      if (!scalarHasNonzeroImaginaryPart(sv)) {
        out = applyAbsScalarValue(sv);
        return true;
      }
      if (!std::isfinite(ar) || !std::isfinite(ai)) {
        out = makeScalar(std::numeric_limits<SmFloat>::quiet_NaN());
      } else {
        out = makeScalarMaybeExact(calcHypotBasic(ar, ai));
      }
      return true;
    case BuiltinFunctionId::Sign: {
      // A real operand keeps the real sign (exact int; sign(nan) is nan, sign(+-inf) is +-1).
      if (!scalarHasNonzeroImaginaryPart(sv)) {
        return false;
      }
      const SmFloat mag = calcHypotBasic(ar, ai);
      if (mag == 0.0 || !std::isfinite(mag) || !std::isfinite(ar) || !std::isfinite(ai)) {
        out = makeScalarComplexFromFloats(0.0, 0.0);
      } else {
        out = makeScalarComplexFromFloats(ar / mag, ai / mag);
      }
      return true;
    }
    case BuiltinFunctionId::Fact: {
      if (ai == 0.0 && !scalarHasNonzeroImaginaryPart(sv)) {
        SmInt n = 0;
        const bool exactNeg =
            tryGetExactSignedIntNoSmUIntWrapFromScalar(sv, n) && n < 0;
        if (exactNeg || (nearlyInt(sv.scalar, n) && n < 0)) {
          return false;
        }
        if (tryGetExactSignedIntNoSmUIntWrapFromScalar(sv, n) && n >= 0) {
          if (n <= kMaxFactorialArg) {
            out = makeScalarInt(factorialInt(static_cast<int>(n)));
            return true;
          }
          out = makeScalar(factorialScalarFloatFromInt(n));
          return true;
        }
      }
      SmFloat gr = 0.0;
      SmFloat gi = 0.0;
      complexGamma(ar + 1.0, ai, gr, gi);
      out = makeScalarComplexFromFloats(gr, gi);
      return true;
    }
#endif
    default:
      return false;
  }
}

EvalValue applyUnaryBuiltin(
    bool supportComplex,
    BuiltinFunctionId id,
    const EvalValue::ScalarValue& sv,
    bool& trigOutOfRange,
    bool& realUnaryOk) {
  EvalValue cxOut = makeScalar(0);
  if (tryUnaryComplexBuiltinSupport(supportComplex, id, sv, cxOut)) {
    return cxOut;
  }

  const SmFloat x = sv.scalar;
#if SMARTMATH_COMPLEX_NUMBERS
  EvalValue overlayOut = makeScalar(0);
  if (applyUnaryComplexMathOverlay(supportComplex, id, sv, trigOutOfRange, realUnaryOk, overlayOut)) {
    return overlayOut;
  }
#else
  (void)supportComplex;
#endif

  switch (kUnaryScalarKind[static_cast<std::size_t>(id)]) {
    case UnaryScalarKind::PrimaryTrig: {
      if (!std::isfinite(x)) {
        return makeScalar(std::numeric_limits<SmFloat>::quiet_NaN());
      }
      if (!isTrigRadiansInRange(x)) {
        trigOutOfRange = true;
        return makeScalar(0);
      }
      const SmFloat tr =
          (id == BuiltinFunctionId::Sin) ? calcSin(x) :
          (id == BuiltinFunctionId::Cos) ? calcCos(x) :
                                          calcTan(x);
      // Finite snap results 0 / +-1 keep SmInt metadata; unsnapped and +-inf stay float.
      if (std::isfinite(tr) && (tr == 0.0 || tr == 1.0 || tr == -1.0)) {
        return makeScalarInt(static_cast<SmInt>(tr));
      }
      return makeScalarMaybeExact(tr);
    }
    case UnaryScalarKind::InverseTrig:
      if (id == BuiltinFunctionId::Asin) {
        return makeScalarMaybeExact(std::asin(x));
      }
      if (id == BuiltinFunctionId::Acos) {
        return makeScalarMaybeExact(std::acos(x));
      }
      return makeScalarMaybeExact(std::atan(x));
    case UnaryScalarKind::HyperbolicTrig:
      if (id == BuiltinFunctionId::Sinh) {
        return makeScalarMaybeExact(std::sinh(x));
      }
      if (id == BuiltinFunctionId::Cosh) {
        return makeScalarMaybeExact(std::cosh(x));
      }
      return makeScalarMaybeExact(std::tanh(x));
    case UnaryScalarKind::InverseHyperbolicTrig:
      if (id == BuiltinFunctionId::Acosh) {
        return makeScalarMaybeExact(std::acosh(x));
      }
      if (id == BuiltinFunctionId::Asinh) {
        if (std::fabs(x) > kLargeMagnitudeMin && std::isfinite(x)) {
          return makeScalarMaybeExact(std::copysign(std::log(std::fabs(x)) + std::log(2.0), x));
        }
        return makeScalarMaybeExact(std::asinh(x));
      }
      return makeScalarMaybeExact(std::atanh(x));
    case UnaryScalarKind::Exp:
      return makeScalarMaybeExact(std::exp(x));
    case UnaryScalarKind::Ln:
      return makeScalarMaybeExact(std::log(x));
    case UnaryScalarKind::Log10:
      return makeScalarMaybeExact(std::log10(x));
    case UnaryScalarKind::Sqrt:
      return applyUnarySqrtEval(supportComplex, sv);
    case UnaryScalarKind::Sqr: {
      EvalValue sqrOut;
      if (tryApplySqrExactScalar(sv, sqrOut)) {
        return sqrOut;
      }
      return makeScalarMaybeExact(x * x);
    }
    case UnaryScalarKind::Rounding:
      return calcRoundingFn(id, sv);
    case UnaryScalarKind::Frac:
      return makeScalarMaybeExact(x - std::trunc(x));
    case UnaryScalarKind::Abs:
      return applyAbsScalarValue(sv);
    case UnaryScalarKind::Sign:
      if (std::isnan(x)) {
        return makeScalar(x);
      }
      if (sv.hasExactSmInt()) {
        return makeScalarInt((sv.exactInt > 0) ? 1 : ((sv.exactInt < 0) ? -1 : 0));
      }
      if (sv.hasExactSmUInt()) {
        return makeScalarInt((sv.exactUInt == 0u) ? 0 : 1);
      }
      return makeScalarInt((x > 0.0) ? 1 : ((x < 0.0) ? -1 : 0));
    case UnaryScalarKind::Deg:
      return makeScalarMaybeExact(x * 180.0 / kPi);
    case UnaryScalarKind::Rad:
      return makeScalarMaybeExact(x * kPi / 180.0);
    case UnaryScalarKind::None:
    default:
      realUnaryOk = false;
      break;
  }
  return makeScalar(0);
}
}  // namespace smartmath_internal

EvalValue builtinUnaryMath(
    EvalContext& ctx,
    const std::string& fnName,
    BuiltinFunctionId id,
    const std::vector<EvalValue>& args,
    bool supportComplex,
    bool supportTime) {
#if SMARTMATH_TIME_VALUES
  if (evalValueInvolvesTime(args[0], supportTime)) {
    ctx.fail(ParseErrorId::IncompatibleOperands);
    return makeScalar(0);
  }
#else
  (void)supportTime;
#endif
  bool realUnaryOk = true;
  bool trigOutOfRange = false;
  const EvalValue result = mapUnaryEvalValue(args[0], [&](const EvalValue::ScalarValue& s) -> EvalValue {
    return smartmath_internal::applyUnaryBuiltin(supportComplex, id, s, trigOutOfRange, realUnaryOk);
  });
  if (trigOutOfRange) {
    ctx.failCall(CallErrorId::Numeric, fnName);
    return makeScalar(0);
  }
  if (!realUnaryOk) {
    ctx.fail(ParseErrorId::InternalUnaryMathBuiltin);
    return makeScalar(0);
  }
  return result;
}

EvalValue builtinLog(
    EvalContext& ctx,
    const std::vector<EvalValue>& args,
    bool supportComplex,
    bool supportTime) {
  return builtinMapBinaryTwoArg(
      ctx,
      getFunctionName(BuiltinFunctionId::Log),
      BuiltinFunctionId::Log,
      args,
      false,
      true,
      supportComplex,
      supportTime);
}

MathParser::EvalValue MathParser::runBoundProgram(
    EvalContext& ctx,
    const std::vector<AstStatement>& program,
    const std::unordered_map<std::string, EvalValue>* localVars,
    bool suppressBareFunctionTailHint) {
  EvalContext sub;
  sub.maxEvalDepthOverride = ctx.maxEvalDepthOverride;
  sub.evalDepth = ctx.evalDepth + 1;
  sub.userFunctionCallStack = ctx.userFunctionCallStack;
  sub.suppressBareFunctionTailHint = suppressBareFunctionTailHint;
  // Nested callable bodies must not publish session `ans`. Only the top-level
  // program commits the last successful result.
  EvalValue v = runCompiledProgram(sub, program, localVars, false, false);
  if (!finishSubEvalFromCompiledProgram(ctx, sub)) {
    return makeScalar(0);
  }
  return v;
}

MathParser::EvalValue MathParser::evalUserFunctionCall(
    EvalContext& ctx,
    const std::string& fnName,
    const std::vector<EvalValue>& args,
    const std::unordered_map<std::string, EvalValue>* /*scopedVars*/) {
  // Heap trampoline: forwarding UDF chains iterate here instead of OS-recursing.
  std::string currentName = fnName;
  std::vector<EvalValue> currentArgs = args;
  int depth = ctx.evalDepth;
  // Wrappers peeled off f(x)=abs(g(x)) (and unary towers) while the user call iterates.
  struct TailWrap {
    bool unary = false;
    char unaryOp = 0;
    std::string name;
    BuiltinFunctionId builtin = BuiltinFunctionId::Count;
  };
  std::vector<TailWrap> pendingWraps;

  std::vector<std::string> localUserFunctionCallStack;
  std::vector<std::string>* const callStack =
      ctx.userFunctionCallStack ? ctx.userFunctionCallStack : &localUserFunctionCallStack;
  const std::size_t callStackBase = callStack->size();
  struct CallStackTrimGuard {
    std::vector<std::string>* stack;
    std::size_t base;
    CallStackTrimGuard(std::vector<std::string>* s, std::size_t b) : stack(s), base(b) {}
    ~CallStackTrimGuard() {
      if (stack != nullptr && stack->size() > base) {
        stack->resize(base);
      }
    }
  } trimGuard{callStack, callStackBase};

  while (true) {
    if (failCallableEvalDepth(ctx, currentName, depth)) {
      return makeScalar(0);
    }
    UserFunction* cur = nullptr;
    if (!tryResolveUserFunctionForCall(ctx, currentName, currentArgs.size(), callStack, cur)) {
      return makeScalar(0);
    }
    // cur points into userFunctions_. The table is not grown or swap-erased while
    // this call is running; a later statement may define another function after return.
    callStack->push_back(currentName);

    std::unordered_map<std::string, EvalValue> localVars;
    localVars.reserve(cur->params.size());
    for (std::size_t i = 0; i < cur->params.size(); ++i) {
      localVars.emplace(cur->params[i], std::move(currentArgs[i]));
    }

    if (cur->compiledProgram.empty()) {
      ctx.fail(ParseErrorId::InternalEvalError);
      return makeScalar(0);
    }

    if (cur->compiledProgram.size() == 1 && cur->compiledProgram[0].kind == AstStatement::Kind::Expr &&
        cur->compiledProgram[0].expr) {
      // f(x)=abs(g(x)) is not a bare tail call. Peel unary / single-arg builtin
      // wrappers onto the heap and keep iterating the user call they wrap.
      const Expr* leaf = cur->compiledProgram[0].expr.get();
      std::vector<TailWrap> peeled;
      while (leaf != nullptr) {
        if (leaf->tag == Expr::Tag::Unary && leaf->child) {
          TailWrap wrap;
          wrap.unary = true;
          wrap.unaryOp = leaf->unaryOp;
          peeled.push_back(std::move(wrap));
          leaf = leaf->child.get();
          continue;
        }
        if (leaf->tag == Expr::Tag::Call && leaf->elements.size() == 1 && leaf->elements[0]) {
          BuiltinFunctionId bid = leaf->builtinFunctionId;
          const bool isBuiltin =
              (bid != BuiltinFunctionId::Count) || tryGetBuiltinFunctionId(leaf->name, bid);
          if (isBuiltin) {
            TailWrap wrap;
            wrap.name = leaf->name;
            wrap.builtin = bid;
            peeled.push_back(std::move(wrap));
            leaf = leaf->elements[0].get();
            continue;
          }
        }
        break;
      }
      if (leaf != nullptr && leaf->tag == Expr::Tag::Call) {
        BuiltinFunctionId bid = leaf->builtinFunctionId;
        const bool isBuiltin =
            (bid != BuiltinFunctionId::Count) || tryGetBuiltinFunctionId(leaf->name, bid);
        if (!isBuiltin) {
          EvalContext sub;
          sub.maxEvalDepthOverride = ctx.maxEvalDepthOverride;
          sub.evalDepth = depth + 1;
          sub.userFunctionCallStack = callStack;
          std::vector<EvalValue> nextArgs;
          nextArgs.reserve(leaf->elements.size());
          for (const auto& ch : leaf->elements) {
            nextArgs.emplace_back(evalExpr(*ch, sub, &localVars));
            if (sub.parseError) {
              finishSubEvalFromCompiledProgram(ctx, sub);
              return makeScalar(0);
            }
          }
          if (!finishSubEvalFromCompiledProgram(ctx, sub)) {
            return makeScalar(0);
          }
          normalizeCallArgs(nextArgs);
          pendingWraps.insert(pendingWraps.end(), peeled.begin(), peeled.end());
          currentName = leaf->name;
          currentArgs = std::move(nextArgs);
          depth += 1;
          continue;
        }
      }
    }

    const int savedDepth = ctx.evalDepth;
    ctx.evalDepth = depth;
    ctx.userFunctionCallStack = callStack;
    EvalValue out = runBoundProgram(ctx, cur->compiledProgram, &localVars, false);
    ctx.evalDepth = savedDepth;
    if (ctx.parseError) {
      return out;
    }
    for (std::size_t wi = pendingWraps.size(); wi-- > 0;) {
      const TailWrap& wrap = pendingWraps[wi];
      if (wrap.unary) {
        if (!applyUnaryOpToValue(ctx, wrap.unaryOp, out)) {
          return makeScalar(0);
        }
        continue;
      }
      std::vector<EvalValue> wrapArgs;
      wrapArgs.push_back(std::move(out));
      out = evalFunctionCall(ctx, wrap.name, std::move(wrapArgs), wrap.builtin, nullptr);
      if (ctx.parseError) {
        return out;
      }
    }
    return out;
  }
}

MathParser::EvalValue MathParser::evalFunctionCall(
    EvalContext& ctx,
    const std::string& fnName,
    std::vector<EvalValue>&& args,
    BuiltinFunctionId preboundId,
    const std::unordered_map<std::string, EvalValue>* scopedVars) {
  normalizeCallArgs(args);

  BuiltinFunctionId id = preboundId;
  if (id == BuiltinFunctionId::Count && !tryGetBuiltinFunctionId(fnName, id)) {
    return evalUserFunctionCall(ctx, fnName, args, scopedVars);
  }
  if (!validateBuiltinArgs(ctx, fnName, id, args)) {
    return makeScalar(0);
  }
  if (!validateBuiltinCallArity(ctx, fnName, id, args)) {
    return makeScalar(0);
  }

  switch (getBuiltinCategory(id)) {
    case BuiltinCategory::Sortby:
      return builtinSortby(ctx, fnName, args, scopedVars);
    case BuiltinCategory::Filter:
      return builtinFilter(ctx, fnName, args, scopedVars);
    case BuiltinCategory::Ratio:
      return builtinRatio(
          ctx, fnName, args, getSupportComplexNumbers(), getSupportTimeValues());
    case BuiltinCategory::TimeUnit:
      return builtinTimeUnit(ctx, fnName, id, args, getSupportTimeValues());
    case BuiltinCategory::ArrayTransform:
      if (id == BuiltinFunctionId::Unpack) {
        return builtinUnpack(ctx, args);
      }
      if (id == BuiltinFunctionId::Len) {
        return builtinLen(ctx, args);
      }
      return builtinSortFamily(
          ctx, fnName, id, args, getSupportComplexNumbers(), getSupportTimeValues());
    case BuiltinCategory::Repeat:
      return builtinRepeat(
          ctx, fnName, args, getSupportComplexNumbers(), getSupportTimeValues());
    case BuiltinCategory::Range:
      return builtinRange(
          ctx, fnName, args, getSupportComplexNumbers(), getSupportTimeValues());
    case BuiltinCategory::Aggregate:
      return builtinAggregateFamily(
          ctx, fnName, id, args, getSupportComplexNumbers(), getSupportTimeValues());
    case BuiltinCategory::BaseFormat:
      return builtinBaseFormat(ctx, fnName, id, args);
    case BuiltinCategory::Pow:
      return builtinPow(ctx, args, getSupportComplexNumbers(), getSupportTimeValues());
    case BuiltinCategory::ScalarBinary:
      return builtinScalarBinaryFamily(
          ctx, fnName, id, args, getSupportComplexNumbers(), getSupportTimeValues());
    case BuiltinCategory::Rand:
      return builtinRand(ctx, args);
    case BuiltinCategory::Mod:
      return builtinModCall(ctx, args, getSupportComplexNumbers());
    case BuiltinCategory::Factorial:
      return builtinFactorial(ctx, fnName, args, getSupportComplexNumbers(), getSupportTimeValues());
#if SMARTMATH_FACTORINT
    case BuiltinCategory::Factorint:
      return smartmath_internal::builtinFactorint(
          ctx, fnName, args, getSupportComplexNumbers());
#endif
    case BuiltinCategory::DegRad:
      return builtinDegRad(ctx, fnName, id, args, getSupportComplexNumbers());
    case BuiltinCategory::Log:
      return builtinLog(ctx, args, getSupportComplexNumbers(), getSupportTimeValues());
    case BuiltinCategory::UnaryMath:
      return builtinUnaryMath(ctx, fnName, id, args, getSupportComplexNumbers(), getSupportTimeValues());
    case BuiltinCategory::PolarCart:
      return builtinPolarCart(ctx, fnName, id, args, getSupportComplexNumbers());
    case BuiltinCategory::Iif:
    case BuiltinCategory::IsInstance:
      ctx.fail(ParseErrorId::InternalEvalError);
      return makeScalar(0);
    case BuiltinCategory::Unknown:
      break;
  }
  appendUniqueName(ctx.unknownFuncsText, fnName);
  ctx.referencedUnresolvedName = true;
  return makeScalar(0);
}

bool MathParser::prepareCompileParseSource(
    const std::string& mathExpression,
    EvalContext& ctx,
    std::string& ownedParseBuffer,
    bool& strippedTrailingSemicolon) {
  ownedParseBuffer.clear();
  ctx.sourceExpr.clear();
  strippedTrailingSemicolon = false;
  const char* text = mathExpression.data();
  const std::size_t len = mathExpression.size();
  const bool hadLineComment = parseSourceHasLineComment(text, len);
  // Always own the parse buffer so ``p`` stays inside ``sourceExpr`` for at-col snippets.
  if (hadLineComment) {
    ownedParseBuffer = stripLineComments(mathExpression);
  } else {
    ownedParseBuffer = mathExpression;
  }
  if (hadLineComment || parseSourceNeedsTrailingSemicolonStrip(text, len)) {
    strippedTrailingSemicolon = stripTrailingSemicolonsForTopLevelInput(ownedParseBuffer);
  }
  if (ownedParseBuffer.empty()) {
    return false;
  }
  if (ownedParseBuffer.size() > kParserMaxExprLen) {
    ctx.fail(STR_EXPRESSION_IS_TOO_LONG);
    return false;
  }
  ctx.sourceExpr = std::move(ownedParseBuffer);
  ctx.p = ctx.sourceExpr.c_str();
  ctx.start = ctx.p;
  return true;
}

bool MathParser::compile(const std::string& mathExpression) {
  resetCompileState();

  EvalContext ctx;
  seedEvalDepthOverride(ctx, maxEvalDepthOverride_);
  std::string ownedParseBuffer;
  bool strippedTrailingSemicolon = false;
  if (!prepareCompileParseSource(mathExpression, ctx, ownedParseBuffer, strippedTrailingSemicolon)) {
    if (ctx.parseError) {
      lastError_ = ctx.errorText;
      compiled_.program.clear();
      return false;
    }
    if (parseSourceHasLineComment(mathExpression.data(), mathExpression.size())) {
      compiled_.program.clear();
      compiled_.hasAssignments = false;
      compiled_.scalarOnly = true;
      compiled_.ready = true;
      compiled_.boundVariablesVersion = variablesVersion_;
      return true;
    }
    if (!mathExpression.empty()) {
      lastError_ = STR_EMPTY_STATEMENT;
    }
    return false;
  }
  // Path C only: parseProgram leaves ';' in ctx.p (Path B); suppress applies after strip above.
  ctx.suppressBareFunctionTailHint = strippedTrailingSemicolon;

  std::vector<AstStatement> program;
  // A failed single-expression parse already has the diagnostic and may have left ``p`` mid-input.
  // Do not retry from that cursor: multi-statement and ``name(...)`` defs return false with no error.
  bool compiledOk = tryCompileSingleExpressionProgram(ctx, program);
  if (!compiledOk && !ctx.parseError) {
    compiledOk = parseProgram(ctx, program);
  }
  if (!compiledOk || ctx.parseError) {
    if (!ctx.parseError) {
      ctx.fail(ParseErrorId::ParseFailed);
    }
    lastError_ = ctx.errorText;
    compiled_.program.clear();
    return false;
  }
  skipSpaces(ctx.p);
  if (!ctx.parseError && *ctx.p != '\0') {
    // Match Basic statement leftover: ``)`` / ``]`` have their own texts; "2 sin(1)", "2b" stay unexpected token.
    // UDF/lambda body leftovers still use UnexpectedInput via the body helpers.
    ctx.failLeftoverAfterExpression(ParseErrorId::UnexpectedToken);
  }
  if (ctx.parseError) {
    lastError_ = ctx.errorText;
    compiled_.program.clear();
    return false;
  }
  compiled_.program = std::move(program);
  compiled_.rootSourceExpr = std::move(ctx.sourceExpr);
  compiled_.hasAssignments = std::any_of(
      compiled_.program.begin(),
      compiled_.program.end(),
      [](const AstStatement& st) {
        return st.kind == AstStatement::Kind::Assign || st.kind == AstStatement::Kind::IndexAssign;
      });
  bindCompiledVariableRefs(compiled_);
  compiled_.scalarOnly = programIsScalarOnly(compiled_.program);
  compiled_.ready = true;
  return true;
}

void MathParser::evaluate() {
  resetEvaluateState();

  EvalContext ctx;
  seedEvalDepthOverride(ctx, maxEvalDepthOverride_);
  std::vector<std::string> userFunctionCallStack;
  ctx.userFunctionCallStack = &userFunctionCallStack;
  if (!prepareEvaluate(ctx)) {
    return;
  }
  if (compiled_.program.empty()) {
    return;
  }
  EvalValue out = runCompiledProgram(ctx, compiled_.program, nullptr, compiled_.scalarOnly, true);
  finalizeEvaluate(ctx, std::move(out));
}

void MathParser::resetCompileState() {
  hasResult_ = false;
  lastError_.clear();
  compiled_.program.clear();
  compiled_.rootSourceExpr.clear();
  compiled_.ready = false;
  compiled_.scalarOnly = false;
  compiled_.hasAssignments = false;
  compiled_.boundVariablesVersion = static_cast<std::size_t>(-1);
}

void MathParser::resetEvaluateState() {
  hasResult_ = false;
  lastError_.clear();
  lastResult_ = makeScalar(0);
}

bool MathParser::prepareEvaluate(EvalContext& ctx) {
  ctx.start = nullptr;
  ctx.p = nullptr;
  ctx.sourceExpr = compiled_.rootSourceExpr;
  if (!compiled_.ready) {
    lastError_ = STR_NOTHING_COMPILED_SEMICOLON_CALL_COMPILE_PAR;
    return false;
  }
  if (compiled_.boundVariablesVersion != variablesVersion_) {
    bindCompiledVariableRefs(compiled_);
  }
  return true;
}

bool MathParser::finalizeEvaluate(EvalContext& ctx, EvalValue&& out) {
  if (ctx.parseError) {
    lastError_ = ctx.errorText;
    return false;
  }
  if (trySetUnknownNameError(ctx)) {
    return false;
  }
  lastResult_ = std::move(out);
  hasResult_ = true;
  return true;
}

void MathParser::parseAndEvaluate(const std::string& mathExpression) {
  if (!compile(mathExpression)) {
    return;
  }
  evaluate();
}

MathParser::RawResult MathParser::parseAndEvaluateRaw(const std::string& mathExpression) {
  if (!compile(mathExpression)) {
    return RawResult{};
  }
  evaluate();
  if (!lastError_.empty() || !hasResult_) {
    return RawResult{};
  }
  return toRawResult(lastResult_);
}

std::string MathParser::addUserFunction(const std::string& mathExpression) {
  EvalContext ctx;
  seedEvalDepthOverride(ctx, maxEvalDepthOverride_);
  ctx.sourceExpr = stripLineComments(mathExpression);
  const bool nonemptyAfterLineComment = !ctx.sourceExpr.empty();
  stripTrailingSemicolonsForTopLevelInput(ctx.sourceExpr);
  if (ctx.sourceExpr.empty()) {
    if (nonemptyAfterLineComment) {
      return STR_EMPTY_STATEMENT;
    }
  }
  ctx.p = ctx.sourceExpr.c_str();
  ctx.start = ctx.p;
  ctx.isRootInputExpr = true;

  std::string fnName;
  std::vector<std::string> fnParams;
  std::string fnExpr;
  if (!parseFunctionDefinition(ctx, fnName, fnParams, fnExpr)) {
    return STR_INVALID_USER_FUNCTION_EXPRESSION;
  }

  skipSpaces(ctx.p);
  if (*ctx.p != '\0') {
    return STR_UNEXPECTED_CONTENT_AFTER_FUNCTION_DEFINITION;
  }

  std::shared_ptr<smartmath_internal::BoundProgram> prepared;
  const std::string udfErr = getUserFunctionDefinitionErrorText(fnName, fnParams, fnExpr, true, &prepared);
  if (!udfErr.empty()) return udfErr;

  UserFunction definedFn{fnName, fnParams, fnExpr};
  if (!takePreparedUserFunctionProgram(definedFn, prepared)) {
    return STR_INTERNAL_EVAL_ERROR;
  }
  upsertUserFunction(std::move(definedFn));
  return "";
}

MathParser::UserFunction* MathParser::findUserFunction(const std::string& fnName) {
  auto it = userFunctionIndex_.find(fnName);
  if (it == userFunctionIndex_.end()) {
    return nullptr;
  }
  return &userFunctions_[it->second];
}

const MathParser::UserFunction* MathParser::findUserFunction(const std::string& fnName) const {
  auto it = userFunctionIndex_.find(fnName);
  if (it == userFunctionIndex_.end()) {
    return nullptr;
  }
  return &userFunctions_[it->second];
}

void MathParser::upsertUserFunction(UserFunction uf) {
  removeVariableByName(uf.name);
  auto it = userFunctionIndex_.find(uf.name);
  if (it != userFunctionIndex_.end()) {
    userFunctions_[it->second] = std::move(uf);
    return;
  }
  userFunctions_.push_back(std::move(uf));
  userFunctionIndex_[userFunctions_.back().name] = userFunctions_.size() - 1;
}
