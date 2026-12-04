#include once "crt.bi"
#include once "Inc\MathParser.bi"
#include once "Inc\PtrStack.bi"
#include once "MathParserRawResult.bas"

'' SM_FIXED_WIDTH_BEGIN: CRT libm is double based; the Lib* wrappers below are the only callers (retarget SmFloat there).
extern "C"
declare function acosh (byval x as double) as double
declare function asinh (byval x as double) as double
declare function atanh (byval x as double) as double
'' CRT tan. sin/cos are loaded from msvcrt at runtime: the mingw import spills to x87 fsin/fcos.
'' The pointer is cdecl. A plain function pointer is stdcall on 32-bit and crashes the gcc DLL build.
declare function libc_tan alias "tan" (byval x as double) as double
declare function libc_log10 alias "log10" (byval x as double) as double
declare function libc_frexp alias "frexp" (byval x as double, byref ex as long) as double
declare function libc_ldexp alias "ldexp" (byval x as double, byval ex as long) as double
'' CRT fmod, not FB's float Mod (same large-magnitude reason as sin/cos/tan).
declare function libc_fmod alias "fmod" (byval x as double, byval y as double) as double
'' Exact x*y+z rounded once. The trig multiple test must not use x - n*x_mult (x87 widens that).
declare function libc_fma alias "fma" (byval x as double, byval y as double, byval z as double) as double
end extern

private function CrtLibm() as any ptr
  static h as any ptr = 0
  if h = 0 then h = dylibload("msvcrt.dll")
  return h
end function

private function LibSin(byval x as SmFloat) as SmFloat
  static fn as function cdecl(byval as double) as double = 0
  if fn = 0 then fn = dylibsymbol(CrtLibm(), "sin")
  return fn(x)
end function

private function LibCos(byval x as SmFloat) as SmFloat
  static fn as function cdecl(byval as double) as double = 0
  if fn = 0 then fn = dylibsymbol(CrtLibm(), "cos")
  return fn(x)
end function
'' SM_FIXED_WIDTH_END

private function LibTan(byval x as SmFloat) as SmFloat
  return libc_tan(x)
end function

private function LibLog10(byval x as SmFloat) as SmFloat
  return libc_log10(x)
end function

private function LibFrexp(byval x as SmFloat, byref ex as Long) as SmFloat
  return libc_frexp(x, ex)
end function

private function LibLdexp(byval x as SmFloat, byval ex as Long) as SmFloat
  return libc_ldexp(x, ex)
end function

private function LibFmod(byval x as SmFloat, byval y as SmFloat) as SmFloat
  return libc_fmod(x, y)
end function

private function LibFma(byval x as SmFloat, byval y as SmFloat, byval z as SmFloat) as SmFloat
  return libc_fma(x, y, z)
end function

const FB_STR_AT as string = " at "
const FB_STR_LINE_1_PREFIX as string = "line 1, "
const FB_STR_COL as string = "col "
const FB_STR_COLON as string = ":  "
const FB_STR_COMMA as string = ", "
const FB_STR_RAND as string = "rand"
const FB_STR_RANDOM as string = "random"
const FB_STR_BIN as string = "bin"
const FB_STR_HEX as string = "hex"
const FB_STR_OCT as string = "oct"
const FB_STR_POW as string = "pow"
const FB_STR_ATAN2 as string = "atan2"
const FB_STR_SIN as string = "sin"
const FB_STR_COS as string = "cos"
const FB_STR_TAN as string = "tan"
const FB_STR_ASIN as string = "asin"
const FB_STR_ARCSIN as string = "arcsin"
const FB_STR_ACOS as string = "acos"
const FB_STR_ARCCOS as string = "arccos"
const FB_STR_ATAN as string = "atan"
const FB_STR_ARCTAN as string = "arctan"
const FB_STR_SINH as string = "sinh"
const FB_STR_COSH as string = "cosh"
const FB_STR_TANH as string = "tanh"
const FB_STR_ACOSH as string = "acosh"
const FB_STR_ASINH as string = "asinh"
const FB_STR_ATANH as string = "atanh"
const FB_STR_EXP as string = "exp"
const FB_STR_LOG as string = "log"
const FB_STR_LN as string = "ln"
const FB_STR_LOG10 as string = "log10"
const FB_STR_SQRT as string = "sqrt"
const FB_STR_SQR as string = "sqr"
const FB_STR_INT as string = "int"
const FB_STR_FRAC as string = "frac"
const FB_STR_FRACT as string = "fract"
const FB_STR_ABS as string = "abs"
const FB_STR_FLOOR as string = "floor"
const FB_STR_CEIL as string = "ceil"
const FB_STR_TRUNC as string = "trunc"
const FB_STR_ROUND as string = "round"
const FB_STR_SIGN as string = "sign"
const FB_STR_DEG as string = "deg"
const FB_STR_RAD as string = "rad"
const FB_STR_SUM as string = "sum"
const FB_STR_MEDIAN as string = "median"
const FB_STR_VARIANCE as string = "variance"
const FB_STR_STDDEV as string = "stddev"
const FB_STR_SORT as string = "sort"
const FB_STR_SORTED as string = "sorted"
const FB_STR_SORTBY as string = "sortby"
const FB_STR_FILTER as string = "filter"
const FB_STR_IIF as string = "iif"
const FB_STR_PAR_CONDITION_COMMA_TRUE_COMMA_FALSE as string = "(condition, expr_if_true, expr_if_false)"
const FB_STR_ISINSTANCE as string = "isinstance"
const FB_STR_PAR_VALUE_COMMA_TYPE as string = "(value, type)"
const FB_STR_FLOAT as string = "float"
const FB_STR_TIME as string = "time"
const FB_STR_COMPLEX as string = "complex"
const FB_STR_ARRAY as string = "array"
const FB_STR_LIST as string = "list"
const FB_STR_UNKNOWN_TYPE_NAME_COLON as string = "unknown type name: "
const FB_STR_PAR_EXPECTS_A_TYPE_NAME as string = "() expects a type name"
const FB_STR_RATIO as string = "ratio"
const FB_STR_RANGE as string = "range"
const FB_STR_REVERSE as string = "reverse"
const FB_STR_REVERSED as string = "reversed"
const FB_STR_UNIQUE as string = "unique"
const FB_STR_UNPACK as string = "unpack"
const FB_STR_FLAT as string = "flat"
const FB_STR_REPEAT as string = "repeat"
const FB_STR_LEN as string = "len"
const FB_STR_LENGTH as string = "length"
const FB_STR_FACT as string = "fact"
const FB_STR_FACTORIAL as string = "factorial"
const FB_STR_FACTORINT as string = "factorint"
const FB_STR_DOUBLE_ASTERISK as string = "**"
const FB_STR_AVG as string = "avg"
const FB_STR_MEAN as string = "mean"
const FB_STR_MOD as string = "mod"
const FB_STR_CLAMP as string = "clamp"
const FB_STR_HYPOT as string = "hypot"
const FB_STR_GCD as string = "gcd"
const FB_STR_LCM as string = "lcm"
const FB_STR_NCR as string = "ncr"
const FB_STR_NPR as string = "npr"
const FB_STR_PRODUCT as string = "product"
const FB_STR_PROD as string = "prod"
const FB_STR_MIN as string = "min"
const FB_STR_MAX as string = "max"
const FB_STR_UHEX as string = "uhex"
const FB_STR_UOCT as string = "uoct"
const FB_STR_UBIN as string = "ubin"
const FB_STR_DEC as string = "dec"
const FB_STR_UDEC as string = "udec"
const FB_STR_NOT as string = "not"
const FB_STR_AND as string = "and"
const FB_STR_OR as string = "or"
const FB_STR_PI as string = "pi"
const FB_STR_E as string = "e"
const FB_STR_I as string = "i"
const FB_STR_EXPLICIT_FLOAT_FRAC as string = ".0"
const FB_STR_INF as string = "inf"
const FB_STR_NAN as string = "nan"
const FB_STR_PAR as string = "()"
const FB_STR_PAR_MIN_COMMA_MAX as string = "(min, max)"
const FB_STR_PAR_DOTDOTDOT as string = "(...)"
const FB_STR_PAR_VALUE_COMMA_POWER as string = "(value, power)"
const FB_STR_PAR_Y_COMMA_X as string = "(y, x)"
const FB_STR_PAR_ANGLE as string = "(angle)"
const FB_STR_PAR_VALUE as string = "(value)"
const FB_STR_PAR_VALUE_COMMA_BASE as string = "(value, base)"
const FB_STR_PAR_N as string = "(n)"
const FB_STR_PAR_VALUE_COMMA_DIVISOR as string = "(value, divisor)"
const FB_STR_PAR_VALUE_COMMA_MIN_COMMA_MAX as string = "(value, min, max)"
const FB_STR_PAR_X_COMMA_Y as string = "(x, y)"
const FB_STR_PAR_A_COMMA_B as string = "(a, b)"
const FB_STR_PAR_N_COMMA_R as string = "(n, r)"
const FB_STR_PAR_X_COMMA_N as string = "(x, n)"
const FB_STR_PAR_X as string = "(x)"
const FB_STR_PAR_START_COMMA_STOP_COMMA_STEP as string = "(start, stop [, step])"
const FB_STR_PAR_STEP_MUST_NOT_BE_ZERO as string = "() step must not be zero"
const FB_STR_PAR_PRODUCES_TOO_MANY_VALUES as string = "() produces too many values"
const BUILTIN_MAX_PRODUCED_ITEMS as Integer = 1000
const FB_STR_PAR_ANS as string = "(ans)"
const FB_STR_PREFIX_HEX as string = "0x"
const FB_STR_PREFIX_OCT as string = "0o"
const FB_STR_PREFIX_BIN as string = "0b"
'' Plain decimal digits from dec/udec. 0 and 10 stay the default decimal printer.
const FB_RENDER_BASE_PLAIN_DEC as Integer = 1
const FB_STR_ANS as string = "ans"
const FB_STR_INDEXING_REQUIRES_AN_ARRAY_VALUE as string = "indexing requires an array value"
const FB_STR_MISSING_INDEX as string = "missing index"
const FB_STR_ARRAY_INDEX_MUST_BE_A_SCALAR as string = "array index must be a scalar integer"
const FB_STR_ARRAY_INDEX_MUST_BE_AN_INTEGER as string = "array index must be an integer"
const FB_STR_MISMATCHED_CLOSING_PARENTHESIS as string = "mismatched closing parenthesis"
const FB_STR_MISMATCHED_CLOSING_BRACE as string = "mismatched closing brace"
const FB_STR_MISSING_CLOSING_BRACKET as string = "missing closing bracket"
const FB_STR_ARRAY_INDEX_IS_OUT_OF_RANGE as string = "array index is out of range"
const FB_STR_CANNOT_ASSIGN_TO_AN_ARRAY_SLICE as string = "cannot assign to an array slice"
const FB_STR_SLICE_STEP_MUST_NOT_BE_ZERO as string = "slice step must not be zero"
const FB_STR_PAR_EXPECTS as string = "() expects "
const FB_STR_ARGUMENT_PAR_S_COMMA as string = " argument(s), "
const FB_STR_GIVEN as string = " given"
const FB_STR_RECURSIVE_USER_FUNCTION_CALL_COLON as string = "recursive function call: "
const FB_STR_USER_FUNCTION_CALL_STACK_OVERFLOW as string = "function call stack overflow"
const FB_STR_MODULO_OPERANDS_MUST_BE_INTEGER_VALUES as string = "modulo operands must be integer values"
const FB_STR_BITWISE_OPERANDS_MUST_BE_INTEGER_VALUES as string = "bitwise operands must be integer values"
const FB_STR_INCOMPATIBLE_OPERANDS as string = "incompatible operands"
const FB_STR_TIME_EMPTY_SEGMENT as string = "time literal: empty segment between colons"
const FB_STR_TIME_INVALID_SEGMENT as string = "time literal: invalid segment"
const FB_STR_TIME_VALUE_OUT_OF_RANGE as string = "time literal: value out of range"
const FB_STR_TIME_COMPACT_EXPECTED_UNIT as string = "compact time literal: expected unit suffix"
const FB_STR_TIME_COMPACT_UNIT_ORDER as string = "compact time literal: unit order or duplicate unit"
const FB_STR_TIME_COMPACT_INVALID_SUFFIX as string = "compact time literal: invalid suffix"
const FB_STR_TIME_NON_FINITE as string = "time value: non-finite operand"
const FB_STR_TIME_ARRAY_MIXED as string = "time values cannot be mixed with non-time values"
const FB_STR_TIME_EXPECTS_TIME_ARG as string = "() expects a time value"
const FB_STR_MILLISECOND as string = "millisecond"
const FB_STR_SECOND as string = "second"
const FB_STR_MINUTE as string = "minute"
const FB_STR_HOUR as string = "hour"
const FB_STR_DAY as string = "day"
const FB_STR_MILLISECONDS as string = "milliseconds"
const FB_STR_SECONDS as string = "seconds"
const FB_STR_MINUTES as string = "minutes"
const FB_STR_HOURS as string = "hours"
const FB_STR_DAYS as string = "days"
const FB_STR_REAL as string = "real"
const FB_STR_IMAG as string = "imag"
const FB_STR_PHASE as string = "phase"
const FB_STR_POLAR as string = "polar"
const FB_STR_CART as string = "cart"
const FB_STR_CONJ as string = "conj"
const FB_STR_PAR_EXPECTS_AT_LEAST as string = "() expects at least "
const FB_STR_ARGUMENT as string = " argument"
const FB_STR_ARGUMENTS as string = " arguments"
const FB_STR_MISSING_OPENING_BRACKET as string = "missing opening bracket"
const FB_STR_UNEXPECTED_COMMA as string = "unexpected comma"
const FB_STR_MISMATCHED_CLOSING_BRACKET as string = "mismatched closing bracket"
const FB_STR_MISSING_CLOSING_PARENTHESIS as string = "missing closing parenthesis"
const FB_STR_NUMERIC_ERROR_IN as string = "numeric error in "
const FB_STR_PAR_EXPECTS_A_NON_DASH as string = "() expects a non-negative integer"
const FB_STR_PAR_EXPECTS_A_POSITIVE_INTEGER as string = "() expects a positive integer"
const FB_STR_PAR_EXPECTS_SCALAR_VALUES as string = "() expects scalar values"
const FB_STR_PAR_EXPECTS_SCALAR_MIN_SLASH as string = "() expects scalar min/max"
const FB_STR_PAR_EXPECTS_INTEGER_VALUES as string = "() expects integer values"
const FB_STR_INPUT_LIMITED_TO_64_BITS as string = " input is limited to 64 bits"
const FB_STR_FACTORINT_UNABLE_TO_FACTOR as string = " could not factor the input"
const FB_STR_INVALID_HEX_LITERAL as string = "invalid hex literal"
const FB_STR_INVALID_BINARY_LITERAL as string = "invalid binary literal"
const FB_STR_INVALID_OCTAL_LITERAL as string = "invalid octal literal"
const FB_STR_UNEXPECTED_TOKEN as string = "unexpected token"
const FB_STR_HINT_PREFIX as string = "function: "
const FB_STR_EXPRESSION_IS_TOO_LONG as string = "expression is too long"
const FB_STR_EMPTY_STATEMENT as string = "empty statement"
const FB_STR_RESERVED_FUNCTION_NAME_COLON as string = "reserved function name: "
const FB_STR_RESERVED_FUNCTION_PARAM_NAME_COLON as string = "reserved function name can't be a param name: "
const FB_STR_RESERVED_CONSTANT_NAME_COLON as string = "reserved constant name: "
const FB_STR_RESERVED_BUILTIN_VARIABLE_NAME_COLON as string = "reserved built-in variable name: "
const FB_STR_DUPLICATE_PARAMETER_NAME_COLON as string = "duplicate parameter name: "
const FB_STR_FUNCTION_BODY_IS_EMPTY as string = "function body is empty"
const FB_STR_FAILED_TO_PARSE_USER_FUNCTION_BODY as string = "failed to parse user function body"
const FB_STR_UNEXPECTED_INPUT as string = "unexpected characters"
const FB_STR_INTERNAL_UNARY_OP as string = "internal unary op"
const FB_STR_INTERNAL_BINARY_OP as string = "internal binary op"
const FB_STR_INTERNAL_EVAL_ERROR as string = "internal eval error"
const FB_STR_NUMERIC_ERROR_IN_POWER_OPERATION as string = "numeric error in power operation"
const FB_STR_NUMERIC_ERROR_IN_EXPRESSION as string = "numeric error in expression"
const FB_STR_MAX_EVALUATION_DEPTH_REACHED as string = "max evaluation depth reached"
const FB_STR_INVALID_NUMERIC_LITERAL as string = "invalid numeric literal"
const FB_STR_PERCENTAGE_REQUIRES_SCALAR_VALUE as string = "percentage requires scalar value"
const FB_STR_INTERNAL_ERROR_IN_AGGREGATE_BUILTIN as string = "internal error in aggregate builtin"
const FB_STR_INTERNAL_ERROR_IN_SCALAR_BINARY_BUILTIN as string = "internal error in scalar binary builtin"
const FB_STR_INTERNAL_ERROR_IN_UNARY_MATH_BUILTIN as string = "internal error in unary math builtin"
const FB_STR_UNEXPECTED_TOKEN_AFTER_EXPRESSION as string = "unexpected token after expression"
const FB_STR_SCALAR_ONLY_EXPRESSION_ENCOUNTERED_NON as string = "scalar-only expression encountered non-scalar value"
const FB_STR_PARSE_FAILED as string = "parse failed"
const FB_STR_DEFINED as string = "defined "
const FB_STR_UNKNOWN_VARIABLE_COLON as string = "unknown variable: "
const FB_STR_USER_DEFINED_FUNCTION_COLON as string = "user-defined function: "
const FB_STR_UNKNOWN_FUNCTION_COLON as string = "unknown function: "
const FB_STR_SORTBY_EXPECTS_ONE_FUNCTION as string = "sortby expects exactly one function"
const FB_STR_SORTBY_EXPECTS_UNARY_FUNCTION as string = "sortby expects a function that takes 1 parameter"
const FB_STR_FILTER_EXPECTS_ONE_FUNCTION as string = "filter expects exactly one function"
const FB_STR_FILTER_EXPECTS_UNARY_FUNCTION as string = "filter expects a function that takes 1 parameter"
const FB_STR_FILTER_PREDICATE_MUST_BE_SCALAR_OR_ARRAY as string = "filter predicate must return a scalar or an array"
const RATIO_APPROX_EPS as SmFloat = SM_TOL_LOST1
const RATIO_MAX_DENOMINATOR as SmInt = 10000000
'' Denominators, semiconvergent products (h * q) and 1 / RATIO_MAX_DENOMINATOR must be exact in SmInt and SmFloat.
SM_STATIC_ASSERT(SM_ASSERT_RATIO_MAX_DENOMINATOR, RATIO_MAX_DENOMINATOR < SM_INT_MAX \ 8 andalso RATIO_MAX_DENOMINATOR < SM_MAX_EXACT_INT_FROM_FLOAT)
const RATIO_MAX_POWER10_EXP as Integer = SM_MAX_POW10_EXP_OF_INT
const RATIO_SEMICONV_LINEAR_THRESH as Integer = 64
const RATIO_MAX_CF_TERMS as Integer = 64
const FB_STR_SORTBY_KEY_MUST_BE_SCALAR_OR_ARRAY as string = "sortby key function must return a scalar or an array"
const LAMBDA_BODY_UNTIL_RPAREN as Integer = 1
const LAMBDA_BODY_UNTIL_SEMICOLON_EOF as Integer = 2
const LAMBDA_BODY_UNTIL_ARG_DELIM as Integer = 3
const FB_STR_PAR_ARRAY_COMMA_FUNC as string = "(array, func)"
const FB_STR_SEMICOLON_UNKNOWN_FUNCTION_COLON as string = "; unknown function: "

'' Integer/float limits, tolerances and thresholds come from Inc\MathParserTypes.bi (derived from SmFloat/SmInt/SmUInt).
const FB_PI_VAL as SmFloat = 4.0 * atn(1.0) ' pi
const FB_HALF_PI_VAL as SmFloat = FB_PI_VAL / 2.0
const FB_QUARTER_PI_VAL as SmFloat = FB_PI_VAL / 4.0
const FB_SQRT_TWO_PI_VAL as SmFloat = sqr(2.0 * FB_PI_VAL)

' -----------------------------------------------------------------------------
'  ASCII byte constants (single-byte stream; multi-byte UTF-8 not interpreted)
' -----------------------------------------------------------------------------
const CHAR_NUL as UByte = 0                ' string terminator / NUL
const CHAR_TAB as UByte = 9                ' horizontal tab
const CHAR_LF as UByte = 10                ' line feed
const CHAR_CR as UByte = 13                ' carriage return
const CHAR_SPACE as UByte = 32             ' space
const CHAR_EXCLAMATION as UByte = 33       ' !
const CHAR_HASH as UByte = 35              ' #
const CHAR_PERCENT as UByte = 37           ' %
const CHAR_AMPERSAND as UByte = 38         ' &
const CHAR_LPAREN as UByte = 40            ' (
const CHAR_RPAREN as UByte = 41            ' )
const CHAR_ASTERISK as UByte = 42          ' *
const CHAR_PLUS as UByte = 43              ' +
const CHAR_COMMA as UByte = 44             ' ,
const CHAR_MINUS as UByte = 45             ' -
const CHAR_DOT as UByte = 46               ' .
const CHAR_DIVIDE as UByte = 47            ' /
const CHAR_DIGIT_0 as UByte = 48           ' digit 0
const CHAR_DIGIT_1 as UByte = 49           ' digit 1
const CHAR_DIGIT_2 as UByte = 50           ' digit 2
const CHAR_DIGIT_3 as UByte = 51           ' digit 3
const CHAR_DIGIT_4 as UByte = 52           ' digit 4
const CHAR_DIGIT_5 as UByte = 53           ' digit 5
const CHAR_DIGIT_6 as UByte = 54           ' digit 6
const CHAR_DIGIT_7 as UByte = 55           ' digit 7
const CHAR_DIGIT_8 as UByte = 56           ' digit 8
const CHAR_DIGIT_9 as UByte = 57           ' digit 9
const CHAR_COLON as UByte = 58             ' :
const CHAR_SEMICOLON as UByte = 59         ' ;
const CHAR_LESS_THAN as UByte = 60         ' <
const CHAR_EQUALS as UByte = 61            ' =
const CHAR_GREATER_THAN as UByte = 62      ' >
const CHAR_QUESTION as UByte = 63          ' ?
const CHAR_AT as UByte = 64                ' @
const CHAR_A as UByte = 65                 ' A
const CHAR_B as UByte = 66                 ' B
const CHAR_C as UByte = 67                 ' C
const CHAR_D as UByte = 68                 ' D
const CHAR_E as UByte = 69                 ' E
const CHAR_F as UByte = 70                 ' F
const CHAR_G as UByte = 71                 ' G
const CHAR_H as UByte = 72                 ' H
const CHAR_I as UByte = 73                 ' I
const CHAR_J as UByte = 74                 ' J
const CHAR_K as UByte = 75                 ' K
const CHAR_L as UByte = 76                 ' L
const CHAR_M as UByte = 77                 ' M
const CHAR_N as UByte = 78                 ' N
const CHAR_O as UByte = 79                 ' O
const CHAR_P as UByte = 80                 ' P
const CHAR_Q as UByte = 81                 ' Q
const CHAR_R as UByte = 82                 ' R
const CHAR_S as UByte = 83                 ' S
const CHAR_T as UByte = 84                 ' T
const CHAR_U as UByte = 85                 ' U
const CHAR_V as UByte = 86                 ' V
const CHAR_W as UByte = 87                 ' W
const CHAR_X as UByte = 88                 ' X
const CHAR_Y as UByte = 89                 ' Y
const CHAR_Z as UByte = 90                 ' Z
const CHAR_LBRACKET as UByte = 91          ' [
const CHAR_BACKSLASH as UByte = 92         ' backslash
const CHAR_RBRACKET as UByte = 93          ' ]
const CHAR_CARET as UByte = 94             ' ^
const CHAR_UNDERSCORE as UByte = 95        ' _
const CHAR_LC_A as UByte = 97              ' a
const CHAR_LC_B as UByte = 98              ' b
const CHAR_LC_C as UByte = 99              ' c
const CHAR_LC_D as UByte = 100             ' d
const CHAR_LC_E as UByte = 101             ' e
const CHAR_LC_F as UByte = 102             ' f
const CHAR_LC_G as UByte = 103             ' g
const CHAR_LC_H as UByte = 104             ' h
const CHAR_LC_I as UByte = 105             ' i
const CHAR_LC_J as UByte = 106             ' j
const CHAR_LC_K as UByte = 107             ' k
const CHAR_LC_L as UByte = 108             ' l
const CHAR_LC_M as UByte = 109             ' m
const CHAR_LC_N as UByte = 110             ' n
const CHAR_LC_O as UByte = 111             ' o
const CHAR_LC_P as UByte = 112             ' p
const CHAR_LC_Q as UByte = 113             ' q
const CHAR_LC_R as UByte = 114             ' r
const CHAR_LC_S as UByte = 115             ' s
const CHAR_LC_T as UByte = 116             ' t
const CHAR_LC_U as UByte = 117             ' u
const CHAR_LC_V as UByte = 118             ' v
const CHAR_LC_W as UByte = 119             ' w
const CHAR_LC_X as UByte = 120             ' x
const CHAR_LC_Y as UByte = 121             ' y
const CHAR_LC_Z as UByte = 122             ' z
const CHAR_LBRACE as UByte = 123           ' {
const CHAR_PIPE as UByte = 124             ' |
const CHAR_RBRACE as UByte = 125           ' }
const CHAR_TILDE as UByte = 126            ' ~

enum ValueKind
  VK_SCALAR = 0
  VK_ARRAY = 1
  VK_FUNCTION_REF = 2
  VK_INLINE_LAMBDA = 3
end enum

enum ScalarStorageKind
  SSK_SMFLOATINGPOINT = 0
  SSK_SMINT = 1
  SSK_SMUINT = 2
  SSK_TIME = 3
end enum

enum ScalarFlags
  SVF_EXACT_SMINT_VALID = &h01
  SVF_EXACT_SMUINT_VALID = &h02
  SVF_DEC_SCI_POW63_HIGH = &h10
  SVF_IMAG_EXACT_SMINT_VALID = &h20
  SVF_IMAG_EXACT_SMUINT_VALID = &h40
  SVF_RENDER_RATIONAL = &h80
  SVF_IMAG_RENDER_RATIONAL = &h100
  SVF_RENDER_INT_POWER = &h200
end enum

enum EvalFlags
  EVF_EXPAND_ARGS = &h01
  EVF_RENDER_UNSIGNED = &h02
  EVF_RENDER_RATIONAL = &h04
  EVF_RENDER_BASE_SHIFT = 8
  EVF_RENDER_BASE_MASK = &h0000FF00
end enum

enum BuiltinFunctionId
  FUNC_RAND = 0
  FUNC_RANDOM
  FUNC_BIN
  FUNC_HEX
  FUNC_OCT
  FUNC_POW
  FUNC_ATAN2
  FUNC_SIN
  FUNC_COS
  FUNC_TAN
  FUNC_ASIN
  FUNC_ACOS
  FUNC_ATAN
  FUNC_SINH
  FUNC_COSH
  FUNC_TANH
  FUNC_ACOSH
  FUNC_ASINH
  FUNC_ATANH
  FUNC_EXP
  FUNC_LOG
  FUNC_LN
  FUNC_LOG10
  FUNC_SQRT
  FUNC_SQR
  FUNC_INT
  FUNC_FRAC
  FUNC_ABS
  FUNC_FLOOR
  FUNC_CEIL
  FUNC_TRUNC
  FUNC_ROUND
  FUNC_SIGN
  FUNC_DEG
  FUNC_RAD
  FUNC_SUM
  FUNC_MEDIAN
  FUNC_VARIANCE
  FUNC_STDDEV
  FUNC_SORT
  FUNC_SORTBY
  FUNC_RATIO
  FUNC_RANGE
  FUNC_REVERSE
  FUNC_UNIQUE
  FUNC_UNPACK
  FUNC_FLAT
  FUNC_REPEAT
  FUNC_LEN
  FUNC_FACT
  FUNC_FACTORINT
  FUNC_AVG
  FUNC_MEAN
  FUNC_MOD
  FUNC_CLAMP
  FUNC_HYPOT
  FUNC_GCD
  FUNC_LCM
  FUNC_NCR
  FUNC_NPR
  FUNC_PRODUCT
  FUNC_MIN
  FUNC_MAX
  FUNC_UHEX
  FUNC_UOCT
  FUNC_UBIN
  FUNC_MILLISECONDS
  FUNC_SECONDS
  FUNC_MINUTES
  FUNC_HOURS
  FUNC_DAYS
  FUNC_REAL
  FUNC_IMAG
  FUNC_PHASE
  FUNC_POLAR
  FUNC_CART
  FUNC_CONJ
  FUNC_FILTER
  FUNC_IIF
  FUNC_ISINSTANCE
  FUNC_DEC
  FUNC_UDEC
  FUNC__COUNT
end enum

enum ScalarExactKind
  SEK_SIGNED = 0
  SEK_UNSIGNED
end enum

enum UnaryScalarKind
  USK_NONE = 0
  USK_PRIMARY_TRIG
  USK_INVERSE_TRIG
  USK_HYPERBOLIC_TRIG
  USK_INVERSE_HYPERBOLIC_TRIG
  USK_EXP
  USK_LN
  USK_LOG10
  USK_SQRT
  USK_SQR
  USK_ROUNDING
  USK_FRAC
  USK_ABS
  USK_SIGN
  USK_DEG
  USK_RAD
end enum

'' Static parse/eval error ids (order matches C++ ParseErrorId / kParseErrorTexts).
enum ParseErrorId
  PARSE_ERR_UNEXPECTED_COMMA = 0
  PARSE_ERR_INDEXING_REQUIRES_ARRAY
  PARSE_ERR_MISSING_INDEX
  PARSE_ERR_ARRAY_INDEX_MUST_BE_SCALAR
  PARSE_ERR_ARRAY_INDEX_MUST_BE_INTEGER
  PARSE_ERR_ARRAY_INDEX_OUT_OF_RANGE
  PARSE_ERR_MISSING_CLOSING_BRACKET
  PARSE_ERR_MISSING_CLOSING_PARENTHESIS
  PARSE_ERR_MISMATCHED_CLOSING_PARENTHESIS
  PARSE_ERR_MISMATCHED_CLOSING_BRACKET
  PARSE_ERR_MISMATCHED_CLOSING_BRACE
  PARSE_ERR_BITWISE_INTEGER_OPERANDS
  PARSE_ERR_MODULO_INTEGER_OPERANDS
  PARSE_ERR_INCOMPATIBLE_OPERANDS
  PARSE_ERR_INVALID_HEX_LITERAL
  PARSE_ERR_INVALID_BINARY_LITERAL
  PARSE_ERR_INVALID_OCTAL_LITERAL
  PARSE_ERR_INTERNAL_UNARY_OP
  PARSE_ERR_INTERNAL_BINARY_OP
  PARSE_ERR_INTERNAL_EVAL_ERROR
  PARSE_ERR_NUMERIC_ERROR_IN_POWER_OPERATION
  PARSE_ERR_NUMERIC_ERROR_IN_EXPRESSION
  PARSE_ERR_USER_FUNCTION_CALL_STACK_OVERFLOW
  PARSE_ERR_MAX_EVALUATION_DEPTH_REACHED
  PARSE_ERR_INVALID_NUMERIC_LITERAL
  PARSE_ERR_PERCENTAGE_REQUIRES_SCALAR_VALUE
  PARSE_ERR_INTERNAL_AGGREGATE_BUILTIN
  PARSE_ERR_INTERNAL_SCALAR_BINARY_BUILTIN
  PARSE_ERR_INTERNAL_UNARY_MATH_BUILTIN
  PARSE_ERR_UNEXPECTED_TOKEN_AFTER_EXPRESSION
  PARSE_ERR_SCALAR_ONLY_EXPRESSION_ENCOUNTERED_NON
  PARSE_ERR_PARSE_FAILED
  PARSE_ERR_UNEXPECTED_TOKEN
  PARSE_ERR_UNEXPECTED_INPUT
  PARSE_ERR_CANNOT_ASSIGN_TO_AN_ARRAY_SLICE
  PARSE_ERR_COUNT
end enum

enum AggregateFoldMode
  AFM_REAL = 0
  AFM_COMPLEX
  AFM_TIME
end enum

enum BuiltinCategory
  BC_RAND = 0
  BC_SCALAR_BINARY
  BC_BASE_FORMAT
  BC_POW
  BC_UNARY_MATH
  BC_DEG_RAD
  BC_AGGREGATE
  BC_ARRAY_TRANSFORM
  BC_REPEAT
  BC_RANGE
  BC_SORTBY
  BC_RATIO
  BC_FACTORIAL
  BC_FACTORINT
  BC_MOD
  BC_TIME_UNIT
  BC_POLAR_CART
  BC_LOG
  BC_FILTER
  BC_IIF
  BC_ISINSTANCE
  BC_UNKNOWN
end enum

enum BuiltinHintKind
  BHK_NONE = 0
  BHK_EMPTY_PAR
  BHK_MIN_MAX
  BHK_DOTDOTDOT
  BHK_VALUE_POWER
  BHK_Y_X
  BHK_ANGLE
  BHK_VALUE
  BHK_VALUE_BASE
  BHK_N
  BHK_VALUE_DIVISOR
  BHK_VALUE_MIN_MAX
  BHK_X_Y
  BHK_A_B
  BHK_N_R
  BHK_X_N
  BHK_X
  BHK_START_STOP_STEP
  BHK_ARRAY_FUNC
  BHK_IIF
  BHK_ISINSTANCE
end enum

type ScalarValue
  scalarStorageKind as ScalarStorageKind
  '' Do not read ``flags`` for exact-int or render-rational policy; use ScalarHas* / ScalarExact* getters.
  flags as UInteger
  scalar as SmFloat
  '' Numerator for ``SVF_RENDER_RATIONAL`` and exact integers; use getters, not direct reads, in eval paths.
  exactInt as SmInt
  '' Denominator for ``SVF_RENDER_RATIONAL`` and exact uintegers; use getters, not direct reads, in eval paths.
  exactUInt as SmUInt
  imag as SmFloat
  '' Imaginary numerator; use ScalarImag* getters (``SVF_IMAG_RENDER_RATIONAL`` uses imag exact fields).
  imagExactInt as SmInt
  imagExactUInt as SmUInt
  declare property exactIntValid() as Boolean
  declare property exactIntValid(byval v as Boolean)
  declare property exactUIntValid() as Boolean
  declare property exactUIntValid(byval v as Boolean)
  declare property decScientificSmIntBoundHigh() as Boolean
  declare property decScientificSmIntBoundHigh(byval v as Boolean)
end type

type EvalValue
  kind as ValueKind
  flags as UInteger
  scalarValue as ScalarValue
  arr(any) as ScalarValue
  funcRefName as String
  lambdaParams(any) as String
  lambdaBody as String
  unaryFuncErrorCol as Integer
  unaryFuncBodyErrorCol as Integer
  declare property renderBase() as Integer ' 0/10=decimal, 1=plain dec/udec digits, 16=hex, 8=octal, 2=binary
  declare property renderBase(byval v as Integer)
  ' uhex/uoct/ubin: two's complement as unsigned; hex/oct/bin: signed magnitude for negatives
  declare property scalarStorageKind() as Integer
  declare property scalarStorageKind(byval v as Integer)
  declare property scalar() byref as SmFloat
  declare property scalar(byval v as SmFloat)
  declare property exactIntValid() as Boolean
  declare property exactIntValid(byval v as Boolean)
  declare property exactInt() byref as SmInt
  declare property exactInt(byval v as SmInt)
  declare property exactUIntValid() as Boolean
  declare property exactUIntValid(byval v as Boolean)
  declare property exactUInt() byref as SmUInt
  declare property exactUInt(byval v as SmUInt)
  declare property expandArgs() as Boolean
  declare property expandArgs(byval v as Boolean)
  declare property renderUnsigned() as Boolean
  declare property renderUnsigned(byval v as Boolean)
end type

'' Bit-pattern view of a float, used only for hashing (UniqueHashKeyFromFloat); needs a same-size integer.
SM_STATIC_ASSERT(SM_ASSERT_FLOATBITS_SIZE, sizeof(SmFloat) = sizeof(SmUInt))
type FloatBits
  union
    d as SmFloat
    u as SmUInt
  end union
end type

declare function ScalarHasRenderRational(byref sv as ScalarValue) as Boolean
declare function ScalarHasImagRenderRational(byref sv as ScalarValue) as Boolean
declare function ScalarExactSmIntValid(byref sv as ScalarValue) as Boolean
declare function ScalarExactSmUIntValid(byref sv as ScalarValue) as Boolean
declare function ScalarImagExactSmIntValid(byref sv as ScalarValue) as Boolean
declare function ScalarImagExactSmUIntValid(byref sv as ScalarValue) as Boolean
declare function ScalarImagExactMetadataMatchesFloat(byref sv as ScalarValue) as Boolean
declare sub ScalarClearCartesianRenderExact(byref sv as ScalarValue)
declare sub ScalarApplyExactSmIntPart(byref sv as ScalarValue, byval imagPart as Boolean, byval n as SmInt)
declare sub ScalarApplyReducedRationalPart(byref sv as ScalarValue, byval imagPart as Boolean, byval num as SmInt, byval den as SmUInt)
declare sub RawCartesianAssignReducedRational(byval num as SmInt, byval den as SmUInt, byref outC as RawCartesianScalar)
declare function TryGetExactSmIntFromFloat(byval n as SmFloat, byref outV as SmInt) as Boolean
declare sub ScalarRepairExactMetadata(byref sv as ScalarValue)
declare function ScalarNumericReal(byref sv as ScalarValue) as SmFloat
declare function ScalarNumericImag(byref sv as ScalarValue) as SmFloat
declare sub ScalarSetExactSmUIntValid(byref sv as ScalarValue, byval v as Boolean)
declare sub ScalarSetExactSmIntValid(byref sv as ScalarValue, byval v as Boolean)
declare sub ScalarSyncExactSmIntWithSmUIntMirror(byref sv as ScalarValue, byval n as SmInt)
declare sub ScalarSyncExactSmUIntWithIntMirror(byref sv as ScalarValue, byval n as SmUInt)
declare sub ScalarSyncImagExactSmIntWithSmUIntMirror(byref sv as ScalarValue, byval n as SmInt)
declare function CmpRealScalars(byref sa as ScalarValue, byref sb as ScalarValue) as Integer
declare sub ScalarProxyRealPartForCompare(byref src as ScalarValue, byref outSv as ScalarValue)
declare sub ScalarProxyImagPartForCompare(byref src as ScalarValue, byref outSv as ScalarValue)
declare sub ValueSetArrayFromScalarValues(byref outV as EvalValue, vals() as ScalarValue)
declare function GcdSmUInt(byval a as SmUInt, byval b as SmUInt) as SmUInt
declare function TryPowSmUInt(byval baseV as SmUInt, byval expV as SmUInt, byref outV as SmUInt) as Boolean

property ScalarValue.exactIntValid() as Boolean
  return ScalarExactSmIntValid(this)
end property

property ScalarValue.exactIntValid(byval v as Boolean)
  ScalarSetExactSmIntValid(this, v)
end property

property ScalarValue.exactUIntValid() as Boolean
  return ScalarExactSmUIntValid(this)
end property

property ScalarValue.exactUIntValid(byval v as Boolean)
  if v then
    this.flags or= SVF_EXACT_SMUINT_VALID
  else
    this.flags and= not CUInt(SVF_EXACT_SMUINT_VALID)
  end if
end property

property ScalarValue.decScientificSmIntBoundHigh() as Boolean
  return (this.flags and SVF_DEC_SCI_POW63_HIGH) <> 0
end property

property ScalarValue.decScientificSmIntBoundHigh(byval v as Boolean)
  if v then
    this.flags or= SVF_DEC_SCI_POW63_HIGH
  else
    this.flags and= not CUInt(SVF_DEC_SCI_POW63_HIGH)
  end if
end property

property EvalValue.scalarStorageKind() as Integer
  return CInt(this.scalarValue.scalarStorageKind)
end property

property EvalValue.scalarStorageKind(byval v as Integer)
  this.scalarValue.scalarStorageKind = v
end property

property EvalValue.scalar() byref as SmFloat
  return this.scalarValue.scalar
end property

property EvalValue.scalar(byval v as SmFloat)
  this.scalarValue.scalar = v
end property

property EvalValue.exactIntValid() as Boolean
  return this.scalarValue.exactIntValid
end property

property EvalValue.exactIntValid(byval v as Boolean)
  this.scalarValue.exactIntValid = v
end property

property EvalValue.exactInt() byref as SmInt
  return this.scalarValue.exactInt
end property

property EvalValue.exactInt(byval v as SmInt)
  this.scalarValue.exactInt = v
end property

property EvalValue.exactUIntValid() as Boolean
  return this.scalarValue.exactUIntValid
end property

property EvalValue.exactUIntValid(byval v as Boolean)
  this.scalarValue.exactUIntValid = v
end property

property EvalValue.exactUInt() byref as SmUInt
  return this.scalarValue.exactUInt
end property

property EvalValue.exactUInt(byval v as SmUInt)
  this.scalarValue.exactUInt = v
end property

property EvalValue.renderBase() as Integer
  dim raw as UInteger = (this.flags and EVF_RENDER_BASE_MASK) shr EVF_RENDER_BASE_SHIFT
  if raw = 0 then return 10
  return CInt(raw)
end property

property EvalValue.renderBase(byval v as Integer)
  this.flags and= not CUInt(EVF_RENDER_BASE_MASK)
  this.flags or= (CUInt(v and &hFF) shl EVF_RENDER_BASE_SHIFT)
end property

property EvalValue.expandArgs() as Boolean
  return (this.flags and EVF_EXPAND_ARGS) <> 0
end property

property EvalValue.expandArgs(byval v as Boolean)
  if v then
    this.flags or= EVF_EXPAND_ARGS
  else
    this.flags and= not CUInt(EVF_EXPAND_ARGS)
  end if
end property

property EvalValue.renderUnsigned() as Boolean
  return (this.flags and EVF_RENDER_UNSIGNED) <> 0
end property

property EvalValue.renderUnsigned(byval v as Boolean)
  if v then
    this.flags or= EVF_RENDER_UNSIGNED
  else
    this.flags and= not CUInt(EVF_RENDER_UNSIGNED)
  end if
end property

type VarEntry
  name as String
  value as EvalValue
end type

type FuncEntry
  name as String
  params(any) as String
  expr as String
end type

#include once "MathParserFactorInt.bas"

#define __FB_FUNC_VARS_OVERRIDE_GLOBALS__ 1
'
'  While a function body is syntax-checked, each formal name resolves to a
'  dummy scalar so it is not an unknown variable. The dummy is not evaluated.
'  Runtime calls still use the arguments you pass.
'  A name is either a user function or a variable: defining f(...) removes variable f;
'  assigning to x removes user function x (see SetUserFunction / assignment path).

'' Process-wide tables / feature knobs (not per-evaluation).
dim shared variables() as VarEntry
dim shared variableCount as Integer = 0
dim shared variableCap as Integer = 0
dim shared userFunctions() as FuncEntry
dim shared userFunctionCount as Integer = 0
dim shared userFunctionCap as Integer = 0
dim shared Parser_ShowErrorLine as Boolean = FALSE
dim shared Parser_SupportComplexNumbers as Boolean = FALSE
dim shared Parser_SupportTimeValues as Boolean = TRUE
dim shared Parser_SupportLambdaFunctions as Boolean = TRUE
'' Soft nest limit (UDF/lambda + expression-nest cousins) on the heap nest stack.
const BOUND_EVAL_DEPTH_MAX as Integer = 128
'' Physical UDF name-stack capacity (stress override may raise the soft limit above 128).
const UDF_CALL_STACK_MAX as Integer = 2048
'' Nest trampoline drive mode (replaces nestActive + nestSyntaxDriver combo).
const NEST_DRIVE_IDLE as Integer = 0
const NEST_DRIVE_EVAL as Integer = 1
const NEST_DRIVE_SYNTAX as Integer = 2
'' Smoke can set this before Parser_TryEvaluateEx; ResetTopLevelEvaluationState applies it once then clears it.
common shared smBoundEvalDepthSeed as Integer
'' Smoke stress: when > 0, replaces BOUND_EVAL_DEPTH_MAX for this evaluation only (cleared on reset).
common shared smBoundEvalDepthMaxOverride as Integer

'' Per-evaluation parse/nest/error context (single module instance; not multi-session).
type ParserSession
  pStream as ZString ptr
  parseError as Boolean
  syntaxCheckDepth as Integer
  '' When TRUE, nested inline-lambda syntax checks enqueue instead of OS-recursing.
  syntaxCheckDeferNestedLambdas as Boolean
  syntaxCheckDeferredBodies(any) as String
  syntaxCheckDeferredParamLists(any) as String '' params joined by Chr(1)
  syntaxCheckDeferredEnclosing(any) as String '' enclosing functionVariableNames at enqueue
  syntaxCheckDeferredCount as Integer
  '' When FALSE, TryFinalizeUnaryInlineLambda skips SyntaxCheckInlineLambdaBody.
  inlineLambdaSyntaxCheck as Boolean
  iifDeferCallArity as Integer
  arrayIndexBracketDepth as Integer
  wasPercentage as Boolean
  lastErrorText as String
  lastRawResultValid as Boolean
  lastRawResult as RawResult
  unknownVarsText as String
  unknownFuncsText as String
#ifdef __FB_FUNC_VARS_OVERRIDE_GLOBALS__
  functionVariableNames(any) as String
  functionVariableCount as Integer
#endif
  evalDepth as Integer
  '' Native parse recursion soft-cap for ``**`` spines (prefix ops are iterative).
  nativeExprDepth as Integer
  udfCallStack(0 to UDF_CALL_STACK_MAX - 1) as String
  udfCallStackSp as Integer
  boundEvalDepth as Integer
  nestDriveKind as Integer
  nestYield as Boolean
  '' Temporary yield gate within EVAL/SYNTAX (FALSE during iif arm shape-check / in-nest syntax body).
  nestAllowYield as Boolean
  nestPendingCallOffset as Integer
  nestPendingCallOffsetValid as Boolean
  '' Soft-limit slots currently on the nest stack (UDF/LAMBDA/EXPR only; O(1) vs full scan).
  nestEvalSlotCount as Integer
  validatingUserFunctionName as String
  '' suppressBareFunctionTailHint: skip bare-function tail hints when ';' context was lost.
  suppressBareFunctionTailHint as Boolean
  exprStart as ZString ptr
  errorBaseCol as Integer
  rootInputExpr as String
  '' When TRUE, SetParseError may attach at-col using rootInputExpr even if the stream is not
  '' inside that string's buffer (FB string assignment copies; multi-stmt uses Mid copies).
  rootErrorLocationEnabled as Boolean
  unaryFuncParseErrorCol as Integer
  unaryFuncBodyParseErrorCol as Integer
  unaryLambdaEvalBodyErrorCol as Integer
end type

dim shared gSession as ParserSession
'' PtrStack is non-copyable (private Let); keep beside gSession as session-owned trampoline storage.
dim shared nestStack as PtrStack

private sub InitParserSessionDefaults() constructor
  gSession.inlineLambdaSyntaxCheck = TRUE
end sub

' Without a seed every launch repeats one rnd sequence; tests still call Randomize <n> for determinism.
private sub SeedParserRandomOnce() constructor
  Randomize
end sub

private function MakeNaN() as SmFloat
  return 0.0 / 0.0
end function

private function IsNaNValue(byval d as SmFloat) as Boolean
  return (_isnan(d) <> 0)
end function

private function IsInfValue(byval d as SmFloat) as Boolean
  if _isnan(d) <> 0 then return FALSE
  dim infV as SmFloat = 1.0 / 0.0
  return abs(d) = infV
end function

private function IsNonFiniteValue(byval d as SmFloat) as Boolean
  return IsNaNValue(d) orelse IsInfValue(d)
end function

'' Round half up for x >= 0. x - floor(x) is exact, unlike floor(x + 0.5), which rounds 0.49999999999999994 up to 1.
private function RoundHalfUpNonNegFloat(byval x as SmFloat) as SmFloat
  dim t as SmFloat = floor(x)
  if x - t >= 0.5 then t += 1
  return t
end function

private function TryRoundHalfUpFloatToSmInt(byval x as SmFloat, byref outV as SmInt) as Boolean
  '' Range check first: Int() itself wraps for |x| >= 2^63.
  if IsNonFiniteValue(x) orelse x < SM_FLOAT_SMINT_MIN orelse x >= SM_FLOAT_SMINT_BOUND then return FALSE
  if x = SM_FLOAT_SMINT_MIN then
    outV = SM_INT_MIN
  elseif x >= 0 then
    outV = SmCInt(RoundHalfUpNonNegFloat(x))
  else
    outV = -SmCInt(RoundHalfUpNonNegFloat(-x))
  end if
  return TRUE
end function

'' Nearest integer (half away from zero) as SmInt, like C++ tryRoundFloatToSmInt. FALSE (outV untouched) for NaN,
'' infinity or a rounded value outside the SmInt range [-2^(b-1), 2^(b-1)).
private function TryRoundFloatToSmInt(byval x as SmFloat, byref outV as SmInt) as Boolean
  dim r as SmFloat = round(x)
  if IsNonFiniteValue(r) orelse r < SM_FLOAT_SMINT_MIN orelse r >= SM_FLOAT_SMINT_BOUND then return FALSE
  outV = SmCInt(r)
  return TRUE
end function

'' Nearest integer (half away from zero) as SmUInt, like C++ tryRoundFloatToSmUInt. FALSE (outV untouched) for NaN,
'' infinity or a rounded value outside the SmUInt range [0, 2^b).
private function TryRoundFloatToSmUInt(byval x as SmFloat, byref outV as SmUInt) as Boolean
  dim r as SmFloat = round(x)
  if IsNonFiniteValue(r) orelse r < 0.0 orelse r >= SM_FLOAT_SMUINT_BOUND then return FALSE
  outV = SmCUInt(r)
  return TRUE
end function

'' For values already known to be in SmInt range; returns 0 otherwise.
private function RoundHalfUpFloatToSmInt(byval x as SmFloat) as SmInt
  dim r as SmInt
  if TryRoundHalfUpFloatToSmInt(x, r) then return r
  return 0
end function

private function SmUIntToString(byval x as SmUInt) as String
  if x = 0 then return "0"
  dim s as String = ""
  while x > 0
    s = chr(48 + (x mod 10)) + s
    x \= 10
  wend
  return s
end function

private function Pad2Digits(byval n as SmInt) as String
  if n < 0 then n = 0
  if n >= 100 then return ltrim(str(n))
  if n >= 10 then return chr(48 + n \ 10) & chr(48 + n mod 10)
  return "0" & chr(48 + n mod 10)
end function

private function ScalarIsTime(byref sv as ScalarValue) as Boolean
  if Parser_SupportTimeValues = FALSE then return FALSE
  return (sv.scalarStorageKind = SSK_TIME)
end function

private function TimeTotalMsFromScalarValue(byref sv as ScalarValue) as SmInt
  return sv.exactInt
end function

private function FormatTimeCanonicalFromMs(byval totalMs as SmInt) as String
  dim neg as Boolean = (totalMs < 0)
  dim rU as SmUInt
  if neg then
    if totalMs = SM_INT_MIN then
      rU = SmCUInt(SM_INT_MIN_MAG)
    else
      rU = SmCUInt(-totalMs)
    end if
  else
    rU = SmCUInt(totalMs)
  end if
  dim msPart as SmInt = SmCInt(rU mod SmCUInt(1000))
  rU = rU \ SmCUInt(1000)
  dim sPart as SmInt = SmCInt(rU mod SmCUInt(60))
  rU = rU \ SmCUInt(60)
  dim mPart as SmInt = SmCInt(rU mod SmCUInt(60))
  rU = rU \ SmCUInt(60)
  dim hPart as SmInt = SmCInt(rU mod SmCUInt(24))
  rU = rU \ SmCUInt(24)
  dim dPart as SmUInt = rU
  dim body as String
  if dPart > SmCUInt(0) then
    body = SmUIntToString(dPart) & ":" & Pad2Digits(hPart) & ":" & Pad2Digits(mPart) & ":" & Pad2Digits(sPart)
  elseif hPart > 0 then
    body = Pad2Digits(hPart) & ":" & Pad2Digits(mPart) & ":" & Pad2Digits(sPart)
  else
    body = Pad2Digits(mPart) & ":" & Pad2Digits(sPart)
  end if
  if msPart <> 0 then
    body &= "." & chr(48 + (msPart \ 100)) & chr(48 + ((msPart \ 10) mod 10)) & chr(48 + (msPart mod 10))
  end if
  if neg then return "-" & body
  return body
end function

private sub ValueSetTimeMs(byref v as EvalValue, byval totalMs as SmInt)
  v.kind = VK_SCALAR
  v.scalarStorageKind = SSK_TIME
  v.scalar = SmCFloat(totalMs) / 1000.0
  v.exactIntValid = FALSE
  v.exactInt = totalMs
  v.exactUIntValid = FALSE
  v.exactUInt = 0
  v.expandArgs = FALSE
  v.renderBase = 10
  v.renderUnsigned = FALSE
  erase v.arr
end sub

private function TryAddTimeMsChecked(byval a as SmInt, byval b as SmInt, byref outMs as SmInt) as Boolean
  return TryRoundHalfUpFloatToSmInt(SmCFloat(a) + SmCFloat(b), outMs)
end function

private function TrySubTimeMsChecked(byval a as SmInt, byval b as SmInt, byref outMs as SmInt) as Boolean
  return TryRoundHalfUpFloatToSmInt(SmCFloat(a) - SmCFloat(b), outMs)
end function

private function ScalarHasRenderRational(byref sv as ScalarValue) as Boolean
  return (sv.flags and SVF_RENDER_RATIONAL) <> 0
end function

private function ScalarHasImagRenderRational(byref sv as ScalarValue) as Boolean
  return (sv.flags and SVF_IMAG_RENDER_RATIONAL) <> 0
end function

private function ScalarExactSmIntMetadataValid(byref sv as ScalarValue) as Boolean
  return (sv.flags and SVF_EXACT_SMINT_VALID) <> 0
end function

private function ScalarExactSmUIntMetadataValid(byref sv as ScalarValue) as Boolean
  return (sv.flags and SVF_EXACT_SMUINT_VALID) <> 0
end function

private function ScalarImagExactSmIntMetadataValid(byref sv as ScalarValue) as Boolean
  return (sv.flags and SVF_IMAG_EXACT_SMINT_VALID) <> 0
end function

private function ScalarImagExactSmUIntMetadataValid(byref sv as ScalarValue) as Boolean
  return (sv.flags and SVF_IMAG_EXACT_SMUINT_VALID) <> 0
end function

private function ScalarImagExactSmIntValid(byref sv as ScalarValue) as Boolean
  if ScalarHasImagRenderRational(sv) then return FALSE
  return ScalarImagExactSmIntMetadataValid(sv)
end function

private function ScalarImagExactSmUIntValid(byref sv as ScalarValue) as Boolean
  if ScalarHasImagRenderRational(sv) then return FALSE
  return ScalarImagExactSmUIntMetadataValid(sv)
end function

private function ScalarHasNonzeroImaginaryPart(byref sv as ScalarValue) as Boolean
  ' NaN comparisons are not reliable for "nonzero" checks, and we must not
  ' normalize complex values with NaN/Inf imaginary components into pure-real.
  if IsNaNValue(sv.imag) then return TRUE
  if IsInfValue(sv.imag) then return TRUE
  if sv.imag <> 0.0 then return TRUE
  if ScalarImagExactSmIntValid(sv) andalso sv.imagExactInt <> 0 then return TRUE
  return FALSE
end function

private function EvalValueHasNonzeroImaginary(byref v as EvalValue) as Boolean
  if v.kind = VK_SCALAR then
    return ScalarHasNonzeroImaginaryPart(v.scalarValue)
  end if
  dim j as Integer
  for j = lbound(v.arr) to ubound(v.arr)
    if ScalarHasNonzeroImaginaryPart(v.arr(j)) then return TRUE
  next j
  return FALSE
end function

private function CallArgsInvolveComplex(args() as EvalValue) as Boolean
  if Parser_SupportComplexNumbers = FALSE then return FALSE
  dim i as Integer
  if ubound(args) < lbound(args) then return FALSE
  for i = lbound(args) to ubound(args)
    if EvalValueHasNonzeroImaginary(args(i)) then return TRUE
  next i
  return FALSE
end function

declare function ApplyTimeBinaryScalars(byref leftS as ScalarValue, byref rightS as ScalarValue, byval op as UByte, byref outV as EvalValue) as Boolean
declare function FormatComplexScalarValue(byref sv as ScalarValue) as String
declare function ApplyUnaryComplexSupportScalars(byval fnId as Integer, byref scalarV as ScalarValue, byref outV as EvalValue) as Boolean
declare function ApplyUnaryComplexTrigById(byval fnId as Integer, byval ar as SmFloat, byval ai as SmFloat, byref outR as SmFloat, byref outI as SmFloat) as Boolean
declare function TryApplyUnaryComplexMathOverlay(byval fnId as Integer, byref scalarV as ScalarValue, byref outV as EvalValue) as Boolean
declare function ApplyUnaryBuiltin(byval fnId as Integer, byref scalarV as ScalarValue, byref outV as EvalValue) as Boolean
declare function TryApplyUnaryRealByKind(byval fnId as Integer, byref scalarV as ScalarValue, byref outV as EvalValue) as Boolean
declare sub calcRoundingFn(byval fnId as Integer, byref scalarV as ScalarValue, byref outV as EvalValue)
declare function TryApplyFactorialScalarInt(byval n as SmInt, byref outV as EvalValue) as Boolean

private function ExprStartPointsIntoRootInput() as Boolean
  if len(gSession.rootInputExpr) = 0 then return FALSE
  if gSession.exprStart = 0 then return FALSE
  dim root0 as ZString ptr = StrPtr(gSession.rootInputExpr)
  dim rootEnd as ZString ptr = root0 + len(gSession.rootInputExpr)
  return (gSession.exprStart >= root0) andalso (gSession.exprStart <= rootEnd)
end function

private function ExprTextForErrorSnippet() as String
  if len(gSession.rootInputExpr) > 0 then
    if gSession.exprStart = 0 orelse ExprStartPointsIntoRootInput() then
      return gSession.rootInputExpr
    end if
  end if
  if gSession.exprStart = 0 then return ""
  if len(gSession.rootInputExpr) > 0 then return gSession.rootInputExpr
  return *gSession.exprStart
end function

private function BuildErrorSnippet(byval col as Integer, byref exprText as String) as String
  if len(exprText) = 0 then return ""

  dim exprLen as Integer = len(exprText)
  if col < 1 then col = 1
  if col > exprLen + 1 then col = exprLen + 1

  dim leftSpan as Integer = 18
  dim rightSpan as Integer = 18
  dim startPos as Integer = col - leftSpan
  dim endPos as Integer = col + rightSpan
  if startPos < 1 then startPos = 1
  if endPos > exprLen then endPos = exprLen
  if endPos < startPos then endPos = startPos

  dim snippet as String = mid(exprText, startPos, endPos - startPos + 1)
  dim markerPos as Integer = col - startPos + 1
  if markerPos < 1 then markerPos = 1
  if markerPos > len(snippet) + 1 then markerPos = len(snippet) + 1
  return left(snippet, markerPos - 1) & "|" & mid(snippet, markerPos)
end function

private function StripErrorLocationSuffix(byref errFull as String) as String
  dim posAt as Integer = instr(errFull, FB_STR_AT)
  if posAt > 0 then return left(errFull, posAt - 1)
  return errFull
end function

private sub SetParseErrorAtColumn(byref msg as String, byval col as Integer)
  if gSession.parseError = FALSE then gSession.parseError = TRUE
  if gSession.lastErrorText <> "" then exit sub
  ' Signature hints stay bare (same rule as SetParseError / Parser_IsFunctionHintError).
  if Left(msg, Len(FB_STR_HINT_PREFIX)) = FB_STR_HINT_PREFIX orelse _
      Left(msg, Len(FB_STR_USER_DEFINED_FUNCTION_COLON)) = FB_STR_USER_DEFINED_FUNCTION_COLON then
    gSession.lastErrorText = msg
    exit sub
  end if
  dim exprText as String = gSession.rootInputExpr
  if len(exprText) = 0 then exprText = ExprTextForErrorSnippet()
  if len(exprText) = 0 then
    gSession.lastErrorText = msg
    exit sub
  end if
  dim locationPart as String = FB_STR_AT
  if Parser_ShowErrorLine then locationPart = locationPart & FB_STR_LINE_1_PREFIX
  locationPart = locationPart & FB_STR_COL & ltrim(str(col)) & FB_STR_COLON
  gSession.lastErrorText = msg & locationPart & BuildErrorSnippet(col, exprText)
end sub

private function CurrentParseErrorColumn() as Integer
  if gSession.exprStart = 0 then return 0
  return gSession.errorBaseCol + (gSession.pStream - gSession.exprStart)
end function

private sub CopyUnaryFuncParseColumnsToEvalValue(byref outV as EvalValue)
  outV.unaryFuncErrorCol = gSession.unaryFuncParseErrorCol
  outV.unaryFuncBodyErrorCol = gSession.unaryFuncBodyParseErrorCol
end sub

private function UnaryFunctionFailureMessage(byref innerMsg as String) as String
  if innerMsg = "" then return FB_STR_INCOMPATIBLE_OPERANDS
  if instr(innerMsg, FB_STR_USER_DEFINED_FUNCTION_COLON) > 0 then return innerMsg
  if instr(innerMsg, FB_STR_HINT_PREFIX) > 0 then return innerMsg
  return innerMsg
end function

private function UnaryBodyErrorColumn(byval bodyStartCol as Integer, byval bodyErrorCol as Integer, byref msg as String) as Integer
  if bodyStartCol <= 0 orelse bodyErrorCol <= 0 then return 0
  dim col as Integer = bodyStartCol + bodyErrorCol - 1
  if instr(msg, FB_STR_UNKNOWN_VARIABLE_COLON) > 0 then
    dim uvName as String = trim(mid(msg, instr(msg, FB_STR_UNKNOWN_VARIABLE_COLON) + len(FB_STR_UNKNOWN_VARIABLE_COLON)))
    if len(uvName) > 0 then
      dim identCol as Integer = instr(bodyStartCol, gSession.rootInputExpr, uvName)
      if identCol > 0 then col = identCol
    end if
  end if
  return col
end function

private sub RemapParseErrorToUnaryFuncColumn(byref keyArg as EvalValue)
  dim msg as String = UnaryFunctionFailureMessage(StripErrorLocationSuffix(gSession.lastErrorText))
  dim col as Integer = 0
  '' Named function refs: always point at the function argument, not a body-local column.
  if keyArg.kind = VK_FUNCTION_REF andalso keyArg.unaryFuncErrorCol > 0 then
    col = keyArg.unaryFuncErrorCol
  else
    col = UnaryBodyErrorColumn(keyArg.unaryFuncBodyErrorCol, gSession.unaryLambdaEvalBodyErrorCol, msg)
    if col <= 0 andalso keyArg.unaryFuncErrorCol > 0 then
      col = keyArg.unaryFuncErrorCol
    end if
  end if
  gSession.unaryLambdaEvalBodyErrorCol = 0
  if col <= 0 then exit sub
  gSession.lastErrorText = ""
  gSession.parseError = FALSE
  SetParseErrorAtColumn(msg, col)
end sub

private sub SetParseError(byref msg as String)
  if gSession.parseError = FALSE then gSession.parseError = TRUE
  if gSession.lastErrorText = "" then
    ' Signature hints are not location diagnostics (Parser_IsFunctionHintError).
    if Left(msg, Len(FB_STR_HINT_PREFIX)) = FB_STR_HINT_PREFIX orelse _
        Left(msg, Len(FB_STR_USER_DEFINED_FUNCTION_COLON)) = FB_STR_USER_DEFINED_FUNCTION_COLON then
      gSession.lastErrorText = msg
      exit sub
    end if
    dim isExpr as Boolean = (gSession.exprStart <> 0) andalso (gSession.pStream <> 0) andalso (gSession.pStream >= gSession.exprStart)
    ' Attach when the cursor is in gSession.rootInputExpr, or gSession.rootErrorLocationEnabled (same content,
    ' possibly a copy), or multi-stmt Mid with gSession.errorBaseCol > 1. Nested bodies clear the flag.
    dim attachLoc as Boolean = FALSE
    if isExpr andalso len(gSession.rootInputExpr) > 0 then
      if ExprStartPointsIntoRootInput() orelse gSession.rootErrorLocationEnabled orelse gSession.errorBaseCol > 1 then
        attachLoc = TRUE
      end if
    end if
    if attachLoc then
      dim col as Integer = CurrentParseErrorColumn()
      dim exprText as String = ExprTextForErrorSnippet()
      if len(exprText) = 0 orelse col <= 0 then
        gSession.lastErrorText = msg
      else
        dim locationPart as String = FB_STR_AT
        if Parser_ShowErrorLine then locationPart = locationPart & FB_STR_LINE_1_PREFIX
        locationPart = locationPart & FB_STR_COL & ltrim(str(col)) & FB_STR_COLON
        gSession.lastErrorText = msg & locationPart & BuildErrorSnippet(col, exprText)
      end if
    else
      gSession.lastErrorText = msg
    end if
  end if
end sub

private function ParseErrorTextById(byval id as ParseErrorId) as String
  select case id
    case PARSE_ERR_UNEXPECTED_COMMA: return FB_STR_UNEXPECTED_COMMA
    case PARSE_ERR_INDEXING_REQUIRES_ARRAY: return FB_STR_INDEXING_REQUIRES_AN_ARRAY_VALUE
    case PARSE_ERR_MISSING_INDEX: return FB_STR_MISSING_INDEX
    case PARSE_ERR_ARRAY_INDEX_MUST_BE_SCALAR: return FB_STR_ARRAY_INDEX_MUST_BE_A_SCALAR
    case PARSE_ERR_ARRAY_INDEX_MUST_BE_INTEGER: return FB_STR_ARRAY_INDEX_MUST_BE_AN_INTEGER
    case PARSE_ERR_ARRAY_INDEX_OUT_OF_RANGE: return FB_STR_ARRAY_INDEX_IS_OUT_OF_RANGE
    case PARSE_ERR_MISSING_CLOSING_BRACKET: return FB_STR_MISSING_CLOSING_BRACKET
    case PARSE_ERR_MISSING_CLOSING_PARENTHESIS: return FB_STR_MISSING_CLOSING_PARENTHESIS
    case PARSE_ERR_MISMATCHED_CLOSING_PARENTHESIS: return FB_STR_MISMATCHED_CLOSING_PARENTHESIS
    case PARSE_ERR_MISMATCHED_CLOSING_BRACKET: return FB_STR_MISMATCHED_CLOSING_BRACKET
    case PARSE_ERR_MISMATCHED_CLOSING_BRACE: return FB_STR_MISMATCHED_CLOSING_BRACE
    case PARSE_ERR_BITWISE_INTEGER_OPERANDS: return FB_STR_BITWISE_OPERANDS_MUST_BE_INTEGER_VALUES
    case PARSE_ERR_MODULO_INTEGER_OPERANDS: return FB_STR_MODULO_OPERANDS_MUST_BE_INTEGER_VALUES
    case PARSE_ERR_INCOMPATIBLE_OPERANDS: return FB_STR_INCOMPATIBLE_OPERANDS
    case PARSE_ERR_INVALID_HEX_LITERAL: return FB_STR_INVALID_HEX_LITERAL
    case PARSE_ERR_INVALID_BINARY_LITERAL: return FB_STR_INVALID_BINARY_LITERAL
    case PARSE_ERR_INVALID_OCTAL_LITERAL: return FB_STR_INVALID_OCTAL_LITERAL
    case PARSE_ERR_INTERNAL_UNARY_OP: return FB_STR_INTERNAL_UNARY_OP
    case PARSE_ERR_INTERNAL_BINARY_OP: return FB_STR_INTERNAL_BINARY_OP
    case PARSE_ERR_INTERNAL_EVAL_ERROR: return FB_STR_INTERNAL_EVAL_ERROR
    case PARSE_ERR_NUMERIC_ERROR_IN_POWER_OPERATION: return FB_STR_NUMERIC_ERROR_IN_POWER_OPERATION
    case PARSE_ERR_NUMERIC_ERROR_IN_EXPRESSION: return FB_STR_NUMERIC_ERROR_IN_EXPRESSION
    case PARSE_ERR_USER_FUNCTION_CALL_STACK_OVERFLOW: return FB_STR_USER_FUNCTION_CALL_STACK_OVERFLOW
    case PARSE_ERR_MAX_EVALUATION_DEPTH_REACHED: _
      return FB_STR_MAX_EVALUATION_DEPTH_REACHED & " (" & ltrim(str(BOUND_EVAL_DEPTH_MAX)) & ")"
    case PARSE_ERR_INVALID_NUMERIC_LITERAL: return FB_STR_INVALID_NUMERIC_LITERAL
    case PARSE_ERR_PERCENTAGE_REQUIRES_SCALAR_VALUE: return FB_STR_PERCENTAGE_REQUIRES_SCALAR_VALUE
    case PARSE_ERR_INTERNAL_AGGREGATE_BUILTIN: return FB_STR_INTERNAL_ERROR_IN_AGGREGATE_BUILTIN
    case PARSE_ERR_INTERNAL_SCALAR_BINARY_BUILTIN: return FB_STR_INTERNAL_ERROR_IN_SCALAR_BINARY_BUILTIN
    case PARSE_ERR_INTERNAL_UNARY_MATH_BUILTIN: return FB_STR_INTERNAL_ERROR_IN_UNARY_MATH_BUILTIN
    case PARSE_ERR_UNEXPECTED_TOKEN_AFTER_EXPRESSION: return FB_STR_UNEXPECTED_TOKEN_AFTER_EXPRESSION
    case PARSE_ERR_SCALAR_ONLY_EXPRESSION_ENCOUNTERED_NON: return FB_STR_SCALAR_ONLY_EXPRESSION_ENCOUNTERED_NON
    case PARSE_ERR_PARSE_FAILED: return FB_STR_PARSE_FAILED
    case PARSE_ERR_UNEXPECTED_TOKEN: return FB_STR_UNEXPECTED_TOKEN
    case PARSE_ERR_UNEXPECTED_INPUT: return FB_STR_UNEXPECTED_INPUT
    case PARSE_ERR_CANNOT_ASSIGN_TO_AN_ARRAY_SLICE: return FB_STR_CANNOT_ASSIGN_TO_AN_ARRAY_SLICE
    case else: return ""
  end select
end function

private sub SetParseErrorById(byval id as ParseErrorId)
  dim msg as String = ParseErrorTextById(id)
  SetParseError(msg)
end sub

private sub AppendUniqueName(byref listText as String, byref n as String)
  dim token as String = "," & listText & ","
  if instr(token, "," & n & ",") > 0 then exit sub
  if listText = "" then
    listText = n
  else
    listText &= FB_STR_COMMA & n
  end if
end sub

' Builtin metadata: one row per builtin in K_BUILTIN_META_ROWS (mirrors C++ kBuiltinMeta[] + kUnaryScalarKind[]).
private const BUILTIN_META_ARITY_UNSET as UByte = 254
private const BUILTIN_META_ARITY_UNBOUNDED as UByte = 255

private const BUILTIN_FLAG_UNARY as UInteger = 1u shl 0
private const BUILTIN_FLAG_FORMAT as UInteger = 1u shl 1
private const BUILTIN_FLAG_INTEGER_ONLY as UInteger = 1u shl 2
private const BUILTIN_FLAG_NON_CALCULATING as UInteger = 1u shl 3
private const BUILTIN_FLAG_FINITE_REQUIRED as UInteger = 1u shl 4
private const BUILTIN_FLAG_TRAILING_FORMATTER as UInteger = 1u shl 5

type BuiltinMetaRow
  flags as UInteger
  minArgs as UByte
  maxArgs as UByte
  hintKind as UByte
  unaryScalarKind as UnaryScalarKind
  category as BuiltinCategory
end type

dim shared as BuiltinMetaRow K_BUILTIN_META_ROWS(0 to FUNC__COUNT - 1) = { _
  (BUILTIN_FLAG_NON_CALCULATING, 0, 0, BHK_EMPTY_PAR, USK_NONE, BC_RAND), _ ' Rand
  (BUILTIN_FLAG_FINITE_REQUIRED, 2, 2, BHK_MIN_MAX, USK_NONE, BC_SCALAR_BINARY), _ ' Random
  (BUILTIN_FLAG_FORMAT or BUILTIN_FLAG_NON_CALCULATING or BUILTIN_FLAG_TRAILING_FORMATTER, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_BASE_FORMAT), _ ' Bin
  (BUILTIN_FLAG_FORMAT or BUILTIN_FLAG_NON_CALCULATING or BUILTIN_FLAG_TRAILING_FORMATTER, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_BASE_FORMAT), _ ' Hex
  (BUILTIN_FLAG_FORMAT or BUILTIN_FLAG_NON_CALCULATING or BUILTIN_FLAG_TRAILING_FORMATTER, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_BASE_FORMAT), _ ' Oct
  (0u, 2, 2, BHK_VALUE_POWER, USK_NONE, BC_POW), _ ' Pow
  (0u, 2, 2, BHK_Y_X, USK_NONE, BC_SCALAR_BINARY), _ ' Atan2
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_ANGLE, USK_PRIMARY_TRIG, BC_UNARY_MATH), _ ' Sin
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_ANGLE, USK_PRIMARY_TRIG, BC_UNARY_MATH), _ ' Cos
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_ANGLE, USK_PRIMARY_TRIG, BC_UNARY_MATH), _ ' Tan
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_INVERSE_TRIG, BC_UNARY_MATH), _ ' Asin
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_INVERSE_TRIG, BC_UNARY_MATH), _ ' Acos
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_INVERSE_TRIG, BC_UNARY_MATH), _ ' Atan
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_HYPERBOLIC_TRIG, BC_UNARY_MATH), _ ' Sinh
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_HYPERBOLIC_TRIG, BC_UNARY_MATH), _ ' Cosh
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_HYPERBOLIC_TRIG, BC_UNARY_MATH), _ ' Tanh
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_INVERSE_HYPERBOLIC_TRIG, BC_UNARY_MATH), _ ' Acosh
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_INVERSE_HYPERBOLIC_TRIG, BC_UNARY_MATH), _ ' Asinh
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_INVERSE_HYPERBOLIC_TRIG, BC_UNARY_MATH), _ ' Atanh
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_EXP, BC_UNARY_MATH), _ ' Exp
  (0u, 2, 2, BHK_VALUE_BASE, USK_NONE, BC_LOG), _ ' Log
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_LN, BC_UNARY_MATH), _ ' Ln
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_LOG10, BC_UNARY_MATH), _ ' Log10
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_SQRT, BC_UNARY_MATH), _ ' Sqrt
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_SQR, BC_UNARY_MATH), _ ' Sqr
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_ROUNDING, BC_UNARY_MATH), _ ' Int
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_FRAC, BC_UNARY_MATH), _ ' Frac
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_ABS, BC_UNARY_MATH), _ ' Abs
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_ROUNDING, BC_UNARY_MATH), _ ' Floor
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_ROUNDING, BC_UNARY_MATH), _ ' Ceil
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_ROUNDING, BC_UNARY_MATH), _ ' Trunc
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_ROUNDING, BC_UNARY_MATH), _ ' Round
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_SIGN, BC_UNARY_MATH), _ ' Sign
  (BUILTIN_FLAG_TRAILING_FORMATTER, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_DEG, BC_DEG_RAD), _ ' Deg
  (BUILTIN_FLAG_TRAILING_FORMATTER, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_RAD, BC_DEG_RAD), _ ' Rad
  (0u, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_AGGREGATE), _ ' Sum
  (0u, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_AGGREGATE), _ ' Median
  (0u, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_AGGREGATE), _ ' Variance
  (0u, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_AGGREGATE), _ ' Stddev
  (BUILTIN_FLAG_NON_CALCULATING, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_ARRAY_TRANSFORM), _ ' Sort
  (BUILTIN_FLAG_NON_CALCULATING, 2, 2, BHK_ARRAY_FUNC, USK_NONE, BC_SORTBY), _ ' Sortby
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_NONE, BC_RATIO), _ ' Ratio
  (BUILTIN_FLAG_NON_CALCULATING, 2, 3, BHK_START_STOP_STEP, USK_NONE, BC_RANGE), _ ' Range
  (BUILTIN_FLAG_NON_CALCULATING, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_ARRAY_TRANSFORM), _ ' Reverse
  (BUILTIN_FLAG_NON_CALCULATING, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_ARRAY_TRANSFORM), _ ' Unique
  (BUILTIN_FLAG_NON_CALCULATING, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_ARRAY_TRANSFORM), _ ' Unpack
  (BUILTIN_FLAG_NON_CALCULATING, 0, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_ARRAY_TRANSFORM), _ ' Flat
  (BUILTIN_FLAG_NON_CALCULATING, 2, 2, BHK_X_N, USK_NONE, BC_REPEAT), _ ' Repeat
  (BUILTIN_FLAG_NON_CALCULATING, 0, BUILTIN_META_ARITY_UNBOUNDED, BHK_X, USK_NONE, BC_ARRAY_TRANSFORM), _ ' Len
  (BUILTIN_FLAG_UNARY or BUILTIN_FLAG_INTEGER_ONLY, 1, 1, BHK_N, USK_NONE, BC_FACTORIAL), _ ' Fact
  (BUILTIN_FLAG_UNARY or BUILTIN_FLAG_INTEGER_ONLY, 1, 1, BHK_N, USK_NONE, BC_FACTORINT), _ ' Factorint
  (0u, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_AGGREGATE), _ ' Avg
  (0u, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_AGGREGATE), _ ' Mean
  (0u, 2, 2, BHK_VALUE_DIVISOR, USK_NONE, BC_MOD), _ ' Mod
  (0u, 3, 3, BHK_VALUE_MIN_MAX, USK_NONE, BC_SCALAR_BINARY), _ ' Clamp
  (0u, 2, 2, BHK_X_Y, USK_NONE, BC_SCALAR_BINARY), _ ' Hypot
  (BUILTIN_FLAG_INTEGER_ONLY, 2, 2, BHK_A_B, USK_NONE, BC_SCALAR_BINARY), _ ' Gcd
  (BUILTIN_FLAG_INTEGER_ONLY, 2, 2, BHK_A_B, USK_NONE, BC_SCALAR_BINARY), _ ' Lcm
  (BUILTIN_FLAG_INTEGER_ONLY, 2, 2, BHK_N_R, USK_NONE, BC_SCALAR_BINARY), _ ' Ncr
  (BUILTIN_FLAG_INTEGER_ONLY, 2, 2, BHK_N_R, USK_NONE, BC_SCALAR_BINARY), _ ' Npr
  (0u, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_AGGREGATE), _ ' Product
  (0u, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_AGGREGATE), _ ' Min
  (0u, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_AGGREGATE), _ ' Max
  (BUILTIN_FLAG_FORMAT or BUILTIN_FLAG_NON_CALCULATING or BUILTIN_FLAG_TRAILING_FORMATTER, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_BASE_FORMAT), _ ' Uhex
  (BUILTIN_FLAG_FORMAT or BUILTIN_FLAG_NON_CALCULATING or BUILTIN_FLAG_TRAILING_FORMATTER, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_BASE_FORMAT), _ ' Uoct
  (BUILTIN_FLAG_FORMAT or BUILTIN_FLAG_NON_CALCULATING or BUILTIN_FLAG_TRAILING_FORMATTER, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_BASE_FORMAT), _ ' Ubin
  (0u, 1, 1, BHK_VALUE, USK_NONE, BC_TIME_UNIT), _ ' Milliseconds
  (0u, 1, 1, BHK_VALUE, USK_NONE, BC_TIME_UNIT), _ ' Seconds
  (0u, 1, 1, BHK_VALUE, USK_NONE, BC_TIME_UNIT), _ ' Minutes
  (0u, 1, 1, BHK_VALUE, USK_NONE, BC_TIME_UNIT), _ ' Hours
  (0u, 1, 1, BHK_VALUE, USK_NONE, BC_TIME_UNIT), _ ' Days
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_NONE, BC_UNARY_MATH), _ ' Real
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_NONE, BC_UNARY_MATH), _ ' Imag
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_NONE, BC_UNARY_MATH), _ ' Phase
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_NONE, BC_POLAR_CART), _ ' Polar
  (0u, 1, 2, BHK_VALUE, USK_NONE, BC_POLAR_CART), _ ' Cart
  (BUILTIN_FLAG_UNARY, 1, 1, BHK_VALUE, USK_NONE, BC_UNARY_MATH), _ ' Conj
  (BUILTIN_FLAG_NON_CALCULATING, 2, 2, BHK_ARRAY_FUNC, USK_NONE, BC_FILTER), _ ' Filter
  (0u, 3, 3, BHK_IIF, USK_NONE, BC_IIF), _ ' Iif
  (0u, 2, 2, BHK_ISINSTANCE, USK_NONE, BC_ISINSTANCE), _ ' IsInstance
  (BUILTIN_FLAG_FORMAT or BUILTIN_FLAG_NON_CALCULATING or BUILTIN_FLAG_TRAILING_FORMATTER, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_BASE_FORMAT), _ ' Dec
  (BUILTIN_FLAG_FORMAT or BUILTIN_FLAG_NON_CALCULATING or BUILTIN_FLAG_TRAILING_FORMATTER, 1, BUILTIN_META_ARITY_UNBOUNDED, BHK_DOTDOTDOT, USK_NONE, BC_BASE_FORMAT) _ ' Udec
}

enum OperatorNameId
  OP_NOT = 0
  OP_AND
  OP_OR
  OP_MOD
  OP__COUNT
end enum

enum OperatorCmpNameId
  OP_CMP_NONE = 0
  OP_CMP_EQ  ' =, ==
  OP_CMP_NE  ' <>, !=
  OP_CMP_LT  ' <
  OP_CMP_GT  ' >
  OP_CMP_LE  ' <=
  OP_CMP_GE  ' >=
  OP_CMP__COUNT
end enum

enum OperatorBitNameId
  OP_BIT_NONE = 0
  OP_BIT_AND  ' &
  OP_BIT_OR   ' |
  OP_BIT_XOR  ' ^
  OP_BIT_SHL  ' <<
  OP_BIT_SHR  ' >>
  OP_BIT_MOD  ' % (mod)
  OP_BIT__COUNT
end enum

enum BuiltinConstId
  CONST_PI = 0
  CONST_E
  CONST_INF
  CONST_NAN
  CONST_MILLISECOND
  CONST_SECOND
  CONST_MINUTE
  CONST_HOUR
  CONST_DAY
  CONST_I
  CONST__COUNT
end enum

dim shared FunctionNames(0 to FUNC__COUNT - 1) as String
dim shared OperatorNames(0 to OP__COUNT - 1) as String
dim shared ConstNames(0 to CONST__COUNT - 1) as String
dim shared FunctionNamesInitialized as Boolean = FALSE
dim shared OperatorNamesInitialized as Boolean = FALSE
dim shared ConstNamesInitialized as Boolean = FALSE
const BUILTIN_FN_LOOKUP_CAPACITY as Integer = 127
dim shared BuiltinFnLookupKeys(0 to BUILTIN_FN_LOOKUP_CAPACITY - 1) as String
dim shared BuiltinFnLookupIds(0 to BUILTIN_FN_LOOKUP_CAPACITY - 1) as Integer
dim shared BuiltinFnLookupInitialized as Boolean = FALSE
const BUILTIN_CONST_LOOKUP_CAPACITY as Integer = 32
dim shared BuiltinConstLookupKeys(0 to BUILTIN_CONST_LOOKUP_CAPACITY - 1) as String
dim shared BuiltinConstLookupIds(0 to BUILTIN_CONST_LOOKUP_CAPACITY - 1) as Integer
dim shared BuiltinConstLookupInitialized as Boolean = FALSE

private sub EnsureFunctionNames()
  if FunctionNamesInitialized then exit sub
  FunctionNames(FUNC_RAND) = FB_STR_RAND
  FunctionNames(FUNC_RANDOM) = FB_STR_RANDOM
  FunctionNames(FUNC_BIN) = FB_STR_BIN
  FunctionNames(FUNC_HEX) = FB_STR_HEX
  FunctionNames(FUNC_OCT) = FB_STR_OCT
  FunctionNames(FUNC_POW) = FB_STR_POW
  FunctionNames(FUNC_ATAN2) = FB_STR_ATAN2
  FunctionNames(FUNC_SIN) = FB_STR_SIN
  FunctionNames(FUNC_COS) = FB_STR_COS
  FunctionNames(FUNC_TAN) = FB_STR_TAN
  FunctionNames(FUNC_ASIN) = FB_STR_ASIN
  FunctionNames(FUNC_ACOS) = FB_STR_ACOS
  FunctionNames(FUNC_ATAN) = FB_STR_ATAN
  FunctionNames(FUNC_SINH) = FB_STR_SINH
  FunctionNames(FUNC_COSH) = FB_STR_COSH
  FunctionNames(FUNC_TANH) = FB_STR_TANH
  FunctionNames(FUNC_ACOSH) = FB_STR_ACOSH
  FunctionNames(FUNC_ASINH) = FB_STR_ASINH
  FunctionNames(FUNC_ATANH) = FB_STR_ATANH
  FunctionNames(FUNC_EXP) = FB_STR_EXP
  FunctionNames(FUNC_LOG) = FB_STR_LOG
  FunctionNames(FUNC_LN) = FB_STR_LN
  FunctionNames(FUNC_LOG10) = FB_STR_LOG10
  FunctionNames(FUNC_SQRT) = FB_STR_SQRT
  FunctionNames(FUNC_SQR) = FB_STR_SQR
  FunctionNames(FUNC_INT) = FB_STR_INT
  FunctionNames(FUNC_FRAC) = FB_STR_FRAC
  FunctionNames(FUNC_ABS) = FB_STR_ABS
  FunctionNames(FUNC_FLOOR) = FB_STR_FLOOR
  FunctionNames(FUNC_CEIL) = FB_STR_CEIL
  FunctionNames(FUNC_TRUNC) = FB_STR_TRUNC
  FunctionNames(FUNC_ROUND) = FB_STR_ROUND
  FunctionNames(FUNC_SIGN) = FB_STR_SIGN
  FunctionNames(FUNC_DEG) = FB_STR_DEG
  FunctionNames(FUNC_RAD) = FB_STR_RAD
  FunctionNames(FUNC_SUM) = FB_STR_SUM
  FunctionNames(FUNC_MEDIAN) = FB_STR_MEDIAN
  FunctionNames(FUNC_VARIANCE) = FB_STR_VARIANCE
  FunctionNames(FUNC_STDDEV) = FB_STR_STDDEV
  FunctionNames(FUNC_SORT) = FB_STR_SORT
  FunctionNames(FUNC_SORTBY) = FB_STR_SORTBY
  FunctionNames(FUNC_RATIO) = FB_STR_RATIO
  FunctionNames(FUNC_RANGE) = FB_STR_RANGE
  FunctionNames(FUNC_REVERSE) = FB_STR_REVERSE
  FunctionNames(FUNC_UNIQUE) = FB_STR_UNIQUE
  FunctionNames(FUNC_UNPACK) = FB_STR_UNPACK
  FunctionNames(FUNC_FLAT) = FB_STR_FLAT
  FunctionNames(FUNC_REPEAT) = FB_STR_REPEAT
  FunctionNames(FUNC_LEN) = FB_STR_LEN
  FunctionNames(FUNC_FACT) = FB_STR_FACT
  FunctionNames(FUNC_FACTORINT) = FB_STR_FACTORINT
  FunctionNames(FUNC_AVG) = FB_STR_AVG
  FunctionNames(FUNC_MEAN) = FB_STR_MEAN
  FunctionNames(FUNC_MOD) = FB_STR_MOD
  FunctionNames(FUNC_CLAMP) = FB_STR_CLAMP
  FunctionNames(FUNC_HYPOT) = FB_STR_HYPOT
  FunctionNames(FUNC_GCD) = FB_STR_GCD
  FunctionNames(FUNC_LCM) = FB_STR_LCM
  FunctionNames(FUNC_NCR) = FB_STR_NCR
  FunctionNames(FUNC_NPR) = FB_STR_NPR
  FunctionNames(FUNC_PRODUCT) = FB_STR_PRODUCT
  FunctionNames(FUNC_MIN) = FB_STR_MIN
  FunctionNames(FUNC_MAX) = FB_STR_MAX
  FunctionNames(FUNC_UHEX) = FB_STR_UHEX
  FunctionNames(FUNC_UOCT) = FB_STR_UOCT
  FunctionNames(FUNC_UBIN) = FB_STR_UBIN
  FunctionNames(FUNC_MILLISECONDS) = FB_STR_MILLISECONDS
  FunctionNames(FUNC_SECONDS) = FB_STR_SECONDS
  FunctionNames(FUNC_MINUTES) = FB_STR_MINUTES
  FunctionNames(FUNC_HOURS) = FB_STR_HOURS
  FunctionNames(FUNC_DAYS) = FB_STR_DAYS
  FunctionNames(FUNC_REAL) = FB_STR_REAL
  FunctionNames(FUNC_IMAG) = FB_STR_IMAG
  FunctionNames(FUNC_PHASE) = FB_STR_PHASE
  FunctionNames(FUNC_POLAR) = FB_STR_POLAR
  FunctionNames(FUNC_CART) = FB_STR_CART
  FunctionNames(FUNC_CONJ) = FB_STR_CONJ
  FunctionNames(FUNC_FILTER) = FB_STR_FILTER
  FunctionNames(FUNC_IIF) = FB_STR_IIF
  FunctionNames(FUNC_ISINSTANCE) = FB_STR_ISINSTANCE
  FunctionNames(FUNC_DEC) = FB_STR_DEC
  FunctionNames(FUNC_UDEC) = FB_STR_UDEC
  FunctionNamesInitialized = TRUE
end sub

private function HashLowerIdent(byref s as String) as UInteger
  dim h as UInteger = 2166136261u
  dim n as Integer = len(s)
  if n = 0 then return h
  dim p as UByte ptr = cast(UByte ptr, StrPtr(s))
  dim i as Integer
  for i = 0 to n - 1
    h xor= p[i]
    h *= 16777619u
  next i
  return h
end function

'' Open-addressing name tables: ``keys()`` / ``ids()`` share bounds 0..capacity-1; empty key marks a free slot.
private sub NameLookupReset(keys() as String, ids() as Integer)
  dim i as Integer
  for i = lbound(keys) to ubound(keys)
    keys(i) = ""
    ids(i) = -1
  next i
end sub

private sub NameLookupInsert(keys() as String, ids() as Integer, byref key as String, byval id as Integer)
  dim capacity as Integer = ubound(keys) + 1
  dim slot as Integer = CInt(HashLowerIdent(key) mod capacity)
  dim probed as Integer
  for probed = 0 to capacity - 1
    if keys(slot) = "" then
      keys(slot) = key
      ids(slot) = id
      exit sub
    elseif keys(slot) = key then
      exit sub
    end if
    slot = (slot + 1) mod capacity
  next probed
end sub

private function NameLookupFind(keys() as String, ids() as Integer, byref lowKey as String) as Integer
  dim capacity as Integer = ubound(keys) + 1
  dim slot as Integer = CInt(HashLowerIdent(lowKey) mod capacity)
  dim probed as Integer
  for probed = 0 to capacity - 1
    if keys(slot) = "" then return -1
    if keys(slot) = lowKey then return ids(slot)
    slot = (slot + 1) mod capacity
  next probed
  return -1
end function

private sub EnsureBuiltinFunctionLookup()
  if BuiltinFnLookupInitialized then exit sub
  EnsureFunctionNames()
  NameLookupReset(BuiltinFnLookupKeys(), BuiltinFnLookupIds())
  dim i as Integer
  for i = 0 to FUNC__COUNT - 1
    NameLookupInsert(BuiltinFnLookupKeys(), BuiltinFnLookupIds(), FunctionNames(i), i)
  next i
  NameLookupInsert(BuiltinFnLookupKeys(), BuiltinFnLookupIds(), FB_STR_ARCSIN, FUNC_ASIN)
  NameLookupInsert(BuiltinFnLookupKeys(), BuiltinFnLookupIds(), FB_STR_ARCCOS, FUNC_ACOS)
  NameLookupInsert(BuiltinFnLookupKeys(), BuiltinFnLookupIds(), FB_STR_ARCTAN, FUNC_ATAN)
  NameLookupInsert(BuiltinFnLookupKeys(), BuiltinFnLookupIds(), FB_STR_FRACT, FUNC_FRAC)
  NameLookupInsert(BuiltinFnLookupKeys(), BuiltinFnLookupIds(), FB_STR_SORTED, FUNC_SORT)
  NameLookupInsert(BuiltinFnLookupKeys(), BuiltinFnLookupIds(), FB_STR_REVERSED, FUNC_REVERSE)
  NameLookupInsert(BuiltinFnLookupKeys(), BuiltinFnLookupIds(), FB_STR_FACTORIAL, FUNC_FACT)
  NameLookupInsert(BuiltinFnLookupKeys(), BuiltinFnLookupIds(), FB_STR_PROD, FUNC_PRODUCT)
  NameLookupInsert(BuiltinFnLookupKeys(), BuiltinFnLookupIds(), FB_STR_LENGTH, FUNC_LEN)
  BuiltinFnLookupInitialized = TRUE
end sub

private sub EnsureOperatorNames()
  if OperatorNamesInitialized then exit sub
  OperatorNames(OP_NOT) = FB_STR_NOT
  OperatorNames(OP_AND) = FB_STR_AND
  OperatorNames(OP_OR) = FB_STR_OR
  OperatorNames(OP_MOD) = FB_STR_MOD
  OperatorNamesInitialized = TRUE
end sub

'' Spelling for each BuiltinConstId; keep TryGetConstant in sync when adding constants.
private sub EnsureConstNames()
  if ConstNamesInitialized then exit sub
  ConstNames(CONST_PI) = FB_STR_PI
  ConstNames(CONST_E) = FB_STR_E
  ConstNames(CONST_INF) = FB_STR_INF
  ConstNames(CONST_NAN) = FB_STR_NAN
  ConstNames(CONST_MILLISECOND) = FB_STR_MILLISECOND
  ConstNames(CONST_SECOND) = FB_STR_SECOND
  ConstNames(CONST_MINUTE) = FB_STR_MINUTE
  ConstNames(CONST_HOUR) = FB_STR_HOUR
  ConstNames(CONST_DAY) = FB_STR_DAY
  ConstNames(CONST_I) = FB_STR_I
  ConstNamesInitialized = TRUE
end sub

private sub EnsureBuiltinConstLookup()
  if BuiltinConstLookupInitialized then exit sub
  EnsureConstNames()
  NameLookupReset(BuiltinConstLookupKeys(), BuiltinConstLookupIds())
  dim i as Integer
  for i = 0 to CONST__COUNT - 1
    NameLookupInsert(BuiltinConstLookupKeys(), BuiltinConstLookupIds(), ConstNames(i), i)
  next i
  BuiltinConstLookupInitialized = TRUE
end sub

private function TryFindBuiltinConstId(byref n as String) as Integer
  EnsureBuiltinConstLookup()
  return NameLookupFind(BuiltinConstLookupKeys(), BuiltinConstLookupIds(), lcase(n))
end function

private function GetFunctionName(byval id as BuiltinFunctionId) as String
  EnsureFunctionNames()
  return FunctionNames(id)
end function

private function OpName(byval id as OperatorNameId) as String
  EnsureOperatorNames()
  return OperatorNames(id)
end function

private function TryFindBuiltinFunctionId(byref nameText as String) as Integer
  EnsureBuiltinFunctionLookup()
  return NameLookupFind(BuiltinFnLookupKeys(), BuiltinFnLookupIds(), lcase(nameText))
end function

private function IsOpKeyword(byref nameText as String, byval id as OperatorNameId) as Boolean
  return lcase(nameText) = OpName(id)
end function

private const BUILTIN_ARITY_UNBOUNDED as Integer = BUILTIN_META_ARITY_UNBOUNDED

private function GetBuiltinCategory(byval fnId as Integer) as BuiltinCategory
  if fnId < 0 orelse fnId >= FUNC__COUNT then return BC_UNKNOWN
  return K_BUILTIN_META_ROWS(fnId).category
end function

private sub ApplyBuiltinFormatRenderMeta(byval fnId as Integer, byref outV as EvalValue)
  if (fnId = FUNC_HEX) orelse (fnId = FUNC_UHEX) then
    outV.renderBase = 16
  elseif (fnId = FUNC_OCT) orelse (fnId = FUNC_UOCT) then
    outV.renderBase = 8
  elseif (fnId = FUNC_DEC) orelse (fnId = FUNC_UDEC) then
    outV.renderBase = FB_RENDER_BASE_PLAIN_DEC
  else
    outV.renderBase = 2
  end if
  outV.renderUnsigned = (fnId = FUNC_UHEX) orelse (fnId = FUNC_UOCT) orelse (fnId = FUNC_UBIN) orelse (fnId = FUNC_UDEC)
end sub

private sub ClearBaseFormatIntPowerDisplay(byref v as EvalValue)
  if v.kind = VK_ARRAY then
    if ubound(v.arr) < lbound(v.arr) then exit sub
    dim i as Integer
    for i = lbound(v.arr) to ubound(v.arr)
      v.arr(i).flags and= not CUInt(SVF_RENDER_INT_POWER)
    next i
  elseif v.kind = VK_SCALAR then
    v.scalarValue.flags and= not CUInt(SVF_RENDER_INT_POWER)
  end if
end sub

private function HasBuiltinFlag(byval id as Integer, byval flagMask as UInteger) as Boolean
  if id < 0 orelse id >= FUNC__COUNT then return FALSE
  return (K_BUILTIN_META_ROWS(id).flags and flagMask) <> 0u
end function

private function IsUnaryBuiltin(byref fn as String) as Boolean
  dim id as Integer = TryFindBuiltinFunctionId(lcase(fn))
  return HasBuiltinFlag(id, BUILTIN_FLAG_UNARY)
end function

private function GetBuiltinHintKind(byval id as Integer) as BuiltinHintKind
  if id < 0 orelse id >= FUNC__COUNT then return BHK_NONE
  return CInt(K_BUILTIN_META_ROWS(id).hintKind)
end function

private function GetBuiltinHintDisplayName(byval id as Integer, byref lowFn as String) as String
  select case id
    case FUNC_ASIN
      if lowFn = FB_STR_ARCSIN then return GetFunctionName(FUNC_ASIN)
    case FUNC_ACOS
      if lowFn = FB_STR_ARCCOS then return GetFunctionName(FUNC_ACOS)
    case FUNC_ATAN
      if lowFn = FB_STR_ARCTAN then return GetFunctionName(FUNC_ATAN)
    case FUNC_FRAC
      if lowFn = FB_STR_FRACT then return GetFunctionName(FUNC_FRAC)
    case FUNC_SORT
      if lowFn = FB_STR_SORTED then return GetFunctionName(FUNC_SORT)
    case FUNC_REVERSE
      if lowFn = FB_STR_REVERSED then return GetFunctionName(FUNC_REVERSE)
    case FUNC_FACT
      if lowFn = FB_STR_FACTORIAL then return GetFunctionName(FUNC_FACT)
    case FUNC_PRODUCT
      if lowFn = FB_STR_PROD then return GetFunctionName(FUNC_PRODUCT)
    case FUNC_LEN
      if lowFn = FB_STR_LENGTH then return GetFunctionName(FUNC_LEN)
  end select
  return lowFn
end function

private function TryGetBuiltinSignatureHint(byref fn as String, byref hint as String) as Boolean
  dim lowFn as String = lcase(fn)
  dim id as Integer = TryFindBuiltinFunctionId(lowFn)
  if id < 0 then return FALSE
  dim kind as BuiltinHintKind = GetBuiltinHintKind(id)
  dim displayFn as String = GetBuiltinHintDisplayName(id, lowFn)
  select case kind
    case BHK_EMPTY_PAR: hint = GetFunctionName(id) & FB_STR_PAR
    case BHK_MIN_MAX: hint = GetFunctionName(id) & FB_STR_PAR_MIN_COMMA_MAX
    case BHK_DOTDOTDOT: hint = displayFn & FB_STR_PAR_DOTDOTDOT
    case BHK_VALUE_POWER: hint = GetFunctionName(id) & FB_STR_PAR_VALUE_COMMA_POWER
    case BHK_Y_X: hint = GetFunctionName(id) & FB_STR_PAR_Y_COMMA_X
    case BHK_ANGLE: hint = displayFn & FB_STR_PAR_ANGLE
    case BHK_VALUE: hint = displayFn & FB_STR_PAR_VALUE
    case BHK_VALUE_BASE: hint = GetFunctionName(id) & FB_STR_PAR_VALUE_COMMA_BASE
    case BHK_N: hint = GetFunctionName(id) & FB_STR_PAR_N
    case BHK_VALUE_DIVISOR: hint = GetFunctionName(id) & FB_STR_PAR_VALUE_COMMA_DIVISOR
    case BHK_VALUE_MIN_MAX: hint = GetFunctionName(id) & FB_STR_PAR_VALUE_COMMA_MIN_COMMA_MAX
    case BHK_X_Y: hint = GetFunctionName(id) & FB_STR_PAR_X_COMMA_Y
    case BHK_A_B: hint = lowFn & FB_STR_PAR_A_COMMA_B
    case BHK_N_R: hint = lowFn & FB_STR_PAR_N_COMMA_R
    case BHK_X_N: hint = GetFunctionName(id) & FB_STR_PAR_X_COMMA_N
    case BHK_X: hint = displayFn & FB_STR_PAR_X
    case BHK_START_STOP_STEP: hint = GetFunctionName(id) & FB_STR_PAR_START_COMMA_STOP_COMMA_STEP
    case BHK_ARRAY_FUNC: hint = displayFn & FB_STR_PAR_ARRAY_COMMA_FUNC
    case BHK_IIF: hint = GetFunctionName(id) & FB_STR_PAR_CONDITION_COMMA_TRUE_COMMA_FALSE
    case BHK_ISINSTANCE: hint = GetFunctionName(id) & FB_STR_PAR_VALUE_COMMA_TYPE
    case else: return FALSE
  end select
  return TRUE
end function

private function IsLogicalBinaryOperatorKeyword(byref nameText as String) as Boolean
  return IsOpKeyword(nameText, OP_AND) orelse IsOpKeyword(nameText, OP_OR)
end function

private function IsReservedOperatorKeyword(byref nameText as String) as Boolean
  return IsOpKeyword(nameText, OP_NOT) orelse IsLogicalBinaryOperatorKeyword(nameText)
end function

private function IsBuiltinFunctionName(byref nameText as String) as Boolean
  return (TryFindBuiltinFunctionId(nameText) >= 0)
end function

private function IsReservedUserFunctionName(byref nameText as String) as Boolean
  if IsBuiltinFunctionName(nameText) then return TRUE
  if IsReservedOperatorKeyword(nameText) then return TRUE
  return FALSE
end function

'' Case-insensitive test for the reserved name ``ans`` without allocating a lowercased copy (ASCII letters only).
private function IsAnsNameText(byref s as String) as Boolean
  if len(s) <> 3 then return FALSE
  return ((s[0] or 32) = 97) andalso ((s[1] or 32) = 110) andalso ((s[2] or 32) = 115)
end function

private function IsReservedBuiltinVariableNameForUserFunction(byref nameText as String) as Boolean
  return IsAnsNameText(nameText)
end function

private function IsTrailingFormatterFunctionName(byref nameText as String) as Boolean
  dim lowName as String = lcase(nameText)
  dim id as Integer = TryFindBuiltinFunctionId(lowName)
  return HasBuiltinFlag(id, BUILTIN_FLAG_TRAILING_FORMATTER)
end function

private function TryRewriteTrailingFormatterStmt(byref stmt as String, byref rewritten as String) as Boolean
  dim s as String = trim(stmt)
  if len(s) = 0 then return FALSE
  dim p as ZString ptr = strptr(s)
  dim n as Integer = len(s)
  dim i as Integer = 0
  dim ch as UByte = p[i]
  if not ((ch >= asc("A") andalso ch <= asc("Z")) orelse (ch >= asc("a") andalso ch <= asc("z")) orelse ch = asc("_")) then return FALSE
  while i < n
    ch = p[i]
    if (ch >= asc("A") andalso ch <= asc("Z")) orelse (ch >= asc("a") andalso ch <= asc("z")) orelse (ch >= asc("0") andalso ch <= asc("9")) orelse ch = asc("_") then
      i += 1
    else
      exit while
    end if
  wend
  dim fnName as String = left(s, i)
  if IsTrailingFormatterFunctionName(fnName) = FALSE then return FALSE
  while i < n andalso (p[i] = asc(" ") orelse p[i] = 9)
    i += 1
  wend
  dim rest as String = mid(s, i + 1)
  if len(rest) = 0 then
    rewritten = lcase(fnName) & FB_STR_PAR_ANS
    return TRUE
  end if
  if rest[0] <> CHAR_LPAREN then return FALSE
  dim rp as ZString ptr = strptr(rest)
  dim rLen as Integer = len(rest)
  dim rPos as Integer = 1
  while rPos < rLen
    ch = rp[rPos]
    if ch = asc(" ") orelse ch = 9 then
      rPos += 1
    else
      exit while
    end if
  wend
  if rPos >= rLen orelse rp[rPos] <> CHAR_RPAREN then return FALSE
  rPos += 1
  while rPos < rLen
    ch = rp[rPos]
    if ch = asc(" ") orelse ch = 9 then
      rPos += 1
    else
      return FALSE
    end if
  wend
  rewritten = lcase(fnName) & FB_STR_PAR_ANS
  return TRUE
end function

'' 10^n as SmUInt. Precondition: 0 <= n < SM_POW10_SMUINT_COUNT (checked by assert in debug builds; any other n gives 1,
'' where C++ pow10SmUInt asserts). Table built once by exact multiplication.
private function Pow10SmUInt(byval n as Integer) as SmUInt
  assert(n >= 0 andalso n < SM_POW10_SMUINT_COUNT)
  static pow10Tab(0 to SM_POW10_SMUINT_COUNT - 1) as SmUInt
  static ready as Boolean = FALSE
  if ready = FALSE then
    dim i as Integer
    pow10Tab(0) = 1
    for i = 1 to SM_POW10_SMUINT_COUNT - 1
      pow10Tab(i) = pow10Tab(i - 1) * 10
    next i
    ready = TRUE
  end if
  if n < 0 orelse n >= SM_POW10_SMUINT_COUNT then return 1
  return pow10Tab(n)
end function

'' Largest n whose factorial fits SmInt (20 for 64 bits).
private function FactorialMaxArg() as Integer
  static limit as Integer = -1
  if limit < 0 then
    dim f as SmInt = 1
    dim n as Integer = 0
    while f <= SM_INT_MAX \ (n + 1)
      n += 1
      f *= n
    wend
    limit = n
  end if
  return limit
end function

'' n! as SmInt. Precondition: 0 <= n <= FactorialMaxArg() (checked by assert in debug builds; callers range-check first,
'' like C++ factorialInt).
private function FactorialInt(byval n as Integer) as SmInt
  assert(n >= 0 andalso n <= FactorialMaxArg())
  static factTab() as SmInt
  static ready as Boolean = FALSE
  if ready = FALSE then
    dim top as Integer = FactorialMaxArg()
    dim i as Integer
    redim factTab(0 to top)
    factTab(0) = 1
    for i = 1 to top
      factTab(i) = factTab(i - 1) * i
    next i
    ready = TRUE
  end if
  return factTab(n)
end function

'' mag < 2^mantissa: the integer magnitude is exactly representable as SmFloat.
private function IsMagBelowExactFloatLimit(byval mag as SmUInt) as Boolean
  if SM_EXACT_LIMIT_COVERS_SMUINT then return TRUE
  return mag < SM_EXACT_LIMIT_MAG
end function

private function TryAddSmUIntChecked(byval a as SmUInt, byval b as SmUInt, byref outV as SmUInt) as Boolean
  if a > (SM_UINT_MAX - b) then return FALSE
  outV = a + b
  return TRUE
end function

private function TryMulSmUIntChecked(byval a as SmUInt, byval b as SmUInt, byref outV as SmUInt) as Boolean
  if b <> SmCUInt(0) andalso a > (SM_UINT_MAX \ b) then return FALSE
  outV = a * b
  return TRUE
end function

private function TryMult10_N_TimesImpl(byval x as SmUInt, byval N as Integer, byref outV as SmUInt) as Boolean
  outV = x
  if N <= 0 then return TRUE

  while N >= SM_POW10_SMUINT_COUNT - 1
    if TryMulSmUIntChecked(outV, Pow10SmUInt(SM_POW10_SMUINT_COUNT - 1), outV) = FALSE then return FALSE
    N -= SM_POW10_SMUINT_COUNT - 1
  wend

  if N > 0 then
    dim m as SmUInt = Pow10SmUInt(N)
    if TryMulSmUIntChecked(outV, m, outV) = FALSE then return FALSE
  end if

  return TRUE
end function

private function quickMult10(byval x as SmUInt) as SmUInt
  ' x*10 = x*(8+2) = x*8 + x*2 = (x<<3) + (x<<1)
  return (x shl 3) + (x shl 1)
end function

private function TryMult10OnceChecked(byval x as SmUInt, byref outV as SmUInt) as Boolean
  if x > (SM_UINT_MAX \ SmCUInt(10)) then return FALSE
  outV = quickMult10(x)
  return TRUE
end function

'' sin/cos/tan use MinGW libc for |theta| < 2^53; at 2^53 and above, results are rejected.
private function IsTrigRadiansInRange(byval radians as SmFloat) as Boolean
  if IsNaNValue(radians) orelse IsInfValue(radians) then return FALSE
  return abs(radians) < SM_MAX_EXACT_INT_FROM_FLOAT
end function

private function IsTrigCartesianInRange(byval ar as SmFloat, byval ai as SmFloat) as Boolean
  return IsTrigRadiansInRange(ar) andalso IsTrigRadiansInRange(ai)
end function

private function IsUnaryTrigFnId(byval fnId as Integer) as Boolean
  return (fnId = FUNC_SIN) orelse (fnId = FUNC_COS) orelse (fnId = FUNC_TAN) orelse _
         (fnId = FUNC_SINH) orelse (fnId = FUNC_COSH) orelse (fnId = FUNC_TANH)
end function

private sub ScalarClearImag(byref sv as ScalarValue)
  sv.imag = 0.0
  sv.imagExactInt = 0
  sv.imagExactUInt = 0
  sv.flags and= not (SVF_IMAG_EXACT_SMINT_VALID or SVF_IMAG_EXACT_SMUINT_VALID)
end sub

private sub ScalarSetImagExactSmIntValid(byref sv as ScalarValue, byval v as Boolean)
  if v then
    sv.flags or= SVF_IMAG_EXACT_SMINT_VALID
  else
    sv.flags and= not CUInt(SVF_IMAG_EXACT_SMINT_VALID)
  end if
end sub

private sub ScalarSetImagExactSmUIntValid(byref sv as ScalarValue, byval v as Boolean)
  if v then
    sv.flags or= SVF_IMAG_EXACT_SMUINT_VALID
  else
    sv.flags and= not CUInt(SVF_IMAG_EXACT_SMUINT_VALID)
  end if
end sub

private function ScalarNumericReal(byref sv as ScalarValue) as SmFloat
  ScalarRepairExactMetadata(sv)
  if ScalarHasRenderRational(sv) then
    if IsNaNValue(sv.scalar) orelse IsInfValue(sv.scalar) orelse sv.scalar <> 0.0 then return sv.scalar
    if sv.exactUInt = 0 then return sv.scalar
    return SmCFloat(sv.exactInt) / SmCFloat(sv.exactUInt)
  end if
  if ScalarExactSmIntValid(sv) then
    if sv.exactInt = SM_INT_MIN then return SM_FLOAT_SMINT_MIN
    return SmCFloat(sv.exactInt)
  end if
  if sv.scalarStorageKind = SSK_SMINT then
    if sv.exactInt = SM_INT_MIN then return SM_FLOAT_SMINT_MIN
    return SmCFloat(sv.exactInt)
  end if
  if ScalarExactSmUIntValid(sv) then return SmCFloat(sv.exactUInt)
  if sv.scalarStorageKind = SSK_SMUINT then return SmCFloat(sv.exactUInt)
  return sv.scalar
end function

private function ScalarNumericImag(byref sv as ScalarValue) as SmFloat
  ScalarRepairExactMetadata(sv)
  if ScalarHasImagRenderRational(sv) then
    if IsNaNValue(sv.imag) orelse IsInfValue(sv.imag) orelse sv.imag <> 0.0 then return sv.imag
    if sv.imagExactUInt = 0 then return sv.imag
    return SmCFloat(sv.imagExactInt) / SmCFloat(sv.imagExactUInt)
  end if
  if ScalarImagExactSmIntValid(sv) orelse ScalarImagExactSmUIntValid(sv) then
    if ScalarImagExactMetadataMatchesFloat(sv) = FALSE then return sv.imag
  end if
  if ScalarImagExactSmIntValid(sv) then
    return SmCFloat(sv.imagExactInt)
  end if
  if ScalarImagExactSmUIntValid(sv) then
    return SmCFloat(sv.imagExactUInt)
  end if
  return sv.imag
end function

'' Exact SmInt for arithmetic/metadata (not render-rational numerator storage).
function ScalarExactSmIntValid(byref sv as ScalarValue) as Boolean
  if ScalarHasRenderRational(sv) then return FALSE
  return ScalarExactSmIntMetadataValid(sv)
end function

sub ScalarSetExactSmIntValid(byref sv as ScalarValue, byval v as Boolean)
  if v then
    sv.flags or= SVF_EXACT_SMINT_VALID
  else
    sv.flags and= not CUInt(SVF_EXACT_SMINT_VALID)
  end if
end sub

function ScalarExactSmUIntValid(byref sv as ScalarValue) as Boolean
  if ScalarHasRenderRational(sv) then return FALSE
  return ScalarExactSmUIntMetadataValid(sv)
end function

sub ScalarSetExactSmUIntValid(byref sv as ScalarValue, byval v as Boolean)
  if v then
    sv.flags or= SVF_EXACT_SMUINT_VALID
  else
    sv.flags and= not CUInt(SVF_EXACT_SMUINT_VALID)
  end if
end sub

private sub ScalarSyncExactSmIntWithSmUIntMirror(byref sv as ScalarValue, byval n as SmInt)
  ScalarSetExactSmIntValid(sv, TRUE)
  sv.exactInt = n
  if n >= 0 then
    ScalarSetExactSmUIntValid(sv, TRUE)
    sv.exactUInt = SmCUInt(n)
  else
    ScalarSetExactSmUIntValid(sv, FALSE)
    sv.exactUInt = 0
  end if
end sub

private sub ScalarSyncExactSmUIntWithIntMirror(byref sv as ScalarValue, byval n as SmUInt)
  ScalarSetExactSmUIntValid(sv, TRUE)
  sv.exactUInt = n
  if n <= SM_INT_MAX_U then
    ScalarSetExactSmIntValid(sv, TRUE)
    sv.exactInt = SmCInt(n)
  else
    ScalarSetExactSmIntValid(sv, FALSE)
    sv.exactInt = 0
  end if
end sub

private sub ScalarSyncImagExactSmIntWithSmUIntMirror(byref sv as ScalarValue, byval n as SmInt)
  ScalarSetImagExactSmIntValid(sv, TRUE)
  sv.imagExactInt = n
  if n >= 0 then
    ScalarSetImagExactSmUIntValid(sv, TRUE)
    sv.imagExactUInt = SmCUInt(n)
  else
    ScalarSetImagExactSmUIntValid(sv, FALSE)
    sv.imagExactUInt = 0
  end if
end sub

'' Keep SVF_* flags aligned with scalarStorageKind and exact* fields (stale flags break exact complex ops).
sub ScalarRepairExactMetadata(byref sv as ScalarValue)
  select case sv.scalarStorageKind
  case SSK_SMINT
    ScalarSetExactSmIntValid(sv, TRUE)
    if sv.exactInt >= 0 then
      ScalarSetExactSmUIntValid(sv, TRUE)
      sv.exactUInt = SmCUInt(sv.exactInt)
    elseif sv.exactUInt <> 0 then
      ScalarSetExactSmUIntValid(sv, TRUE)
    else
      ScalarSetExactSmUIntValid(sv, FALSE)
      sv.exactUInt = 0
    end if
  case SSK_SMUINT
    ScalarSetExactSmUIntValid(sv, TRUE)
    if sv.exactUInt <= SM_INT_MAX_U then
      ScalarSetExactSmIntValid(sv, TRUE)
      sv.exactInt = SmCInt(sv.exactUInt)
    else
      ScalarSetExactSmIntValid(sv, FALSE)
      sv.exactInt = 0
    end if
  case else
    '' Rationals keep num/den in exactInt/exactUInt with SVF_RENDER_RATIONAL (not SSK_SMINT).
    if (sv.flags and SVF_RENDER_RATIONAL) <> 0 then
      ScalarSetExactSmIntValid(sv, TRUE)
      ScalarSetExactSmUIntValid(sv, TRUE)
    else
      ScalarSetExactSmIntValid(sv, FALSE)
      ScalarSetExactSmUIntValid(sv, FALSE)
    end if
  end select
  '' INT_POWER stores base in imagExactInt and exponent in imagExactUInt; do not remap imag fields.
  if (sv.flags and SVF_RENDER_INT_POWER) = 0 then
    dim tIm as SmInt
    if ScalarImagExactSmIntValid(sv) = FALSE andalso sv.imagExactInt <> 0 then
      if TryGetExactSmIntFromFloat(sv.imag, tIm) andalso tIm = sv.imagExactInt then
        ScalarSetImagExactSmIntValid(sv, TRUE)
        if sv.imagExactInt >= 0 then
          ScalarSetImagExactSmUIntValid(sv, TRUE)
          sv.imagExactUInt = SmCUInt(sv.imagExactInt)
        end if
      end if
    elseif ScalarImagExactSmUIntValid(sv) = FALSE andalso sv.imagExactUInt <> 0 then
      if TryGetExactSmIntFromFloat(sv.imag, tIm) andalso SmCUInt(tIm) = sv.imagExactUInt then
        ScalarSetImagExactSmUIntValid(sv, TRUE)
        if sv.imagExactUInt <= SM_INT_MAX_U then
          ScalarSetImagExactSmIntValid(sv, TRUE)
          sv.imagExactInt = SmCInt(sv.imagExactUInt)
        end if
      end if
    end if
  end if
end sub

private sub ScalarNormalizeIfPureReal(byref sv as ScalarValue)
  if ScalarHasNonzeroImaginaryPart(sv) = FALSE then
    ScalarClearImag(sv)
  end if
end sub

private sub ScalarLoadCartesian(byref sv as ScalarValue, byref ar as SmFloat, byref ai as SmFloat)
  ar = ScalarNumericReal(sv)
  ai = ScalarNumericImag(sv)
end sub

private sub ValueClearLambdaPayload(byref v as EvalValue)
  erase v.lambdaParams
  v.lambdaBody = ""
  v.unaryFuncErrorCol = 0
  v.unaryFuncBodyErrorCol = 0
end sub

private sub ValueSetScalar(byref v as EvalValue, byval n as SmFloat)
  ValueClearLambdaPayload(v)
  v.funcRefName = ""
  v.kind = VK_SCALAR
  v.scalarValue.scalarStorageKind = SSK_SMFLOATINGPOINT
  v.scalarValue.flags and= not CUInt(SVF_RENDER_RATIONAL or SVF_IMAG_RENDER_RATIONAL or SVF_RENDER_INT_POWER)
  v.scalarValue.scalar = n
  ScalarClearImag(v.scalarValue)
  v.expandArgs = FALSE
  v.renderBase = 0
  v.renderUnsigned = FALSE
  ScalarSetExactSmIntValid(v.scalarValue, FALSE)
  v.scalarValue.exactInt = 0
  ScalarSetExactSmUIntValid(v.scalarValue, FALSE)
  v.scalarValue.exactUInt = 0
  erase v.arr
end sub

private function ScalarValueFromEvalScalar(byref v as EvalValue) as ScalarValue
  dim outV as ScalarValue
  outV.scalarStorageKind = v.scalarStorageKind
  outV.scalar = v.scalar
  outV.exactInt = v.exactInt
  outV.exactUInt = v.exactUInt
  outV.imag = v.scalarValue.imag
  outV.imagExactInt = v.scalarValue.imagExactInt
  outV.imagExactUInt = v.scalarValue.imagExactUInt
  outV.flags = v.scalarValue.flags
  return outV
end function

private sub EvalScalarFromScalarValue(byref s as ScalarValue, byref outV as EvalValue)
  ValueSetScalar(outV, s.scalar)
  outV.scalarStorageKind = s.scalarStorageKind
  outV.scalarValue.exactInt = s.exactInt
  outV.scalarValue.exactUInt = s.exactUInt
  outV.scalarValue.flags = (outV.scalarValue.flags and not (SVF_EXACT_SMINT_VALID or SVF_EXACT_SMUINT_VALID)) or (s.flags and (SVF_EXACT_SMINT_VALID or SVF_EXACT_SMUINT_VALID))
  outV.scalarValue.imag = s.imag
  outV.scalarValue.imagExactInt = s.imagExactInt
  outV.scalarValue.imagExactUInt = s.imagExactUInt
  dim extraFlags as UInteger = s.flags and (SVF_IMAG_EXACT_SMINT_VALID or SVF_IMAG_EXACT_SMUINT_VALID or SVF_DEC_SCI_POW63_HIGH or SVF_RENDER_RATIONAL or SVF_IMAG_RENDER_RATIONAL or SVF_RENDER_INT_POWER)
  outV.scalarValue.flags = (outV.scalarValue.flags and not (SVF_IMAG_EXACT_SMINT_VALID or SVF_IMAG_EXACT_SMUINT_VALID or SVF_DEC_SCI_POW63_HIGH or SVF_RENDER_RATIONAL or SVF_IMAG_RENDER_RATIONAL or SVF_RENDER_INT_POWER)) or extraFlags
  ScalarRepairExactMetadata(outV.scalarValue)
end sub

private sub ValueInitArrayLike(byref v as EvalValue, byval lb as Integer, byval ub as Integer)
  ValueSetScalar(v, 0)
  v.kind = VK_ARRAY
  if ub >= lb then
    redim v.arr(lb to ub)
  end if
end sub

private sub ValueSetArrayElemFromScalar(byref arrV as EvalValue, byval idx as Integer, byref scalarV as EvalValue)
  arrV.arr(idx) = ScalarValueFromEvalScalar(scalarV)
end sub

private sub ValueGetArrayElemAsScalar(byref arrV as EvalValue, byval idx as Integer, byref outV as EvalValue)
  EvalScalarFromScalarValue(arrV.arr(idx), outV)
end sub

private function ValueArrayLen(byref v as EvalValue) as Integer
  if v.kind <> VK_ARRAY then return 0
  if ubound(v.arr) < lbound(v.arr) then return 0
  return ubound(v.arr) - lbound(v.arr) + 1
end function

private sub ValueSetSmInt(byref v as EvalValue, byval n as SmInt)
  if n = SM_INT_MIN then
    ValueSetScalar(v, SM_FLOAT_SMINT_MIN)
  else
    ValueSetScalar(v, SmCFloat(n))
  end if
  v.scalarValue.scalarStorageKind = SSK_SMINT
  ScalarSyncExactSmIntWithSmUIntMirror(v.scalarValue, n)
  ScalarRepairExactMetadata(v.scalarValue)
end sub

private sub ValueSetSmUInt(byref v as EvalValue, byval n as SmUInt)
  ValueSetScalar(v, SmCFloat(n))
  v.scalarValue.scalarStorageKind = SSK_SMUINT
  ScalarSyncExactSmUIntWithIntMirror(v.scalarValue, n)
  ScalarRepairExactMetadata(v.scalarValue)
end sub

private sub ValueSetSmUIntPreferSmInt(byref v as EvalValue, byval n as SmUInt)
  if n <= SM_INT_MAX_U then
    ValueSetSmInt(v, SmCInt(n))
  else
    ValueSetSmUInt(v, n)
  end if
end sub

function TryGetExactSmIntFromFloat(byval n as SmFloat, byref outV as SmInt) as Boolean
  if IsNonFiniteValue(n) then return FALSE
  if n < -SM_MAX_EXACT_INT_FROM_FLOAT orelse n > SM_MAX_EXACT_INT_FROM_FLOAT then return FALSE
  if n < SM_FLOAT_SMINT_MIN orelse n >= SM_FLOAT_SMINT_BOUND then return FALSE
  dim t as SmInt = SmCInt(n)
  if n <> SmCFloat(t) then return FALSE
  outV = t
  return TRUE
end function

'' Bound H: promote a computed float to exact int only when |v| < SM_MAX_EXACT_INT_FROM_FLOAT_OP.
private function TryGetExactSmIntFromFloatForPromote(byval n as SmFloat, byref outV as SmInt) as Boolean
  if IsNonFiniteValue(n) then return FALSE
  if abs(n) >= SM_MAX_EXACT_INT_FROM_FLOAT_OP then return FALSE
  if n < SM_FLOAT_SMINT_MIN orelse n >= SM_FLOAT_SMINT_BOUND then return FALSE
  dim t as SmInt = SmCInt(n)
  if n <> SmCFloat(t) then return FALSE
  outV = t
  return TRUE
end function

'' Same as C++ makeScalarMaybeExact: Bound H float->exact promote (single helper).
private sub ValueSetScalarMaybeExact(byref v as EvalValue, byval n as SmFloat)
  dim asInt as SmInt
  if TryGetExactSmIntFromFloatForPromote(n, asInt) then
    ValueSetSmInt(v, asInt)
  else
    ValueSetScalar(v, n)
  end if
end sub

'' True when imag exact metadata matches the stored float imag (guards stale imagExactInt).
private function ScalarImagExactMetadataMatchesFloat(byref sv as ScalarValue) as Boolean
  dim t as SmInt
  if TryGetExactSmIntFromFloat(sv.imag, t) = FALSE then return FALSE
  if ScalarImagExactSmIntMetadataValid(sv) andalso t = sv.imagExactInt then return TRUE
  if ScalarImagExactSmUIntMetadataValid(sv) andalso SmCUInt(t) = sv.imagExactUInt then return TRUE
  return FALSE
end function

private sub ValueSetScalarComplexFromFloats(byref v as EvalValue, byval re as SmFloat, byval im as SmFloat)
  if IsNaNValue(re) andalso IsNaNValue(im) then
    ValueSetScalar(v, MakeNaN())
    exit sub
  end if
  v.kind = VK_SCALAR
  v.scalarValue.scalarStorageKind = SSK_SMFLOATINGPOINT
  v.scalarValue.flags and= not CUInt(SVF_RENDER_RATIONAL or SVF_IMAG_RENDER_RATIONAL or SVF_RENDER_INT_POWER)
  v.scalarValue.scalar = re
  ScalarSetExactSmIntValid(v.scalarValue, FALSE)
  v.scalarValue.exactInt = 0
  ScalarSetExactSmUIntValid(v.scalarValue, FALSE)
  v.scalarValue.exactUInt = 0
  v.scalarValue.imag = im
  ScalarSetImagExactSmIntValid(v.scalarValue, FALSE)
  ScalarSetImagExactSmUIntValid(v.scalarValue, FALSE)
  v.scalarValue.imagExactInt = 0
  v.scalarValue.imagExactUInt = 0
  v.expandArgs = FALSE
  v.renderBase = 0
  v.renderUnsigned = FALSE
  erase v.arr
  dim tri as SmInt, tii as SmInt
  if TryGetExactSmIntFromFloatForPromote(re, tri) then
    v.scalarValue.scalarStorageKind = SSK_SMINT
    ScalarSyncExactSmIntWithSmUIntMirror(v.scalarValue, tri)
  end if
  if TryGetExactSmIntFromFloatForPromote(im, tii) then
    ScalarSyncImagExactSmIntWithSmUIntMirror(v.scalarValue, tii)
  end if
  ScalarNormalizeIfPureReal(v.scalarValue)
end sub

private sub ValueSetImagUnit(byref v as EvalValue)
  ValueSetScalarComplexFromFloats(v, 0.0, 1.0)
  v.scalarValue.scalarStorageKind = SSK_SMINT
  ScalarSetExactSmIntValid(v.scalarValue, TRUE)
  v.scalarValue.exactInt = 0
  ScalarSetExactSmUIntValid(v.scalarValue, TRUE)
  v.scalarValue.exactUInt = 0
  ScalarSetImagExactSmIntValid(v.scalarValue, TRUE)
  v.scalarValue.imagExactInt = 1
  ScalarSetImagExactSmUIntValid(v.scalarValue, TRUE)
  v.scalarValue.imagExactUInt = 1
  v.scalarValue.scalar = 0.0
  v.scalarValue.imag = 1.0
end sub

private function TryGetExactSmInt(byref v as EvalValue, byref outV as SmInt) as Boolean
  if v.kind <> VK_SCALAR then return FALSE
  if v.exactIntValid then
    outV = v.exactInt
    return TRUE
  end if
  if v.exactUIntValid then
    outV = SmCInt(v.exactUInt)
    return TRUE
  end if
  return TryGetExactSmIntFromFloat(v.scalar, outV)
end function

private function TryGetExactSmIntScalar(byref s as ScalarValue, byref outV as SmInt) as Boolean
  ScalarRepairExactMetadata(s)
  if ScalarExactSmIntValid(s) then
    outV = s.exactInt
    return TRUE
  end if
  if s.scalarStorageKind = SSK_SMINT then
    outV = s.exactInt
    return TRUE
  end if
  if ScalarExactSmUIntValid(s) then
    outV = SmCInt(s.exactUInt)
    return TRUE
  end if
  if s.scalarStorageKind = SSK_SMUINT andalso s.exactUInt <= SM_INT_MAX_U then
    outV = SmCInt(s.exactUInt)
    return TRUE
  end if
  return TryGetExactSmIntFromFloat(s.scalar, outV)
end function

private function TryGetExactNonNegativeSmUIntScalar(byref s as ScalarValue, byref outV as SmUInt) as Boolean
  if ScalarIsTime(s) then return FALSE
  if ScalarHasNonzeroImaginaryPart(s) then return FALSE
  ScalarRepairExactMetadata(s)
  if ScalarExactSmUIntValid(s) orelse s.scalarStorageKind = SSK_SMUINT then
    outV = s.exactUInt
    return TRUE
  end if
  if ScalarExactSmIntValid(s) andalso s.exactInt >= 0 then
    outV = SmCUInt(s.exactInt)
    return TRUE
  end if
  if s.scalarStorageKind = SSK_SMINT andalso s.exactInt >= 0 then
    outV = SmCUInt(s.exactInt)
    return TRUE
  end if
  return FALSE
end function

private function UIntMagnitudeOfSmInt(byval n as SmInt) as SmUInt
  if n < 0 then return (not SmCUInt(n)) + SmCUInt(1)
  return SmCUInt(n)
end function

'' Exact integer as sign + magnitude; SmUInt above SM_INT_MAX is never read as negative.
private function TryGetExactSignMagnitudeScalar(byref s as ScalarValue, byref isNeg as Boolean, byref mag as SmUInt) as Boolean
  dim n as SmInt
  if TryGetExactNonNegativeSmUIntScalar(s, mag) then
    isNeg = FALSE
    return TRUE
  end if
  if TryGetExactSmIntScalar(s, n) = FALSE then return FALSE
  isNeg = (n < 0)
  mag = UIntMagnitudeOfSmInt(n)
  return TRUE
end function

'' mag must be <= 2^63 when isNeg.
private sub ValueSetFromSignMagnitude(byref v as EvalValue, byval isNeg as Boolean, byval mag as SmUInt)
  if isNeg andalso mag <> SmCUInt(0) then
    if mag = SM_INT_MIN_MAG then
      ValueSetSmInt(v, SM_INT_MIN)
    else
      ValueSetSmInt(v, -SmCInt(mag))
    end if
  else
    ValueSetSmUIntPreferSmInt(v, mag)
  end if
end sub

'' Exact signed SmInt, including from SmUInt metadata only when value fits SM_INT_MAX (no wrap).
private function TryGetExactSignedIntNoSmUIntWrapScalar(byref s as ScalarValue, byref outV as SmInt) as Boolean
  if ScalarExactSmIntValid(s) then
    outV = s.exactInt
    return TRUE
  end if
  if ScalarExactSmUIntValid(s) andalso s.exactUInt <= SM_INT_MAX_U then
    outV = SmCInt(s.exactUInt)
    return TRUE
  end if
  return TryGetExactSmIntFromFloat(s.scalar, outV)
end function

'' Metadata-only signed SmInt (no float restore); for sqr/hypot exact integer paths.
private function TryGetExactSignedIntNoSmUIntWrapScalarStrict(byref s as ScalarValue, byref outV as SmInt) as Boolean
  ScalarRepairExactMetadata(s)
  if ScalarExactSmIntValid(s) then
    outV = s.exactInt
    return TRUE
  end if
  if ScalarExactSmUIntValid(s) andalso s.exactUInt <= SM_INT_MAX_U then
    outV = SmCInt(s.exactUInt)
    return TRUE
  end if
  if s.scalarStorageKind = SSK_SMINT then
    outV = s.exactInt
    return TRUE
  end if
  if s.scalarStorageKind = SSK_SMUINT andalso s.exactUInt <= SM_INT_MAX_U then
    outV = SmCInt(s.exactUInt)
    return TRUE
  end if
  return FALSE
end function

private function UniqueHashKeyFromFloat(byval v as SmFloat) as SmUInt
  if v = 0 then return 0 ' Canonicalize +0/-0.
  dim bits as FloatBits
  bits.d = v
  return bits.u
end function

'' Exact-int identity for unique hashing (distinct ints that share a float shadow stay distinct).
private function UniqueHashKeyFromSignMagnitude(byval isNeg as Boolean, byval mag as SmUInt) as SmUInt
  if mag = SmCUInt(0) then return 0
  if isNeg then return mag xor (&h9e3779b9u)
  return mag
end function

private function UniqueHashKeyMix(byval h1 as SmUInt, byval h2 as SmUInt) as SmUInt
  return h1 xor (h2 + &h9e3779b9u + (h1 shl 6) + (h1 shr 2))
end function

'' Combine real/imag float keys the same way as C++ CartesianKeyHash (unique complex path).
private function UniqueHashKeyFromCartesian(byval re as SmFloat, byval im as SmFloat) as SmUInt
  return UniqueHashKeyMix(UniqueHashKeyFromFloat(re), UniqueHashKeyFromFloat(im))
end function

'' Hash a real scalar: exact sign+magnitude when |shadow| >= 2^mantissa and metadata exists.
private function UniqueHashKeyFromRealScalar(byref sv as ScalarValue) as SmUInt
  dim isNeg as Boolean
  dim mag as SmUInt
  if abs(sv.scalar) >= SM_MAX_EXACT_INT_FROM_FLOAT andalso TryGetExactSignMagnitudeScalar(sv, isNeg, mag) then
    return UniqueHashKeyFromSignMagnitude(isNeg, mag)
  end if
  return UniqueHashKeyFromFloat(sv.scalar)
end function

private function UniqueHashKeyFromImagScalar(byref sv as ScalarValue) as SmUInt
  dim part as ScalarValue
  ScalarProxyImagPartForCompare(sv, part)
  return UniqueHashKeyFromRealScalar(part)
end function

private function UniqueHashKeyFromScalarValue(byref sv as ScalarValue, byval useComplex as Boolean) as SmUInt
  if useComplex then
    return UniqueHashKeyMix(UniqueHashKeyFromRealScalar(sv), UniqueHashKeyFromImagScalar(sv))
  end if
  if ScalarIsTime(sv) then
    return UniqueHashKeyFromFloat(SmCFloat(TimeTotalMsFromScalarValue(sv)))
  end if
  return UniqueHashKeyFromRealScalar(sv)
end function

'' Time-domain identity: a time hashes as its exact millisecond sign-magnitude.
'' A number keeps the real key mixed with a domain tag, so it does not share a
'' bucket with a time. unique keeps a time and a number as separate elements.
private function UniqueHashKeyForTimeDomain(byref sv as ScalarValue) as SmUInt
  dim ms as SmInt
  if ScalarIsTime(sv) then
    ms = TimeTotalMsFromScalarValue(sv)
    if ms < 0 then return UniqueHashKeyFromSignMagnitude(TRUE, UIntMagnitudeOfSmInt(ms))
    if ms = 0 then return 0
    return UniqueHashKeyFromSignMagnitude(FALSE, SmCUInt(ms))
  end if
  return UniqueHashKeyMix(UniqueHashKeyFromRealScalar(sv), &h6a09e667u)
end function

private function NextPow2AtLeast(byval n as Integer) as Integer
  dim cap as Integer = 1
  while cap < n
    if cap > &h3FFFFFFF then return n  '' SM_FIXED_WIDTH: array capacity (Integer), not SmInt
    cap = cap shl 1
  wend
  return cap
end function

private sub SwapFloat(byref a as SmFloat, byref b as SmFloat)
  dim t as SmFloat = a
  a = b
  b = t
end sub

private function TryAddSmInt(byval a as SmInt, byval b as SmInt, byref outV as SmInt) as Boolean
  '' Post-hoc wrap test: SM_INT_MAX/MIN +/- b pre-checks miscompile under -gen gcc -O2.
  outV = a + b
  if b > 0 andalso outV < a then return FALSE
  if b < 0 andalso outV > a then return FALSE
  return TRUE
end function

private function TrySubSmInt(byval a as SmInt, byval b as SmInt, byref outV as SmInt) as Boolean
  '' Post-hoc wrap test (same gcc constraint as TryAddSmInt).
  outV = a - b
  if b > 0 andalso outV > a then return FALSE
  if b < 0 andalso outV < a then return FALSE
  return TRUE
end function

private function TryMulSmInt(byval a as SmInt, byval b as SmInt, byref outV as SmInt) as Boolean
  if a = 0 orelse b = 0 then outV = 0: return TRUE
  if a = -1 then
    if b = SM_INT_MIN then return FALSE
    outV = -b
    return TRUE
  end if
  if b = -1 then
    if a = SM_INT_MIN then return FALSE
    outV = -a
    return TRUE
  end if
  '' Magnitude pre-check + product: avoids signed SM_INT_MIN \ b and post-hoc wrap (INT_MIN*2 -> 0).
  dim ua as SmUInt = UIntMagnitudeOfSmInt(a)
  dim ub as SmUInt = UIntMagnitudeOfSmInt(b)
  if ub <> SmCUInt(0) andalso ua > (SM_INT_MAX_U \ ub) then return FALSE
  dim prodU as SmUInt = ua * ub
  if (a < 0) xor (b < 0) then
    outV = -SmCInt(prodU)
  else
    outV = SmCInt(prodU)
  end if
  return TRUE
end function

private function ScalarHasExactIntegerPayload(byref sv as ScalarValue) as Boolean
  if ScalarIsTime(sv) then return FALSE
  return ScalarExactSmIntValid(sv) orelse ScalarExactSmUIntValid(sv) orelse _
    sv.scalarStorageKind = SSK_SMINT orelse sv.scalarStorageKind = SSK_SMUINT
end function

private function TryMulExactSmIntSquare(byval i as SmInt, byref outV as SmInt) as Boolean
  dim u as SmUInt
  if i >= 0 then
    u = SmCUInt(i)
  elseif i = SM_INT_MIN then
    return FALSE
  else
    u = SmCUInt(-i)
  end if
  dim sqU as SmUInt
  if TryMulSmUIntChecked(u, u, sqU) = FALSE orelse sqU > SM_INT_MAX_U then return FALSE
  outV = SmCInt(sqU)
  return TRUE
end function

'' Verify (rootR + rootI*i)^2 = expR + expI*i using checked SmInt arithmetic.
private function TryVerifyComplexCartesianSquareExact(byval rootR as SmInt, byval rootI as SmInt, byval expR as SmInt, byval expI as SmInt) as Boolean
  dim rr as SmInt
  dim ii as SmInt
  dim ri as SmInt
  dim outRe as SmInt
  dim outIm as SmInt
  if TryMulExactSmIntSquare(rootR, rr) = FALSE then return FALSE
  if TryMulExactSmIntSquare(rootI, ii) = FALSE then return FALSE
  if TrySubSmInt(rr, ii, outRe) = FALSE then return FALSE
  if TryMulSmInt(rootR, rootI, ri) = FALSE then return FALSE
  if TryAddSmInt(ri, ri, outIm) = FALSE then return FALSE
  if outRe <> expR orelse outIm <> expI then return FALSE
  return TRUE
end function

'' Exact nonnegative radicand: library sqrt, then stamp PreferSmInt only when round(r)^2 reconstructs.
private sub FinishExactUIntSqrtOf(byval radicandU as SmUInt, byref outV as EvalValue)
  dim r as SmFloat = sqr(SmCFloat(radicandU))
  dim n as SmUInt
  dim sq as SmUInt
  if TryRoundFloatToSmUInt(r, n) andalso TryMulSmUIntChecked(n, n, sq) andalso sq = radicandU then
    ValueSetSmUIntPreferSmInt(outV, n)
  else
    ValueSetScalar(outV, r)
  end if
end sub

'' sqrt: library root; exact-int output only for exact-int input when round(r)^2 equals input (checked mul).
private sub ApplySqrtScalarValue(byref sv as ScalarValue, byref outV as EvalValue)
  ScalarRepairExactMetadata(sv)
  dim xIn as SmFloat
  dim ai as SmFloat
  ScalarLoadCartesian(sv, xIn, ai)
  dim r as SmFloat = sqr(xIn)
  if ScalarHasExactIntegerPayload(sv) = FALSE then
    ValueSetScalar(outV, r)
    exit sub
  end if
  if IsNonFiniteValue(r) then
    ValueSetScalar(outV, r)
    exit sub
  end if
  dim inpU as SmUInt
  if TryGetExactNonNegativeSmUIntScalar(sv, inpU) = FALSE then
    ValueSetScalar(outV, r)
    exit sub
  end if
  FinishExactUIntSqrtOf(inpU, outV)
end sub

private function TryApplySqrExactScalar(byref sv as ScalarValue, byref outV as EvalValue) as Boolean
  ScalarRepairExactMetadata(sv)
  if ScalarHasExactIntegerPayload(sv) = FALSE then return FALSE
  dim i as SmInt
  if TryGetExactSignedIntNoSmUIntWrapScalarStrict(sv, i) then
    dim sq as SmInt
    if TryMulExactSmIntSquare(i, sq) then ValueSetSmInt(outV, sq): return TRUE
  else
    dim u as SmUInt
    if TryGetExactNonNegativeSmUIntScalar(sv, u) then
      dim sqU as SmUInt
      if TryMulSmUIntChecked(u, u, sqU) then
        ValueSetSmUIntPreferSmInt(outV, sqU)
        return TRUE
      end if
    end if
  end if
  return FALSE
end function

private sub FinishHypotFromExactSumSqU(byval sumSqU as SmUInt, byref outV as EvalValue)
  FinishExactUIntSqrtOf(sumSqU, outV)
end sub

private function TryApplyHypotExactScalars(byref leftS as ScalarValue, byref rightS as ScalarValue, byref outV as EvalValue) as Boolean
  ScalarRepairExactMetadata(leftS)
  ScalarRepairExactMetadata(rightS)
  if ScalarHasExactIntegerPayload(leftS) = FALSE orelse ScalarHasExactIntegerPayload(rightS) = FALSE then return FALSE
  dim la as SmInt, lb as SmInt
  if TryGetExactSignedIntNoSmUIntWrapScalarStrict(leftS, la) andalso TryGetExactSignedIntNoSmUIntWrapScalarStrict(rightS, lb) then
    '' Zero leg: |other| with metadata (avoids square overflow for large exact ints).
    if la = 0 then
      ValueSetSmUIntPreferSmInt(outV, UIntMagnitudeOfSmInt(lb))
      return TRUE
    end if
    if lb = 0 then
      ValueSetSmUIntPreferSmInt(outV, UIntMagnitudeOfSmInt(la))
      return TRUE
    end if
    dim aa as SmInt, bb as SmInt, sumSq as SmInt
    if TryMulExactSmIntSquare(la, aa) andalso TryMulExactSmIntSquare(lb, bb) andalso TryAddSmInt(aa, bb, sumSq) then
      if sumSq < 0 then return FALSE
      FinishHypotFromExactSumSqU(SmCUInt(sumSq), outV)
      return TRUE
    end if
    return FALSE
  end if
  dim ua as SmUInt, ub as SmUInt
  if TryGetExactNonNegativeSmUIntScalar(leftS, ua) andalso TryGetExactNonNegativeSmUIntScalar(rightS, ub) then
    if ua = SmCUInt(0) then
      ValueSetSmUIntPreferSmInt(outV, ub)
      return TRUE
    end if
    if ub = SmCUInt(0) then
      ValueSetSmUIntPreferSmInt(outV, ua)
      return TRUE
    end if
    dim aaU as SmUInt, bbU as SmUInt, sumSqU as SmUInt
    if TryMulSmUIntChecked(ua, ua, aaU) andalso TryMulSmUIntChecked(ub, ub, bbU) andalso TryAddSmUIntChecked(aaU, bbU, sumSqU) then
      FinishHypotFromExactSumSqU(sumSqU, outV)
      return TRUE
    end if
  end if
  return FALSE
end function

'' Exact-int pow/**: float guess, then checked integer power verifies root or integer exponent.
private function ScalarExactIntFitsPowExactPolicy(byref s as ScalarValue, byref outI as SmInt) as Boolean
  if ScalarIsTime(s) then return FALSE
  if TryGetExactSignedIntNoSmUIntWrapScalarStrict(s, outI) = FALSE then return FALSE
  if outI = SM_INT_MIN then return FALSE
  dim mag as SmUInt
  if outI >= 0 then
    mag = SmCUInt(outI)
  else
    mag = SmCUInt(-outI)
  end if
  return IsMagBelowExactFloatLimit(mag)
end function

private function TryPowSmInt(byval baseV as SmInt, byval expV as SmInt, byref outV as SmInt) as Boolean
  if expV < 0 then return FALSE
  dim r as SmInt = 1
  dim b as SmInt = baseV
  dim e as SmInt = expV
  while e > 0
    if (e and 1) <> 0 then
      if TryMulSmInt(r, b, r) = FALSE then return FALSE
    end if
    e = e shr 1
    if e > 0 then
      if TryMulSmInt(b, b, b) = FALSE then return FALSE
    end if
  wend
  outV = r
  return TRUE
end function

function TryPowSmUInt(byval baseV as SmUInt, byval expV as SmUInt, byref outV as SmUInt) as Boolean
  dim r as SmUInt = 1
  dim b as SmUInt = baseV
  dim e as SmUInt = expV
  while e > SmCUInt(0)
    if (e and SmCUInt(1)) <> SmCUInt(0) then
      if TryMulSmUIntChecked(r, b, r) = FALSE then return FALSE
    end if
    e = e shr 1
    if e > SmCUInt(0) then
      if TryMulSmUIntChecked(b, b, b) = FALSE then return FALSE
    end if
  wend
  outV = r
  return TRUE
end function

private function TryPowVerifyRootExact(byval valueInt as SmInt, byval rootCand as SmInt, byval rootDeg as SmInt) as Boolean
  if rootDeg < 2 then return FALSE
  if valueInt < 0 andalso (rootDeg and 1) = 0 then return FALSE
  if rootCand >= 0 andalso valueInt >= 0 then
    dim reconU as SmUInt
    if TryPowSmUInt(SmCUInt(rootCand), SmCUInt(rootDeg), reconU) = FALSE then return FALSE
    return reconU = SmCUInt(valueInt)
  end if
  dim reconI as SmInt
  if TryPowSmInt(rootCand, rootDeg, reconI) = FALSE then return FALSE
  return reconI = valueInt
end function

'' Float guess -> round -> checked SmUInt reconstruct of base; stamp PreferSmInt on match.
private function TryRestoreExactUnsignedNthRoot(byval baseU as SmUInt, byval rootGuess as SmFloat, byval nRoot as SmInt, byref outV as EvalValue) as Boolean
  dim n as SmUInt
  dim sq as SmUInt
  if TryRoundFloatToSmUInt(rootGuess, n) = FALSE then return FALSE
  if TryPowSmUInt(n, SmCUInt(nRoot), sq) = FALSE orelse sq <> baseU then return FALSE
  ValueSetSmUIntPreferSmInt(outV, n)
  return TRUE
end function

private function TryRestoreExactUnsignedIntPow(byval baseU as SmUInt, byval resultGuess as SmFloat, byval nExp as SmInt, byref outV as EvalValue) as Boolean
  dim powResultU as SmUInt
  dim recon as SmUInt
  if TryRoundFloatToSmUInt(resultGuess, powResultU) = FALSE then return FALSE
  if TryPowSmUInt(baseU, SmCUInt(nExp), recon) = FALSE orelse recon <> powResultU then return FALSE
  ValueSetSmUIntPreferSmInt(outV, powResultU)
  return TRUE
end function

private function FractionalPowerIsOddUnitRoot(byval p as SmFloat, byref outN as SmInt) as Boolean
  if p <= 0.0 orelse p >= 1.0 then return FALSE
  dim inv as SmFloat = 1.0 / p
  '' Any odd n whose reciprocal is still the closest SmFloat. 2^mantissa is the last exact integer SmFloat.
  if inv < 2.0 orelse inv > SM_MAX_EXACT_INT_FROM_FLOAT then return FALSE
  if TryRoundFloatToSmInt(inv, outN) = FALSE orelse outN < 2 then return FALSE
  '' Only the double nearest 1/n qualifies; 0.33333334 is not a cube root.
  if abs(p * SmCFloat(outN) - 1.0) > SM_TOL_LOST0 then return FALSE
  return (outN and 1) <> 0
end function

'' Fractional exponent 1/n (odd n) or 1/2 (principal sqrt / half-power).
private function FractionalPowerResolveRootDegree(byval p as SmFloat, byref outN as SmInt) as Boolean
  if FractionalPowerIsOddUnitRoot(p, outN) then return TRUE
  if p = 0.5 then
    outN = 2
    return TRUE
  end if
  return FALSE
end function

private function TryGetSmallIntegerExponent(byval p as SmFloat, byref outN as SmInt) as Boolean
  if (p >= 0.0 andalso p <= SM_MAX_SHIFT) = FALSE then return FALSE
  if p <> Int(p) then return FALSE
  outN = SmCInt(p)
  return TRUE
end function

'' Float pow(negative, non-integer) is NaN on some runtimes; odd unit roots use |base|^power with sign.
private function TryPowFloatGuess(byval valueInt as SmInt, byval baseScalar as SmFloat, byval p as SmFloat, byref outR as SmFloat) as Boolean
  if valueInt >= 0 orelse p <= 0.0 orelse p >= 1.0 then
    outR = baseScalar ^ p
    return IsNonFiniteValue(outR) = FALSE
  end if
  dim nRoot as SmInt
  if FractionalPowerIsOddUnitRoot(p, nRoot) = FALSE then
    outR = baseScalar ^ p
    return IsNonFiniteValue(outR) = FALSE
  end if
  dim magD as SmFloat
  if valueInt = SM_INT_MIN then
    magD = SmCFloat(SM_INT_MIN_MAG)
  else
    magD = SmCFloat(-valueInt)
  end if
  dim rootMag as SmFloat = magD ^ p
  if IsNonFiniteValue(rootMag) then return FALSE
  outR = -rootMag
  return TRUE
end function

private function TryPowVerifyIntExponentExact(byval valueInt as SmInt, byval powResult as SmInt, byval expDeg as SmInt) as Boolean
  if expDeg < 0 orelse expDeg > SM_MAX_SHIFT then return FALSE
  dim recon as SmInt
  if TryPowSmInt(valueInt, expDeg, recon) = FALSE then return FALSE
  return recon = powResult
end function

'' Negative real base, fractional power 1/n (odd n): use real IEEE pow, never principal complex.
private function TryApplyRealScalarPowNegFractional(byref leftS as ScalarValue, byval p as SmFloat, byref outV as EvalValue) as Boolean
  dim nRoot as SmInt
  if FractionalPowerIsOddUnitRoot(p, nRoot) = FALSE then return FALSE
  dim ar as SmFloat, ai as SmFloat
  ScalarLoadCartesian(leftS, ar, ai)
  if ai <> 0.0 orelse ar >= 0.0 then return FALSE
  dim valueInt as SmInt
  if TryGetExactSignedIntNoSmUIntWrapScalarStrict(leftS, valueInt) then
    if valueInt <> SM_INT_MIN then
      dim realR as SmFloat
      if TryPowFloatGuess(valueInt, leftS.scalar, p, realR) then
        ValueSetScalar(outV, realR)
        return TRUE
      end if
    end if
  end if
  dim rootMag as SmFloat = (-ar) ^ p
  if IsNonFiniteValue(rootMag) then return FALSE
  ValueSetScalar(outV, -rootMag)
  return TRUE
end function

private function TryApplyPowExactScalarsByKind(byval kind as ScalarExactKind, byval valueSigned as SmInt, byval valueUnsigned as SmUInt, byref leftS as ScalarValue, byref rightS as ScalarValue, byref outV as EvalValue) as Boolean
  if kind = SEK_SIGNED then
    if valueSigned = 1 then ValueSetSmInt(outV, 1): return TRUE
  elseif valueUnsigned = SmCUInt(1) then
    ValueSetSmInt(outV, 1)
    return TRUE
  end if
  dim p as SmFloat = rightS.scalar
  if IsNonFiniteValue(p) then return FALSE
  if p = 0.0 then ValueSetSmInt(outV, 1): return TRUE
  dim r as SmFloat
  if kind = SEK_SIGNED then
    if TryPowFloatGuess(valueSigned, leftS.scalar, p, r) = FALSE then return FALSE
  else
    r = leftS.scalar ^ p
    if IsNonFiniteValue(r) then return FALSE
  end if
  if p > 0.0 andalso p < 1.0 then
    dim nRoot as SmInt
    if FractionalPowerResolveRootDegree(p, nRoot) then
      if kind = SEK_SIGNED then
        dim rootCand as SmInt
        if TryRoundFloatToSmInt(r, rootCand) = FALSE then return FALSE
        if TryPowVerifyRootExact(valueSigned, rootCand, nRoot) then
          ValueSetSmInt(outV, rootCand)
          return TRUE
        end if
      else
        if TryRestoreExactUnsignedNthRoot(valueUnsigned, r, nRoot, outV) then return TRUE
      end if
    end if
    return FALSE
  end if
  if p >= 1.0 then
    dim nExp as SmInt
    if TryGetSmallIntegerExponent(p, nExp) then
      if kind = SEK_SIGNED then
        dim powResult as SmInt
        if TryRoundFloatToSmInt(r, powResult) andalso TryPowVerifyIntExponentExact(valueSigned, powResult, nExp) then
          ValueSetSmInt(outV, powResult)
          return TRUE
        end if
      else
        if TryRestoreExactUnsignedIntPow(valueUnsigned, r, nExp, outV) then return TRUE
      end if
    end if
  end if
  return FALSE
end function

private function TryRecoverLargeSignedOddRoot(byval valueInt as SmInt, byval p as SmFloat, byref outV as EvalValue, byref decided as Boolean) as Boolean
  decided = FALSE
  if IsNonFiniteValue(p) orelse p <= 0.0 orelse p >= 1.0 then return FALSE
  dim nRoot as SmInt
  if FractionalPowerIsOddUnitRoot(p, nRoot) = FALSE then return FALSE
  dim isMin as Boolean = (valueInt = SM_INT_MIN)
  dim mag as SmUInt
  if isMin then
    mag = SM_INT_MIN_MAG
  elseif valueInt < 0 then
    mag = SmCUInt(-valueInt)
  else
    mag = SmCUInt(valueInt)
  end if
  if isMin = FALSE andalso IsMagBelowExactFloatLimit(mag) then return FALSE
  decided = TRUE
  dim magD as SmFloat = iif(isMin, SmCFloat(SM_INT_MIN_MAG), SmCFloat(mag))
  dim rootMag as SmFloat = magD ^ p
  if IsNonFiniteValue(rootMag) orelse rootMag < 0.0 then return FALSE
  dim rU as SmUInt
  if TryRoundFloatToSmUInt(rootMag, rU) = FALSE then return FALSE
  dim recon as SmUInt
  if TryPowSmUInt(rU, SmCUInt(nRoot), recon) = FALSE then return FALSE
  if recon <> mag then return FALSE
  if valueInt < 0 then
    if rU <= SM_INT_MAX_U then
      ValueSetSmInt(outV, -SmCInt(rU))
    else
      ValueSetScalar(outV, -SmCFloat(rU))
    end if
  else
    ValueSetSmUIntPreferSmInt(outV, rU)
  end if
  return TRUE
end function

private function TryApplyPowExactScalars(byref leftS as ScalarValue, byref rightS as ScalarValue, byref outV as EvalValue) as Boolean
  if Parser_SupportComplexNumbers andalso (ScalarHasNonzeroImaginaryPart(leftS) orelse ScalarHasNonzeroImaginaryPart(rightS)) then
    return FALSE
  end if
  dim valueInt as SmInt
  if TryGetExactSignedIntNoSmUIntWrapScalarStrict(leftS, valueInt) then
    dim oddRootDecided as Boolean = FALSE
    if TryRecoverLargeSignedOddRoot(valueInt, rightS.scalar, outV, oddRootDecided) then return TRUE
    if oddRootDecided then return FALSE
  end if
  if ScalarExactIntFitsPowExactPolicy(leftS, valueInt) then
    return TryApplyPowExactScalarsByKind(SEK_SIGNED, valueInt, SmCUInt(0), leftS, rightS, outV)
  end if
  dim inpU as SmUInt
  if TryGetExactNonNegativeSmUIntScalar(leftS, inpU) then
    return TryApplyPowExactScalarsByKind(SEK_UNSIGNED, 0, inpU, leftS, rightS, outV)
  end if
  return FALSE
end function

'' Shared early paths for `**` and `pow`: exact-int verify, then real odd unit root (not principal complex).
private function TryApplyScalarPowSpecialPaths(byref leftS as ScalarValue, byref rightS as ScalarValue, byref outV as EvalValue) as Boolean
  if TryApplyPowExactScalars(leftS, rightS, outV) then return TRUE
  return TryApplyRealScalarPowNegFractional(leftS, rightS.scalar, outV)
end function

private function FormatPlainDecimalSmUInt(byval u as SmUInt) as String
  return SmUIntToString(u)
end function

private function FormatSignedMagnitudeBase(byval iv as SmInt, byval baseN as Integer, byval asUnsigned as Boolean) as String
  dim prefix as String
  select case baseN
    case 16: prefix = FB_STR_PREFIX_HEX
    case 10: prefix = ""
    case 8: prefix = FB_STR_PREFIX_OCT
    case else: prefix = FB_STR_PREFIX_BIN
  end select

  if asUnsigned then
    select case baseN
      case 16: return prefix & Hex(SmCUInt(iv))
      case 10: return FormatPlainDecimalSmUInt(SmCUInt(iv))
      case 8: return prefix & Oct(SmCUInt(iv))
      case else: return prefix & Bin(SmCUInt(iv))
    end select
  end if

  if iv = SM_INT_MIN then
    select case baseN
      case 16: return "-" & prefix & Hex(SM_INT_MIN_MAG)
      case 10: return "-" & FormatPlainDecimalSmUInt(SM_INT_MIN_MAG)
      case 8: return "-" & prefix & Oct(SM_INT_MIN_MAG)
      case else: return "-" & prefix & Bin(SM_INT_MIN_MAG)
    end select
  end if
  if iv < 0 then
    select case baseN
      case 16: return "-" & prefix & Hex(SmCUInt(-iv))
      case 10: return "-" & FormatPlainDecimalSmUInt(SmCUInt(-iv))
      case 8: return "-" & prefix & Oct(SmCUInt(-iv))
      case else: return "-" & prefix & Bin(SmCUInt(-iv))
    end select
  end if

  select case baseN
    case 16: return prefix & Hex(SmCUInt(iv))
    case 10: return FormatPlainDecimalSmUInt(SmCUInt(iv))
    case 8: return prefix & Oct(SmCUInt(iv))
    case else: return prefix & Bin(SmCUInt(iv))
  end select
end function

private function FormatHexScalar(byval n as SmFloat, byref outText as String, byval asUnsigned as Boolean = FALSE) as Boolean
  dim iv as SmInt
  if TryGetExactSmIntFromFloat(n, iv) = FALSE then return FALSE
  outText = FormatSignedMagnitudeBase(iv, 16, asUnsigned)
  return TRUE
end function

private function FormatHexSmUInt(byval u as SmUInt) as String
  return FB_STR_PREFIX_HEX & Hex(u)
end function

private function FormatBinScalar(byval n as SmFloat, byref outText as String, byval asUnsigned as Boolean = FALSE) as Boolean
  dim iv as SmInt
  if TryGetExactSmIntFromFloat(n, iv) = FALSE then return FALSE
  outText = FormatSignedMagnitudeBase(iv, 2, asUnsigned)
  return TRUE
end function

private function FormatBinSmUInt(byval u as SmUInt) as String
  return FB_STR_PREFIX_BIN & Bin(u)
end function

private function FormatOctScalar(byval n as SmFloat, byref outText as String, byval asUnsigned as Boolean = FALSE) as Boolean
  dim iv as SmInt
  if TryGetExactSmIntFromFloat(n, iv) = FALSE then return FALSE
  outText = FormatSignedMagnitudeBase(iv, 8, asUnsigned)
  return TRUE
end function

private function FormatOctSmUInt(byval u as SmUInt) as String
  return FB_STR_PREFIX_OCT & Oct(u)
end function

private function TryFormatScalarByRenderBase(byref sv as ScalarValue, byval renderBase as Integer, byval asUnsigned as Boolean, byref outText as String) as Boolean
  select case renderBase
    case 16
      if sv.exactUIntValid then
        outText = FormatHexSmUInt(sv.exactUInt)
        return TRUE
      end if
      if sv.exactIntValid then
        outText = FormatSignedMagnitudeBase(sv.exactInt, 16, asUnsigned)
        return TRUE
      end if
      return FormatHexScalar(sv.scalar, outText, asUnsigned)
    case 8
      if sv.exactUIntValid then
        outText = FormatOctSmUInt(sv.exactUInt)
        return TRUE
      end if
      if sv.exactIntValid then
        outText = FormatSignedMagnitudeBase(sv.exactInt, 8, asUnsigned)
        return TRUE
      end if
      return FormatOctScalar(sv.scalar, outText, asUnsigned)
    case 2
      if sv.exactUIntValid then
        outText = FormatBinSmUInt(sv.exactUInt)
        return TRUE
      end if
      if sv.exactIntValid then
        outText = FormatSignedMagnitudeBase(sv.exactInt, 2, asUnsigned)
        return TRUE
      end if
      return FormatBinScalar(sv.scalar, outText, asUnsigned)
    case FB_RENDER_BASE_PLAIN_DEC
      if sv.exactUIntValid then
        outText = FormatPlainDecimalSmUInt(sv.exactUInt)
        return TRUE
      end if
      if sv.exactIntValid then
        outText = FormatSignedMagnitudeBase(sv.exactInt, 10, asUnsigned)
        return TRUE
      end if
      dim ivDec as SmInt
      if TryGetExactSmIntFromFloat(sv.scalar, ivDec) = FALSE then return FALSE
      outText = FormatSignedMagnitudeBase(ivDec, 10, asUnsigned)
      return TRUE
    case else
      return FALSE
  end select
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

private function TryFormatScalarNonFiniteText(byval d as SmFloat, byref outText as String) as Boolean
  if IsNaNValue(d) then
    outText = "nan"
    return TRUE
  end if
  if IsInfValue(d) then
    if d < 0 then
      outText = "-inf"
    else
      outText = "inf"
    end if
    return TRUE
  end if
  return FALSE
end function

private function TextHasDecimalOrExponent(byref s as String) as Boolean
  dim i as Integer
  for i = 0 to len(s) - 1
    dim c as UByte = s[i]
    if c = 46 orelse c = 101 orelse c = 69 then return TRUE  '' "." "e" "E"
  next i
  return FALSE
end function

'' TRUE when digits10 significant digits already round-trip (1e23 prints as 1e+023, not 9.999999999999999e+022).
'' Never uses 17 digits (0.1+0.2 keeps printing 0.3). The band [10^digits10, 10^(digits10+1)) keeps the wider form,
'' so the general format's fixed/exponent choice does not change.
private function FloatRoundTripsAtShortDigits(byval d as SmFloat) as Boolean
  dim a as SmFloat = abs(d)
  if a >= SM_FLOAT_DISPLAY_BAND_LOW andalso a < SM_FLOAT_DISPLAY_BAND_HIGH then return FALSE
  dim buf as zstring * 64
  if sprintf(@buf, SM_FMT_SCIENTIFIC_SHORT, d) < 0 then return FALSE
  return (cast(SmFloat, strtod(@buf, NULL)) = d)
end function

'' Pads the exponent of a printf %g/%e text to at least 3 digits (e+23 -> e+023).
private function PadPrintfExponentDigits(byref s as String) as String
  dim ePos as Integer = instr(s, "e")
  if ePos = 0 then return s
  dim mant as String = left(s, ePos - 1)
  dim expPart as String = mid(s, ePos + 1)
  dim expSign as String = "+"
  if left(expPart, 1) = "-" then
    expSign = "-"
    expPart = mid(expPart, 2)
  elseif left(expPart, 1) = "+" then
    expPart = mid(expPart, 2)
  end if
  while len(expPart) < 3
    expPart = "0" & expPart
  wend
  return mant & "e" & expSign & expPart
end function

'' 16 significant digits, trailing mantissa zeros removed, exponent at least 3 digits.
private function FormatScientificFull(byval d as SmFloat) as String
  dim buf as zstring * 64
  dim fmtSci as String = SM_FMT_SCIENTIFIC_FULL
  if FloatRoundTripsAtShortDigits(d) then fmtSci = SM_FMT_SCIENTIFIC_SHORT
  if sprintf(@buf, fmtSci, d) < 0 then return "0"
  dim s as String = buf
  dim ePos as Integer = instr(s, "e")
  if ePos = 0 then ePos = instr(s, "E")
  if ePos = 0 then return s
  dim mant as String = left(s, ePos - 1)
  dim expPart as String = mid(s, ePos + 1)
  if instr(mant, ".") > 0 then
    while len(mant) > 0 andalso right(mant, 1) = "0"
      mant = left(mant, len(mant) - 1)
    wend
    if len(mant) > 0 andalso right(mant, 1) = "." then mant = left(mant, len(mant) - 1)
  end if
  dim expSign as String = "+"
  if left(expPart, 1) = "-" then
    expSign = "-"
    expPart = mid(expPart, 2)
  elseif left(expPart, 1) = "+" then
    expPart = mid(expPart, 2)
  end if
  while len(expPart) > 1 andalso left(expPart, 1) = "0"
    expPart = mid(expPart, 2)
  wend
  while len(expPart) < 3
    expPart = "0" & expPart
  wend
  return mant & "e" & expSign & expPart
end function

'' Non-exact float text. General form with no fraction: ".0" at or below 2^53, scientific above it.
private function FormatInexactFloatText(byval d as SmFloat) as String
  dim nf as String
  if TryFormatScalarNonFiniteText(d, nf) then return nf
  if d = 0.0 then return "0"
  dim s as String
  if FloatRoundTripsAtShortDigits(d) then
    dim gbuf as zstring * 64
    if sprintf(@gbuf, SM_FMT_GENERAL_SHORT, d) < 0 then return "0"
    s = PadPrintfExponentDigits(gbuf)
  else
    s = ltrim(str(d))
  end if
  if TextHasDecimalOrExponent(s) then return s
  if abs(d) > SM_MAX_EXACT_INT_FROM_FLOAT then return FormatScientificFull(d)
  return s & FB_STR_EXPLICIT_FLOAT_FRAC
end function

private function FormatIntPowerParts(byval baseV as SmInt, byval expV as SmUInt) as String
  if expV <= SmCUInt(1) then return ltrim(str(baseV))
  return ltrim(str(baseV)) & FB_STR_DOUBLE_ASTERISK & ltrim(str(expV))
end function

private function TryFormatIntPowerScalar(byref sv as ScalarValue, byref outText as String) as Boolean
  if (sv.flags and SVF_RENDER_INT_POWER) = 0 then return FALSE
  if sv.imagExactUInt <= SmCUInt(1) then return FALSE
  outText = FormatIntPowerParts(sv.imagExactInt, sv.imagExactUInt)
  return TRUE
end function

private function FormatScalarExactOrFloatText(byref sv as ScalarValue) as String
  dim powText as String
  if TryFormatIntPowerScalar(sv, powText) then return powText
  if sv.exactIntValid then return ltrim(str(sv.exactInt))
  if sv.exactUIntValid then return ltrim(SmUIntToString(sv.exactUInt))
  return FormatInexactFloatText(sv.scalar)
end function

private function FormatScalarRealPartPlain(byref sv as ScalarValue) as String
  dim nf as String
  if TryFormatScalarNonFiniteText(sv.scalar, nf) then return nf
  return FormatScalarExactOrFloatText(sv)
end function

private function FormatRationalParts(byval num as SmInt, byval den as SmUInt) as String
  if num = 0 then return "0"
  if den = 1 then return ltrim(str(num))
  return ltrim(str(num)) & "/" & ltrim(str(den))
end function

private function TryFormatRationalScalar(byref sv as ScalarValue, byref outText as String) as Boolean
  if ScalarHasRenderRational(sv) = FALSE then return FALSE
  dim num as SmInt = sv.exactInt
  dim den as SmUInt = sv.exactUInt
  if den = 0 then return FALSE
  if num = 0 then
    outText = "0"
    return TRUE
  end if
  if den = 1 then
    outText = ltrim(str(num))
    return TRUE
  end if
  outText = ltrim(str(num)) & "/" & ltrim(str(den))
  return TRUE
end function

private function TryFormatComplexRationalScalar(byref sv as ScalarValue, byref outText as String) as Boolean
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

private function FormatScalarValueForText( _
  byref sv as ScalarValue, _
  byval renderBase as Integer, _
  byval renderUnsigned as Boolean, _
  byval exitOnComplexFallback as Boolean, _
  byval treatAsTime as Boolean _
) as String
  if Parser_SupportComplexNumbers andalso ScalarHasNonzeroImaginaryPart(sv) then
    dim fmtCx as String
    if TryFormatComplexScalarForRender(sv, renderBase, renderUnsigned, fmtCx) then return fmtCx
    if exitOnComplexFallback then return FormatComplexScalarValue(sv)
  end if
  if exitOnComplexFallback = FALSE then
    if (renderBase = 0 orelse renderBase = 10) then
      dim ratEarly as String
      if TryFormatRationalScalar(sv, ratEarly) then return ratEarly
      dim powEarly as String
      if TryFormatIntPowerScalar(sv, powEarly) then return powEarly
    end if
  end if
  dim nfScalar as String
  if TryFormatScalarNonFiniteText(sv.scalar, nfScalar) then return nfScalar
  if treatAsTime then
    return FormatTimeCanonicalFromMs(TimeTotalMsFromScalarValue(sv))
  end if
  if exitOnComplexFallback then
    dim ratText as String
    if TryFormatRationalScalar(sv, ratText) then return ratText
    dim powText as String
    if TryFormatIntPowerScalar(sv, powText) then return powText
  end if
  dim fmtText as String
  if TryFormatScalarByRenderBase(sv, renderBase, renderUnsigned, fmtText) then return fmtText
  if Parser_SupportComplexNumbers andalso ScalarHasNonzeroImaginaryPart(sv) then
    return FormatComplexScalarValue(sv)
  end if
  return FormatScalarExactOrFloatText(sv)
end function

private function ValueToString(byref v as EvalValue) as String
  if v.kind = VK_SCALAR then
    return FormatScalarValueForText( _
      v.scalarValue, v.renderBase, v.renderUnsigned, TRUE, (v.scalarStorageKind = SSK_TIME))
  end if
  if v.kind = VK_INLINE_LAMBDA orelse v.kind = VK_FUNCTION_REF then
    return ""
  end if

  dim s as String = "("
  dim i as Integer
  for i = lbound(v.arr) to ubound(v.arr)
    if i > lbound(v.arr) then s &= ", "
    s &= FormatScalarValueForText( _
      v.arr(i), v.renderBase, v.renderUnsigned, FALSE, ScalarIsTime(v.arr(i)))
  next i
  s &= ")"
  return s
end function

'' FreeBASIC StrPtr("") is NULL; keep a durable NUL so stream walks never deref NULL.
private function NestStableEmptyZString() as ZString ptr
  static emptyZ as ZString * 1
  return @emptyZ
end function

private sub SkipSpaces()
  if gSession.pStream = 0 then
    gSession.pStream = NestStableEmptyZString()
    exit sub
  end if
  while (gSession.pStream[0] = CHAR_SPACE) orelse (gSession.pStream[0] = CHAR_TAB) orelse (gSession.pStream[0] = CHAR_LF) orelse (gSession.pStream[0] = CHAR_CR)
    gSession.pStream += 1
  wend
end sub

private function IsIdentChar(byval ch as UByte) as Boolean
  return ((ch >= CHAR_A andalso ch <= CHAR_Z) orelse (ch >= CHAR_LC_A andalso ch <= CHAR_LC_Z) orelse (ch >= CHAR_DIGIT_0 andalso ch <= CHAR_DIGIT_9) orelse (ch = CHAR_UNDERSCORE))
end function

private function IsIdentStartChar(byval ch as Integer) as Boolean
  return ((ch >= CHAR_A andalso ch <= CHAR_Z) orelse (ch >= CHAR_LC_A andalso ch <= CHAR_LC_Z) orelse (ch = CHAR_UNDERSCORE))
end function

private function IsNumericLiteralStartChar(byval ch as Integer) as Boolean
  return ((ch >= CHAR_DIGIT_0 andalso ch <= CHAR_DIGIT_9) orelse (ch = CHAR_DOT))
end function

private function ToLowerCaseChar(byval c as UByte) as UByte
  if c >= CHAR_A andalso c <= CHAR_Z then return c + 32
  return c
end function

private function ConsumeIdentTokenFromStream() as String
  if IsIdentStartChar(asc(gSession.pStream[0])) = FALSE then return ""
  dim pStart as ZString ptr = gSession.pStream
  dim firstB as UByte = gSession.pStream[0]
  gSession.pStream += 1
  while IsIdentChar(asc(gSession.pStream[0]))
    gSession.pStream += 1
  wend
  dim buf as String = ""
  dim pu as UByte ptr = cast(UByte ptr, pStart)
  dim qu as UByte ptr = cast(UByte ptr, gSession.pStream)
  while pu < qu
    buf &= String(1, CInt(pu[0]))
    pu += 1
  wend
  if len(buf) = 0 andalso (firstB = CHAR_LC_I orelse firstB = CHAR_I) then
    return FB_STR_I
  end if
  return buf
end function

private function TryConsumeCommaArgSeparator(byref hasComma as Boolean) as Boolean
  hasComma = FALSE
  if gSession.pStream[0] <> CHAR_COMMA then return TRUE
  hasComma = TRUE
  gSession.pStream += 1
  SkipSpaces()
  if gSession.pStream[0] = CHAR_RPAREN orelse gSession.pStream[0] = CHAR_COMMA then
    SetParseErrorById(PARSE_ERR_UNEXPECTED_COMMA)
    return FALSE
  end if
  return TRUE
end function

private function MatchKeywordOperator(byref kw as String) as Boolean
  dim kwLen as Integer = Len(kw)
  if kwLen <= 0 then return FALSE
  dim kwPtr as UByte Ptr = cast(UByte Ptr, strptr(kw))
  dim p as UByte Ptr = cast(UByte Ptr, gSession.pStream)
  dim i as Integer
  for i = 0 to kwLen - 1
    if p[i] = 0 then return FALSE
    dim c1 as UByte = ToLowerCaseChar(p[i])
    dim c2 as UByte = ToLowerCaseChar(kwPtr[i])
    if c1 <> c2 then return FALSE
  next i
  if IsIdentChar(p[kwLen]) then return FALSE
  gSession.pStream += kwLen
  return TRUE
end function

private function PeekMatchKeywordOperatorNoConsume(byref kw as String) as Boolean
  dim kwLen as Integer = Len(kw)
  if kwLen <= 0 then return FALSE
  dim kwPtr as UByte Ptr = cast(UByte Ptr, strptr(kw))
  dim p as UByte Ptr = cast(UByte Ptr, gSession.pStream)
  dim i as Integer
  for i = 0 to kwLen - 1
    if p[i] = 0 then return FALSE
    dim c1 as UByte = ToLowerCaseChar(p[i])
    dim c2 as UByte = ToLowerCaseChar(kwPtr[i])
    if c1 <> c2 then return FALSE
  next i
  return IsIdentChar(p[kwLen]) = FALSE
end function

private function StripLineComment(byref s as String) as String
  dim n as Integer = len(s)
  if n <= 0 then return s
  dim p as UByte ptr = cast(UByte ptr, StrPtr(s))
  dim i as Integer
  for i = 0 to n - 1
    dim ch as UByte = p[i]
    if ch = CHAR_HASH then
      return left(s, i)
    end if
    if ch = CHAR_DIVIDE andalso i + 1 < n andalso p[i + 1] = CHAR_DIVIDE then
      return left(s, i)
    end if
  next i
  return s
end function

private function IsBuiltinConstantName(byref n as String) as Boolean
  dim cid as Integer = TryFindBuiltinConstId(n)
  if cid < 0 then return FALSE
  if cid = CONST_I then return Parser_SupportComplexNumbers
  if cid = CONST_MILLISECOND orelse cid = CONST_SECOND orelse cid = CONST_MINUTE orelse cid = CONST_HOUR orelse cid = CONST_DAY then
    return Parser_SupportTimeValues
  end if
  return TRUE
end function

private function TryConsumeClosingParenOrSetError() as Boolean
  if gSession.pStream[0] = CHAR_RPAREN then
    gSession.pStream += 1
    return TRUE
  end if
  if gSession.pStream[0] = CHAR_RBRACKET then
    SetParseErrorById(PARSE_ERR_MISMATCHED_CLOSING_BRACKET)
  elseif gSession.pStream[0] = CHAR_RBRACE then
    SetParseErrorById(PARSE_ERR_MISMATCHED_CLOSING_BRACE)
  elseif IsIdentStartChar(asc(gSession.pStream[0])) orelse IsNumericLiteralStartChar(asc(gSession.pStream[0])) then
    '' e.g. ``(2+3x)``: ``x`` cannot close the group; treat as stray input (parity with C++ ``setMissingClosingParenLikeError``).
    SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
  else
    SetParseErrorById(PARSE_ERR_MISSING_CLOSING_PARENTHESIS)
  end if
  return FALSE
end function

private sub SetMismatchedBracketBraceOrUnexpectedToken(byval ch as Integer)
  if ch = CHAR_RBRACKET then
    SetParseErrorById(PARSE_ERR_MISMATCHED_CLOSING_BRACKET)
  elseif ch = CHAR_RBRACE then
    SetParseErrorById(PARSE_ERR_MISMATCHED_CLOSING_BRACE)
  else
    SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
  end if
end sub

private function TryValidateIdentifierIsNotReserved(byref ident as String, byref errText as String) as Boolean
  if IsReservedUserFunctionName(ident) then
    errText = FB_STR_RESERVED_FUNCTION_NAME_COLON & ident
    return FALSE
  end if
  if IsBuiltinConstantName(ident) then
    errText = FB_STR_RESERVED_CONSTANT_NAME_COLON & ident
    return FALSE
  end if
  return TRUE
end function

private function TryValidateParameterNames(fnParams() as String, byref errText as String) as Boolean
  if ubound(fnParams) < lbound(fnParams) then return TRUE
  for iParam as Integer = lbound(fnParams) to ubound(fnParams)
    if lcase(fnParams(iParam)) = FB_STR_ANS then
      errText = FB_STR_RESERVED_BUILTIN_VARIABLE_NAME_COLON & fnParams(iParam)
      return FALSE
    end if
    if IsBuiltinConstantName(fnParams(iParam)) then
      errText = FB_STR_RESERVED_CONSTANT_NAME_COLON & fnParams(iParam)
      return FALSE
    end if
    if IsReservedUserFunctionName(fnParams(iParam)) then
      errText = FB_STR_RESERVED_FUNCTION_PARAM_NAME_COLON & fnParams(iParam)
      return FALSE
    end if
    for jParam as Integer = iParam + 1 to ubound(fnParams)
      if fnParams(iParam) = fnParams(jParam) then
        errText = FB_STR_DUPLICATE_PARAMETER_NAME_COLON & fnParams(iParam)
        return FALSE
      end if
    next jParam
  next iParam
  return TRUE
end function

private function TryValidateUserFunctionDefinitionNames(byref fnName as String, fnParams() as String, byref errText as String) as Boolean
  if IsReservedBuiltinVariableNameForUserFunction(fnName) then
    errText = FB_STR_RESERVED_BUILTIN_VARIABLE_NAME_COLON & fnName
    return FALSE
  end if
  if TryValidateIdentifierIsNotReserved(fnName, errText) = FALSE then
    return FALSE
  end if
  return TryValidateParameterNames(fnParams(), errText)
end function

private function TryGetConstant(byref n as String, byref v as EvalValue) as Boolean
  dim cid as Integer = TryFindBuiltinConstId(n)
  if cid < 0 then return FALSE
  select case cast(BuiltinConstId, cid)
    case CONST_PI
      ValueSetScalar(v, FB_PI_VAL)
    case CONST_E
      ValueSetScalar(v, exp(1.0))
    case CONST_INF
      ValueSetScalar(v, 1.0 / 0.0)
    case CONST_NAN
      ValueSetScalar(v, MakeNaN())
    case CONST_MILLISECOND, CONST_SECOND, CONST_MINUTE, CONST_HOUR, CONST_DAY
      if Parser_SupportTimeValues = FALSE then return FALSE
      select case cid
      case CONST_MILLISECOND
        ValueSetTimeMs(v, 1)
      case CONST_SECOND
        ValueSetTimeMs(v, 1000)
      case CONST_MINUTE
        ValueSetTimeMs(v, 60000)
      case CONST_HOUR
        ValueSetTimeMs(v, 3600000)
      case CONST_DAY
        ValueSetTimeMs(v, 86400000)
      end select
    case CONST_I
      if Parser_SupportComplexNumbers = FALSE then return FALSE
      ValueSetImagUnit(v)
    case else
      return FALSE
  end select
  return TRUE
end function

'' Shared grow / find / shift for the variable table and the user-function table.
#macro GrowCountedStorage(arr, cap, need)
  if (need) > (cap) then
    dim newCap as Integer = (cap)
    if newCap <= 0 then newCap = 8
    while newCap < (need)
      if newCap > (&h3FFFFFFF \ 2) then
        newCap = (need)
        exit while
      end if
      newCap *= 2
    wend
    if (cap) <= 0 then
      redim arr(0 to newCap - 1)
    else
      redim preserve arr(0 to newCap - 1)
    end if
    (cap) = newCap
  end if
#endmacro

#macro FindNamedStorageIndex(arr, count, nameText)
  dim findIdx as Integer
  for findIdx = 0 to (count) - 1
    if arr(findIdx).name = (nameText) then return findIdx
  next findIdx
  return -1
#endmacro

#macro ShiftCountedStorageDown(arr, count, idx)
  dim shiftIdx as Integer
  for shiftIdx = (idx) to (count) - 2
    arr(shiftIdx) = arr(shiftIdx + 1)
  next shiftIdx
  (count) -= 1
#endmacro

private function EnsureVariableCapacity(byval need as Integer) as Boolean
  if need < 0 orelse need > &h3FFFFFFF then
    SetParseError(FB_STR_EXPRESSION_IS_TOO_LONG)
    return FALSE
  end if
  GrowCountedStorage(variables, variableCap, need)
  return variableCap >= need
end function

private sub ClearVariables()
  erase variables
  variableCount = 0
  variableCap = 0
end sub

private function FindVariableIndex(byref n as String) as Integer
  FindNamedStorageIndex(variables, variableCount, n)
end function

#ifdef __FB_FUNC_VARS_OVERRIDE_GLOBALS__
private function TryGetFunctionVariableOverride(byref n as String, byref v as EvalValue) as Boolean
  dim i as Integer
  for i = gSession.functionVariableCount - 1 to 0 step -1
    if gSession.functionVariableNames(i) = n then
      ValueSetSmInt(v, 0)
      return TRUE
    end if
  next i
  return FALSE
end function
#endif

private function GetVariable(byref n as String, byref v as EvalValue) as Boolean
#ifdef __FB_FUNC_VARS_OVERRIDE_GLOBALS__
  if TryGetFunctionVariableOverride(n, v) then return TRUE
#endif
  dim key as String = n
  if IsAnsNameText(n) then key = FB_STR_ANS
  dim i as Integer = FindVariableIndex(key)
  if i < 0 then return FALSE
  v = variables(i).value
  return TRUE
end function

private sub SetVariable(byref n as String, byref v as EvalValue)
  dim i as Integer = FindVariableIndex(n)
  if i >= 0 then
    variables(i).value = v
    exit sub
  end if
  if EnsureVariableCapacity(variableCount + 1) = FALSE then exit sub
  variables(variableCount).name = n
  variables(variableCount).value = v
  variableCount += 1
end sub

private sub RemoveVariableAtIndex(byval vIdx as Integer)
  if vIdx < 0 orelse vIdx >= variableCount then exit sub
  if variableCount = 1 then
    ClearVariables()
    exit sub
  end if
  ShiftCountedStorageDown(variables, variableCount, vIdx)
end sub

private sub RemoveVariableByName(byref n as String)
  dim idx as Integer = FindVariableIndex(n)
  if idx >= 0 then RemoveVariableAtIndex(idx)
end sub

private function EnsureUserFunctionCapacity(byval need as Integer) as Boolean
  if need < 0 orelse need > &h3FFFFFFF then
    SetParseError(FB_STR_EXPRESSION_IS_TOO_LONG)
    return FALSE
  end if
  GrowCountedStorage(userFunctions, userFunctionCap, need)
  return userFunctionCap >= need
end function

private sub ClearUserFunctions()
  erase userFunctions
  userFunctionCount = 0
  userFunctionCap = 0
end sub

private function FindFunctionIndex(byref n as String) as Integer
  FindNamedStorageIndex(userFunctions, userFunctionCount, n)
end function

private function FormatFunctionSignatureText(byref fnName as String, params() as String) as String
  dim sig as String = fnName & "("
  if ubound(params) >= lbound(params) then
    dim k as Integer
    for k = lbound(params) to ubound(params)
      if k > lbound(params) then sig &= FB_STR_COMMA
      sig &= params(k)
    next k
  end if
  sig &= ")"
  return sig
end function

private function FormatUserFunctionSignature(byval fnIdx as Integer) as String
  return FormatFunctionSignatureText(userFunctions(fnIdx).name, userFunctions(fnIdx).params())
end function

private sub RemoveUserFunctionAtIndex(byval fnIdx as Integer)
  if fnIdx < 0 orelse fnIdx >= userFunctionCount then exit sub
  if userFunctionCount = 1 then
    ClearUserFunctions()
    exit sub
  end if
  ShiftCountedStorageDown(userFunctions, userFunctionCount, fnIdx)
end sub

private sub RemoveUserFunctionByName(byref n as String)
  dim idx as Integer = FindFunctionIndex(n)
  if idx >= 0 then RemoveUserFunctionAtIndex(idx)
end sub

private sub SetAnsValue(byref v as EvalValue)
  SetVariable(FB_STR_ANS, v)
end sub

'' True if body text contains a call to the same identifier as fnName (case-insensitive), e.g. y(a)=g(a)+y(a)+4.
private function UdfBodyCallsDefinedFunction(byref bodyText as String, byref fnName as String) as Boolean
  dim lowFn as String = lcase(trim(fnName))
  if len(lowFn) = 0 then return FALSE

  dim bn as Integer = len(bodyText)
  if bn <= 0 then return FALSE
  dim bp as UByte ptr = cast(UByte ptr, StrPtr(bodyText))
  dim ip as Integer = 0
  while ip < bn
    dim ca as Integer = bp[ip]
    if IsIdentStartChar(ca) then
      dim i0 as Integer = ip
      while ip < bn andalso IsIdentChar(bp[ip])
        ip += 1
      wend
      if lcase(mid(bodyText, i0 + 1, ip - i0)) = lowFn then
        dim jp as Integer = ip
        while jp < bn andalso (bp[jp] = CHAR_SPACE orelse bp[jp] = CHAR_TAB)
          jp += 1
        wend
        if jp < bn andalso bp[jp] = CHAR_LPAREN then return TRUE
      end if
    else
      ip += 1
    end if
  wend
  return FALSE
end function

declare function TryValidateUserFunctionBodyExpression(byref body as String, fnParams() as String, byref errText as String) as Boolean

private function UdfBodyIsEmptyTupleLiteral(byref body as string) as Boolean
  dim t as string = trim(body)
  dim tn as Integer = len(t)
  if tn < 2 then return FALSE
  dim tp as UByte ptr = cast(UByte ptr, StrPtr(t))
  if tp[0] <> CHAR_LPAREN orelse tp[tn - 1] <> CHAR_RPAREN then return FALSE
  dim i as Integer
  for i = 1 to tn - 2
    dim ch as Integer = tp[i]
    if ch <> CHAR_SPACE andalso ch <> CHAR_TAB then return FALSE
  next i
  return TRUE
end function

private function TryValidateUserFunctionDefinition(byref fnName as String, fnParams() as String, byref body as String, byref errText as String) as Boolean
  if TryValidateUserFunctionDefinitionNames(fnName, fnParams(), errText) = FALSE then
    return FALSE
  end if
  if len(trim(body)) = 0 orelse UdfBodyIsEmptyTupleLiteral(body) then
    errText = FB_STR_FUNCTION_BODY_IS_EMPTY
    return FALSE
  end if
  if UdfBodyCallsDefinedFunction(body, fnName) then
    errText = FB_STR_RECURSIVE_USER_FUNCTION_CALL_COLON & fnName
    return FALSE
  end if
  gSession.validatingUserFunctionName = lcase(fnName)
  if TryValidateUserFunctionBodyExpression(body, fnParams(), errText) = FALSE then
    gSession.validatingUserFunctionName = ""
    return FALSE
  end if
  gSession.validatingUserFunctionName = ""
  return TRUE
end function

private sub SetUserFunction(byref n as String, params() as String, byref expr as String)
  RemoveVariableByName(n)
  dim idx as Integer = FindFunctionIndex(n)
  if idx < 0 then
    if EnsureUserFunctionCapacity(userFunctionCount + 1) = FALSE then exit sub
    idx = userFunctionCount
    userFunctionCount += 1
  end if

  userFunctions(idx).name = n
  userFunctions(idx).expr = expr
  if ubound(params) >= lbound(params) then
    with userFunctions(idx)
      redim .params(lbound(params) to ubound(params))
      for i as Integer = lbound(params) to ubound(params)
        .params(i) = params(i)
      next i
    end with
  else
    erase userFunctions(idx).params
  end if
end sub

declare function NestParseFrameBody() as EvalValue
declare function NestEval() as EvalValue
declare function NestRun(byref bodyText as String, byref outV as EvalValue) as Boolean
declare function BoundEvalDepthMaxEffective() as Integer
declare function ParseLogicalOr() as EvalValue
declare function ParseLogicalAnd() as EvalValue
declare function ParseLogicalNot() as EvalValue
declare function ParseComparison() as EvalValue
declare function ParseBitwiseOr() as EvalValue
declare function ParseBitwiseXor() as EvalValue
declare function ParseBitwiseAnd() as EvalValue
declare function ParseShift() as EvalValue
declare function ParseAdditive() as EvalValue
declare function ParseMultiplicative() as EvalValue
declare function ParseLeftAssocBinary(byval kind as Integer, byval intLevelId as Integer) as EvalValue
declare function ParseUnary() as EvalValue
declare function ParsePostfixPercent() as EvalValue
declare function ParsePower() as EvalValue
declare function ParseFactor() as EvalValue

private function BuildUnknownNameErrorText(byref unknownVars as String, byref unknownFuncs as String) as String
  dim errText as String = ""
  if unknownVars <> "" then
    errText = FB_STR_UNKNOWN_VARIABLE_COLON & unknownVars
    if unknownFuncs <> "" then
      errText &= FB_STR_SEMICOLON_UNKNOWN_FUNCTION_COLON & unknownFuncs
    end if
    return errText
  end if
  if unknownFuncs <> "" then
    errText = FB_STR_UNKNOWN_FUNCTION_COLON & unknownFuncs
  end if
  return errText
end function

private sub ApplyUnknownNameErrors()
  dim errText as String = BuildUnknownNameErrorText(gSession.unknownVarsText, gSession.unknownFuncsText)
  if errText <> "" then
    SetParseError(errText)
  end if
end sub

private function SkipAsciiSpacesPtr(byval p as ZString ptr) as ZString ptr
  if p = 0 then return NestStableEmptyZString()
  while p[0] = CHAR_SPACE orelse p[0] = CHAR_TAB
    p += 1
  wend
  return p
end function

'' Space, tab, CR, and LF: the same set SkipSpaces uses. Statement recognizers must
'' use this so a line break still sees ``=`` or ``(``.
private function SkipParserSpacesPtr(byval p as ZString ptr) as ZString ptr
  if p = 0 then return NestStableEmptyZString()
  while p[0] = CHAR_SPACE orelse p[0] = CHAR_TAB orelse p[0] = CHAR_LF orelse p[0] = CHAR_CR
    p += 1
  wend
  return p
end function

private function EndOfIdentTokenPtr(byval p as ZString ptr) as ZString ptr
  if p = 0 then return NestStableEmptyZString()
  if IsIdentStartChar(asc(p[0])) = FALSE then return p
  p += 1
  while IsIdentChar(asc(p[0]))
    p += 1
  wend
  return p
end function

private function PeekIdentFollowedByChar(byval p as ZString ptr, byval ch as UByte) as Boolean
  p = SkipParserSpacesPtr(EndOfIdentTokenPtr(p))
  return (p[0] = ch)
end function

private function PeekIdentFollowedByAssignEquals(byval p as ZString ptr) as Boolean
  p = SkipParserSpacesPtr(EndOfIdentTokenPtr(p))
  return (p[0] = CHAR_EQUALS) andalso (p[1] <> CHAR_EQUALS)
end function

'' ``name [ ... ] =`` at the start of a statement. The matching ``]`` is the one that
'' closes the opening bracket; a following ``==`` stays a comparison.
private function PeekIdentFollowedByIndexThenAssignEquals(byval p as ZString ptr) as Boolean
  p = SkipParserSpacesPtr(EndOfIdentTokenPtr(p))
  if p[0] <> CHAR_LBRACKET then return FALSE
  dim depth as Integer = 0
  while p[0] <> CHAR_NUL
    if p[0] = CHAR_LBRACKET then
      depth += 1
    elseif p[0] = CHAR_RBRACKET then
      depth -= 1
      if depth = 0 then
        p += 1
        p = SkipParserSpacesPtr(p)
        return (p[0] = CHAR_EQUALS) andalso (p[1] <> CHAR_EQUALS)
      end if
    end if
    p += 1
  wend
  return FALSE
end function

private function PeekUnwrappedLambdaParamsThenColon(byval p as ZString ptr) as Boolean
  p = SkipAsciiSpacesPtr(p)
  if IsIdentStartChar(asc(p[0])) = FALSE then return FALSE
  p = SkipAsciiSpacesPtr(EndOfIdentTokenPtr(p))
  while p[0] = CHAR_COMMA
    p = SkipAsciiSpacesPtr(p + 1)
    if IsIdentStartChar(asc(p[0])) = FALSE then return FALSE
    p = SkipAsciiSpacesPtr(EndOfIdentTokenPtr(p))
  wend
  return (p[0] = CHAR_COLON)
end function

private function PeekParenParamListThenColon(byval p as ZString ptr) as Boolean
  p = SkipAsciiSpacesPtr(p)
  if p[0] <> CHAR_LPAREN then return FALSE
  p = SkipAsciiSpacesPtr(p + 1)
  if p[0] = CHAR_RPAREN then
    p = SkipAsciiSpacesPtr(p + 1)
    return (p[0] = CHAR_COLON)
  end if
  if IsIdentStartChar(asc(p[0])) = FALSE then return FALSE
  do
    p = SkipAsciiSpacesPtr(EndOfIdentTokenPtr(p))
    if p[0] = CHAR_COMMA then
      p = SkipAsciiSpacesPtr(p + 1)
      if IsIdentStartChar(asc(p[0])) = FALSE then return FALSE
    elseif p[0] = CHAR_RPAREN then
      p = SkipAsciiSpacesPtr(p + 1)
      return (p[0] = CHAR_COLON)
    else
      return FALSE
    end if
  loop
end function

private function PeekRhsMayBeLambdaSyntaxAt(byval p as ZString ptr) as Boolean
  '' Iterative leading-``(`` walk with the same soft-cap as nest depth (no native recursion).
  dim depth as Integer = 0
  dim maxDepth as Integer = BoundEvalDepthMaxEffective()
  do
    p = SkipAsciiSpacesPtr(p)
    if p[0] <> CHAR_LPAREN then exit do
    if PeekParenParamListThenColon(p) then return TRUE
    depth += 1
    if depth >= maxDepth then return FALSE
    p += 1
  loop
  return PeekUnwrappedLambdaParamsThenColon(p)
end function

private function IdentMayBeBareBuiltinName(byref nam as String) as Boolean
  dim n as Integer = len(nam)
  if n <= 0 then return TRUE
  dim p as UByte ptr = cast(UByte ptr, StrPtr(nam))
  dim i as Integer
  dim hasDigitOrUnderscore as Boolean = FALSE
  for i = 0 to n - 1
    dim ch as Integer = p[i]
    if (ch >= CHAR_DIGIT_0 andalso ch <= CHAR_DIGIT_9) orelse ch = CHAR_UNDERSCORE then
      hasDigitOrUnderscore = TRUE
      exit for
    end if
  next i
  if hasDigitOrUnderscore = FALSE then return TRUE
  return (TryFindBuiltinFunctionId(nam) >= 0)
end function

private function TrimmedStmtIsBareBuiltinOrUdfName(byref stmt as String) as Boolean
  dim t as String = trim(stmt)
  dim lenT as Integer = len(t)
  if lenT = 0 then return FALSE
  dim tp as UByte ptr = cast(UByte ptr, StrPtr(t))
  if IsIdentStartChar(tp[0]) = FALSE then return FALSE
  dim identEnd as Integer = 1
  while identEnd < lenT
    if IsIdentChar(tp[identEnd]) = FALSE then exit while
    identEnd += 1
  wend
  if identEnd < lenT then return FALSE
  dim nam as String = left(t, identEnd)
  dim fnHint as String
  if IdentMayBeBareBuiltinName(nam) andalso TryGetBuiltinSignatureHint(nam, fnHint) then return TRUE
  if FindFunctionIndex(nam) >= 0 then return TRUE
  return FALSE
end function

private sub NormalizeTrailingStatementSemicolons(byref s as string, byref outStrippedSuppressTailHint as Boolean)
  outStrippedSuppressTailHint = FALSE
  dim progressing as Boolean = TRUE
  while progressing <> FALSE
    progressing = FALSE
    while Len(s) > 0
      dim lastCp as Integer = Asc(Mid(s, Len(s), 1))
      if lastCp = CHAR_SPACE orelse lastCp = CHAR_TAB orelse lastCp = CHAR_LF orelse lastCp = CHAR_CR then
        s = Left(s, Len(s) - 1)
        progressing = TRUE
      else
        exit while
      end if
    wend
    if Len(s) > 0 andalso Asc(Mid(s, Len(s), 1)) = CHAR_SEMICOLON then
      dim beforeSemi as String = trim(left(s, Len(s) - 1))
      if TrimmedStmtIsBareBuiltinOrUdfName(beforeSemi) then
        exit sub
      end if
      ' Keep trailing ';' on multi-statement input so the last segment stays semicolon-terminated.
      if instr(beforeSemi, ";") > 0 then
        exit sub
      end if
      ' Path C: stripped trailing ';' hides semicolon from the parse buffer.
      outStrippedSuppressTailHint = TRUE
      s = Left(s, Len(s) - 1)
      progressing = TRUE
    end if
  wend
end sub

private function IsBareFunctionNameAtExpressionTail() as Boolean
  SkipSpaces()
  return (gSession.pStream[0] = CHAR_NUL)
end function

private function TrySetBareFunctionImmediateCloserError(byval identStart as ZString ptr) as Boolean
  if identStart <> gSession.exprStart then return FALSE
  dim cu as UByte = gSession.pStream[0]
  if cu = CHAR_RPAREN then
    SetParseErrorById(PARSE_ERR_MISMATCHED_CLOSING_PARENTHESIS)
    return TRUE
  elseif cu = CHAR_RBRACKET then
    SetParseErrorById(PARSE_ERR_MISMATCHED_CLOSING_BRACKET)
    return TRUE
  elseif cu = CHAR_RBRACE then
    SetParseErrorById(PARSE_ERR_MISMATCHED_CLOSING_BRACE)
    return TRUE
  end if
  return FALSE
end function

private function TryEmitBareBuiltinOrUdfTailHint(byref fnHint as String, byval isBuiltin as Boolean, byval udfIdx as Integer, byval suppressUdfTailHint as Boolean) as Boolean
  if gSession.suppressBareFunctionTailHint then return FALSE
  if IsBareFunctionNameAtExpressionTail() = FALSE then return FALSE
  if isBuiltin = FALSE andalso suppressUdfTailHint then return FALSE
  if isBuiltin then
    SetParseError(FB_STR_HINT_PREFIX & fnHint)
  else
    SetParseError(FB_STR_USER_DEFINED_FUNCTION_COLON & FormatUserFunctionSignature(udfIdx))
  end if
  return TRUE
end function

private function TryHandleBareBuiltinOrUdfIdent(byref nam as String, byref fnHint as String, byval isBuiltin as Boolean, byval udfIdx as Integer, byval identStart as ZString ptr, byval suppressUdfTailHint as Boolean) as Boolean
  SkipSpaces()
  ' Path B: ';' still visible in the active parse buffer.
  if gSession.pStream[0] = CHAR_SEMICOLON then
    SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
    return TRUE
  end if
  if TryEmitBareBuiltinOrUdfTailHint(fnHint, isBuiltin, udfIdx, suppressUdfTailHint) then return TRUE
  if TrySetBareFunctionImmediateCloserError(identStart) then return TRUE
  SetParseError(FB_STR_UNKNOWN_VARIABLE_COLON & nam)
  return TRUE
end function

private function TrySetIncompleteOpenedFunctionCallHint(byref fnName as String) as Boolean
  dim fnHint as String
  if IdentMayBeBareBuiltinName(fnName) andalso TryGetBuiltinSignatureHint(fnName, fnHint) then
    return TryEmitBareBuiltinOrUdfTailHint(fnHint, TRUE, -1, FALSE)
  end if
  dim udfIdx as Integer = -1
  if userFunctionCount > 0 then udfIdx = FindFunctionIndex(fnName)
  if udfIdx >= 0 then
    return TryEmitBareBuiltinOrUdfTailHint(fnHint, FALSE, udfIdx, FALSE)
  end if
  return FALSE
end function

private function TryHandleUnknownIdentifier(byref nam as String, byref outV as EvalValue, byref canIndex as Boolean, byval identStart as ZString ptr) as Boolean
  dim lowNam as String = lcase(nam)
  if IsLogicalBinaryOperatorKeyword(lowNam) then
    SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
    return FALSE
  end if
  dim fnHint as String
  if IdentMayBeBareBuiltinName(nam) andalso TryGetBuiltinSignatureHint(nam, fnHint) then
    if TryHandleBareBuiltinOrUdfIdent(nam, fnHint, TRUE, -1, identStart, FALSE) then return FALSE
    return FALSE
  end if
  dim udfIdx as Integer = -1
  if userFunctionCount > 0 then udfIdx = FindFunctionIndex(nam)
  if udfIdx >= 0 then
    dim suppressUdfTailHint as Boolean = FALSE
    if (gSession.udfCallStackSp > 0 andalso gSession.udfCallStack(gSession.udfCallStackSp - 1) = lowNam) _
        orelse (len(gSession.validatingUserFunctionName) > 0 andalso lowNam = gSession.validatingUserFunctionName) then
      suppressUdfTailHint = TRUE
    end if
    if TryHandleBareBuiltinOrUdfIdent(nam, fnHint, FALSE, udfIdx, identStart, suppressUdfTailHint) then return FALSE
    return FALSE
  end if
  if gSession.syntaxCheckDepth = 0 then AppendUniqueName(gSession.unknownVarsText, nam)
  ValueSetSmInt(outV, 0)
  canIndex = FALSE
  return TRUE
end function

private sub SetNumericErrorInFunction(byref fnName as String)
  SetParseError(FB_STR_NUMERIC_ERROR_IN & fnName & FB_STR_PAR)
end sub

private sub SetAtLeastNArgsError(byref fnName as String, byval minArgs as Integer)
  dim suffix as String
  if minArgs = 1 then
    suffix = FB_STR_ARGUMENT
  else
    suffix = FB_STR_ARGUMENTS
  end if
  SetParseError(fnName & FB_STR_PAR_EXPECTS_AT_LEAST & ltrim(str(minArgs)) & suffix)
end sub

private sub SetAtLeastOneArgError(byref fnName as String)
  SetAtLeastNArgsError(fnName, 1)
end sub

private sub SetExactArgCountError(byref fnName as String, byval expectedCount as Integer, byval actualCount as Integer)
  SetParseError(fnName & FB_STR_PAR_EXPECTS & ltrim(str(expectedCount)) & FB_STR_ARGUMENT_PAR_S_COMMA & ltrim(str(actualCount)) & FB_STR_GIVEN)
end sub

private sub GetBuiltinArity(byval id as Integer, byref minArgs as Integer, byref maxArgs as Integer)
  if id < 0 orelse id >= FUNC__COUNT then
    minArgs = -1
    maxArgs = -1
    exit sub
  end if
  if HasBuiltinFlag(id, BUILTIN_FLAG_UNARY) then
    minArgs = 1
    maxArgs = 1
    exit sub
  end if
  if K_BUILTIN_META_ROWS(id).minArgs = BUILTIN_META_ARITY_UNSET then
    minArgs = -1
    maxArgs = -1
    exit sub
  end if
  minArgs = K_BUILTIN_META_ROWS(id).minArgs
  maxArgs = K_BUILTIN_META_ROWS(id).maxArgs
end sub

private function ValidateCallArity(byval minArgs as Integer, byval maxArgs as Integer, byval argc as Integer, byref fnName as String) as Boolean
  if minArgs = maxArgs then
    if argc <> minArgs then
      SetExactArgCountError(fnName, minArgs, argc)
      return FALSE
    end if
    return TRUE
  end if
  if argc < minArgs then
    SetAtLeastNArgsError(fnName, minArgs)
    return FALSE
  end if
  if (maxArgs <> BUILTIN_ARITY_UNBOUNDED) andalso (argc > maxArgs) then
    SetExactArgCountError(fnName, maxArgs, argc)
    return FALSE
  end if
  return TRUE
end function

private function ValidateBuiltinCallArity(byval fnId as Integer, byref fnName as String, args() as EvalValue) as Boolean
  dim minArgs as Integer = 0
  dim maxArgs as Integer = 0
  GetBuiltinArity(fnId, minArgs, maxArgs)
  if minArgs < 0 then return TRUE
  return ValidateCallArity(minArgs, maxArgs, ubound(args) + 1, fnName)
end function

private sub SetScalarValuesError(byref fnName as String)
  SetParseError(fnName & FB_STR_PAR_EXPECTS_SCALAR_VALUES)
end sub

private sub SetIntegerValuesError(byref fnName as String)
  SetParseError(fnName & FB_STR_PAR_EXPECTS_INTEGER_VALUES)
end sub

private sub SetScalarMinMaxError(byref fnName as String)
  SetParseError(fnName & FB_STR_PAR_EXPECTS_SCALAR_MIN_SLASH)
end sub

private sub SetNonNegativeIntegerError(byref fnName as String)
  SetParseError(fnName & FB_STR_PAR_EXPECTS_A_NON_DASH)
end sub

private sub SetPositiveIntegerError(byref fnName as String)
  SetParseError(fnName & FB_STR_PAR_EXPECTS_A_POSITIVE_INTEGER)
end sub

private sub SetRangeStepZeroError(byref fnName as String)
  SetParseError(fnName & FB_STR_PAR_STEP_MUST_NOT_BE_ZERO)
end sub

private sub SetTooManyValuesError(byref fnName as String)
  SetParseError(fnName & FB_STR_PAR_PRODUCES_TOO_MANY_VALUES)
end sub

' CPython-style length of range(start, stop, step) using unsigned wraparound arithmetic.
private function EstimateRangeItemCount(byval startV as SmInt, byval stopV as SmInt, byval stepV as SmInt) as SmUInt
  dim uLo as SmUInt, uHi as SmUInt, uStep as SmUInt
  if stepV > 0 then
    if startV >= stopV then return SmCUInt(0)
    uLo = SmCUInt(startV)
    uHi = SmCUInt(stopV)
    uStep = SmCUInt(stepV)
  else
    if startV <= stopV then return SmCUInt(0)
    uLo = SmCUInt(stopV)
    uHi = SmCUInt(startV)
    uStep = SmCUInt(0) - SmCUInt(stepV)
  end if
  return (uHi - uLo - SmCUInt(1)) \ uStep + SmCUInt(1)
end function

' Returns TRUE when count is within limit; FALSE sets too-many-values error.
private function AcceptProducedItemCount(byref fnName as String, byval count as SmUInt) as Boolean
  if count > SmCUInt(BUILTIN_MAX_PRODUCED_ITEMS) then
    SetTooManyValuesError(fnName)
    return FALSE
  end if
  return TRUE
end function

private function EvalValuesHaveMismatchedArrayLengths(byref leftV as EvalValue, byref rightV as EvalValue) as Boolean
  return (leftV.kind = VK_ARRAY) andalso (rightV.kind = VK_ARRAY) andalso (ValueArrayLen(leftV) <> ValueArrayLen(rightV))
end function

'' pairStatus: 0 ok, 1 integer operands, 2 numeric/domain, 3 broadcast shape mismatch.
private sub SetBinaryBuiltinBroadcastFailure(byref fnName as String, byref leftV as EvalValue, byref rightV as EvalValue, byval pairStatus as Integer)
  if pairStatus = 1 then
    SetIntegerValuesError(fnName)
  elseif (pairStatus = 3) orelse EvalValuesHaveMismatchedArrayLengths(leftV, rightV) then
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
  elseif gSession.parseError = FALSE then
    SetNumericErrorInFunction(fnName)
  end if
end sub

private sub SetTimeLiteralEmptySegmentError()
  SetParseError(FB_STR_TIME_EMPTY_SEGMENT)
end sub

private sub SetTimeLiteralInvalidSegmentError()
  SetParseError(FB_STR_TIME_INVALID_SEGMENT)
end sub

private sub SetTimeLiteralValueOutOfRangeError()
  SetParseError(FB_STR_TIME_VALUE_OUT_OF_RANGE)
end sub

private sub SetTimeNonFiniteError()
  SetParseError(FB_STR_TIME_NON_FINITE)
end sub

private sub SetTimeArrayMixedError(byref fnName as String)
  SetParseError(fnName & ": " & FB_STR_TIME_ARRAY_MIXED)
end sub

private function EvalValueInvolvesTime(byref v as EvalValue) as Boolean
  if Parser_SupportTimeValues = FALSE then return FALSE
  if v.kind <> VK_SCALAR then
    if ValueArrayLen(v) <= 0 then return FALSE
    dim i as Integer
    for i = lbound(v.arr) to ubound(v.arr)
      if ScalarIsTime(v.arr(i)) then return TRUE
    next i
    return FALSE
  end if
  return ScalarIsTime(v.scalarValue)
end function

'' FALSE when the seconds field in milliseconds does not fit SmInt (1:9300000000000000 must not wrap to 0).
private function TrySecondsFieldToMsRounded(byval wholeSec as SmInt, byref fracDigits as String, byref outMs as SmInt) as Boolean
  dim d as SmFloat = SmCFloat(wholeSec)
  if len(fracDigits) > 0 then
    dim fd as SmFloat = val("0." & fracDigits)
    if IsNonFiniteValue(fd) then
      outMs = 0
      return TRUE
    end if
    d += fd
  end if
  return TryRoundHalfUpFloatToSmInt(d * 1000.0, outMs)
end function

private function ParseTimeLiteralStringToMs(byref lit as String, byref outMs as SmInt) as Boolean
  dim n as Integer = len(lit)
  if n <= 0 then return FALSE
  dim lp as UByte ptr = cast(UByte ptr, StrPtr(lit))
  dim colonPos() as Integer
  redim colonPos(0 to 7)
  dim colonCount as Integer = 0
  dim i as Integer
  for i = 0 to n - 1
    if lp[i] = CHAR_COLON then
      if colonCount > 6 then
        SetTimeLiteralInvalidSegmentError()
        return FALSE
      end if
      colonCount += 1
      colonPos(colonCount) = i + 1
    end if
  next i
  dim segCount as Integer = colonCount + 1
  if segCount < 2 orelse segCount > 4 then
    SetTimeLiteralInvalidSegmentError()
    return FALSE
  end if

  dim getSegStart as Integer = 1
  dim si as Integer
  dim d as SmInt, h as SmInt, m as SmInt
  dim lastWhole as SmInt
  dim fracPart as String = ""
  dim dotPos as Integer = 0
  dim segStr as String

  for si = 1 to segCount
    dim segEnd as Integer
    if si <= colonCount then
      segEnd = colonPos(si) - 1
    else
      segEnd = n
    end if
    if segEnd < getSegStart then
      SetTimeLiteralEmptySegmentError()
      return FALSE
    end if
    segStr = mid(lit, getSegStart, segEnd - getSegStart + 1)
    if len(segStr) <= 0 then
      SetTimeLiteralEmptySegmentError()
      return FALSE
    end if
    if si = segCount then
      dotPos = instr(1, segStr, ".")
      if dotPos > 0 then
        fracPart = mid(segStr, dotPos + 1)
        segStr = left(segStr, dotPos - 1)
        if len(segStr) <= 0 then
          SetTimeLiteralEmptySegmentError()
          return FALSE
        end if
      else
        fracPart = ""
      end if
    end if
    dim segLen as Integer = len(segStr)
    dim sp as UByte ptr = cast(UByte ptr, StrPtr(segStr))
    dim j as Integer
    for j = 0 to segLen - 1
      dim ch as Integer = sp[j]
      if ch < CHAR_DIGIT_0 orelse ch > CHAR_DIGIT_9 then
        SetTimeLiteralInvalidSegmentError()
        return FALSE
      end if
    next j
    dim uv as SmUInt = 0
    for j = 0 to segLen - 1
      dim dig as Integer = sp[j] - CHAR_DIGIT_0
      if TryMult10OnceChecked(uv, uv) = FALSE then
        SetTimeLiteralInvalidSegmentError()
        return FALSE
      end if
      if TryAddSmUIntChecked(uv, SmCUInt(dig), uv) = FALSE then
        SetTimeLiteralInvalidSegmentError()
        return FALSE
      end if
    next j
    if uv > SM_INT_MAX_U then
      SetTimeLiteralInvalidSegmentError()
      return FALSE
    end if
    lastWhole = SmCInt(uv)
    if si < segCount then
      select case segCount
        case 2
          if si = 1 then m = lastWhole
        case 3
          if si = 1 then h = lastWhole
          if si = 2 then m = lastWhole
        case 4
          if si = 1 then d = lastWhole
          if si = 2 then h = lastWhole
          if si = 3 then m = lastWhole
      end select
    end if
    getSegStart = segEnd + 2
  next si

  dim fracLen as Integer = len(fracPart)
  if fracLen > 0 then
    dim fp as UByte ptr = cast(UByte ptr, StrPtr(fracPart))
    for i = 0 to fracLen - 1
      dim ch2 as Integer = fp[i]
      if ch2 < CHAR_DIGIT_0 orelse ch2 > CHAR_DIGIT_9 then
        SetTimeLiteralInvalidSegmentError()
        return FALSE
      end if
    next i
  end if

  dim secMs as SmInt
  if TrySecondsFieldToMsRounded(lastWhole, fracPart, secMs) = FALSE then
    SetTimeLiteralValueOutOfRangeError()
    return FALSE
  end if
  dim t as SmFloat
  select case segCount
    case 2
      t = SmCFloat(m) * 60000.0 + SmCFloat(secMs)
    case 3
      t = (SmCFloat(h) * 3600.0 + SmCFloat(m) * 60.0) * 1000.0 + SmCFloat(secMs)
    case 4
      t = ((SmCFloat(d) * 24.0 + SmCFloat(h)) * 3600.0 + SmCFloat(m) * 60.0) * 1000.0 + SmCFloat(secMs)
    case else
      SetTimeLiteralInvalidSegmentError()
      return FALSE
  end select
  if IsNonFiniteValue(t) then
    SetTimeLiteralValueOutOfRangeError()
    return FALSE
  end if
  if TryRoundHalfUpFloatToSmInt(t, outMs) = FALSE then
    SetTimeLiteralValueOutOfRangeError()
    return FALSE
  end if
  return TRUE
end function

private function TryProductCoeffUnitMs(byval coeff as SmInt, byval factor as SmInt, byref outDelta as SmInt) as Boolean
  if coeff = 0 orelse factor = 0 then
    outDelta = 0
    return TRUE
  end if
  if coeff > (SM_INT_MAX \ factor) then return FALSE
  outDelta = coeff * factor
  return TRUE
end function

const NLK_PLAIN as Integer = 0
const NLK_COLON_TIME as Integer = 1
const NLK_COMPACT_TIME as Integer = 2

private function IsDecimalRadixPrefixedAt(byval p as ZString ptr) as Boolean
  if p[0] <> CHAR_DIGIT_0 then return FALSE
  dim c as UByte = p[1]
  if c = CHAR_LC_X orelse c = CHAR_X orelse c = CHAR_LC_B orelse c = CHAR_B orelse c = CHAR_LC_O orelse c = CHAR_O then return TRUE
  return FALSE
end function

private function ScanColonTimeLiteralEnd(byval p0 as ZString ptr, byref outEnd as ZString ptr) as Boolean
  if p0[0] < CHAR_DIGIT_0 orelse p0[0] > CHAR_DIGIT_9 then return FALSE
  if IsDecimalRadixPrefixedAt(p0) then return FALSE
  dim q as ZString ptr = p0
  dim hasColon as Boolean = FALSE
  while (q[0] >= CHAR_DIGIT_0 andalso q[0] <= CHAR_DIGIT_9) orelse q[0] = CHAR_COLON orelse q[0] = CHAR_DOT
    if q[0] = CHAR_COLON then hasColon = TRUE
    q += 1
  wend
  if hasColon = FALSE then return FALSE
  outEnd = q
  return TRUE
end function

private function PeekCompactTimeSuffixAfterDigitRun(byval digitEnd as ZString ptr) as Boolean
  dim r as ZString ptr = digitEnd
  while r[0] = CHAR_SPACE orelse r[0] = CHAR_TAB
    r += 1
  wend
  if r[0] = CHAR_LC_M andalso r[1] = CHAR_LC_S then return TRUE
  if r[0] = CHAR_LC_D orelse r[0] = CHAR_LC_H orelse r[0] = CHAR_LC_S then return TRUE
  if r[0] = CHAR_LC_M then return TRUE
  return FALSE
end function

' Peek-only: route decimal digit runs to numeric vs colon-time vs compact-suffix-time parsers.
private function ClassifyNumericLiteralAtCursor() as Integer
  if gSession.pStream[0] < CHAR_DIGIT_0 orelse gSession.pStream[0] > CHAR_DIGIT_9 then return NLK_PLAIN
  if IsDecimalRadixPrefixedAt(gSession.pStream) then return NLK_PLAIN
  dim q as ZString ptr = gSession.pStream
  while q[0] >= CHAR_DIGIT_0 andalso q[0] <= CHAR_DIGIT_9
    q += 1
  wend
  if q[0] = CHAR_DOT then
    q += 1
    while q[0] >= CHAR_DIGIT_0 andalso q[0] <= CHAR_DIGIT_9
      q += 1
    wend
  end if
  if q[0] = CHAR_LC_E orelse q[0] = CHAR_E then
    q += 1
    if q[0] = CHAR_PLUS orelse q[0] = CHAR_MINUS then q += 1
    while q[0] >= CHAR_DIGIT_0 andalso q[0] <= CHAR_DIGIT_9
      q += 1
    wend
  end if
  if q[0] <> CHAR_COLON then
    dim digitEnd as ZString ptr = gSession.pStream
    while digitEnd[0] >= CHAR_DIGIT_0 andalso digitEnd[0] <= CHAR_DIGIT_9
      digitEnd += 1
    wend
    if digitEnd[0] = CHAR_LC_E orelse digitEnd[0] = CHAR_E then return NLK_PLAIN
    if PeekCompactTimeSuffixAfterDigitRun(digitEnd) then return NLK_COMPACT_TIME
    return NLK_PLAIN
  end if
  '' Inside ``[...]``, top-level ``:`` is slice syntax, not a time literal (``a[1:30]``).
  if gSession.arrayIndexBracketDepth > 0 then return NLK_PLAIN
  dim colonEnd as ZString ptr = 0
  if ScanColonTimeLiteralEnd(gSession.pStream, colonEnd) then return NLK_COLON_TIME
  return NLK_PLAIN
end function

private function TryParseCompactSuffixTimeLiteral(byref outV as EvalValue) as Boolean
  if Parser_SupportTimeValues = FALSE then return FALSE
  dim pSave as ZString ptr = gSession.pStream
  if gSession.pStream[0] < CHAR_DIGIT_0 orelse gSession.pStream[0] > CHAR_DIGIT_9 then return FALSE
  if IsDecimalRadixPrefixedAt(gSession.pStream) then return FALSE
  dim totalMs as SmInt = 0
  dim lastUnitRank as Integer = -1
  dim comps as Integer = 0
  dim lastUnitStart as ZString ptr = gSession.pStream
  do
    if gSession.pStream[0] < CHAR_DIGIT_0 orelse gSession.pStream[0] > CHAR_DIGIT_9 then exit do
    dim uv as SmUInt = 0
    while gSession.pStream[0] >= CHAR_DIGIT_0 andalso gSession.pStream[0] <= CHAR_DIGIT_9
      dim dg as Integer = gSession.pStream[0] - CHAR_DIGIT_0
      if TryMult10OnceChecked(uv, uv) = FALSE then
        gSession.pStream = pSave
        if comps > 0 then SetTimeLiteralValueOutOfRangeError()
        return FALSE
      end if
      if TryAddSmUIntChecked(uv, SmCUInt(dg), uv) = FALSE then
        gSession.pStream = pSave
        if comps > 0 then SetTimeLiteralValueOutOfRangeError()
        return FALSE
      end if
      gSession.pStream += 1
    wend
    SkipSpaces()
    lastUnitStart = gSession.pStream
    dim ur as Integer = -1
    dim fac as SmInt = 0
    if gSession.pStream[0] = CHAR_LC_M andalso gSession.pStream[1] = CHAR_LC_S then
      ur = 4
      fac = 1
      gSession.pStream += 2
    elseif gSession.pStream[0] = CHAR_LC_D then
      ur = 0
      fac = 86400000
      gSession.pStream += 1
    elseif gSession.pStream[0] = CHAR_LC_H then
      ur = 1
      fac = 3600000
      gSession.pStream += 1
    elseif gSession.pStream[0] = CHAR_LC_M then
      ur = 2
      fac = 60000
      gSession.pStream += 1
    elseif gSession.pStream[0] = CHAR_LC_S then
      ur = 3
      fac = 1000
      gSession.pStream += 1
    else
      if comps = 0 then
        gSession.pStream = pSave
        return FALSE
      end if
      gSession.pStream = pSave
      SetParseError(FB_STR_TIME_COMPACT_EXPECTED_UNIT)
      return FALSE
    end if
    if ur <= lastUnitRank then
      gSession.pStream = pSave
      SetParseError(FB_STR_TIME_COMPACT_UNIT_ORDER)
      return FALSE
    end if
    lastUnitRank = ur
    if uv > SM_INT_MAX_U then
      gSession.pStream = pSave
      SetTimeLiteralValueOutOfRangeError()
      return FALSE
    end if
    dim cf as SmInt = SmCInt(uv)
    dim dlt as SmInt
    if TryProductCoeffUnitMs(cf, fac, dlt) = FALSE then
      gSession.pStream = pSave
      SetTimeLiteralValueOutOfRangeError()
      return FALSE
    end if
    '' Exact SmInt sum. The float time-add path cannot hold every coefficient that fits SmInt.
    if TryAddSmInt(totalMs, dlt, totalMs) = FALSE then
      gSession.pStream = pSave
      SetTimeLiteralValueOutOfRangeError()
      return FALSE
    end if
    comps += 1
    SkipSpaces()
  loop while (gSession.pStream[0] >= CHAR_DIGIT_0 andalso gSession.pStream[0] <= CHAR_DIGIT_9)
  if comps <= 0 then
    gSession.pStream = pSave
    return FALSE
  end if
  SkipSpaces()
  dim c2 as UByte = gSession.pStream[0]
  if c2 >= CHAR_LC_A andalso c2 <= CHAR_LC_Z then
    dim kwOk as Boolean = PeekMatchKeywordOperatorNoConsume(OpName(OP_AND)) orelse _
      PeekMatchKeywordOperatorNoConsume(OpName(OP_OR)) orelse _
      PeekMatchKeywordOperatorNoConsume(OpName(OP_NOT))
    if kwOk = FALSE then
      ' A spelled-out unit constant (1day, 2 hour) keeps the specific hint. Any other word (2 sin(1), 2 min(1,2))
      ' is not a time literal: rewind so the generic parser reports it.
      gSession.pStream = lastUnitStart
      dim unitWord as Boolean = PeekMatchKeywordOperatorNoConsume(FB_STR_SECOND) orelse _
        PeekMatchKeywordOperatorNoConsume(FB_STR_MINUTE) orelse _
        PeekMatchKeywordOperatorNoConsume(FB_STR_HOUR) orelse _
        PeekMatchKeywordOperatorNoConsume(FB_STR_DAY)
      gSession.pStream = pSave
      if unitWord then SetParseError(FB_STR_TIME_COMPACT_INVALID_SUFFIX)
      return FALSE
    end if
  end if
  ValueSetTimeMs(outV, totalMs)
  return TRUE
end function

private function TryParseScalarTimeLiteral(byref outV as EvalValue) as Boolean
  if Parser_SupportTimeValues = FALSE then return FALSE
  if gSession.arrayIndexBracketDepth > 0 then return FALSE
  dim p0 as ZString ptr = gSession.pStream
  dim q as ZString ptr = 0
  if ScanColonTimeLiteralEnd(p0, q) = FALSE then return FALSE
  dim litLen as Integer = CInt(q - p0)
  if litLen <= 0 then return FALSE
  dim lit as String = left(*p0, litLen)
  dim ms as SmInt = 0
  if ParseTimeLiteralStringToMs(lit, ms) = FALSE then
    return FALSE
  end if
  gSession.pStream = q
  ValueSetTimeMs(outV, ms)
  return TRUE
end function

'' 0 = outMs set (fits SmInt, or +/-inf saturated to the extreme millisecond).
'' 1 = finite value above every time. -1 = finite value below every time.
'' 2 = NaN (outMs unchanged).
private function ScalarToSecondsMsForTimeOp(byref sv as ScalarValue, byref outMs as SmInt) as Integer
  if ScalarIsTime(sv) then
    outMs = TimeTotalMsFromScalarValue(sv)
    return 0
  end if
  if IsNaNValue(sv.scalar) then return 2
  '' inf saturates. A finite magnitude whose millisecond product overflows does not.
  if IsInfValue(sv.scalar) then
    outMs = IIf(sv.scalar > 0, SM_INT_MAX, SM_INT_MIN)
    return 0
  end if
  dim ms as SmFloat = sv.scalar * 1000.0
  if TryRoundHalfUpFloatToSmInt(ms, outMs) then return 0
  if ms < 0 then return -1
  return 1
end function

private sub SetRecursiveUserFunctionCallError(byref fnName as String)
  SetParseError(FB_STR_RECURSIVE_USER_FUNCTION_CALL_COLON & fnName)
end sub

private function BoundEvalDepthMaxEffective() as Integer
  if smBoundEvalDepthMaxOverride > 0 then return smBoundEvalDepthMaxOverride
  return BOUND_EVAL_DEPTH_MAX
end function

'' Prefix stays ``max evaluation depth reached`` for substring tests; limit and optional
'' callee / ``lambda`` detail follow. Parse-nest paths pass an empty detail and rely on
'' SetParseError / SetParseErrorAtColumn for the ``at col`` snippet.
private function FormatMaxEvaluationDepthReached(byref detail as String) as String
  dim msg as String = FB_STR_MAX_EVALUATION_DEPTH_REACHED & " (" & ltrim(str(BoundEvalDepthMaxEffective())) & ")"
  if len(detail) > 0 then msg &= ": " & detail
  return msg
end function

private sub SetMaxEvaluationDepthReachedError(byref detail as String)
  SetParseError(FormatMaxEvaluationDepthReached(detail))
end sub

private sub SetInvalidPrefixedLiteralError(byval prefixChar as UByte)
  select case prefixChar
    case CHAR_LC_X, CHAR_X
      SetParseErrorById(PARSE_ERR_INVALID_HEX_LITERAL)
    case CHAR_LC_B, CHAR_B
      SetParseErrorById(PARSE_ERR_INVALID_BINARY_LITERAL)
    case CHAR_LC_O, CHAR_O
      SetParseErrorById(PARSE_ERR_INVALID_OCTAL_LITERAL)
  end select
end sub

private sub SetMissingOpeningBracketError()
  SetParseError(FB_STR_MISSING_OPENING_BRACKET)
end sub

private sub SetExpressionTooLongError()
  SetParseError(FB_STR_EXPRESSION_IS_TOO_LONG)
end sub

private sub SetEmptyStatementError()
  SetParseError(FB_STR_EMPTY_STATEMENT)
end sub

private sub SetFunctionBodyIsEmptyError()
  SetParseError(FB_STR_FUNCTION_BODY_IS_EMPTY)
end sub

private function InlineLambdaBodyIsEffectivelyEmpty(byref body as string) as Boolean
  return (len(trim(body)) = 0) orelse UdfBodyIsEmptyTupleLiteral(body)
end function

private sub SetValidationError(byref errText as String)
  SetParseError(errText)
end sub

private function TryValidateAssignmentTargetName(byref varName as String, byref errText as String) as Boolean
  return TryValidateIdentifierIsNotReserved(varName, errText)
end function

private function TryGetArrayIndexIntFromEvalValue(byref idxValue as EvalValue, byref outIdx as SmInt, byval setError as Boolean = TRUE) as Boolean
  if idxValue.kind <> VK_SCALAR then
    if setError then SetParseErrorById(PARSE_ERR_ARRAY_INDEX_MUST_BE_SCALAR)
    return FALSE
  end if
  dim sv as ScalarValue = idxValue.scalarValue
  ScalarRepairExactMetadata(sv)
  if ScalarHasNonzeroImaginaryPart(sv) then
    if setError then SetParseErrorById(PARSE_ERR_ARRAY_INDEX_MUST_BE_INTEGER)
    return FALSE
  end if
  select case sv.scalarStorageKind
  case SSK_SMINT
    outIdx = sv.exactInt
    return TRUE
  case SSK_SMUINT
    if sv.exactUInt > SM_INT_MAX_U then
      if setError then SetParseErrorById(PARSE_ERR_ARRAY_INDEX_OUT_OF_RANGE)
      return FALSE
    end if
    outIdx = SmCInt(sv.exactUInt)
    return TRUE
  case else
    if setError then SetParseErrorById(PARSE_ERR_ARRAY_INDEX_MUST_BE_INTEGER)
    return FALSE
  end select
end function

private sub SetMissingClosingBracketAfterIndexError()
  if gSession.pStream[0] = CHAR_RPAREN then
    SetParseErrorById(PARSE_ERR_MISMATCHED_CLOSING_PARENTHESIS)
  elseif gSession.pStream[0] = CHAR_RBRACE then
    SetParseErrorById(PARSE_ERR_MISMATCHED_CLOSING_BRACE)
  else
    SetParseErrorById(PARSE_ERR_MISSING_CLOSING_BRACKET)
  end if
end sub

' CPython slice.indices(length) normalization for start/stop/step.
private sub NormalizePythonSliceBounds( _
  byval length as SmInt, _
  byval hasStart as Boolean, byval startIn as SmInt, _
  byval hasStop as Boolean, byval stopIn as SmInt, _
  byval stepIn as SmInt, _
  byref outStart as SmInt, byref outStop as SmInt _
)
  dim stepNeg as Boolean = (stepIn < 0)
  dim startIdx as SmInt
  dim stopIdx as SmInt
  if hasStart = FALSE then
    if stepNeg then startIdx = length - 1 else startIdx = 0
  else
    startIdx = startIn
    if startIdx < 0 then startIdx += length
    if startIdx < 0 then
      if stepNeg then startIdx = -1 else startIdx = 0
    elseif startIdx >= length then
      if stepNeg then startIdx = length - 1 else startIdx = length
    end if
  end if
  if hasStop = FALSE then
    if stepNeg then stopIdx = -1 else stopIdx = length
  else
    stopIdx = stopIn
    if stopIdx < 0 then stopIdx += length
    if stopIdx < 0 then
      if stepNeg then stopIdx = -1 else stopIdx = 0
    elseif stopIdx >= length then
      if stepNeg then stopIdx = length - 1 else stopIdx = length
    end if
  end if
  outStart = startIdx
  outStop = stopIdx
end sub

'' stepV is not zero. Start and stop are already normalized into a range that fits in signed 64-bit.
private function EstimateSliceItemCount(byval startV as SmInt, byval stopV as SmInt, byval stepV as SmInt) as SmInt
  if stepV > 0 then
    if startV >= stopV then return 0
    dim dist as SmInt = stopV - startV
    return (dist - 1) \ stepV + 1
  end if
  if startV <= stopV then return 0
  dim dist as SmInt = startV - stopV
  dim mag as SmUInt = UIntMagnitudeOfSmInt(stepV)
  return SmCInt((SmCUInt(dist - 1) \ mag) + SmCUInt(1))
end function

'' Negative indexes wrap. An index that does not land in [0, length) sets the out-of-range error.
'' length + idx runs only when the sum is inside that range, so it cannot overflow.
private function TryResolveArrayIndex(byval arrLen as SmInt, byval idxInt as SmInt, byref resolved as SmInt) as Boolean
  if idxInt >= 0 then
    if idxInt >= arrLen then
      SetParseErrorById(PARSE_ERR_ARRAY_INDEX_OUT_OF_RANGE)
      return FALSE
    end if
    resolved = idxInt
    return TRUE
  end if
  if arrLen > 0 andalso idxInt >= -arrLen then
    resolved = arrLen + idxInt
    return TRUE
  end if
  SetParseErrorById(PARSE_ERR_ARRAY_INDEX_OUT_OF_RANGE)
  return FALSE
end function

private function TryApplyArrayIndex(byref baseValue as EvalValue, byref idxValue as EvalValue, byref outValue as EvalValue) as Boolean
  if gSession.syntaxCheckDepth > 0 then
    ValueSetSmInt(outValue, 0)
    return TRUE
  end if
  dim idxInt as SmInt
  if TryGetArrayIndexIntFromEvalValue(idxValue, idxInt, FALSE) = FALSE then
    TryGetArrayIndexIntFromEvalValue(idxValue, idxInt, TRUE)
    return FALSE
  end if

  if baseValue.kind <> VK_ARRAY then
    SetParseErrorById(PARSE_ERR_INDEXING_REQUIRES_ARRAY)
    return FALSE
  end if

  dim arrLen as Integer = ValueArrayLen(baseValue)
  dim resolved as SmInt
  if TryResolveArrayIndex(SmCInt(arrLen), idxInt, resolved) = FALSE then return FALSE

  dim rawIdx as Integer = lbound(baseValue.arr) + CInt(resolved)
  ValueGetArrayElemAsScalar(baseValue, rawIdx, outValue)
  return TRUE
end function

private function TryApplyArraySlice( _
  byref baseValue as EvalValue, _
  byval hasStart as Boolean, byref startValue as EvalValue, _
  byval hasStop as Boolean, byref stopValue as EvalValue, _
  byval hasStep as Boolean, byref stepValue as EvalValue, _
  byref outValue as EvalValue, _
  byval materialize as Boolean _
) as Boolean
  if gSession.syntaxCheckDepth > 0 then
    ValueSetSmInt(outValue, 0)
    return TRUE
  end if

  dim startIdx as SmInt = 0
  dim stopIdx as SmInt = 0
  dim stepIdx as SmInt = 1
  if hasStart then
    if TryGetArrayIndexIntFromEvalValue(startValue, startIdx) = FALSE then return FALSE
  end if
  if hasStop then
    if TryGetArrayIndexIntFromEvalValue(stopValue, stopIdx) = FALSE then return FALSE
  end if
  if hasStep then
    if TryGetArrayIndexIntFromEvalValue(stepValue, stepIdx) = FALSE then return FALSE
  end if
  if stepIdx = 0 then
    SetParseError(FB_STR_SLICE_STEP_MUST_NOT_BE_ZERO)
    return FALSE
  end if

  if baseValue.kind <> VK_ARRAY then
    SetParseErrorById(PARSE_ERR_INDEXING_REQUIRES_ARRAY)
    return FALSE
  end if
  '' Slice assignment only needs the bound checks above. Skip the element copy.
  if materialize = FALSE then return TRUE

  dim arrLen as SmInt = SmCInt(ValueArrayLen(baseValue))
  dim normStart as SmInt
  dim normStop as SmInt
  NormalizePythonSliceBounds(arrLen, hasStart, startIdx, hasStop, stopIdx, stepIdx, normStart, normStop)
  dim outCount as SmInt = EstimateSliceItemCount(normStart, normStop, stepIdx)
  if outCount <= 0 then
    ValueInitArrayLike(outValue, 0, -1)
    return TRUE
  end if

  ValueInitArrayLike(outValue, 0, CInt(outCount) - 1)
  dim i as Integer
  dim curIdx as SmInt = normStart
  dim lb as Integer = lbound(baseValue.arr)
  for i = 0 to CInt(outCount) - 1
    outValue.arr(i) = baseValue.arr(lb + CInt(curIdx))
    if i + 1 < CInt(outCount) then curIdx += stepIdx
  next i
  return TRUE
end function

'' Called after the second slice ``:``; leaves ``gSession.pStream`` on the closing ``]``.
private function TryParseSliceStepAfterColon(byref hasStep as Boolean, byref stepValue as EvalValue) as Boolean
  SkipSpaces()
  if gSession.pStream[0] = CHAR_RBRACKET then
    hasStep = FALSE
    return TRUE
  end if
  stepValue = NestEval()
  if gSession.parseError then
    gSession.arrayIndexBracketDepth -= 1
    return FALSE
  end if
  hasStep = TRUE
  SkipSpaces()
  if gSession.pStream[0] <> CHAR_RBRACKET then
    gSession.arrayIndexBracketDepth -= 1
    SetMissingClosingBracketAfterIndexError()
    return FALSE
  end if
  return TRUE
end function

'' Caller has consumed ``[`` and incremented gSession.arrayIndexBracketDepth.
'' On success the closing ``]`` is consumed and the depth is decremented.
'' A single index sets isSlice FALSE and indexValue. A slice sets isSlice TRUE and the bounds.
private function TryParseOpenedBracket( _
  byref isSlice as Boolean, _
  byref indexValue as EvalValue, _
  byref hasStart as Boolean, byref startValue as EvalValue, _
  byref hasStop as Boolean, byref stopValue as EvalValue, _
  byref hasStep as Boolean, byref stepValue as EvalValue _
) as Boolean
  isSlice = FALSE
  hasStart = FALSE
  hasStop = FALSE
  hasStep = FALSE
  SkipSpaces()
  if gSession.pStream[0] = CHAR_RBRACKET then
    gSession.arrayIndexBracketDepth -= 1
    SetParseErrorById(PARSE_ERR_MISSING_INDEX)
    return FALSE
  end if

  if gSession.pStream[0] = CHAR_COLON then
    hasStart = FALSE
    gSession.pStream += 1
  else
    startValue = NestEval()
    if gSession.parseError then
      gSession.arrayIndexBracketDepth -= 1
      return FALSE
    end if
    hasStart = TRUE
    SkipSpaces()
    if gSession.pStream[0] = CHAR_COLON then
      gSession.pStream += 1
    elseif gSession.pStream[0] = CHAR_RBRACKET then
      gSession.pStream += 1
      gSession.arrayIndexBracketDepth -= 1
      isSlice = FALSE
      indexValue = startValue
      return TRUE
    else
      gSession.arrayIndexBracketDepth -= 1
      SetMissingClosingBracketAfterIndexError()
      return FALSE
    end if
  end if

  '' Slice form: ``[start:stop:step]`` with any bound omitted (Python-compatible).
  SkipSpaces()
  if gSession.pStream[0] = CHAR_RBRACKET then
    hasStop = FALSE
    hasStep = FALSE
  elseif gSession.pStream[0] = CHAR_COLON then
    hasStop = FALSE
    gSession.pStream += 1
    if TryParseSliceStepAfterColon(hasStep, stepValue) = FALSE then return FALSE
  else
    stopValue = NestEval()
    if gSession.parseError then
      gSession.arrayIndexBracketDepth -= 1
      return FALSE
    end if
    hasStop = TRUE
    SkipSpaces()
    if gSession.pStream[0] = CHAR_COLON then
      gSession.pStream += 1
      if TryParseSliceStepAfterColon(hasStep, stepValue) = FALSE then return FALSE
    elseif gSession.pStream[0] = CHAR_RBRACKET then
      hasStep = FALSE
    else
      gSession.arrayIndexBracketDepth -= 1
      SetMissingClosingBracketAfterIndexError()
      return FALSE
    end if
  end if

  gSession.pStream += 1
  gSession.arrayIndexBracketDepth -= 1
  isSlice = TRUE
  return TRUE
end function

private function TryParseArrayIndex(byref baseValue as EvalValue, byref outValue as EvalValue) as Boolean
  outValue = baseValue
  SkipSpaces()
  if gSession.pStream[0] <> CHAR_LBRACKET then return TRUE

  gSession.pStream += 1
  gSession.arrayIndexBracketDepth += 1
  dim isSlice as Boolean = FALSE
  dim indexValue as EvalValue
  dim hasStart as Boolean = FALSE
  dim hasStop as Boolean = FALSE
  dim hasStep as Boolean = FALSE
  dim startValue as EvalValue
  dim stopValue as EvalValue
  dim stepValue as EvalValue
  if TryParseOpenedBracket(isSlice, indexValue, hasStart, startValue, hasStop, stopValue, hasStep, stepValue) = FALSE then
    return FALSE
  end if
  if isSlice = FALSE then
    return TryApplyArrayIndex(baseValue, indexValue, outValue)
  end if
  return TryApplyArraySlice(baseValue, hasStart, startValue, hasStop, stopValue, hasStep, stepValue, outValue, TRUE)
end function

const NEST_KIND_ROOT as Integer = 0
const NEST_KIND_UDF as Integer = 1
const NEST_KIND_LAMBDA as Integer = 2
const NEST_KIND_EXPR as Integer = 3
const NEST_KIND_HO_CONT as Integer = 4
const NEST_HO_SORTBY as Integer = 1
const NEST_HO_FILTER as Integer = 2

'' Shared trampoline header; must be the first member of every concrete nest frame.
type NestFrameBase
  kind as Integer
  parentWaitOffset as Integer
  fragLen as Integer
end type

type NestParamsState
  paramNames(any) as String
  args(any) as EvalValue
  pCount as Integer
  oldExists(any) as Boolean
  oldValues(any) as EvalValue
  paramsBound as Boolean
end type

type NestMemoState
  memoOff(any) as Integer
  memoLen(any) as Integer
  memoVal(any) as EvalValue
  memoCount as Integer
end type

type NestRootFrame
  hdr as NestFrameBase
  bodyText as String
  suppressTailHint as Boolean
  captureLambdaCol as Boolean
  params as NestParamsState
  memo as NestMemoState
end type

type NestUdfFrame
  hdr as NestFrameBase
  identity as String
  bodyText as String
  pushedUdfName as Boolean
  params as NestParamsState
  memo as NestMemoState
end type

type NestLambdaFrame
  hdr as NestFrameBase
  bodyText as String
  suppressTailHint as Boolean
  captureLambdaCol as Boolean
  params as NestParamsState
  memo as NestMemoState
end type

type NestExprFrame
  hdr as NestFrameBase
  '' Non-owning ptr into an ancestor owned bodyText.
  bodyBase as ZString ptr
  memo as NestMemoState
end type

type NestHoContFrame
  hdr as NestFrameBase
  hoOp as Integer
  hoIndex as Integer
  hoCount as Integer
  hoKeptCount as Integer
  hoIsLambda as Boolean
  hoFnArg as EvalValue
  hoVals(any) as ScalarValue
  hoKeys(any) as EvalValue
  hoKept(any) as ScalarValue
  hoExpectsUnary as String
  hoFinal as EvalValue
  hoFinished as Boolean
end type

private function NestDepth() as Integer
  return nestStack.Depth()
end function

'' Soft-limit slots: ROOT and HO_CONT are trampoline vehicles (not counted).
private function NestKindCountsTowardDepth(byval kind as Integer) as Boolean
  return kind = NEST_KIND_UDF orelse kind = NEST_KIND_LAMBDA orelse kind = NEST_KIND_EXPR
end function

private function NestDepthCounted() as Integer
  return gSession.nestEvalSlotCount
end function

private function NestCheckNestSlots(byref detail as String) as Boolean
  if NestDepthCounted() >= BoundEvalDepthMaxEffective() then
    SetMaxEvaluationDepthReachedError(detail)
    return FALSE
  end if
  return TRUE
end function

private function NestCheckEvalDepth(byref detail as String) as Boolean
  if NestDepthCounted() >= BoundEvalDepthMaxEffective() orelse gSession.boundEvalDepth >= BoundEvalDepthMaxEffective() then
    SetMaxEvaluationDepthReachedError(detail)
    return FALSE
  end if
  return TRUE
end function

private function NestCanYield() as Boolean
  if gSession.nestDriveKind = NEST_DRIVE_IDLE orelse gSession.nestAllowYield = FALSE orelse NestDepth() <= 0 then return FALSE
  '' Runtime EVAL: no yield while shape-checking an iif unselected arm (gSession.syntaxCheckDepth > 0).
  '' SYNTAX drive: idle NestRun of a syntax-check body still heap-nests under gSession.syntaxCheckDepth.
  if gSession.syntaxCheckDepth = 0 then return TRUE
  return gSession.nestDriveKind = NEST_DRIVE_SYNTAX
end function

private function NestTakeCallWaitOffset() as Integer
  if gSession.nestPendingCallOffsetValid then
    dim off as Integer = gSession.nestPendingCallOffset
    gSession.nestPendingCallOffsetValid = FALSE
    return off
  end if
  return CInt(gSession.pStream - gSession.exprStart)
end function

private function NestTopBase() as NestFrameBase ptr
  if nestStack.Depth() <= 0 then return 0
  return cast(NestFrameBase ptr, nestStack.Top())
end function

private function NestMemoOf(byval frBase as NestFrameBase ptr) as NestMemoState ptr
  if frBase = 0 then return 0
  select case frBase->kind
  case NEST_KIND_ROOT
    return @(cast(NestRootFrame ptr, frBase)->memo)
  case NEST_KIND_UDF
    return @(cast(NestUdfFrame ptr, frBase)->memo)
  case NEST_KIND_LAMBDA
    return @(cast(NestLambdaFrame ptr, frBase)->memo)
  case NEST_KIND_EXPR
    return @(cast(NestExprFrame ptr, frBase)->memo)
  case else
    return 0
  end select
end function

private function NestParamsOf(byval frBase as NestFrameBase ptr) as NestParamsState ptr
  if frBase = 0 then return 0
  select case frBase->kind
  case NEST_KIND_ROOT
    return @(cast(NestRootFrame ptr, frBase)->params)
  case NEST_KIND_UDF
    return @(cast(NestUdfFrame ptr, frBase)->params)
  case NEST_KIND_LAMBDA
    return @(cast(NestLambdaFrame ptr, frBase)->params)
  case else
    return 0
  end select
end function

private function NestMemoFind(byval memo as NestMemoState ptr, byval off as Integer, byref outV as EvalValue, byref outLen as Integer) as Boolean
  if memo = 0 then return FALSE
  dim i as Integer
  for i = 0 to memo->memoCount - 1
    if memo->memoOff(i) = off then
      outV = memo->memoVal(i)
      outLen = memo->memoLen(i)
      return TRUE
    end if
  next i
  return FALSE
end function

private sub NestMemoStore(byval memo as NestMemoState ptr, byval off as Integer, byval fragLen as Integer, byref v as EvalValue)
  if memo = 0 then exit sub
  dim i as Integer
  for i = 0 to memo->memoCount - 1
    if memo->memoOff(i) = off then
      memo->memoVal(i) = v
      memo->memoLen(i) = fragLen
      return
    end if
  next i
  if memo->memoCount = 0 then
    redim memo->memoOff(0 to 7)
    redim memo->memoLen(0 to 7)
    redim memo->memoVal(0 to 7)
  elseif memo->memoCount > ubound(memo->memoOff) then
    dim newCap as Integer = ubound(memo->memoOff) * 2 + 1
    redim preserve memo->memoOff(0 to newCap)
    redim preserve memo->memoLen(0 to newCap)
    redim preserve memo->memoVal(0 to newCap)
  end if
  memo->memoOff(memo->memoCount) = off
  memo->memoLen(memo->memoCount) = fragLen
  memo->memoVal(memo->memoCount) = v
  memo->memoCount += 1
end sub

'' TRUE if parent top already has a memo at waitOff (call-site resume).
private function NestTryResumeMemoAt(byval waitOff as Integer, byref outV as EvalValue) as Boolean
  if NestDepth() = 0 then return FALSE
  dim memoLen as Integer = 0
  return NestMemoFind(NestMemoOf(NestTopBase()), waitOff, outV, memoLen)
end function

private sub NestInitBase(byval frBase as NestFrameBase ptr, byval kind as Integer, byval parentWaitOffset as Integer, byval fragLen as Integer)
  frBase->kind = kind
  frBase->parentWaitOffset = parentWaitOffset
  frBase->fragLen = fragLen
end sub

private function NestNewRoot(byref bodyText as String, byval parentWaitOffset as Integer, byval fragLen as Integer) as NestRootFrame ptr
  dim fr as NestRootFrame ptr = new NestRootFrame
  NestInitBase(@fr->hdr, NEST_KIND_ROOT, parentWaitOffset, fragLen)
  fr->bodyText = bodyText
  fr->suppressTailHint = FALSE
  fr->captureLambdaCol = FALSE
  fr->params.pCount = 0
  fr->params.paramsBound = FALSE
  fr->memo.memoCount = 0
  return fr
end function

private function NestNewUdf(byref bodyText as String, byval parentWaitOffset as Integer) as NestUdfFrame ptr
  dim fr as NestUdfFrame ptr = new NestUdfFrame
  NestInitBase(@fr->hdr, NEST_KIND_UDF, parentWaitOffset, 0)
  fr->bodyText = bodyText
  fr->pushedUdfName = FALSE
  fr->params.pCount = 0
  fr->params.paramsBound = FALSE
  fr->memo.memoCount = 0
  return fr
end function

private function NestNewLambda(byref bodyText as String, byval parentWaitOffset as Integer) as NestLambdaFrame ptr
  dim fr as NestLambdaFrame ptr = new NestLambdaFrame
  NestInitBase(@fr->hdr, NEST_KIND_LAMBDA, parentWaitOffset, 0)
  fr->bodyText = bodyText
  fr->suppressTailHint = FALSE
  fr->captureLambdaCol = FALSE
  fr->params.pCount = 0
  fr->params.paramsBound = FALSE
  fr->memo.memoCount = 0
  return fr
end function

private function NestNewExpr(byval bodyBase as ZString ptr, byval parentWaitOffset as Integer, byval fragLen as Integer) as NestExprFrame ptr
  dim fr as NestExprFrame ptr = new NestExprFrame
  NestInitBase(@fr->hdr, NEST_KIND_EXPR, parentWaitOffset, fragLen)
  fr->bodyBase = bodyBase
  fr->memo.memoCount = 0
  return fr
end function

private function NestNewHoCont(byval parentWaitOffset as Integer) as NestHoContFrame ptr
  dim fr as NestHoContFrame ptr = new NestHoContFrame
  NestInitBase(@fr->hdr, NEST_KIND_HO_CONT, parentWaitOffset, 0)
  fr->hoOp = 0
  fr->hoIndex = 0
  fr->hoCount = 0
  fr->hoKeptCount = 0
  fr->hoIsLambda = FALSE
  fr->hoFinished = FALSE
  fr->hoExpectsUnary = ""
  return fr
end function

declare function NestHoDrive(byval fr as NestHoContFrame ptr) as Boolean
declare function NestHoAcceptChild(byval fr as NestHoContFrame ptr, byref childResult as EvalValue) as Boolean

'' Shared param shadow bind for nest frames and sync unary-callable paths.
private sub BindParamsShadow(paramNames() as string, byval paramBase as Integer, args() as EvalValue, byval argBase as Integer, byval pCount as Integer, oldExists() as Boolean, oldValues() as EvalValue)
  if pCount <= 0 then exit sub
  redim oldExists(0 to pCount - 1)
  redim oldValues(0 to pCount - 1)
  dim i as Integer
  for i = 0 to pCount - 1
    dim pName as String = paramNames(paramBase + i)
    dim vIdx as Integer = FindVariableIndex(pName)
    if vIdx >= 0 then
      oldExists(i) = TRUE
      oldValues(i) = variables(vIdx).value
    else
      oldExists(i) = FALSE
    end if
    SetVariable(pName, args(argBase + i))
  next i
end sub

private sub UnbindParamsShadow(paramNames() as string, byval paramBase as Integer, byval pCount as Integer, oldExists() as Boolean, oldValues() as EvalValue)
  dim i as Integer
  for i = 0 to pCount - 1
    dim pNameRestore as String = paramNames(paramBase + i)
    if oldExists(i) then
      SetVariable(pNameRestore, oldValues(i))
    else
      dim vx as Integer = FindVariableIndex(pNameRestore)
      if vx >= 0 then RemoveVariableAtIndex(vx)
    end if
  next i
end sub

private sub NestBindParamsState(byval params as NestParamsState ptr)
  if params = 0 then exit sub
  if params->paramsBound then return
  if params->pCount <= 0 then
    params->paramsBound = TRUE
    return
  end if
  BindParamsShadow(params->paramNames(), 0, params->args(), 0, params->pCount, params->oldExists(), params->oldValues())
  params->paramsBound = TRUE
end sub

private sub NestUnbindParamsState(byval params as NestParamsState ptr)
  if params = 0 then exit sub
  if params->paramsBound = FALSE then return
  UnbindParamsShadow(params->paramNames(), 0, params->pCount, params->oldExists(), params->oldValues())
  params->paramsBound = FALSE
end sub

private sub NestBindFrameParams(byval frBase as NestFrameBase ptr)
  NestBindParamsState(NestParamsOf(frBase))
end sub

private sub NestPushCounted(byval frBase as NestFrameBase ptr)
  nestStack.Push(frBase)
  if NestKindCountsTowardDepth(frBase->kind) then gSession.nestEvalSlotCount += 1
end sub

'' Tear down a frame already removed from the stack (unbind, UDF name, depths, free concrete).
private sub NestDisposeFrame(byval frBase as NestFrameBase ptr)
  if frBase = 0 then exit sub
  dim kind as Integer = frBase->kind
  NestUnbindParamsState(NestParamsOf(frBase))
  if kind = NEST_KIND_UDF then
    dim uf as NestUdfFrame ptr = cast(NestUdfFrame ptr, frBase)
    if uf->pushedUdfName andalso gSession.udfCallStackSp > 0 then
      gSession.udfCallStackSp -= 1
      uf->pushedUdfName = FALSE
    end if
  end if
  if gSession.boundEvalDepth > 0 andalso (kind = NEST_KIND_UDF orelse kind = NEST_KIND_LAMBDA) then
    gSession.boundEvalDepth -= 1
  end if
  if NestKindCountsTowardDepth(kind) andalso gSession.nestEvalSlotCount > 0 then gSession.nestEvalSlotCount -= 1
  select case kind
  case NEST_KIND_ROOT
    delete cast(NestRootFrame ptr, frBase)
  case NEST_KIND_UDF
    delete cast(NestUdfFrame ptr, frBase)
  case NEST_KIND_LAMBDA
    delete cast(NestLambdaFrame ptr, frBase)
  case NEST_KIND_EXPR
    delete cast(NestExprFrame ptr, frBase)
  case NEST_KIND_HO_CONT
    delete cast(NestHoContFrame ptr, frBase)
  case else
    '' Unknown kind: leak rather than wrong-sized delete.
  end select
end sub

private sub NestClearStack()
  do while nestStack.Depth() > 0
    NestDisposeFrame(cast(NestFrameBase ptr, nestStack.Pop()))
  loop
  gSession.nestEvalSlotCount = 0
  gSession.nestYield = FALSE
  gSession.nestPendingCallOffsetValid = FALSE
end sub

'' Pop a finished HO_CONT, memo its result into the parent (or leave as outResult if stack empty).
private function NestFinishHoAndMemo(byval fr as NestHoContFrame ptr, byref outResult as EvalValue) as Boolean
  outResult = fr->hoFinal
  dim hoWait as Integer = fr->hdr.parentWaitOffset
  dim hoLen as Integer = fr->hdr.fragLen
  nestStack.Pop()
  delete fr
  if nestStack.Depth() > 0 then
    NestMemoStore(NestMemoOf(NestTopBase()), hoWait, hoLen, outResult)
    return TRUE
  end if
  return FALSE
end function

private sub NestSignalYield()
  gSession.nestYield = TRUE
  gSession.parseError = TRUE
end sub

private sub NestFillParamsState(byval params as NestParamsState ptr, paramNames() as string, byval paramBase as Integer, args() as EvalValue, byval argBase as Integer, byval pCount as Integer)
  params->pCount = pCount
  if pCount <= 0 then exit sub
  redim params->paramNames(0 to pCount - 1)
  redim params->args(0 to pCount - 1)
  dim i as Integer
  for i = 0 to pCount - 1
    params->paramNames(i) = paramNames(paramBase + i)
    params->args(i) = args(argBase + i)
  next i
end sub

'' Push NEST_KIND_UDF (caller validated arity/recursion). Increments gSession.boundEvalDepth and yields.
private function NestPushUdfFrame(byref lowNm as String, byref bodyText as String, paramNames() as string, byval paramBase as Integer, args() as EvalValue, byval argBase as Integer, byval pCount as Integer, byval waitOff as Integer, byref detail as String) as Boolean
  if NestCheckEvalDepth(detail) = FALSE then return FALSE
  if gSession.udfCallStackSp >= BoundEvalDepthMaxEffective() orelse gSession.udfCallStackSp >= UDF_CALL_STACK_MAX then
    SetParseErrorById(PARSE_ERR_USER_FUNCTION_CALL_STACK_OVERFLOW)
    return FALSE
  end if
  dim fr as NestUdfFrame ptr = NestNewUdf(bodyText, waitOff)
  fr->identity = lowNm
  NestFillParamsState(@fr->params, paramNames(), paramBase, args(), argBase, pCount)
  gSession.udfCallStack(gSession.udfCallStackSp) = lowNm
  gSession.udfCallStackSp += 1
  fr->pushedUdfName = TRUE
  gSession.boundEvalDepth += 1
  NestPushCounted(@fr->hdr)
  NestSignalYield()
  return TRUE
end function

'' Push NEST_KIND_LAMBDA with suppress/capture flags. Increments gSession.boundEvalDepth and yields.
private function NestPushLambdaFrame(byref bodyText as String, paramNames() as string, byval paramBase as Integer, args() as EvalValue, byval argBase as Integer, byval pCount as Integer, byval waitOff as Integer, byval suppressTailHint as Boolean, byval captureLambdaCol as Boolean) as Boolean
  dim lamErr as String = "lambda"
  if NestCheckEvalDepth(lamErr) = FALSE then return FALSE
  dim fr as NestLambdaFrame ptr = NestNewLambda(bodyText, waitOff)
  fr->suppressTailHint = suppressTailHint
  fr->captureLambdaCol = captureLambdaCol
  NestFillParamsState(@fr->params, paramNames(), paramBase, args(), argBase, pCount)
  gSession.boundEvalDepth += 1
  NestPushCounted(@fr->hdr)
  NestSignalYield()
  return TRUE
end function

'' Push NEST_KIND_EXPR as a flyweight span into an ancestor owned buffer (no string copy).
private function NestTryPushExprSpan(byval startPtr as ZString ptr, byval waitOff as Integer, byval fragLen as Integer, byref detail as String) as Boolean
  if NestCheckNestSlots(detail) = FALSE then return FALSE
  dim fr as NestExprFrame ptr = NestNewExpr(startPtr, waitOff, fragLen)
  NestPushCounted(@fr->hdr)
  NestSignalYield()
  return TRUE
end function

'' Bracket-scan one expression span at depth 0 until ',', ')', ']', or NUL. Advances gSession.pStream; no alloc.
private sub NestAdvanceExprSpan(byref fragLen as Integer)
  dim startPtr as ZString ptr = gSession.pStream
  dim depth as Integer = 0
  do while gSession.pStream[0] <> CHAR_NUL
    dim c as UByte = gSession.pStream[0]
    if c = CHAR_LPAREN orelse c = CHAR_LBRACKET then
      depth += 1
    elseif c = CHAR_RPAREN orelse c = CHAR_RBRACKET then
      if depth = 0 then exit do
      depth -= 1
    elseif c = CHAR_COMMA andalso depth = 0 then
      exit do
    end if
    gSession.pStream += 1
  loop
  fragLen = CInt(gSession.pStream - startPtr)
end sub

'' Nested-expression gateway. On yield, returns a dummy EvalValue; the trampoline
'' memo/reparse supplies the real child result. Call only from parse sites that
'' the trampoline restarts. Leaf / yield-off paths run NestParseFrameBody in place.
private function NestEval() as EvalValue
  dim outV as EvalValue
  ValueSetSmInt(outV, 0)
  '' Syntax-check / non-yield regions keep recursive parse.
  if NestCanYield() = FALSE then
    return NestParseFrameBody()
  end if
  dim frBase as NestFrameBase ptr = NestTopBase()
  dim off as Integer = CInt(gSession.pStream - gSession.exprStart)
  dim memoLen as Integer = 0
  if NestMemoFind(NestMemoOf(frBase), off, outV, memoLen) then
    gSession.pStream = gSession.exprStart + off + memoLen
    return outV
  end if
  dim fragLen as Integer = 0
  dim startPtr as ZString ptr = gSession.pStream
  NestAdvanceExprSpan(fragLen)
  '' Leaf fragments (no call/group/index nesting) keep the current frame; only
  '' real nest cousins need a heap frame. Scan bytes via pointer (not mid()).
  dim needsNest as Boolean = FALSE
  dim si as Integer
  for si = 0 to fragLen - 1
    dim ch as Integer = startPtr[si]
    if ch = CHAR_LPAREN orelse ch = CHAR_LBRACKET then
      needsNest = TRUE
      exit for
    end if
  next si
  if needsNest = FALSE then
    gSession.pStream = startPtr
    return NestParseFrameBody()
  end if
  dim detail as String = ""
  if NestTryPushExprSpan(startPtr, off, fragLen, detail) = FALSE then
    return outV
  end if
  return outV
end function

private function NestRunTrampoline(byref outV as EvalValue) as Boolean
  dim savedStream as ZString ptr = gSession.pStream
  dim savedExprStart as ZString ptr = gSession.exprStart
  dim savedParseError as Boolean = gSession.parseError
  dim savedWasPercentage as Boolean = gSession.wasPercentage
  dim savedBaseCol as Integer = gSession.errorBaseCol
  dim savedRootLoc as Boolean = gSession.rootErrorLocationEnabled
  dim savedSuppress as Boolean = gSession.suppressBareFunctionTailHint

  dim savedDriveKind as Integer = gSession.nestDriveKind
  if gSession.nestDriveKind = NEST_DRIVE_IDLE then gSession.nestDriveKind = NEST_DRIVE_EVAL
  dim evalError as Boolean = FALSE
  dim result as EvalValue
  ValueSetSmInt(result, 0)

  do while nestStack.Depth() > 0
    dim frBase as NestFrameBase ptr = NestTopBase()
    gSession.nestYield = FALSE
    gSession.parseError = FALSE

    '' sortby/filter continuation: drive next element or finalize; no body parse.
    if frBase->kind = NEST_KIND_HO_CONT then
      dim hoFr as NestHoContFrame ptr = cast(NestHoContFrame ptr, frBase)
      if NestHoDrive(hoFr) = FALSE then
        RemapParseErrorToUnaryFuncColumn(hoFr->hoFnArg)
        evalError = TRUE
        NestClearStack()
        exit do
      end if
      if hoFr->hoFinished then
        if NestFinishHoAndMemo(hoFr, result) = FALSE then exit do
      end if
      continue do
    end if

    NestBindFrameParams(frBase)
    '' EXPR flyweight: temp NUL at fragLen so NestParseFrameBody sees an isolated span.
    dim exprTermPtr as ZString ptr = 0
    dim exprSavedTerm as UByte = 0
    dim suppressTail as Boolean = FALSE
    dim captureLamCol as Boolean = FALSE
    if frBase->kind = NEST_KIND_EXPR then
      dim ef as NestExprFrame ptr = cast(NestExprFrame ptr, frBase)
      if ef->bodyBase <> 0 then
        exprTermPtr = ef->bodyBase + frBase->fragLen
        exprSavedTerm = exprTermPtr[0]
        exprTermPtr[0] = CHAR_NUL
        gSession.pStream = ef->bodyBase
      else
        '' Empty flyweight span: never leave pStream NULL (FB StrPtr("") is NULL).
        gSession.pStream = NestStableEmptyZString()
      end if
    elseif frBase->kind = NEST_KIND_ROOT then
      dim rf as NestRootFrame ptr = cast(NestRootFrame ptr, frBase)
      gSession.pStream = StrPtr(rf->bodyText)
      if gSession.pStream = 0 then gSession.pStream = NestStableEmptyZString()
      suppressTail = rf->suppressTailHint
      captureLamCol = rf->captureLambdaCol
    elseif frBase->kind = NEST_KIND_UDF then
      dim uf as NestUdfFrame ptr = cast(NestUdfFrame ptr, frBase)
      gSession.pStream = StrPtr(uf->bodyText)
      if gSession.pStream = 0 then gSession.pStream = NestStableEmptyZString()
    else
      dim lf as NestLambdaFrame ptr = cast(NestLambdaFrame ptr, frBase)
      gSession.pStream = StrPtr(lf->bodyText)
      if gSession.pStream = 0 then gSession.pStream = NestStableEmptyZString()
      suppressTail = lf->suppressTailHint
      captureLamCol = lf->captureLambdaCol
    end if
    gSession.exprStart = gSession.pStream
    '' ROOT keeps the caller's gSession.errorBaseCol (multi-stmt offset); nested bodies are local.
    if frBase->kind = NEST_KIND_ROOT then
      gSession.errorBaseCol = savedBaseCol
      gSession.rootErrorLocationEnabled = savedRootLoc
      if savedRootLoc = FALSE then gSession.rootErrorLocationEnabled = TRUE
    else
      gSession.errorBaseCol = 1
      gSession.rootErrorLocationEnabled = FALSE
    end if
    gSession.wasPercentage = FALSE
    if suppressTail then gSession.suppressBareFunctionTailHint = TRUE
    gSession.nestAllowYield = TRUE
    '' ROOT is the first materialization of user text: keep inline lambda syntax checks.
    '' Nested UDF/lambda/EXPR bodies reparse stored text already validated once.
    dim savedInlineSyn as Boolean = gSession.inlineLambdaSyntaxCheck
    if frBase->kind <> NEST_KIND_ROOT then gSession.inlineLambdaSyntaxCheck = FALSE
    dim bodyOut as EvalValue = NestParseFrameBody()
    gSession.inlineLambdaSyntaxCheck = savedInlineSyn
    gSession.nestAllowYield = FALSE
    if suppressTail then gSession.suppressBareFunctionTailHint = savedSuppress

    if gSession.nestYield then
      '' Restore ancestor byte before switching to the child frame.
      if exprTermPtr <> 0 then exprTermPtr[0] = exprSavedTerm
      '' Keep this frame's param bindings visible to EXPR children; a child UDF/lambda
      '' shadows via NestBindFrameParams and restores on its own unbind.
      continue do
    end if

    SkipSpaces()
    if gSession.parseError = FALSE andalso gSession.pStream[0] = CHAR_SEMICOLON then
      gSession.pStream += 1
      SkipSpaces()
    end if
    if gSession.parseError = FALSE andalso gSession.pStream[0] <> CHAR_NUL then
      if frBase->kind = NEST_KIND_ROOT andalso gSession.nestDriveKind <> NEST_DRIVE_SYNTAX then
        if gSession.pStream[0] = CHAR_COMMA then
          SetParseErrorById(PARSE_ERR_UNEXPECTED_COMMA)
        elseif gSession.pStream[0] = CHAR_RPAREN then
          SetParseErrorById(PARSE_ERR_MISMATCHED_CLOSING_PARENTHESIS)
        else
          SetMismatchedBracketBraceOrUnexpectedToken(asc(gSession.pStream[0]))
        end if
      else
        SetParseErrorById(PARSE_ERR_UNEXPECTED_INPUT)
      end if
    end if
    if exprTermPtr <> 0 then exprTermPtr[0] = exprSavedTerm
    dim bodyErr as Boolean = gSession.parseError
    if captureLamCol then
      if bodyErr then
        gSession.unaryLambdaEvalBodyErrorCol = CurrentParseErrorColumn()
      else
        gSession.unaryLambdaEvalBodyErrorCol = 0
      end if
    end if

    dim waitOff as Integer = frBase->parentWaitOffset
    dim fragLen as Integer = frBase->fragLen
    nestStack.Pop()
    NestDisposeFrame(frBase)
    frBase = 0

    if bodyErr then
      if nestStack.Depth() > 0 then
        dim errParent as NestFrameBase ptr = NestTopBase()
        if errParent->kind = NEST_KIND_HO_CONT then
          RemapParseErrorToUnaryFuncColumn(cast(NestHoContFrame ptr, errParent)->hoFnArg)
        end if
      end if
      evalError = TRUE
      NestClearStack()
      exit do
    end if

    result = bodyOut
    if nestStack.Depth() > 0 then
      dim parent as NestFrameBase ptr = NestTopBase()
      if parent->kind = NEST_KIND_HO_CONT then
        dim parentHo as NestHoContFrame ptr = cast(NestHoContFrame ptr, parent)
        if NestHoAcceptChild(parentHo, result) = FALSE then
          RemapParseErrorToUnaryFuncColumn(parentHo->hoFnArg)
          evalError = TRUE
          NestClearStack()
          exit do
        end if
        if parentHo->hoFinished then
          if NestFinishHoAndMemo(parentHo, result) = FALSE then exit do
        end if
      else
        NestMemoStore(NestMemoOf(parent), waitOff, fragLen, result)
      end if
    else
      exit do
    end if
  loop

  gSession.pStream = savedStream
  gSession.exprStart = savedExprStart
  gSession.errorBaseCol = savedBaseCol
  gSession.rootErrorLocationEnabled = savedRootLoc
  gSession.wasPercentage = savedWasPercentage
  gSession.suppressBareFunctionTailHint = savedSuppress
  gSession.nestDriveKind = savedDriveKind
  gSession.nestYield = FALSE
  if evalError then
    gSession.parseError = TRUE
  else
    gSession.parseError = savedParseError
    outV = result
  end if
  return evalError
end function

'' Bound ROOT trampoline: params + optional suppress/capture flags (UDF/lambda idle entry).
private function NestRunBound(byref bodyText as String, paramNames() as string, byval paramBase as Integer, args() as EvalValue, byval argBase as Integer, byval pCount as Integer, byval suppressTailHint as Boolean, byval captureLambdaCol as Boolean, byref outV as EvalValue) as Boolean
  NestClearStack()
  dim fr as NestRootFrame ptr = NestNewRoot(bodyText, 0, len(bodyText))
  fr->suppressTailHint = suppressTailHint
  fr->captureLambdaCol = captureLambdaCol
  NestFillParamsState(@fr->params, paramNames(), paramBase, args(), argBase, pCount)
  NestPushCounted(@fr->hdr)
  return NestRunTrampoline(outV)
end function

'' Top-level / idle facade: run bodyText on a fresh ROOT trampoline (no params).
private function NestRun(byref bodyText as String, byref outV as EvalValue) as Boolean
  dim emptyParams() as String
  dim emptyArgs() as EvalValue
  return NestRunBound(bodyText, emptyParams(), 0, emptyArgs(), 0, 0, FALSE, FALSE, outV)
end function

'' Evaluate from gSession.pStream through end of gSession.rootInputExpr via NestRun; advance gSession.pStream to end on return.
private function NestRunFromStreamToEnd(byref outV as EvalValue) as Boolean
  SkipSpaces()
  if gSession.pStream = 0 orelse gSession.pStream[0] = CHAR_NUL then
    '' Empty assign/index RHS (``a=``, ``a[0]=``): match C++ unexpected-token, no NULL StrPtr crash.
    SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
    return TRUE
  end if
  '' Map offsets inside the NestRun body copy back onto the root expression column.
  dim rhsStartCol as Integer = CurrentParseErrorColumn()
  dim bodyText as String = *gSession.pStream
  dim savedBase as Integer = gSession.errorBaseCol
  gSession.errorBaseCol = rhsStartCol
  dim runErr as Boolean = NestRun(bodyText, outV)
  gSession.errorBaseCol = savedBase
  dim root0 as ZString ptr = StrPtr(gSession.rootInputExpr)
  if root0 <> 0 then
    gSession.pStream = root0 + len(gSession.rootInputExpr)
  end if
  return runErr
end function

'' Idle trampoline only. Nested callables must NestPushUdfFrame / NestPushLambdaFrame.
private function EvaluateBoundBody(paramNames() as string, byval paramBase as Integer, args() as EvalValue, byval argBase as Integer, byval pCount as Integer, byref bodyText as string, byval suppressTailHint as Boolean, byval captureLambdaCol as Boolean, byref outV as EvalValue) as Boolean
  return NestRunBound(bodyText, paramNames(), paramBase, args(), argBase, pCount, suppressTailHint, captureLambdaCol, outV)
end function

private function EvaluateUserFunction(byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  dim idx as Integer = FindFunctionIndex(fnName)
  if idx < 0 then return FALSE

  dim pCount as Integer = 0
  if ubound(userFunctions(idx).params) >= lbound(userFunctions(idx).params) then
    pCount = ubound(userFunctions(idx).params) - lbound(userFunctions(idx).params) + 1
  end if
  dim aCount as Integer = 0
  if ubound(args) >= lbound(args) then
    aCount = ubound(args) - lbound(args) + 1
  end if
  if pCount <> aCount then
    SetExactArgCountError(fnName, pCount, aCount)
    return TRUE
  end if

  if NestCheckEvalDepth(fnName) = FALSE then return TRUE

  dim lowNm as String = lcase(fnName)
  dim si as Integer
  for si = 0 to gSession.udfCallStackSp - 1
    if gSession.udfCallStack(si) = lowNm then
      SetRecursiveUserFunctionCallError(fnName)
      return TRUE
    end if
  next si
  if gSession.udfCallStackSp >= BoundEvalDepthMaxEffective() orelse gSession.udfCallStackSp >= UDF_CALL_STACK_MAX then
    SetParseErrorById(PARSE_ERR_USER_FUNCTION_CALL_STACK_OVERFLOW)
    return TRUE
  end if

  if NestCanYield() then
    dim waitOff as Integer = NestTakeCallWaitOffset()
    if NestTryResumeMemoAt(waitOff, outV) then return TRUE
    if NestPushUdfFrame(lowNm, userFunctions(idx).expr, userFunctions(idx).params(), lbound(userFunctions(idx).params), args(), lbound(args), pCount, waitOff, fnName) = FALSE then
      return TRUE
    end if
    return TRUE
  end if

  '' Idle: ROOT trampoline for this body (logical call depth via gSession.boundEvalDepth).
  gSession.udfCallStack(gSession.udfCallStackSp) = lowNm
  gSession.udfCallStackSp += 1
  gSession.boundEvalDepth += 1
  dim evalError as Boolean = EvaluateBoundBody(userFunctions(idx).params(), 0, args(), 0, pCount, userFunctions(idx).expr, FALSE, FALSE, outV)
  gSession.boundEvalDepth -= 1
  gSession.udfCallStackSp -= 1
  if evalError then gSession.parseError = TRUE
  return TRUE
end function

private function EvaluateInlineLambda(fnParams() as string, byref lambdaBodyTxt as string, args() as EvalValue, byref outV as EvalValue) as Boolean
  dim pCount as Integer = 0
  if ubound(fnParams) >= lbound(fnParams) then pCount = ubound(fnParams) - lbound(fnParams) + 1
  dim aCount as Integer = 0
  if ubound(args) >= lbound(args) then aCount = ubound(args) - lbound(args) + 1
  dim lamErrName as string = "lambda"
  if pCount <> aCount then
    SetExactArgCountError(lamErrName, pCount, aCount)
    return TRUE
  end if
  if InlineLambdaBodyIsEffectivelyEmpty(lambdaBodyTxt) then
    SetFunctionBodyIsEmptyError()
    return TRUE
  end if

  if NestCheckEvalDepth(lamErrName) = FALSE then return TRUE

  if NestCanYield() then
    dim waitOff as Integer = NestTakeCallWaitOffset()
    if NestTryResumeMemoAt(waitOff, outV) then return TRUE
    if NestPushLambdaFrame(lambdaBodyTxt, fnParams(), lbound(fnParams), args(), lbound(args), pCount, waitOff, TRUE, TRUE) = FALSE then
      return TRUE
    end if
    return TRUE
  end if

  '' Idle ROOT trampoline (sortby/filter HO normally NestPushLambdaFrame instead).
  gSession.boundEvalDepth += 1
  dim evalError as Boolean = EvaluateBoundBody(fnParams(), lbound(fnParams), args(), lbound(args), pCount, lambdaBodyTxt, TRUE, TRUE, outV)
  gSession.boundEvalDepth -= 1
  if evalError then gSession.parseError = TRUE
  return TRUE
end function

private function ClampScalarValue(byref sv as ScalarValue, byref minSv as ScalarValue, byref maxSv as ScalarValue) as ScalarValue
  dim v as SmFloat = ScalarNumericReal(sv)
  dim minS as SmFloat = minSv.scalar
  dim maxS as SmFloat = maxSv.scalar

  if IsNaNValue(v) then
    if IsNaNValue(minS) = FALSE then return minSv
    return sv
  end if

  if (IsNaNValue(minS) = FALSE) andalso CmpRealScalars(sv, minSv) <= 0 then return minSv
  if (IsNaNValue(maxS) = FALSE) andalso CmpRealScalars(sv, maxSv) > 0 then return maxSv
  if IsNaNValue(maxS) andalso (IsNaNValue(minS) = FALSE) andalso CmpRealScalars(sv, minSv) > 0 then
    dim nanOut as EvalValue
    ValueSetScalar(nanOut, MakeNaN())
    return nanOut.scalarValue
  end if
  return sv
end function

private function ApplyClampScalar(byref sv as ScalarValue, byref minSv as ScalarValue, byref maxSv as ScalarValue, byref outV as EvalValue) as Boolean
  dim resultSv as ScalarValue = ClampScalarValue(sv, minSv, maxSv)
  EvalScalarFromScalarValue(resultSv, outV)
  return TRUE
end function

private function MapClampOverValue(byref valueV as EvalValue, byref minSv as ScalarValue, byref maxSv as ScalarValue, byref outV as EvalValue) as Boolean
  if valueV.kind = VK_SCALAR then
    return ApplyClampScalar(valueV.scalarValue, minSv, maxSv, outV)
  end if
  if ubound(valueV.arr) < lbound(valueV.arr) then
    ValueInitArrayLike(outV, lbound(valueV.arr), ubound(valueV.arr))
    return TRUE
  end if
  ValueInitArrayLike(outV, lbound(valueV.arr), ubound(valueV.arr))
  dim i as Integer
  for i = lbound(valueV.arr) to ubound(valueV.arr)
    dim r as EvalValue
    if ApplyClampScalar(valueV.arr(i), minSv, maxSv, r) = FALSE then return FALSE
    ValueSetArrayElemFromScalar(outV, i, r)
  next i
  return TRUE
end function

private function ApplyClamp(byref valueV as EvalValue, byref minV as EvalValue, byref maxV as EvalValue, byref outV as EvalValue) as Boolean
  if Parser_SupportComplexNumbers then
    if EvalValueHasNonzeroImaginary(valueV) orelse EvalValueHasNonzeroImaginary(minV) orelse EvalValueHasNonzeroImaginary(maxV) then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return FALSE
    end if
  end if
  if minV.kind <> VK_SCALAR orelse maxV.kind <> VK_SCALAR then return FALSE
  return MapClampOverValue(valueV, minV.scalarValue, maxV.scalarValue, outV)
end function

private function GcdSmUInt(byval a as SmUInt, byval b as SmUInt) as SmUInt
  dim x as SmUInt = a
  dim y as SmUInt = b
  while y <> SmCUInt(0)
    dim t as SmUInt = x mod y
    x = y
    y = t
  wend
  return x
end function

private function GcdSmInt(byval a as SmInt, byval b as SmInt) as SmInt
  return SmCInt(GcdSmUInt(SmCUInt(abs(a)), SmCUInt(abs(b))))
end function

private sub ScalarClearCartesianRenderExact(byref sv as ScalarValue)
  sv.flags = sv.flags and not (SVF_RENDER_RATIONAL or SVF_IMAG_RENDER_RATIONAL)
  ScalarSetExactSmUIntValid(sv, FALSE)
  ScalarSetImagExactSmUIntValid(sv, FALSE)
end sub

private sub ScalarApplyExactSmIntPart(byref sv as ScalarValue, byval imagPart as Boolean, byval n as SmInt)
  if imagPart then
    sv.imagExactInt = n
    ScalarSetImagExactSmIntValid(sv, TRUE)
    ScalarSetImagExactSmUIntValid(sv, FALSE)
    sv.flags = sv.flags and not SVF_IMAG_RENDER_RATIONAL
  else
    sv.exactInt = n
    ScalarSetExactSmIntValid(sv, TRUE)
    ScalarSetExactSmUIntValid(sv, FALSE)
    sv.flags = sv.flags and not SVF_RENDER_RATIONAL
  end if
end sub

private sub ScalarApplyReducedRationalPart(byref sv as ScalarValue, byval imagPart as Boolean, byval num as SmInt, byval den as SmUInt)
  dim n as SmInt = num
  dim d as SmUInt = den
  dim g as SmInt = GcdSmInt(abs(n), SmCInt(d))
  if g > 0 then
    n = n \ g
    d = SmCUInt(SmCInt(d) \ g)
  end if
  if imagPart then
    sv.imagExactInt = n
    ScalarSetImagExactSmIntValid(sv, TRUE)
    if d = SmCUInt(1) then
      ScalarSetImagExactSmUIntValid(sv, FALSE)
      sv.flags = sv.flags and not SVF_IMAG_RENDER_RATIONAL
    else
      sv.imagExactUInt = d
      ScalarSetImagExactSmUIntValid(sv, TRUE)
      sv.flags = sv.flags or SVF_IMAG_RENDER_RATIONAL
    end if
  else
    sv.exactInt = n
    ScalarSetExactSmIntValid(sv, TRUE)
    if d = SmCUInt(1) then
      ScalarSetExactSmUIntValid(sv, FALSE)
      sv.flags = sv.flags and not SVF_RENDER_RATIONAL
    else
      sv.exactUInt = d
      ScalarSetExactSmUIntValid(sv, TRUE)
      sv.flags = sv.flags or SVF_RENDER_RATIONAL
    end if
  end if
end sub

private sub RawCartesianAssignReducedRational(byval num as SmInt, byval den as SmUInt, byref outC as RawCartesianScalar)
  dim n as SmInt = num
  dim d as SmUInt = den
  dim g as SmInt = GcdSmInt(abs(n), SmCInt(d))
  if g > 0 then
    n = n \ g
    d = SmCUInt(SmCInt(d) \ g)
  end if
  if d = SmCUInt(1) then
    outC.kind = RSK_SMINT
    outC.intValue = n
  else
    outC.kind = RSK_RATIONAL
    outC.ratNum = n
    outC.ratDen = d
  end if
end sub


private function TryLcmSmUInt(byval a as SmUInt, byval b as SmUInt, byref outL as SmUInt) as Boolean
  if a = SmCUInt(0) orelse b = SmCUInt(0) then
    outL = SmCUInt(0)
    return TRUE
  end if
  dim g as SmUInt = GcdSmUInt(a, b)
  dim a1 as SmUInt = a \ g
  if a1 > (SM_UINT_MAX \ b) then return FALSE
  outL = a1 * b
  return TRUE
end function

private function TryGetExactNonNegativeSmUIntPair(byref aV as EvalValue, byref bV as EvalValue, byref aU as SmUInt, byref bU as SmUInt) as Boolean
  if aV.kind <> VK_SCALAR orelse bV.kind <> VK_SCALAR then return FALSE
  return TryGetExactNonNegativeSmUIntScalar(aV.scalarValue, aU) andalso TryGetExactNonNegativeSmUIntScalar(bV.scalarValue, bU)
end function

'' Returns 0 = ok, 1 = operands not exact integers. gcd(0,0) and lcm(0,0) are 0.
'' An SmUInt lcm that does not fit stays a float success, not an error.
private function TryApplyGcdLcmScalarPair(byref aV as EvalValue, byref bV as EvalValue, byval doLcm as Boolean, byref outV as EvalValue) as Integer
  dim aU as SmUInt, bU as SmUInt
  if TryGetExactNonNegativeSmUIntPair(aV, bV, aU, bU) then
    if aU = SmCUInt(0) andalso bU = SmCUInt(0) then
      ValueSetSmInt(outV, 0)
      return 0
    end if
    dim gU as SmUInt = GcdSmUInt(aU, bU)
    if doLcm = FALSE then
      ValueSetSmUInt(outV, gU)
      return 0
    end if
    dim lU as SmUInt
    if TryLcmSmUInt(aU, bU, lU) = FALSE then
      dim g as SmUInt = GcdSmUInt(aU, bU)
      ValueSetScalar(outV, SmCFloat(aU \ g) * SmCFloat(bU))
      return 0
    end if
    ValueSetSmUInt(outV, lU)
    return 0
  end if
  if aV.kind <> VK_SCALAR orelse bV.kind <> VK_SCALAR then return 1
  dim aNeg as Boolean, bNeg as Boolean
  if TryGetExactSignMagnitudeScalar(aV.scalarValue, aNeg, aU) = FALSE then return 1
  if TryGetExactSignMagnitudeScalar(bV.scalarValue, bNeg, bU) = FALSE then return 1
  if aU = SmCUInt(0) andalso bU = SmCUInt(0) then
    ValueSetSmInt(outV, 0)
    return 0
  end if
  if doLcm = FALSE then
    ValueSetSmUIntPreferSmInt(outV, GcdSmUInt(aU, bU))
    return 0
  end if
  dim lU as SmUInt
  if TryLcmSmUInt(aU, bU, lU) = FALSE then
    dim g as SmUInt = GcdSmUInt(aU, bU)
    ValueSetScalar(outV, SmCFloat(aU \ g) * SmCFloat(bU))
    return 0
  end if
  ValueSetSmUIntPreferSmInt(outV, lU)
  return 0
end function

private function TryComputeNprSmUInt(byval n as SmUInt, byval r as SmUInt, byref outV as SmUInt) as Boolean
  if r > n then return FALSE
  dim acc as SmUInt = SmCUInt(1)
  dim i as SmUInt = SmCUInt(0)
  while i < r
    if TryMulSmUIntChecked(acc, n - i, acc) = FALSE then return FALSE
    i += SmCUInt(1)
  wend
  outV = acc
  return TRUE
end function

private function TryComputeNcrSmUInt(byval n as SmUInt, byval r as SmUInt, byref outV as SmUInt) as Boolean
  if r > n then return FALSE
  dim rEff as SmUInt = r
  if (n - rEff) < rEff then rEff = (n - rEff)
  dim acc as SmUInt = SmCUInt(1)
  dim i as SmUInt = SmCUInt(1)
  while i <= rEff
    dim num as SmUInt = (n - rEff) + i
    dim den as SmUInt = i
    dim g1 as SmUInt = GcdSmUInt(num, den)
    num \= g1
    den \= g1
    dim g2 as SmUInt = GcdSmUInt(acc, den)
    acc \= g2
    den \= g2
    if den <> SmCUInt(1) then return FALSE
    if TryMulSmUIntChecked(acc, num, acc) = FALSE then return FALSE
    i += SmCUInt(1)
  wend
  outV = acc
  return TRUE
end function

#if SM_FLOAT_MANT_DIGITS = 53
'' SM_FIXED_WIDTH_BEGIN: exact product for IEEE binary64 (53-bit mantissa) using 64-bit integer arithmetic.
'' Fixed widths on purpose; compiled only when SmFloat has a 53-bit mantissa (see DdMulExact).
private function BitLengthU64(byval x as ULongInt) as Integer
  dim n as Integer = 0
  if (x shr 32) <> 0ull then n += 32: x = x shr 32
  if (x shr 16) <> 0ull then n += 16: x = x shr 16
  if (x shr 8) <> 0ull then n += 8: x = x shr 8
  if (x shr 4) <> 0ull then n += 4: x = x shr 4
  if (x shr 2) <> 0ull then n += 2: x = x shr 2
  if (x shr 1) <> 0ull then n += 2 else if x <> 0ull then n += 1
  return n
end function
'' SM_FIXED_WIDTH_END
#endif

private sub DdTwoSum(byval a as SmFloat, byval b as SmFloat, byref hi as SmFloat, byref lo as SmFloat)
  hi = a + b
  dim bb as SmFloat = hi - a
  lo = (a - (hi - bb)) + (b - bb)
end sub

#if SM_FLOAT_MANT_DIGITS = 53
'' SM_FIXED_WIDTH_BEGIN
private sub DdMulExactBinary64(byval a as Double, byval b as Double, byref hi as Double, byref lo as Double)
  if a = 0.0 then
    hi = 0.0
    lo = 0.0
    exit sub
  end if
  if b = 0.0 then
    hi = 0.0
    lo = 0.0
    exit sub
  end if
  if IsNonFiniteValue(a) orelse IsNonFiniteValue(b) then
    hi = a * b
    lo = 0.0
    exit sub
  end if
  dim signV as Double = iif(a < 0.0, -1.0, 1.0) * iif(b < 0.0, -1.0, 1.0)
  dim ea as Long, eb as Long
  dim af as Double = libc_frexp(abs(a), ea)
  dim bf as Double = libc_frexp(abs(b), eb)
  dim ai as ULongInt = CULngInt(libc_ldexp(af, 53))
  dim bi as ULongInt = CULngInt(libc_ldexp(bf, 53))
  dim a0 as ULongInt = ai and &hFFFFFFFF
  dim a1 as ULongInt = ai shr 32
  dim b0 as ULongInt = bi and &hFFFFFFFF
  dim b1 as ULongInt = bi shr 32
  dim p00 as ULongInt = a0 * b0
  dim p01 as ULongInt = a0 * b1
  dim p10 as ULongInt = a1 * b0
  dim p11 as ULongInt = a1 * b1
  dim midU as ULongInt = (p00 shr 32) + (p01 and &hFFFFFFFF) + (p10 and &hFFFFFFFF)
  dim plo as ULongInt = (p00 and &hFFFFFFFF) or ((midU and &hFFFFFFFF) shl 32)
  dim phi as ULongInt = p11 + (p01 shr 32) + (p10 shr 32) + (midU shr 32)
  dim bits as Integer
  if phi <> 0ull then bits = BitLengthU64(phi) + 64 else bits = BitLengthU64(plo)
  dim shift as Integer = iif(bits > 53, bits - 53, 0)
  dim top as ULongInt
  if shift = 0 then
    top = plo
  else
    top = (plo shr shift) or (phi shl (64 - shift))
  end if
  if shift > 0 then
    dim roundBit as Boolean = (((plo shr (shift - 1)) and 1ull) <> 0ull)
    dim stickyMask as ULongInt = (1ull shl (shift - 1)) - 1ull
    dim sticky as Boolean = FALSE
    if shift > 1 then sticky = ((plo and stickyMask) <> 0ull)
    dim topOdd as Boolean = ((top and 1ull) <> 0ull)
    if roundBit andalso (sticky or topOdd) then
      top += 1ull
      if top = (1ull shl 53) then
        top shr= 1
        shift += 1
      end if
    end if
  end if
  dim subLo as ULongInt = top shl shift
  dim subHi as ULongInt
  if shift = 0 then subHi = 0ull else subHi = top shr (64 - shift)
  dim remLo as ULongInt = plo - subLo
  dim borrow as ULongInt = iif(plo < subLo, 1ull, 0ull)
  dim remHi as ULongInt = phi - subHi - borrow
  dim remS as LongInt = 0
  if remHi = 0ull then
    remS = CLngInt(remLo)
  elseif remLo <> 0ull then
    remS = -CLngInt((not remLo) + 1ull)
  end if
  dim ex as Long = ea + eb - 106 + shift
  hi = libc_ldexp(signV * CDbl(top), ex)
  if remS = 0 then
    lo = 0.0
  else
    lo = libc_ldexp(signV * CDbl(remS), ex - shift)
  end if
end sub
'' SM_FIXED_WIDTH_END
#endif

'' Exact product for any binary SmFloat (Veltkamp split + Dekker two-product): hi = RN(a*b), hi + lo = a*b.
'' Needs strict IEEE rounding of every operation (no extended-precision intermediates).
private sub DdMulExactDekker(byval a as SmFloat, byval b as SmFloat, byref hi as SmFloat, byref lo as SmFloat)
  hi = a * b
  lo = 0.0
  if a = 0.0 then exit sub
  if b = 0.0 then exit sub
  if IsNonFiniteValue(a) orelse IsNonFiniteValue(b) orelse IsNonFiniteValue(hi) then exit sub
  const splitFactor as SmFloat = 2.0 ^ ((SM_FLOAT_MANT_DIGITS + 1) \ 2) + 1.0
  dim ca as SmFloat = splitFactor * a
  dim cb as SmFloat = splitFactor * b
  if IsNonFiniteValue(ca) orelse IsNonFiniteValue(cb) then exit sub
  dim ah as SmFloat = ca - (ca - a)
  dim al as SmFloat = a - ah
  dim bh as SmFloat = cb - (cb - b)
  dim bl as SmFloat = b - bh
  dim errV as SmFloat = (((ah * bh - hi) + ah * bl) + al * bh) + al * bl
  if IsNonFiniteValue(errV) = FALSE then lo = errV
end sub

private sub DdMulExact(byval a as SmFloat, byval b as SmFloat, byref hi as SmFloat, byref lo as SmFloat)
#if SM_FLOAT_MANT_DIGITS = 53
  DdMulExactBinary64(a, b, hi, lo)
#else
  DdMulExactDekker(a, b, hi, lo)
#endif
end sub

private sub DdScale(byref hi as SmFloat, byref lo as SmFloat, byval b as SmFloat)
  dim p1 as SmFloat, p0 as SmFloat
  DdMulExact(hi, b, p1, p0)
  if IsNonFiniteValue(p1) then
    hi = p1
    lo = 0.0
    exit sub
  end if
  dim q1 as SmFloat, q0 as SmFloat
  DdMulExact(lo, b, q1, q0)
  dim s1 as SmFloat, s0 as SmFloat
  DdTwoSum(p0, q1, s1, s0)
  dim t1 as SmFloat, t0 as SmFloat
  DdTwoSum(s1, q0, t1, t0)
  s0 = s0 + t0
  dim r1 as SmFloat, r0 as SmFloat
  DdTwoSum(p1, t1, r1, r0)
  r0 = r0 + s0
  DdTwoSum(r1, r0, hi, lo)
end sub

private sub DdDiv(byref hi as SmFloat, byref lo as SmFloat, byval b as SmFloat)
  dim qhi as SmFloat = hi / b
  dim p1 as SmFloat, p0 as SmFloat
  DdMulExact(qhi, b, p1, p0)
  dim remn as SmFloat = ((hi - p1) - p0) + lo
  DdTwoSum(qhi, remn / b, hi, lo)
end sub

private function NprProductFloat(byval n as SmFloat, byval r as SmUInt) as SmFloat
  dim hi as SmFloat = 1.0
  dim lo as SmFloat = 0.0
  dim i as SmUInt = SmCUInt(0)
  while i < r
    DdScale(hi, lo, n - SmCFloat(i))
    if IsNonFiniteValue(hi) then return hi
    i += SmCUInt(1)
  wend
  return hi
end function

private function NcrProductFloat(byval n as SmFloat, byval r as SmUInt) as SmFloat
  dim hi as SmFloat = 1.0
  dim lo as SmFloat = 0.0
  dim rd as SmFloat = SmCFloat(r)
  dim i as SmUInt = SmCUInt(1)
  while i <= r
    dim factor as SmFloat = n - rd + SmCFloat(i)
    dim eh as Long, ef as Long
    LibFrexp(hi, eh)
    LibFrexp(factor, ef)
    dim scale as Long = 0
    if eh + ef > SM_FLOAT_MAX_EXP2 - 44 then
      scale = eh + ef - (SM_FLOAT_MAX_EXP2 - 124)
      hi = LibLdexp(hi, -scale)
      lo = LibLdexp(lo, -scale)
    end if
    DdScale(hi, lo, factor)
    if IsNonFiniteValue(hi) then return hi
    DdDiv(hi, lo, SmCFloat(i))
    if scale <> 0 then
      hi = LibLdexp(hi, scale)
      lo = LibLdexp(lo, scale)
    end if
    if IsNonFiniteValue(hi) then return hi
    i += SmCUInt(1)
  wend
  return hi
end function

private function TryApplyNcrNpr(byref nV as EvalValue, byref rV as EvalValue, byval doPerm as Boolean, byref outV as EvalValue) as Boolean
  if nV.kind <> VK_SCALAR orelse rV.kind <> VK_SCALAR then return FALSE
  dim nNeg as Boolean, rNeg as Boolean
  dim n as SmUInt, r as SmUInt
  if TryGetExactSignMagnitudeScalar(nV.scalarValue, nNeg, n) = FALSE then return FALSE
  if TryGetExactSignMagnitudeScalar(rV.scalarValue, rNeg, r) = FALSE then return FALSE
  if rNeg then return FALSE
  if r = SmCUInt(0) then
    ValueSetSmInt(outV, 1)
    return TRUE
  end if
  if nNeg = FALSE andalso r > n then
    ValueSetSmInt(outV, 0)
    return TRUE
  end if
  if nNeg = FALSE then
    dim exact as SmUInt
    dim exactOk as Boolean
    if doPerm then
      exactOk = TryComputeNprSmUInt(n, r, exact)
    else
      exactOk = TryComputeNcrSmUInt(n, r, exact)
    end if
    if exactOk then
      ValueSetSmUIntPreferSmInt(outV, exact)
      return TRUE
    end if
    if doPerm then
      ValueSetScalar(outV, NprProductFloat(SmCFloat(n), r))
    else
      dim rEff as SmUInt = r
      if (n - r) < rEff then rEff = n - r
      ValueSetScalar(outV, NcrProductFloat(SmCFloat(n), rEff))
    end if
    return TRUE
  end if
  if doPerm then
    if n <= SM_INT_MAX_U then
      dim accI as SmInt = 1
      dim term as SmInt = -SmCInt(n)
      dim exactI as Boolean = TRUE
      dim i as SmUInt = SmCUInt(0)
      while i < r
        if TryMulSmInt(accI, term, accI) = FALSE then
          exactI = FALSE
          exit while
        end if
        if i + SmCUInt(1) = r then exit while
        if term = SM_INT_MIN then
          exactI = FALSE
          exit while
        end if
        term -= 1
        i += SmCUInt(1)
      wend
      if exactI then
        ValueSetSmInt(outV, accI)
        return TRUE
      end if
    end if
    ValueSetScalar(outV, NprProductFloat(-SmCFloat(n), r))
    return TRUE
  end if
  if r <= (SM_UINT_MAX - n) then
    dim top as SmUInt = n + r - SmCUInt(1)
    dim comb as SmUInt
    if TryComputeNcrSmUInt(top, r, comb) then
      if (r and SmCUInt(1)) = SmCUInt(0) then
        ValueSetSmUIntPreferSmInt(outV, comb)
      elseif comb <= SM_INT_MAX_U then
        ValueSetSmInt(outV, -SmCInt(comb))
      else
        ValueSetScalar(outV, -SmCFloat(comb))
      end if
      return TRUE
    end if
  end if
  ValueSetScalar(outV, NcrProductFloat(-SmCFloat(n), r))
  return TRUE
end function

'' Per-pair status for gcd/lcm/ncr/npr broadcast: 0 ok, 1 integer operands, 2 numeric/domain, 3 shape mismatch.
private function ApplyIntegerBuiltinPair(byval fnId as Integer, byref aV as EvalValue, byref bV as EvalValue, byref outV as EvalValue) as Integer
  if (fnId = FUNC_GCD) orelse (fnId = FUNC_LCM) then
    return TryApplyGcdLcmScalarPair(aV, bV, (fnId = FUNC_LCM), outV)
  end if
  if TryApplyNcrNpr(aV, bV, (fnId = FUNC_NPR), outV) then return 0
  return 2
end function

private function MapBinaryEvalValueIntegerBuiltinArrayScalar(byval fnId as Integer, byref arrV as EvalValue, byref scalarV as EvalValue, byval scalarOnLeft as Boolean, byref outV as EvalValue, byref status as Integer) as Boolean
  dim i as Integer
  ValueInitArrayLike(outV, lbound(arrV.arr), ubound(arrV.arr))
  for i = lbound(arrV.arr) to ubound(arrV.arr)
    dim elem as EvalValue, r as EvalValue
    ValueGetArrayElemAsScalar(arrV, i, elem)
    if scalarOnLeft then
      status = ApplyIntegerBuiltinPair(fnId, scalarV, elem, r)
    else
      status = ApplyIntegerBuiltinPair(fnId, elem, scalarV, r)
    end if
    if status <> 0 then return FALSE
    ValueSetArrayElemFromScalar(outV, i, r)
  next i
  return TRUE
end function

private function MapBinaryEvalValueIntegerBuiltin(byval fnId as Integer, byref leftV as EvalValue, byref rightV as EvalValue, byref outV as EvalValue, byref status as Integer) as Boolean
  status = 0
  if leftV.kind = VK_SCALAR andalso rightV.kind = VK_SCALAR then
    status = ApplyIntegerBuiltinPair(fnId, leftV, rightV, outV)
    return (status = 0)
  end if
  if leftV.kind = VK_ARRAY andalso rightV.kind = VK_ARRAY then
    if ValueArrayLen(leftV) <> ValueArrayLen(rightV) then
      status = 3
      return FALSE
    end if
    dim i as Integer
    ValueInitArrayLike(outV, lbound(leftV.arr), ubound(leftV.arr))
    for i = lbound(leftV.arr) to ubound(leftV.arr)
      dim aElem as EvalValue, bElem as EvalValue, r as EvalValue
      ValueGetArrayElemAsScalar(leftV, i, aElem)
      ValueGetArrayElemAsScalar(rightV, i, bElem)
      status = ApplyIntegerBuiltinPair(fnId, aElem, bElem, r)
      if status <> 0 then return FALSE
      ValueSetArrayElemFromScalar(outV, i, r)
    next i
    return TRUE
  end if
  if leftV.kind = VK_ARRAY then
    return MapBinaryEvalValueIntegerBuiltinArrayScalar(fnId, leftV, rightV, FALSE, outV, status)
  end if
  return MapBinaryEvalValueIntegerBuiltinArrayScalar(fnId, rightV, leftV, TRUE, outV, status)
end function

private function TryApplyScalarBinaryIntegerBuiltin(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if (fnId <> FUNC_GCD) andalso (fnId <> FUNC_LCM) andalso (fnId <> FUNC_NCR) andalso (fnId <> FUNC_NPR) then return FALSE
  if Parser_SupportComplexNumbers then
    if CallArgsInvolveComplex(args()) then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
    end if
  end if
  dim pairStatus as Integer = 0
  if MapBinaryEvalValueIntegerBuiltin(fnId, args(0), args(1), outV, pairStatus) = FALSE then
    SetBinaryBuiltinBroadcastFailure(fnName, args(0), args(1), pairStatus)
  end if
  return TRUE
end function

'' When TRUE, outN is the nearest integer quotient x/x_mult (same N used in the tolerance test).
'' The residual is fma(-n, x_mult, x): q - round(q) loses a fraction once ulp(q) exceeds the tolerance.
'' Half an ulp of |n|*|x_mult| is at most |n|*epsilon*|x_mult|/2. Above that the 1e-9 cap cannot
'' prove the multiple (for pi/2, |n| >= 9007200).
private function TryMultipleQuotient(byval x as SmFloat, byval x_mult as SmFloat, byref outN as SmFloat) as Boolean
  if x_mult = 0.0 then return FALSE
  dim q as SmFloat = x / x_mult
  if IsNonFiniteValue(q) then return FALSE
  dim n as SmFloat = round(q)
  ' Tiny |x| is not a multiple (sin(1e-10) stays 1e-10); the rest must agree to a few ulps of N, which covers
  ' pi, rad(180), N*pi but not decimal approximations such as 3.14159265359.
  if n = 0.0 then return FALSE
  dim tolQ as SmFloat = 16.0 * SM_FLOAT_EPSILON * abs(n)
  if tolQ > SM_TOL_LOST6 then tolQ = SM_TOL_LOST6
  dim resid as SmFloat = LibFma(-n, x_mult, x)
  if IsNonFiniteValue(resid) then return FALSE
  if abs(resid) > tolQ * abs(x_mult) then return FALSE
  if abs(n) * (SM_FLOAT_EPSILON * 0.5) > tolQ then return FALSE
  outN = n
  return TRUE
end function

'' True when x is within tolerance of N*x_mult for integer N (quotient test; avoids x-n*m cancellation on large |x|).
private function IsMultipleOf(byval x as SmFloat, byval x_mult as SmFloat) as Boolean
  dim n as SmFloat
  return TryMultipleQuotient(x, x_mult, n)
end function

'' k = round(x / (pi/2)) when x is a multiple of pi/2; FALSE if not or |k| is out of trig range.
private function TryTrigHalfPiQuotient(byval x as SmFloat, byref outK as SmInt) as Boolean
  dim q as SmFloat
  if TryMultipleQuotient(x, FB_HALF_PI_VAL, q) = FALSE then return FALSE
  if IsNonFiniteValue(q) then return FALSE
  if abs(q) >= SM_MAX_EXACT_INT_FROM_FLOAT then return FALSE
  outK = SmCInt(q)
  return TRUE
end function

'' k = round(x / (pi/4)) when x is a multiple of pi/4; FALSE if not or |k| is out of trig range.
private function TryTrigQuarterPiQuotient(byval x as SmFloat, byref outK as SmInt) as Boolean
  dim q as SmFloat
  if TryMultipleQuotient(x, FB_QUARTER_PI_VAL, q) = FALSE then return FALSE
  if IsNonFiniteValue(q) then return FALSE
  if abs(q) >= SM_MAX_EXACT_INT_FROM_FLOAT then return FALSE
  outK = SmCInt(q)
  return TRUE
end function

private function CalcSin(byval x as SmFloat) as SmFloat
  if x = 0.0 then return 0.0
  if IsNonFiniteValue(x) then return LibSin(x)
  if IsMultipleOf(x, FB_PI_VAL) then return 0.0
  dim k as SmInt
  if TryTrigHalfPiQuotient(x, k) then
    dim r as SmInt = k mod 4
    if r < 0 then r += 4
    if r = 1 then return 1.0
    if r = 3 then return -1.0
    return 0.0
  end if
  return LibSin(x)
end function

private function CalcCos(byval x as SmFloat) as SmFloat
  if IsNonFiniteValue(x) then return LibCos(x)
  ' Mirror sin's half-pi snap: multiples of pi/2 map to exact 0, +-1 (cos(n*pi) = (-1)^n).
  dim k as SmInt
  if TryTrigHalfPiQuotient(x, k) then
    dim r as SmInt = k mod 4
    if r < 0 then r += 4
    if r = 0 then return 1.0
    if r = 2 then return -1.0
    return 0.0
  end if
  return LibCos(x)
end function

private function CalcTan(byval x as SmFloat) as SmFloat
  if x = 0.0 then return 0.0
  if IsNonFiniteValue(x) then return LibTan(x)
  if IsMultipleOf(x, FB_PI_VAL) then return 0.0
  dim k as SmInt
  if TryTrigHalfPiQuotient(x, k) andalso (k mod 2) <> 0 then
    if k > 0 then return 1.0/0.0
    return -1.0/0.0
  end if
  if TryTrigQuarterPiQuotient(x, k) andalso (k mod 2) <> 0 then
    dim r as SmInt = k mod 4
    if r < 0 then r += 4
    if r = 1 then return 1.0
    if r = 3 then return -1.0
  end if
  return LibTan(x)
end function

private function CalcAtan2(byval y as SmFloat, byval x as SmFloat) as SmFloat
  if x > 0 then return atn(y / x)
  if x < 0 then
    if y >= 0 then
      return atn(y / x) + FB_PI_VAL
    else
      return atn(y / x) - FB_PI_VAL
    end if
  end if
  if y > 0 then return FB_PI_VAL / 2.0
  if y < 0 then return -FB_PI_VAL / 2.0
  return 0
end function

private function CalcHypot(byval x as SmFloat, byval y as SmFloat) as SmFloat
  dim ax as SmFloat = abs(x)
  dim ay as SmFloat = abs(y)
  if ax < ay then swap ax, ay
  if ay = 0.0 orelse IsNonFiniteValue(ax) then return ax + ay
  '' Squares stay in range here; outside it scale by the larger part to avoid overflow/underflow.
  if ax <= SM_HYPOT_DIRECT_MAX andalso ay >= SM_HYPOT_DIRECT_MIN then return sqr((ax * ax) + (ay * ay))
  dim t as SmFloat = ay / ax
  return ax * sqr(1.0 + t * t)
end function

private sub CalcRoundingFnHugeAsFloat(byval fnId as Integer, byval x as SmFloat, byref outV as EvalValue)
  '' Fix/Int are not reliable past exact LongInt range; use C floor for full double domain.
  select case fnId
  case FUNC_INT, FUNC_TRUNC
    if x >= 0 then
      ValueSetScalar(outV, floor(x))
    else
      ValueSetScalar(outV, -floor(-x))
    end if
  case FUNC_FLOOR
    ValueSetScalar(outV, floor(x))
  case FUNC_CEIL
    ValueSetScalar(outV, -floor(-x))
  case FUNC_ROUND
    if x >= 0 then
      ValueSetScalar(outV, RoundHalfUpNonNegFloat(x))
    else
      ValueSetScalar(outV, -RoundHalfUpNonNegFloat(-x))
    end if
  case else
    ValueSetScalar(outV, x)
  end select
end sub

private sub calcRoundingFn(byval fnId as Integer, byref scalarV as ScalarValue, byref outV as EvalValue)
  dim x as SmFloat = scalarV.scalar

  if IsNonFiniteValue(x) then
    ValueSetScalar(outV, x)
  elseif scalarV.exactUIntValid then
    ValueSetSmUInt(outV, scalarV.exactUInt)
  elseif scalarV.exactIntValid then
    ValueSetSmInt(outV, scalarV.exactInt)
  elseif (x > SM_MAX_EXACT_INT_FROM_FLOAT) orelse (x < -SM_MAX_EXACT_INT_FROM_FLOAT) then
    dim hugeInt as SmInt
    if TryGetExactSmIntFromFloat(x, hugeInt) then
      ValueSetSmInt(outV, hugeInt)
    elseif (x >= 0) andalso (x < SM_FLOAT_SMUINT_BOUND) andalso (x = floor(x)) then
      dim u as SmUInt = SmCUInt(floor(x))
      if SmCFloat(u) = x then
        ValueSetSmUInt(outV, u)
      else
        CalcRoundingFnHugeAsFloat(fnId, x, outV)
      end if
    else
      CalcRoundingFnHugeAsFloat(fnId, x, outV)
    end if
  else
    dim rounded as SmInt = 0
    select case fnId
      case FUNC_INT, FUNC_TRUNC
        rounded = SmCInt(Fix(x))
      case FUNC_FLOOR
        rounded = SmCInt(Int(x))
      case FUNC_CEIL
        rounded = SmCInt(-Int(-x))
      case FUNC_ROUND
        if x >= 0 then
          rounded = SmCInt(RoundHalfUpNonNegFloat(x))
        else
          rounded = SmCInt(-RoundHalfUpNonNegFloat(-x))
        end if
    end select
    ValueSetSmInt(outV, rounded)
  end if
end sub

declare sub ScalarSnapComplexNearZeroAxis(byref zr as SmFloat, byref zi as SmFloat)
declare sub ScalarPrincipalLnCartesian(byval ar as SmFloat, byval ai as SmFloat, byref outR as SmFloat, byref outI as SmFloat)

private function ApplyAbsScalarValue(byref scalarV as ScalarValue, byref outV as EvalValue) as Boolean
  dim x as SmFloat = scalarV.scalar
  if IsNaNValue(x) then
    ValueSetScalar(outV, MakeNaN())
    return TRUE
  end if
  if scalarV.exactUIntValid andalso scalarV.exactIntValid = FALSE then
    ValueSetSmUInt(outV, scalarV.exactUInt)
    return TRUE
  end if
  if scalarV.exactIntValid then
    if scalarV.exactInt >= 0 then
      ValueSetSmInt(outV, scalarV.exactInt)
    elseif scalarV.exactInt = SM_INT_MIN then
      ValueSetSmUInt(outV, SM_INT_MIN_MAG)
    else
      ValueSetSmInt(outV, -scalarV.exactInt)
    end if
    return TRUE
  end if
  if scalarV.exactUIntValid then
    ValueSetSmUInt(outV, scalarV.exactUInt)
    return TRUE
  end if
  ValueSetScalarMaybeExact(outV, abs(x))
  return TRUE
end function

declare sub ApplySqrtNegativeRealAsPureImagComplex(byref scalarV as ScalarValue, byref outV as EvalValue)
declare sub ApplySqrtComplexPrincipalUnary(byref inSv as ScalarValue, byref outV as EvalValue)
declare sub ApplyUnarySqrtEval(byref scalarV as ScalarValue, byref outV as EvalValue)
declare sub ApplyComplexCaretPrincipalEval(byref leftS as ScalarValue, byref rightS as ScalarValue, byref outV as EvalValue)
declare function TryApplyExactComplexCartesianBinary(byref leftS as ScalarValue, byref rightS as ScalarValue, byval op as UByte, byref outV as EvalValue) as Boolean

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
        ScalarSnapComplexNearZeroAxis(prE, piE)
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
        ScalarSnapComplexNearZeroAxis(lr0, li0)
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

private sub ValueSetTrigSnapMaybeExact(byref outV as EvalValue, byval r as SmFloat)
  if IsNonFiniteValue(r) = FALSE then
    if (r = 0.0) orelse (r = 1.0) orelse (r = -1.0) then
      ValueSetSmInt(outV, SmCInt(r))
      exit sub
    end if
  end if
  ValueSetScalar(outV, r)
end sub

private function TryApplyUnaryRealByKind(byval fnId as Integer, byref scalarV as ScalarValue, byref outV as EvalValue) as Boolean
  dim x as SmFloat = scalarV.scalar
  select case K_BUILTIN_META_ROWS(fnId).unaryScalarKind
    case USK_PRIMARY_TRIG
      if IsNaNValue(x) orelse IsInfValue(x) then
        ValueSetScalar(outV, MakeNaN())
        return TRUE
      end if
      if IsTrigRadiansInRange(x) = FALSE then return FALSE
      if fnId = FUNC_SIN then
        ValueSetTrigSnapMaybeExact(outV, CalcSin(x))
      elseif fnId = FUNC_COS then
        ValueSetTrigSnapMaybeExact(outV, CalcCos(x))
      else
        ValueSetTrigSnapMaybeExact(outV, CalcTan(x))
      end if
    case USK_INVERSE_TRIG
      if fnId = FUNC_ASIN then
        ValueSetScalar(outV, asin(x))
      elseif fnId = FUNC_ACOS then
        ValueSetScalar(outV, acos(x))
      else
        ValueSetScalar(outV, atn(x))
      end if
    case USK_HYPERBOLIC_TRIG
      if fnId = FUNC_SINH then
        ValueSetScalar(outV, sinh(x))
      elseif fnId = FUNC_COSH then
        ValueSetScalar(outV, cosh(x))
      else
        ValueSetScalar(outV, tanh(x))
      end if
    case USK_INVERSE_HYPERBOLIC_TRIG
      if fnId = FUNC_ACOSH then
        ValueSetScalar(outV, acosh(x))
      elseif fnId = FUNC_ASINH then
        if abs(x) > SM_LARGE_MAGNITUDE_MIN andalso IsNonFiniteValue(x) = FALSE then
          ValueSetScalar(outV, Sgn(x) * (log(abs(x)) + log(2.0)))
        else
          ValueSetScalar(outV, asinh(x))
        end if
      else
        ValueSetScalar(outV, atanh(x))
      end if
    case USK_EXP
      ValueSetScalarMaybeExact(outV, exp(x))
    case USK_LN
      ValueSetScalarMaybeExact(outV, log(x))
    case USK_LOG10
      ValueSetScalarMaybeExact(outV, LibLog10(x))
    case USK_SQRT
      ApplyUnarySqrtEval(scalarV, outV)
    case USK_SQR
      if TryApplySqrExactScalar(scalarV, outV) = FALSE then
        ValueSetScalar(outV, x * x)
      end if
    case USK_ROUNDING
      calcRoundingFn(fnId, scalarV, outV)
    case USK_FRAC
      ValueSetScalarMaybeExact(outV, x - Fix(x))
    case USK_ABS
      return ApplyAbsScalarValue(scalarV, outV)
    case USK_SIGN
      if IsNaNValue(x) then
        ValueSetScalar(outV, x)
      elseif scalarV.exactIntValid then
        if scalarV.exactInt > 0 then
          ValueSetSmInt(outV, 1)
        elseif scalarV.exactInt < 0 then
          ValueSetSmInt(outV, -1)
        else
          ValueSetSmInt(outV, 0)
        end if
      elseif scalarV.exactUIntValid then
        if scalarV.exactUInt = 0 then
          ValueSetSmInt(outV, 0)
        else
          ValueSetSmInt(outV, 1)
        end if
      elseif x > 0 then
        ValueSetSmInt(outV, 1)
      elseif x < 0 then
        ValueSetSmInt(outV, -1)
      else
        ValueSetSmInt(outV, 0)
      end if
    case USK_DEG
      ValueSetScalarMaybeExact(outV, x * 180.0 / FB_PI_VAL)
    case USK_RAD
      ValueSetScalarMaybeExact(outV, x * FB_PI_VAL / 180.0)
    case else
      return FALSE
  end select
  return TRUE
end function

private function MapUnaryEvalValueById(byval fnId as Integer, byref inV as EvalValue, byref outV as EvalValue) as Boolean
  if inV.kind = VK_SCALAR then
    return ApplyUnaryBuiltin(fnId, inV.scalarValue, outV)
  end if
  if ubound(inV.arr) < lbound(inV.arr) then
    ValueInitArrayLike(outV, lbound(inV.arr), ubound(inV.arr))
    return TRUE
  end if
  ValueInitArrayLike(outV, lbound(inV.arr), ubound(inV.arr))
  dim i as Integer
  for i = lbound(inV.arr) to ubound(inV.arr)
    dim tmpOut as EvalValue
    if ApplyUnaryBuiltin(fnId, inV.arr(i), tmpOut) = FALSE then return FALSE
    ValueSetArrayElemFromScalar(outV, i, tmpOut)
  next i
  return TRUE
end function

private sub ValueFromTimeMs(byval ms as SmInt, byval fnId as Integer, byref outV as EvalValue)
  select case fnId
    case FUNC_MILLISECONDS
      ValueSetSmInt(outV, ms)
    case FUNC_SECONDS
      ValueSetScalar(outV, SmCFloat(ms) / 1000.0)
    case FUNC_MINUTES
      ValueSetScalar(outV, SmCFloat(ms) / 60000.0)
    case FUNC_HOURS
      ValueSetScalar(outV, SmCFloat(ms) / 3600000.0)
    case else
      ValueSetScalar(outV, SmCFloat(ms) / 86400000.0)
  end select
end sub

private function MapTimeUnitOverArray(byref fnName as String, byref arrV as EvalValue, byval fnId as Integer, byref outV as EvalValue) as Boolean
  dim lbA as Integer = lbound(arrV.arr)
  dim ubA as Integer = ubound(arrV.arr)
  ValueInitArrayLike(outV, lbA, ubA)
  dim iA as Integer
  for iA = lbA to ubA
    if ScalarIsTime(arrV.arr(iA)) = FALSE then
      SetParseError(fnName & FB_STR_TIME_EXPECTS_TIME_ARG)
      return TRUE
    end if
    dim rConv as EvalValue
    ValueFromTimeMs(TimeTotalMsFromScalarValue(arrV.arr(iA)), fnId, rConv)
    ValueSetArrayElemFromScalar(outV, iA, rConv)
  next iA
  return TRUE
end function

private function TryNormalizeUnaryScalarInput(byref inV as EvalValue, byref outScalarV as EvalValue) as Boolean
  if inV.kind = VK_SCALAR then
    outScalarV = inV
    return TRUE
  end if
  if inV.kind = VK_ARRAY then
    dim nIn as Integer = ValueArrayLen(inV)
    if nIn = 1 then
      EvalScalarFromScalarValue(inV.arr(lbound(inV.arr)), outScalarV)
      return TRUE
    end if
  end if
  SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
  return FALSE
end function

private function TryCartFromPolarScalars(byval rMag as SmFloat, byval rAng as SmFloat, byref outV as EvalValue) as Boolean
  if Parser_SupportComplexNumbers = FALSE then
    if abs(rAng) > SM_TOL_LOST1 then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return FALSE
    end if
  end if
  dim cr as SmFloat = rMag * CalcCos(rAng)
  dim ci as SmFloat = rMag * CalcSin(rAng)
  ValueSetScalarComplexFromFloats(outV, cr, ci)
  return TRUE
end function

private function TryBuiltinPolarCart(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if fnId = FUNC_POLAR then
    dim polarIn as EvalValue
    if TryNormalizeUnaryScalarInput(args(0), polarIn) = FALSE then return TRUE
    if MapUnaryEvalValueById(FUNC_POLAR, polarIn, outV) = FALSE then SetNumericErrorInFunction(fnName)
    return TRUE
  end if
  if fnId <> FUNC_CART then return FALSE

  if ubound(args) = 0 then
    dim cartIn as EvalValue = args(0)
    if cartIn.kind = VK_SCALAR then
      if ApplyUnaryBuiltin(FUNC_CART, cartIn.scalarValue, outV) = FALSE then SetNumericErrorInFunction(fnName)
      return TRUE
    end if
    if cartIn.kind = VK_ARRAY then
      dim nCart as Integer = ValueArrayLen(cartIn)
      if nCart = 1 then
        dim rOnly as SmFloat = cartIn.arr(lbound(cartIn.arr)).scalar
        if TryCartFromPolarScalars(rOnly, 0.0, outV) = FALSE andalso gSession.parseError = FALSE then SetNumericErrorInFunction(fnName)
        return TRUE
      elseif nCart = 2 then
        dim rMagA as SmFloat = cartIn.arr(lbound(cartIn.arr)).scalar
        dim rAngA as SmFloat = cartIn.arr(lbound(cartIn.arr) + 1).scalar
        if TryCartFromPolarScalars(rMagA, rAngA, outV) = FALSE andalso gSession.parseError = FALSE then SetNumericErrorInFunction(fnName)
        return TRUE
      end if
    end if
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    return TRUE
  elseif ubound(args) = 1 then
    if args(0).kind <> VK_SCALAR orelse args(1).kind <> VK_SCALAR then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
    end if
    if ScalarHasNonzeroImaginaryPart(args(0).scalarValue) orelse ScalarHasNonzeroImaginaryPart(args(1).scalarValue) then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
    end if
    if TryCartFromPolarScalars(args(0).scalar, args(1).scalar, outV) = FALSE andalso gSession.parseError = FALSE then SetNumericErrorInFunction(fnName)
    return TRUE
  end if
  return FALSE
end function

private function ApplyUnaryFunction(byref fn as String, byref v as EvalValue, byref outV as EvalValue) as Boolean
  dim fnId as Integer = TryFindBuiltinFunctionId(fn)
  return MapUnaryEvalValueById(fnId, v, outV)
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

private sub ScalarSnapComplexNearZeroAxis(byref zr as SmFloat, byref zi as SmFloat)
  if IsNonFiniteValue(zr) orelse IsNonFiniteValue(zi) then exit sub
  const relEps as SmFloat = SM_TOL_LOST2
  dim scaleI as SmFloat = abs(zi)
  if scaleI < 1.0 then scaleI = 1.0
  if abs(zr) <= relEps * scaleI then zr = 0.0
  dim scaleR as SmFloat = abs(zr)
  if scaleR < 1.0 then scaleR = 1.0
  if abs(zi) <= relEps * scaleR then zi = 0.0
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
    ScalarSnapComplexNearZeroAxis(outR, outI)
    exit sub
  end if
  outR = log(mag)
  outI = CalcAtan2(ai, ar)
  ScalarSnapComplexNearZeroAxis(outR, outI)
end sub

private sub ScalarComplexDivide(byval numR as SmFloat, byval numI as SmFloat, byval denR as SmFloat, byval denI as SmFloat, byref outR as SmFloat, byref outI as SmFloat)
  dim den as SmFloat = denR * denR + denI * denI
  if den = 0.0 then
    outR = MakeNaN()
    outI = MakeNaN()
  else
    outR = (numR * denR + numI * denI) / den
    outI = (numI * denR - numR * denI) / den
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
  ScalarSnapComplexNearZeroAxis(outR, outI)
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
    case FUNC_SIN
      outR = CalcSin(ar) * cosh(ai)
      outI = CalcCos(ar) * sinh(ai)
    case FUNC_COS
      outR = CalcCos(ar) * cosh(ai)
      outI = -CalcSin(ar) * sinh(ai)
    case FUNC_SINH
      outR = sinh(ar) * CalcCos(ai)
      outI = cosh(ar) * CalcSin(ai)
    case FUNC_COSH
      outR = cosh(ar) * CalcCos(ai)
      outI = sinh(ar) * CalcSin(ai)
    case FUNC_TAN, FUNC_TANH
      dim numR as SmFloat
      dim numI as SmFloat
      dim denR as SmFloat
      dim denI as SmFloat
      if fnId = FUNC_TAN then
        numR = CalcSin(ar) * cosh(ai)
        numI = CalcCos(ar) * sinh(ai)
        denR = CalcCos(ar) * cosh(ai)
        denI = -CalcSin(ar) * sinh(ai)
      else
        numR = sinh(ar) * CalcCos(ai)
        numI = cosh(ar) * CalcSin(ai)
        denR = cosh(ar) * CalcCos(ai)
        denI = sinh(ar) * CalcSin(ai)
      end if
      ScalarComplexDivide(numR, numI, denR, denI, outR, outI)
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
  ScalarSnapComplexNearZeroAxis(outR, outI)
  return TRUE
end function

'' Gamma(z) via Lanczos (complex); factorial(n) uses Gamma(n+1).
private function ScalarComplexGamma(byval zr as SmFloat, byval zi as SmFloat, byref outR as SmFloat, byref outI as SmFloat) as Boolean
  if IsNaNValue(zr) orelse IsNaNValue(zi) then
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
    ScalarSnapComplexNearZeroAxis(outR, outI)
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
  ScalarSnapComplexNearZeroAxis(outR, outI)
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
    ExactCartesianComponentClear(c)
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

private function TryQuotExactSmInt(byval num as SmInt, byval den as SmInt, byref quo as SmInt) as Boolean
  if den = 0 orelse (den = -1 andalso num = SM_INT_MIN) then return FALSE
  quo = num \ den
  if quo * den = num then return TRUE
  return FALSE
end function

private function TryQuotExactSmUInt(byval num as SmUInt, byval den as SmUInt, byref quo as SmUInt) as Boolean
  if den = SmCUInt(0) then return FALSE
  quo = num \ den
  dim prod as SmUInt
  if TryMulSmUIntChecked(quo, den, prod) = FALSE then return FALSE
  return (prod = num)
end function

private function RelCloseFloat(byval a as SmFloat, byval b as SmFloat) as Boolean
  const EPS as SmFloat = SM_TOL_LOST3
  dim scale as SmFloat = abs(b)
  if scale < 1.0 then scale = 1.0
  return abs(a - b) <= EPS * scale
end function

private function TryRecoverReducedRationalFromFloatAbs(byval absFVal as SmFloat, byref outNum as SmInt, byref outDen as SmInt) as Boolean
  const EPS as SmFloat = SM_TOL_LOST3
  const MAX_B as SmInt = 4096
  SM_STATIC_ASSERT(SM_ASSERT_RATIO_MAX_B, MAX_B < SM_INT_MAX \ 8 andalso MAX_B < SM_MAX_EXACT_INT_FROM_FLOAT)
  if absFVal <= 0 orelse IsNonFiniteValue(absFVal) then return FALSE
  '' Continued fraction (O(log) steps). Convergents are the best approximations under a denominator bound,
  '' so this matches the old 1..4096 scan for every recoverable exact float factor.
  dim scale as SmFloat = absFVal
  if scale < 1.0 then scale = 1.0
  dim tol as SmFloat = EPS * scale
  dim p0 as SmInt = 0
  dim p1 as SmInt = 1
  dim q0 as SmInt = 1
  dim q1 as SmInt = 0
  dim cfVal as SmFloat = absFVal
  dim bestA as SmInt = 0
  dim bestB as SmInt = 0
  dim bestErr as SmFloat = SM_HUGE_SENTINEL
  dim term as Integer
  dim a as SmInt
  dim p as SmInt
  dim q as SmInt
  dim t as SmFloat
  for term = 0 to 63
    a = fix(cfVal)
    t = cfVal - SmCFloat(a)
    if a < 0 then exit for
    if p1 > 0 andalso a > (SM_INT_MAX - p0) \ p1 then exit for
    if q1 > 0 andalso a > (SM_INT_MAX - q0) \ q1 then exit for
    p = a * p1 + p0
    q = a * q1 + q0
    if q <= 0 orelse q > MAX_B then exit for
    dim approx as SmFloat = SmCFloat(p) / SmCFloat(q)
    dim ratErr as SmFloat = abs(absFVal - approx)
    if ratErr < bestErr then
      bestErr = ratErr
      bestA = p
      bestB = q
      if ratErr <= tol then exit for
    end if
    if t <= 0 orelse t <= EPS then exit for
    cfVal = 1.0 / t
    p0 = p1
    p1 = p
    q0 = q1
    q1 = q
  next term
  if bestA < 1 orelse bestB < 1 orelse bestErr > tol then return FALSE
  dim g as SmInt = GcdSmInt(bestA, bestB)
  outNum = bestA \ g
  outDen = bestB \ g
  return TRUE
end function

private function TryPassExactAbsFloatFactorGates(byval floatV as SmFloat, byval strictAbsFAboveOne as Boolean) as Boolean
  if IsNonFiniteValue(floatV) orelse floatV = 0 then return FALSE
  if strictAbsFAboveOne then
    if abs(floatV) <= 1.0 then return FALSE
  else
    if abs(floatV) < 1.0 then return FALSE
  end if
  dim tmpI as SmInt
  if TryGetExactSmIntFromFloat(floatV, tmpI) then return FALSE
  return TRUE
end function

private function TryGetExactRoundedIntFromFloatResult(byval r as SmFloat, byval boundAbsResultTo2_53 as Boolean, byref outI as SmInt) as Boolean
  dim roundedI as SmInt
  if TryRoundFloatToSmInt(r, roundedI) = FALSE then return FALSE
  if SmCFloat(roundedI) <> r orelse roundedI = 0 then return FALSE
  if boundAbsResultTo2_53 andalso abs(SmCFloat(roundedI)) > SM_MAX_EXACT_INT_FROM_FLOAT then return FALSE
  outI = roundedI
  return TRUE
end function

private function TryVerifyExactIntFloatOpResidue(byval kind as ScalarExactKind, byval intSigned as SmInt, byval intUnsigned as SmUInt, byval floatV as SmFloat, byval resultSigned as SmInt, byval resultUnsigned as SmUInt, byval isMultiply as Boolean) as Boolean
  if kind = SEK_SIGNED then
    if isMultiply then
      return RelCloseFloat(SmCFloat(resultSigned) - SmCFloat(intSigned) * floatV, 0.0)
    end if
    return RelCloseFloat(SmCFloat(intSigned) - SmCFloat(resultSigned) * floatV, 0.0)
  end if
  if isMultiply then
    return RelCloseFloat(SmCFloat(resultUnsigned) - SmCFloat(intUnsigned) * floatV, 0.0)
  end if
  return RelCloseFloat(SmCFloat(intUnsigned) - SmCFloat(resultUnsigned) * floatV, 0.0)
end function

private function TryVerifyExactIntFloatOpCrossMultiply(byval kind as ScalarExactKind, byval intSigned as SmInt, byval intUnsigned as SmUInt, byval floatV as SmFloat, byval resultSigned as SmInt, byval resultUnsigned as SmUInt, byval ratA as SmInt, byval ratB as SmInt, byval isMultiply as Boolean) as Boolean
  if kind = SEK_SIGNED then
    dim signF as SmInt = 1
    if floatV < 0 then signF = -1
    dim resultSignedScaled as SmInt
    dim lhs as SmInt
    dim rhs as SmInt
    if TryMulSmInt(resultSigned, signF, resultSignedScaled) = FALSE then return FALSE
    if isMultiply then
      if TryMulSmInt(resultSignedScaled, ratB, lhs) = FALSE then return FALSE
      if TryMulSmInt(intSigned, ratA, rhs) = FALSE then return FALSE
    else
      if TryMulSmInt(resultSignedScaled, ratA, lhs) = FALSE then return FALSE
      if TryMulSmInt(intSigned, ratB, rhs) = FALSE then return FALSE
    end if
    return (lhs = rhs)
  end if
  dim lhsU as SmUInt
  dim rhsU as SmUInt
  if isMultiply then
    if TryMulSmUIntChecked(resultUnsigned, SmCUInt(ratB), lhsU) = FALSE then return FALSE
    if TryMulSmUIntChecked(intUnsigned, SmCUInt(ratA), rhsU) = FALSE then return FALSE
  else
    if TryMulSmUIntChecked(resultUnsigned, SmCUInt(ratA), lhsU) = FALSE then return FALSE
    if TryMulSmUIntChecked(intUnsigned, SmCUInt(ratB), rhsU) = FALSE then return FALSE
  end if
  return (lhsU = rhsU)
end function

private function TryPromoteExactIntFromFloatOp(byval kind as ScalarExactKind, byval intSigned as SmInt, byval intUnsigned as SmUInt, byval floatV as SmFloat, byval r as SmFloat, byval isMultiply as Boolean, byref outV as EvalValue) as Boolean
  if TryPassExactAbsFloatFactorGates(floatV, isMultiply) = FALSE then return FALSE
  if kind = SEK_SIGNED then
    if abs(SmCFloat(intSigned)) > SM_MAX_EXACT_INT_FROM_FLOAT then return FALSE
  elseif floatV < 0 orelse SmCFloat(intUnsigned) > SM_MAX_EXACT_INT_FROM_FLOAT then
    return FALSE
  end if
  dim resultSigned as SmInt
  if TryGetExactRoundedIntFromFloatResult(r, isMultiply, resultSigned) = FALSE then return FALSE
  dim resultUnsigned as SmUInt = 0
  if kind = SEK_UNSIGNED then
    if resultSigned < 0 then return FALSE
    resultUnsigned = SmCUInt(resultSigned)
    if isMultiply andalso SmCFloat(resultUnsigned) > SM_MAX_EXACT_INT_FROM_FLOAT then return FALSE
  end if
  if TryVerifyExactIntFloatOpResidue(kind, intSigned, intUnsigned, floatV, resultSigned, resultUnsigned, isMultiply) = FALSE then return FALSE
  dim ratA as SmInt
  dim ratB as SmInt
  if TryRecoverReducedRationalFromFloatAbs(abs(floatV), ratA, ratB) = FALSE then return FALSE
  if TryVerifyExactIntFloatOpCrossMultiply(kind, intSigned, intUnsigned, floatV, resultSigned, resultUnsigned, ratA, ratB, isMultiply) = FALSE then return FALSE
  if kind = SEK_SIGNED then
    ValueSetSmInt(outV, resultSigned)
  else
    ValueSetSmUInt(outV, resultUnsigned)
  end if
  return TRUE
end function

'' Near-integer 1/floatV. useAbs: round(|1/f|) into positive outRounded; else round(1/f) keeping sign.
'' Requires |outRounded| > 1 and |outRounded| < bound (exclusive).
private function TryNearIntReciprocal(byval floatV as SmFloat, byval bound as SmFloat, byval useAbs as Boolean, byref outRounded as SmFloat) as Boolean
  const EPS as SmFloat = SM_TOL_LOST3
  dim inv as SmFloat = 1.0 / floatV
  dim target as SmFloat
  if useAbs then
    target = abs(inv)
  else
    target = inv
  end if
  dim rounded as SmFloat = round(target)
  if abs(rounded) <= 1.0 orelse abs(rounded) >= bound then return FALSE
  if abs(target - rounded) > EPS * IIf(abs(target) > 1.0, abs(target), 1.0) then return FALSE
  outRounded = rounded
  return TRUE
end function

private function TryApplyExactIntFloatOpFromFloatSide(byval kind as ScalarExactKind, byval isMultiply as Boolean, byval intSigned as SmInt, byval intUnsigned as SmUInt, byval floatV as SmFloat, byval r as SmFloat, byref outV as EvalValue) as Boolean
  if IsNonFiniteValue(floatV) orelse floatV = 0 then return FALSE
  dim tmpI as SmInt
  dim invRounded as SmFloat
  dim nU as SmUInt
  dim nI as SmInt
  dim qI as SmInt
  dim qU as SmUInt

  if kind = SEK_UNSIGNED then
    if isMultiply then
      if floatV <= 0 then return FALSE
      if floatV < 1 then
        if TryGetExactSmIntFromFloat(floatV, tmpI) = FALSE then
          if TryNearIntReciprocal(floatV, SM_FLOAT_SMUINT_BOUND, FALSE, invRounded) then
            if invRounded > 1.0 then
              nU = SmCUInt(invRounded)
              if nU <> SmCUInt(0) andalso (intUnsigned mod nU) = SmCUInt(0) then
                ValueSetSmUInt(outV, intUnsigned \ nU)
                return TRUE
              end if
            end if
          end if
        end if
      end if
      return TryPromoteExactIntFromFloatOp(SEK_UNSIGNED, 0, intUnsigned, floatV, r, TRUE, outV)
    end if
    if abs(floatV) < 1 then
      if TryGetExactSmIntFromFloat(floatV, tmpI) = FALSE then
        if TryNearIntReciprocal(floatV, SM_FLOAT_SMUINT_BOUND, FALSE, invRounded) then
          if invRounded > 0 then
            nU = SmCUInt(invRounded)
            if TryMulSmUIntChecked(intUnsigned, nU, qU) then
              ValueSetSmUInt(outV, qU)
              return TRUE
            end if
          elseif invRounded < 0 then
            nU = SmCUInt(-invRounded)
            if TryMulSmUIntChecked(intUnsigned, nU, qU) andalso qU <= SM_INT_MAX_U then
              qI = -SmCInt(qU)
              ValueSetSmInt(outV, qI)
              return TRUE
            end if
          end if
        end if
      end if
    end if
    return TryPromoteExactIntFromFloatOp(SEK_UNSIGNED, 0, intUnsigned, floatV, r, FALSE, outV)
  end if

  if isMultiply then
    if abs(floatV) < 1.0 then
      if TryGetExactSmIntFromFloat(floatV, tmpI) then return FALSE
      if TryNearIntReciprocal(floatV, SM_FLOAT_SMINT_BOUND, TRUE, invRounded) = FALSE then return FALSE
      nI = SmCInt(invRounded)
      if nI <= 1 then return FALSE
      if (intSigned mod nI) <> 0 then return FALSE
      qI = intSigned \ nI
      if floatV < 0 then
        if qI = SM_INT_MIN then return FALSE
        qI = -qI
      end if
      ValueSetSmInt(outV, qI)
      return TRUE
    end if
    return TryPromoteExactIntFromFloatOp(SEK_SIGNED, intSigned, SmCUInt(0), floatV, r, TRUE, outV)
  end if

  if abs(floatV) < 1 then
    if TryGetExactSmIntFromFloat(floatV, tmpI) = FALSE then
      if TryNearIntReciprocal(floatV, SM_FLOAT_SMINT_BOUND, FALSE, invRounded) then
        nI = SmCInt(invRounded)
        if TryMulSmInt(intSigned, nI, qI) then
          ValueSetSmInt(outV, qI)
          return TRUE
        elseif intSigned >= 0 andalso nI > 0 then
          nU = SmCUInt(nI)
          if TryMulSmUIntChecked(SmCUInt(intSigned), nU, qU) then
            ValueSetSmUInt(outV, qU)
            return TRUE
          end if
        end if
      end if
    end if
  end if
  return TryPromoteExactIntFromFloatOp(SEK_SIGNED, intSigned, SmCUInt(0), floatV, r, FALSE, outV)
end function

private function TryApplyExactIntegerDivisionFromQuotient(byref leftS as ScalarValue, byref rightS as ScalarValue, byval r as SmFloat, byref outV as EvalValue) as Boolean
  if IsNonFiniteValue(r) then return FALSE
  dim aU as SmUInt, bU as SmUInt
  if TryGetExactNonNegativeSmUIntScalar(leftS, aU) andalso TryGetExactNonNegativeSmUIntScalar(rightS, bU) then
    if bU = SmCUInt(0) then return FALSE
    dim qU as SmUInt
    if TryRoundFloatToSmUInt(r, qU) = FALSE then return FALSE
    dim prodU as SmUInt
    if TryMulSmUIntChecked(qU, bU, prodU) = FALSE then return FALSE
    if prodU <> aU then return FALSE
    ValueSetSmUInt(outV, qU)
    return TRUE
  end if
  dim aI as SmInt, bI as SmInt
  if TryGetExactSignedIntNoSmUIntWrapScalar(leftS, aI) andalso TryGetExactSignedIntNoSmUIntWrapScalar(rightS, bI) then
    if bI = 0 then return FALSE
    dim qI as SmInt
    if TryRoundFloatToSmInt(r, qI) = FALSE then return FALSE
    dim prodI as SmInt
    if TryMulSmInt(qI, bI, prodI) = FALSE then return FALSE
    if prodI <> aI then return FALSE
    ValueSetSmInt(outV, qI)
    return TRUE
  end if

  dim intU as SmUInt
  dim intI as SmInt

  if TryGetExactNonNegativeSmUIntScalar(leftS, intU) andalso ScalarHasExactIntegerPayload(rightS) = FALSE then
    if TryApplyExactIntFloatOpFromFloatSide(SEK_UNSIGNED, FALSE, 0, intU, rightS.scalar, r, outV) then return TRUE
  end if

  if TryGetExactSignedIntNoSmUIntWrapScalar(leftS, intI) andalso ScalarHasExactIntegerPayload(rightS) = FALSE then
    if TryApplyExactIntFloatOpFromFloatSide(SEK_SIGNED, FALSE, intI, SmCUInt(0), rightS.scalar, r, outV) then return TRUE
  end if

  return FALSE
end function

private function TryApplyExactIntegerMultiplicationFromProduct(byref leftS as ScalarValue, byref rightS as ScalarValue, byval r as SmFloat, byref outV as EvalValue) as Boolean
  if IsNonFiniteValue(r) then return FALSE

  dim intU as SmUInt
  dim intI as SmInt

  if TryGetExactNonNegativeSmUIntScalar(leftS, intU) andalso ScalarHasExactIntegerPayload(rightS) = FALSE then
    if TryApplyExactIntFloatOpFromFloatSide(SEK_UNSIGNED, TRUE, 0, intU, rightS.scalar, r, outV) then return TRUE
  elseif TryGetExactNonNegativeSmUIntScalar(rightS, intU) andalso ScalarHasExactIntegerPayload(leftS) = FALSE then
    if TryApplyExactIntFloatOpFromFloatSide(SEK_UNSIGNED, TRUE, 0, intU, leftS.scalar, r, outV) then return TRUE
  end if

  if TryGetExactSignedIntNoSmUIntWrapScalar(leftS, intI) andalso ScalarHasExactIntegerPayload(rightS) = FALSE then
    if TryApplyExactIntFloatOpFromFloatSide(SEK_SIGNED, TRUE, intI, SmCUInt(0), rightS.scalar, r, outV) then return TRUE
  elseif TryGetExactSignedIntNoSmUIntWrapScalar(rightS, intI) andalso ScalarHasExactIntegerPayload(leftS) = FALSE then
    if TryApplyExactIntFloatOpFromFloatSide(SEK_SIGNED, TRUE, intI, SmCUInt(0), leftS.scalar, r, outV) then return TRUE
  end if

  return FALSE
end function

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

'' Unary minus on exact SmInt/SmUInt/complex scalars (avoids float multiply for large magnitudes).
private function TryNegateEvalScalarUnary(byref v as EvalValue, byref outV as EvalValue) as Boolean
  if v.kind <> VK_SCALAR then return FALSE
  if TryNegateExactComplexScalar(v.scalarValue, outV) then return TRUE
  if Parser_SupportComplexNumbers andalso ScalarHasNonzeroImaginaryPart(v.scalarValue) then
    ' Complex scalar: don't fall through to plain SmInt/SmUInt negation
    ' that would discard NaN/Inf imaginary components.
    return FALSE
  end if
  if ScalarExactSmIntValid(v.scalarValue) orelse v.scalarValue.scalarStorageKind = SSK_SMINT then
    if v.scalarValue.exactInt = SM_INT_MIN then
      ValueSetSmUInt(outV, SM_INT_MIN_MAG)
      return TRUE
    end if
    ValueSetSmInt(outV, -v.scalarValue.exactInt)
    return TRUE
  end if
  if ScalarExactSmUIntValid(v.scalarValue) orelse v.scalarValue.scalarStorageKind = SSK_SMUINT then
    dim u as SmUInt = v.scalarValue.exactUInt
    if u = SmCUInt(0) then
      ValueSetSmInt(outV, 0)
      return TRUE
    end if
    if u = SM_INT_MIN_MAG then
      ValueSetSmInt(outV, SM_INT_MIN)
      return TRUE
    end if
    if u <= SM_INT_MAX_U then
      ValueSetSmInt(outV, -SmCInt(u))
      return TRUE
    end if
    ValueSetScalar(outV, -SmCFloat(u))
    return TRUE
  end if
  return FALSE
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
'' (exact SmInt factorials, then one multiplication per step); +inf above the largest finite factorial.
private function FactorialFloatFromInt(byval n as SmInt) as SmFloat
  static factFloatTab() as SmFloat
  static top as Integer = -1
  if top < 0 then
    dim maxArg as Integer = FactorialMaxArg()
    dim cap as Integer = 1024
    redim factFloatTab(0 to cap)
    dim i as Integer
    for i = 0 to maxArg
      factFloatTab(i) = SmCFloat(FactorialInt(i))
    next i
    top = maxArg
    do
      dim nextV as SmFloat = factFloatTab(top) * SmCFloat(top + 1)
      if IsNonFiniteValue(nextV) then exit do
      top += 1
      if top > cap then
        cap *= 2
        redim preserve factFloatTab(0 to cap)
      end if
      factFloatTab(top) = nextV
    loop
  end if
  if n <= top then return factFloatTab(CInt(n))
  return 1.0 / 0.0
end function

private function TryApplyFactorialScalarInt(byval n as SmInt, byref outV as EvalValue) as Boolean
  if n < 0 then return FALSE
  dim maxArg as Integer = FactorialMaxArg()
  if n <= maxArg then
    ValueSetSmInt(outV, FactorialInt(CInt(n)))
    return TRUE
  end if
  ValueSetScalar(outV, FactorialFloatFromInt(n))
  return TRUE
end function

private function ApplyUnaryBuiltin(byval fnId as Integer, byref scalarV as ScalarValue, byref outV as EvalValue) as Boolean
  if ApplyUnaryComplexSupportScalars(fnId, scalarV, outV) then return TRUE
  if TryApplyUnaryComplexMathOverlay(fnId, scalarV, outV) then return TRUE
  return TryApplyUnaryRealByKind(fnId, scalarV, outV)
end function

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
      ValueSetScalar(outV, CalcAtan2(ai, ar))
    case FUNC_POLAR
      dim polarVals(0 to 1) as ScalarValue
      polarVals(0).scalar = CalcHypot(ar, ai)
      polarVals(1).scalar = CalcAtan2(ai, ar)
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
        ValueSetScalar(outV, ar)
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
        ValueSetScalar(outV, ar)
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
        if TryGetExactSmIntScalar(scalarV, nFact) then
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
          ScalarSnapComplexNearZeroAxis(outR, outI)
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
  ScalarSnapComplexNearZeroAxis(outR, outI)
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

private function TryApplyExactSmUIntBinaryScalarOp(byval op as UByte, byval lu as SmUInt, byval ru as SmUInt, byref outV as EvalValue) as Boolean
  select case op
    case CHAR_PLUS
      dim outU as SmUInt
      if TryAddSmUIntChecked(lu, ru, outU) then ValueSetSmUInt(outV, outU): return TRUE
    case CHAR_MINUS
      if lu >= ru then ValueSetSmUInt(outV, lu - ru): return TRUE
    case CHAR_ASTERISK
      dim outU as SmUInt
      if TryMulSmUIntChecked(lu, ru, outU) then ValueSetSmUInt(outV, outU): return TRUE
    case CHAR_DIVIDE
      dim quoU as SmUInt
      if TryQuotExactSmUInt(lu, ru, quoU) then ValueSetSmUInt(outV, quoU): return TRUE
  end select
  return FALSE
end function

'' Checked SmInt +/-/* with SmUInt magnitude promote on overflow (mirrors C++).
private function TryApplyCheckedAddSubMulOrSignedSmUIntPromote(byval op as UByte, byval li as SmInt, byval ri as SmInt, byref outV as EvalValue) as Boolean
  dim ro as SmInt
  select case op
    case CHAR_ASTERISK
      if TryMulSmInt(li, ri, ro) then
        ValueSetSmInt(outV, ro)
        return TRUE
      end if
      dim prodMag as SmUInt
      if TryMulSmUIntChecked(UIntMagnitudeOfSmInt(li), UIntMagnitudeOfSmInt(ri), prodMag) then
        if ((li < 0) xor (ri < 0)) = FALSE then
          ValueSetSmUIntPreferSmInt(outV, prodMag)
          return TRUE
        elseif prodMag <= SM_INT_MAX_U orelse prodMag = SM_INT_MIN_MAG then
          ValueSetFromSignMagnitude(outV, TRUE, prodMag)
          return TRUE
        end if
      end if
    case CHAR_PLUS
      if TryAddSmInt(li, ri, ro) then ValueSetSmInt(outV, ro): return TRUE
    case CHAR_MINUS
      if TrySubSmInt(li, ri, ro) then
        ValueSetSmInt(outV, ro)
        return TRUE
      end if
      if ri < 0 andalso li >= 0 then
        dim sumU as SmUInt
        if TryAddSmUIntChecked(SmCUInt(li), UIntMagnitudeOfSmInt(ri), sumU) then
          ValueSetSmUIntPreferSmInt(outV, sumU)
          return TRUE
        end if
      end if
  end select
  return FALSE
end function

private function ValueApplyBinaryScalars(byref leftS as ScalarValue, byref rightS as ScalarValue, byval op as UByte, byref outV as EvalValue) as Boolean
  if op = CHAR_CARET then
    if TryApplyScalarPowSpecialPaths(leftS, rightS, outV) then return TRUE
  end if
  if Parser_SupportComplexNumbers then
    if ScalarHasNonzeroImaginaryPart(leftS) orelse ScalarHasNonzeroImaginaryPart(rightS) then
      return ValueApplyBinaryScalarsComplex(leftS, rightS, op, outV)
    elseif op = CHAR_CARET then
      dim arP as SmFloat, aiP as SmFloat, brP as SmFloat, biP as SmFloat
      ScalarLoadCartesian(leftS, arP, aiP)
      ScalarLoadCartesian(rightS, brP, biP)
      if ComplexNeedsPrincipalNegRealPow(arP, aiP, brP, biP) then
        return ValueApplyBinaryScalarsComplex(leftS, rightS, op, outV)
      end if
    end if
  end if

  dim li as SmInt, ri as SmInt, ro as SmInt
  dim hasUIntL as Boolean
  dim hasUIntR as Boolean
  dim lu as SmUInt, ru as SmUInt
  hasUIntL = TryGetExactNonNegativeSmUIntScalar(leftS, lu)
  hasUIntR = TryGetExactNonNegativeSmUIntScalar(rightS, ru)
  if ScalarExactSmUIntValid(leftS) andalso ScalarExactSmUIntValid(rightS) _
    andalso (ScalarExactSmIntValid(leftS) = FALSE orelse ScalarExactSmIntValid(rightS) = FALSE) then
    if TryApplyExactSmUIntBinaryScalarOp(op, leftS.exactUInt, rightS.exactUInt, outV) then return TRUE
  end if

  dim hasIntL as Boolean = ScalarExactSmIntValid(leftS)
  dim hasIntR as Boolean = ScalarExactSmIntValid(rightS)
  if hasIntL then
    li = leftS.exactInt
  elseif ScalarExactSmUIntValid(leftS) andalso leftS.exactUInt <= SM_INT_MAX_U then
    hasIntL = TRUE
    li = SmCInt(leftS.exactUInt)
  end if
  if hasIntR then
    ri = rightS.exactInt
  elseif ScalarExactSmUIntValid(rightS) andalso rightS.exactUInt <= SM_INT_MAX_U then
    hasIntR = TRUE
    ri = SmCInt(rightS.exactUInt)
  end if
  if op = CHAR_CARET then
    if hasUIntL andalso hasUIntR then
      dim powU as SmUInt
      if TryPowSmUInt(lu, ru, powU) then ValueSetSmUInt(outV, powU): return TRUE
    end if
    if hasIntL andalso hasUIntR andalso li < 0 then
      dim baseMag as SmUInt
      if li = SM_INT_MIN then
        baseMag = SM_INT_MIN_MAG
      else
        baseMag = SmCUInt(-li)
      end if
      dim powMag as SmUInt
      if TryPowSmUInt(baseMag, ru, powMag) then
        if (ru and SmCUInt(1)) = SmCUInt(0) then
          ValueSetSmUInt(outV, powMag)
          return TRUE
        elseif powMag <= SM_INT_MIN_MAG then
          if powMag = SM_INT_MIN_MAG then
            ValueSetSmInt(outV, SM_INT_MIN)
          else
            ValueSetSmInt(outV, -SmCInt(powMag))
          end if
          return TRUE
        end if
      end if
    end if
  end if
  if hasIntL andalso hasIntR then
    select case op
      case CHAR_ASTERISK, CHAR_PLUS, CHAR_MINUS
        if TryApplyCheckedAddSubMulOrSignedSmUIntPromote(op, li, ri, outV) then return TRUE
      case CHAR_CARET
        if TryPowSmInt(li, ri, ro) then ValueSetSmInt(outV, ro): return TRUE
      case CHAR_DIVIDE
        if TryQuotExactSmInt(li, ri, ro) then ValueSetSmInt(outV, ro): return TRUE
        if li = SM_INT_MIN andalso ri = -1 then ValueSetSmUInt(outV, SM_INT_MIN_MAG): return TRUE
    end select
  end if

  if hasUIntL andalso hasUIntR then
    if (op = CHAR_PLUS) orelse (op = CHAR_ASTERISK) orelse (op = CHAR_DIVIDE) then
      if TryApplyExactSmUIntBinaryScalarOp(op, lu, ru, outV) then return TRUE
    end if
  end if

  select case op
    case CHAR_ASTERISK
      dim r as SmFloat = leftS.scalar * rightS.scalar
      if TryApplyExactIntegerMultiplicationFromProduct(leftS, rightS, r, outV) = FALSE then
        ValueSetScalarMaybeExact(outV, r)
      end if
    case CHAR_DIVIDE
      if rightS.scalar = 0 andalso leftS.scalar = 0 then
        ValueSetScalar(outV, MakeNaN())
      else
        dim r as SmFloat = leftS.scalar / rightS.scalar
        if TryApplyExactIntegerDivisionFromQuotient(leftS, rightS, r, outV) = FALSE then
          ValueSetScalarMaybeExact(outV, r)
        end if
      end if
    case CHAR_PLUS: ValueSetScalarMaybeExact(outV, leftS.scalar + rightS.scalar)
    case CHAR_MINUS: ValueSetScalarMaybeExact(outV, leftS.scalar - rightS.scalar)
    case CHAR_CARET
      ValueSetScalarMaybeExact(outV, leftS.scalar ^ rightS.scalar)
    case else: return FALSE
  end select
  return TRUE
end function

declare function ValueApplyBinarySmIntScalars(byref leftS as ScalarValue, byref rightS as ScalarValue, byval op as OperatorBitNameId, byref outV as EvalValue) as Integer
declare function ApplyScalarBinaryMathFunctionScalars(byref leftS as ScalarValue, byref rightS as ScalarValue, byval fnId as Integer, byref outV as EvalValue) as Boolean

private const MAP_BINARY_OP_NUMERIC as Integer = 1
private const MAP_BINARY_OP_SMINT as Integer = 2
private const MAP_BINARY_OP_SCALAR_MATH as Integer = 3

private const BSD_NUMERIC as Integer = 1
private const BSD_INT as Integer = 2
private const BSD_SCALAR_MATH as Integer = 3

declare function ValueApplyBinaryTimeAware(byref leftV as EvalValue, byref rightV as EvalValue, byval op as UByte, byref outV as EvalValue) as Boolean

declare function MapBinaryBroadcastScalarsImpl( _
  byval useTimeOps as Boolean, _
  byval mode as Integer, _
  byref leftV as EvalValue, _
  byref rightV as EvalValue, _
  byval op as UByte, _
  byval intOp as OperatorBitNameId, _
  byval fnId as Integer, _
  byref outV as EvalValue) as Integer

'' Status for this broadcast only. 0 is success. FreeBASIC TRUE is -1, so test status = APPLY_OK.
private const APPLY_OK as Integer = 0
private const APPLY_FAIL as Integer = 1
private const MOD_ERR_RANGE as Integer = 2

private function ApplyStatusFromBoolean(byval ok as Boolean) as Integer
  if ok then return APPLY_OK
  return APPLY_FAIL
end function

private function RejectSmIntBinaryOperands(byref leftV as EvalValue, byref rightV as EvalValue, byval isModulo as Boolean) as Boolean
  if Parser_SupportTimeValues then
    if EvalValueInvolvesTime(leftV) orelse EvalValueInvolvesTime(rightV) then
      if isModulo then
        SetParseErrorById(PARSE_ERR_MODULO_INTEGER_OPERANDS)
      else
        SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      end if
      return TRUE
    end if
  end if
  if Parser_SupportComplexNumbers then
    if EvalValueHasNonzeroImaginary(leftV) orelse EvalValueHasNonzeroImaginary(rightV) then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
    end if
  end if
  return FALSE
end function

private function ApplyBinaryEvalPolicy(byval kind as Integer, byref leftV as EvalValue, byref rightV as EvalValue, byval op as UByte, byval intOp as OperatorBitNameId, byval fnId as Integer, byref outV as EvalValue, byval tryTimeFirst as Boolean) as Integer
  if tryTimeFirst then
    if ValueApplyBinaryTimeAware(leftV, rightV, op, outV) then
      return ApplyStatusFromBoolean(gSession.parseError = FALSE)
    end if
  end if
  if kind = BSD_INT then
    if RejectSmIntBinaryOperands(leftV, rightV, intOp = OP_BIT_MOD) then
      return APPLY_FAIL
    end if
  end if
  dim mode as Integer = MAP_BINARY_OP_NUMERIC
  select case kind
    case BSD_NUMERIC: mode = MAP_BINARY_OP_NUMERIC
    case BSD_INT: mode = MAP_BINARY_OP_SMINT
    case BSD_SCALAR_MATH: mode = MAP_BINARY_OP_SCALAR_MATH
    case else: return APPLY_FAIL
  end select
  return MapBinaryBroadcastScalarsImpl(FALSE, mode, leftV, rightV, op, intOp, fnId, outV)
end function

private function TryMapBinaryPair(byval mode as Integer, byref leftS as ScalarValue, byref rightS as ScalarValue, byval op as UByte, byval intOp as OperatorBitNameId, byval fnId as Integer, byref outV as EvalValue) as Integer
  select case mode
    case MAP_BINARY_OP_NUMERIC
      return ApplyStatusFromBoolean(ValueApplyBinaryScalars(leftS, rightS, op, outV))
    case MAP_BINARY_OP_SMINT
      return ValueApplyBinarySmIntScalars(leftS, rightS, intOp, outV)
    case MAP_BINARY_OP_SCALAR_MATH
      return ApplyStatusFromBoolean(ApplyScalarBinaryMathFunctionScalars(leftS, rightS, fnId, outV))
  end select
  return APPLY_FAIL
end function

private function MapBinaryBroadcastPair(byval useTimeOps as Boolean, byval mode as Integer, byref leftS as ScalarValue, byref rightS as ScalarValue, byval op as UByte, byval intOp as OperatorBitNameId, byval fnId as Integer, byref outV as EvalValue) as Integer
  '' A mixed array is a duration on some elements only. A pair with no duration uses
  '' numeric arithmetic. A failed duration pair (duration*duration, plain/duration)
  '' must not fall through to that numeric path.
  if useTimeOps then
    if ScalarIsTime(leftS) orelse ScalarIsTime(rightS) then
      return ApplyStatusFromBoolean(ApplyTimeBinaryScalars(leftS, rightS, op, outV))
    end if
  end if
  return TryMapBinaryPair(mode, leftS, rightS, op, intOp, fnId, outV)
end function

private function MapBinaryBroadcastArrayPair(byval useTimeOps as Boolean, byval mode as Integer, byref leftArr as EvalValue, byref rightArr as EvalValue, byval op as UByte, byval intOp as OperatorBitNameId, byval fnId as Integer, byref outV as EvalValue) as Integer
  if ValueArrayLen(leftArr) <> ValueArrayLen(rightArr) then return APPLY_FAIL
  dim lb as Integer = lbound(leftArr.arr)
  dim ub as Integer = ubound(leftArr.arr)
  ValueInitArrayLike(outV, lb, ub)
  for i as Integer = lb to ub
    dim r as EvalValue
    dim st as Integer = MapBinaryBroadcastPair(useTimeOps, mode, leftArr.arr(i), rightArr.arr(i), op, intOp, fnId, r)
    if st <> APPLY_OK then return st
    ValueSetArrayElemFromScalar(outV, i, r)
  next i
  return APPLY_OK
end function

private function MapBinaryBroadcastArrayScalar(byval useTimeOps as Boolean, byval mode as Integer, byref arrV as EvalValue, byref scalarS as ScalarValue, byval scalarOnLeft as Boolean, byval op as UByte, byval intOp as OperatorBitNameId, byval fnId as Integer, byref outV as EvalValue) as Integer
  dim lb as Integer = lbound(arrV.arr)
  dim ub as Integer = ubound(arrV.arr)
  ValueInitArrayLike(outV, lb, ub)
  for i as Integer = lb to ub
    dim r as EvalValue
    dim st as Integer
    if scalarOnLeft then
      st = MapBinaryBroadcastPair(useTimeOps, mode, scalarS, arrV.arr(i), op, intOp, fnId, r)
    else
      st = MapBinaryBroadcastPair(useTimeOps, mode, arrV.arr(i), scalarS, op, intOp, fnId, r)
    end if
    if st <> APPLY_OK then return st
    ValueSetArrayElemFromScalar(outV, i, r)
  next i
  return APPLY_OK
end function

private function MapBinaryBroadcastScalarsImpl(byval useTimeOps as Boolean, byval mode as Integer, byref leftV as EvalValue, byref rightV as EvalValue, byval op as UByte, byval intOp as OperatorBitNameId, byval fnId as Integer, byref outV as EvalValue) as Integer
  if leftV.kind = VK_SCALAR andalso rightV.kind = VK_SCALAR then
    return MapBinaryBroadcastPair(useTimeOps, mode, leftV.scalarValue, rightV.scalarValue, op, intOp, fnId, outV)
  end if
  if leftV.kind = VK_ARRAY andalso rightV.kind = VK_ARRAY then
    return MapBinaryBroadcastArrayPair(useTimeOps, mode, leftV, rightV, op, intOp, fnId, outV)
  end if
  if leftV.kind = VK_ARRAY then
    return MapBinaryBroadcastArrayScalar(useTimeOps, mode, leftV, rightV.scalarValue, FALSE, op, intOp, fnId, outV)
  end if
  return MapBinaryBroadcastArrayScalar(useTimeOps, mode, rightV, leftV.scalarValue, TRUE, op, intOp, fnId, outV)
end function

private function MapTimeBinaryBroadcastScalars(byref leftV as EvalValue, byref rightV as EvalValue, byval op as UByte, byref outV as EvalValue) as Boolean
  return MapBinaryBroadcastScalarsImpl(TRUE, MAP_BINARY_OP_NUMERIC, leftV, rightV, op, OP_BIT_NONE, -1, outV) = APPLY_OK
end function

private function ApplyTimeBinaryScalars(byref leftS as ScalarValue, byref rightS as ScalarValue, byval op as UByte, byref outV as EvalValue) as Boolean
  if ScalarHasNonzeroImaginaryPart(leftS) orelse ScalarHasNonzeroImaginaryPart(rightS) then return FALSE
  dim lt as Boolean = ScalarIsTime(leftS)
  dim rt as Boolean = ScalarIsTime(rightS)
  if lt = FALSE andalso rt = FALSE then return FALSE

  if (lt = FALSE andalso IsNonFiniteValue(leftS.scalar)) orelse (rt = FALSE andalso IsNonFiniteValue(rightS.scalar)) then
    SetTimeNonFiniteError()
    return FALSE
  end if

  dim lms as SmInt
  dim rms as SmInt
  dim outMs as SmInt

  if lt then
    lms = TimeTotalMsFromScalarValue(leftS)
  elseif TryRoundHalfUpFloatToSmInt(leftS.scalar * 1000.0, lms) = FALSE then
    return FALSE
  end if
  if rt then
    rms = TimeTotalMsFromScalarValue(rightS)
  elseif TryRoundHalfUpFloatToSmInt(rightS.scalar * 1000.0, rms) = FALSE then
    return FALSE
  end if

  select case op
    case CHAR_PLUS
      if TryAddTimeMsChecked(lms, rms, outMs) = FALSE then return FALSE
      ValueSetTimeMs(outV, outMs)
      return TRUE
    case CHAR_MINUS
      if TrySubTimeMsChecked(lms, rms, outMs) = FALSE then return FALSE
      ValueSetTimeMs(outV, outMs)
      return TRUE
    case CHAR_ASTERISK
      if lt andalso rt then
        return FALSE
      else
        dim mult as SmFloat
        dim baseMs as SmInt
        if lt then
          baseMs = lms
          mult = rightS.scalar
        else
          baseMs = rms
          mult = leftS.scalar
        end if
        if IsNonFiniteValue(mult) then return FALSE
        if TryRoundHalfUpFloatToSmInt(SmCFloat(baseMs) * mult, outMs) = FALSE then return FALSE
        ValueSetTimeMs(outV, outMs)
        return TRUE
      end if
    case CHAR_DIVIDE
      if lt andalso rt then
        if rms = 0 then return FALSE
        dim ratio as SmFloat = (SmCFloat(lms) / 1000.0) / (SmCFloat(rms) / 1000.0)
        if IsNonFiniteValue(ratio) then return FALSE
        ValueSetScalar(outV, ratio)
        return TRUE
      elseif lt andalso rt = FALSE then
        if rightS.scalar = 0.0 then return FALSE
        dim td as SmFloat = (SmCFloat(lms) / 1000.0) / rightS.scalar
        if TryRoundHalfUpFloatToSmInt(td * 1000.0, outMs) = FALSE then return FALSE
        ValueSetTimeMs(outV, outMs)
        return TRUE
      else
        return FALSE
      end if
  end select
  return FALSE
end function

private function ValueApplyBinaryTimeAware(byref leftV as EvalValue, byref rightV as EvalValue, byval op as UByte, byref outV as EvalValue) as Boolean
  if EvalValueInvolvesTime(leftV) = FALSE andalso EvalValueInvolvesTime(rightV) = FALSE then return FALSE
  if op <> CHAR_PLUS andalso op <> CHAR_MINUS andalso op <> CHAR_ASTERISK andalso op <> CHAR_DIVIDE then
    if op = CHAR_PERCENT then
      SetParseErrorById(PARSE_ERR_MODULO_INTEGER_OPERANDS)
    else
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    end if
    return TRUE
  end if
  if MapTimeBinaryBroadcastScalars(leftV, rightV, op, outV) = FALSE then
    if gSession.parseError = FALSE then SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    return TRUE
  end if
  return TRUE
end function

private function ValueApplyBinary(byref leftV as EvalValue, byref rightV as EvalValue, byval op as UByte, byref outV as EvalValue) as Boolean
  return ApplyBinaryEvalPolicy(BSD_NUMERIC, leftV, rightV, op, OP_BIT_NONE, -1, outV, FALSE) = APPLY_OK
end function

private function ApplyScalarBinaryMathFunctionScalars(byref leftS as ScalarValue, byref rightS as ScalarValue, byval fnId as Integer, byref outV as EvalValue) as Boolean
  if fnId = FUNC_LOG then
    if Parser_SupportComplexNumbers = FALSE then
      if leftS.scalar <= 0 orelse rightS.scalar <= 0 orelse rightS.scalar = 1 then return FALSE
      ValueSetScalarMaybeExact(outV, log(leftS.scalar) / log(rightS.scalar))
      return TRUE
    end if
    dim ar as SmFloat, ai as SmFloat, br as SmFloat, bi as SmFloat
    ScalarLoadCartesian(leftS, ar, ai)
    ScalarLoadCartesian(rightS, br, bi)
    dim pureReal as Boolean
    pureReal = (ScalarHasNonzeroImaginaryPart(leftS) = FALSE andalso ScalarHasNonzeroImaginaryPart(rightS) = FALSE andalso ai = 0.0 andalso bi = 0.0)
    if pureReal andalso ar > 0.0 andalso br > 0.0 andalso br <> 1.0 then
      ValueSetScalarMaybeExact(outV, log(ar) / log(br))
      return TRUE
    end if
    if IsNaNValue(ar) orelse IsNaNValue(ai) orelse IsNaNValue(br) orelse IsNaNValue(bi) then
      ValueSetScalarComplexFromFloats(outV, MakeNaN(), MakeNaN())
      return TRUE
    end if
    '' Same domain errors as real-only log: log of 0, base 0, base 1.
    if (ar = 0.0 andalso ai = 0.0) orelse (br = 0.0 andalso bi = 0.0) orelse (br = 1.0 andalso bi = 0.0) then return FALSE
    dim lnr as SmFloat, lni as SmFloat, rnr as SmFloat, rni as SmFloat
    ScalarPrincipalLnCartesian ar, ai, lnr, lni
    ScalarPrincipalLnCartesian br, bi, rnr, rni
    dim den as SmFloat = rnr * rnr + rni * rni
    if den = 0.0 then
      ValueSetScalarComplexFromFloats(outV, MakeNaN(), MakeNaN())
      return TRUE
    end if
    dim outR as SmFloat = (lnr * rnr + lni * rni) / den
    dim outI as SmFloat = (lni * rnr - lnr * rni) / den
    ScalarSnapComplexNearZeroAxis(outR, outI)
    ValueSetScalarComplexFromFloats(outV, outR, outI)
    return TRUE
  end if
  if fnId = FUNC_ATAN2 then
    if Parser_SupportComplexNumbers andalso (ScalarHasNonzeroImaginaryPart(leftS) orelse ScalarHasNonzeroImaginaryPart(rightS)) then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
    end if
    ValueSetScalar(outV, CalcAtan2(leftS.scalar, rightS.scalar))
    return TRUE
  end if
  if fnId = FUNC_HYPOT then
    if Parser_SupportComplexNumbers then
      if ScalarHasNonzeroImaginaryPart(leftS) orelse ScalarHasNonzeroImaginaryPart(rightS) then
        dim ar as SmFloat, ai as SmFloat, br as SmFloat, bi as SmFloat
        ScalarLoadCartesian(leftS, ar, ai)
        ScalarLoadCartesian(rightS, br, bi)
        if IsNaNValue(ar) orelse IsNaNValue(ai) orelse IsNaNValue(br) orelse IsNaNValue(bi) then
          ValueSetScalar(outV, MakeNaN())
          return TRUE
        end if
        dim ml as SmFloat = CalcHypot(ar, ai)
        dim mr as SmFloat = CalcHypot(br, bi)
        ValueSetScalarMaybeExact(outV, CalcHypot(ml, mr))
        return TRUE
      end if
    end if
    if TryApplyHypotExactScalars(leftS, rightS, outV) = FALSE then
      ValueSetScalarMaybeExact(outV, CalcHypot(leftS.scalar, rightS.scalar))
    end if
    return TRUE
  end if
  return FALSE
end function

private function ApplyScalarBinaryMathFunctionValues(byref leftV as EvalValue, byref rightV as EvalValue, byval fnId as Integer, byref outV as EvalValue) as Boolean
  return ApplyBinaryEvalPolicy(BSD_SCALAR_MATH, leftV, rightV, 0, OP_BIT_NONE, fnId, outV, FALSE) = APPLY_OK
end function

private const FLOAT_MOD_SKIP as Integer = 0
private const FLOAT_MOD_APPLIED as Integer = 1
private const FLOAT_MOD_ZERO as Integer = 2
private const FLOAT_MOD_RANGE as Integer = 3

'' Exact magnitude below 2^mantissa, with the dividend/divisor sign. Caller checks the limit.
private function SmFloatFromExactMag(byval isNeg as Boolean, byval mag as SmUInt) as SmFloat
  dim f as SmFloat = SmCFloat(mag)
  if isNeg then return -f
  return f
end function

'' Float remainder. Both-exact pairs stay on the integer path (return SKIP).
private function TryApplyFloatModulo(byref dividend as ScalarValue, byref divisor as ScalarValue, byref outV as EvalValue) as Integer
  if ScalarIsTime(dividend) orelse ScalarIsTime(divisor) then return FLOAT_MOD_SKIP
  if Parser_SupportComplexNumbers then
    if ScalarHasNonzeroImaginaryPart(dividend) orelse ScalarHasNonzeroImaginaryPart(divisor) then return FLOAT_MOD_SKIP
  end if

  if IsNaNValue(dividend.scalar) orelse IsNaNValue(divisor.scalar) then
    ValueSetScalar(outV, MakeNaN())
    return FLOAT_MOD_APPLIED
  end if
  if IsInfValue(dividend.scalar) then
    ValueSetScalar(outV, MakeNaN())
    return FLOAT_MOD_APPLIED
  end if
  if IsInfValue(divisor.scalar) then
    EvalScalarFromScalarValue(dividend, outV)
    return FLOAT_MOD_APPLIED
  end if

  dim aNeg as Boolean, bNeg as Boolean
  dim aMag as SmUInt, bMag as SmUInt
  dim aExact as Boolean = TryGetExactSignMagnitudeScalar(dividend, aNeg, aMag)
  dim bExact as Boolean = TryGetExactSignMagnitudeScalar(divisor, bNeg, bMag)
  if aExact andalso bExact then return FLOAT_MOD_SKIP

  dim divisorZero as Boolean
  if bExact then
    divisorZero = (bMag = SmCUInt(0))
  else
    divisorZero = (divisor.scalar = 0.0)
  end if
  if divisorZero then return FLOAT_MOD_ZERO

  '' Same cutoff as sin: |v| >= 2^53 has lost low integer bits, exact int or float.
  if aExact then
    if IsMagBelowExactFloatLimit(aMag) = FALSE then return FLOAT_MOD_RANGE
  elseif abs(dividend.scalar) >= SM_MAX_EXACT_INT_FROM_FLOAT then
    return FLOAT_MOD_RANGE
  end if
  if bExact then
    if IsMagBelowExactFloatLimit(bMag) = FALSE then return FLOAT_MOD_RANGE
  elseif abs(divisor.scalar) >= SM_MAX_EXACT_INT_FROM_FLOAT then
    return FLOAT_MOD_RANGE
  end if

  dim af as SmFloat = dividend.scalar
  dim bf as SmFloat = divisor.scalar
  if aExact then af = SmFloatFromExactMag(aNeg, aMag)
  if bExact then bf = SmFloatFromExactMag(bNeg, bMag)
  ValueSetScalarMaybeExact(outV, LibFmod(af, bf))
  return FLOAT_MOD_APPLIED
end function

private function TryShiftLeftSmUIntMaybeExact( _
  byref outV as EvalValue, _
  byval leftU as SmUInt, _
  byval leftScalar as SmFloat, _
  byval shiftU as SmUInt) as Boolean
  if shiftU > SmCUInt(SM_MAX_SHIFT) then return FALSE
  if shiftU > SmCUInt(0) andalso leftU > (SM_UINT_MAX shr CInt(shiftU)) then
    ValueSetScalar(outV, leftScalar * pow(2.0, SmCFloat(shiftU)))
    return TRUE
  end if
  ValueSetSmUInt(outV, leftU shl CInt(shiftU))
  return TRUE
end function

private function ValueApplyBinarySmIntScalars(byref leftS as ScalarValue, byref rightS as ScalarValue, byval op as OperatorBitNameId, byref outV as EvalValue) as Integer
  dim requiresIntegers as Boolean = (op = OP_BIT_SHL orelse op = OP_BIT_SHR orelse op = OP_BIT_AND orelse op = OP_BIT_XOR orelse op = OP_BIT_OR)
  dim l as SmInt, r as SmInt

  if op = OP_BIT_SHL then
    dim luShl as SmUInt, ruShl as SmUInt
    if TryGetExactNonNegativeSmUIntScalar(leftS, luShl) andalso TryGetExactNonNegativeSmUIntScalar(rightS, ruShl) then
      return ApplyStatusFromBoolean(TryShiftLeftSmUIntMaybeExact(outV, luShl, leftS.scalar, ruShl))
    end if
  end if

  if leftS.exactUIntValid andalso rightS.exactUIntValid then
    dim lu as SmUInt = leftS.exactUInt
    dim ru as SmUInt = rightS.exactUInt
    select case op
      case OP_BIT_SHL
        return ApplyStatusFromBoolean(TryShiftLeftSmUIntMaybeExact(outV, lu, leftS.scalar, ru))
      case OP_BIT_SHR
        if ru > SmCUInt(SM_MAX_SHIFT) then return APPLY_FAIL
        ValueSetSmUInt(outV, lu shr CInt(ru))
        return APPLY_OK
      case OP_BIT_AND
        ValueSetSmUInt(outV, lu and ru)
        return APPLY_OK
      case OP_BIT_XOR
        ValueSetSmUInt(outV, lu xor ru)
        return APPLY_OK
      case OP_BIT_OR
        ValueSetSmUInt(outV, lu or ru)
        return APPLY_OK
      case OP_BIT_MOD
        if ru = SmCUInt(0) then return APPLY_FAIL
        ValueSetSmUInt(outV, lu mod ru)
        return APPLY_OK
    end select
  end if

  if op = OP_BIT_MOD then
    dim lNeg as Boolean, rNeg as Boolean
    dim lMag as SmUInt, rMag as SmUInt
    if TryGetExactSignMagnitudeScalar(leftS, lNeg, lMag) andalso TryGetExactSignMagnitudeScalar(rightS, rNeg, rMag) then
      if rMag = SmCUInt(0) then return APPLY_FAIL
      ValueSetFromSignMagnitude(outV, lNeg, lMag mod rMag)
      return APPLY_OK
    end if
    dim floatMod as Integer = TryApplyFloatModulo(leftS, rightS, outV)
    if floatMod = FLOAT_MOD_APPLIED then return APPLY_OK
    if floatMod = FLOAT_MOD_ZERO then return APPLY_FAIL
    if floatMod = FLOAT_MOD_RANGE then return MOD_ERR_RANGE
    SetParseErrorById(PARSE_ERR_MODULO_INTEGER_OPERANDS)
    return APPLY_FAIL
  end if

  if requiresIntegers then
    if (TryGetExactSmIntScalar(leftS, l) = FALSE) orelse (TryGetExactSmIntScalar(rightS, r) = FALSE) then
      SetParseErrorById(PARSE_ERR_BITWISE_INTEGER_OPERANDS)
      return APPLY_FAIL
    end if
  end if

  select case op
    case OP_BIT_SHL
      if r < 0 orelse r > SM_MAX_SHIFT then return APPLY_FAIL
      '' Out of SmInt range: float l * 2^r, same as the SmUInt overflow path.
      '' Bounds go through variables: fbc -arch x86_64 shifts the SM_INT_MIN const logically.
      dim shlLo as SmInt = SM_INT_MIN
      dim shlHi as SmInt = SM_INT_MAX
      shlLo = shlLo shr r
      shlHi = shlHi shr r
      if l < shlLo orelse l > shlHi then
        ValueSetScalar(outV, SmCFloat(l) * pow(2.0, SmCFloat(r)))
      else
        ValueSetSmInt(outV, l shl r)
      end if
    case OP_BIT_SHR
      if r < 0 orelse r > SM_MAX_SHIFT then return APPLY_FAIL
      ValueSetSmInt(outV, l shr r)
    case OP_BIT_AND
      ValueSetSmInt(outV, l and r)
    case OP_BIT_XOR
      ValueSetSmInt(outV, l xor r)
    case OP_BIT_OR
      ValueSetSmInt(outV, l or r)
    case else
      return APPLY_FAIL
  end select
  return APPLY_OK
end function

private function ValueApplyBinarySmInt(byref leftV as EvalValue, byref rightV as EvalValue, byval op as OperatorBitNameId, byref outV as EvalValue) as Integer
  return ApplyBinaryEvalPolicy(BSD_INT, leftV, rightV, 0, op, -1, outV, FALSE)
end function

'' Three-way compare of two sign-magnitude integers (zero is never negative).
private function CmpSignMagnitude(byval aNeg as Boolean, byval aMag as SmUInt, byval bNeg as Boolean, byval bMag as SmUInt) as Integer
  if aMag = SmCUInt(0) then aNeg = FALSE
  if bMag = SmCUInt(0) then bNeg = FALSE
  if aNeg <> bNeg then
    if aNeg then return -1
    return 1
  end if
  dim c as Integer = 0
  if aMag < bMag then
    c = -1
  elseif aMag > bMag then
    c = 1
  end if
  if aNeg then return -c
  return c
end function

'' Exact three-way compare of an integer (sign-magnitude) with a float that is not NaN.
private function CmpSignMagnitudeWithFloat(byval neg as Boolean, byval mag as SmUInt, byval f as SmFloat) as Integer
  if mag = SmCUInt(0) then neg = FALSE
  dim fa as SmFloat = abs(f)
  dim fNeg as Boolean = (f < 0) andalso (fa <> 0)
  if neg <> fNeg then
    if neg then return -1
    return 1
  end if
  dim c as Integer = 0
  if fa >= SM_FLOAT_SMUINT_BOUND then
    c = -1  '' |f| exceeds every SmUInt magnitude (this includes infinity)
  else
    dim fl as SmFloat = floor(fa)
    dim u as SmUInt = SmCUInt(fl)
    if mag < u then
      c = -1
    elseif mag > u then
      c = 1
    elseif fa > fl then
      c = -1
    end if
  end if
  if neg then return -c
  return c
end function

'' Real three-way compare, neither operand NaN. SmFloat is exact only below 2^mantissa; at or above it the exact
'' SmInt/SmUInt metadata decides, so 9007199254740993 > 9007199254740992 and uintmax - 1 < uintmax.
private function CmpRealScalars(byref sa as ScalarValue, byref sb as ScalarValue) as Integer
  if abs(sa.scalar) >= SM_MAX_EXACT_INT_FROM_FLOAT orelse abs(sb.scalar) >= SM_MAX_EXACT_INT_FROM_FLOAT then
    dim aNeg as Boolean, bNeg as Boolean
    dim aMag as SmUInt, bMag as SmUInt
    dim aExact as Boolean = TryGetExactSignMagnitudeScalar(sa, aNeg, aMag)
    dim bExact as Boolean = TryGetExactSignMagnitudeScalar(sb, bNeg, bMag)
    if aExact andalso bExact then return CmpSignMagnitude(aNeg, aMag, bNeg, bMag)
    if aExact then return CmpSignMagnitudeWithFloat(aNeg, aMag, sb.scalar)
    if bExact then return -CmpSignMagnitudeWithFloat(bNeg, bMag, sa.scalar)
  end if
  if sa.scalar < sb.scalar then return -1
  if sa.scalar > sb.scalar then return 1
  return 0
end function

'' NaN on a real or any complex Cartesian part (for unified compare / unordered / sort-first).
private function ScalarHasNanForCompare(byref s as ScalarValue) as Boolean
  if Parser_SupportComplexNumbers then
    dim re as SmFloat, im as SmFloat
    ScalarLoadCartesian(s, re, im)
    return IsNaNValue(re) orelse IsNaNValue(im)
  end if
  return IsNaNValue(s.scalar)
end function

'' One Cartesian part as a real scalar for CmpRealScalars (keeps exact metadata; does not invent it).
private sub ScalarProxyCartesianPartForCompare(byref src as ScalarValue, byval imagPart as Boolean, byref outSv as ScalarValue)
  dim tmp as EvalValue
  dim hasInt as Boolean
  dim hasUInt as Boolean
  if imagPart then
    ValueSetScalar(tmp, src.imag)
    hasInt = ScalarImagExactSmIntValid(src)
    hasUInt = ScalarImagExactSmUIntValid(src)
    if hasInt then tmp.scalarValue.exactInt = src.imagExactInt
    if hasUInt then tmp.scalarValue.exactUInt = src.imagExactUInt
  else
    ValueSetScalar(tmp, src.scalar)
    hasInt = ScalarExactSmIntValid(src)
    hasUInt = ScalarExactSmUIntValid(src)
    if hasInt then tmp.scalarValue.exactInt = src.exactInt
    if hasUInt then tmp.scalarValue.exactUInt = src.exactUInt
  end if
  if hasInt then
    ScalarSetExactSmIntValid(tmp.scalarValue, TRUE)
    tmp.scalarValue.scalarStorageKind = SSK_SMINT
  end if
  if hasUInt then
    ScalarSetExactSmUIntValid(tmp.scalarValue, TRUE)
    if hasInt = FALSE then tmp.scalarValue.scalarStorageKind = SSK_SMUINT
  end if
  outSv = tmp.scalarValue
end sub

private sub ScalarProxyRealPartForCompare(byref src as ScalarValue, byref outSv as ScalarValue)
  ScalarProxyCartesianPartForCompare(src, FALSE, outSv)
end sub

private sub ScalarProxyImagPartForCompare(byref src as ScalarValue, byref outSv as ScalarValue)
  ScalarProxyCartesianPartForCompare(src, TRUE, outSv)
end sub

private function CmpComplexScalarsViaRealParts(byref sa as ScalarValue, byref sb as ScalarValue, byref cmp as Integer) as Boolean
  dim ar as SmFloat, ai as SmFloat, br as SmFloat, bi as SmFloat
  ScalarLoadCartesian(sa, ar, ai)
  ScalarLoadCartesian(sb, br, bi)
  if IsNaNValue(ar) orelse IsNaNValue(ai) orelse IsNaNValue(br) orelse IsNaNValue(bi) then
    cmp = 1
    return TRUE
  end if
  dim aRe as ScalarValue, bRe as ScalarValue, aIm as ScalarValue, bIm as ScalarValue
  ScalarProxyRealPartForCompare(sa, aRe)
  ScalarProxyRealPartForCompare(sb, bRe)
  cmp = CmpRealScalars(aRe, bRe)
  if cmp <> 0 then return TRUE
  ScalarProxyImagPartForCompare(sa, aIm)
  ScalarProxyImagPartForCompare(sb, bIm)
  cmp = CmpRealScalars(aIm, bIm)
  return TRUE
end function

'' Time branch: exact ms integers; NaN on a non-time side uses the same policy as reals.
private function CmpTimeScalarPair(byref sa as ScalarValue, byref sb as ScalarValue, byref cmp as Integer, byval forSortOrder as Boolean) as Boolean
  dim ta as Boolean = ScalarIsTime(sa)
  dim tb as Boolean = ScalarIsTime(sb)
  dim aNan as Boolean = (ta = FALSE) andalso ScalarHasNanForCompare(sa)
  dim bNan as Boolean = (tb = FALSE) andalso ScalarHasNanForCompare(sb)
  if aNan orelse bNan then
    if forSortOrder then
      if aNan andalso bNan then
        cmp = 0
      elseif aNan then
        cmp = -1
      else
        cmp = 1
      end if
    else
      cmp = 0
    end if
    return TRUE
  end if
  dim lm as SmInt
  dim rm as SmInt
  dim aClass as Integer = 0
  dim bClass as Integer = 0
  if ta then
    lm = TimeTotalMsFromScalarValue(sa)
  else
    aClass = ScalarToSecondsMsForTimeOp(sa, lm)
    if aClass = 2 then
      lm = 0
      aClass = 0
    end if
  end if
  if tb then
    rm = TimeTotalMsFromScalarValue(sb)
  else
    bClass = ScalarToSecondsMsForTimeOp(sb, rm)
    if bClass = 2 then
      rm = 0
      bClass = 0
    end if
  end if
  if aClass <> bClass then
    if aClass > bClass then
      cmp = 1
    else
      cmp = -1
    end if
    return TRUE
  end if
  if lm < rm then
    cmp = -1
  elseif lm > rm then
    cmp = 1
  else
    cmp = 0
  end if
  return TRUE
end function

private function CmpScalarValuesForCompareEx(byref sa as ScalarValue, byref sb as ScalarValue, byref cmp as Integer, byval forSortOrder as Boolean) as Boolean
  dim ta as Boolean = ScalarIsTime(sa)
  dim tb as Boolean = ScalarIsTime(sb)
  dim ha as Boolean = Parser_SupportComplexNumbers andalso ScalarHasNonzeroImaginaryPart(sa)
  dim hb as Boolean = Parser_SupportComplexNumbers andalso ScalarHasNonzeroImaginaryPart(sb)
  if (ha orelse hb) andalso (ta orelse tb) then
    return FALSE
  end if

  if ta orelse tb then
    return CmpTimeScalarPair(sa, sb, cmp, forSortOrder)
  end if

  if ha orelse hb then
    return CmpComplexScalarsViaRealParts(sa, sb, cmp)
  end if

  dim aNan as Boolean = IsNaNValue(sa.scalar)
  dim bNan as Boolean = IsNaNValue(sb.scalar)
  if forSortOrder then
    if aNan then
      if bNan then
        cmp = 0
      else
        cmp = -1
      end if
      return TRUE
    end if
    if bNan then
      cmp = 1
      return TRUE
    end if
  elseif aNan orelse bNan then
    cmp = 0
    return TRUE
  end if
  cmp = CmpRealScalars(sa, sb)
  return TRUE
end function

private function CmpScalarValuesForCompare(byref sa as ScalarValue, byref sb as ScalarValue, byref cmp as Integer) as Boolean
  return CmpScalarValuesForCompareEx(sa, sb, cmp, FALSE)
end function

private function ScalarValuesEqualForCompare(byref a as ScalarValue, byref b as ScalarValue) as Boolean
  dim cmp as Integer
  if CmpScalarValuesForCompare(a, b, cmp) = FALSE then return FALSE
  return (cmp = 0)
end function

'' IEEE unordered NaN for comparison ops (not sort). Pure time vs time is never NaN;
'' time vs a NaN numeric still counts as unordered.
private function ScalarPairHasUnorderedNan(byref a as ScalarValue, byref b as ScalarValue) as Boolean
  dim ta as Boolean = ScalarIsTime(a)
  dim tb as Boolean = ScalarIsTime(b)
  if ta andalso tb then return FALSE
  if ta then return ScalarHasNanForCompare(b)
  if tb then return ScalarHasNanForCompare(a)
  if Parser_SupportComplexNumbers then
    dim ar as SmFloat, ai as SmFloat, br as SmFloat, bi as SmFloat
    ScalarLoadCartesian(a, ar, ai)
    ScalarLoadCartesian(b, br, bi)
    return IsNaNValue(ar) orelse IsNaNValue(ai) orelse IsNaNValue(br) orelse IsNaNValue(bi)
  end if
  return IsNaNValue(a.scalar) orelse IsNaNValue(b.scalar)
end function

'' Three-way compare with sort()'s NaN-first total order (real path).
private function CmpScalarValuesForSortOrder(byref sa as ScalarValue, byref sb as ScalarValue, byref cmp as Integer) as Boolean
  return CmpScalarValuesForCompareEx(sa, sb, cmp, TRUE)
end function

private function CompareEvalValuesEx(byref leftV as EvalValue, byref rightV as EvalValue, byref cmp as Integer, byval forSortOrder as Boolean, byval stopUnordered as Boolean, byref unorderedNan as Boolean) as Boolean
  unorderedNan = FALSE
  if Parser_SupportComplexNumbers = FALSE then
    if EvalValueHasNonzeroImaginary(leftV) orelse EvalValueHasNonzeroImaginary(rightV) then
      return FALSE
    end if
  end if

  dim na as Integer
  dim nb as Integer
  if leftV.kind = VK_SCALAR then
    na = 1
  else
    na = ValueArrayLen(leftV)
  end if
  if rightV.kind = VK_SCALAR then
    nb = 1
  else
    nb = ValueArrayLen(rightV)
  end if

  dim minLen as Integer = IIf(na < nb, na, nb)
  dim i as Integer
  dim lsv as ScalarValue
  dim rsv as ScalarValue
  dim c as Integer

  for i = 0 to minLen - 1
    if leftV.kind = VK_SCALAR then
      lsv = leftV.scalarValue
    else
      lsv = leftV.arr(lbound(leftV.arr) + i)
    end if
    if rightV.kind = VK_SCALAR then
      rsv = rightV.scalarValue
    else
      rsv = rightV.arr(lbound(rightV.arr) + i)
    end if
    if stopUnordered andalso ScalarPairHasUnorderedNan(lsv, rsv) then
      unorderedNan = TRUE
      return TRUE
    end if
    if CmpScalarValuesForCompareEx(lsv, rsv, c, forSortOrder) = FALSE then
      return FALSE
    end if
    if c <> 0 then
      cmp = c
      return TRUE
    end if
  next i

  if na < nb then
    cmp = -1
  elseif na > nb then
    cmp = 1
  else
    cmp = 0
  end if
  return TRUE
end function

private function CompareEvalValues(byref leftV as EvalValue, byref rightV as EvalValue, byref cmp as Integer) as Boolean
  dim unorderedNan as Boolean
  return CompareEvalValuesEx(leftV, rightV, cmp, FALSE, FALSE, unorderedNan)
end function

private function ComparisonOpIsTrue(byval op as OperatorCmpNameId, byval cmp as Integer) as Boolean
  select case op
    case OP_CMP_EQ
      return (cmp = 0)
    case OP_CMP_NE
      return (cmp <> 0)
    case OP_CMP_LT
      return (cmp < 0)
    case OP_CMP_LE
      return (cmp <= 0)
    case OP_CMP_GT
      return (cmp > 0)
    case OP_CMP_GE
      return (cmp >= 0)
  end select
  return FALSE
end function

private function ApplyComparison(byref leftV as EvalValue, byref rightV as EvalValue, byval op as OperatorCmpNameId, byref outV as EvalValue) as Boolean
  if gSession.syntaxCheckDepth > 0 then
    ValueSetSmInt(outV, 0)
    return TRUE
  end if
  if Parser_SupportComplexNumbers then
    dim hasIm as Boolean = EvalValueHasNonzeroImaginary(leftV) orelse EvalValueHasNonzeroImaginary(rightV)
    if hasIm then
      select case op
      case OP_CMP_LT, OP_CMP_LE, OP_CMP_GT, OP_CMP_GE
        SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
        return FALSE
      end select
      if EvalValueInvolvesTime(leftV) orelse EvalValueInvolvesTime(rightV) then
        SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
        return FALSE
      end if
    end if
  end if

  '' IEEE: NaN in a compared element makes the compare unordered. Only != / <> is true.
  dim cmp as Integer
  dim unorderedNan as Boolean
  if CompareEvalValuesEx(leftV, rightV, cmp, FALSE, TRUE, unorderedNan) = FALSE then
    return FALSE
  end if
  if unorderedNan then
    select case op
    case OP_CMP_NONE
      return FALSE
    case OP_CMP_NE
      ValueSetSmInt(outV, 1)
    case else
      ValueSetSmInt(outV, 0)
    end select
    return TRUE
  end if
  if op = OP_CMP_NONE then return FALSE
  if ComparisonOpIsTrue(op, cmp) then
    ValueSetSmInt(outV, 1)
  else
    ValueSetSmInt(outV, 0)
  end if
  return TRUE
end function

private function EvalValueIsTruthy(byref v as EvalValue) as Boolean
  if v.kind = VK_ARRAY then
    return (ValueArrayLen(v) > 0)
  end if
  dim tr as SmFloat
  dim ti as SmFloat
  ScalarLoadCartesian(v.scalarValue, tr, ti)
  if IsNaNValue(tr) orelse IsNaNValue(ti) then return FALSE
  return (tr <> 0.0) orelse (ti <> 0.0)
end function

private sub ValueSetBoolResult(byval b as Boolean, byref outV as EvalValue)
  if b then
    ValueSetSmInt(outV, 1)
  else
    ValueSetSmInt(outV, 0)
  end if
end sub

private function ApplySmIntParserOp(byref leftV as EvalValue, byref rightV as EvalValue, byval op as OperatorBitNameId, byref outV as EvalValue) as Boolean
  if gSession.syntaxCheckDepth > 0 then
    ValueSetSmInt(outV, 0)
    return TRUE
  end if
  dim st as Integer = ValueApplyBinarySmInt(leftV, rightV, op, outV)
  if st <> APPLY_OK then
    if gSession.parseError = FALSE andalso op = OP_BIT_MOD andalso st = MOD_ERR_RANGE then
      SetParseErrorById(PARSE_ERR_NUMERIC_ERROR_IN_EXPRESSION)
    else
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    end if
    return FALSE
  end if
  return TRUE
end function

private function ApplyBinaryParserOp(byref leftV as EvalValue, byref rightV as EvalValue, byval op as UByte, byref outV as EvalValue) as Boolean
  if gSession.syntaxCheckDepth > 0 then
    ValueSetSmInt(outV, 0)
    return TRUE
  end if
  if ApplyBinaryEvalPolicy(BSD_NUMERIC, leftV, rightV, op, OP_BIT_NONE, -1, outV, TRUE) <> APPLY_OK then
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    return FALSE
  end if
  return TRUE
end function

private sub ApplySmIntParserOpInPlace(byref leftV as EvalValue, byref rightV as EvalValue, byval op as OperatorBitNameId)
  dim outV as EvalValue
  if ApplySmIntParserOp(leftV, rightV, op, outV) then leftV = outV
end sub

private sub ApplyBinaryParserOpInPlace(byref leftV as EvalValue, byref rightV as EvalValue, byval op as UByte)
  dim outV as EvalValue
  if ApplyBinaryParserOp(leftV, rightV, op, outV) then leftV = outV
end sub

private sub ApplyComparisonParserOpInPlace(byref leftV as EvalValue, byref rightV as EvalValue, byval op as OperatorCmpNameId)
  dim outV as EvalValue
  if ApplyComparison(leftV, rightV, op, outV) = FALSE then
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
  else
    leftV = outV
  end if
end sub

declare function ArgWalkNextPosition(args() as EvalValue, byref argIdx as Integer, byref elemIdx as Integer, byref srcArgIdx as Integer, byref srcElemIdx as Integer, byref isScalar as Boolean) as Boolean
declare function ArgScalarWalkNext(args() as EvalValue, byref argIdx as Integer, byref elemIdx as Integer, byref outV as SmFloat) as Boolean
declare function ArgScalarValueWalkNext(args() as EvalValue, byref argIdx as Integer, byref elemIdx as Integer, byref outV as ScalarValue) as Boolean

private function TryBuiltinMapBinaryTwoArgCore(args() as EvalValue, byref fnName as String, byval fnId as Integer, byval rejectComplex as Boolean, byref outV as EvalValue) as Boolean
  if EvalValueInvolvesTime(args(0)) orelse EvalValueInvolvesTime(args(1)) then
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    return FALSE
  end if
  if rejectComplex andalso Parser_SupportComplexNumbers then
    if EvalValueHasNonzeroImaginary(args(0)) orelse EvalValueHasNonzeroImaginary(args(1)) then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return FALSE
    end if
  end if
  return ApplyScalarBinaryMathFunctionValues(args(0), args(1), fnId, outV)
end function

private function ArgsContainNonFinite(args() as EvalValue) as Boolean
  dim argIdx as Integer = lbound(args)
  dim elemIdx as Integer = -1
  dim item as SmFloat
  while ArgScalarWalkNext(args(), argIdx, elemIdx, item)
    if IsNonFiniteValue(item) then return TRUE
  wend
  return FALSE
end function

private function ScalarIntegerRepresentableForFormat(byref sv as ScalarValue, byval allowNonFiniteForFormat as Boolean) as Boolean
  dim ar as SmFloat, ai as SmFloat
  ScalarLoadCartesian(sv, ar, ai)

  if IsNonFiniteValue(ar) then
    if allowNonFiniteForFormat = FALSE then return FALSE
  else
    if (sv.exactIntValid = FALSE) andalso (sv.exactUIntValid = FALSE) then
      dim tmpRe as String
      if FormatHexScalar(ar, tmpRe, TRUE) = FALSE then return FALSE
    end if
  end if

  if Parser_SupportComplexNumbers = FALSE then return TRUE
  if ScalarHasNonzeroImaginaryPart(sv) = FALSE then return TRUE

  if IsNonFiniteValue(ai) then return allowNonFiniteForFormat

  if ScalarImagExactSmIntValid(sv) orelse ScalarImagExactSmUIntValid(sv) then return TRUE

  dim tmpIm as SmInt
  return TryGetExactSmIntFromFloat(ai, tmpIm)
end function

private function ValidateIntegerRepresentableArgs(args() as EvalValue, byref fnName as String, byval allowNonFiniteForFormat as Boolean) as Boolean
  dim argIdx as Integer = lbound(args)
  dim elemIdx as Integer = -1
  dim sv as ScalarValue
  while ArgScalarValueWalkNext(args(), argIdx, elemIdx, sv)
    if ScalarIntegerRepresentableForFormat(sv, allowNonFiniteForFormat) = FALSE then
      SetIntegerValuesError(fnName)
      return FALSE
    end if
  wend
  return TRUE
end function

private function ValidateBuiltinCallArgs(byval fnId as Integer, byref fnName as String, args() as EvalValue) as Boolean
  if HasBuiltinFlag(fnId, BUILTIN_FLAG_FORMAT) then
    dim argI as Integer
    for argI = lbound(args) to ubound(args)
      if EvalValueInvolvesTime(args(argI)) then
        SetIntegerValuesError(fnName)
        return FALSE
      end if
    next argI
    return ValidateIntegerRepresentableArgs(args(), fnName, TRUE)
  end if
  if HasBuiltinFlag(fnId, BUILTIN_FLAG_INTEGER_ONLY) then
    return ValidateIntegerRepresentableArgs(args(), fnName, FALSE)
  end if
  if HasBuiltinFlag(fnId, BUILTIN_FLAG_NON_CALCULATING) then
    return TRUE
  end if
  if HasBuiltinFlag(fnId, BUILTIN_FLAG_FINITE_REQUIRED) andalso ArgsContainNonFinite(args()) then
    SetNumericErrorInFunction(fnName)
    return FALSE
  end if
  return TRUE
end function

private function IsPercentageTail() as Boolean
  dim p as ZString ptr = gSession.pStream
  while (p[0] = CHAR_SPACE) orelse (p[0] = CHAR_TAB) orelse (p[0] = CHAR_LF) orelse (p[0] = CHAR_CR)
    p += 1
  wend

  dim ch as UByte = p[0]
  if (ch = CHAR_NUL) orelse (ch = CHAR_RPAREN) orelse (ch = CHAR_RBRACKET) orelse (ch = CHAR_RBRACE) _
     orelse (ch = CHAR_COMMA) orelse (ch = CHAR_SEMICOLON) then
    return TRUE
  end if
  if (ch = CHAR_PLUS) orelse (ch = CHAR_MINUS) orelse (ch = CHAR_ASTERISK) orelse (ch = CHAR_DIVIDE) orelse (ch = CHAR_CARET) _
     orelse (ch = CHAR_LESS_THAN) orelse (ch = CHAR_GREATER_THAN) orelse (ch = CHAR_EQUALS) orelse (ch = CHAR_EXCLAMATION) _
     orelse (ch = CHAR_AMPERSAND) orelse (ch = CHAR_PIPE) then
    return TRUE
  end if
  return FALSE
end function

private sub TryApplyTightImagSuffixToEvalValue(byref v as EvalValue)
  if Parser_SupportComplexNumbers = FALSE then exit sub
  if gSession.pStream[0] = CHAR_LC_I orelse gSession.pStream[0] = CHAR_I then
    dim peekIdent as UByte = gSession.pStream[1]
    if IsIdentChar(peekIdent) = FALSE then
      gSession.pStream += 1
      if v.kind = VK_ARRAY then
        dim imagUnit as EvalValue
        dim outV as EvalValue
        ValueSetImagUnit(imagUnit)
        if ValueApplyBinary(v, imagUnit, CHAR_ASTERISK, outV) = FALSE then
          SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
        else
          v = outV
        end if
      else
        dim imagV as EvalValue
        ValueSetPureImaginaryFromMagnitudeScalar(imagV, v.scalarValue)
        v = imagV
      end if
    end if
  end if
end sub

private sub TryOverrideBareImagUnitIdent(byref v as EvalValue, byval firstB as UByte, byref nam as String)
  if Parser_SupportComplexNumbers = FALSE then exit sub
  if len(nam) > 1 then exit sub
  if firstB <> CHAR_LC_I andalso firstB <> CHAR_I then exit sub
  ValueSetImagUnit(v)
end sub

private function IsImplicitMulStart() as Boolean
  if gSession.pStream[0] = CHAR_LPAREN then return TRUE
  return FALSE
end function

private function TryParsePrefixedSmUIntLiteral(byval prefixChar as UByte, byval radix as SmUInt, byref outV as SmUInt) as Boolean
  dim p as ZString ptr = gSession.pStream
  if p[0] <> CHAR_DIGIT_0 then return FALSE
  dim prefixUpper as UByte = prefixChar
  if prefixUpper >= CHAR_LC_A andalso prefixUpper <= CHAR_LC_Z then
    prefixUpper -= (CHAR_LC_A - CHAR_A)
  end if
  if p[1] <> prefixChar andalso p[1] <> prefixUpper then return FALSE
  p += 2
  dim parsed as SmUInt = 0
  dim digits as Integer = 0
  while TRUE
    dim c as UByte = p[0]
    dim d as Integer = -1
    if c >= CHAR_DIGIT_0 andalso c <= CHAR_DIGIT_9 then
      d = c - CHAR_DIGIT_0
    elseif c >= CHAR_LC_A andalso c <= CHAR_LC_F then
      d = 10 + (c - CHAR_LC_A)
    elseif c >= CHAR_A andalso c <= CHAR_F then
      d = 10 + (c - CHAR_A)
    else
      exit while
    end if
    if d < 0 orelse SmCUInt(d) >= radix then exit while
    if parsed > ((SM_UINT_MAX - SmCUInt(d)) \ radix) then
      return FALSE
    end if
    parsed = parsed * radix + SmCUInt(d)
    digits += 1
    p += 1
  wend
  if digits = 0 then return FALSE
  gSession.pStream = p
  outV = parsed
  return TRUE
end function

declare function TryBuiltinDispatchWithTime(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
declare function TryBuiltinDispatchWithComplex(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
declare function TryEvaluateBuiltinAggregate(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
declare function TryApproximateRational(byval x as SmFloat, byref num as SmInt, byref den as SmUInt) as Boolean
declare sub ValueSetRationalReduced(byref outV as EvalValue, byval num as SmInt, byval den as SmUInt)
declare function TryBuiltinSortby(byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
declare function TryBuiltinRatio(byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
declare function TryParseUnaryFunctionCallArguments(args() as EvalValue, byref argsCount as Integer, byref argsCap as Integer, byref expectsOne as String, byref expectsUnary as String) as Boolean
declare function TryParseUnaryFunctionRef(byref outV as EvalValue, byref expectsOne as String, byref expectsUnary as String) as Boolean
declare function TryBuiltinFilter(byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
declare function TryDispatchBuiltinCall(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
declare function TryEvaluateStatementCore(byref exprInput as String, byref result as SmFloat, byref resultText as String, byref isArray as Boolean, byval suppressTailHint as Boolean) as Boolean
declare function IsStmtUdfDefinitionAt(byref stmt as String) as Boolean
declare function TrySingleArgPassthroughOrCollect(args() as EvalValue, byref fnName as String, byval reverseSingleArray as Boolean, byref outV as EvalValue, vals() as ScalarValue, byref c as Integer) as Integer

'' O(argc) capacity from arg shapes (no per-element walk).
private function CountFlattenedArgs(args() as EvalValue) as Integer
  if ubound(args) = -1 then return 0
  dim count as Integer = 0
  dim i as Integer
  for i = lbound(args) to ubound(args)
    if args(i).kind = VK_SCALAR then
      count += 1
    else
      count += ValueArrayLen(args(i))
    end if
  next i
  return count
end function

private function CollectArgsAsFlat(args() as EvalValue, flat() as SmFloat) as Integer
  dim count as Integer = CountFlattenedArgs(args())
  if count <= 0 then return 0
  redim flat(0 to count - 1)

  dim flatPos as Integer = 0
  dim argIdx as Integer = lbound(args)
  dim elemIdx as Integer = -1
  dim item as SmFloat
  while ArgScalarWalkNext(args(), argIdx, elemIdx, item)
    flat(flatPos) = item
    flatPos += 1
  wend
  return count
end function

private function CollectRequiredArgsAsFlat(args() as EvalValue, flat() as SmFloat, byref fnName as String) as Integer
  dim count as Integer = CollectArgsAsFlat(args(), flat())
  if count <= 0 then
    SetAtLeastOneArgError(fnName)
    return 0
  end if
  return count
end function

private function CollectArgsAsScalarValues(args() as EvalValue, vals() as ScalarValue) as Integer
  dim count as Integer = CountFlattenedArgs(args())
  if count <= 0 then return 0
  redim vals(0 to count - 1)

  dim outPos as Integer = 0
  dim argIdx as Integer = lbound(args)
  dim elemIdx as Integer = -1
  dim item as ScalarValue
  while ArgScalarValueWalkNext(args(), argIdx, elemIdx, item)
    vals(outPos) = item
    outPos += 1
  wend
  return count
end function

private function CopySingleArgToScalarValues(byref a as EvalValue, vals() as ScalarValue, byval reverseOrder as Boolean) as Integer
  if a.kind = VK_SCALAR then
    redim vals(0 to 0)
    vals(0) = a.scalarValue
    return 1
  end if
  dim c as Integer = ValueArrayLen(a)
  if c <= 0 then return 0
  redim vals(0 to c - 1)
  dim i as Integer
  if reverseOrder then
    for i = 0 to c - 1
      vals(i) = a.arr(ubound(a.arr) - i)
    next i
  else
    for i = 0 to c - 1
      vals(i) = a.arr(lbound(a.arr) + i)
    next i
  end if
  return c
end function

private function ArgWalkNextPosition(args() as EvalValue, byref argIdx as Integer, byref elemIdx as Integer, byref srcArgIdx as Integer, byref srcElemIdx as Integer, byref isScalar as Boolean) as Boolean
  if ubound(args) = -1 then return FALSE
  do while argIdx <= ubound(args)
    if args(argIdx).kind = VK_SCALAR then
      srcArgIdx = argIdx
      srcElemIdx = -1
      isScalar = TRUE
      argIdx += 1
      elemIdx = -1
      return TRUE
    else
      if elemIdx = -1 then elemIdx = lbound(args(argIdx).arr)
      if elemIdx <= ubound(args(argIdx).arr) then
        srcArgIdx = argIdx
        srcElemIdx = elemIdx
        isScalar = FALSE
        elemIdx += 1
        return TRUE
      end if
      argIdx += 1
      elemIdx = -1
    end if
  loop
  return FALSE
end function

private function ArgScalarWalkNext(args() as EvalValue, byref argIdx as Integer, byref elemIdx as Integer, byref outV as SmFloat) as Boolean
  dim srcArgIdx as Integer
  dim srcElemIdx as Integer
  dim isScalar as Boolean
  if ArgWalkNextPosition(args(), argIdx, elemIdx, srcArgIdx, srcElemIdx, isScalar) = FALSE then return FALSE
  if isScalar then
    outV = args(srcArgIdx).scalar
  else
    outV = args(srcArgIdx).arr(srcElemIdx).scalar
  end if
  return TRUE
end function

private function ArgScalarValueWalkNext(args() as EvalValue, byref argIdx as Integer, byref elemIdx as Integer, byref outV as ScalarValue) as Boolean
  dim srcArgIdx as Integer
  dim srcElemIdx as Integer
  dim isScalar as Boolean
  if ArgWalkNextPosition(args(), argIdx, elemIdx, srcArgIdx, srcElemIdx, isScalar) = FALSE then return FALSE
  if isScalar then
    outV = args(srcArgIdx).scalarValue
  else
    outV = args(srcArgIdx).arr(srcElemIdx)
  end if
  return TRUE
end function

'' Exact integer metadata for min/max winner tie-break (not render-rational storage).
private function ScalarHasExactIntegerMetadata(byref sv as ScalarValue) as Boolean
  if ScalarHasRenderRational(sv) then return FALSE
  return ScalarExactSmIntValid(sv) orelse ScalarExactSmUIntValid(sv)
end function

private function ScalarMinMaxShouldPreferOnTie(byref winner as ScalarValue, byref candidate as ScalarValue) as Boolean
  if ScalarHasExactIntegerMetadata(candidate) = FALSE then return FALSE
  if ScalarHasExactIntegerMetadata(winner) then return FALSE
  return TRUE
end function

private function TryMinMaxPreserveWinner(args() as EvalValue, byval wantMin as Boolean, byref outV as EvalValue) as Boolean
  dim argIdx as Integer = lbound(args)
  dim elemIdx as Integer = -1
  dim sv as ScalarValue
  dim winnerSv as ScalarValue
  dim hasWinner as Boolean = FALSE
  dim hasNonNanWinner as Boolean = FALSE
  dim itemCount as Integer = 0
  while ArgScalarValueWalkNext(args(), argIdx, elemIdx, sv)
    itemCount += 1
    dim v as SmFloat = ScalarNumericReal(sv)
    if IsNaNValue(v) then
      if hasNonNanWinner = FALSE andalso hasWinner = FALSE then
        winnerSv = sv
        hasWinner = TRUE
      end if
    else
      if hasWinner = FALSE orelse IsNaNValue(ScalarNumericReal(winnerSv)) then
        winnerSv = sv
        hasWinner = TRUE
        hasNonNanWinner = TRUE
      else
        dim cmp as Integer = CmpRealScalars(sv, winnerSv)
        if (wantMin andalso cmp < 0) orelse (wantMin = FALSE andalso cmp > 0) then
          winnerSv = sv
          hasNonNanWinner = TRUE
        elseif cmp = 0 then
          if ScalarMinMaxShouldPreferOnTie(winnerSv, sv) then winnerSv = sv
        end if
      end if
    end if
  wend
  if itemCount <= 0 then return FALSE
  EvalScalarFromScalarValue(winnerSv, outV)
  return TRUE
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

'' sum / min / max over exact integers. useUInt selects the SmUInt walk; otherwise the signed walk.
'' Overflow returns FALSE so the caller can fall through to the float fold. Product is not this walk.
private function TryAggFoldExactSumMinMax(args() as EvalValue, byval fnId as Integer, byval useUInt as Boolean, byref outV as EvalValue) as Boolean
  dim argIdx as Integer = lbound(args)
  dim elemIdx as Integer = -1
  dim sv as ScalarValue
  dim accU as SmUInt = 0
  dim accI as SmInt = 0
  dim hasBest as Boolean = FALSE
  dim bestU as SmUInt
  dim bestI as SmInt
  dim isSum as Boolean = (fnId = FUNC_SUM)
  dim wantMin as Boolean = (fnId = FUNC_MIN)
  while ArgScalarValueWalkNext(args(), argIdx, elemIdx, sv)
    if useUInt then
      dim u2 as SmUInt
      TryGetExactNonNegativeSmUIntScalar(sv, u2)
      if isSum then
        dim nextU as SmUInt
        if TryAddSmUIntChecked(accU, u2, nextU) = FALSE then return FALSE
        accU = nextU
      elseif wantMin then
        if (hasBest = FALSE) orelse (u2 < bestU) then
          bestU = u2
          hasBest = TRUE
        end if
      elseif (hasBest = FALSE) orelse (u2 > bestU) then
        bestU = u2
        hasBest = TRUE
      end if
    else
      dim i2 as SmInt
      TryGetExactSignedIntNoSmUIntWrapScalar(sv, i2)
      if isSum then
        dim nextI as SmInt
        if TryAddSmInt(accI, i2, nextI) = FALSE then return FALSE
        accI = nextI
      elseif wantMin then
        if (hasBest = FALSE) orelse (i2 < bestI) then
          bestI = i2
          hasBest = TRUE
        end if
      elseif (hasBest = FALSE) orelse (i2 > bestI) then
        bestI = i2
        hasBest = TRUE
      end if
    end if
  wend
  if isSum then
    if useUInt then ValueSetSmUInt(outV, accU) else ValueSetSmInt(outV, accI)
  else
    if useUInt then ValueSetSmUInt(outV, bestU) else ValueSetSmInt(outV, bestI)
  end if
  return TRUE
end function

'' sum / product / min / max: preserve exact SmUInt/SmInt metadata when every operand carries exact integer state.
private function TryAggSimpleExactInteger(args() as EvalValue, byval fnId as Integer, byref outV as EvalValue) as Boolean
  dim argIdx as Integer = lbound(args)
  dim elemIdx as Integer = -1
  dim sv as ScalarValue
  dim allNnU as Boolean = TRUE
  dim allSwI as Boolean = TRUE
  dim gotAny as Boolean = FALSE
  while ArgScalarValueWalkNext(args(), argIdx, elemIdx, sv)
    gotAny = TRUE
    dim uProbe as SmUInt
    dim liProbe as SmInt
    dim nnU as Boolean = TryGetExactNonNegativeSmUIntScalar(sv, uProbe)
    dim swI as Boolean = TryGetExactSignedIntNoSmUIntWrapScalar(sv, liProbe)
    if (nnU = FALSE) andalso (swI = FALSE) then return FALSE
    if nnU = FALSE then allNnU = FALSE
    if swI = FALSE then allSwI = FALSE
  wend
  if gotAny = FALSE then return FALSE

  if fnId = FUNC_PRODUCT then
    argIdx = lbound(args)
    elemIdx = -1
    dim productMag as SmUInt = 1
    dim isNegativeProduct as Boolean = FALSE
    while ArgScalarValueWalkNext(args(), argIdx, elemIdx, sv)
      dim termMag as SmUInt
      if TryGetExactNonNegativeSmUIntScalar(sv, termMag) then
        ' termMag already contains the unsigned magnitude.
      else
        dim termI as SmInt
        if TryGetExactSignedIntNoSmUIntWrapScalar(sv, termI) = FALSE then return FALSE
        if termI < 0 then
          isNegativeProduct = not isNegativeProduct
          if termI = SM_INT_MIN then
            termMag = SM_INT_MIN_MAG
          else
            termMag = SmCUInt(-termI)
          end if
        else
          termMag = SmCUInt(termI)
        end if
      end if

      dim nextMag as SmUInt
      if TryMulSmUIntChecked(productMag, termMag, nextMag) = FALSE then return FALSE
      productMag = nextMag
    wend
    if isNegativeProduct then
      if productMag > SM_INT_MIN_MAG then return FALSE
      if productMag = SM_INT_MIN_MAG then
        ValueSetSmInt(outV, SM_INT_MIN)
      else
        ValueSetSmInt(outV, -SmCInt(productMag))
      end if
    else
      ValueSetSmUInt(outV, productMag)
    end if
    return TRUE
  end if

  if allNnU then
    return TryAggFoldExactSumMinMax(args(), fnId, TRUE, outV)
  elseif allSwI then
    return TryAggFoldExactSumMinMax(args(), fnId, FALSE, outV)
  end if
  return FALSE
end function

private function ExpandUnpackedArgs(argsIn() as EvalValue, argsOut() as EvalValue) as Integer
  dim outCount as Integer = 0
  dim i as Integer, j as Integer
  dim hasExpandMarkers as Boolean = FALSE
  erase argsOut
  if ubound(argsIn) = -1 then return 0

  ' Pre-count once and allocate once to avoid repeated redim preserve.
  for i = lbound(argsIn) to ubound(argsIn)
    if argsIn(i).expandArgs then hasExpandMarkers = TRUE
    if argsIn(i).expandArgs andalso argsIn(i).kind = VK_ARRAY then
      outCount += ValueArrayLen(argsIn(i))
    else
      outCount += 1
    end if
  next i
  if hasExpandMarkers = FALSE then return 0
  if outCount <= 0 then return 0
  redim argsOut(0 to outCount - 1)

  dim outPos as Integer = 0
  for i = lbound(argsIn) to ubound(argsIn)
    if argsIn(i).expandArgs then
      if argsIn(i).kind = VK_ARRAY then
        for j = lbound(argsIn(i).arr) to ubound(argsIn(i).arr)
          EvalScalarFromScalarValue(argsIn(i).arr(j), argsOut(outPos))
          outPos += 1
        next j
      else
        argsOut(outPos) = argsIn(i)
        argsOut(outPos).expandArgs = FALSE
        outPos += 1
      end if
    else
      argsOut(outPos) = argsIn(i)
      outPos += 1
    end if
  next i

  return outPos
end function

private sub NormalizeCallArgs(args() as EvalValue)
  dim expandedArgs() as EvalValue
  dim expandedCount as Integer = ExpandUnpackedArgs(args(), expandedArgs())
  if expandedCount <= 0 then exit sub
  erase args
  redim args(0 to expandedCount - 1)
  for i as Integer = 0 to expandedCount - 1
    args(i) = expandedArgs(i)
  next i
end sub

private sub EnsureEvalArgsCapacity(args() as EvalValue, byref argsCount as Integer, byref argsCap as Integer)
  if argsCount < argsCap then exit sub
  if argsCap = 0 then
    argsCap = 4
  else
    argsCap = argsCap * 2
  end if
  if argsCount = 0 then
    redim args(0 to argsCap - 1)
  else
    redim preserve args(0 to argsCap - 1)
  end if
end sub

private sub AppendEvalArg(args() as EvalValue, byref argsCount as Integer, byref argsCap as Integer, byref value as EvalValue)
  EnsureEvalArgsCapacity(args(), argsCount, argsCap)
  args(argsCount) = value
  argsCount += 1
end sub

private function TryParseCallArguments(args() as EvalValue, byref argsCount as Integer, byref argsCap as Integer) as Boolean
  if gSession.pStream[0] = CHAR_COMMA then
    SetParseErrorById(PARSE_ERR_UNEXPECTED_COMMA)
    return FALSE
  end if
  if gSession.pStream[0] = CHAR_RPAREN then
    return TRUE
  end if
  do
    dim a as EvalValue = NestEval()
    if gSession.parseError then return FALSE
    AppendEvalArg(args(), argsCount, argsCap, a)
    SkipSpaces()
    dim hasComma as Boolean
    if TryConsumeCommaArgSeparator(hasComma) = FALSE then return FALSE
    if hasComma = FALSE then exit do
  loop
  return TRUE
end function

private sub ValueSetFunctionRef(byref outV as EvalValue, byref nameText as String)
  ValueClearLambdaPayload(outV)
  outV.kind = VK_FUNCTION_REF
  outV.flags = 0
  outV.funcRefName = lcase(nameText)
end sub

private sub ValueSetInlineLambda(byref outV as EvalValue, fnParams() as string, byref lamBody as string)
  erase outV.arr
  outV.funcRefName = ""
  outV.kind = VK_INLINE_LAMBDA
  outV.flags = 0
  if ubound(fnParams) >= lbound(fnParams) then
    redim outV.lambdaParams(lbound(fnParams) to ubound(fnParams))
    dim i as Integer
    for i = lbound(fnParams) to ubound(fnParams)
      outV.lambdaParams(i) = fnParams(i)
    next i
  else
    erase outV.lambdaParams
  end if
  outV.lambdaBody = lamBody
end sub

private function IsIneligibleUnaryBuiltin(byval fnId as Integer) as Boolean
  select case fnId
    case FUNC_RAND, FUNC_POW, FUNC_ATAN2, FUNC_HYPOT, FUNC_GCD, FUNC_LCM, FUNC_NCR, FUNC_NPR, FUNC_MOD, FUNC_CLAMP, FUNC_LOG, FUNC_RANDOM, FUNC_IIF, FUNC_ISINSTANCE
      return TRUE
    case else: return FALSE
  end select
end function

private function IsEligibleUnaryFunctionName(byref funcName as String, byref errText as String, byref expectsUnary as String) as Boolean
  dim lowFn as String = lcase(funcName)
  dim fnId as Integer = TryFindBuiltinFunctionId(lowFn)
  if fnId >= 0 then
    if IsIneligibleUnaryBuiltin(fnId) then
      errText = expectsUnary
      return FALSE
    end if
    return TRUE
  end if
  dim idx as Integer = FindFunctionIndex(lowFn)
  if idx < 0 then
    dim boundVar as EvalValue
    if GetVariable(lowFn, boundVar) then
      errText = expectsUnary
      return FALSE
    end if
    errText = FB_STR_UNKNOWN_FUNCTION_COLON & funcName
    return FALSE
  end if
  dim pCount as Integer = 0
  if ubound(userFunctions(idx).params) >= lbound(userFunctions(idx).params) then
    pCount = ubound(userFunctions(idx).params) - lbound(userFunctions(idx).params) + 1
  end if
  if pCount <> 1 then
    errText = expectsUnary
    return FALSE
  end if
  return TRUE
end function

private function NetRoundParenDepthBetween(byval lo as ZString ptr, byval hiEx as ZString ptr) as Integer
  dim d as Integer = 0
  dim q as ZString ptr = lo
  while q < hiEx
    dim cu as UByte = q[0]
    if cu = CHAR_LPAREN then
      d += 1
    elseif cu = CHAR_RPAREN then
      d -= 1
    end if
    q += 1
  wend
  return d
end function

private function LambdaBodyTake(byref body as string, byval stopMode as Integer, byval lambdaArgStart as ZString ptr) as Boolean
  body = ""
  dim g as Integer = 0
  while gSession.pStream[0] <> CHAR_NUL
    dim cu as UByte = gSession.pStream[0]
    if g = 0 then
      select case stopMode
      case LAMBDA_BODY_UNTIL_RPAREN
        if cu = CHAR_RPAREN then return TRUE
      case LAMBDA_BODY_UNTIL_ARG_DELIM
        if (cu = CHAR_COMMA orelse cu = CHAR_RPAREN) andalso lambdaArgStart <> 0 then
          if NetRoundParenDepthBetween(lambdaArgStart, gSession.pStream) = 0 then return TRUE
        end if
      case LAMBDA_BODY_UNTIL_SEMICOLON_EOF
        if cu = CHAR_SEMICOLON then return TRUE
      end select
    end if
    select case cu
    case CHAR_LPAREN, CHAR_LBRACKET, CHAR_LBRACE
      g += 1
    case CHAR_RPAREN, CHAR_RBRACKET, CHAR_RBRACE
      g -= 1
      if g < 0 then return FALSE
    end select
    body &= chr(cu)
    gSession.pStream += 1
  wend
  return (stopMode = LAMBDA_BODY_UNTIL_SEMICOLON_EOF) _
      orelse (stopMode = LAMBDA_BODY_UNTIL_ARG_DELIM)
end function

'' Caller is on '('. Consumes the list and the closing ')'. On failure the caller rewinds.
private function TryConsumeParenthesizedIdentList(fnParams() as string, byval quiet as Boolean) as Boolean
  erase fnParams
  if gSession.pStream[0] <> CHAR_LPAREN then return FALSE
  gSession.pStream += 1
  SkipSpaces()
  if gSession.pStream[0] = CHAR_RPAREN then
    gSession.pStream += 1
    return TRUE
  end if
  do
    if IsIdentStartChar(asc(gSession.pStream[0])) = FALSE then
      if quiet = FALSE then SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
      return FALSE
    end if
    dim nm as string = ConsumeIdentTokenFromStream()
    if ubound(fnParams) < lbound(fnParams) then
      redim fnParams(0 to 0)
      fnParams(0) = nm
    else
      redim preserve fnParams(lbound(fnParams) to ubound(fnParams) + 1)
      fnParams(ubound(fnParams)) = nm
    end if
    SkipSpaces()
    if gSession.pStream[0] = CHAR_COMMA then
      gSession.pStream += 1
      SkipSpaces()
    elseif gSession.pStream[0] = CHAR_RPAREN then
      gSession.pStream += 1
      return TRUE
    else
      if quiet = FALSE then SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
      return FALSE
    end if
  loop
end function

private function TryConsumeLambdaParamList(fnParams() as string, byval quiet as Boolean) as Boolean
  erase fnParams
  SkipSpaces()
  if gSession.pStream[0] = CHAR_LPAREN then
    return TryConsumeParenthesizedIdentList(fnParams(), quiet)
  elseif IsIdentStartChar(asc(gSession.pStream[0])) then
    redim fnParams(0 to 0)
    fnParams(0) = ConsumeIdentTokenFromStream()
    SkipSpaces()
    while gSession.pStream[0] = CHAR_COMMA
      gSession.pStream += 1
      SkipSpaces()
      if IsIdentStartChar(asc(gSession.pStream[0])) = FALSE then
        if quiet = FALSE then SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
        return FALSE
      end if
      redim preserve fnParams(lbound(fnParams) to ubound(fnParams) + 1)
      fnParams(ubound(fnParams)) = ConsumeIdentTokenFromStream()
      SkipSpaces()
    wend
    return TRUE
  end if
  return FALSE
end function

private function TryParseLambdaInnerSuffix(fnParams() as string, byref body as string, byval bodyMode as Integer, byval lambdaArgStart as ZString ptr) as Boolean
  if TryConsumeLambdaParamList(fnParams(), TRUE) = FALSE then return FALSE
  SkipSpaces()
  if gSession.pStream[0] <> CHAR_COLON then return FALSE
  gSession.pStream += 1
  SkipSpaces()
  if gSession.unaryFuncParseErrorCol > 0 then gSession.unaryFuncBodyParseErrorCol = CurrentParseErrorColumn()
  return LambdaBodyTake(body, bodyMode, lambdaArgStart)
end function

#ifdef __FB_FUNC_VARS_OVERRIDE_GLOBALS__
private sub SaveFunctionVariableOverrides(byref savedCount as Integer, savedNames() as String)
  savedCount = gSession.functionVariableCount
  if savedCount > 0 then
    redim savedNames(0 to savedCount - 1)
    for iSaved as Integer = 0 to savedCount - 1
      savedNames(iSaved) = gSession.functionVariableNames(iSaved)
    next iSaved
  end if
end sub

private sub BindFunctionVariableOverrides(fnParams() as String)
  dim paramCount as Integer = 0
  if ubound(fnParams) >= lbound(fnParams) then paramCount = ubound(fnParams) - lbound(fnParams) + 1
  if paramCount <= 0 then exit sub
  dim nameBase as Integer = gSession.functionVariableCount
  redim preserve gSession.functionVariableNames(0 to nameBase + paramCount - 1)
  for iParam as Integer = 0 to paramCount - 1
    gSession.functionVariableNames(nameBase + iParam) = fnParams(lbound(fnParams) + iParam)
  next iParam
  gSession.functionVariableCount = nameBase + paramCount
end sub

private sub RestoreFunctionVariableOverrides(byval savedCount as Integer, savedNames() as String)
  if savedCount > 0 then
    redim gSession.functionVariableNames(0 to savedCount - 1)
    for iSaved as Integer = 0 to savedCount - 1
      gSession.functionVariableNames(iSaved) = savedNames(iSaved)
    next iSaved
  else
    erase gSession.functionVariableNames
  end if
  gSession.functionVariableCount = savedCount
end sub
#endif

'' Tokens, brackets, and call arity. Returns the raw parser error and the column inside body.
'' suppressTailHint forces the bare-name closer check off for this parse only.
private function ParseSyntaxCheckedBody(byref body as String, byref errText as String, byref bodyCol as Integer, byval suppressTailHint as Boolean) as Boolean
  dim savedStream as ZString ptr = gSession.pStream
  dim savedExprStart as ZString ptr = gSession.exprStart
  dim savedParseError as Boolean = gSession.parseError
  dim savedWasPercentage as Boolean = gSession.wasPercentage
  dim savedBaseCol as Integer = gSession.errorBaseCol
  dim savedLastErr as String = gSession.lastErrorText
  dim savedUnknownVars as String = gSession.unknownVarsText
  dim savedUnknownFuncs as String = gSession.unknownFuncsText
  dim savedSyntaxDepth as Integer = gSession.syntaxCheckDepth
  dim savedIifDefer as Integer = gSession.iifDeferCallArity
  dim savedSuppress as Boolean = gSession.suppressBareFunctionTailHint
  dim savedRootLoc as Boolean = gSession.rootErrorLocationEnabled

  '' Cap nested lambda/UDF syntax-checks with the same limit as bound-body eval depth so a
  '' chain of sortby/filter lambdas fails cleanly instead of overflowing the native stack.
  if savedSyntaxDepth >= BoundEvalDepthMaxEffective() then
    errText = FormatMaxEvaluationDepthReached("")
    bodyCol = 1
    return FALSE
  end if

  if suppressTailHint then gSession.suppressBareFunctionTailHint = TRUE
  gSession.lastErrorText = ""
  gSession.unknownVarsText = ""
  gSession.unknownFuncsText = ""
  gSession.errorBaseCol = 1
  gSession.rootErrorLocationEnabled = FALSE
  gSession.parseError = FALSE
  gSession.syntaxCheckDepth = savedSyntaxDepth + 1
  gSession.iifDeferCallArity = 0

  dim dummy as EvalValue
  dim runErr as Boolean = FALSE
  if gSession.nestDriveKind <> NEST_DRIVE_IDLE then
    '' Already inside a trampoline frame (e.g. inline-lambda finalize). Must not
    '' NestClearStack via NestRun; parse the isolated body with yield off.
    dim savedAllow as Boolean = gSession.nestAllowYield
    gSession.nestAllowYield = FALSE
    gSession.pStream = StrPtr(body)
    if gSession.pStream = 0 then gSession.pStream = NestStableEmptyZString()
    gSession.exprStart = gSession.pStream
    dummy = NestParseFrameBody()
    SkipSpaces()
    if gSession.parseError = FALSE andalso gSession.pStream[0] <> CHAR_NUL then
      SetParseErrorById(PARSE_ERR_UNEXPECTED_INPUT)
    end if
    gSession.nestAllowYield = savedAllow
    runErr = gSession.parseError
  else
    '' Idle: same trampoline driver as runtime eval (heap nests + soft cap).
    dim savedDrive as Integer = gSession.nestDriveKind
    gSession.nestDriveKind = NEST_DRIVE_SYNTAX
    runErr = NestRun(body, dummy)
    gSession.nestDriveKind = savedDrive
  end if

  dim ok as Boolean = TRUE
  errText = ""
  bodyCol = 0
  if runErr orelse gSession.parseError then
    ok = FALSE
    errText = gSession.lastErrorText
    if len(errText) = 0 then errText = FB_STR_FAILED_TO_PARSE_USER_FUNCTION_BODY
    bodyCol = CurrentParseErrorColumn()
  end if

  gSession.pStream = savedStream
  gSession.exprStart = savedExprStart
  gSession.parseError = savedParseError
  gSession.wasPercentage = savedWasPercentage
  gSession.errorBaseCol = savedBaseCol
  gSession.lastErrorText = savedLastErr
  gSession.unknownVarsText = savedUnknownVars
  gSession.unknownFuncsText = savedUnknownFuncs
  gSession.syntaxCheckDepth = savedSyntaxDepth
  gSession.iifDeferCallArity = savedIifDefer
  gSession.suppressBareFunctionTailHint = savedSuppress
  gSession.rootErrorLocationEnabled = savedRootLoc
  return ok
end function

'' Bind the parameter names, syntax-check the body, then restore the previous binding.
private function SyntaxCheckBodyWithParams(byref body as String, fnParams() as String, byref errText as String, byref bodyCol as Integer, byval suppressTailHint as Boolean) as Boolean
#ifdef __FB_FUNC_VARS_OVERRIDE_GLOBALS__
  dim savedFunctionVariableCount as Integer
  dim savedFunctionVariableNames() as String
  SaveFunctionVariableOverrides(savedFunctionVariableCount, savedFunctionVariableNames())
  BindFunctionVariableOverrides(fnParams())
#endif
  dim ok as Boolean = ParseSyntaxCheckedBody(body, errText, bodyCol, suppressTailHint)
#ifdef __FB_FUNC_VARS_OVERRIDE_GLOBALS__
  RestoreFunctionVariableOverrides(savedFunctionVariableCount, savedFunctionVariableNames())
#endif
  return ok
end function

private sub SyntaxCheckClearDeferredLambdas()
  gSession.syntaxCheckDeferredCount = 0
  erase gSession.syntaxCheckDeferredBodies
  erase gSession.syntaxCheckDeferredParamLists
  erase gSession.syntaxCheckDeferredEnclosing
end sub

private function SyntaxCheckJoinNameList(names() as String, byval nameCount as Integer) as String
  dim joined as String = ""
  dim pi as Integer
  for pi = 0 to nameCount - 1
    if pi > 0 then joined &= chr(1)
    joined &= names(pi)
  next pi
  return joined
end function

private sub SyntaxCheckEnqueueDeferredLambda(fnParams() as string, byref body as string)
  if gSession.syntaxCheckDeferredCount = 0 then
    redim gSession.syntaxCheckDeferredBodies(0 to 7)
    redim gSession.syntaxCheckDeferredParamLists(0 to 7)
    redim gSession.syntaxCheckDeferredEnclosing(0 to 7)
  elseif gSession.syntaxCheckDeferredCount > ubound(gSession.syntaxCheckDeferredBodies) then
    dim newCap as Integer = ubound(gSession.syntaxCheckDeferredBodies) * 2 + 1
    redim preserve gSession.syntaxCheckDeferredBodies(0 to newCap)
    redim preserve gSession.syntaxCheckDeferredParamLists(0 to newCap)
    redim preserve gSession.syntaxCheckDeferredEnclosing(0 to newCap)
  end if
  gSession.syntaxCheckDeferredBodies(gSession.syntaxCheckDeferredCount) = body
  dim joined as String = ""
  if ubound(fnParams) >= lbound(fnParams) then
    dim pi as Integer
    for pi = lbound(fnParams) to ubound(fnParams)
      if pi > lbound(fnParams) then joined &= chr(1)
      joined &= fnParams(pi)
    next pi
  end if
  gSession.syntaxCheckDeferredParamLists(gSession.syntaxCheckDeferredCount) = joined
#ifdef __FB_FUNC_VARS_OVERRIDE_GLOBALS__
  gSession.syntaxCheckDeferredEnclosing(gSession.syntaxCheckDeferredCount) = SyntaxCheckJoinNameList(gSession.functionVariableNames(), gSession.functionVariableCount)
#else
  gSession.syntaxCheckDeferredEnclosing(gSession.syntaxCheckDeferredCount) = ""
#endif
  gSession.syntaxCheckDeferredCount += 1
end sub

private sub SyntaxCheckSplitDeferredParams(byref joined as String, params() as String)
  erase params
  dim jn as Integer = len(joined)
  if jn = 0 then exit sub
  dim jp as UByte ptr = cast(UByte ptr, StrPtr(joined))
  dim n as Integer = 1
  dim i as Integer
  for i = 0 to jn - 1
    if jp[i] = 1 then n += 1
  next i
  redim params(0 to n - 1)
  dim startPos as Integer = 0
  dim idx as Integer = 0
  for i = 0 to jn
    if i = jn orelse jp[i] = 1 then
      params(idx) = mid(joined, startPos + 1, i - startPos)
      idx += 1
      startPos = i + 1
    end if
  next i
end sub

private function SyntaxCheckApplyInlineLambdaFailure(byref errText as String, byval bodyCol as Integer, byval savedBodyCol as Integer, byval savedFuncCol as Integer) as Boolean
  dim msg as String = StripErrorLocationSuffix(errText)
  if len(msg) = 0 then msg = FB_STR_FAILED_TO_PARSE_USER_FUNCTION_BODY
  dim col as Integer = UnaryBodyErrorColumn(savedBodyCol, bodyCol, msg)
  if col <= 0 andalso savedFuncCol > 0 then col = savedFuncCol
  gSession.lastErrorText = ""
  gSession.parseError = FALSE
  if col > 0 then
    SetParseErrorAtColumn(msg, col)
  else
    gSession.lastErrorText = msg
    gSession.parseError = TRUE
  end if
  return FALSE
end function

#ifdef __FB_FUNC_VARS_OVERRIDE_GLOBALS__
private sub SyntaxCheckSetFunctionVariableNames(names() as String)
  if ubound(names) >= lbound(names) then
    dim n as Integer = ubound(names) - lbound(names) + 1
    redim gSession.functionVariableNames(0 to n - 1)
    dim i as Integer
    for i = 0 to n - 1
      gSession.functionVariableNames(i) = names(lbound(names) + i)
    next i
    gSession.functionVariableCount = n
  else
    erase gSession.functionVariableNames
    gSession.functionVariableCount = 0
  end if
end sub
#endif

'' Tokens, brackets, and call arity only. Index, bitwise, and domain checks stay on the real call.
'' Nested lambdas found while checking are queued and checked iteratively (no OS recursion).
private function SyntaxCheckInlineLambdaBody(byref body as string, fnParams() as string) as Boolean
  dim savedSuppress as Boolean = gSession.suppressBareFunctionTailHint
  dim savedBracket as Integer = gSession.arrayIndexBracketDepth
  dim savedBodyCol as Integer = gSession.unaryFuncBodyParseErrorCol
  dim savedFuncCol as Integer = gSession.unaryFuncParseErrorCol
  dim savedDefer as Boolean = gSession.syntaxCheckDeferNestedLambdas
#ifdef __FB_FUNC_VARS_OVERRIDE_GLOBALS__
  dim savedFunctionVariableCount as Integer
  dim savedFunctionVariableNames() as String
  SaveFunctionVariableOverrides(savedFunctionVariableCount, savedFunctionVariableNames())
#endif

  gSession.suppressBareFunctionTailHint = TRUE
  gSession.arrayIndexBracketDepth = 0
  gSession.syntaxCheckDeferNestedLambdas = TRUE
  SyntaxCheckClearDeferredLambdas()

  dim errText as String
  dim bodyCol as Integer
  dim ok as Boolean = SyntaxCheckBodyWithParams(body, fnParams(), errText, bodyCol, TRUE)

  dim qi as Integer = 0
  do while ok andalso qi < gSession.syntaxCheckDeferredCount
    dim nestedParams() as String
    SyntaxCheckSplitDeferredParams(gSession.syntaxCheckDeferredParamLists(qi), nestedParams())
#ifdef __FB_FUNC_VARS_OVERRIDE_GLOBALS__
    dim enclosing() as String
    SyntaxCheckSplitDeferredParams(gSession.syntaxCheckDeferredEnclosing(qi), enclosing())
    SyntaxCheckSetFunctionVariableNames(enclosing())
#endif
    ok = SyntaxCheckBodyWithParams(gSession.syntaxCheckDeferredBodies(qi), nestedParams(), errText, bodyCol, TRUE)
    qi += 1
  loop

  SyntaxCheckClearDeferredLambdas()
  gSession.syntaxCheckDeferNestedLambdas = savedDefer
  gSession.suppressBareFunctionTailHint = savedSuppress
  gSession.arrayIndexBracketDepth = savedBracket
  gSession.unaryFuncBodyParseErrorCol = savedBodyCol
  gSession.unaryFuncParseErrorCol = savedFuncCol
#ifdef __FB_FUNC_VARS_OVERRIDE_GLOBALS__
  RestoreFunctionVariableOverrides(savedFunctionVariableCount, savedFunctionVariableNames())
#endif

  if ok then return TRUE
  return SyntaxCheckApplyInlineLambdaFailure(errText, bodyCol, savedBodyCol, savedFuncCol)
end function

private function TryFinalizeUnaryInlineLambda(fnParams() as string, byref body as string, byref outV as EvalValue, byref expectsUnary as String, byval checkSyntax as Boolean) as Boolean
  '' gSession.inlineLambdaSyntaxCheck is FALSE while reparsing a bound body already validated once:
  '' skip param-name / empty-body / syntax re-checks; still enforce unary arity.
  if gSession.inlineLambdaSyntaxCheck then
    dim nameErr as String
    if TryValidateParameterNames(fnParams(), nameErr) = FALSE then
      SetParseError(nameErr)
      return FALSE
    end if
  end if
  dim pcount as Integer = 0
  if ubound(fnParams) >= lbound(fnParams) then pcount = ubound(fnParams) - lbound(fnParams) + 1
  if pcount <> 1 then
    SetParseError(expectsUnary)
    return FALSE
  end if
  if gSession.inlineLambdaSyntaxCheck then
    if InlineLambdaBodyIsEffectivelyEmpty(body) then
      SetFunctionBodyIsEmptyError()
      return FALSE
    end if
  end if
  '' An unclosed call ends at NUL. Leave that missing-closer error to the caller.
  if checkSyntax andalso gSession.inlineLambdaSyntaxCheck then
    if gSession.syntaxCheckDeferNestedLambdas then
      '' Parent SyntaxCheckInlineLambdaBody drains these iteratively.
      SyntaxCheckEnqueueDeferredLambda(fnParams(), body)
    else
      if SyntaxCheckInlineLambdaBody(body, fnParams()) = FALSE then return FALSE
    end if
  end if
  ValueSetInlineLambda(outV, fnParams(), body)
  CopyUnaryFuncParseColumnsToEvalValue(outV)
  return TRUE
end function

private function TryParseWrappedParenLambdaSuffix(fnParams() as string, byref body as string, byval bodyMode as Integer) as Boolean
  dim saveOuter as ZString ptr = gSession.pStream
  if gSession.pStream[0] <> CHAR_LPAREN then return FALSE
  dim inner as ZString ptr = gSession.pStream + 1
  if PeekRhsMayBeLambdaSyntaxAt(inner) = FALSE then return FALSE
  gSession.pStream += 1
  if TryParseLambdaInnerSuffix(fnParams(), body, bodyMode, 0) = FALSE then
    gSession.pStream = saveOuter
    return FALSE
  end if
  SkipSpaces()
  if gSession.pStream[0] <> CHAR_RPAREN then
    gSession.pStream = saveOuter
    return FALSE
  end if
  gSession.pStream += 1
  SkipSpaces()
  return TRUE
end function

private function TryParseLambdaAssignmentRhs(fnParams() as string, byref lamBody as string) as Boolean
  erase fnParams
  lamBody = ""
  dim saveOuter as ZString ptr = gSession.pStream
  if PeekRhsMayBeLambdaSyntaxAt(saveOuter) = FALSE then return FALSE
  SkipSpaces()
  if TryParseWrappedParenLambdaSuffix(fnParams(), lamBody, LAMBDA_BODY_UNTIL_RPAREN) then
    if gSession.pStream[0] = CHAR_NUL orelse gSession.pStream[0] = CHAR_SEMICOLON then
      return TRUE
    end if
    gSession.pStream = saveOuter
    erase fnParams
    lamBody = ""
  end if
  SkipSpaces()
  if TryParseLambdaInnerSuffix(fnParams(), lamBody, LAMBDA_BODY_UNTIL_SEMICOLON_EOF, 0) = FALSE then return FALSE
  SkipSpaces()
  if gSession.pStream[0] = CHAR_NUL orelse gSession.pStream[0] = CHAR_SEMICOLON then return TRUE
  return FALSE
end function

private function TryParseUnaryFunctionRefOnly(byref outV as EvalValue, byref expectsOne as String, byref expectsUnary as String) as Boolean
  gSession.parseError = FALSE
  SkipSpaces()
  if PeekRhsMayBeLambdaSyntaxAt(gSession.pStream) then
    SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
    return FALSE
  end if
  return TryParseUnaryFunctionRef(outV, expectsOne, expectsUnary)
end function

private function TryParseUnaryLambdaOrFunctionRef(byref outV as EvalValue, byref expectsOne as String, byref expectsUnary as String) as Boolean
  dim save as ZString ptr = gSession.pStream
  gSession.parseError = FALSE
  SkipSpaces()
  dim fnParams() as string
  dim body as string = ""
  if gSession.pStream[0] = CHAR_LPAREN then
    dim inner as ZString ptr = gSession.pStream + 1
    if PeekRhsMayBeLambdaSyntaxAt(inner) then
      gSession.pStream += 1
      if TryParseLambdaInnerSuffix(fnParams(), body, LAMBDA_BODY_UNTIL_RPAREN, 0) then
        SkipSpaces()
        if gSession.pStream[0] = CHAR_COMMA orelse gSession.pStream[0] = CHAR_RPAREN orelse gSession.pStream[0] = CHAR_NUL then
          return TryFinalizeUnaryInlineLambda(fnParams(), body, outV, expectsUnary, (gSession.pStream[0] <> CHAR_NUL))
        end if
      end if
    end if
  end if
  gSession.pStream = save
  SkipSpaces()
  erase fnParams
  body = ""
  if PeekRhsMayBeLambdaSyntaxAt(gSession.pStream) = FALSE then
    return TryParseUnaryFunctionRef(outV, expectsOne, expectsUnary)
  end if
  if TryParseLambdaInnerSuffix(fnParams(), body, LAMBDA_BODY_UNTIL_ARG_DELIM, save) = FALSE then
    gSession.pStream = save
    erase fnParams
    body = ""
    return TryParseUnaryFunctionRef(outV, expectsOne, expectsUnary)
  end if
  SkipSpaces()
  if gSession.pStream[0] = CHAR_COMMA orelse gSession.pStream[0] = CHAR_RPAREN orelse gSession.pStream[0] = CHAR_NUL then
    return TryFinalizeUnaryInlineLambda(fnParams(), body, outV, expectsUnary, (gSession.pStream[0] <> CHAR_NUL))
  end if
  gSession.pStream = save
  erase fnParams
  body = ""
  return TryParseUnaryFunctionRef(outV, expectsOne, expectsUnary)
end function

private function TryParseUnaryFunctionArg(byref outV as EvalValue, byref expectsOne as String, byref expectsUnary as String) as Boolean
  if Parser_SupportLambdaFunctions then
    return TryParseUnaryLambdaOrFunctionRef(outV, expectsOne, expectsUnary)
  end if
  return TryParseUnaryFunctionRefOnly(outV, expectsOne, expectsUnary)
end function

private function TryParseUnaryFunctionRef(byref outV as EvalValue, byref expectsOne as String, byref expectsUnary as String) as Boolean
  SkipSpaces()
  dim p as ZString ptr = gSession.pStream
  if p[0] = CHAR_LPAREN then
    dim parsed as EvalValue = NestEval()
    if gSession.parseError then return FALSE
    if parsed.kind = VK_ARRAY then
      SetParseError(expectsOne)
      return FALSE
    end if
    SetParseError(expectsUnary)
    return FALSE
  end if
  if not ((p[0] >= CHAR_LC_A andalso p[0] <= CHAR_LC_Z) orelse (p[0] >= CHAR_A andalso p[0] <= CHAR_Z) orelse p[0] = CHAR_UNDERSCORE) then
    SetParseError(expectsUnary)
    return FALSE
  end if
  dim start as ZString ptr = p
  p += 1
  while TRUE
    dim chId as UByte = p[0]
    if IsIdentChar(chId) = FALSE then exit while
    p += 1
  wend
  dim nameText as String = left(*start, p - start)
  SkipSpaces()
  if p[0] = CHAR_COLON then
    SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
    return FALSE
  end if
  if p[0] = CHAR_LPAREN then
    SetParseError(expectsOne)
    return FALSE
  end if
  gSession.pStream = p
  ValueSetFunctionRef(outV, nameText)
  CopyUnaryFuncParseColumnsToEvalValue(outV)
  return TRUE
end function

private function TryParseUnaryFunctionCallArguments(args() as EvalValue, byref argsCount as Integer, byref argsCap as Integer, byref expectsOne as String, byref expectsUnary as String) as Boolean
  if gSession.pStream[0] = CHAR_COMMA then
    SetParseErrorById(PARSE_ERR_UNEXPECTED_COMMA)
    return FALSE
  end if
  if gSession.pStream[0] = CHAR_RPAREN then
    SetParseError(expectsUnary)
    return FALSE
  end if
  dim a as EvalValue = NestEval()
  if gSession.parseError then return FALSE
  AppendEvalArg(args(), argsCount, argsCap, a)
  SkipSpaces()
  dim hasComma as Boolean
  if TryConsumeCommaArgSeparator(hasComma) = FALSE then return FALSE
  if hasComma = FALSE then
    SetParseError(expectsUnary)
    return FALSE
  end if
  dim keyArg as EvalValue
  gSession.unaryFuncParseErrorCol = 0
  gSession.unaryFuncBodyParseErrorCol = 0
  gSession.unaryFuncParseErrorCol = CurrentParseErrorColumn()
  if TryParseUnaryFunctionArg(keyArg, expectsOne, expectsUnary) = FALSE then
    gSession.unaryFuncParseErrorCol = 0
    gSession.unaryFuncBodyParseErrorCol = 0
    return FALSE
  end if
  gSession.unaryFuncParseErrorCol = 0
  gSession.unaryFuncBodyParseErrorCol = 0
  AppendEvalArg(args(), argsCount, argsCap, keyArg)
  SkipSpaces()
  if TryConsumeCommaArgSeparator(hasComma) = FALSE then return FALSE
  if hasComma then
    SetParseError(expectsOne)
    return FALSE
  end if
  return TRUE
end function

private function InvokeUnaryFunctionOnElement(byref funcName as String, byref elem as ScalarValue, byref outV as EvalValue, byref expectsUnary as String) as Boolean
  dim args(0 to 0) as EvalValue
  args(0).kind = VK_SCALAR
  args(0).scalarValue = elem
  args(0).flags = 0
  dim fnId as Integer = TryFindBuiltinFunctionId(lcase(funcName))
  if fnId < 0 then
    dim ok as Boolean = EvaluateUserFunction(funcName, args(), outV)
    if ok then return TRUE
    SetParseError(FB_STR_UNKNOWN_FUNCTION_COLON & funcName)
    return TRUE
  end if
  dim fn as String = funcName
  if ValidateBuiltinCallArgs(fnId, fn, args()) = FALSE then return TRUE
  dim cat as Integer = GetBuiltinCategory(fnId)
  if cat = BC_SORTBY orelse cat = BC_RATIO orelse cat = BC_FILTER then
    SetParseError(expectsUnary)
    return TRUE
  end if
  if TryDispatchBuiltinCall(fnId, fn, args(), outV) then return TRUE
  SetParseError(expectsUnary)
  return TRUE
end function

private sub ValueSetRationalReduced(byref outV as EvalValue, byval num as SmInt, byval den as SmUInt)
  ValueSetScalar(outV, SmCFloat(num) / SmCFloat(den))
  outV.scalarValue.exactInt = num
  outV.scalarValue.exactUInt = den
  ScalarSetExactSmIntValid(outV.scalarValue, TRUE)
  ScalarSetExactSmUIntValid(outV.scalarValue, TRUE)
  outV.scalarValue.flags or= SVF_RENDER_RATIONAL
  ScalarRepairExactMetadata(outV.scalarValue)
end sub

private function RatioApproxAbsNumerator(byval v as SmFloat, byval p as SmInt, byval q as SmUInt) as SmFloat
  return abs(v * SmCFloat(q) - SmCFloat(p))
end function

private function RatioApproxErrNumLess(byval n1 as SmFloat, byval q1 as SmUInt, byval n2 as SmFloat, byval q2 as SmUInt) as Boolean
  return (n1 * SmCFloat(q2)) < (n2 * SmCFloat(q1))
end function

private function TryExactPower10Rational(byval v as SmFloat, byref bestNum as SmInt, byref bestDen as SmUInt, byref bestAbsNum as SmFloat) as Boolean
  dim k as Integer
  dim denPow as SmUInt
  dim denPowLong as SmInt
  dim scaled as SmFloat
  dim n as SmInt
  dim nAbs as SmInt
  dim scaleErr as SmFloat
  dim g as SmInt
  dim candNum as SmInt
  dim candDenLong as SmInt
  dim candDen as SmUInt
  dim candAbs as SmFloat
  dim foundExact as Boolean = FALSE
  for k = 1 to RATIO_MAX_POWER10_EXP
    denPow = Pow10SmUInt(k)
    scaled = v * SmCFloat(denPow)
    if TryRoundFloatToSmInt(scaled, n) = FALSE orelse n = 0 then continue for
    nAbs = abs(n)
    scaleErr = RATIO_APPROX_EPS * abs(scaled)
    if scaleErr < RATIO_APPROX_EPS then scaleErr = RATIO_APPROX_EPS
    if abs(scaled - SmCFloat(n)) > scaleErr then continue for
    denPowLong = SmCInt(denPow)
    g = GcdSmInt(nAbs, denPowLong)
    candNum = n \ g
    candDenLong = denPowLong \ g
    candDen = SmCUInt(candDenLong)
    candAbs = RatioApproxAbsNumerator(v, candNum, candDen)
    if RatioApproxErrNumLess(candAbs, candDen, bestAbsNum, bestDen) then
      bestAbsNum = candAbs
      bestNum = candNum
      bestDen = candDen
      if candAbs = 0.0 then foundExact = TRUE
    end if
  next k
  return foundExact
end function

private function RatioConsiderCandidate(byval v as SmFloat, byval p as SmInt, byval q as SmUInt, byref bestNum as SmInt, byref bestDen as SmUInt, byref bestAbsNum as SmFloat) as Boolean
  if q = 0 orelse q > SmCUInt(RATIO_MAX_DENOMINATOR) then return FALSE
  dim absNum as SmFloat = RatioApproxAbsNumerator(v, p, q)
  if RatioApproxErrNumLess(absNum, q, bestAbsNum, bestDen) then
    bestAbsNum = absNum
    bestNum = p
    bestDen = q
    if absNum = 0.0 then return TRUE
  end if
  return FALSE
end function

private function RatioSemiconvergentAbsNumLess(byval v as SmFloat, byval p1 as SmInt, byval q1 as SmInt, byval p0 as SmInt, byval q0 as SmInt, byval h1 as SmInt, byval h2 as SmInt) as Boolean
  dim qh1 as SmInt = q1 + h1 * q0
  dim qh2 as SmInt = q1 + h2 * q0
  if qh1 <= 0 orelse qh2 <= 0 then return FALSE
  dim ph1 as SmInt = p1 + h1 * p0
  dim ph2 as SmInt = p1 + h2 * p0
  dim n1 as SmFloat = RatioApproxAbsNumerator(v, ph1, SmCUInt(qh1))
  dim n2 as SmFloat = RatioApproxAbsNumerator(v, ph2, SmCUInt(qh2))
  return RatioApproxErrNumLess(n1, SmCUInt(qh1), n2, SmCUInt(qh2))
end function

private function RatioScanSemiconvergentRange(byval v as SmFloat, byval p1 as SmInt, byval q1 as SmInt, byval p0 as SmInt, byval q0 as SmInt, byval hMax as SmInt, byref bestNum as SmInt, byref bestDen as SmUInt, byref bestAbsNum as SmFloat) as Boolean
  if hMax < 0 then return FALSE
  if hMax <= RATIO_SEMICONV_LINEAR_THRESH then
    dim hLin as SmInt
    for hLin = 0 to hMax
      if RatioConsiderCandidate(v, p1 + hLin * p0, SmCUInt(q1 + hLin * q0), bestNum, bestDen, bestAbsNum) then return TRUE
    next hLin
    return FALSE
  end if
  dim lo as SmInt = 0
  dim hi as SmInt = hMax
  if RatioConsiderCandidate(v, p1, SmCUInt(q1), bestNum, bestDen, bestAbsNum) then return TRUE
  while hi - lo > 2
    dim span as SmInt = hi - lo
    dim m1 as SmInt = lo + span \ 3
    dim m2 as SmInt = hi - span \ 3
    if RatioSemiconvergentAbsNumLess(v, p1, q1, p0, q0, m1, m2) then
      hi = m2
    else
      lo = m1
    end if
  wend
  dim hFin as SmInt
  for hFin = lo to hi
    if RatioConsiderCandidate(v, p1 + hFin * p0, SmCUInt(q1 + hFin * q0), bestNum, bestDen, bestAbsNum) then return TRUE
  next hFin
  return FALSE
end function

private function TryApproximateRational(byval x as SmFloat, byref num as SmInt, byref den as SmUInt) as Boolean
  if IsNaNValue(x) orelse IsInfValue(x) then return FALSE
  dim neg as Boolean = (x < 0.0)
  dim v as SmFloat = abs(x)
  dim scale as SmFloat = v
  if scale < 1.0 then scale = 1.0
  dim tol as SmFloat = RATIO_APPROX_EPS * scale
  if v < tol then
    num = 0
    den = 1
    return TRUE
  end if
  dim bestNum as SmInt = 0
  dim bestDen as SmUInt = 1
  dim bestAbsNum as SmFloat = SM_HUGE_SENTINEL
  dim p0 as SmInt = 0
  dim p1 as SmInt = 1
  dim q0 as SmInt = 1
  dim q1 as SmInt = 0
  dim cfVal as SmFloat = v
  dim i as Integer
  dim a as SmInt
  dim p as SmInt
  dim q as SmInt
  dim t as SmFloat
  dim hMax as SmInt
  dim cfDone as Boolean = FALSE
  for i = 1 to RATIO_MAX_CF_TERMS
    a = fix(cfVal)
    p = a * p1 + p0
    q = a * q1 + q0
    if q > RATIO_MAX_DENOMINATOR then
      if q1 > 0 andalso q0 > 0 then
        hMax = (RATIO_MAX_DENOMINATOR - q1) \ q0
        if RatioScanSemiconvergentRange(v, p1, q1, p0, q0, hMax, bestNum, bestDen, bestAbsNum) then cfDone = TRUE
      end if
      exit for
    end if
    if RatioConsiderCandidate(v, p, SmCUInt(q), bestNum, bestDen, bestAbsNum) then
      cfDone = TRUE
      exit for
    end if
    t = cfVal - SmCFloat(a)
    if t <= RATIO_APPROX_EPS then exit for
    cfVal = 1.0 / t
    p0 = p1
    p1 = p
    q0 = q1
    q1 = q
  next i
  if v <= 1.0 / SmCFloat(RATIO_MAX_DENOMINATOR) then
    TryExactPower10Rational(v, bestNum, bestDen, bestAbsNum)
  end if
  if bestNum = 0 then
    num = 0
    den = 1
    return TRUE
  end if
  dim g as SmInt = GcdSmInt(abs(bestNum), SmCInt(bestDen))
  num = bestNum \ g
  den = SmCUInt(SmCInt(bestDen) \ g)
  if neg then num = -num
  return TRUE
end function

private function TryBuiltinRatioScalar(byref sv as ScalarValue, byref outV as EvalValue) as Boolean
  if ScalarIsTime(sv) then
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    return TRUE
  end if
  dim ar as SmFloat, ai as SmFloat
  ScalarLoadCartesian(sv, ar, ai)
  if IsNaNValue(ar) orelse IsNaNValue(ai) then
    if IsNaNValue(ar) then
      if IsNaNValue(ai) orelse (abs(ai) < RATIO_APPROX_EPS) then
        ValueSetScalar(outV, MakeNaN())
        return TRUE
      end if
    end if
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    return TRUE
  end if
  if ScalarHasNonzeroImaginaryPart(sv) = FALSE then
    if IsInfValue(ar) then
      ValueSetScalar(outV, ar)
      return TRUE
    end if
    if IsInfValue(ai) then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
    end if
  end if
  if Parser_SupportComplexNumbers andalso ScalarHasNonzeroImaginaryPart(sv) then
    dim numR as SmInt, denR as SmUInt
    dim numI as SmInt, denI as SmUInt
    dim reC as ExactCartesianComponent
    dim aiScale as SmFloat = abs(ai)
    if aiScale < 1.0 then aiScale = 1.0
    dim arScale as SmFloat = abs(ar)
    if arScale < 1.0 then arScale = 1.0
    outV.kind = VK_SCALAR
    outV.scalarValue = sv
    outV.flags = 0
    if ScalarHasRenderRational(sv) orelse ScalarHasImagRenderRational(sv) then
      return TRUE
    end if
    ScalarClearCartesianRenderExact(outV.scalarValue)
    if ScalarImagExactSmIntValid(sv) andalso ScalarImagExactMetadataMatchesFloat(sv) then
      ScalarApplyExactSmIntPart(outV.scalarValue, TRUE, sv.imagExactInt)
    elseif abs(ai) >= RATIO_APPROX_EPS * aiScale andalso abs(ai) <= SM_MAX_EXACT_INT_FROM_FLOAT then
      if TryApproximateRational(ai, numI, denI) = FALSE then
        SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
        return TRUE
      end if
      ScalarApplyReducedRationalPart(outV.scalarValue, TRUE, numI, denI)
    end if
    if TryExtractExactRealComponent(sv, reC) andalso TryExactCartesianComponentToSmInt(reC, numR) then
      ScalarApplyExactSmIntPart(outV.scalarValue, FALSE, numR)
    elseif abs(ar) >= RATIO_APPROX_EPS * arScale andalso abs(ar) <= SM_MAX_EXACT_INT_FROM_FLOAT then
      if TryApproximateRational(ar, numR, denR) = FALSE then
        SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
        return TRUE
      end if
      ScalarApplyReducedRationalPart(outV.scalarValue, FALSE, numR, denR)
    elseif sv.exactIntValid then
      ScalarApplyExactSmIntPart(outV.scalarValue, FALSE, sv.exactInt)
    end if
    return TRUE
  end if
  if sv.exactIntValid then
    ValueSetSmInt(outV, sv.exactInt)
    return TRUE
  end if
  if sv.exactUIntValid then
    ValueSetSmUInt(outV, sv.exactUInt)
    return TRUE
  end if
  dim arScale0 as SmFloat = abs(ar)
  if arScale0 < 1.0 then arScale0 = 1.0
  if abs(ar) < RATIO_APPROX_EPS * arScale0 then
    ValueSetScalar(outV, 0.0)
    return TRUE
  end if
  dim nearExact as EvalValue
  ValueSetScalarMaybeExact(nearExact, ar)
  if ScalarExactSmIntValid(nearExact.scalarValue) orelse ScalarExactSmUIntValid(nearExact.scalarValue) then
    outV = nearExact
    return TRUE
  end if
  if abs(ar) > SM_MAX_EXACT_INT_FROM_FLOAT then
    ValueSetScalar(outV, ar)
    return TRUE
  end if
  dim num as SmInt, den as SmUInt
  if TryApproximateRational(ar, num, den) = FALSE then
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    return TRUE
  end if
  if den = 1 then
    ValueSetSmInt(outV, num)
  else
    ValueSetRationalReduced(outV, num, den)
  end if
  return TRUE
end function

private function TryBuiltinRatio(byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if ValidateBuiltinCallArity(FUNC_RATIO, fnName, args()) = FALSE then return TRUE
  dim vals() as ScalarValue
  dim c as Integer = CopySingleArgToScalarValues(args(0), vals(), FALSE)
  if c <= 0 then
    if args(0).kind = VK_ARRAY then
      ValueInitArrayLike(outV, 0, -1)
      return TRUE
    end if
    SetAtLeastOneArgError(fnName)
    return TRUE
  end if
  if c = 1 andalso args(0).kind = VK_SCALAR then
    return TryBuiltinRatioScalar(vals(0), outV)
  end if
  dim i as Integer
  dim arr() as ScalarValue
  redim arr(0 to c - 1)
  for i = 0 to c - 1
    dim tmp as EvalValue
    if TryBuiltinRatioScalar(vals(i), tmp) = FALSE then return FALSE
    if gSession.parseError then return FALSE
    arr(i) = tmp.scalarValue
  next i
  ValueSetArrayFromScalarValues(outV, arr())
  return TRUE
end function

private function ScalarSortLess(byref a as ScalarValue, byref b as ScalarValue) as Boolean
  dim cmp as Integer
  if CmpScalarValuesForSortOrder(a, b, cmp) = FALSE then return FALSE
  return cmp < 0
end function

private function ScalarSortGreater(byref a as ScalarValue, byref b as ScalarValue) as Boolean
  dim cmp as Integer
  if CmpScalarValuesForSortOrder(a, b, cmp) = FALSE then return FALSE
  return cmp > 0
end function

private function SortbyStableSortIndicesFromEvalKeys(sortKeys() as EvalValue, orderIdx() as Integer, byval count as Integer) as Boolean
  dim i as Integer
  for i = 0 to count - 1
    orderIdx(i) = i
  next i
  if count <= 1 then return TRUE
  '' Stable bottom-up merge sort (O(n log n) comparisons; the insertion sort it replaces was O(n^2)).
  '' The right run element moves first only when it is strictly less, which keeps equal keys in input order.
  dim mergeTmp() as Integer
  redim mergeTmp(0 to count - 1)
  dim runLen as Integer = 1
  dim loIdx as Integer
  dim midIdx as Integer
  dim hiIdx as Integer
  dim li as Integer
  dim ri as Integer
  dim k as Integer
  dim cmp as Integer
  do while runLen < count
    loIdx = 0
    do while loIdx < count
      midIdx = loIdx + runLen
      if midIdx > count then midIdx = count
      hiIdx = loIdx + 2 * runLen
      if hiIdx > count then hiIdx = count
      li = loIdx
      ri = midIdx
      k = loIdx
      do while li < midIdx andalso ri < hiIdx
        dim sortUnordered as Boolean
        if CompareEvalValuesEx(sortKeys(orderIdx(ri)), sortKeys(orderIdx(li)), cmp, TRUE, FALSE, sortUnordered) = FALSE then
          SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
          return FALSE
        end if
        if cmp < 0 then
          mergeTmp(k) = orderIdx(ri)
          ri += 1
        else
          mergeTmp(k) = orderIdx(li)
          li += 1
        end if
        k += 1
      loop
      do while li < midIdx
        mergeTmp(k) = orderIdx(li)
        li += 1
        k += 1
      loop
      do while ri < hiIdx
        mergeTmp(k) = orderIdx(ri)
        ri += 1
        k += 1
      loop
      for i = loIdx to hiIdx - 1
        orderIdx(i) = mergeTmp(i)
      next i
      loIdx = hiIdx
    loop
    runLen *= 2
  loop
  return TRUE
end function

'' 0 = vals ready, 1 = error already reported, 2 = empty array (caller writes ()).
private function PrepareUnaryCallableScalars(byref fnName as String, byref dataArg as EvalValue, byref fnArg as EvalValue, byref expectsOne as String, byref expectsUnary as String, vals() as ScalarValue, byref isLambda as Boolean, byref outCount as Integer) as Integer
  isLambda = (fnArg.kind = VK_INLINE_LAMBDA)
  outCount = 0
  dim isRef as Boolean = (fnArg.kind = VK_FUNCTION_REF)
  if isLambda = FALSE and isRef = FALSE then
    if fnArg.kind = VK_ARRAY then
      SetParseError(expectsOne)
    else
      SetParseError(expectsUnary)
    end if
    return 1
  end if
  if isRef then
    dim errText as String
    if IsEligibleUnaryFunctionName(fnArg.funcRefName, errText, expectsUnary) = FALSE then
      SetParseError(errText)
      return 1
    end if
  end if
  outCount = CopySingleArgToScalarValues(dataArg, vals(), FALSE)
  if outCount <= 0 then
    if dataArg.kind = VK_ARRAY then return 2
    SetAtLeastOneArgError(fnName)
    return 1
  end if
  return 0
end function

private function NestHoValidateStored(byval fr as NestHoContFrame ptr, byref v as EvalValue) as Boolean
  if fr->hoOp = NEST_HO_SORTBY then
    if v.kind = VK_FUNCTION_REF orelse v.kind = VK_INLINE_LAMBDA orelse (v.kind <> VK_SCALAR andalso v.kind <> VK_ARRAY) then
      SetParseError(FB_STR_SORTBY_KEY_MUST_BE_SCALAR_OR_ARRAY)
      return FALSE
    end if
    fr->hoKeys(fr->hoIndex) = v
  else
    if v.kind <> VK_SCALAR andalso v.kind <> VK_ARRAY then
      SetParseError(FB_STR_FILTER_PREDICATE_MUST_BE_SCALAR_OR_ARRAY)
      return FALSE
    end if
    if EvalValueIsTruthy(v) then
      fr->hoKept(fr->hoKeptCount) = fr->hoVals(fr->hoIndex)
      fr->hoKeptCount += 1
    end if
  end if
  return TRUE
end function

private function NestHoFinish(byval fr as NestHoContFrame ptr) as Boolean
  if fr->hoOp = NEST_HO_SORTBY then
    dim order(0 to fr->hoCount - 1) as Integer
    if SortbyStableSortIndicesFromEvalKeys(fr->hoKeys(), order(), fr->hoCount) = FALSE then
      return FALSE
    end if
    dim sorted(0 to fr->hoCount - 1) as ScalarValue
    dim i as Integer
    for i = 0 to fr->hoCount - 1
      sorted(i) = fr->hoVals(order(i))
    next i
    ValueSetArrayFromScalarValues(fr->hoFinal, sorted())
  else
    if fr->hoKeptCount <= 0 then
      ValueInitArrayLike(fr->hoFinal, 0, -1)
    else
      if fr->hoKeptCount < fr->hoCount then redim preserve fr->hoKept(0 to fr->hoKeptCount - 1)
      ValueSetArrayFromScalarValues(fr->hoFinal, fr->hoKept())
    end if
  end if
  fr->hoFinished = TRUE
  return TRUE
end function

private function NestHoPushLambda(byval fr as NestHoContFrame ptr, byref elem as ScalarValue) as Boolean
  with fr->hoFnArg
    if InlineLambdaBodyIsEffectivelyEmpty(.lambdaBody) then
      SetFunctionBodyIsEmptyError()
      return FALSE
    end if
    dim pCount as Integer = 0
    if ubound(.lambdaParams) >= lbound(.lambdaParams) then
      pCount = ubound(.lambdaParams) - lbound(.lambdaParams) + 1
    end if
    dim la(0 to 0) as EvalValue
    la(0).kind = VK_SCALAR
    la(0).scalarValue = elem
    la(0).flags = 0
    return NestPushLambdaFrame(.lambdaBody, .lambdaParams(), lbound(.lambdaParams), la(), 0, pCount, -1, TRUE, TRUE)
  end with
end function

private function NestHoPushUdf(byval fr as NestHoContFrame ptr, byref elem as ScalarValue) as Boolean
  dim fnName as String = fr->hoFnArg.funcRefName
  dim idx as Integer = FindFunctionIndex(fnName)
  if idx < 0 then
    SetParseError(FB_STR_UNKNOWN_FUNCTION_COLON & fnName)
    return FALSE
  end if
  dim pCount as Integer = 0
  if ubound(userFunctions(idx).params) >= lbound(userFunctions(idx).params) then
    pCount = ubound(userFunctions(idx).params) - lbound(userFunctions(idx).params) + 1
  end if
  if pCount <> 1 then
    SetExactArgCountError(fnName, pCount, 1)
    return FALSE
  end if
  dim lowNm as String = lcase(fnName)
  dim si as Integer
  for si = 0 to gSession.udfCallStackSp - 1
    if gSession.udfCallStack(si) = lowNm then
      SetRecursiveUserFunctionCallError(fnName)
      return FALSE
    end if
  next si
  dim la(0 to 0) as EvalValue
  la(0).kind = VK_SCALAR
  la(0).scalarValue = elem
  la(0).flags = 0
  return NestPushUdfFrame(lowNm, userFunctions(idx).expr, userFunctions(idx).params(), lbound(userFunctions(idx).params), la(), 0, 1, -1, fnName)
end function

private function NestHoStartElement(byval fr as NestHoContFrame ptr) as Boolean
  dim elem as ScalarValue = fr->hoVals(fr->hoIndex)
  if fr->hoIsLambda then
    return NestHoPushLambda(fr, elem)
  end if
  dim fnName as String = fr->hoFnArg.funcRefName
  dim fnId as Integer = TryFindBuiltinFunctionId(lcase(fnName))
  if fnId < 0 then
    return NestHoPushUdf(fr, elem)
  end if
  dim outV as EvalValue
  InvokeUnaryFunctionOnElement(fnName, elem, outV, fr->hoExpectsUnary)
  if gSession.parseError then return FALSE
  if NestHoValidateStored(fr, outV) = FALSE then return FALSE
  fr->hoIndex += 1
  return TRUE
end function

private function NestHoDrive(byval fr as NestHoContFrame ptr) as Boolean
  do while fr->hoIndex < fr->hoCount
    if NestHoStartElement(fr) = FALSE then return FALSE
    if gSession.nestYield then return TRUE
  loop
  return NestHoFinish(fr)
end function

private function NestHoAcceptChild(byval fr as NestHoContFrame ptr, byref childResult as EvalValue) as Boolean
  if NestHoValidateStored(fr, childResult) = FALSE then return FALSE
  fr->hoIndex += 1
  return NestHoDrive(fr)
end function

private sub NestHoAbortFrame(byval fr as NestHoContFrame ptr)
  do while nestStack.Depth() > 0
    dim t as NestFrameBase ptr = cast(NestFrameBase ptr, nestStack.Pop())
    dim done as Boolean = (t = cast(NestFrameBase ptr, fr))
    NestDisposeFrame(t)
    if done then exit do
  loop
  gSession.nestYield = FALSE
end sub

private function NestHoTryBegin(byval op as Integer, byref fnArg as EvalValue, byval isLambda as Boolean, vals() as ScalarValue, byval c as Integer, byref expectsUnary as String, byref outV as EvalValue) as Boolean
  '' TRUE = HO trampoline path handled (caller returns). FALSE = yield unavailable (unreachable for filter/sortby eval).
  if NestCanYield() = FALSE then return FALSE
  dim waitOff as Integer = NestTakeCallWaitOffset()
  if NestTryResumeMemoAt(waitOff, outV) then return TRUE
  dim fr as NestHoContFrame ptr = NestNewHoCont(waitOff)
  fr->hoOp = op
  fr->hoIndex = 0
  fr->hoCount = c
  fr->hoKeptCount = 0
  fr->hoIsLambda = isLambda
  fr->hoFnArg = fnArg
  fr->hoExpectsUnary = expectsUnary
  redim fr->hoVals(0 to c - 1)
  dim i as Integer
  for i = 0 to c - 1
    fr->hoVals(i) = vals(i)
  next i
  if op = NEST_HO_SORTBY then
    redim fr->hoKeys(0 to c - 1)
  else
    redim fr->hoKept(0 to c - 1)
  end if
  NestPushCounted(@fr->hdr)
  if NestHoDrive(fr) = FALSE then
    RemapParseErrorToUnaryFuncColumn(fr->hoFnArg)
    NestHoAbortFrame(fr)
    return TRUE
  end if
  if fr->hoFinished then
    if NestFinishHoAndMemo(fr, outV) = FALSE then
      '' HO was the only frame above... should not happen under a parent; keep outV.
    end if
    gSession.nestYield = FALSE
    return TRUE
  end if
  '' Child lambda/UDF pushed; trampoline resumes.
  return TRUE
end function

private function TryBuiltinFilter(byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if ValidateBuiltinCallArity(FUNC_FILTER, fnName, args()) = FALSE then return TRUE
  dim vals() as ScalarValue
  dim predIsLambda as Boolean
  dim c as Integer
  dim prep as Integer = PrepareUnaryCallableScalars(fnName, args(0), args(1), FB_STR_FILTER_EXPECTS_ONE_FUNCTION, FB_STR_FILTER_EXPECTS_UNARY_FUNCTION, vals(), predIsLambda, c)
  if prep = 2 then
    ValueInitArrayLike(outV, 0, -1)
    return TRUE
  end if
  if prep <> 0 then return TRUE
  '' HO-only: filter/sortby run under NestRun (NestCanYield). Syntax-check never reaches here
  '' (ParseCallInIifSyntaxCheck). FALSE is defensive-unreachable.
  if NestHoTryBegin(NEST_HO_FILTER, args(1), predIsLambda, vals(), c, FB_STR_FILTER_EXPECTS_UNARY_FUNCTION, outV) = FALSE then
    ValueInitArrayLike(outV, 0, -1)
  end if
  return TRUE
end function

private function TryBuiltinSortby(byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if ValidateBuiltinCallArity(FUNC_SORTBY, fnName, args()) = FALSE then return TRUE
  dim vals() as ScalarValue
  dim keyIsLambda as Boolean
  dim c as Integer
  dim prep as Integer = PrepareUnaryCallableScalars(fnName, args(0), args(1), FB_STR_SORTBY_EXPECTS_ONE_FUNCTION, FB_STR_SORTBY_EXPECTS_UNARY_FUNCTION, vals(), keyIsLambda, c)
  if prep = 2 then
    ValueInitArrayLike(outV, 0, -1)
    return TRUE
  end if
  if prep <> 0 then return TRUE
  '' HO-only (same Strategy as filter); see TryBuiltinFilter.
  if NestHoTryBegin(NEST_HO_SORTBY, args(1), keyIsLambda, vals(), c, FB_STR_SORTBY_EXPECTS_UNARY_FUNCTION, outV) = FALSE then
    ValueInitArrayLike(outV, 0, -1)
  end if
  return TRUE
end function

private sub SortScalarValueArray(a() as ScalarValue)
  dim lo as Integer = lbound(a)
  dim hi as Integer = ubound(a)
  if hi <= lo then exit sub
  dim leftStack(0 to 63) as Integer
  dim rightStack(0 to 63) as Integer
  dim sp as Integer = 0
  leftStack(0) = lo
  rightStack(0) = hi
  do while sp >= 0
    lo = leftStack(sp)
    hi = rightStack(sp)
    sp -= 1
    do while (hi - lo) > 16
      dim midIdx as Integer = lo + ((hi - lo) \ 2)
      dim pivot as ScalarValue = a(midIdx)
      dim i as Integer = lo
      dim j as Integer = hi
      do
        while ScalarSortLess(a(i), pivot)
          i += 1
        wend
        while ScalarSortGreater(a(j), pivot)
          j -= 1
        wend
        if i <= j then
          dim t as ScalarValue = a(i)
          a(i) = a(j)
          a(j) = t
          i += 1
          j -= 1
        end if
      loop while i <= j
      if (j - lo) < (hi - i) then
        if i < hi then
          sp += 1
          leftStack(sp) = i
          rightStack(sp) = hi
        end if
        hi = j
      else
        if lo < j then
          sp += 1
          leftStack(sp) = lo
          rightStack(sp) = j
        end if
        lo = i
      end if
    loop
    dim x as Integer
    for x = lo + 1 to hi
      dim v as ScalarValue = a(x)
      dim y as Integer = x - 1
      while y >= lo andalso ScalarSortGreater(a(y), v)
        a(y + 1) = a(y)
        y -= 1
      wend
      a(y + 1) = v
    next x
  loop
end sub

private sub ReverseScalarValueArrayInPlace(a() as ScalarValue, byval count as Integer)
  dim i as Integer
  for i = 0 to (count \ 2) - 1
    dim t as ScalarValue = a(i)
    a(i) = a(count - 1 - i)
    a(count - 1 - i) = t
  next i
end sub

' Returns: 1 ok, 0 not an integer count (SetIntegerValuesError), -1 non-positive integer (SetPositiveIntegerError).
private function TryGetRepeatCountArg(byref v as EvalValue, byref outN as SmInt) as Integer
  if v.kind = VK_ARRAY then return 0
  if EvalValueInvolvesTime(v) then return 0
  if Parser_SupportComplexNumbers andalso EvalValueHasNonzeroImaginary(v) then return 0
  dim n as SmInt
  if TryGetExactSmInt(v, n) = FALSE then return 0
  if n <= 0 then return -1
  outN = n
  return 1
end function

' Returns 1 when v is a scalar exact integer; 0 otherwise (integer-values error).
private function TryGetRangeIntegerScalarArg(byref v as EvalValue, byref outN as SmInt) as Integer
  if v.kind = VK_ARRAY then return 0
  if EvalValueInvolvesTime(v) then return 0
  if Parser_SupportComplexNumbers andalso EvalValueHasNonzeroImaginary(v) then return 0
  if TryGetExactSmInt(v, outN) = FALSE then return 0
  return 1
end function

private function TryHandleBuiltinRange(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if fnId <> FUNC_RANGE then return FALSE

  dim startV as SmInt, stopV as SmInt, stepV as SmInt
  if TryGetRangeIntegerScalarArg(args(0), startV) = 0 then
    SetIntegerValuesError(fnName)
    return TRUE
  end if
  if TryGetRangeIntegerScalarArg(args(1), stopV) = 0 then
    SetIntegerValuesError(fnName)
    return TRUE
  end if
  if ubound(args) >= 2 then
    if TryGetRangeIntegerScalarArg(args(2), stepV) = 0 then
      SetIntegerValuesError(fnName)
      return TRUE
    end if
  else
    stepV = 1
  end if

  if stepV = 0 then
    SetRangeStepZeroError(fnName)
    return TRUE
  end if

  if (stepV > 0 andalso startV >= stopV) orelse (stepV < 0 andalso startV <= stopV) then
    ValueInitArrayLike(outV, 0, -1)
    return TRUE
  end if

  dim estimated as SmUInt = EstimateRangeItemCount(startV, stopV, stepV)
  if estimated = SmCUInt(0) then
    ValueInitArrayLike(outV, 0, -1)
    return TRUE
  end if
  if AcceptProducedItemCount(fnName, estimated) = FALSE then return TRUE

  dim count as Integer = CInt(estimated)
  dim vals() as ScalarValue
  redim vals(0 to count - 1)
  dim cur as SmInt = startV
  dim i as Integer
  for i = 0 to count - 1
    dim tmp as EvalValue
    ValueSetSmInt(tmp, cur)
    vals(i) = tmp.scalarValue
    if i < count - 1 then cur += stepV
  next i

  ValueSetArrayFromScalarValues(outV, vals())
  return TRUE
end function

private function TryHandleBuiltinRepeat(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if fnId <> FUNC_REPEAT then return FALSE

  dim vals() as ScalarValue
  dim c as Integer = CopySingleArgToScalarValues(args(0), vals(), FALSE)
  dim emptyArray as Boolean = (c <= 0) andalso (args(0).kind = VK_ARRAY)
  if c <= 0 andalso emptyArray = FALSE then
    SetAtLeastOneArgError(fnName)
    return TRUE
  end if

  dim n as SmInt
  dim countStatus as Integer = TryGetRepeatCountArg(args(1), n)
  if countStatus = 0 then
    SetIntegerValuesError(fnName)
    return TRUE
  elseif countStatus = -1 then
    SetPositiveIntegerError(fnName)
    return TRUE
  end if
  if emptyArray then
    ValueInitArrayLike(outV, 0, -1)
    return TRUE
  end if

  dim estimated as SmUInt
  if TryMulSmUIntChecked(SmCUInt(c), SmCUInt(n), estimated) = FALSE then
    SetTooManyValuesError(fnName)
    return TRUE
  end if
  if AcceptProducedItemCount(fnName, estimated) = FALSE then return TRUE

  dim total as Integer = CInt(estimated)
  dim outVals() as ScalarValue
  redim outVals(0 to total - 1)
  dim rep as Integer, i as Integer, blockBase as Integer
  for rep = 0 to CInt(n) - 1
    blockBase = rep * c
    for i = 0 to c - 1
      outVals(blockBase + i) = vals(i)
    next i
  next rep
  ValueSetArrayFromScalarValues(outV, outVals())
  return TRUE
end function

sub ValueSetArrayFromScalarValues(byref outV as EvalValue, vals() as ScalarValue)
  ValueSetScalar(outV, 0)
  outV.kind = VK_ARRAY
  redim outV.arr(lbound(vals) to ubound(vals))
  dim i as Integer
  for i = lbound(vals) to ubound(vals)
    outV.arr(i) = vals(i)
  next i
end sub

private function TryApplyFactorial(byref v as EvalValue, byref outV as EvalValue) as Boolean
  if v.kind = VK_ARRAY then return FALSE
  dim n as SmInt
  if TryGetExactSmInt(v, n) = FALSE then return FALSE
  return TryApplyFactorialScalarInt(n, outV)
end function

private function TryMapFactorialIntegerArray(byref arrV as EvalValue, byref outV as EvalValue) as Boolean
  dim n as Integer = ValueArrayLen(arrV)
  dim vals() as ScalarValue
  redim vals(0 to n - 1)
  dim lb as Integer = lbound(arrV.arr)
  dim i as Integer
  for i = 0 to n - 1
    dim elem as EvalValue
    dim tmp as EvalValue
    ValueGetArrayElemAsScalar(arrV, lb + i, elem)
    if TryApplyFactorial(elem, tmp) = FALSE then return FALSE
    vals(i) = tmp.scalarValue
  next i
  ValueSetArrayFromScalarValues(outV, vals())
  return TRUE
end function

' Returns: 1 if outV has final passthrough result; 0 if vals()/c are collected; -1 on error (gSession.parseError set).
private function TrySingleArgPassthroughOrCollect( _
  args() as EvalValue, _
  byref fnName as String, _
  byval reverseSingleArray as Boolean, _
  byref outV as EvalValue, _
  vals() as ScalarValue, _
  byref c as Integer _
) as Integer
  if ubound(args) = -1 then
    SetAtLeastOneArgError(fnName)
    return -1
  end if

  if ubound(args) = 0 then
    if args(0).kind = VK_SCALAR then
      c = CopySingleArgToScalarValues(args(0), vals(), FALSE)
      ValueSetArrayFromScalarValues(outV, vals())
      return 1
    end if
    c = CopySingleArgToScalarValues(args(0), vals(), reverseSingleArray)
    if c <= 0 then
      if args(0).kind = VK_ARRAY then
        ValueInitArrayLike(outV, 0, -1)
        return 1
      end if
      SetAtLeastOneArgError(fnName)
      return -1
    end if
    return 0
  end if

  c = CollectArgsAsScalarValues(args(), vals())
  if c <= 0 then
    ValueInitArrayLike(outV, 0, -1)
    return 1
  end if
  return 0
end function

private function CallArgsInvolveTime(args() as EvalValue) as Boolean
  dim i as Integer
  if ubound(args) < lbound(args) then return FALSE
  for i = lbound(args) to ubound(args)
    if EvalValueInvolvesTime(args(i)) then return TRUE
  next i
  return FALSE
end function

private function CollectRequiredArgsAsFlatTimeMs(args() as EvalValue, flat() as SmFloat, byref fnName as String) as Integer
  dim argIdx as Integer = lbound(args)
  dim elemIdx as Integer = -1
  dim count as Integer = 0
  dim sv as ScalarValue
  while ArgScalarValueWalkNext(args(), argIdx, elemIdx, sv)
    if ScalarIsTime(sv) = FALSE then
      SetTimeArrayMixedError(fnName & FB_STR_PAR)
      return -1
    end if
    if count = 0 then
      redim flat(0 to 0)
    else
      redim preserve flat(0 to count)
    end if
    flat(count) = SmCFloat(TimeTotalMsFromScalarValue(sv))
    count += 1
  wend
  if count <= 0 then
    SetAtLeastOneArgError(fnName)
    return -1
  end if
  return count
end function

'' Midpoint of lower <= upper without overflow: opposite signs cannot overflow when added, same signs use the half distance.
private function FloatMidpoint(byval lower as SmFloat, byval upper as SmFloat) as SmFloat
  if (lower < 0) <> (upper < 0) then return (lower + upper) / 2
  return lower + (upper - lower) / 2
end function

'' A NaN breaks the pivot scans below (they would run off the array), and the median of a set containing NaN is NaN.
private function MedianFromFloatFlatInPlace(a() as SmFloat, byval c as Integer) as SmFloat
  dim midIdx as Integer = c \ 2
  dim leftIdx as Integer = 0
  dim rightIdx as Integer = c - 1
  dim kIdx as Integer = midIdx
  dim i as Integer
  for i = 0 to c - 1
    if IsNaNValue(a(i)) then return a(i)
  next i
  do while leftIdx < rightIdx
    dim pivot as SmFloat = a((leftIdx + rightIdx) \ 2)
    i = leftIdx
    dim j as Integer = rightIdx
    do
      while a(i) < pivot
        i += 1
      wend
      while a(j) > pivot
        j -= 1
      wend
      if i <= j then
        SwapFloat(a(i), a(j))
        i += 1
        j -= 1
      end if
    loop while i <= j
    if kIdx <= j then
      rightIdx = j
    elseif kIdx >= i then
      leftIdx = i
    else
      exit do
    end if
  loop
  dim upper as SmFloat = a(kIdx)
  if (c and 1) = 1 then
    return upper
  end if
  dim lower as SmFloat = a(0)
  for i = 1 to midIdx - 1
    if a(i) > lower then lower = a(i)
  next i
  return FloatMidpoint(lower, upper)
end function




private function CountAggregateScalarValueItems(args() as EvalValue) as Integer
  dim argIdx as Integer = lbound(args)
  dim elemIdx as Integer = -1
  dim sv as ScalarValue
  dim n as Integer = 0
  while ArgScalarValueWalkNext(args(), argIdx, elemIdx, sv)
    n += 1
  wend
  return n
end function

' TRUE when the call is finished: no arguments (error), or arguments that flatten to no scalars (()).
private function TryFinishEmptyAggregate(args() as EvalValue, byref fnName as String, byref outV as EvalValue) as Boolean
  if ubound(args) < lbound(args) then
    SetAtLeastOneArgError(fnName)
    return TRUE
  end if
  if CountAggregateScalarValueItems(args()) <= 0 then
    ValueInitArrayLike(outV, 0, -1)
    return TRUE
  end if
  return FALSE
end function

'' Neumaier compensated step for sum/avg (comp is only applied when finite, so Inf/NaN follow the plain sum).
private sub NeumaierAccumulate(byref sumV as SmFloat, byref comp as SmFloat, byval v as SmFloat)
  dim t as SmFloat = sumV + v
  dim d as SmFloat
  if abs(sumV) >= abs(v) then
    d = (sumV - t) + v
  else
    d = (v - t) + sumV
  end if
  comp += d
  sumV = t
end sub

private function NeumaierResult(byval sumV as SmFloat, byval comp as SmFloat) as SmFloat
  if comp <> 0.0 andalso abs(comp) <= SM_FLOAT_MAX then return sumV + comp
  return sumV
end function

'' avg/mean of an exact integer sum: exact quotient when divisible, else correctly rounded float quotient.
private function TryExactAvgFromIntegerSum(byref sumV as EvalValue, byval itemCount as Integer, byref outV as EvalValue) as Boolean
  dim isNeg as Boolean
  dim mag as SmUInt
  if itemCount <= 0 then return FALSE
  if TryGetExactSignMagnitudeScalar(sumV.scalarValue, isNeg, mag) = FALSE then return FALSE
  dim d as SmUInt = SmCUInt(itemCount)
  if (mag mod d) = SmCUInt(0) then
    ValueSetFromSignMagnitude(outV, isNeg, mag \ d)
  else
    dim f as SmFloat = SmCFloat(mag) / SmCFloat(d)
    if isNeg then f = -f
    ValueSetScalarMaybeExact(outV, f)
  end if
  return TRUE
end function

'' Median when every item is an exact integer: sort exactly and take the exact middle.
'' Returns FALSE (caller uses the float path) unless every item is an exact integer.
'' Middle of two exact integers lo <= hi (sign-magnitude): exact when diff even, else x.5 float.
private function TryExactIntegerMidpoint(byref lo as ScalarValue, byref hi as ScalarValue, byref outExact as EvalValue, byref outFloat as SmFloat, byref isExact as Boolean) as Boolean
  dim loNeg as Boolean, hiNeg as Boolean
  dim loMag as SmUInt, hiMag as SmUInt
  if TryGetExactSignMagnitudeScalar(lo, loNeg, loMag) = FALSE then return FALSE
  if TryGetExactSignMagnitudeScalar(hi, hiNeg, hiMag) = FALSE then return FALSE
  dim midNeg as Boolean
  dim midMag as SmUInt
  dim diff as SmUInt
  if loNeg = hiNeg then
    dim nearMag as SmUInt
    dim farMag as SmUInt
    if loNeg then
      nearMag = hiMag
      farMag = loMag
    else
      nearMag = loMag
      farMag = hiMag
    end if
    midNeg = loNeg
    diff = farMag - nearMag
    midMag = nearMag + (diff \ SmCUInt(2))
  elseif hiMag >= loMag then
    midNeg = FALSE
    diff = hiMag - loMag
    midMag = diff \ SmCUInt(2)
  else
    midNeg = TRUE
    diff = loMag - hiMag
    midMag = diff \ SmCUInt(2)
  end if
  if (diff and SmCUInt(1)) <> SmCUInt(0) then
    dim f as SmFloat = SmCFloat(midMag) + 0.5
    if midNeg then f = -f
    outFloat = f
    isExact = FALSE
  else
    ValueSetFromSignMagnitude(outExact, midNeg, midMag)
    isExact = TRUE
  end if
  return TRUE
end function

private function TryMedianExactLargeIntegers(args() as EvalValue, byref outV as EvalValue) as Boolean
  dim n as Integer = CountAggregateScalarValueItems(args())
  if n <= 0 then return FALSE
  dim vals(0 to n - 1) as ScalarValue
  dim argIdx as Integer = lbound(args)
  dim elemIdx as Integer = -1
  dim sv as ScalarValue
  dim i as Integer = 0
  dim isNeg as Boolean
  dim mag as SmUInt
  while ArgScalarValueWalkNext(args(), argIdx, elemIdx, sv)
    if TryGetExactSignMagnitudeScalar(sv, isNeg, mag) = FALSE then return FALSE
    vals(i) = sv
    i += 1
  wend
  SortScalarValueArray(vals())
  dim hiIdx as Integer = n \ 2
  if (n mod 2) = 1 then
    EvalScalarFromScalarValue(vals(hiIdx), outV)
    return TRUE
  end if
  dim midExact as EvalValue
  dim midFloat as SmFloat
  dim midIsExact as Boolean
  if TryExactIntegerMidpoint(vals(hiIdx - 1), vals(hiIdx), midExact, midFloat, midIsExact) = FALSE then return FALSE
  if midIsExact then
    outV = midExact
  else
    ValueSetScalarMaybeExact(outV, midFloat)
  end if
  return TRUE
end function

private function TryAggregateFoldByMode(byval mode as AggregateFoldMode, byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if TryFinishEmptyAggregate(args(), fnName, outV) then return TRUE
  select case mode
  case AFM_COMPLEX
  if ubound(args) = -1 then
    SetAtLeastOneArgError(fnName)
    return TRUE
  end if
  if ubound(args) = 0 andalso args(0).kind = VK_SCALAR then
    outV = args(0)
    return TRUE
  end if
  dim itemCountCx as Integer = CountAggregateScalarValueItems(args())
  if itemCountCx <= 0 then
    SetAtLeastOneArgError(fnName)
    return TRUE
  end if
  dim foldOp as UByte = CHAR_PLUS
  if fnId = FUNC_PRODUCT then foldOp = CHAR_ASTERISK
  if TryFoldExactComplexCartesian(args(), foldOp, outV) then
    if (fnId = FUNC_AVG) orelse (fnId = FUNC_MEAN) then
      dim avgV as EvalValue
      if TryAvgExactComplexFromSum(outV, SmCInt(itemCountCx), avgV) then
        outV = avgV
      else
        dim arCx as SmFloat
        dim aiCx as SmFloat
        ScalarLoadCartesian(outV.scalarValue, arCx, aiCx)
        arCx /= SmCFloat(itemCountCx)
        aiCx /= SmCFloat(itemCountCx)
        ValueSetScalarComplexFromFloats(outV, arCx, aiCx)
      end if
    end if
    return TRUE
  end if
  dim argIdxCx as Integer = lbound(args)
  dim elemIdxCx as Integer = -1
  dim svCx as ScalarValue
  dim arCx as SmFloat
  dim aiCx as SmFloat
  dim brCx as SmFloat
  dim biCx as SmFloat
  if fnId = FUNC_PRODUCT then
    arCx = 1.0
    aiCx = 0.0
  else
    arCx = 0.0
    aiCx = 0.0
  end if
  while ArgScalarValueWalkNext(args(), argIdxCx, elemIdxCx, svCx)
    ScalarLoadCartesian(svCx, brCx, biCx)
    if fnId = FUNC_PRODUCT then
      ' A later 0 or sign change still applies after Inf (Inf*0 is NaN).
      ScalarComplexCartesianMul(arCx, aiCx, brCx, biCx, arCx, aiCx)
    else
      arCx += brCx
      aiCx += biCx
    end if
  wend
  if (fnId = FUNC_AVG) orelse (fnId = FUNC_MEAN) then
    arCx /= SmCFloat(itemCountCx)
    aiCx /= SmCFloat(itemCountCx)
  end if
  ValueSetScalarComplexFromFloats(outV, arCx, aiCx)
  return TRUE
  case AFM_TIME
  if fnId = FUNC_MEDIAN then
    dim flatMed() as SmFloat
    dim cM as Integer = CollectRequiredArgsAsFlatTimeMs(args(), flatMed(), fnName)
    if cM < 0 then return TRUE
    if cM = 1 then
      ValueSetTimeMs(outV, RoundHalfUpFloatToSmInt(flatMed(0)))
      return TRUE
    end if
    dim med as SmFloat = MedianFromFloatFlatInPlace(flatMed(), cM)
    ValueSetTimeMs(outV, RoundHalfUpFloatToSmInt(med))
    return TRUE
  end if

  dim argIdx as Integer = lbound(args)
  dim elemIdx as Integer = -1
  dim sv as ScalarValue
  dim accMs as SmInt = 0
  dim accInit as Boolean = FALSE
  dim itemCount as Integer = 0
  while ArgScalarValueWalkNext(args(), argIdx, elemIdx, sv)
    if ScalarIsTime(sv) = FALSE then
      SetTimeArrayMixedError(fnName & FB_STR_PAR)
      return TRUE
    end if
    dim curMs as SmInt = TimeTotalMsFromScalarValue(sv)
    if fnId = FUNC_MIN then
      if accInit = FALSE orelse curMs < accMs then accMs = curMs
      accInit = TRUE
    elseif fnId = FUNC_MAX then
      if accInit = FALSE orelse curMs > accMs then accMs = curMs
      accInit = TRUE
    else
      if TryAddTimeMsChecked(accMs, curMs, accMs) = FALSE then
        SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
        return TRUE
      end if
    end if
    itemCount += 1
  wend
  if itemCount <= 0 then
    SetAtLeastOneArgError(fnName)
    return TRUE
  end if
  if (fnId = FUNC_AVG) orelse (fnId = FUNC_MEAN) then
    dim avgD as SmFloat = SmCFloat(accMs) / SmCFloat(itemCount)
    ValueSetTimeMs(outV, RoundHalfUpFloatToSmInt(avgD))
    return TRUE
  end if
  ValueSetTimeMs(outV, accMs)
  return TRUE
  case AFM_REAL
  dim c as Integer
  dim flat() as SmFloat
  dim isAggSimple as Boolean = (fnId = FUNC_SUM) orelse (fnId = FUNC_PRODUCT) orelse (fnId = FUNC_MIN) orelse (fnId = FUNC_MAX) orelse (fnId = FUNC_AVG) orelse (fnId = FUNC_MEAN)
  if ubound(args) = 0 andalso args(0).kind = VK_SCALAR then
    if isAggSimple then
      outV = args(0)
      return TRUE
    end if
  end if

  dim acc as SmFloat = 0
  dim i as Integer

  if isAggSimple then
    if fnId = FUNC_PRODUCT then acc = 1
    if (fnId = FUNC_SUM) orelse (fnId = FUNC_PRODUCT) orelse (fnId = FUNC_MIN) orelse (fnId = FUNC_MAX) then
      if TryAggSimpleExactInteger(args(), fnId, outV) then return TRUE
    end if
    if (fnId = FUNC_MIN) orelse (fnId = FUNC_MAX) then
      dim wantMinAgg as Boolean = (fnId = FUNC_MIN)
      if TryMinMaxPreserveWinner(args(), wantMinAgg, outV) = FALSE then
        SetAtLeastOneArgError(fnName)
      end if
      return TRUE
    end if
    if (fnId = FUNC_AVG) orelse (fnId = FUNC_MEAN) then
      dim sumExact as EvalValue
      if TryAggSimpleExactInteger(args(), FUNC_SUM, sumExact) then
        if TryExactAvgFromIntegerSum(sumExact, CountAggregateScalarValueItems(args()), outV) then return TRUE
      end if
    end if
    dim itemCount as Integer = 0
    dim argIdx as Integer = lbound(args)
    dim elemIdx as Integer = -1
    dim v as SmFloat
    dim accComp as SmFloat = 0
    while ArgScalarWalkNext(args(), argIdx, elemIdx, v)
      if fnId = FUNC_PRODUCT then
        ' A later 0 or sign change still applies after Inf (Inf*0 is NaN).
        acc *= v
      else
        NeumaierAccumulate(acc, accComp, v)
      end if
      itemCount += 1
    wend
    if itemCount <= 0 then SetAtLeastOneArgError(fnName): return TRUE
    if fnId <> FUNC_PRODUCT then acc = NeumaierResult(acc, accComp)
    if (fnId = FUNC_AVG) orelse (fnId = FUNC_MEAN) then acc /= itemCount
    ValueSetScalarMaybeExact(outV, acc)
    return TRUE
  end if

  if fnId = FUNC_MEDIAN then
    if ubound(args) = lbound(args) then
      dim onlyIdx as Integer = lbound(args)
      if args(onlyIdx).kind = VK_SCALAR then
        outV = args(onlyIdx)
        return TRUE
      end if
      c = ValueArrayLen(args(onlyIdx))
      if c = 1 then
        ValueGetArrayElemAsScalar(args(onlyIdx), lbound(args(onlyIdx).arr), outV)
        return TRUE
      end if
    end if
    c = CollectRequiredArgsAsFlat(args(), flat(), fnName)
    if c <= 0 then return TRUE
    if TryMedianExactLargeIntegers(args(), outV) then return TRUE
    acc = MedianFromFloatFlatInPlace(flat(), c)
    ValueSetScalarMaybeExact(outV, acc)
    return TRUE
  end if

  if (fnId = FUNC_VARIANCE) orelse (fnId = FUNC_STDDEV) then
    dim meanVal as SmFloat = 0
    dim m2 as SmFloat = 0
    dim n as Integer = 0
    dim argIdxVar as Integer = lbound(args)
    dim elemIdxVar as Integer = -1
    dim vVar as SmFloat
    while ArgScalarWalkNext(args(), argIdxVar, elemIdxVar, vVar)
      n += 1
      dim delta as SmFloat = vVar - meanVal
      meanVal += delta / n
      dim delta2 as SmFloat = vVar - meanVal
      m2 += delta * delta2
    wend
    if n <= 0 then SetAtLeastOneArgError(fnName): return TRUE
    acc = m2 / n
    if fnId = FUNC_STDDEV then acc = sqr(acc)
    ValueSetScalar(outV, acc)
    return TRUE
  end if

  return FALSE
  end select
end function

private function IsBuiltinAggregateFnId(byval fnId as Integer) as Boolean
  select case fnId
    case FUNC_SUM, FUNC_PRODUCT, FUNC_MIN, FUNC_MAX, FUNC_AVG, FUNC_MEAN, FUNC_MEDIAN, FUNC_VARIANCE, FUNC_STDDEV
      return TRUE
    case else
      return FALSE
  end select
end function

private function TryEvaluateBuiltinAggregate(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if IsBuiltinAggregateFnId(fnId) = FALSE then return FALSE

  if Parser_SupportTimeValues andalso CallArgsInvolveTime(args()) andalso fnId = FUNC_PRODUCT then
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    return TRUE
  end if

  if Parser_SupportComplexNumbers andalso CallArgsInvolveComplex(args()) then
    if CallArgsInvolveTime(args()) then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
    end if
    if fnId = FUNC_MIN orelse fnId = FUNC_MAX orelse fnId = FUNC_MEDIAN orelse fnId = FUNC_VARIANCE orelse fnId = FUNC_STDDEV then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
    end if
    if fnId = FUNC_SUM orelse fnId = FUNC_PRODUCT orelse fnId = FUNC_AVG orelse fnId = FUNC_MEAN then
      return TryAggregateFoldByMode(AFM_COMPLEX, fnId, fnName, args(), outV)
    end if
  end if

  if Parser_SupportTimeValues andalso CallArgsInvolveTime(args()) then
    if fnId = FUNC_VARIANCE orelse fnId = FUNC_STDDEV then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
    end if
    if fnId = FUNC_SUM orelse fnId = FUNC_MIN orelse fnId = FUNC_MAX orelse fnId = FUNC_AVG orelse fnId = FUNC_MEAN orelse fnId = FUNC_MEDIAN then
      return TryAggregateFoldByMode(AFM_TIME, fnId, fnName, args(), outV)
    end if
  end if

  return TryAggregateFoldByMode(AFM_REAL, fnId, fnName, args(), outV)
end function

private function TryBuiltinDispatchWithComplex(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if CallArgsInvolveComplex(args()) = FALSE then return FALSE
  if CallArgsInvolveTime(args()) then
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    return TRUE
  end if
  if IsBuiltinAggregateFnId(fnId) then return FALSE

  select case fnId
    case FUNC_MIN, FUNC_MAX, FUNC_SORT, FUNC_MEDIAN, FUNC_VARIANCE, FUNC_STDDEV
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
    case FUNC_REVERSE, FUNC_UNIQUE, FUNC_UNPACK, FUNC_FLAT, FUNC_REPEAT, FUNC_RANGE, FUNC_LEN
      return FALSE
    case else
      return FALSE
  end select
end function

private function TryBuiltinDispatchWithTime(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if Parser_SupportTimeValues = FALSE then
    if (fnId = FUNC_MILLISECONDS) orelse (fnId = FUNC_SECONDS) orelse (fnId = FUNC_MINUTES) orelse (fnId = FUNC_HOURS) orelse (fnId = FUNC_DAYS) then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
    end if
    return FALSE
  end if
  if (fnId = FUNC_MILLISECONDS) orelse (fnId = FUNC_SECONDS) orelse (fnId = FUNC_MINUTES) orelse (fnId = FUNC_HOURS) orelse (fnId = FUNC_DAYS) then
    if args(0).kind = VK_SCALAR then
      if ScalarIsTime(args(0).scalarValue) = FALSE then
        SetParseError(fnName & FB_STR_TIME_EXPECTS_TIME_ARG)
        return TRUE
      end if
      ValueFromTimeMs(TimeTotalMsFromScalarValue(args(0).scalarValue), fnId, outV)
      return TRUE
    elseif args(0).kind = VK_ARRAY then
      return MapTimeUnitOverArray(fnName, args(0), fnId, outV)
    else
      SetParseError(fnName & FB_STR_TIME_EXPECTS_TIME_ARG)
      return TRUE
    end if
  end if

  if CallArgsInvolveTime(args()) = FALSE then return FALSE

  if IsBuiltinAggregateFnId(fnId) then return FALSE

  if fnId = FUNC_PRODUCT then
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    return TRUE
  end if

  select case fnId
    case FUNC_SORT
      dim argIdxSort as Integer = lbound(args)
      dim elemIdxSort as Integer = -1
      dim svSort as ScalarValue
      while ArgScalarValueWalkNext(args(), argIdxSort, elemIdxSort, svSort)
        if ScalarIsTime(svSort) = FALSE then
          SetTimeArrayMixedError(fnName & FB_STR_PAR)
          return TRUE
        end if
      wend
      return FALSE
    case FUNC_REVERSE, FUNC_UNPACK, FUNC_UNIQUE, FUNC_FLAT, FUNC_REPEAT, FUNC_RANGE, FUNC_LEN
      return FALSE
    case FUNC_VARIANCE, FUNC_STDDEV
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
    case else
      ' User-defined and unknown names are handled later; only reject time args on known builtins here.
      if fnId < 0 then return FALSE
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
  end select
end function

private function TryBuiltinUniqueScalars(uniqueVals() as ScalarValue, byval c as Integer, byref outV as EvalValue) as Boolean
  dim tmp() as ScalarValue, keys() as SmUInt, used() as UByte, slotOf() as Integer
  redim tmp(0 to c - 1)
  dim cap as Integer = NextPow2AtLeast(c * 2)
  if cap < 4 then cap = 4
  redim keys(0 to cap - 1)
  redim used(0 to cap - 1)
  redim slotOf(0 to cap - 1)
  dim outCount as Integer = 0
  dim i as Integer
  dim seenNan as Boolean = FALSE
  dim useComplexUnique as Boolean = FALSE
  dim useTimeUnique as Boolean = FALSE
  if Parser_SupportComplexNumbers then
    for i = 0 to c - 1
      if ScalarHasNonzeroImaginaryPart(uniqueVals(i)) then
        useComplexUnique = TRUE
        exit for
      end if
    next i
  end if
  if useComplexUnique = FALSE andalso Parser_SupportTimeValues then
    for i = 0 to c - 1
      if ScalarIsTime(uniqueVals(i)) then
        useTimeUnique = TRUE
        exit for
      end if
    next i
  end if
  for i = 0 to c - 1
    if IsNaNValue(uniqueVals(i).scalar) orelse IsNaNValue(uniqueVals(i).imag) then
      ' nan != nan stays false. unique keeps only the first NaN.
      if seenNan = FALSE then
        seenNan = TRUE
        tmp(outCount) = uniqueVals(i)
        outCount += 1
      end if
      continue for
    end if
    dim seen as Boolean = FALSE
    dim v as SmFloat = uniqueVals(i).scalar
    dim key as SmUInt
    if useTimeUnique then
      key = UniqueHashKeyForTimeDomain(uniqueVals(i))
    else
      key = UniqueHashKeyFromScalarValue(uniqueVals(i), useComplexUnique)
    end if
    dim smallKey as Boolean = (useTimeUnique = FALSE) andalso (useComplexUnique = FALSE) andalso (abs(v) < SM_MAX_EXACT_INT_FROM_FLOAT)
    dim idx as Integer = CInt(key and SmCUInt(cap - 1))
    do
      if used(idx) = 0 then exit do
      if keys(idx) = key then
        ' A time and a number are different elements, even when compare treats the
        ' number as the same number of seconds (1s and 1).
        dim aTime as Boolean = ScalarIsTime(uniqueVals(i))
        dim bTime as Boolean = ScalarIsTime(tmp(slotOf(idx)))
        if aTime = bTime then
          ' Same kind: a small real key is injective. Times always confirm with compare.
          if (useTimeUnique = FALSE) andalso smallKey then
            seen = TRUE
            exit do
          end if
          if ScalarValuesEqualForCompare(uniqueVals(i), tmp(slotOf(idx))) then
            seen = TRUE
            exit do
          end if
        end if
      end if
      idx = (idx + 1) and (cap - 1)
    loop
    if seen = FALSE then
      used(idx) = 1
      keys(idx) = key
      slotOf(idx) = outCount
      tmp(outCount) = uniqueVals(i)
      outCount += 1
    end if
  next i
  redim preserve tmp(0 to outCount - 1)
  ValueSetArrayFromScalarValues(outV, tmp())
  return TRUE
end function

private function TryHandleBuiltinArrayTransform(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  dim vals() as ScalarValue
  dim c as Integer = 0
  dim prep as Integer
  select case fnId
    case FUNC_SORT
      prep = TrySingleArgPassthroughOrCollect(args(), fnName, FALSE, outV, vals(), c)
      if prep = -1 orelse prep = 1 then return TRUE
      SortScalarValueArray(vals())
      ValueSetArrayFromScalarValues(outV, vals())
      return TRUE
    case FUNC_REVERSE
      prep = TrySingleArgPassthroughOrCollect(args(), fnName, FALSE, outV, vals(), c)
      if prep = -1 orelse prep = 1 then return TRUE
      ReverseScalarValueArrayInPlace(vals(), c)
      ValueSetArrayFromScalarValues(outV, vals())
      return TRUE
    case FUNC_FLAT
      if ubound(args) = -1 then
        ValueInitArrayLike(outV, 0, -1)
        return TRUE
      end if
      prep = TrySingleArgPassthroughOrCollect(args(), fnName, FALSE, outV, vals(), c)
      if prep = -1 orelse prep = 1 then return TRUE
      ValueSetArrayFromScalarValues(outV, vals())
      return TRUE
    case FUNC_UNPACK
      if ubound(args) = 0 then
        outV = args(0)
      else
        c = CollectArgsAsScalarValues(args(), vals())
        if c <= 0 then
          ValueInitArrayLike(outV, 0, -1)
        else
          ValueSetArrayFromScalarValues(outV, vals())
        end if
      end if
      outV.expandArgs = TRUE
      return TRUE
    case FUNC_UNIQUE
      prep = TrySingleArgPassthroughOrCollect(args(), fnName, FALSE, outV, vals(), c)
      if prep = -1 orelse prep = 1 then return TRUE
      return TryBuiltinUniqueScalars(vals(), c, outV)
    case FUNC_LEN
      ValueSetSmInt(outV, CountFlattenedArgs(args()))
      return TRUE
    case else
      return FALSE
  end select
end function

private function TryHandleBuiltinScalarBinary(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  select case fnId
    case FUNC_LOG
      if TryBuiltinMapBinaryTwoArgCore(args(), fnName, FUNC_LOG, FALSE, outV) = FALSE andalso gSession.parseError = FALSE then
        SetBinaryBuiltinBroadcastFailure(fnName, args(0), args(1), 2)
      end if
      return TRUE
    case FUNC_ATAN2
      if TryBuiltinMapBinaryTwoArgCore(args(), fnName, FUNC_ATAN2, TRUE, outV) = FALSE andalso gSession.parseError = FALSE then
        SetBinaryBuiltinBroadcastFailure(fnName, args(0), args(1), 2)
      end if
      return TRUE
    case FUNC_HYPOT
      if TryBuiltinMapBinaryTwoArgCore(args(), fnName, FUNC_HYPOT, FALSE, outV) = FALSE andalso gSession.parseError = FALSE then
        SetBinaryBuiltinBroadcastFailure(fnName, args(0), args(1), 2)
      end if
      return TRUE
    case FUNC_MOD
      if ValueApplyBinarySmInt(args(0), args(1), OP_BIT_MOD, outV) <> APPLY_OK andalso gSession.parseError = FALSE then
        SetBinaryBuiltinBroadcastFailure(fnName, args(0), args(1), 2)
      end if
      return TRUE
    case FUNC_POW
      if ValueApplyBinary(args(0), args(1), CHAR_CARET, outV) = FALSE andalso gSession.parseError = FALSE then
        SetBinaryBuiltinBroadcastFailure(fnName, args(0), args(1), 2)
      end if
      return TRUE
    case else
      return FALSE
  end select
end function

private function ScalarIsNegativeIntegerFact(byref s as ScalarValue) as Boolean
  if ScalarHasNonzeroImaginaryPart(s) then return FALSE
  dim n as SmInt
  if TryGetExactSmIntScalar(s, n) = FALSE then return FALSE
  return n < 0
end function

private function EvalValueHasNegativeIntegerFact(byref v as EvalValue) as Boolean
  if v.kind = VK_ARRAY then
    if ubound(v.arr) < lbound(v.arr) then return FALSE
    dim i as Integer
    for i = lbound(v.arr) to ubound(v.arr)
      if ScalarIsNegativeIntegerFact(v.arr(i)) then return TRUE
    next i
    return FALSE
  end if
  if v.kind <> VK_SCALAR then return FALSE
  return ScalarIsNegativeIntegerFact(v.scalarValue)
end function

private function TryHandleBuiltinSpecialScalars(byval fnId as Integer, byref fn as String, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  select case fnId
    case FUNC_FACT
      if Parser_SupportComplexNumbers then
        if EvalValueHasNegativeIntegerFact(args(0)) then
          SetNonNegativeIntegerError(fnName)
        elseif ApplyUnaryFunction(fn, args(0), outV) = FALSE then
          SetNumericErrorInFunction(fnName)
        end if
      elseif args(0).kind = VK_ARRAY then
        if ValueArrayLen(args(0)) <= 0 then
          ValueInitArrayLike(outV, 0, -1)
        elseif TryMapFactorialIntegerArray(args(0), outV) = FALSE then
          SetNonNegativeIntegerError(fnName)
        end if
      elseif TryApplyFactorial(args(0), outV) = FALSE then
        SetNonNegativeIntegerError(fnName)
      end if
      return TRUE
    case FUNC_FACTORINT
      if Parser_SupportComplexNumbers andalso EvalValueHasNonzeroImaginary(args(0)) then
        SetIntegerValuesError(fnName)
        return TRUE
      end if
      if args(0).kind = VK_ARRAY then
        SetScalarValuesError(fnName)
        return TRUE
      end if
      dim factorintTooWide as Boolean
      dim factorintUnfactorable as Boolean
      if TryApplyFactorint(args(0), outV, factorintTooWide, factorintUnfactorable) = FALSE then
        if factorintTooWide then
          SetParseError(fnName & FB_STR_INPUT_LIMITED_TO_64_BITS)
        elseif factorintUnfactorable then
          SetParseError(fnName & FB_STR_FACTORINT_UNABLE_TO_FACTOR)
        else
          SetIntegerValuesError(fnName)
        end if
      end if
      return TRUE
    case FUNC_RAND
      ValueSetScalar(outV, rnd)
      return TRUE
    case FUNC_RANDOM
      if args(0).kind <> VK_SCALAR orelse args(1).kind <> VK_SCALAR then
        SetScalarValuesError(fnName)
        return TRUE
      end if
      ValueSetScalar(outV, args(0).scalar + (args(1).scalar - args(0).scalar) * rnd)
      return TRUE
    case FUNC_CLAMP
      if args(1).kind <> VK_SCALAR orelse args(2).kind <> VK_SCALAR then
        SetScalarMinMaxError(fnName)
        return TRUE
      end if
      if ApplyClamp(args(0), args(1), args(2), outV) = FALSE then SetNumericErrorInFunction(fnName)
      return TRUE
    case else
      if TryApplyScalarBinaryIntegerBuiltin(fnId, fnName, args(), outV) then return TRUE
      return FALSE
  end select
end function

private function TryHandleBuiltinBaseFormat(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if GetBuiltinCategory(fnId) <> BC_BASE_FORMAT then return FALSE
  dim c as Integer
  if ubound(args) = 0 then
    outV = args(0)
  else
    dim formatVals() as ScalarValue
    c = CollectArgsAsScalarValues(args(), formatVals())
    if c <= 0 then
      ValueInitArrayLike(outV, 0, -1)
    else
      ValueSetArrayFromScalarValues(outV, formatVals())
    end if
  end if
  ApplyBuiltinFormatRenderMeta(fnId, outV)
  ClearBaseFormatIntPowerDisplay(outV)
  return TRUE
end function

private function TryHandleBuiltinDegRad(byval fnId as Integer, byref fn as String, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if (fnId <> FUNC_DEG) andalso (fnId <> FUNC_RAD) then return FALSE
  if Parser_SupportComplexNumbers andalso CallArgsInvolveComplex(args()) then
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    return TRUE
  end if
  if ubound(args) = 0 then
    if ApplyUnaryFunction(fn, args(0), outV) = FALSE then SetNumericErrorInFunction(fnName)
    return TRUE
  end if
  dim angleVals() as ScalarValue
  dim c as Integer = CollectArgsAsScalarValues(args(), angleVals())
  if c <= 0 then
    ValueInitArrayLike(outV, 0, -1)
    return TRUE
  end if
  dim angleArr as EvalValue
  ValueSetArrayFromScalarValues(angleArr, angleVals())
  if MapUnaryEvalValueById(fnId, angleArr, outV) = FALSE then SetNumericErrorInFunction(fnName)
  return TRUE
end function

private function TryDispatchBuiltinCall(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  dim fn as String = lcase(fnName)
  if TryBuiltinDispatchWithTime(fnId, fnName, args(), outV) then return TRUE
  if TryEvaluateBuiltinAggregate(fnId, fnName, args(), outV) then return TRUE
  if TryBuiltinDispatchWithComplex(fnId, fnName, args(), outV) then return TRUE
  if TryHandleBuiltinRange(fnId, fnName, args(), outV) then return TRUE
  if TryHandleBuiltinRepeat(fnId, fnName, args(), outV) then return TRUE
  if TryHandleBuiltinArrayTransform(fnId, fnName, args(), outV) then return TRUE
  if TryHandleBuiltinScalarBinary(fnId, fnName, args(), outV) then return TRUE
  if TryHandleBuiltinSpecialScalars(fnId, fn, fnName, args(), outV) then return TRUE
  if TryHandleBuiltinBaseFormat(fnId, fnName, args(), outV) then return TRUE
  if (fnId = FUNC_POLAR) orelse (fnId = FUNC_CART) then
    TryBuiltinPolarCart(fnId, fnName, args(), outV)
    return TRUE
  end if
  if TryHandleBuiltinDegRad(fnId, fn, fnName, args(), outV) then return TRUE
  if IsUnaryBuiltin(fnName) then
    if ApplyUnaryFunction(fn, args(0), outV) = FALSE then SetNumericErrorInFunction(fnName)
    return TRUE
  end if
  return FALSE
end function

private function ParseIifArgSpans(spanStart() as ZString ptr, byref spanCount as Integer, byval validateFrags as Boolean) as Boolean
  spanCount = 0
  if gSession.pStream[0] = CHAR_COMMA then
    SetParseErrorById(PARSE_ERR_UNEXPECTED_COMMA)
    return FALSE
  end if
  if gSession.pStream[0] = CHAR_RPAREN then return TRUE
  do
    if spanCount = 0 then
      redim spanStart(0 to 0)
    else
      redim preserve spanStart(0 to spanCount)
    end if
    dim armStart as ZString ptr = gSession.pStream
    spanStart(spanCount) = armStart
    spanCount += 1
    '' Bracket-scan positions arms without OS-recursing through nested iif.
    dim fragLen as Integer = 0
    NestAdvanceExprSpan(fragLen)
    if gSession.parseError then return FALSE
    if validateFrags then
      dim armEnd as ZString ptr = gSession.pStream
      dim savedStream as ZString ptr = gSession.pStream
      dim savedExprStart as ZString ptr = gSession.exprStart
      dim savedAllow as Boolean = gSession.nestAllowYield
      dim savedByte as UByte = armEnd[0]
      gSession.nestAllowYield = FALSE
      armEnd[0] = CHAR_NUL
      gSession.pStream = armStart
      gSession.exprStart = gSession.pStream
      dim ignored as EvalValue = NestParseFrameBody()
      gSession.nestAllowYield = savedAllow
      if gSession.parseError then
        armEnd[0] = savedByte
        gSession.pStream = savedStream
        gSession.exprStart = savedExprStart
        return FALSE
      end if
      SkipSpaces()
      if gSession.pStream[0] <> CHAR_NUL then
        SetParseErrorById(PARSE_ERR_UNEXPECTED_INPUT)
        armEnd[0] = savedByte
        gSession.pStream = savedStream
        gSession.exprStart = savedExprStart
        return FALSE
      end if
      armEnd[0] = savedByte
      gSession.pStream = savedStream
      gSession.exprStart = savedExprStart
    end if
    SkipSpaces()
    dim hasComma as Boolean
    if TryConsumeCommaArgSeparator(hasComma) = FALSE then return FALSE
    if hasComma = FALSE then exit do
  loop
  return TRUE
end function

private sub SetFilterOrSortbyExpects(byref fnLower as String, byref expectsOne as String, byref expectsUnary as String)
  expectsOne = FB_STR_SORTBY_EXPECTS_ONE_FUNCTION
  expectsUnary = FB_STR_SORTBY_EXPECTS_UNARY_FUNCTION
  if fnLower = FB_STR_FILTER then
    expectsOne = FB_STR_FILTER_EXPECTS_ONE_FUNCTION
    expectsUnary = FB_STR_FILTER_EXPECTS_UNARY_FUNCTION
  end if
end sub

'' While gSession.syntaxCheckDepth > 0, calls are parsed for shape and arity only.
private function ParseCallInIifSyntaxCheck(byref fnName as String) as EvalValue
  dim outV as EvalValue
  ValueSetSmInt(outV, 0)
  dim args() as EvalValue
  dim argsCount as Integer = 0
  dim argsCap as Integer = 0
  dim fnLower as String = lcase(fnName)
  if fnLower = FB_STR_SORTBY orelse fnLower = FB_STR_FILTER then
    dim expectsOne as String
    dim expectsUnary as String
    SetFilterOrSortbyExpects(fnLower, expectsOne, expectsUnary)
    if TryParseUnaryFunctionCallArguments(args(), argsCount, argsCap, expectsOne, expectsUnary) = FALSE then return outV
  else
    if TryParseCallArguments(args(), argsCount, argsCap) = FALSE then return outV
  end if
  if TryConsumeClosingParenOrSetError() = FALSE then return outV
  if gSession.parseError then return outV

  dim fnId as Integer = TryFindBuiltinFunctionId(fnLower)
  dim skipArity as Boolean = FALSE
  if argsCount > 0 then
    dim argI as Integer
    for argI = 0 to argsCount - 1
      if args(argI).expandArgs then
        skipArity = TRUE
        exit for
      end if
    next argI
  end if
  if gSession.iifDeferCallArity = 0 andalso skipArity = FALSE then
    if fnId >= 0 then
      dim minArgs as Integer = 0
      dim maxArgs as Integer = 0
      GetBuiltinArity(fnId, minArgs, maxArgs)
      if minArgs >= 0 then
        if ValidateCallArity(minArgs, maxArgs, argsCount, fnName) = FALSE then return outV
      end if
    else
      dim udfIdx as Integer = FindFunctionIndex(fnName)
      if udfIdx >= 0 then
        dim pCount as Integer = 0
        if ubound(userFunctions(udfIdx).params) >= lbound(userFunctions(udfIdx).params) then
          pCount = ubound(userFunctions(udfIdx).params) - lbound(userFunctions(udfIdx).params) + 1
        end if
        if pCount <> argsCount then
          SetExactArgCountError(fnName, pCount, argsCount)
          return outV
        end if
      end if
    end if
  end if
  if fnId = FUNC_UNPACK then outV.expandArgs = TRUE
  return outV
end function

'' iif(condition, expr_if_true, expr_if_false). Both branches are syntax-checked.
'' Only the selected branch is evaluated.
private function ParseIifCall() as EvalValue
  dim outV as EvalValue
  ValueSetSmInt(outV, 0)
  if gSession.syntaxCheckDepth > 0 then
    dim nested() as ZString ptr
    dim nestedCount as Integer = 0
    if ParseIifArgSpans(nested(), nestedCount, TRUE) = FALSE then return outV
    if TryConsumeClosingParenOrSetError() = FALSE then return outV
    if gSession.parseError then return outV
    if gSession.iifDeferCallArity = 0 andalso nestedCount <> 3 then
      SetExactArgCountError(GetFunctionName(FUNC_IIF), 3, nestedCount)
    end if
    return outV
  end if

  dim spanStart() as ZString ptr
  dim spanCount as Integer = 0
  gSession.syntaxCheckDepth += 1
  gSession.iifDeferCallArity = 1
  '' Extract-only: validating here would OS-recurse through nested iif arms.
  dim spansOk as Boolean = ParseIifArgSpans(spanStart(), spanCount, FALSE)
  gSession.iifDeferCallArity = 0
  gSession.syntaxCheckDepth -= 1
  if spansOk = FALSE then return outV
  if TryConsumeClosingParenOrSetError() = FALSE then return outV
  dim endPtr as ZString ptr = gSession.pStream
  if spanCount <> 3 then
    SetExactArgCountError(GetFunctionName(FUNC_IIF), 3, spanCount)
    return outV
  end if

  gSession.pStream = spanStart(0)
  dim cond as EvalValue = NestEval()
  gSession.pStream = endPtr
  if gSession.parseError then return cond

  dim takeTrue as Boolean = EvalValueIsTruthy(cond)
  dim otherIdx as Integer = 2
  dim selectedIdx as Integer = 1
  if takeTrue = FALSE then
    otherIdx = 1
    selectedIdx = 2
  end if

  gSession.syntaxCheckDepth += 1
  gSession.pStream = spanStart(otherIdx)
  NestEval()
  gSession.syntaxCheckDepth -= 1
  gSession.pStream = endPtr
  if gSession.parseError then return outV

  gSession.pStream = spanStart(selectedIdx)
  dim branch as EvalValue = NestEval()
  gSession.pStream = endPtr
  return branch
end function

private function IsInstanceTypeName(byref typeName as String) as Boolean
  return (typeName = FB_STR_INT) orelse (typeName = FB_STR_FLOAT) orelse (typeName = FB_STR_TIME) orelse _
         (typeName = FB_STR_COMPLEX) orelse (typeName = FB_STR_ARRAY) orelse (typeName = FB_STR_LIST)
end function

'' One value, one 0/1 result. Array, then complex, then time, then exact int, then float.
private function ValueIsInstanceOfType(byref v as EvalValue, byref typeName as String) as Boolean
  if v.kind = VK_ARRAY then
    return (typeName = FB_STR_ARRAY) orelse (typeName = FB_STR_LIST)
  end if
  if v.kind <> VK_SCALAR then return FALSE
  if (Parser_SupportComplexNumbers <> FALSE) andalso ScalarHasNonzeroImaginaryPart(v.scalarValue) then
    return (typeName = FB_STR_COMPLEX)
  end if
  if ScalarIsTime(v.scalarValue) then
    return (typeName = FB_STR_TIME)
  end if
  if ScalarHasExactIntegerPayload(v.scalarValue) then
    return (typeName = FB_STR_INT)
  end if
  return (typeName = FB_STR_FLOAT)
end function

'' isinstance(value, type). The type is a bare name, not an expression.
'' Syntax-check validates the name and the written arity. unpack expansion is checked on the real call.
private function ParseIsInstanceCall() as EvalValue
  dim outV as EvalValue
  ValueSetSmInt(outV, 0)
  dim fnName as String = GetFunctionName(FUNC_ISINSTANCE)
  SkipSpaces()
  if gSession.pStream[0] = CHAR_RPAREN then
    gSession.pStream += 1
    if gSession.iifDeferCallArity = 0 then SetExactArgCountError(fnName, 2, 0)
    return outV
  end if
  if gSession.pStream[0] = CHAR_COMMA then
    SetParseErrorById(PARSE_ERR_UNEXPECTED_COMMA)
    return outV
  end if

  dim valueV as EvalValue = NestEval()
  if gSession.parseError then return outV
  SkipSpaces()
  dim hasComma as Boolean
  if TryConsumeCommaArgSeparator(hasComma) = FALSE then return outV
  if hasComma = FALSE then
    if TryConsumeClosingParenOrSetError() = FALSE then return outV
    if gSession.iifDeferCallArity = 0 then SetExactArgCountError(fnName, 2, 1)
    return outV
  end if

  SkipSpaces()
  if IsIdentStartChar(asc(gSession.pStream[0])) = FALSE then
    SetParseError(fnName & FB_STR_PAR_EXPECTS_A_TYPE_NAME)
    return outV
  end if
  dim typeTok as String = lcase(ConsumeIdentTokenFromStream())
  SkipSpaces()
  if (gSession.pStream[0] <> CHAR_RPAREN) andalso (gSession.pStream[0] <> CHAR_COMMA) then
    SetParseError(fnName & FB_STR_PAR_EXPECTS_A_TYPE_NAME)
    return outV
  end if
  if IsInstanceTypeName(typeTok) = FALSE then
    SetParseError(FB_STR_UNKNOWN_TYPE_NAME_COLON & typeTok)
    return outV
  end if

  dim argc as Integer = 2
  do
    if TryConsumeCommaArgSeparator(hasComma) = FALSE then return outV
    if hasComma = FALSE then exit do
    NestEval()
    if gSession.parseError then return outV
    argc += 1
  loop
  if TryConsumeClosingParenOrSetError() = FALSE then return outV
  if argc <> 2 then
    if gSession.iifDeferCallArity = 0 then SetExactArgCountError(fnName, 2, argc)
    return outV
  end if
  if gSession.syntaxCheckDepth > 0 then return outV

  if valueV.expandArgs then
    dim nItems as Integer = 1
    if valueV.kind = VK_ARRAY then nItems = ValueArrayLen(valueV)
    if nItems <> 1 then
      SetExactArgCountError(fnName, 2, nItems + 1)
      return outV
    end if
    if valueV.kind = VK_ARRAY then
      dim elemV as EvalValue
      ValueGetArrayElemAsScalar(valueV, lbound(valueV.arr), elemV)
      valueV = elemV
    end if
  end if
  if ValueIsInstanceOfType(valueV, typeTok) then
    ValueSetSmInt(outV, 1)
  else
    ValueSetSmInt(outV, 0)
  end if
  return outV
end function

private function ParseFunctionCall(byref fnName as String) as EvalValue
  dim outV as EvalValue
  if gSession.pStream[0] <> CHAR_LPAREN then SetMissingOpeningBracketError(): return outV
  gSession.pStream += 1
  SkipSpaces()
  if TrySetIncompleteOpenedFunctionCallHint(fnName) then return outV
  if lcase(fnName) = FB_STR_IIF then return ParseIifCall()
  if lcase(fnName) = FB_STR_ISINSTANCE then return ParseIsInstanceCall()
  if gSession.syntaxCheckDepth > 0 then return ParseCallInIifSyntaxCheck(fnName)

  dim args() as EvalValue
  dim argsCount as Integer = 0
  dim argsCap as Integer = 0
  dim fnLower as String = lcase(fnName)
  if fnLower = FB_STR_SORTBY orelse fnLower = FB_STR_FILTER then
    dim expectsOne as String
    dim expectsUnary as String
    SetFilterOrSortbyExpects(fnLower, expectsOne, expectsUnary)
    if TryParseUnaryFunctionCallArguments(args(), argsCount, argsCap, expectsOne, expectsUnary) = FALSE then return outV
  else
    if TryParseCallArguments(args(), argsCount, argsCap) = FALSE then return outV
  end if

  if TryConsumeClosingParenOrSetError() = FALSE then return outV
  if gSession.parseError then return outV

  if argsCount = 0 then
    erase args
  elseif argsCap <> argsCount then
    redim preserve args(0 to argsCount - 1)
  end if

  dim fn as String = fnLower
  dim fnId as Integer = TryFindBuiltinFunctionId(fn)
  if GetBuiltinCategory(fnId) = BC_SORTBY then
    TryBuiltinSortby(fnName, args(), outV)
  elseif GetBuiltinCategory(fnId) = BC_FILTER then
    TryBuiltinFilter(fnName, args(), outV)
  elseif GetBuiltinCategory(fnId) = BC_RATIO then
    TryBuiltinRatio(fnName, args(), outV)
  else
    NormalizeCallArgs(args())
    if ValidateBuiltinCallArgs(fnId, fnName, args()) <> FALSE then
      if ValidateBuiltinCallArity(fnId, fnName, args()) <> FALSE then
        if TryDispatchBuiltinCall(fnId, fnName, args(), outV) = FALSE then
          if EvaluateUserFunction(fnName, args(), outV) = FALSE then
            AppendUniqueName(gSession.unknownFuncsText, fnName)
            ValueSetSmInt(outV, 0)
          end if
        end if
      end if
    end if
  end if
  return outV
end function

private function ParseScalarNumericValue(byref n as EvalValue) as Boolean
  dim dVal as SmFloat = 0
  dim keepExactInt as Boolean = FALSE
  dim keepInt as SmInt = 0
  dim keepExactUInt as Boolean = FALSE
  dim keepUInt as SmUInt = 0
  dim numIntDigits as Integer = 0

  if IsDecimalRadixPrefixedAt(gSession.pStream) then
    dim prefixLower as UByte = 0
    dim radix as SmUInt = 0
    if gSession.pStream[1] = CHAR_LC_X orelse gSession.pStream[1] = CHAR_X then
      prefixLower = CHAR_LC_X
      radix = 16
    elseif gSession.pStream[1] = CHAR_LC_B orelse gSession.pStream[1] = CHAR_B then
      prefixLower = CHAR_LC_B
      radix = 2
    elseif gSession.pStream[1] = CHAR_LC_O orelse gSession.pStream[1] = CHAR_O then
      prefixLower = CHAR_LC_O
      radix = 8
    end if
    if prefixLower <> 0 then
      if TryParsePrefixedSmUIntLiteral(prefixLower, radix, keepUInt) = FALSE then
        SetInvalidPrefixedLiteralError(prefixLower)
        return FALSE
      end if

      dVal = SmCFloat(keepUInt)
      keepExactUInt = TRUE
      if keepUInt <= SM_INT_MAX_U then
        keepExactInt = TRUE
        keepInt = SmCInt(keepUInt)
      end if
    end if
  end if

  if keepExactUInt = FALSE then
    ' Decimal: single pass accumulates float + optional exact SmUInt metadata.
    dim litStart as ZString ptr = gSession.pStream
    dim decIntAcc as SmUInt = 0
    dim decFracAcc as SmUInt = 0
    dim numFracDigits as Integer = 0
    dim decIntOverflow as Boolean = FALSE
    dim intPartStarted as Boolean = FALSE
    dim hasDigit as Boolean = FALSE
    const SMUINT_MAX_DIV10 as SmUInt = (SM_UINT_MAX \ SmCUInt(10))
    const SMUINT_MAX_MOD10 as Integer = CInt(SM_UINT_MAX mod SmCUInt(10))

    ' Parse integer part, skip leading zeros
    while gSession.pStream[0] >= CHAR_DIGIT_0 andalso gSession.pStream[0] <= CHAR_DIGIT_9
      dim digit as Integer = (gSession.pStream[0] - CHAR_DIGIT_0)
      hasDigit = TRUE
      if digit <> 0 then
        intPartStarted = TRUE
      end if
      if intPartStarted then
        if not decIntOverflow then
          if (decIntAcc > SMUINT_MAX_DIV10) orelse (decIntAcc = SMUINT_MAX_DIV10 andalso digit > SMUINT_MAX_MOD10) then
            decIntOverflow = TRUE
            decIntAcc = 0
          else
            decIntAcc = quickMult10(decIntAcc) + SmCUInt(digit)
          end if
        end if
        numIntDigits += 1
      end if
      gSession.pStream += 1
    wend

    ' Parse fractional part
    if gSession.pStream[0] = CHAR_DOT then
      intPartStarted = TRUE
      gSession.pStream += 1
      while gSession.pStream[0] >= CHAR_DIGIT_0 andalso gSession.pStream[0] <= CHAR_DIGIT_9
        dim digit as Integer = (gSession.pStream[0] - CHAR_DIGIT_0)
        hasDigit = TRUE
        if not decIntOverflow then
          if (decFracAcc > SMUINT_MAX_DIV10) orelse (decFracAcc = SMUINT_MAX_DIV10 andalso digit > SMUINT_MAX_MOD10) then
            decIntOverflow = TRUE
            decFracAcc = 0
          else
            decFracAcc = quickMult10(decFracAcc) + SmCUInt(digit)
          end if
        end if
        numFracDigits += 1
        gSession.pStream += 1
      wend
    end if

    ' Check if we have any digits
    if numIntDigits = 0 andalso numFracDigits = 0 then
      if not hasDigit then
        SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
        return FALSE
      end if
      dVal = 0
      keepExactInt = TRUE
      keepInt = 0
      keepExactUInt = TRUE
      keepUInt = 0
    end if

    ' Parse exponent
    dim expVal as Integer = 0
    dim expNegative as Boolean = FALSE
    dim exactIntLiteral as Boolean = FALSE
    dim hasExponent as Boolean = FALSE
    if gSession.pStream[0] = CHAR_LC_E orelse gSession.pStream[0] = CHAR_E then
      hasExponent = TRUE
      dim pExp as ZString ptr = gSession.pStream + 1
      if pExp[0] = CHAR_MINUS then
        expNegative = TRUE
        pExp += 1
      elseif pExp[0] = CHAR_PLUS then
        pExp += 1
      end if
      if pExp[0] < CHAR_DIGIT_0 orelse pExp[0] > CHAR_DIGIT_9 then
        SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
        return FALSE
      end if
      dim expDigits as Integer = 0
      gSession.pStream = pExp
      while gSession.pStream[0] >= CHAR_DIGIT_0 andalso gSession.pStream[0] <= CHAR_DIGIT_9
        dim digit as Integer = (gSession.pStream[0] - CHAR_DIGIT_0)
        if digit <> 0 orelse expDigits <> 0 then
          if expDigits < 4 then
            expVal = expVal * 10 + digit
          end if
          expDigits += 1
        end if
        gSession.pStream += 1
      wend
      if expNegative then
        expVal = -expVal
      end if
    end if

    if not decIntOverflow then
      ' Compute adjustment: exponent - fracDigits
      dim adjust as Integer = expVal - numFracDigits
      if adjust >= 0 then
        ' Positive adjustment: combine int and frac parts, then scale
        dim significantDigits as Integer = numIntDigits + numFracDigits
        if significantDigits + adjust > SM_UINT_DIGITS10 then
          ' Result would exceed SmUInt range
          decIntOverflow = TRUE
        elseif numFracDigits = 0 andalso adjust = 0 then
          ' Pure decimal integer without exponent: mantissa already in decIntAcc (skip mult/add no-ops)
          dVal = SmCFloat(decIntAcc)
          keepExactUInt = TRUE
          keepUInt = decIntAcc
          exactIntLiteral = TRUE
        else
          ' Combine: intPart * 10^fracDigits + fracPart (checked: silent ULongInt wrap must not attach exact uint metadata)
          dim exactDecUInt as SmUInt = decIntAcc
          if TryMult10_N_TimesImpl(exactDecUInt, numFracDigits, exactDecUInt) = FALSE then
            decIntOverflow = TRUE
          elseif TryAddSmUIntChecked(exactDecUInt, decFracAcc, exactDecUInt) = FALSE then
            decIntOverflow = TRUE
          elseif adjust > 0 then
            if TryMult10_N_TimesImpl(exactDecUInt, adjust, exactDecUInt) = FALSE then decIntOverflow = TRUE
          end if

          if decIntOverflow = FALSE then
            decIntAcc = exactDecUInt
            numFracDigits = 0
            dVal = SmCFloat(exactDecUInt)
            keepExactUInt = TRUE
            keepUInt = decIntAcc
            exactIntLiteral = TRUE
          end if
        end if
      else
        ' Negative adjustment: check if exactly divisible
        dim divisor as Integer = -adjust
        if divisor <= numFracDigits then
          dim pow10Divisor as SmUInt
          if TryMult10_N_TimesImpl(SmCUInt(1), divisor, pow10Divisor) then
            ' Check if the last 'divisor' fractional digits are all zero
            dim fracRemainder as SmUInt = decFracAcc mod pow10Divisor
            if fracRemainder = SmCUInt(0) then
              ' Divisible: result is exact integer
              dim resultDigits as Integer = numIntDigits + numFracDigits - divisor
              exactIntLiteral = TRUE
              if resultDigits = 0 then
                decIntAcc = 0
              elseif resultDigits <= SM_UINT_DIGITS10 then
                ' Combine and reduce by divisor
                dim exactDecUInt as SmUInt = decIntAcc
                if TryMult10_N_TimesImpl(exactDecUInt, numFracDigits - divisor, exactDecUInt) = FALSE then
                  exactIntLiteral = FALSE
                elseif TryAddSmUIntChecked(exactDecUInt, decFracAcc \ pow10Divisor, exactDecUInt) = FALSE then
                  exactIntLiteral = FALSE
                else
                  decIntAcc = exactDecUInt
                end if
              else
                ' Too many result digits
                exactIntLiteral = FALSE
              end if
              if exactIntLiteral then
                numFracDigits = 0
                dVal = SmCFloat(decIntAcc)
              end if
            end if
          end if
        end if
      end if
    end if

    if numFracDigits = 0 andalso exactIntLiteral then
      if decIntAcc <= SM_INT_MAX_U then
        keepExactInt = TRUE
        keepInt = SmCInt(decIntAcc)
      end if
      keepExactUInt = TRUE
      keepUInt = decIntAcc
    elseif hasDigit then
      '' Correctly rounded; the digit-by-digit accumulation above is off by ulps without x87 extended precision.
      dVal = strtod(litStart, NULL)
    end if
  end if

  if keepExactUInt andalso keepUInt <= SM_INT_MAX_U then
    if keepExactInt = FALSE then
      keepExactInt = TRUE
      keepInt = SmCInt(keepUInt)
    end if
  end if

  '' Digit-exact integer literals (1, 1.0, 1.0e2, 0.123e4) keep full SmInt/SmUInt provenance.
  '' Non-integer decimals stay plain float - Bound H MaybeExact is only for computed results.
  if keepExactUInt andalso keepUInt > SM_INT_MAX_U then
    ValueSetSmUInt(n, keepUInt)
  elseif keepExactInt then
    ValueSetSmInt(n, keepInt)
  elseif keepExactUInt then
    ValueSetSmUInt(n, keepUInt)
  else
    ValueSetScalar(n, dVal)
  end if
  return TRUE
end function

private function FinishFactor(byref n as EvalValue, byval skipTightImagSuffix as Boolean, byval allowIndex as Boolean) as EvalValue
  dim indexed as EvalValue
  if gSession.parseError = FALSE andalso allowIndex then
    while TRUE
      dim saved as ZString ptr = gSession.pStream
      SkipSpaces()
      if gSession.pStream[0] <> CHAR_LBRACKET then
        gSession.pStream = saved
        exit while
      end if
      if TryParseArrayIndex(n, indexed) = FALSE then return n
      n = indexed
    wend
  end if
  if gSession.parseError = FALSE andalso skipTightImagSuffix = FALSE then TryApplyTightImagSuffixToEvalValue(n)
  return n
end function

private function ParseFactor() as EvalValue
  dim n as EvalValue
  ValueSetSmInt(n, 0)
  gSession.wasPercentage = FALSE
  dim skipTightImagSuffix as Boolean = FALSE
  dim allowIndex as Boolean = TRUE

  SkipSpaces()
  if IsNumericLiteralStartChar(asc(gSession.pStream[0])) then
    if Parser_SupportTimeValues then
      select case ClassifyNumericLiteralAtCursor()
      case NLK_COLON_TIME
        if TryParseScalarTimeLiteral(n) = FALSE then return n
        skipTightImagSuffix = TRUE
      case NLK_COMPACT_TIME
        if TryParseCompactSuffixTimeLiteral(n) = FALSE then
          if gSession.parseError then return n
          if not ParseScalarNumericValue(n) then return n
        else
          skipTightImagSuffix = TRUE
        end if
      case else
        if not ParseScalarNumericValue(n) then return n
      end select
    else
      if not ParseScalarNumericValue(n) then return n
    end if
  elseif IsIdentStartChar(asc(gSession.pStream[0])) then
    dim firstIdentB as UByte = gSession.pStream[0]
    dim identStart as ZString ptr = gSession.pStream
    dim nam as String = ConsumeIdentTokenFromStream()
    SkipSpaces()
    if gSession.pStream[0] = CHAR_LPAREN then
      if gSession.nestDriveKind <> NEST_DRIVE_IDLE andalso gSession.exprStart <> 0 then
        gSession.nestPendingCallOffset = CInt(identStart - gSession.exprStart)
        gSession.nestPendingCallOffsetValid = TRUE
      end if
      n = ParseFunctionCall(nam)
      if gSession.parseError then return n
    else
      dim canIndex as Boolean = TRUE
      if TryGetConstant(nam, n) = FALSE then
        if GetVariable(nam, n) = FALSE then
          if TryHandleUnknownIdentifier(nam, n, canIndex, identStart) = FALSE then return n
        end if
      end if
      TryOverrideBareImagUnitIdent(n, firstIdentB, nam)
      if canIndex = FALSE then allowIndex = FALSE
    end if
  elseif gSession.pStream[0] = CHAR_LPAREN then
    gSession.pStream += 1
    if gSession.pStream[0] = CHAR_COMMA then
      SetParseErrorById(PARSE_ERR_UNEXPECTED_COMMA)
      return n
    end if
    if gSession.pStream[0] = CHAR_RPAREN then
      if TryConsumeClosingParenOrSetError() = FALSE then return n
      ValueInitArrayLike(n, 0, -1)
      return FinishFactor(n, FALSE, TRUE)
    end if
    dim firstVal as EvalValue = NestEval()
    if gSession.parseError then return n
    SkipSpaces()
    if gSession.pStream[0] = CHAR_COMMA then
      dim elems() as EvalValue
      dim elemCap as Integer = 8
      dim elemCount as Integer = 1
      redim elems(0 to elemCap - 1)
      elems(0) = firstVal
      dim hasComma as Boolean = TRUE
      do
        if TryConsumeCommaArgSeparator(hasComma) = FALSE then return n
        if hasComma = FALSE then exit do
        dim nextVal as EvalValue = NestEval()
        if gSession.parseError then return n
        if elemCount >= elemCap then
          elemCap *= 2
          redim preserve elems(0 to elemCap - 1)
        end if
        elems(elemCount) = nextVal
        elemCount += 1
        SkipSpaces()
        if gSession.pStream[0] <> CHAR_COMMA andalso gSession.pStream[0] <> CHAR_RPAREN then
          SetMismatchedBracketBraceOrUnexpectedToken(asc(gSession.pStream[0]))
          return n
        end if
      loop while hasComma
      if TryConsumeClosingParenOrSetError() = FALSE then return n
      if elemCap <> elemCount then redim preserve elems(0 to elemCount - 1)
      dim vals() as ScalarValue
      dim flatCount as Integer = CollectArgsAsScalarValues(elems(), vals())
      if flatCount <= 0 then
        ValueInitArrayLike(n, 0, -1)
      else
        dim sawTime as Boolean = FALSE
        dim sawNonTime as Boolean = FALSE
        dim flatI as Integer
        for flatI = 0 to flatCount - 1
          if ScalarIsTime(vals(flatI)) then
            sawTime = TRUE
          else
            sawNonTime = TRUE
          end if
        next flatI
        if sawTime andalso sawNonTime then
          if gSession.syntaxCheckDepth = 0 then
            SetTimeArrayMixedError("array literal")
            return n
          end if
        end if
        ValueSetArrayFromScalarValues(n, vals())
      end if
    else
      if TryConsumeClosingParenOrSetError() = FALSE then return n
      n = firstVal
    end if
  else
    SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
  end if

  return FinishFactor(n, skipTightImagSuffix, allowIndex)
end function

private function TryConsumePostfixPercent(byref n as EvalValue) as Boolean
  SkipSpaces()
  if gSession.pStream[0] <> CHAR_PERCENT then return FALSE
  gSession.pStream += 1
  if IsPercentageTail() = FALSE then
    gSession.pStream -= 1
    return FALSE
  end if
  if gSession.syntaxCheckDepth > 0 then return TRUE
  if n.kind <> VK_SCALAR then
    SetParseErrorById(PARSE_ERR_PERCENTAGE_REQUIRES_SCALAR_VALUE)
    return TRUE
  end if
  ' A duration or a complex value is not a percent operand. `1:00 + 10%` still
  ' works: the `%` is on the real 10, and percent-of-the-left scales the duration.
  if ScalarIsTime(n.scalarValue) orelse _
     (Parser_SupportComplexNumbers andalso ScalarHasNonzeroImaginaryPart(n.scalarValue)) then
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    return TRUE
  end if
  dim divV as EvalValue
  dim outV as EvalValue
  ValueSetScalar(divV, 100.0)
  if ValueApplyBinary(n, divV, CHAR_DIVIDE, outV) = FALSE then
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    return TRUE
  end if
  n = outV
  gSession.wasPercentage = TRUE
  return TRUE
end function

private function PercentBeforePower() as Boolean
  SkipSpaces()
  if gSession.pStream[0] <> CHAR_PERCENT then return FALSE
  dim saved as ZString ptr = gSession.pStream
  gSession.pStream += 1
  dim ok as Boolean = IsPercentageTail()
  if ok then
    dim p as ZString ptr = SkipAsciiSpacesPtr(gSession.pStream)
    ok = (p[0] = CHAR_ASTERISK andalso p[1] = CHAR_ASTERISK)
  end if
  gSession.pStream = saved
  return ok
end function

private function ParsePower() as EvalValue
  dim n as EvalValue = ParseFactor()
  if gSession.parseError then return n
  SkipSpaces()
  ' `%` immediately before `**` is the base: `2%**3` is `(2%)**3`.
  if PercentBeforePower() then
    if TryConsumePostfixPercent(n) = FALSE then return n
    if gSession.parseError then return n
    gSession.wasPercentage = FALSE
    SkipSpaces()
  end if

  if gSession.pStream[0] = CHAR_ASTERISK andalso gSession.pStream[1] = CHAR_ASTERISK then
    if gSession.nativeExprDepth >= BoundEvalDepthMaxEffective() then
      SetMaxEvaluationDepthReachedError("")
      return n
    end if
    gSession.pStream += 2
    gSession.nativeExprDepth += 1
    dim rhs as EvalValue
    rhs = ParseUnary()
    gSession.nativeExprDepth -= 1
    if gSession.parseError then return n
    ApplyBinaryParserOpInPlace(n, rhs, CHAR_CARET)
    gSession.wasPercentage = FALSE
  end if
  return n
end function

private function TryConsumeMultiplicativeOp(byref op as UByte, byref useInt as Boolean, byref intOp as OperatorBitNameId) as Boolean
  op = 0
  useInt = FALSE
  intOp = OP_BIT_NONE
  if gSession.pStream[0] = CHAR_ASTERISK andalso gSession.pStream[1] <> CHAR_ASTERISK then
    op = CHAR_ASTERISK
    gSession.pStream += 1
    return TRUE
  end if
  if gSession.pStream[0] = CHAR_DIVIDE then
    op = CHAR_DIVIDE
    gSession.pStream += 1
    return TRUE
  end if
  if gSession.pStream[0] = CHAR_PERCENT then
    useInt = TRUE
    intOp = OP_BIT_MOD
    gSession.pStream += 1
    return TRUE
  end if
  if IsImplicitMulStart() then
    op = CHAR_ASTERISK
    return TRUE
  end if
  return FALSE
end function

private sub ApplyMultiplicativeOpInPlace(byref leftV as EvalValue, byref rightV as EvalValue, byval useInt as Boolean, byval intOp as OperatorBitNameId, byval op as UByte)
  if useInt then
    ApplySmIntParserOpInPlace(leftV, rightV, intOp)
  else
    ApplyBinaryParserOpInPlace(leftV, rightV, op)
  end if
end sub

private const PLAB_KIND_SMINT as Integer = 1
private const PLAB_KIND_ADDITIVE as Integer = 2
private const PLAB_KIND_COMPARISON as Integer = 3
private const PLAB_KIND_MULTIPLICATIVE as Integer = 4

'' Apply one collected unary prefix to ``v`` (ops are applied outside-in after the operand).
private function ApplyOneUnaryPrefixOp(byval op as UByte, byref v as EvalValue) as EvalValue
  if gSession.parseError then return v
  select case op
  case CHAR_PLUS
    return v
  case CHAR_MINUS
    dim outV as EvalValue
    if TryNegateEvalScalarUnary(v, outV) then return outV
    if Parser_SupportComplexNumbers andalso v.kind = VK_SCALAR then
      ' Unary '-' on a complex-capable scalar must negate both components directly.
      ' This avoids NaN/Inf component loss in the generic *(-1) fallback.
      dim ar as SmFloat, ai as SmFloat
      ScalarLoadCartesian(v.scalarValue, ar, ai)
      dim outI as SmFloat = -ai
      if IsNaNValue(ai) then outI = MakeNaN()
      ValueSetScalarComplexFromFloats(outV, -ar, outI)
      return outV
    end if
    dim minusOne as EvalValue
    ValueSetSmInt(minusOne, -1)
    if ApplyBinaryParserOp(v, minusOne, CHAR_ASTERISK, outV) = FALSE then return outV
    return outV
  case CHAR_TILDE
    if gSession.syntaxCheckDepth > 0 then
      '' Complex ~ is a run-time check, same as bitwise and indexing.
      ValueSetSmInt(v, 0)
      return v
    end if
    if Parser_SupportComplexNumbers andalso EvalValueHasNonzeroImaginary(v) then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return v
    end if
    dim outT as EvalValue
    dim minusOneT as EvalValue
    ValueSetSmInt(minusOneT, -1)
    if ApplySmIntParserOp(v, minusOneT, OP_BIT_XOR, outT) = FALSE then return outT
    return outT
  case CHAR_EXCLAMATION
    ValueSetBoolResult(not EvalValueIsTruthy(v), v)
    return v
  end select
  return v
end function

private function ParseUnary() as EvalValue
  '' Iterative prefix consume (+ - ~ !) with soft-cap; avoids native stack overflow on long chains.
  dim ops() as UByte
  dim nOps as Integer = 0
  dim opCap as Integer = 16
  redim ops(0 to opCap - 1)
  dim maxDepth as Integer = BoundEvalDepthMaxEffective()

  do
    SkipSpaces()
    dim ch as UByte = gSession.pStream[0]
    if ch = CHAR_PLUS orelse ch = CHAR_MINUS orelse ch = CHAR_TILDE orelse _
       (ch = CHAR_EXCLAMATION andalso gSession.pStream[1] <> CHAR_EQUALS) then
      if nOps >= maxDepth then
        SetMaxEvaluationDepthReachedError("")
        dim errV as EvalValue
        ValueSetSmInt(errV, 0)
        return errV
      end if
      if nOps >= opCap then
        opCap *= 2
        redim preserve ops(0 to opCap - 1)
      end if
      ops(nOps) = ch
      nOps += 1
      gSession.pStream += 1
    else
      exit do
    end if
  loop

  dim v as EvalValue
  if MatchKeywordOperator(OpName(OP_NOT)) then
    if nOps >= maxDepth then
      SetMaxEvaluationDepthReachedError("")
      ValueSetSmInt(v, 0)
      return v
    end if
    v = ParseLogicalNot()
    if gSession.parseError then return v
    ValueSetBoolResult(not EvalValueIsTruthy(v), v)
  else
    v = ParsePower()
  end if
  if gSession.parseError then return v

  dim i as Integer
  for i = nOps - 1 to 0 step -1
    v = ApplyOneUnaryPrefixOp(ops(i), v)
    if gSession.parseError then return v
  next i
  return v
end function

private function ParsePostfixPercent() as EvalValue
  dim n as EvalValue = ParseUnary()
  if gSession.parseError then return n
  TryConsumePostfixPercent(n)
  return n
end function

private function ParseMultiplicative() as EvalValue
  return ParseLeftAssocBinary(PLAB_KIND_MULTIPLICATIVE, 0)
end function

private function IsAdditiveTermBoundary() as Boolean
  return (gSession.pStream[0] = CHAR_NUL) orelse (gSession.pStream[0] = CHAR_RPAREN) orelse (gSession.pStream[0] = CHAR_PLUS) orelse (gSession.pStream[0] = CHAR_MINUS) orelse (gSession.pStream[0] = CHAR_COMMA) orelse (gSession.pStream[0] = CHAR_SEMICOLON) _
         orelse (gSession.pStream[0] = CHAR_LESS_THAN) orelse (gSession.pStream[0] = CHAR_GREATER_THAN) orelse (gSession.pStream[0] = CHAR_AMPERSAND) orelse (gSession.pStream[0] = CHAR_CARET) orelse (gSession.pStream[0] = CHAR_PIPE) _
         orelse (gSession.pStream[0] = CHAR_RBRACKET) orelse (gSession.pStream[0] = CHAR_RBRACE)
end function

private function TryConsumeAdditiveOperator(byref op as UByte) as Boolean
  if (gSession.pStream[0] = CHAR_PLUS) orelse (gSession.pStream[0] = CHAR_MINUS) then
    op = gSession.pStream[0]
    gSession.pStream += 1
    return TRUE
  end if
  return FALSE
end function

private sub ApplyPercentageRhsByContext(byref lhs as EvalValue, byref rhs as EvalValue)
  if gSession.wasPercentage = FALSE then exit sub
  SkipSpaces()
  if IsAdditiveTermBoundary() then
    dim pctV as EvalValue
    if ApplyBinaryParserOp(lhs, rhs, CHAR_ASTERISK, pctV) then
      rhs = pctV
    end if
  end if
end sub

private function ParseAdditive() as EvalValue
  return ParseLeftAssocBinary(PLAB_KIND_ADDITIVE, 0)
end function

private const PARSE_SMINT_LEVEL_ADDITIVE as Integer = 1
private const PARSE_SMINT_LEVEL_SHIFT as Integer = 2
private const PARSE_SMINT_LEVEL_BITAND as Integer = 3
private const PARSE_SMINT_LEVEL_BITXOR as Integer = 4

private function ParseSmIntOperandLevel(byval levelId as Integer) as EvalValue
  select case levelId
    case PARSE_SMINT_LEVEL_ADDITIVE: return ParseAdditive()
    case PARSE_SMINT_LEVEL_SHIFT: return ParseShift()
    case PARSE_SMINT_LEVEL_BITAND: return ParseBitwiseAnd()
    case PARSE_SMINT_LEVEL_BITXOR: return ParseBitwiseXor()
  end select
  dim outV as EvalValue
  ValueSetSmInt(outV, 0)
  SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
  return outV
end function

private function TryConsumeSmIntBinaryOp(byval levelId as Integer, byref outOp as OperatorBitNameId) as Boolean
  select case levelId
    case PARSE_SMINT_LEVEL_ADDITIVE
      if (gSession.pStream[0] = CHAR_LESS_THAN andalso gSession.pStream[1] = CHAR_LESS_THAN) orelse (gSession.pStream[0] = CHAR_GREATER_THAN andalso gSession.pStream[1] = CHAR_GREATER_THAN) then
        if gSession.pStream[0] = CHAR_LESS_THAN then outOp = OP_BIT_SHL else outOp = OP_BIT_SHR
        gSession.pStream += 2
        return TRUE
      end if
    case PARSE_SMINT_LEVEL_SHIFT
      if gSession.pStream[0] = CHAR_AMPERSAND andalso gSession.pStream[1] <> CHAR_AMPERSAND then
        outOp = OP_BIT_AND
        gSession.pStream += 1
        return TRUE
      end if
    case PARSE_SMINT_LEVEL_BITAND
      if gSession.pStream[0] = CHAR_CARET then
        outOp = OP_BIT_XOR
        gSession.pStream += 1
        return TRUE
      end if
    case PARSE_SMINT_LEVEL_BITXOR
      if gSession.pStream[0] = CHAR_PIPE andalso gSession.pStream[1] <> CHAR_PIPE then
        outOp = OP_BIT_OR
        gSession.pStream += 1
        return TRUE
      end if
  end select
  return FALSE
end function

private function ParseShift() as EvalValue
  return ParseLeftAssocBinary(PLAB_KIND_SMINT, PARSE_SMINT_LEVEL_ADDITIVE)
end function

private function ParseBitwiseAnd() as EvalValue
  return ParseLeftAssocBinary(PLAB_KIND_SMINT, PARSE_SMINT_LEVEL_SHIFT)
end function

private function ParseBitwiseXor() as EvalValue
  return ParseLeftAssocBinary(PLAB_KIND_SMINT, PARSE_SMINT_LEVEL_BITAND)
end function

private function ParseBitwiseOr() as EvalValue
  return ParseLeftAssocBinary(PLAB_KIND_SMINT, PARSE_SMINT_LEVEL_BITXOR)
end function

private function TryConsumeComparisonOperator(byref outOp as OperatorCmpNameId) as Boolean
  if gSession.pStream[0] = CHAR_EQUALS then
    if gSession.pStream[1] = CHAR_EQUALS then
      outOp = OP_CMP_EQ
      gSession.pStream += 2
    else
      outOp = OP_CMP_EQ
      gSession.pStream += 1
    end if
    return TRUE
  end if
  if gSession.pStream[0] = CHAR_LESS_THAN then
    if gSession.pStream[1] = CHAR_GREATER_THAN then
      outOp = OP_CMP_NE
      gSession.pStream += 2
    elseif gSession.pStream[1] = CHAR_EQUALS then
      outOp = OP_CMP_LE
      gSession.pStream += 2
    elseif gSession.pStream[1] = CHAR_LESS_THAN then
      return FALSE
    else
      outOp = OP_CMP_LT
      gSession.pStream += 1
    end if
    return TRUE
  end if
  if gSession.pStream[0] = CHAR_GREATER_THAN then
    if gSession.pStream[1] = CHAR_EQUALS then
      outOp = OP_CMP_GE
      gSession.pStream += 2
    elseif gSession.pStream[1] = CHAR_GREATER_THAN then
      return FALSE
    else
      outOp = OP_CMP_GT
      gSession.pStream += 1
    end if
    return TRUE
  end if
  if gSession.pStream[0] = CHAR_EXCLAMATION andalso gSession.pStream[1] = CHAR_EQUALS then
    outOp = OP_CMP_NE
    gSession.pStream += 2
    return TRUE
  end if
  return FALSE
end function

private function ParseLeftAssocBinary(byval kind as Integer, byval intLevelId as Integer) as EvalValue
  dim n as EvalValue
  dim termWasPercentage as Boolean = FALSE

  select case kind
    case PLAB_KIND_SMINT
      n = ParseSmIntOperandLevel(intLevelId)
    case PLAB_KIND_ADDITIVE
      n = ParseMultiplicative()
    case PLAB_KIND_COMPARISON
      n = ParseBitwiseOr()
    case PLAB_KIND_MULTIPLICATIVE
      n = ParsePostfixPercent()
      termWasPercentage = gSession.wasPercentage
    case else
      ValueSetSmInt(n, 0)
      SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
      return n
  end select

  SkipSpaces()
  while TRUE
    if gSession.parseError then exit while

    select case kind
      case PLAB_KIND_SMINT
        dim intOp as OperatorBitNameId = OP_BIT_NONE
        if TryConsumeSmIntBinaryOp(intLevelId, intOp) = FALSE then exit while
        dim n2Int as EvalValue = ParseSmIntOperandLevel(intLevelId)
        ApplySmIntParserOpInPlace(n, n2Int, intOp)
      case PLAB_KIND_ADDITIVE
        dim addOp as UByte = 0
        if TryConsumeAdditiveOperator(addOp) = FALSE then exit while
        dim n2Add as EvalValue = ParseMultiplicative()
        ApplyPercentageRhsByContext(n, n2Add)
        ApplyBinaryParserOpInPlace(n, n2Add, addOp)
      case PLAB_KIND_COMPARISON
        dim cmpOp as OperatorCmpNameId = OP_CMP_NONE
        if TryConsumeComparisonOperator(cmpOp) = FALSE then exit while
        dim n2Cmp as EvalValue = ParseBitwiseOr()
        ApplyComparisonParserOpInPlace(n, n2Cmp, cmpOp)
      case PLAB_KIND_MULTIPLICATIVE
        dim mulOp as UByte = 0
        dim useInt as Boolean = FALSE
        dim mulIntOp as OperatorBitNameId = OP_BIT_NONE
        if TryConsumeMultiplicativeOp(mulOp, useInt, mulIntOp) = FALSE then exit while
        dim n2Mul as EvalValue = ParsePostfixPercent()
        ApplyMultiplicativeOpInPlace(n, n2Mul, useInt, mulIntOp, mulOp)
        termWasPercentage = FALSE
      case else
        exit while
    end select
    SkipSpaces()
  wend

  if kind = PLAB_KIND_MULTIPLICATIVE then
    gSession.wasPercentage = termWasPercentage
  end if
  return n
end function

private function ParseComparison() as EvalValue
  return ParseLeftAssocBinary(PLAB_KIND_COMPARISON, 0)
end function

private function ParseLogicalNot() as EvalValue
  '' Iterative ``not`` chains with soft-cap (same limit as nest depth).
  dim notCount as Integer = 0
  dim maxDepth as Integer = BoundEvalDepthMaxEffective()
  do
    SkipSpaces()
    if MatchKeywordOperator(OpName(OP_NOT)) = FALSE then exit do
    notCount += 1
    if notCount > maxDepth then
      SetMaxEvaluationDepthReachedError("")
      dim errV as EvalValue
      ValueSetSmInt(errV, 0)
      return errV
    end if
  loop
  dim rhs as EvalValue = ParseComparison()
  if gSession.parseError then return rhs
  dim i as Integer
  for i = 1 to notCount
    ValueSetBoolResult(not EvalValueIsTruthy(rhs), rhs)
  next i
  return rhs
end function

private function TryConsumeLogicalBinaryOperator(byval keywordId as OperatorNameId, byval symbol as UByte) as Boolean
  if gSession.pStream[0] = symbol andalso gSession.pStream[1] = symbol then
    gSession.pStream += 2
    return TRUE
  end if
  if MatchKeywordOperator(OpName(keywordId)) then
    return TRUE
  end if
  return FALSE
end function

private function ParseLeftAssocLogical(byval keywordId as OperatorNameId, byval symbol as UByte, byval useOr as Boolean) as EvalValue
  dim n as EvalValue
  if useOr then
    n = ParseLogicalAnd()
  else
    n = ParseLogicalNot()
  end if
  SkipSpaces()
  while TRUE
    if gSession.parseError then exit while
    if TryConsumeLogicalBinaryOperator(keywordId, symbol) = FALSE then exit while

    dim n2 as EvalValue
    if useOr then
      n2 = ParseLogicalAnd()
    else
      n2 = ParseLogicalNot()
    end if
    if useOr then
      ValueSetBoolResult(EvalValueIsTruthy(n) orelse EvalValueIsTruthy(n2), n)
    else
      ValueSetBoolResult(EvalValueIsTruthy(n) andalso EvalValueIsTruthy(n2), n)
    end if
    SkipSpaces()
  wend
  return n
end function

private function ParseLogicalAnd() as EvalValue
  return ParseLeftAssocLogical(OP_AND, CHAR_AMPERSAND, FALSE)
end function

private function ParseLogicalOr() as EvalValue
  return ParseLeftAssocLogical(OP_OR, CHAR_PIPE, TRUE)
end function

'' RD tower for one trampoline frame (and NestEval leaf when no heap push).
private function NestParseFrameBody() as EvalValue
  gSession.wasPercentage = FALSE
  return ParseLogicalOr()
end function

private function TryValidateUserFunctionBodyExpression(byref body as String, fnParams() as String, byref errText as String) as Boolean
  dim bodyCol as Integer
  return SyntaxCheckBodyWithParams(body, fnParams(), errText, bodyCol, FALSE)
end function

private sub ResetTopLevelEvaluationState(byref exprInput as String)
  gSession.lastErrorText = ""
  gSession.unknownVarsText = ""
  gSession.unknownFuncsText = ""
  gSession.udfCallStackSp = 0
  gSession.boundEvalDepth = smBoundEvalDepthSeed
  smBoundEvalDepthSeed = 0
  gSession.nativeExprDepth = 0
  NestClearStack()
  gSession.nestDriveKind = NEST_DRIVE_IDLE
  gSession.nestYield = FALSE
  gSession.nestAllowYield = FALSE
  gSession.nestPendingCallOffsetValid = FALSE
  gSession.nestEvalSlotCount = 0
  gSession.syntaxCheckDeferNestedLambdas = FALSE
  SyntaxCheckClearDeferredLambdas()
  gSession.unaryLambdaEvalBodyErrorCol = 0
  gSession.unaryFuncParseErrorCol = 0
  gSession.unaryFuncBodyParseErrorCol = 0
  gSession.errorBaseCol = 1
  gSession.rootInputExpr = exprInput
  gSession.rootErrorLocationEnabled = FALSE
  gSession.parseError = FALSE
  gSession.pStream = 0
  gSession.exprStart = 0
  gSession.lastRawResultValid = FALSE
  RawResultClear(gSession.lastRawResult)
end sub

private sub RawCartesianFromScalarValue(byref sv as ScalarValue, byval imagPart as Boolean, byref outC as RawCartesianScalar)
  ScalarRepairExactMetadata(sv)
  outC.kind = RSK_SMFLOATING
  outC.floatValue = 0.0
  if imagPart = FALSE then
    if ScalarIsTime(sv) then
      outC.kind = RSK_TIME
      outC.intValue = TimeTotalMsFromScalarValue(sv)
      exit sub
    end if
    if ScalarHasRenderRational(sv) then
      if ScalarExactSmUIntMetadataValid(sv) orelse sv.exactUInt <> 0 then
        RawCartesianAssignReducedRational(sv.exactInt, sv.exactUInt, outC)
        exit sub
      end if
    end if
    if (sv.flags and SVF_RENDER_INT_POWER) <> 0 then
      if sv.imagExactUInt > SmCUInt(1) then
        outC.kind = RSK_INT_POWER
        outC.ratNum = sv.imagExactInt
        outC.ratDen = sv.imagExactUInt
        exit sub
      end if
    end if
    if ScalarExactSmIntValid(sv) then
      outC.kind = RSK_SMINT
      outC.intValue = sv.exactInt
      exit sub
    end if
    if ScalarExactSmUIntValid(sv) then
      outC.kind = RSK_SMUINT
      outC.uintValue = sv.exactUInt
      exit sub
    end if
    if sv.scalarStorageKind = SSK_SMINT then
      outC.kind = RSK_SMINT
      outC.intValue = sv.exactInt
      exit sub
    end if
    if sv.scalarStorageKind = SSK_SMUINT then
      outC.kind = RSK_SMUINT
      outC.uintValue = sv.exactUInt
      exit sub
    end if
    outC.kind = RSK_SMFLOATING
    outC.floatValue = sv.scalar
    exit sub
  end if
  if ScalarHasImagRenderRational(sv) then
    if ScalarImagExactSmUIntMetadataValid(sv) orelse sv.imagExactUInt <> 0 then
      RawCartesianAssignReducedRational(sv.imagExactInt, sv.imagExactUInt, outC)
      exit sub
    end if
  end if
  if ScalarImagExactSmIntValid(sv) then
    outC.kind = RSK_SMINT
    outC.intValue = sv.imagExactInt
    exit sub
  end if
  if ScalarImagExactSmUIntValid(sv) then
    if sv.imagExactUInt <= SM_INT_MAX_U then
      outC.kind = RSK_SMINT
      outC.intValue = SmCInt(sv.imagExactUInt)
    else
      outC.kind = RSK_SMUINT
      outC.uintValue = sv.imagExactUInt
    end if
    exit sub
  end if
  if sv.imagExactInt <> 0 orelse sv.imagExactUInt <> 0 then
    if sv.imagExactInt <> 0 then
      outC.kind = RSK_SMINT
      outC.intValue = sv.imagExactInt
    elseif sv.imagExactUInt <= SM_INT_MAX_U then
      outC.kind = RSK_SMINT
      outC.intValue = SmCInt(sv.imagExactUInt)
    else
      outC.kind = RSK_SMUINT
      outC.uintValue = sv.imagExactUInt
    end if
    exit sub
  end if
  outC.kind = RSK_SMFLOATING
  outC.floatValue = sv.imag
end sub

private sub ScalarValueLoadFromRawCartesian(byref c as RawCartesianScalar, byref sv as ScalarValue, byval imagPart as Boolean)
  select case c.kind
  case RSK_TIME
    if imagPart then exit sub
    sv.scalarStorageKind = SSK_TIME
    sv.exactInt = c.intValue
    sv.scalar = SmCFloat(c.intValue) / 1000.0
    sv.exactIntValid = FALSE
    sv.exactUIntValid = FALSE
  case RSK_SMINT
    if imagPart then
      sv.imag = SmCFloat(c.intValue)
      sv.imagExactInt = c.intValue
      ScalarSetImagExactSmIntValid(sv, TRUE)
    else
      sv.scalarStorageKind = SSK_SMINT
      sv.scalar = SmCFloat(c.intValue)
      sv.exactIntValid = TRUE
      sv.exactInt = c.intValue
      if c.intValue >= 0 then
        sv.exactUIntValid = TRUE
        sv.exactUInt = SmCUInt(c.intValue)
      else
        sv.exactUIntValid = FALSE
        sv.exactUInt = 0
      end if
    end if
  case RSK_SMUINT
    if imagPart then
      sv.imag = SmCFloat(c.uintValue)
      if c.uintValue <= SM_INT_MAX_U then
        sv.imagExactInt = SmCInt(c.uintValue)
        ScalarSetImagExactSmIntValid(sv, TRUE)
      else
        sv.imagExactUInt = c.uintValue
        ScalarSetImagExactSmUIntValid(sv, TRUE)
      end if
    else
      sv.scalarStorageKind = SSK_SMUINT
      sv.scalar = SmCFloat(c.uintValue)
      sv.exactUIntValid = TRUE
      sv.exactUInt = c.uintValue
      if c.uintValue <= SM_INT_MAX_U then
        sv.exactIntValid = TRUE
        sv.exactInt = SmCInt(c.uintValue)
      else
        sv.exactIntValid = FALSE
        sv.exactInt = 0
      end if
    end if
  case RSK_RATIONAL
    if imagPart then
      sv.flags or= SVF_IMAG_RENDER_RATIONAL
      sv.imagExactInt = c.ratNum
      sv.imagExactUInt = c.ratDen
      ScalarSetImagExactSmIntValid(sv, TRUE)
      ScalarSetImagExactSmUIntValid(sv, TRUE)
    else
      sv.flags or= SVF_RENDER_RATIONAL
      sv.exactIntValid = TRUE
      sv.exactInt = c.ratNum
      sv.exactUIntValid = TRUE
      sv.exactUInt = c.ratDen
      sv.scalar = SmCFloat(c.ratNum) / SmCFloat(c.ratDen)
    end if
  case else
    if imagPart then
      sv.imag = c.floatValue
    else
      sv.scalarStorageKind = SSK_SMFLOATINGPOINT
      sv.scalar = c.floatValue
      sv.exactIntValid = FALSE
      sv.exactUIntValid = FALSE
    end if
  end select
end sub

private sub ScalarValueFromRawScalar(byref s as RawScalar, byref sv as ScalarValue)
  sv.scalarStorageKind = SSK_SMFLOATINGPOINT
  sv.flags = 0
  sv.scalar = 0.0
  sv.exactIntValid = FALSE
  sv.exactInt = 0
  sv.exactUIntValid = FALSE
  sv.exactUInt = 0
  ScalarClearImag(sv)
  if s.kind = RSK_COMPLEX then
    ScalarValueLoadFromRawCartesian(s.real, sv, FALSE)
    ScalarValueLoadFromRawCartesian(s.imag, sv, TRUE)
    exit sub
  end if
  ScalarValueLoadFromRawCartesian(s.real, sv, FALSE)
end sub

function Parser_FormatRawCartesianRenderBase(byref c as RawCartesianScalar, byval renderBase as Integer, byval renderUnsigned as Boolean) as String
  if renderBase = 0 then return ""
  dim sv as ScalarValue
  ScalarValueLoadFromRawCartesian(c, sv, FALSE)
  dim outText as String
  if TryFormatScalarByRenderBase(sv, renderBase, renderUnsigned, outText) then return outText
  return ""
end function

function Parser_FormatRawScalarRenderBase(byref s as RawScalar) as String
  if s.renderBase = 0 then return ""
  dim sv as ScalarValue
  ScalarValueFromRawScalar(s, sv)
  dim outText as String
  if s.kind = RSK_COMPLEX then
    if TryFormatComplexScalarByRenderBase(sv, s.renderBase, s.renderUnsigned, outText) then return outText
  else
    if TryFormatScalarByRenderBase(sv, s.renderBase, s.renderUnsigned, outText) then return outText
  end if
  return ""
end function

private sub RawScalarFromScalarValue(byref sv as ScalarValue, byref outS as RawScalar, byval renderBase as UInteger, byval renderUnsigned as Boolean)
  outS.renderBase = renderBase
  outS.renderUnsigned = renderUnsigned
  if ScalarHasNonzeroImaginaryPart(sv) then
    outS.kind = RSK_COMPLEX
    RawCartesianFromScalarValue(sv, FALSE, outS.real)
    RawCartesianFromScalarValue(sv, TRUE, outS.imag)
    exit sub
  end if
  RawCartesianFromScalarValue(sv, FALSE, outS.real)
  outS.kind = outS.real.kind
  RawCartesianScalarClear(outS.imag)
end sub

private sub EvalValueToRawResult(byref v as EvalValue, byref outR as RawResult)
  RawResultClear(outR)
  if v.kind = VK_SCALAR then
    outR.kind = RRK_SCALAR
    RawScalarFromScalarValue(v.scalarValue, outR.scalar, v.renderBase, v.renderUnsigned)
    exit sub
  end if
  if v.kind <> VK_ARRAY then exit sub
  outR.kind = RRK_ARRAY
  dim n as Integer = ValueArrayLen(v)
  if n <= 0 then exit sub
  redim outR.arr(0 to n - 1)
  dim i as Integer
  for i = 0 to n - 1
    RawScalarFromScalarValue(v.arr(i), outR.arr(i), v.renderBase, v.renderUnsigned)
  next i
end sub

private sub CommitLastRawResult(byref v as EvalValue)
  EvalValueToRawResult(v, gSession.lastRawResult)
  gSession.lastRawResultValid = TRUE
end sub

private sub InvalidateLastRawResult()
  gSession.lastRawResultValid = FALSE
  RawResultClear(gSession.lastRawResult)
end sub

sub Parser_ClearVariables()
  ClearVariables()
  ClearUserFunctions()
  dim emptyExpr as String = ""
  ResetTopLevelEvaluationState(emptyExpr)
  if Parser_SupportComplexNumbers then
    dim iu as EvalValue
    ValueSetImagUnit(iu)
    SetVariable(FB_STR_I, iu)
  end if
end sub

function Parser_TryEvaluate(byref sExpr as String, byref result as SmFloat) as Boolean
  dim textResult as String, isArray as Boolean
  return Parser_TryEvaluateEx(sExpr, result, textResult, isArray)
end function

function Parser_TryEvaluateExRaw(byref sExpr as String, byref rawOut as RawResult) as Boolean
  dim result as SmFloat
  dim resultText as String
  dim isArray as Boolean
  RawResultClear(rawOut)
  if Parser_TryEvaluateEx(sExpr, result, resultText, isArray) = FALSE then
    return FALSE
  end if
  if Parser_GetLastRawResult(rawOut) = FALSE then
    RawResultClear(rawOut)
  end if
  return TRUE
end function

private function IsTopLevelStatementSeparatorChar(byval ch as UByte, byval depthParen as Integer, byval depthBracket as Integer, byval depthBrace as Integer) as Boolean
  return (ch = CHAR_SEMICOLON) andalso (depthParen = 0) andalso (depthBracket = 0) andalso (depthBrace = 0)
end function

private sub UpdateNestingDepths(byval ch as UByte, byref depthParen as Integer, byref depthBracket as Integer, byref depthBrace as Integer)
  if ch = CHAR_LPAREN then
    depthParen += 1
  elseif ch = CHAR_RPAREN then
    if depthParen > 0 then depthParen -= 1
  elseif ch = CHAR_LBRACKET then
    depthBracket += 1
  elseif ch = CHAR_RBRACKET then
    if depthBracket > 0 then depthBracket -= 1
  elseif ch = CHAR_LBRACE then
    depthBrace += 1
  elseif ch = CHAR_RBRACE then
    if depthBrace > 0 then depthBrace -= 1
  end if
end sub

private function IsStmtUdfDefinitionAt(byref stmt as String) as Boolean
  if Len(stmt) = 0 then return FALSE
  dim save as ZString ptr = gSession.pStream
  gSession.pStream = StrPtr(stmt)
  SkipSpaces()
  if IsIdentStartChar(asc(gSession.pStream[0])) = FALSE then
    gSession.pStream = save
    return FALSE
  end if
  ConsumeIdentTokenFromStream()
  SkipSpaces()
  if gSession.pStream[0] <> CHAR_LPAREN then
    gSession.pStream = save
    return FALSE
  end if
  gSession.pStream += 1
  dim depth as Integer = 1
  while gSession.pStream[0] <> CHAR_NUL andalso depth > 0
    if gSession.pStream[0] = CHAR_LPAREN then
      depth += 1
    elseif gSession.pStream[0] = CHAR_RPAREN then
      depth -= 1
    end if
    gSession.pStream += 1
  wend
  if depth <> 0 then
    gSession.pStream = save
    return FALSE
  end if
  SkipSpaces()
  dim isUdfDef as Boolean = (gSession.pStream[0] = CHAR_EQUALS andalso gSession.pStream[1] <> CHAR_EQUALS)
  gSession.pStream = save
  return isUdfDef
end function

private function TryEvaluateTopLevelStatements(byref exprInput as String, byref result as SmFloat, byref resultText as String, byref isArray as Boolean, byref handled as Boolean) as Boolean
  handled = FALSE
  if instr(exprInput, ";") <= 0 then return TRUE

  dim hasTopLevelSep as Boolean = FALSE
  dim scanParen as Integer = 0
  dim scanBracket as Integer = 0
  dim scanBrace as Integer = 0
  dim scanP as ZString ptr = StrPtr(exprInput)
  while scanP[0] <> CHAR_NUL
    dim sch as UByte = scanP[0]
    if IsTopLevelStatementSeparatorChar(sch, scanParen, scanBracket, scanBrace) then
      hasTopLevelSep = TRUE
      exit while
    end if
    UpdateNestingDepths(sch, scanParen, scanBracket, scanBrace)
    scanP += 1
  wend

  if hasTopLevelSep = FALSE then return TRUE

  dim stmtStart as Integer = 1
  dim depthParen as Integer = 0
  dim depthBracket as Integer = 0
  dim depthBrace as Integer = 0
  dim hasPrevStmtResult as Boolean = FALSE
  dim iStmt as Integer
  for iStmt = 1 to len(exprInput) + 1
    dim chByte as UByte
    if iStmt <= len(exprInput) then
      chByte = exprInput[iStmt - 1]
    else
      chByte = CHAR_SEMICOLON
    end if
    dim isStmtSep as Boolean = FALSE
    if iStmt > len(exprInput) then
      isStmtSep = TRUE
    elseif IsTopLevelStatementSeparatorChar(chByte, depthParen, depthBracket, depthBrace) then
      isStmtSep = TRUE
    end if

    if isStmtSep then
      dim rawStmtLen as Integer = iStmt - stmtStart
      dim rawStmt as String
      if rawStmtLen > 0 then
        rawStmt = mid(exprInput, stmtStart, rawStmtLen)
      else
        rawStmt = ""
      end if
      dim stmt as String = trim(rawStmt)
      if stmt = "" then
        ' Trailing ';' already flushed the last statement; artificial EOF has nothing left.
        if iStmt > len(exprInput) andalso stmtStart > len(exprInput) then
          exit for
        end if
        SetEmptyStatementError()
        return FALSE
      end if
      dim leadWs as Integer = 0
      while leadWs < len(rawStmt)
        dim wsCh as UByte = rawStmt[leadWs]
        if wsCh = CHAR_SPACE orelse wsCh = CHAR_TAB then
          leadWs += 1
        else
          exit while
        end if
      wend
      dim savedBaseCol as Integer = gSession.errorBaseCol
      gSession.errorBaseCol = stmtStart + leadWs
      dim isSemicolon as Boolean = iStmt <= len(exprInput) andalso chByte = CHAR_SEMICOLON
      if isSemicolon andalso TrimmedStmtIsBareBuiltinOrUdfName(stmt) then
        dim allowFormatterSugar as Boolean = FALSE
        if hasPrevStmtResult then
          dim fmtRewritten as String
          if TryRewriteTrailingFormatterStmt(stmt, fmtRewritten) then allowFormatterSugar = TRUE
        end if
        if allowFormatterSugar = FALSE then
          gSession.parseError = FALSE
          SetParseErrorAtColumn(FB_STR_UNEXPECTED_TOKEN, iStmt)
          return FALSE
        end if
      end if
      dim stmtToEval as String = stmt
      if hasPrevStmtResult then
        dim rewrittenStmt as String
        if TryRewriteTrailingFormatterStmt(stmt, rewrittenStmt) then stmtToEval = rewrittenStmt
      end if
      dim stmtParse as String = stmtToEval
      dim stmtSuppress as Boolean = FALSE
      if isSemicolon andalso iStmt <= len(exprInput) then
        if IsStmtUdfDefinitionAt(stmtToEval) = FALSE then
          stmtParse &= ";"
        end if
        if TrimmedStmtIsBareBuiltinOrUdfName(stmt) = FALSE then
          stmtSuppress = TRUE
        end if
      end if
      if TryEvaluateStatementCore(stmtParse, result, resultText, isArray, stmtSuppress) = FALSE then
        gSession.errorBaseCol = savedBaseCol
        return FALSE
      end if
      hasPrevStmtResult = TRUE
      gSession.errorBaseCol = savedBaseCol
      stmtStart = iStmt + 1
    else
      UpdateNestingDepths(chByte, depthParen, depthBracket, depthBrace)
    end if
  next iStmt

  handled = TRUE
  return TRUE
end function

private function FinishParserEvaluateEx(byval ok as Boolean) as Boolean
  gSession.evalDepth -= 1
  return ok
end function

'' Brackets of a top-level ``name[index] =`` statement. A single index returns TRUE and
'' leaves that index expression in ``indexValue``. A slice that passes the same bound
'' checks as a read becomes ``cannot assign to an array slice``.
private function TryParseAssignBracket(byref baseValue as EvalValue, byref indexValue as EvalValue) as Boolean
  SkipSpaces()
  if gSession.pStream[0] <> CHAR_LBRACKET then
    SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
    return FALSE
  end if
  gSession.pStream += 1
  gSession.arrayIndexBracketDepth += 1
  dim isSlice as Boolean = FALSE
  dim hasStart as Boolean = FALSE
  dim hasStop as Boolean = FALSE
  dim hasStep as Boolean = FALSE
  dim startValue as EvalValue
  dim stopValue as EvalValue
  dim stepValue as EvalValue
  if TryParseOpenedBracket(isSlice, indexValue, hasStart, startValue, hasStop, stopValue, hasStep, stepValue) = FALSE then
    return FALSE
  end if
  if isSlice = FALSE then return TRUE
  '' Same bound checks as a read, without copying the slice that will be rejected.
  dim ignored as EvalValue
  if TryApplyArraySlice(baseValue, hasStart, startValue, hasStop, stopValue, hasStep, stepValue, ignored, FALSE) = FALSE then
    return FALSE
  end if
  ApplyUnknownNameErrors()
  if gSession.parseError then return FALSE
  SetParseErrorById(PARSE_ERR_CANNOT_ASSIGN_TO_AN_ARRAY_SLICE)
  return FALSE
end function

private function ElementAssignRejectsTimeMix(byref baseV as EvalValue, byref rhs as EvalValue) as Boolean
  if rhs.kind = VK_ARRAY andalso ValueArrayLen(rhs) <= 0 then return FALSE
  dim baseAllTime as Boolean = TRUE
  dim baseAllNonTime as Boolean = TRUE
  if ValueArrayLen(baseV) <= 0 then
    baseAllTime = FALSE
    baseAllNonTime = FALSE
  else
    dim i as Integer
    for i = lbound(baseV.arr) to ubound(baseV.arr)
      if ScalarIsTime(baseV.arr(i)) then
        baseAllNonTime = FALSE
      else
        baseAllTime = FALSE
      end if
    next i
  end if
  if rhs.kind = VK_SCALAR then
    dim rhsTime as Boolean = ScalarIsTime(rhs.scalarValue)
    if (baseAllTime andalso rhsTime = FALSE) orelse (baseAllNonTime andalso rhsTime) then
      SetParseError(FB_STR_TIME_ARRAY_MIXED)
      return TRUE
    end if
    return FALSE
  end if
  if rhs.kind = VK_ARRAY then
    dim j as Integer
    for j = lbound(rhs.arr) to ubound(rhs.arr)
      dim elemTime as Boolean = ScalarIsTime(rhs.arr(j))
      if (baseAllTime andalso elemTime = FALSE) orelse (baseAllNonTime andalso elemTime) then
        SetParseError(FB_STR_TIME_ARRAY_MIXED)
        return TRUE
      end if
    next j
    return FALSE
  end if
  SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
  return TRUE
end function

private sub BuildElementAssignedArray(byref baseV as EvalValue, byval resolved as SmInt, byref rhs as EvalValue, byref outV as EvalValue)
  dim oldLen as Integer = ValueArrayLen(baseV)
  dim lb as Integer = lbound(baseV.arr)
  dim rhsCount as Integer
  if rhs.kind = VK_ARRAY then
    rhsCount = ValueArrayLen(rhs)
  else
    rhsCount = 1
  end if
  dim newLen as Integer = oldLen - 1 + rhsCount
  if newLen <= 0 then
    ValueInitArrayLike(outV, 0, -1)
    exit sub
  end if
  dim vals() as ScalarValue
  redim vals(0 to newLen - 1)
  dim dst as Integer = 0
  dim i as Integer
  for i = 0 to CInt(resolved) - 1
    vals(dst) = baseV.arr(lb + i)
    dst += 1
  next i
  if rhs.kind = VK_SCALAR then
    vals(dst) = ScalarValueFromEvalScalar(rhs)
    dst += 1
  elseif rhsCount > 0 then
    dim rlb as Integer = lbound(rhs.arr)
    for i = 0 to rhsCount - 1
      vals(dst) = rhs.arr(rlb + i)
      dst += 1
    next i
  end if
  for i = CInt(resolved) + 1 to oldLen - 1
    vals(dst) = baseV.arr(lb + i)
    dst += 1
  next i
  ValueSetArrayFromScalarValues(outV, vals())
end sub

private function TryEvaluateElementAssignStatement(byref result as SmFloat, byref resultText as String, byref isArray as Boolean) as Boolean
  dim varName as String = ConsumeIdentTokenFromStream()
  dim assignNameErr as String
  if TryValidateAssignmentTargetName(varName, assignNameErr) = FALSE then
    SetValidationError(assignNameErr)
    return FALSE
  end if
  dim baseV as EvalValue
  if GetVariable(varName, baseV) = FALSE then
    AppendUniqueName(gSession.unknownVarsText, varName)
    ApplyUnknownNameErrors()
    return FALSE
  end if
  if baseV.kind <> VK_ARRAY then
    SetParseErrorById(PARSE_ERR_INDEXING_REQUIRES_ARRAY)
    return FALSE
  end if
  dim indexValue as EvalValue
  if TryParseAssignBracket(baseV, indexValue) = FALSE then return FALSE
  ApplyUnknownNameErrors()
  if gSession.parseError then return FALSE
  dim idxInt as SmInt
  if TryGetArrayIndexIntFromEvalValue(indexValue, idxInt) = FALSE then return FALSE
  dim arrLen as Integer = ValueArrayLen(baseV)
  dim resolved as SmInt
  if TryResolveArrayIndex(SmCInt(arrLen), idxInt, resolved) = FALSE then return FALSE
  SkipSpaces()
  if gSession.pStream[0] <> CHAR_EQUALS orelse gSession.pStream[1] = CHAR_EQUALS then
    SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
    return FALSE
  end if
  gSession.pStream += 1
  dim rhs as EvalValue
  if NestRunFromStreamToEnd(rhs) orelse gSession.parseError then return FALSE
  ApplyUnknownNameErrors()
  if gSession.parseError then return FALSE
  if ElementAssignRejectsTimeMix(baseV, rhs) then return FALSE
  dim newV as EvalValue
  dim vIdx as Integer = FindVariableIndex(varName)
  dim writeSlot as Boolean = (vIdx >= 0)
#ifdef __FB_FUNC_VARS_OVERRIDE_GLOBALS__
  '' A formal-parameter override is not the stored array. Keep the copy-and-assign path.
  if gSession.functionVariableCount > 0 then writeSlot = FALSE
#endif
  if writeSlot andalso rhs.kind = VK_SCALAR andalso variables(vIdx).value.kind = VK_ARRAY andalso ValueArrayLen(variables(vIdx).value) = arrLen then
    dim slotLb as Integer = lbound(variables(vIdx).value.arr)
    variables(vIdx).value.arr(slotLb + CInt(resolved)) = ScalarValueFromEvalScalar(rhs)
    newV = variables(vIdx).value
  else
    BuildElementAssignedArray(baseV, resolved, rhs, newV)
    SetVariable(varName, newV)
  end if
  SetAnsValue(newV)
  resultText = ValueToString(newV)
  isArray = TRUE
  result = 0
  CommitLastRawResult(newV)
  return TRUE
end function

'' Validate, store, and publish ``defined f(...)``. Empty-body rejection stays in the validation.
private function TryCommitDefinedUserFunction(byref fnName as String, fnParams() as String, byref body as String, byref result as SmFloat, byref resultText as String, byref isArray as Boolean) as Boolean
  dim errText as String = ""
  if TryValidateUserFunctionDefinition(fnName, fnParams(), body, errText) = FALSE then
    SetValidationError(errText)
    return FALSE
  end if
  SetUserFunction(fnName, fnParams(), body)
  resultText = FB_STR_DEFINED & FormatFunctionSignatureText(fnName, fnParams())
  isArray = FALSE
  result = 0
  InvalidateLastRawResult()
  return TRUE
end function

private function TryEvaluateStatementCore(byref exprInput as String, byref result as SmFloat, byref resultText as String, byref isArray as Boolean, byval suppressTailHint as Boolean) as Boolean
  dim savedSuppressTailHint as Boolean = gSession.suppressBareFunctionTailHint
  gSession.suppressBareFunctionTailHint = suppressTailHint
  dim i as Integer, hasNonSpace as Boolean = FALSE
  dim en as Integer = Len(exprInput)
  if en > 0 then
    dim ep as UByte ptr = cast(UByte ptr, StrPtr(exprInput))
    for i = 0 to en - 1
      dim c as Integer = ep[i]
      if not (c = CHAR_SPACE orelse c = CHAR_TAB orelse c = CHAR_LF orelse c = CHAR_CR) then
        hasNonSpace = TRUE
        exit for
      end if
    next i
  end if
  if hasNonSpace = FALSE then
    gSession.suppressBareFunctionTailHint = savedSuppressTailHint
    return FALSE
  end if

  gSession.pStream = StrPtr(exprInput)
  SkipSpaces()
  gSession.exprStart = gSession.pStream
  gSession.parseError = FALSE
  isArray = FALSE
  resultText = ""
  result = 0

  if IsIdentStartChar(asc(gSession.pStream[0])) then
    dim stmtStart as ZString ptr = gSession.pStream
    if PeekIdentFollowedByAssignEquals(stmtStart) then
      dim varName as String = ConsumeIdentTokenFromStream()
      SkipSpaces()
      if gSession.pStream[0] = CHAR_EQUALS andalso gSession.pStream[1] <> CHAR_EQUALS then
        '' Validate the target before the RHS (same order as C++), so ``pi=`` reports the
        '' reserved name even when the RHS is empty.
        dim assignNameErr as String
        if TryValidateAssignmentTargetName(varName, assignNameErr) = FALSE then
          SetValidationError(assignNameErr)
          gSession.suppressBareFunctionTailHint = savedSuppressTailHint
          return FALSE
        end if
        gSession.pStream += 1
        dim afterEq as ZString ptr = gSession.pStream
        if Parser_SupportLambdaFunctions then
          dim lamP() as string
          dim lamB as string = ""
          if PeekRhsMayBeLambdaSyntaxAt(afterEq) andalso TryParseLambdaAssignmentRhs(lamP(), lamB) then
            if TryCommitDefinedUserFunction(varName, lamP(), lamB, result, resultText, isArray) = FALSE then
              gSession.suppressBareFunctionTailHint = savedSuppressTailHint
              return FALSE
            end if
            gSession.suppressBareFunctionTailHint = savedSuppressTailHint
            return TRUE
          end if
        elseif PeekRhsMayBeLambdaSyntaxAt(afterEq) then
          SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
          gSession.suppressBareFunctionTailHint = savedSuppressTailHint
          return FALSE
        end if
        gSession.pStream = afterEq
        dim exprV as EvalValue
        if NestRunFromStreamToEnd(exprV) orelse gSession.parseError then
          gSession.suppressBareFunctionTailHint = savedSuppressTailHint
          return FALSE
        end if
        ApplyUnknownNameErrors()
        if gSession.parseError = FALSE then
          RemoveUserFunctionByName(varName)
          SetVariable(varName, exprV)
          SetAnsValue(exprV)
          resultText = ValueToString(exprV)
          isArray = (exprV.kind = VK_ARRAY)
          if exprV.kind = VK_SCALAR then result = exprV.scalar
          CommitLastRawResult(exprV)
          gSession.suppressBareFunctionTailHint = savedSuppressTailHint
          return TRUE
        end if
        gSession.suppressBareFunctionTailHint = savedSuppressTailHint
        return FALSE
      end if
      gSession.pStream = stmtStart
    end if
    if PeekIdentFollowedByIndexThenAssignEquals(stmtStart) then
      gSession.pStream = stmtStart
      if TryEvaluateElementAssignStatement(result, resultText, isArray) = FALSE then
        gSession.suppressBareFunctionTailHint = savedSuppressTailHint
        return FALSE
      end if
      gSession.suppressBareFunctionTailHint = savedSuppressTailHint
      return TRUE
    end if
    if PeekIdentFollowedByChar(stmtStart, CHAR_LPAREN) then
      dim varName as String = ConsumeIdentTokenFromStream()
      SkipSpaces()
      if gSession.pStream[0] = CHAR_LPAREN then
        dim savedPos as ZString ptr = gSession.pStream
        dim fnParams() as String
        if TryConsumeParenthesizedIdentList(fnParams(), TRUE) then
          SkipSpaces()
          if gSession.pStream[0] = CHAR_EQUALS andalso gSession.pStream[1] <> CHAR_EQUALS then
            gSession.pStream += 1
            SkipSpaces()
            dim body as String = *gSession.pStream
            if TryCommitDefinedUserFunction(varName, fnParams(), body, result, resultText, isArray) = FALSE then
              gSession.suppressBareFunctionTailHint = savedSuppressTailHint
              return FALSE
            end if
            gSession.suppressBareFunctionTailHint = savedSuppressTailHint
            return TRUE
          end if
        end if
        gSession.pStream = savedPos
      end if
    end if
  end if

  gSession.pStream = StrPtr(exprInput)
  SkipSpaces()
  gSession.exprStart = gSession.pStream
  gSession.parseError = FALSE
  dim outV as EvalValue
  dim bodyOff as Integer = CInt(gSession.pStream - StrPtr(exprInput))
  dim bodyText as String = Mid(exprInput, bodyOff + 1)
  dim nestErr as Boolean = NestRun(bodyText, outV)
  if nestErr orelse gSession.parseError then
    gSession.suppressBareFunctionTailHint = savedSuppressTailHint
    return FALSE
  end if
  '' NestRun evaluates the full remaining body; no trailing-stream walk needed.
  ApplyUnknownNameErrors()
  if gSession.parseError = TRUE then
    gSession.suppressBareFunctionTailHint = savedSuppressTailHint
    return FALSE
  end if
  resultText = ValueToString(outV)
  isArray = (outV.kind = VK_ARRAY)
  if outV.kind = VK_SCALAR then result = outV.scalar
  SetAnsValue(outV)
  CommitLastRawResult(outV)
  gSession.suppressBareFunctionTailHint = savedSuppressTailHint
  return TRUE
end function

function Parser_TryEvaluateEx(byref sExpr as String, byref result as SmFloat, byref resultText as String, byref isArray as Boolean) as Boolean
  dim exprAfterLineComment as String = StripLineComment(sExpr)
  dim exprInput as String = exprAfterLineComment
  const PARSER_MAX_EXPR_LEN as Integer = 32760
  gSession.evalDepth += 1
  if gSession.evalDepth = 1 then
    ResetTopLevelEvaluationState(exprAfterLineComment)
  end if
  dim stripSuppressTailHint as Boolean = FALSE
  NormalizeTrailingStatementSemicolons(exprInput, stripSuppressTailHint)
  ' Live parse buffer may differ from the pre-normalize snapshot (copy + trailing ';' strip).
  ' Refresh root text and enable root at-col (FB assignment copies, so pointer-in-root may fail).
  if gSession.evalDepth = 1 then
    gSession.rootInputExpr = exprInput
    gSession.rootErrorLocationEnabled = TRUE
  end if
  if Len(exprInput) = 0 then
    if Len(exprAfterLineComment) > 0 then
      SetEmptyStatementError()
    end if
    return FinishParserEvaluateEx(FALSE)
  end if
  if Len(exprInput) > PARSER_MAX_EXPR_LEN then
    SetExpressionTooLongError()
    return FinishParserEvaluateEx(FALSE)
  end if

  dim handledTopLevel as Boolean = FALSE
  if TryEvaluateTopLevelStatements(exprInput, result, resultText, isArray, handledTopLevel) = FALSE then
    return FinishParserEvaluateEx(FALSE)
  end if
  if handledTopLevel then
    return FinishParserEvaluateEx(TRUE)
  end if

  if TryEvaluateStatementCore(exprInput, result, resultText, isArray, stripSuppressTailHint) = FALSE then
    return FinishParserEvaluateEx(FALSE)
  end if
  return FinishParserEvaluateEx(TRUE)
end function

function Parser_GetLastRawResult(byref rawOut as RawResult) as Boolean
  if gSession.lastRawResultValid = FALSE then
    RawResultClear(rawOut)
    return FALSE
  end if
  rawOut = gSession.lastRawResult
  return TRUE
end function

function Parser_FormatTimeMs(byval totalMs as SmInt) as String
  return FormatTimeCanonicalFromMs(totalMs)
end function

function Parser_GetLastError() as String
  if gSession.lastErrorText <> "" then return gSession.lastErrorText
  return ""
end function

function Parser_IsFunctionHintError(byref sErr as String) as Boolean
  if Left(sErr, Len(FB_STR_HINT_PREFIX)) = FB_STR_HINT_PREFIX then return TRUE
  if Left(sErr, Len(FB_STR_USER_DEFINED_FUNCTION_COLON)) = FB_STR_USER_DEFINED_FUNCTION_COLON then return TRUE
  return FALSE
end function

sub Parser_SetShowErrorLine(byval showLine as Boolean)
  Parser_ShowErrorLine = showLine
end sub

function Parser_GetShowErrorLine() as Boolean
  return Parser_ShowErrorLine
end function

sub Parser_SetSupportComplexNumbers(byval enabled as Boolean)
  dim prev as Boolean = Parser_SupportComplexNumbers
  Parser_SupportComplexNumbers = enabled
  if enabled andalso prev = FALSE then
    dim iu as EvalValue
    ValueSetImagUnit(iu)
    SetVariable(FB_STR_I, iu)
  elseif (enabled = FALSE) andalso prev then
    dim vIdx as Integer = FindVariableIndex(FB_STR_I)
    if vIdx >= 0 then RemoveVariableAtIndex(vIdx)
  end if
end sub

function Parser_GetSupportComplexNumbers() as Boolean
  return Parser_SupportComplexNumbers
end function

sub Parser_SetSupportTimeValues(byval enabled as Boolean)
  Parser_SupportTimeValues = enabled
end sub

function Parser_GetSupportTimeValues() as Boolean
  return Parser_SupportTimeValues
end function

sub Parser_SetSupportLambdaFunctions(byval enabled as Boolean)
  Parser_SupportLambdaFunctions = enabled
end sub

function Parser_GetSupportLambdaFunctions() as Boolean
  return Parser_SupportLambdaFunctions
end function