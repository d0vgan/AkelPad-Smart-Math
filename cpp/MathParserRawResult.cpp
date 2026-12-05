#include "MathParser.hpp"
#include "MathParserInternal.hpp"

#include <cmath>

void MathParser::RawResult::CartesianScalar::clear() {
  kind = ScalarKind::SmFloatingPoint;
  floatingPoint = 0.0;
}

bool MathParser::RawResult::CartesianScalar::isZero() const {
  switch (kind) {
  case ScalarKind::SmInt:
  case ScalarKind::Time:
    return intValue == 0;
  case ScalarKind::SmUInt:
    return uintValue == 0;
  case ScalarKind::Rational:
#if SMARTMATH_FACTORINT
  case ScalarKind::IntPower:
#endif
    return rational.numerator == 0;
  case ScalarKind::SmFloatingPoint:
  case ScalarKind::Complex:
    break;
  }
  if (std::isnan(floatingPoint)) {
    return false;
  }
  return floatingPoint == 0.0;
}

void MathParser::RawResult::clear() {
  kind = Kind::None;
  scalar.kind = ScalarKind::SmFloatingPoint;
  scalar.real.clear();
  scalar.imag.clear();
  array.clear();
}

namespace smartmath_internal {

MathParser::RawResult::CartesianScalar rawCartesianAssignReducedRational(SmInt num,
                                                                                    SmUInt den) {
  MathParser::RawResult::CartesianScalar out;
  SmInt n = num;
  SmUInt d = den;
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
  if (d == 1u) {
    out.kind = MathParser::RawResult::ScalarKind::SmInt;
    out.intValue = n;
  } else {
    out.kind = MathParser::RawResult::ScalarKind::Rational;
    out.rational.numerator = n;
    out.rational.denominator = d;
  }
  return out;
}

#if SMARTMATH_COMPLEX_NUMBERS
namespace {
bool rawResultScalarHasNonzeroImaginaryPart(const EvalValue::ScalarValue& s) {
  if (s.imag != 0.0) {
    return true;
  }
  return s.hasImagExactSmInt() && s.imagExactInt != 0;
}
}  // namespace
#endif

MathParser::RawResult::CartesianScalar toRawCartesianScalar(const EvalValue::ScalarValue& v, bool imagPart) {
  MathParser::RawResult::CartesianScalar out;
  if (!imagPart) {
#if SMARTMATH_TIME_VALUES
    if (v.scalarKind == ScalarKind::Time) {
      out.kind = MathParser::RawResult::ScalarKind::Time;
      out.intValue = timeTotalMsFromScalarValue(v);
      return out;
    }
#endif
    if (v.hasRenderRational() && (v.hasExactSmUIntMetadata() || v.exactUInt != 0)) {
      return rawCartesianAssignReducedRational(v.exactInt, v.exactUInt);
    }
#if SMARTMATH_FACTORINT
    if (v.hasRenderIntPower() && v.imagExactUInt > 1u) {
      out.kind = MathParser::RawResult::ScalarKind::IntPower;
      out.rational.numerator = v.imagExactInt;
      out.rational.denominator = v.imagExactUInt;
      return out;
    }
#endif
    if (v.hasExactSmInt()) {
      out.kind = MathParser::RawResult::ScalarKind::SmInt;
      out.intValue = v.exactInt;
      return out;
    }
    if (v.hasExactSmUInt()) {
      out.kind = MathParser::RawResult::ScalarKind::SmUInt;
      out.uintValue = v.exactUInt;
      return out;
    }
    if (v.scalarKind == ScalarKind::SmInt) {
      out.kind = MathParser::RawResult::ScalarKind::SmInt;
      out.intValue = v.exactInt;
      return out;
    }
    if (v.scalarKind == ScalarKind::SmUInt) {
      out.kind = MathParser::RawResult::ScalarKind::SmUInt;
      out.uintValue = v.exactUInt;
      return out;
    }
    out.kind = MathParser::RawResult::ScalarKind::SmFloatingPoint;
    out.floatingPoint = v.scalar;
    return out;
  }

#if SMARTMATH_COMPLEX_NUMBERS
  if (v.hasImagRenderRational() && (v.hasImagExactSmUIntMetadata() || v.imagExactUInt != 0)) {
    return rawCartesianAssignReducedRational(v.imagExactInt, v.imagExactUInt);
  }
  if (v.hasImagExactSmInt()) {
    out.kind = MathParser::RawResult::ScalarKind::SmInt;
    out.intValue = v.imagExactInt;
    return out;
  }
  if (v.hasImagExactSmUInt()) {
    if (v.imagExactUInt <= static_cast<SmUInt>(kIntMax)) {
      out.kind = MathParser::RawResult::ScalarKind::SmInt;
      out.intValue = static_cast<SmInt>(v.imagExactUInt);
    } else {
      out.kind = MathParser::RawResult::ScalarKind::SmUInt;
      out.uintValue = v.imagExactUInt;
    }
    return out;
  }
  out.kind = MathParser::RawResult::ScalarKind::SmFloatingPoint;
  out.floatingPoint = v.imag;
#endif
  return out;
}

MathParser::RawResult::Scalar toRawScalar(const EvalValue::ScalarValue& v) {
  MathParser::RawResult::Scalar out;
#if SMARTMATH_COMPLEX_NUMBERS
  if (rawResultScalarHasNonzeroImaginaryPart(v)) {
    out.kind = MathParser::RawResult::ScalarKind::Complex;
    out.real = toRawCartesianScalar(v, false);
    out.imag = toRawCartesianScalar(v, true);
    return out;
  }
#endif
  out.real = toRawCartesianScalar(v, false);
  out.kind = out.real.kind;
  out.imag.clear();
  return out;
}

MathParser::RawResult toRawResult(const EvalValue& v) {
  MathParser::RawResult out;
  if (v.kind == ValueKind::DefinedFunction) {
    return out;
  }
  if (v.kind == ValueKind::Scalar) {
    out.kind = MathParser::RawResult::Kind::Scalar;
    out.scalar = toRawScalar(v.scalarValue);
    return out;
  }

  out.kind = MathParser::RawResult::Kind::Array;
  out.array.reserve(v.arr.size());
  for (std::size_t i = 0; i < v.arr.size(); ++i) {
    out.array.push_back(toRawScalar(v.arr[i]));
  }
  return out;
}


}  // namespace smartmath_internal
