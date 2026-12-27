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

'' cdecl CRT sin/cos (not FB fsin/fcos). FailCrtLibmResolve / MakeNaN are defined later.
declare function MakeNaN() as SmFloat
declare sub FailCrtLibmResolve()

private function ResolveCdeclLibm(byref symbol as string) as any ptr
  dim h as any ptr = CrtLibm()
  if h = 0 then return 0
  return dylibsymbol(h, symbol)
end function

enum LibUnaryLibmKind
  LIBM_SIN = 0
  LIBM_COS
end enum

private function LibmEnsureResolved( _
  byref fn as function cdecl(byval as double) as double, _
  byref failed as Boolean, _
  byref symbol as string _
) as Boolean
  if fn = 0 andalso failed = FALSE then
    fn = ResolveCdeclLibm(symbol)
    if fn = 0 then failed = TRUE
  end if
  if fn = 0 then
    FailCrtLibmResolve()
    return FALSE
  end if
  return TRUE
end function

private function LibUnaryLibm(byval x as SmFloat, byval which as LibUnaryLibmKind) as SmFloat
  static fnSin as function cdecl(byval as double) as double = 0
  static fnCos as function cdecl(byval as double) as double = 0
  static sinFailed as Boolean = FALSE
  static cosFailed as Boolean = FALSE
  select case which
  case LIBM_SIN
    if LibmEnsureResolved(fnSin, sinFailed, "sin") = FALSE then return MakeNaN()
    return fnSin(x)
  case LIBM_COS
    if LibmEnsureResolved(fnCos, cosFailed, "cos") = FALSE then return MakeNaN()
    return fnCos(x)
  end select
  FailCrtLibmResolve()
  return MakeNaN()
end function

private function LibSin(byval x as SmFloat) as SmFloat
  return LibUnaryLibm(x, LIBM_SIN)
end function

private function LibCos(byval x as SmFloat) as SmFloat
  return LibUnaryLibm(x, LIBM_COS)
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
const FB_STR_UNEXPECTED_COLON as string = "unexpected colon"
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
  EVF_EXPAND_COUNT_UNKNOWN = &h08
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
  PARSE_ERR_UNEXPECTED_COLON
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
  declare property expandCountUnknown() as Boolean
  declare property expandCountUnknown(byval v as Boolean)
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

property EvalValue.expandCountUnknown() as Boolean
  return (this.flags and EVF_EXPAND_COUNT_UNKNOWN) <> 0
end property

property EvalValue.expandCountUnknown(byval v as Boolean)
  if v then
    this.flags or= EVF_EXPAND_COUNT_UNKNOWN
  else
    this.flags and= not CUInt(EVF_EXPAND_COUNT_UNKNOWN)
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
const BOUND_EVAL_DEPTH_MAX as Integer = 96
'' Physical UDF name-stack capacity (stress override may raise the soft limit above 96).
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
  '' When > 0, an iif arm is being syntax-checked: tokens and call shape still apply,
  '' but argument counts wait until that arm is selected.
  iifArmSyntaxCheck as Integer
  arrayIndexBracketDepth as Integer
  wasPercentage as Boolean
  lastErrorText as String
  lastRawResultValid as Boolean
  lastRawResult as RawResult
  unknownVarsText as String
  unknownFuncsText as String
  '' Index/unknown eval errors wait until the surrounding syntax, including ``)``, is complete.
  deferredEvalErrorText as String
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
  '' Temporary yield gate within EVAL/SYNTAX (FALSE during punched in-nest syntax spans).
  nestAllowYield as Boolean
  '' Pending call-site wait offsets (stack): nested f(g()) must not overwrite the outer key.
  nestPendingCallOffsetStack(0 to UDF_CALL_STACK_MAX - 1) as Integer
  nestPendingCallOffsetSp as Integer
  '' Soft-cap bookkeeping (dual counters; do not unify without retuning 95/96/97 smoke):
  '' - nestEvalSlotCount: UDF + LAMBDA + EXPR frames on nestStack (ROOT/HO_CONT excluded).
  '' - boundEvalDepth: UDF + LAMBDA nest pushes, plus idle EvaluateUserFunction bumps (no nest slot).
  '' Soft-limit slots currently on the nest stack (UDF/LAMBDA/EXPR only; O(1) vs full scan).
  nestEvalSlotCount as Integer
  '' Extra nest charge while iif evaluates a parenthesized condition or sole argument.
  iifNestCharge as Integer
  validatingUserFunctionName as String
  '' suppressBareFunctionTailHint: skip bare-function tail hints when ';' context was lost.
  suppressBareFunctionTailHint as Boolean
  exprStart as ZString ptr
  errorBaseCol as Integer
  rootInputExpr as String
  '' When TRUE, SetParseError may attach at-col using rootInputExpr even if the stream is not
  '' inside that string's buffer (FB string assignment copies; multi-stmt uses Mid copies).
  rootErrorLocationEnabled as Boolean
  '' ROOT NestRun body buffer; EXPR flyweight spans map columns back onto this text.
  rootEvalStart as ZString ptr
  rootEvalLen as Integer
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

declare function TryAddSmInt(byval a as SmInt, byval b as SmInt, byref outV as SmInt) as Boolean
declare function TrySubSmInt(byval a as SmInt, byval b as SmInt, byref outV as SmInt) as Boolean

private function TryAddTimeMsChecked(byval a as SmInt, byval b as SmInt, byref outMs as SmInt) as Boolean
  return TryAddSmInt(a, b, outMs)
end function

private function TrySubTimeMsChecked(byval a as SmInt, byval b as SmInt, byref outMs as SmInt) as Boolean
  return TrySubSmInt(a, b, outMs)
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
declare function TryFormatComplexScalarByRenderBase(byref sv as ScalarValue, byval renderBase as Integer, byval asUnsigned as Boolean, byref outText as String) as Boolean
declare function TryAvgExactComplexFromSum(byref sumV as EvalValue, byval itemCount as SmInt, byref outV as EvalValue) as Boolean
declare function TryFormatComplexScalarForRender(byref sv as ScalarValue, byval renderBase as Integer, byval renderUnsigned as Boolean, byref outText as String) as Boolean
declare function TryFoldExactComplexCartesian(args() as EvalValue, byval op as UByte, byref outV as EvalValue) as Boolean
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

private function IsUtf8ContinuationByte(byval b as UByte) as Boolean
  return (b and &hC0) = &h80
end function

'' Candidate lead for a UTF-8 character covering 1-based atPos: walk back over at most 3 continuation bytes.
private function Utf8LeadCandidateAt(byval p as UByte ptr, byval atPos as Integer) as Integer
  dim lead as Integer = atPos
  dim walked as Integer = 0
  while lead > 1 andalso IsUtf8ContinuationByte(p[lead - 1]) andalso walked < 3
    lead -= 1
    walked += 1
  wend
  return lead
end function

'' Length of a valid UTF-8 character at 1-based atPos, or 0 when the bytes are not a valid sequence.
private function ValidUtf8CharLenAtPtr(byval p as UByte ptr, byval n as Integer, byval atPos as Integer) as Integer
  if p = 0 orelse atPos < 1 orelse atPos > n then return 0
  dim b0 as UByte = p[atPos - 1]
  dim need as Integer
  dim b1 as UByte
  dim i as Integer
  if b0 <= &h7F then return 1
  if b0 >= &hC2 andalso b0 <= &hDF then
    need = 2
  elseif b0 >= &hE0 andalso b0 <= &hEF then
    need = 3
  elseif b0 >= &hF0 andalso b0 <= &hF4 then
    need = 4
  else
    return 0
  end if
  if atPos + need - 1 > n then return 0
  for i = 1 to need - 1
    if IsUtf8ContinuationByte(p[atPos - 1 + i]) = FALSE then return 0
  next i
  b1 = p[atPos]
  if b0 = &hE0 andalso b1 < &hA0 then return 0
  if b0 = &hED andalso b1 > &h9F then return 0
  if b0 = &hF0 andalso b1 < &h90 then return 0
  if b0 = &hF4 andalso b1 > &h8F then return 0
  return need
end function

'' If 1-based atPos is covered by a valid UTF-8 character, set lead/seqEnd and return TRUE.
private function FindValidUtf8CharCovering(byval p as UByte ptr, byval n as Integer, byval atPos as Integer, byref lead as Integer, byref seqEnd as Integer) as Boolean
  if p = 0 orelse atPos < 1 orelse atPos > n then return FALSE
  lead = Utf8LeadCandidateAt(p, atPos)
  dim seqLen as Integer = ValidUtf8CharLenAtPtr(p, n, lead)
  if seqLen <= 0 then return FALSE
  seqEnd = lead + seqLen - 1
  if atPos < lead orelse atPos > seqEnd then return FALSE
  return TRUE
end function

'' If inclusive 1-based endPos splits a valid UTF-8 character, extend through that character.
'' Invalid or incomplete trailing bytes keep the original cut.
private function ExtendEndPosThroughValidUtf8(byref s as String, byval endPos as Integer) as Integer
  dim n as Integer = Len(s)
  if endPos < 1 orelse endPos >= n then return endPos
  dim p as UByte ptr = cast(UByte ptr, StrPtr(s))
  if p = 0 then return endPos
  '' Fast path: the next byte is not a continuation, so endPos is not inside a multi-byte character.
  if IsUtf8ContinuationByte(p[endPos]) = FALSE then return endPos
  dim lead as Integer
  dim seqEnd as Integer
  if FindValidUtf8CharCovering(p, n, endPos, lead, seqEnd) = FALSE then return endPos
  if seqEnd > endPos then return seqEnd
  return endPos
end function

'' If inclusive 1-based startPos splits a valid UTF-8 character, retreat to that character's lead.
'' Invalid or incomplete leading bytes keep the original cut.
private function RetreatStartPosThroughValidUtf8(byref s as String, byval startPos as Integer) as Integer
  dim n as Integer = Len(s)
  if startPos <= 1 orelse startPos > n then return startPos
  dim p as UByte ptr = cast(UByte ptr, StrPtr(s))
  if p = 0 then return startPos
  '' Fast path: this byte is not a continuation, so startPos is not inside a multi-byte character.
  if IsUtf8ContinuationByte(p[startPos - 1]) = FALSE then return startPos
  dim lead as Integer
  dim seqEnd as Integer
  if FindValidUtf8CharCovering(p, n, startPos, lead, seqEnd) = FALSE then return startPos
  if lead < startPos then return lead
  return startPos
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
  startPos = RetreatStartPosThroughValidUtf8(exprText, startPos)
  endPos = ExtendEndPosThroughValidUtf8(exprText, endPos)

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

'' Deferred unknown-name errors reuse the restored start cursor, so col 1 is leftover.
'' Keep remapped lambda columns and any non-1 column. Keep unknown-function col 1
'' only when that function name actually starts at column 1.
private function ShouldOmitUnknownVariableColumn(byref msg as String, byval col as Integer) as Boolean
  if col <> 1 then return FALSE
  return Left(msg, Len(FB_STR_UNKNOWN_VARIABLE_COLON)) = FB_STR_UNKNOWN_VARIABLE_COLON
end function

private function FirstUnknownFunctionName(byref msg as String) as String
  dim rest as String = trim(mid(msg, len(FB_STR_UNKNOWN_FUNCTION_COLON) + 1))
  dim commaPos as Integer = instr(rest, ",")
  if commaPos > 0 then rest = trim(left(rest, commaPos - 1))
  return lcase(trim(StripErrorLocationSuffix(rest)))
end function

declare function IsIdentChar(byval ch as UByte) as Boolean

private function RootExprStartsWithIdent(byref nam as String) as Boolean
  if nam = "" then return FALSE
  dim exprText as String = gSession.rootInputExpr
  if len(exprText) < len(nam) then return FALSE
  if lcase(left(exprText, len(nam))) <> nam then return FALSE
  if len(exprText) > len(nam) then
    if IsIdentChar(asc(mid(exprText, len(nam) + 1, 1))) then return FALSE
  end if
  return TRUE
end function

private function ShouldOmitUnknownFunctionColumn(byref msg as String, byval col as Integer) as Boolean
  if col <> 1 then return FALSE
  if Left(msg, Len(FB_STR_UNKNOWN_FUNCTION_COLON)) <> FB_STR_UNKNOWN_FUNCTION_COLON then return FALSE
  if RootExprStartsWithIdent(FirstUnknownFunctionName(msg)) then return FALSE
  return TRUE
end function

private function ShouldOmitUnknownNameColumn(byref msg as String, byval col as Integer) as Boolean
  if ShouldOmitUnknownVariableColumn(msg, col) then return TRUE
  return ShouldOmitUnknownFunctionColumn(msg, col)
end function

private function ErrorTextAlreadyHasLocation(byref msg as String) as Boolean
  return instr(msg, FB_STR_AT) > 0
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
  dim bareMsg as String = msg
  if ErrorTextAlreadyHasLocation(bareMsg) then
    bareMsg = StripErrorLocationSuffix(bareMsg)
  end if
  if ShouldOmitUnknownNameColumn(bareMsg, col) then
    gSession.lastErrorText = bareMsg
    exit sub
  end if
  dim exprText as String = gSession.rootInputExpr
  if len(exprText) = 0 then exprText = ExprTextForErrorSnippet()
  if len(exprText) = 0 then
    gSession.lastErrorText = bareMsg
    exit sub
  end if
  dim locationPart as String = FB_STR_AT
  if Parser_ShowErrorLine then locationPart = locationPart & FB_STR_LINE_1_PREFIX
  locationPart = locationPart & FB_STR_COL & ltrim(str(col)) & FB_STR_COLON
  gSession.lastErrorText = bareMsg & locationPart & BuildErrorSnippet(col, exprText)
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
    '' Body checks already attached a location. Keep that single location.
    if ErrorTextAlreadyHasLocation(msg) then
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
      dim skipLoc as Boolean = FALSE
      if len(exprText) = 0 orelse col <= 0 then skipLoc = TRUE
      if skipLoc = FALSE then
        if ShouldOmitUnknownNameColumn(msg, col) then skipLoc = TRUE
      end if
      if skipLoc then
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
    case PARSE_ERR_INTERNAL_EVAL_ERROR: return FB_STR_INTERNAL_EVAL_ERROR
    case PARSE_ERR_NUMERIC_ERROR_IN_POWER_OPERATION: return FB_STR_NUMERIC_ERROR_IN_POWER_OPERATION
    case PARSE_ERR_NUMERIC_ERROR_IN_EXPRESSION: return FB_STR_NUMERIC_ERROR_IN_EXPRESSION
    case PARSE_ERR_USER_FUNCTION_CALL_STACK_OVERFLOW: return FB_STR_USER_FUNCTION_CALL_STACK_OVERFLOW
    case PARSE_ERR_INVALID_NUMERIC_LITERAL: return FB_STR_INVALID_NUMERIC_LITERAL
    case PARSE_ERR_PERCENTAGE_REQUIRES_SCALAR_VALUE: return FB_STR_PERCENTAGE_REQUIRES_SCALAR_VALUE
    case PARSE_ERR_INTERNAL_AGGREGATE_BUILTIN: return FB_STR_INTERNAL_ERROR_IN_AGGREGATE_BUILTIN
    case PARSE_ERR_INTERNAL_SCALAR_BINARY_BUILTIN: return FB_STR_INTERNAL_ERROR_IN_SCALAR_BINARY_BUILTIN
    case PARSE_ERR_INTERNAL_UNARY_MATH_BUILTIN: return FB_STR_INTERNAL_ERROR_IN_UNARY_MATH_BUILTIN
    case PARSE_ERR_UNEXPECTED_TOKEN_AFTER_EXPRESSION: return FB_STR_UNEXPECTED_TOKEN_AFTER_EXPRESSION
    case PARSE_ERR_UNEXPECTED_TOKEN: return FB_STR_UNEXPECTED_TOKEN
    case PARSE_ERR_UNEXPECTED_INPUT: return FB_STR_UNEXPECTED_INPUT
    case PARSE_ERR_CANNOT_ASSIGN_TO_AN_ARRAY_SLICE: return FB_STR_CANNOT_ASSIGN_TO_AN_ARRAY_SLICE
    case PARSE_ERR_UNEXPECTED_COLON: return FB_STR_UNEXPECTED_COLON
    case else: return ""
  end select
end function

private sub SetParseErrorById(byval id as ParseErrorId)
  dim msg as String = ParseErrorTextById(id)
  SetParseError(msg)
end sub

private sub FailCrtLibmResolve()
  SetParseErrorById(PARSE_ERR_NUMERIC_ERROR_IN_EXPRESSION)
end sub

private sub AppendUniqueName(byref listText as String, byref n as String)
  '' The stored list uses FB_STR_COMMA (", "), so the uniqueness fence must use
  '' that same separator. A bare "," fence misses later names and can append them twice.
  dim token as String = FB_STR_COMMA & listText & FB_STR_COMMA
  if instr(token, FB_STR_COMMA & n & FB_STR_COMMA) > 0 then exit sub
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
  if p = 0 then return h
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

private function IdentHasUpperAscii(byref n as String) as Boolean
  dim nlen as Integer = Len(n)
  if nlen <= 0 then return FALSE
  dim p as UByte ptr = cast(UByte ptr, StrPtr(n))
  if p = 0 then return FALSE
  dim i as Integer
  for i = 0 to nlen - 1
    if p[i] >= CHAR_A andalso p[i] <= CHAR_Z then return TRUE
  next i
  return FALSE
end function

private function TryFindBuiltinConstId(byref n as String) as Integer
  EnsureBuiltinConstLookup()
  if IdentHasUpperAscii(n) then
    dim lowConst as String = lcase(n)
    return NameLookupFind(BuiltinConstLookupKeys(), BuiltinConstLookupIds(), lowConst)
  end if
  return NameLookupFind(BuiltinConstLookupKeys(), BuiltinConstLookupIds(), n)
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
  if IdentHasUpperAscii(nameText) then
    dim lowFn as String = lcase(nameText)
    return NameLookupFind(BuiltinFnLookupKeys(), BuiltinFnLookupIds(), lowFn)
  end if
  return NameLookupFind(BuiltinFnLookupKeys(), BuiltinFnLookupIds(), nameText)
end function

'' Lowercase copy only when ``n`` still has ASCII upper case. Already-lowercase text is reused.
private function LowerIdentCopyIfNeeded(byref n as String) as String
  if IdentHasUpperAscii(n) then return lcase(n)
  return n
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

private sub AccumulateSmUIntDecimalDigit(byref acc as SmUInt, byval digit as Integer, byref overflow as Boolean, byval maxDiv10 as SmUInt, byval maxMod10 as Integer)
  if overflow then exit sub
  if (acc > maxDiv10) orelse (acc = maxDiv10 andalso digit > maxMod10) then
    overflow = TRUE
    acc = 0
  else
    acc = quickMult10(acc) + SmCUInt(digit)
  end if
end sub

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

'' Copy an EvalValue. Scalar sources keep the full ScalarValue payload: storage kind,
'' flags, real/imag floats, exact-int/uint mirrors, time/complex/ratio metadata,
'' and render-rational fields, plus EvalValue render flags and error columns.
'' Non-scalar sources still use a full EvalValue assignment.
private sub ValueAssignEval(byref dst as EvalValue, byref src as EvalValue)
  if @dst = @src then
    if dst.kind = VK_SCALAR then
      dst.funcRefName = ""
      erase dst.arr
      erase dst.lambdaParams
      dst.lambdaBody = ""
    end if
    exit sub
  end if
  if src.kind = VK_SCALAR then
    ValueClearLambdaPayload(dst)
    dst.funcRefName = ""
    erase dst.arr
    dst.kind = src.kind
    dst.flags = src.flags
    dst.scalarValue = src.scalarValue
    dst.unaryFuncErrorCol = src.unaryFuncErrorCol
    dst.unaryFuncBodyErrorCol = src.unaryFuncBodyErrorCol
  else
    dst = src
  end if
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

private function EvalValueScalarCount(byref v as EvalValue) as Integer
  if v.kind = VK_SCALAR then return 1
  return ValueArrayLen(v)
end function

private sub EvalValueScalarAt(byref v as EvalValue, byval i as Integer, byref outSv as ScalarValue)
  if v.kind = VK_SCALAR then
    outSv = v.scalarValue
  else
    outSv = v.arr(lbound(v.arr) + i)
  end if
end sub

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

'' allowEqual TRUE: Strict identity, |v| <= maxAbs. FALSE: Bound H promote, |v| < maxAbs.
private function TryGetExactSmIntFromFloatBounded(byval n as SmFloat, byval maxAbs as SmFloat, byval allowEqual as Boolean, byref outV as SmInt) as Boolean
  if IsNonFiniteValue(n) then return FALSE
  if allowEqual then
    if n < -maxAbs orelse n > maxAbs then return FALSE
  else
    if abs(n) >= maxAbs then return FALSE
  end if
  if n < SM_FLOAT_SMINT_MIN orelse n >= SM_FLOAT_SMINT_BOUND then return FALSE
  dim t as SmInt = SmCInt(n)
  if n <> SmCFloat(t) then return FALSE
  outV = t
  return TRUE
end function

function TryGetExactSmIntFromFloat(byval n as SmFloat, byref outV as SmInt) as Boolean
  return TryGetExactSmIntFromFloatBounded(n, SM_MAX_EXACT_INT_FROM_FLOAT, TRUE, outV)
end function

'' Bound H: promote a computed float to exact int only when |v| < SM_MAX_EXACT_INT_FROM_FLOAT_OP.
private function TryGetExactSmIntFromFloatForPromote(byval n as SmFloat, byref outV as SmInt) as Boolean
  return TryGetExactSmIntFromFloatBounded(n, SM_MAX_EXACT_INT_FROM_FLOAT_OP, FALSE, outV)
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
    ValueSetScalarMaybeExact(outV, r)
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
    ValueSetScalarMaybeExact(outV, r)
    exit sub
  end if
  if IsNonFiniteValue(r) then
    ValueSetScalar(outV, r)
    exit sub
  end if
  dim inpU as SmUInt
  if TryGetExactNonNegativeSmUIntScalar(sv, inpU) = FALSE then
    ValueSetScalarMaybeExact(outV, r)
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
        ValueSetScalarMaybeExact(outV, realR)
        return TRUE
      end if
    end if
  end if
  dim rootMag as SmFloat = (-ar) ^ p
  if IsNonFiniteValue(rootMag) then return FALSE
  ValueSetScalarMaybeExact(outV, -rootMag)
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

private function FormatRadixScalar(byval n as SmFloat, byval radix as Integer, byref outText as String, byval asUnsigned as Boolean) as Boolean
  dim iv as SmInt
  if TryGetExactSmIntFromFloat(n, iv) = FALSE then return FALSE
  outText = FormatSignedMagnitudeBase(iv, radix, asUnsigned)
  return TRUE
end function

private function FormatHexSmUInt(byval u as SmUInt) as String
  return FB_STR_PREFIX_HEX & Hex(u)
end function

private function FormatBinSmUInt(byval u as SmUInt) as String
  return FB_STR_PREFIX_BIN & Bin(u)
end function

private function FormatOctSmUInt(byval u as SmUInt) as String
  return FB_STR_PREFIX_OCT & Oct(u)
end function

private function FormatExactUIntByRenderBase(byval u as SmUInt, byval renderBase as Integer) as String
  select case renderBase
    case 16
      return FormatHexSmUInt(u)
    case 8
      return FormatOctSmUInt(u)
    case 2
      return FormatBinSmUInt(u)
    case FB_RENDER_BASE_PLAIN_DEC
      return FormatPlainDecimalSmUInt(u)
  end select
  return ""
end function

private function TryFormatScalarByRenderBase(byref sv as ScalarValue, byval renderBase as Integer, byval asUnsigned as Boolean, byref outText as String) as Boolean
  '' 0/10 stay on the default decimal path. Only hex/oct/bin and plain udec/dec digits use this helper.
  select case renderBase
    case 16
      if sv.exactUIntValid then
        outText = FormatExactUIntByRenderBase(sv.exactUInt, 16)
        return TRUE
      end if
      if sv.exactIntValid then
        outText = FormatSignedMagnitudeBase(sv.exactInt, 16, asUnsigned)
        return TRUE
      end if
      return FormatRadixScalar(sv.scalar, 16, outText, asUnsigned)
    case 8
      if sv.exactUIntValid then
        outText = FormatExactUIntByRenderBase(sv.exactUInt, 8)
        return TRUE
      end if
      if sv.exactIntValid then
        outText = FormatSignedMagnitudeBase(sv.exactInt, 8, asUnsigned)
        return TRUE
      end if
      return FormatRadixScalar(sv.scalar, 8, outText, asUnsigned)
    case 2
      if sv.exactUIntValid then
        outText = FormatExactUIntByRenderBase(sv.exactUInt, 2)
        return TRUE
      end if
      if sv.exactIntValid then
        outText = FormatSignedMagnitudeBase(sv.exactInt, 2, asUnsigned)
        return TRUE
      end if
      return FormatRadixScalar(sv.scalar, 2, outText, asUnsigned)
    case FB_RENDER_BASE_PLAIN_DEC
      if sv.exactUIntValid then
        outText = FormatExactUIntByRenderBase(sv.exactUInt, FB_RENDER_BASE_PLAIN_DEC)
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

'' Copy ``src`` bytes into ``dst[dstPos..]``. Reject NULL pointers, a negative cursor,
'' and any write that would land past ``dstCap``. Empty ``src`` is a no-op.
private sub CopyStringBytesToPtr(byval dst as UByte ptr, byval dstCap as Integer, byref dstPos as Integer, byref src as String)
  dim n as Integer = Len(src)
  if n <= 0 then exit sub
  if dst = 0 orelse dstCap <= 0 then exit sub
  if dstPos < 0 orelse dstPos > dstCap then exit sub
  dim sp as UByte ptr = cast(UByte ptr, StrPtr(src))
  if sp = 0 then exit sub
  if n > dstCap - dstPos then n = dstCap - dstPos
  dim i as Integer
  for i = 0 to n - 1
    dst[dstPos] = sp[i]
    dstPos += 1
  next i
end sub

'' One allocation: ``(part0<sep>part1...)``. Empty list -> ``()``.
private function JoinParenSeparatedParts(parts() as String, byval partCount as Integer, byref sep as String) as String
  if partCount <= 0 then return "()"
  dim sepLen as Integer = Len(sep)
  dim total as Integer = 2
  dim i as Integer
  for i = 0 to partCount - 1
    total += Len(parts(i))
    if i > 0 then total += sepLen
  next i
  if total < 2 then return "()"
  dim outText as String = Space(total)
  dim dst as UByte ptr = cast(UByte ptr, StrPtr(outText))
  if dst = 0 then
    dim fallback as String = "("
    for i = 0 to partCount - 1
      if i > 0 then fallback &= sep
      fallback &= parts(i)
    next i
    fallback &= ")"
    return fallback
  end if
  dim dstPos as Integer = 0
  dst[dstPos] = CHAR_LPAREN
  dstPos = 1
  for i = 0 to partCount - 1
    if i > 0 then CopyStringBytesToPtr(dst, total, dstPos, sep)
    CopyStringBytesToPtr(dst, total, dstPos, parts(i))
  next i
  if dstPos <> total - 1 then
    dim incomplete as String = "("
    for i = 0 to partCount - 1
      if i > 0 then incomplete &= sep
      incomplete &= parts(i)
    next i
    incomplete &= ")"
    return incomplete
  end if
  dst[dstPos] = CHAR_RPAREN
  return outText
end function

private function ValueToString(byref v as EvalValue) as String
  if v.kind = VK_SCALAR then
    return FormatScalarValueForText( _
      v.scalarValue, v.renderBase, v.renderUnsigned, TRUE, (v.scalarStorageKind = SSK_TIME))
  end if
  if v.kind = VK_INLINE_LAMBDA orelse v.kind = VK_FUNCTION_REF then
    return ""
  end if

  dim lo as Integer = lbound(v.arr)
  dim hi as Integer = ubound(v.arr)
  if hi < lo then return "()"
  dim partCount as Integer = hi - lo + 1
  dim parts() as String
  redim parts(0 to partCount - 1)
  dim i as Integer
  for i = lo to hi
    parts(i - lo) = FormatScalarValueForText( _
      v.arr(i), v.renderBase, v.renderUnsigned, FALSE, ScalarIsTime(v.arr(i)))
  next i
  return JoinParenSeparatedParts(parts(), partCount, FB_STR_COMMA)
end function

'' FreeBASIC StrPtr("") is NULL; keep a durable NUL so stream walks never deref NULL.
private function NestStableEmptyZString() as ZString ptr
  static emptyZ as ZString * 1
  return @emptyZ
end function

declare function SkipParserSpacesPtr(byval p as ZString ptr) as ZString ptr

private sub SkipSpaces()
  gSession.pStream = SkipParserSpacesPtr(gSession.pStream)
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

'' Parser whitespace: space, tab, CR, LF. Form feed and vertical tab stay tokens.
private function IsParserSpaceChar(byval ch as Integer) as Boolean
  return (ch = CHAR_SPACE) orelse (ch = CHAR_TAB) orelse (ch = CHAR_LF) orelse (ch = CHAR_CR)
end function

'' Case-insensitive ident compare. Rejects NULL StrPtr on a non-empty string.
private function IdentEqualsNoCase(byref nameText as String, byref lit as String) as Boolean
  dim n1 as Integer = Len(nameText)
  dim n2 as Integer = Len(lit)
  if n1 <> n2 then return FALSE
  if n1 <= 0 then return TRUE
  dim p1 as UByte ptr = cast(UByte ptr, StrPtr(nameText))
  dim p2 as UByte ptr = cast(UByte ptr, StrPtr(lit))
  if p1 = 0 orelse p2 = 0 then return FALSE
  dim i as Integer
  for i = 0 to n1 - 1
    if ToLowerCaseChar(p1[i]) <> ToLowerCaseChar(p2[i]) then return FALSE
  next i
  return TRUE
end function

'' Copy [pStart, pEnd) into one FB string and lowercase ASCII A-Z in the same pass.
'' Reject NULL ends and a reversed span so a pointer before or after the ident
'' cannot be treated as a length. Later lookups compare the stored lowercase name.
private function CopyIdentFromPtrs(byval pStart as ZString ptr, byval pEnd as ZString ptr) as String
  if pStart = 0 orelse pEnd = 0 then return ""
  if pEnd < pStart then return ""
  dim n as Integer = CInt(pEnd - pStart)
  if n <= 0 then return ""
  dim buf as String = Space(n)
  dim dst as UByte ptr = cast(UByte ptr, StrPtr(buf))
  dim src as UByte ptr = cast(UByte ptr, pStart)
  if dst = 0 orelse src = 0 then return ""
  dim i as Integer
  for i = 0 to n - 1
    dst[i] = ToLowerCaseChar(src[i])
  next i
  return buf
end function

private function ConsumeIdentTokenFromStream() as String
  if gSession.pStream = 0 then return ""
  if IsIdentStartChar(asc(gSession.pStream[0])) = FALSE then return ""
  dim pStart as ZString ptr = gSession.pStream
  dim firstB as UByte = gSession.pStream[0]
  gSession.pStream += 1
  while gSession.pStream <> 0 andalso IsIdentChar(asc(gSession.pStream[0]))
    gSession.pStream += 1
  wend
  dim buf as String = CopyIdentFromPtrs(pStart, gSession.pStream)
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

'' TRUE when p is NULL or sits before the current expression text.
private function StreamPtrIsNullOrBeforeExpr(byval p as ZString ptr) as Boolean
  if p = 0 then return TRUE
  if gSession.exprStart <> 0 andalso p < gSession.exprStart then return TRUE
  return FALSE
end function

'' TRUE when p[idx] is still inside the current C string, including its terminating NUL.
'' When p lies in the ROOT eval buffer, the index is also clamped to rootEvalLen.
private function StreamIndexIsReadable(byval p as ZString ptr, byval idx as Integer) as Boolean
  if idx < 0 then return FALSE
  if StreamPtrIsNullOrBeforeExpr(p) then return FALSE
  if gSession.rootEvalStart <> 0 andalso gSession.rootEvalLen >= 0 then
    dim rootEnd as ZString ptr = gSession.rootEvalStart + gSession.rootEvalLen
    if p >= gSession.rootEvalStart andalso p <= rootEnd then
      return (p + idx) <= rootEnd
    end if
  end if
  return TRUE
end function

private function MatchKeywordOperatorAt(byval consume as Boolean, byref kw as String) as Boolean
  dim kwLen as Integer = Len(kw)
  if kwLen <= 0 then return FALSE
  dim kwPtr as UByte Ptr = cast(UByte Ptr, strptr(kw))
  dim p as ZString ptr = gSession.pStream
  if kwPtr = 0 then return FALSE
  if StreamIndexIsReadable(p, 0) = FALSE then return FALSE
  dim pBytes as UByte Ptr = cast(UByte Ptr, p)
  if ToLowerCaseChar(pBytes[0]) <> ToLowerCaseChar(kwPtr[0]) then return FALSE
  dim i as Integer
  for i = 0 to kwLen - 1
    if StreamIndexIsReadable(p, i) = FALSE then return FALSE
    if pBytes[i] = 0 then return FALSE
    dim c1 as UByte = ToLowerCaseChar(pBytes[i])
    dim c2 as UByte = ToLowerCaseChar(kwPtr[i])
    if c1 <> c2 then return FALSE
  next i
  if StreamIndexIsReadable(p, kwLen) = FALSE then return FALSE
  if IsIdentChar(pBytes[kwLen]) then return FALSE
  if consume then gSession.pStream += kwLen
  return TRUE
end function

private function MatchKeywordOperator(byref kw as String) as Boolean
  return MatchKeywordOperatorAt(TRUE, kw)
end function

private function PeekMatchKeywordOperatorNoConsume(byref kw as String) as Boolean
  return MatchKeywordOperatorAt(FALSE, kw)
end function

'' 0-based comment start, or Len(s) when the text has no line comment.
private function FindLineCommentCut(byref s as String) as Integer
  dim n as Integer = Len(s)
  if n <= 0 then return 0
  dim p as UByte ptr = cast(UByte ptr, StrPtr(s))
  if p = 0 then return n
  dim i as Integer
  for i = 0 to n - 1
    dim ch as UByte = p[i]
    if ch = CHAR_HASH then return i
    if ch = CHAR_DIVIDE andalso i + 1 < n andalso p[i + 1] = CHAR_DIVIDE then return i
  next i
  return n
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
    '' Expecting ``)``; ``]`` cannot close the group (parity with C++ failMissingClosingParenLike).
    SetParseErrorById(PARSE_ERR_MISSING_CLOSING_PARENTHESIS)
  elseif gSession.pStream[0] = CHAR_RBRACE then
    SetParseErrorById(PARSE_ERR_MISMATCHED_CLOSING_BRACE)
  elseif gSession.pStream[0] = CHAR_COLON then
    '' ``(uu:vv)`` is a grouped expression, not a slice ``a[uu:vv]`` and not a time literal.
    SetParseErrorById(PARSE_ERR_UNEXPECTED_COLON)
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
  elseif ch = CHAR_COLON then
    SetParseErrorById(PARSE_ERR_UNEXPECTED_COLON)
  else
    SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
  end if
end sub

'' Leftover after a complete expression in an isolated span (iif arm, nested EXPR, UDF body).
private sub SetLeftoverAfterExpressionError()
  if gSession.pStream[0] = CHAR_COLON then
    SetParseErrorById(PARSE_ERR_UNEXPECTED_COLON)
  else
    SetParseErrorById(PARSE_ERR_UNEXPECTED_INPUT)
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
    dim leftParam as String = LowerIdentCopyIfNeeded(fnParams(iParam))
    for jParam as Integer = iParam + 1 to ubound(fnParams)
      if leftParam = LowerIdentCopyIfNeeded(fnParams(jParam)) then
        errText = FB_STR_DUPLICATE_PARAMETER_NAME_COLON & leftParam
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
  dim canon as String = LowerIdentCopyIfNeeded(n)
  FindNamedStorageIndex(variables, variableCount, canon)
end function

#ifdef __FB_FUNC_VARS_OVERRIDE_GLOBALS__
private function TryGetFunctionVariableOverride(byref n as String, byref v as EvalValue) as Boolean
  dim canon as String = LowerIdentCopyIfNeeded(n)
  dim i as Integer
  for i = gSession.functionVariableCount - 1 to 0 step -1
    if gSession.functionVariableNames(i) = canon then
      ValueSetSmInt(v, 0)
      '' Definition-time params have no value yet. A later unpack of this dummy
      '' must not treat the item count as known.
      if gSession.syntaxCheckDepth > 0 then v.expandCountUnknown = TRUE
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
  dim i as Integer
  if IsAnsNameText(n) then
    i = FindVariableIndex(FB_STR_ANS)
    if i < 0 then
      '' A fresh session has no stored ans yet. Treat that missing value as 0.
      ValueSetSmInt(v, 0)
      return TRUE
    end if
  else
    i = FindVariableIndex(n)
  end if
  if i < 0 then return FALSE
  ValueAssignEval(v, variables(i).value)
  return TRUE
end function

private sub SetVariable(byref n as String, byref v as EvalValue)
  dim canon as String = LowerIdentCopyIfNeeded(n)
  dim i as Integer = FindVariableIndex(canon)
  if i >= 0 then
    ValueAssignEval(variables(i).value, v)
    exit sub
  end if
  if EnsureVariableCapacity(variableCount + 1) = FALSE then exit sub
  variables(variableCount).name = canon
  ValueAssignEval(variables(variableCount).value, v)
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
  dim canon as String = LowerIdentCopyIfNeeded(n)
  FindNamedStorageIndex(userFunctions, userFunctionCount, canon)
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
  if bp = 0 then return FALSE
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
        while jp < bn andalso IsParserSpaceChar(bp[jp])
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

declare function TryValidateUserFunctionBodyExpression(byref body as String, fnParams() as String, byref errText as String, byref bodyCol as Integer) as Boolean
declare sub SetRecursiveUserFunctionCallError(byref fnName as String)

'' Trim parser spaces with string bounds. A NULL StrPtr on a non-empty string is empty.
private function CopyParserSpaceTrimmed(byref s as String) as String
  dim n as Integer = Len(s)
  if n <= 0 then return ""
  dim p as UByte ptr = cast(UByte ptr, StrPtr(s))
  if p = 0 then return ""
  dim t0 as Integer = 0
  dim t1 as Integer = n
  while t0 < t1 andalso IsParserSpaceChar(p[t0])
    t0 += 1
  wend
  while t1 > t0 andalso IsParserSpaceChar(p[t1 - 1])
    t1 -= 1
  wend
  if t0 >= t1 then return ""
  return Mid(s, t0 + 1, t1 - t0)
end function

private function UdfBodyIsEmptyTupleLiteral(byref body as string) as Boolean
  dim t as string = CopyParserSpaceTrimmed(body)
  dim tn as Integer = len(t)
  if tn < 2 then return FALSE
  dim tp as UByte ptr = cast(UByte ptr, StrPtr(t))
  if tp = 0 then return FALSE
  if tp[0] <> CHAR_LPAREN orelse tp[tn - 1] <> CHAR_RPAREN then return FALSE
  dim i as Integer
  for i = 1 to tn - 2
    if IsParserSpaceChar(tp[i]) = FALSE then return FALSE
  next i
  return TRUE
end function

'' Shared empty-body rule for named defs, lambda finalize, and HO lambda push.
private function BodyIsEffectivelyEmpty(byref body as string) as Boolean
  return (len(CopyParserSpaceTrimmed(body)) = 0) orelse UdfBodyIsEmptyTupleLiteral(body)
end function

'' Empty-body reject text for named UDF definition (errText path).
private function EmptyCallableBodyErrorTextIfEmpty(byref body as string) as string
  if BodyIsEffectivelyEmpty(body) then return FB_STR_FUNCTION_BODY_IS_EMPTY
  return ""
end function

private function CountedStringArrayLen(arr() as string) as Integer
  if ubound(arr) < lbound(arr) then return 0
  return ubound(arr) - lbound(arr) + 1
end function

private function EvalArgCount(args() as EvalValue) as Integer
  if ubound(args) < lbound(args) then return 0
  return ubound(args) - lbound(args) + 1
end function

'' TRUE when a recursive call of this name was reported (error already set).
private function UdfRecursionNameBlocked(byref fnName as String, byref lowNm as String) as Boolean
  dim si as Integer
  for si = 0 to gSession.udfCallStackSp - 1
    if gSession.udfCallStack(si) = lowNm then
      SetRecursiveUserFunctionCallError(fnName)
      return TRUE
    end if
  next si
  return FALSE
end function

private function TryValidateUserFunctionDefinition(byref fnName as String, fnParams() as String, byref body as String, byref errText as String, byref bodyCol as Integer) as Boolean
  bodyCol = 0
  if TryValidateUserFunctionDefinitionNames(fnName, fnParams(), errText) = FALSE then
    return FALSE
  end if
  dim emptyBodyErr as string = EmptyCallableBodyErrorTextIfEmpty(body)
  if len(emptyBodyErr) <> 0 then
    errText = emptyBodyErr
    return FALSE
  end if
  if UdfBodyCallsDefinedFunction(body, fnName) then
    errText = FB_STR_RECURSIVE_USER_FUNCTION_CALL_COLON & fnName
    return FALSE
  end if
  gSession.validatingUserFunctionName = lcase(fnName)
  if TryValidateUserFunctionBodyExpression(body, fnParams(), errText, bodyCol) = FALSE then
    gSession.validatingUserFunctionName = ""
    return FALSE
  end if
  gSession.validatingUserFunctionName = ""
  return TRUE
end function

private sub SetUserFunction(byref n as String, params() as String, byref expr as String)
  dim canon as String = LowerIdentCopyIfNeeded(n)
  RemoveVariableByName(canon)
  dim idx as Integer = FindFunctionIndex(canon)
  if idx < 0 then
    if EnsureUserFunctionCapacity(userFunctionCount + 1) = FALSE then exit sub
    idx = userFunctionCount
    userFunctionCount += 1
  end if

  userFunctions(idx).name = canon
  userFunctions(idx).expr = expr
  if ubound(params) >= lbound(params) then
    with userFunctions(idx)
      redim .params(lbound(params) to ubound(params))
      for i as Integer = lbound(params) to ubound(params)
        .params(i) = LowerIdentCopyIfNeeded(params(i))
      next i
    end with
  else
    erase userFunctions(idx).params
  end if
end sub

declare function NestParseFrameBody() as EvalValue
declare function NestEval() as EvalValue
declare function NestEvalSliceBound() as EvalValue
declare function NestRun(byref bodyText as String, byref outV as EvalValue) as Boolean
declare function NestParseStopped() as Boolean
declare function BoundEvalDepthMaxEffective() as Integer
declare function NestAssertEvalSlotCountMatchesStack() as Boolean
declare function ParsePrecedence(byval minPrec as Integer, byval operandMode as Integer) as EvalValue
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

private function UnknownNamesPending() as Boolean
  return (gSession.unknownVarsText <> "") orelse (gSession.unknownFuncsText <> "")
end function

private sub DeferCurrentEvalError()
  if gSession.parseError = FALSE then exit sub
  if gSession.deferredEvalErrorText = "" then
    gSession.deferredEvalErrorText = gSession.lastErrorText
  end if
  gSession.lastErrorText = ""
  gSession.parseError = FALSE
end sub

private sub ApplyDeferredEvalError()
  if gSession.parseError then exit sub
  if gSession.deferredEvalErrorText = "" then exit sub
  gSession.parseError = TRUE
  gSession.lastErrorText = gSession.deferredEvalErrorText
end sub

'' Syntax and closer errors win over a deferred index/range error. A later eval
'' error does not: ``a[3]+1/0`` still reports the earlier out-of-range index.
private function ParseErrorKeepsPriorityOverDeferredEval() as Boolean
  if gSession.parseError = FALSE then return FALSE
  dim errText as String = lcase(StripErrorLocationSuffix(gSession.lastErrorText))
  if instr(errText, "missing ") > 0 then return TRUE
  if instr(errText, "mismatched ") > 0 then return TRUE
  if instr(errText, "unexpected ") > 0 then return TRUE
  if instr(errText, FB_STR_MAX_EVALUATION_DEPTH_REACHED) > 0 then return TRUE
  if instr(errText, FB_STR_EXPRESSION_IS_TOO_LONG) > 0 then return TRUE
  if instr(errText, FB_STR_EMPTY_STATEMENT) > 0 then return TRUE
  if left(errText, len(FB_STR_HINT_PREFIX)) = FB_STR_HINT_PREFIX then return TRUE
  return FALSE
end function

private sub FinalizeDeferredEvalErrors()
  if gSession.parseError then
    if gSession.deferredEvalErrorText <> "" andalso ParseErrorKeepsPriorityOverDeferredEval() = FALSE then
      gSession.lastErrorText = gSession.deferredEvalErrorText
      gSession.parseError = TRUE
    end if
    exit sub
  end if
  ApplyUnknownNameErrors()
  if gSession.parseError then exit sub
  ApplyDeferredEvalError()
end sub

'' Space, tab, CR, and LF: the same set SkipSpaces uses. Statement recognizers must
'' use this so a line break still sees ``=`` or ``(``. NULL becomes a durable empty
'' string; the walk stops at NUL and never reads before the pointer.
private function SkipParserSpacesPtr(byval p as ZString ptr) as ZString ptr
  if p = 0 then return NestStableEmptyZString()
  while IsParserSpaceChar(asc(p[0]))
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
  p = SkipParserSpacesPtr(p)
  if IsIdentStartChar(asc(p[0])) = FALSE then return FALSE
  p = SkipParserSpacesPtr(EndOfIdentTokenPtr(p))
  while p[0] = CHAR_COMMA
    p = SkipParserSpacesPtr(p + 1)
    if IsIdentStartChar(asc(p[0])) = FALSE then return FALSE
    p = SkipParserSpacesPtr(EndOfIdentTokenPtr(p))
  wend
  return (p[0] = CHAR_COLON)
end function

private function PeekParenParamListThenColon(byval p as ZString ptr) as Boolean
  p = SkipParserSpacesPtr(p)
  if p[0] <> CHAR_LPAREN then return FALSE
  p = SkipParserSpacesPtr(p + 1)
  if p[0] = CHAR_RPAREN then
    p = SkipParserSpacesPtr(p + 1)
    return (p[0] = CHAR_COLON)
  end if
  if IsIdentStartChar(asc(p[0])) = FALSE then return FALSE
  do
    p = SkipParserSpacesPtr(EndOfIdentTokenPtr(p))
    if p[0] = CHAR_COMMA then
      p = SkipParserSpacesPtr(p + 1)
      if IsIdentStartChar(asc(p[0])) = FALSE then return FALSE
    elseif p[0] = CHAR_RPAREN then
      p = SkipParserSpacesPtr(p + 1)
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
    p = SkipParserSpacesPtr(p)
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

'' Last byte of a non-empty FB string. FALSE if the string is empty or StrPtr is NULL.
private function TryLastStringByte(byref s as String, byref outB as UByte) as Boolean
  outB = 0
  dim n as Integer = Len(s)
  if n <= 0 then return FALSE
  dim p as UByte ptr = cast(UByte ptr, StrPtr(s))
  if p = 0 then return FALSE
  outB = p[n - 1]
  return TRUE
end function

private sub NormalizeTrailingStatementSemicolons(byref s as string, byref outStrippedSuppressTailHint as Boolean)
  outStrippedSuppressTailHint = FALSE
  dim progressing as Boolean = TRUE
  while progressing <> FALSE
    progressing = FALSE
    while Len(s) > 0
      dim lastB as UByte
      if TryLastStringByte(s, lastB) = FALSE then exit while
      if lastB = CHAR_SPACE orelse lastB = CHAR_TAB orelse lastB = CHAR_LF orelse lastB = CHAR_CR then
        s = Left(s, Len(s) - 1)
        progressing = TRUE
      else
        exit while
      end if
    wend
    dim semiB as UByte
    if Len(s) > 0 andalso TryLastStringByte(s, semiB) andalso semiB = CHAR_SEMICOLON then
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
  if gSession.syntaxCheckDepth > 0 then outV.expandCountUnknown = TRUE
  '' Keep parsing ``[...]`` so ``u[0]`` reports the unknown name, not leftover ``[``.
  canIndex = TRUE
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
  return ValidateCallArity(minArgs, maxArgs, EvalArgCount(args()), fnName)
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

declare function CmpSignMagnitude(byval aNeg as Boolean, byval aMag as SmUInt, byval bNeg as Boolean, byval bMag as SmUInt) as Integer

private function TryAbsDiffSignMagnitude(byval aNeg as Boolean, byval aMag as SmUInt, byval bNeg as Boolean, byval bMag as SmUInt, byref dist as SmUInt) as Boolean
  if aNeg = bNeg then
    if aMag >= bMag then
      dist = aMag - bMag
    else
      dist = bMag - aMag
    end if
    return TRUE
  end if
  return TryAddSmUIntChecked(aMag, bMag, dist)
end function

' Returns 0 for an empty span, or SM_UINT_MAX when the distance does not fit SmUInt.
private function EstimateRangeItemCountSignMag(byval startNeg as Boolean, byval startMag as SmUInt, byval stopNeg as Boolean, byval stopMag as SmUInt, byval stepNeg as Boolean, byval stepMag as SmUInt) as SmUInt
  dim startVsStop as Integer = CmpSignMagnitude(startNeg, startMag, stopNeg, stopMag)
  if stepNeg = FALSE then
    if startVsStop >= 0 then return SmCUInt(0)
  elseif startVsStop <= 0 then
    return SmCUInt(0)
  end if
  dim dist as SmUInt
  if TryAbsDiffSignMagnitude(startNeg, startMag, stopNeg, stopMag, dist) = FALSE then return SM_UINT_MAX
  if dist = SmCUInt(0) orelse stepMag = SmCUInt(0) then return SmCUInt(0)
  return (dist - SmCUInt(1)) \ stepMag + SmCUInt(1)
end function

private function TryAddSignMagnitudeStep(byref curNeg as Boolean, byref curMag as SmUInt, byval stepNeg as Boolean, byval stepMag as SmUInt) as Boolean
  dim sumU as SmUInt
  if stepNeg = FALSE then
    if curNeg = FALSE then return TryAddSmUIntChecked(curMag, stepMag, curMag)
    if stepMag <= curMag then
      curMag = curMag - stepMag
      if curMag = SmCUInt(0) then curNeg = FALSE
      return TRUE
    end if
    curNeg = FALSE
    curMag = stepMag - curMag
    return TRUE
  end if
  if curNeg then return TryAddSmUIntChecked(curMag, stepMag, curMag)
  if stepMag <= curMag then
    curMag = curMag - stepMag
    return TRUE
  end if
  curNeg = TRUE
  curMag = stepMag - curMag
  return curMag <= SM_INT_MIN_MAG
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
  if digitEnd = 0 then return FALSE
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

'' OS-recursion ceiling stays 96 even when the nest override is higher.
private sub SetOsEvalDepthReachedError()
  SetParseError(FB_STR_MAX_EVALUATION_DEPTH_REACHED & " (" & ltrim(str(BOUND_EVAL_DEPTH_MAX)) & ")")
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

'' Empty-body reject for inline/HO lambda paths that use SetParseError.
private function FailIfBodyEffectivelyEmpty(byref body as string) as Boolean
  if BodyIsEffectivelyEmpty(body) = FALSE then return FALSE
  SetFunctionBodyIsEmptyError()
  return TRUE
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
  '' Keep parsing so a missing ``)`` wins over unknown-name / range errors.
  if UnknownNamesPending() then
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
    DeferCurrentEvalError()
    ValueSetSmInt(outValue, 0)
    return TRUE
  end if

  dim arrLen as Integer = ValueArrayLen(baseValue)
  dim resolved as SmInt
  if TryResolveArrayIndex(SmCInt(arrLen), idxInt, resolved) = FALSE then
    DeferCurrentEvalError()
    ValueSetSmInt(outValue, 0)
    return TRUE
  end if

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
  if UnknownNamesPending() then
    if materialize then
      ValueSetSmInt(outValue, 0)
      return TRUE
    end if
    ApplyUnknownNameErrors()
    if gSession.parseError then return FALSE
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
    if materialize then
      DeferCurrentEvalError()
      ValueSetSmInt(outValue, 0)
      return TRUE
    end if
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
  stepValue = NestEvalSliceBound()
  if NestParseStopped() then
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
    startValue = NestEvalSliceBound()
    if NestParseStopped() then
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
    stopValue = NestEvalSliceBound()
    if NestParseStopped() then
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
  '' TRUE on EXPR frames pushed while shape-checking an iif unselected arm.
  '' The trampoline restores syntaxCheckDepth from this flag so indexing stays stubbed
  '' across a yield, then drops it before the parent iif frame reparses.
  syntaxCheck as Boolean
  '' Snapshot of gSession.iifArmSyntaxCheck when this frame was pushed.
  iifArmSyntaxCheck as Integer
  '' Snapshot of gSession.iifNestCharge when this frame was pushed.
  iifNestCharge as Integer
  '' TRUE on a temporary syntax span: do not memo the discarded result onto the live parent.
  skipParentMemo as Boolean
end type

type NestParamsState
  paramNames(any) as String
  args(any) as EvalValue
  pCount as Integer
  oldExists(any) as Boolean
  oldValues(any) as EvalValue
  paramsBound as Boolean
  '' Named ROOT/UDF hide currently bound caller params so the body sees globals.
  hiddenNames(any) as String
  hiddenExists(any) as Boolean
  hiddenValues(any) as EvalValue
  hiddenCount as Integer
  hiddenBound as Boolean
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
  '' Peeled unary / 1-arg builtin wrappers around a tail user call (C++ evalUserFunctionCall).
  tailWrapCount as Integer
  tailWrapUnary(any) as Integer
  tailWrapName(any) as String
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
  hoUnknownVarsAtStart as String
  hoUnknownFuncsAtStart as String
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
  if NestDepthCounted() + gSession.iifNestCharge >= BoundEvalDepthMaxEffective() then
    SetMaxEvaluationDepthReachedError(detail)
    return FALSE
  end if
  return TRUE
end function

private function NestChargeIifParenArg() as Boolean
  SkipSpaces()
  if gSession.pStream = 0 orelse gSession.pStream[0] <> CHAR_LPAREN then return TRUE
  dim detail as String = ""
  if NestCheckNestSlots(detail) = FALSE then return FALSE
  gSession.iifNestCharge += 1
  return TRUE
end function

private sub NestReleaseIifParenArg(byval charged as Boolean)
  if charged andalso gSession.iifNestCharge > 0 then gSession.iifNestCharge -= 1
end sub

private function NestCheckEvalDepth(byref detail as String) as Boolean
  if NestDepthCounted() >= BoundEvalDepthMaxEffective() orelse gSession.boundEvalDepth >= BoundEvalDepthMaxEffective() then
    SetMaxEvaluationDepthReachedError(detail)
    return FALSE
  end if
  return TRUE
end function

private function NestCanYield() as Boolean
  if gSession.nestDriveKind = NEST_DRIVE_IDLE orelse gSession.nestAllowYield = FALSE orelse NestDepth() <= 0 then return FALSE
  '' EVAL and SYNTAX both heap-nest. Unselected iif arms yield too; child EXPR frames
  '' carry syntaxCheck so stubs stay active until the parent iif frame reparses.
  return TRUE
end function

'' Keep shape-check stubs on syntax-check EXPR frames; clear them on a normal EVAL reparse.
private sub NestApplyFrameSyntaxCheck(byval frBase as NestFrameBase ptr)
  if frBase <> 0 andalso frBase->syntaxCheck then
    if gSession.syntaxCheckDepth = 0 then gSession.syntaxCheckDepth = 1
  elseif gSession.nestDriveKind <> NEST_DRIVE_SYNTAX then
    gSession.syntaxCheckDepth = 0
  end if
  if frBase <> 0 then gSession.iifArmSyntaxCheck = frBase->iifArmSyntaxCheck
  if frBase <> 0 then gSession.iifNestCharge = frBase->iifNestCharge
end sub

'' True when parse must unwind: real error or nest trampoline yield (yield is not a parse failure).
private function NestParseStopped() as Boolean
  return gSession.parseError orelse gSession.nestYield
end function

'' Returns FALSE on Sp overflow (sets INTERNAL); caller must not set pushedWait.
private function NestPushCallWaitOffset(byval off as Integer) as Boolean
  if gSession.nestPendingCallOffsetSp >= UDF_CALL_STACK_MAX then
    SetParseErrorById(PARSE_ERR_INTERNAL_EVAL_ERROR)
    return FALSE
  end if
  gSession.nestPendingCallOffsetStack(gSession.nestPendingCallOffsetSp) = off
  gSession.nestPendingCallOffsetSp += 1
  return TRUE
end function

private function NestTakeCallWaitOffset() as Integer
  if gSession.nestPendingCallOffsetSp > 0 then
    gSession.nestPendingCallOffsetSp -= 1
    return gSession.nestPendingCallOffsetStack(gSession.nestPendingCallOffsetSp)
  end if
  return CInt(gSession.pStream - gSession.exprStart)
end function

private sub NestClearCallWaitOffsets()
  gSession.nestPendingCallOffsetSp = 0
end sub

private sub NestDropCallWaitOffset()
  if gSession.nestPendingCallOffsetSp > 0 then gSession.nestPendingCallOffsetSp -= 1
end sub

'' Debug/stress: nestEvalSlotCount must match counted kinds on nestStack.
private function NestAssertEvalSlotCountMatchesStack() as Boolean
  dim scanned as Integer = 0
  dim i as Integer
  for i = 0 to nestStack.Depth() - 1
    dim frBase as NestFrameBase ptr = cast(NestFrameBase ptr, nestStack.At(i))
    if frBase <> 0 andalso NestKindCountsTowardDepth(frBase->kind) then scanned += 1
  next i
  return scanned = gSession.nestEvalSlotCount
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

'' Slot pointer is valid only until the next NestMemoStore grow of this memo.
private function NestMemoSlot(byval memo as NestMemoState ptr, byval off as Integer, byref outLen as Integer) as EvalValue ptr
  if memo = 0 then return 0
  dim i as Integer
  for i = 0 to memo->memoCount - 1
    if memo->memoOff(i) = off then
      outLen = memo->memoLen(i)
      return @memo->memoVal(i)
    end if
  next i
  return 0
end function

private function NestMemoFind(byval memo as NestMemoState ptr, byval off as Integer, byref outV as EvalValue, byref outLen as Integer) as Boolean
  dim slot as EvalValue ptr = NestMemoSlot(memo, off, outLen)
  if slot = 0 then return FALSE
  ValueAssignEval(outV, *slot)
  return TRUE
end function

private sub NestMemoStore(byval memo as NestMemoState ptr, byval off as Integer, byval fragLen as Integer, byref v as EvalValue)
  if memo = 0 then exit sub
  dim i as Integer
  for i = 0 to memo->memoCount - 1
    if memo->memoOff(i) = off then
      ValueAssignEval(memo->memoVal(i), v)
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
  ValueAssignEval(memo->memoVal(memo->memoCount), v)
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
  frBase->syntaxCheck = FALSE
  frBase->iifArmSyntaxCheck = gSession.iifArmSyntaxCheck
  frBase->iifNestCharge = gSession.iifNestCharge
  frBase->skipParentMemo = FALSE
end sub

private function NestNewRoot(byref bodyText as String, byval parentWaitOffset as Integer, byval fragLen as Integer) as NestRootFrame ptr
  dim fr as NestRootFrame ptr = new NestRootFrame
  NestInitBase(@fr->hdr, NEST_KIND_ROOT, parentWaitOffset, fragLen)
  '' Unique buffer: trampoline may NUL-punch via StrPtr; must not share userFunctions/caller storage.
  fr->bodyText = left(bodyText, len(bodyText))
  fr->suppressTailHint = FALSE
  fr->captureLambdaCol = FALSE
  fr->params.pCount = 0
  fr->params.paramsBound = FALSE
  fr->memo.memoCount = 0
  return fr
end function

declare function ValidateBuiltinCallArgs(byval fnId as Integer, byref fnName as String, args() as EvalValue) as Boolean
declare function TryDispatchBuiltinCall(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
declare function WrapLogicalNot(byref v as EvalValue) as EvalValue
declare function ApplyOneUnaryPrefixOp(byval op as UByte, byref v as EvalValue) as EvalValue

'' Skip spaces in a UDF body scan. ``i`` is 1-based; returns the next index.
private function UdfBodySkipSpaces(byref body as String, byval i as Integer) as Integer
  dim n as Integer = len(body)
  while i <= n andalso IsParserSpaceChar(asc(mid(body, i, 1)))
    i += 1
  wend
  return i
end function

'' TRUE when ``text`` is exactly one call ``name(...)`` with nothing after it.
private function UdfBodyIsWholeCall(byref text as String, byref nam as String, byref argText as String) as Boolean
  dim n as Integer = len(text)
  dim i as Integer = UdfBodySkipSpaces(text, 1)
  nam = ""
  argText = ""
  if i > n orelse IsIdentStartChar(asc(mid(text, i, 1))) = FALSE then return FALSE
  dim nameStart as Integer = i
  i += 1
  while i <= n andalso IsIdentChar(asc(mid(text, i, 1)))
    i += 1
  wend
  nam = mid(text, nameStart, i - nameStart)
  i = UdfBodySkipSpaces(text, i)
  if i > n orelse asc(mid(text, i, 1)) <> CHAR_LPAREN then return FALSE
  dim openIdx as Integer = i
  dim depth as Integer = 1
  i += 1
  while i <= n andalso depth > 0
    dim ch as Integer = asc(mid(text, i, 1))
    if ch = CHAR_LPAREN then
      depth += 1
    elseif ch = CHAR_RPAREN then
      depth -= 1
    end if
    i += 1
  wend
  if depth <> 0 then return FALSE
  if UdfBodySkipSpaces(text, i) <= n then return FALSE
  argText = mid(text, openIdx + 1, (i - 2) - openIdx)
  return TRUE
end function

'' Peel ``abs(g(x))`` / ``-g(x)`` so a UDF hop stays one soft-cap slot, matching C++.
private function TryPeelUdfTailWraps(byref body as String, byref innerBody as String, wrapUnary() as Integer, wrapName() as String, byref wrapCount as Integer) as Boolean
  dim cur as String = body
  dim nam as String
  dim argText as String
  wrapCount = 0
  innerBody = body
  erase wrapUnary
  erase wrapName
  do
    dim n as Integer = len(cur)
    dim i as Integer = UdfBodySkipSpaces(cur, 1)
    if i > n then return FALSE
    dim ch as Integer = asc(mid(cur, i, 1))
    if ch = CHAR_PLUS orelse ch = CHAR_MINUS orelse ch = CHAR_TILDE orelse ch = CHAR_EXCLAMATION then
      if ch = CHAR_EXCLAMATION andalso i < n andalso asc(mid(cur, i + 1, 1)) = CHAR_EQUALS then return FALSE
      wrapCount += 1
      redim preserve wrapUnary(0 to wrapCount - 1)
      redim preserve wrapName(0 to wrapCount - 1)
      wrapUnary(wrapCount - 1) = ch
      wrapName(wrapCount - 1) = ""
      cur = mid(cur, i + 1)
    elseif lcase(mid(cur, i, 3)) = FB_STR_NOT andalso (i + 3 > n orelse IsIdentChar(asc(mid(cur, i + 3, 1))) = FALSE) then
      wrapCount += 1
      redim preserve wrapUnary(0 to wrapCount - 1)
      redim preserve wrapName(0 to wrapCount - 1)
      wrapUnary(wrapCount - 1) = asc("N")
      wrapName(wrapCount - 1) = ""
      cur = mid(cur, i + 3)
    elseif UdfBodyIsWholeCall(cur, nam, argText) then
      if TryFindBuiltinFunctionId(nam) >= 0 then
        dim commaDepth as Integer = 0
        dim k as Integer
        dim sawComma as Boolean = FALSE
        for k = 1 to len(argText)
          dim ck as Integer = asc(mid(argText, k, 1))
          if ck = CHAR_LPAREN then
            commaDepth += 1
          elseif ck = CHAR_RPAREN then
            commaDepth -= 1
          elseif ck = CHAR_COMMA andalso commaDepth = 0 then
            sawComma = TRUE
          end if
        next k
        if sawComma then return FALSE
        wrapCount += 1
        redim preserve wrapUnary(0 to wrapCount - 1)
        redim preserve wrapName(0 to wrapCount - 1)
        wrapUnary(wrapCount - 1) = 0
        wrapName(wrapCount - 1) = nam
        cur = argText
      else
        if wrapCount <= 0 then return FALSE
        innerBody = cur
        return TRUE
      end if
    else
      return FALSE
    end if
  loop
  return FALSE
end function

private function ApplyUdfTailWraps(wrapUnary() as Integer, wrapName() as String, byval wrapCount as Integer, byref v as EvalValue) as Boolean
  dim wi as Integer
  for wi = wrapCount - 1 to 0 step -1
    if wrapUnary(wi) = 0 then
      dim args(0 to 0) as EvalValue
      args(0) = v
      dim fnName as String = wrapName(wi)
      dim fnId as Integer = TryFindBuiltinFunctionId(fnName)
      if fnId < 0 then return FALSE
      if ValidateBuiltinCallArgs(fnId, fnName, args()) = FALSE then return FALSE
      if ValidateBuiltinCallArity(fnId, fnName, args()) = FALSE then return FALSE
      if TryDispatchBuiltinCall(fnId, fnName, args(), v) = FALSE then return FALSE
      if gSession.parseError then return FALSE
    elseif wrapUnary(wi) = asc("N") then
      v = WrapLogicalNot(v)
      if gSession.parseError then return FALSE
    else
      v = ApplyOneUnaryPrefixOp(wrapUnary(wi), v)
      if gSession.parseError then return FALSE
    end if
  next wi
  return TRUE
end function

private function NestNewUdf(byref bodyText as String, byval parentWaitOffset as Integer) as NestUdfFrame ptr
  dim fr as NestUdfFrame ptr = new NestUdfFrame
  NestInitBase(@fr->hdr, NEST_KIND_UDF, parentWaitOffset, 0)
  '' Own a copy: EXPR may NUL-punch child spans into this buffer; must not share userFunctions storage.
  dim ownedBody as String = left(bodyText, len(bodyText))
  dim innerBody as String = ownedBody
  dim peeledUnary() as Integer
  dim peeledName() as String
  dim peeledCount as Integer = 0
  fr->tailWrapCount = 0
  if TryPeelUdfTailWraps(ownedBody, innerBody, peeledUnary(), peeledName(), peeledCount) then
    fr->bodyText = innerBody
    fr->tailWrapCount = peeledCount
    if peeledCount > 0 then
      redim fr->tailWrapUnary(0 to peeledCount - 1)
      redim fr->tailWrapName(0 to peeledCount - 1)
      dim wi as Integer
      for wi = 0 to peeledCount - 1
        fr->tailWrapUnary(wi) = peeledUnary(wi)
        fr->tailWrapName(wi) = peeledName(wi)
      next wi
    end if
  else
    fr->bodyText = ownedBody
    fr->tailWrapCount = 0
  end if
  fr->pushedUdfName = FALSE
  fr->params.pCount = 0
  fr->params.paramsBound = FALSE
  fr->memo.memoCount = 0
  return fr
end function

private function NestNewLambda(byref bodyText as String, byval parentWaitOffset as Integer) as NestLambdaFrame ptr
  dim fr as NestLambdaFrame ptr = new NestLambdaFrame
  NestInitBase(@fr->hdr, NEST_KIND_LAMBDA, parentWaitOffset, 0)
  '' Own a copy: same NUL-punch isolation rule as NestNewUdf / NestNewRoot.
  fr->bodyText = left(bodyText, len(bodyText))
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
  fr->hoUnknownVarsAtStart = ""
  fr->hoUnknownFuncsAtStart = ""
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
      ValueAssignEval(oldValues(i), variables(vIdx).value)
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

private function NestParamsHaveName(byval params as NestParamsState ptr, byref canon as String) as Boolean
  if params = 0 then return FALSE
  if params->paramsBound = FALSE then return FALSE
  dim i as Integer
  for i = 0 to params->pCount - 1
    if LowerIdentCopyIfNeeded(params->paramNames(i)) = canon then return TRUE
  next i
  return FALSE
end function

private function NestHiddenHasName(byval params as NestParamsState ptr, byref canon as String) as Boolean
  if params = 0 then return FALSE
  dim i as Integer
  for i = 0 to params->hiddenCount - 1
    if LowerIdentCopyIfNeeded(params->hiddenNames(i)) = canon then return TRUE
  next i
  return FALSE
end function

'' Outermost bound frame that saved this name holds the global snapshot.
private function NestFindOutermostBoundParam(byref canon as String, byref outParams as NestParamsState ptr, byref outIdx as Integer) as Boolean
  dim i as Integer
  for i = 0 to nestStack.Depth() - 1
    dim frBase as NestFrameBase ptr = cast(NestFrameBase ptr, nestStack.At(i))
    dim params as NestParamsState ptr = NestParamsOf(frBase)
    if NestParamsHaveName(params, canon) then
      dim p as Integer
      for p = 0 to params->pCount - 1
        if LowerIdentCopyIfNeeded(params->paramNames(p)) = canon then
          outParams = params
          outIdx = p
          return TRUE
        end if
      next p
    end if
  next i
  return FALSE
end function

private sub NestHideOuterCallableParams(byval params as NestParamsState ptr)
  if params = 0 then exit sub
  if params->hiddenBound then return
  params->hiddenCount = 0
  dim i as Integer
  for i = 0 to nestStack.Depth() - 1
    dim frBase as NestFrameBase ptr = cast(NestFrameBase ptr, nestStack.At(i))
    dim outer as NestParamsState ptr = NestParamsOf(frBase)
    if outer <> 0 andalso outer->paramsBound then
      dim p as Integer
      for p = 0 to outer->pCount - 1
        dim canon as String = LowerIdentCopyIfNeeded(outer->paramNames(p))
        if NestHiddenHasName(params, canon) = FALSE then
          dim n as Integer = params->hiddenCount
          if n = 0 then
            redim params->hiddenNames(0 to 0)
            redim params->hiddenExists(0 to 0)
            redim params->hiddenValues(0 to 0)
          else
            redim preserve params->hiddenNames(0 to n)
            redim preserve params->hiddenExists(0 to n)
            redim preserve params->hiddenValues(0 to n)
          end if
          params->hiddenNames(n) = outer->paramNames(p)
          dim vIdx as Integer = FindVariableIndex(canon)
          if vIdx >= 0 then
            params->hiddenExists(n) = TRUE
            ValueAssignEval(params->hiddenValues(n), variables(vIdx).value)
          else
            params->hiddenExists(n) = FALSE
          end if
          dim outerParams as NestParamsState ptr = 0
          dim outerIdx as Integer = 0
          if NestFindOutermostBoundParam(canon, outerParams, outerIdx) then
            if outerParams->oldExists(outerIdx) then
              SetVariable(canon, outerParams->oldValues(outerIdx))
            else
              dim vx as Integer = FindVariableIndex(canon)
              if vx >= 0 then RemoveVariableAtIndex(vx)
            end if
          end if
          params->hiddenCount = n + 1
        end if
      next p
    end if
  next i
  params->hiddenBound = TRUE
end sub

private sub NestRestoreHiddenOuterParams(byval params as NestParamsState ptr)
  if params = 0 then exit sub
  if params->hiddenBound = FALSE then return
  dim i as Integer
  for i = 0 to params->hiddenCount - 1
    if params->hiddenExists(i) then
      SetVariable(params->hiddenNames(i), params->hiddenValues(i))
    else
      dim vx as Integer = FindVariableIndex(params->hiddenNames(i))
      if vx >= 0 then RemoveVariableAtIndex(vx)
    end if
  next i
  params->hiddenBound = FALSE
  params->hiddenCount = 0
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
  if params->paramsBound then
    UnbindParamsShadow(params->paramNames(), 0, params->pCount, params->oldExists(), params->oldValues())
    params->paramsBound = FALSE
  end if
  NestRestoreHiddenOuterParams(params)
end sub

private sub NestBindFrameParams(byval frBase as NestFrameBase ptr)
  if frBase <> 0 then
    if frBase->kind = NEST_KIND_UDF orelse frBase->kind = NEST_KIND_ROOT then
      NestHideOuterCallableParams(NestParamsOf(frBase))
    end if
  end if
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
  NestClearCallWaitOffsets()
end sub

'' Pop a finished HO_CONT, memo its result into the parent (or leave as outResult if stack empty).
private function NestFinishHoAndMemo(byval fr as NestHoContFrame ptr, byref outResult as EvalValue) as Boolean
  ValueAssignEval(outResult, fr->hoFinal)
  dim hoWait as Integer = fr->hdr.parentWaitOffset
  dim hoLen as Integer = fr->hdr.fragLen
  nestStack.Pop()
  NestDisposeFrame(@fr->hdr)
  if nestStack.Depth() > 0 then
    NestMemoStore(NestMemoOf(NestTopBase()), hoWait, hoLen, outResult)
    return TRUE
  end if
  return FALSE
end function

private sub NestSignalYield()
  '' Yield is control flow, not a parse failure. Callers unwind via NestParseStopped().
  gSession.nestYield = TRUE
end sub

private sub NestFillParamsState(byval params as NestParamsState ptr, paramNames() as string, byval paramBase as Integer, args() as EvalValue, byval argBase as Integer, byval pCount as Integer)
  params->pCount = pCount
  params->hiddenBound = FALSE
  params->hiddenCount = 0
  if pCount <= 0 then exit sub
  redim params->paramNames(0 to pCount - 1)
  redim params->args(0 to pCount - 1)
  dim i as Integer
  for i = 0 to pCount - 1
    params->paramNames(i) = paramNames(paramBase + i)
    ValueAssignEval(params->args(i), args(argBase + i))
  next i
end sub

'' Shared tail for UDF/lambda nest push: depth++, stack push, yield.
private function NestPushBoundCommon(byval hdr as NestFrameBase ptr) as Boolean
  gSession.boundEvalDepth += 1
  NestPushCounted(hdr)
  NestSignalYield()
  return TRUE
end function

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
  return NestPushBoundCommon(@fr->hdr)
end function

'' Push NEST_KIND_LAMBDA with suppress/capture flags. Increments gSession.boundEvalDepth and yields.
private function NestPushLambdaFrame(byref bodyText as String, paramNames() as string, byval paramBase as Integer, args() as EvalValue, byval argBase as Integer, byval pCount as Integer, byval waitOff as Integer, byval suppressTailHint as Boolean, byval captureLambdaCol as Boolean) as Boolean
  dim lamErr as String = "lambda"
  if NestCheckEvalDepth(lamErr) = FALSE then return FALSE
  dim fr as NestLambdaFrame ptr = NestNewLambda(bodyText, waitOff)
  fr->suppressTailHint = suppressTailHint
  fr->captureLambdaCol = captureLambdaCol
  NestFillParamsState(@fr->params, paramNames(), paramBase, args(), argBase, pCount)
  return NestPushBoundCommon(@fr->hdr)
end function

'' Push NEST_KIND_EXPR as a flyweight span into an ancestor owned buffer (no string copy).
private function NestTryPushExprSpan(byval startPtr as ZString ptr, byval waitOff as Integer, byval fragLen as Integer, byref detail as String) as Boolean
  if NestCheckNestSlots(detail) = FALSE then return FALSE
  dim fr as NestExprFrame ptr = NestNewExpr(startPtr, waitOff, fragLen)
  fr->hdr.syntaxCheck = (gSession.syntaxCheckDepth > 0)
  NestPushCounted(@fr->hdr)
  NestSignalYield()
  return TRUE
end function

'' Bracket-scan one expression span at depth 0 until ',', ')', ']', or NUL.
'' Slice bounds also stop at a depth-0 ':' so ``r[min(1,2):]`` does not swallow the colon.
'' Advances gSession.pStream; no alloc.
private sub NestAdvanceExprSpan(byref fragLen as Integer, byref sawNest as Boolean, byval stopAtSliceColon as Boolean = FALSE)
  fragLen = 0
  sawNest = FALSE
  dim startPtr as ZString ptr = gSession.pStream
  if StreamPtrIsNullOrBeforeExpr(startPtr) then exit sub
  dim inRoot as Boolean = FALSE
  dim rootEnd as ZString ptr = 0
  if gSession.rootEvalStart <> 0 andalso gSession.rootEvalLen >= 0 then
    rootEnd = gSession.rootEvalStart + gSession.rootEvalLen
    if startPtr >= gSession.rootEvalStart andalso startPtr <= rootEnd then inRoot = TRUE
  end if
  dim depth as Integer = 0
  do while gSession.pStream <> 0 andalso (inRoot = FALSE orelse gSession.pStream <= rootEnd) andalso gSession.pStream[0] <> CHAR_NUL
    dim c as UByte = gSession.pStream[0]
    if c = CHAR_LPAREN orelse c = CHAR_LBRACKET then
      depth += 1
      sawNest = TRUE
    elseif c = CHAR_RPAREN orelse c = CHAR_RBRACKET then
      if depth = 0 then exit do
      depth -= 1
    elseif c = CHAR_COMMA andalso depth = 0 then
      exit do
    elseif stopAtSliceColon andalso c = CHAR_COLON andalso depth = 0 then
      exit do
    end if
    gSession.pStream += 1
  loop
  if gSession.pStream = 0 orelse gSession.pStream < startPtr then
    gSession.pStream = startPtr
    fragLen = 0
    sawNest = FALSE
    exit sub
  end if
  if inRoot andalso gSession.pStream > rootEnd then
    gSession.pStream = rootEnd
  end if
  fragLen = CInt(gSession.pStream - startPtr)
end sub

'' Nested-expression gateway. On yield, returns a dummy EvalValue; the trampoline
'' memo/reparse supplies the real child result. Call only from parse sites that
'' the trampoline restarts. Yield-off remains for idle / yield-disabled spans and
'' charges nestEvalSlotCount so those nested spans still hit the soft-cap.
private function NestEvalEx(byval stopAtSliceColon as Boolean) as EvalValue
  dim outV as EvalValue
  ValueSetSmInt(outV, 0)

  if NestCanYield() then
    dim frBase as NestFrameBase ptr = NestTopBase()
    dim off as Integer = CInt(gSession.pStream - gSession.exprStart)
    dim memoLen as Integer = 0
    dim memoSlot as EvalValue ptr = NestMemoSlot(NestMemoOf(frBase), off, memoLen)
    if memoSlot <> 0 then
      gSession.pStream = gSession.exprStart + off + memoLen
      ValueAssignEval(outV, *memoSlot)
      return outV
    end if
    dim fragLen as Integer = 0
    dim startPtr as ZString ptr = gSession.pStream
    dim needsNest as Boolean = FALSE
    NestAdvanceExprSpan(fragLen, needsNest, stopAtSliceColon)
    if startPtr = 0 then
      return NestParseFrameBody()
    end if
    if needsNest = FALSE then
      gSession.pStream = startPtr
      return NestParseFrameBody()
    end if
    dim detail as String = ""
    if NestTryPushExprSpan(startPtr, off, fragLen, detail) = FALSE then
      return outV
    end if
    return outV
  end if

  '' Yield-off: recursive parse with soft-cap slot charge for nested structure.
  dim fragLenOff as Integer = 0
  dim startOff as ZString ptr = gSession.pStream
  dim needsNestOff as Boolean = FALSE
  NestAdvanceExprSpan(fragLenOff, needsNestOff, stopAtSliceColon)
  if startOff <> 0 then gSession.pStream = startOff
  if needsNestOff = FALSE then return NestParseFrameBody()
  dim detailOff as String = ""
  if NestCheckNestSlots(detailOff) = FALSE then return outV
  gSession.nestEvalSlotCount += 1
  outV = NestParseFrameBody()
  if gSession.nestEvalSlotCount > 0 then gSession.nestEvalSlotCount -= 1
  return outV
end function

private function NestEval() as EvalValue
  return NestEvalEx(FALSE)
end function

private function NestEvalSliceBound() as EvalValue
  return NestEvalEx(TRUE)
end function

'' Restore an EXPR flyweight temp-NUL punch into an ancestor buffer.
'' NestClearStack must never run while a punch is live (it does not restore bytes).
private sub NestRestoreExprTermPunch(byval exprTermPtr as ZString ptr, byval exprSavedTerm as UByte)
  if exprTermPtr <> 0 then exprTermPtr[0] = exprSavedTerm
end sub

'' Drop frames above stopDepth without touching a live parent trampoline.
private sub NestDisposeAbove(byval stopDepth as Integer)
  do while nestStack.Depth() > stopDepth
    dim frBase as NestFrameBase ptr = NestTopBase()
    nestStack.Pop()
    NestDisposeFrame(frBase)
  loop
end sub

private function NestRunTrampolineAt(byval stopDepth as Integer, byref outV as EvalValue) as Boolean
  dim savedStream as ZString ptr = gSession.pStream
  dim savedExprStart as ZString ptr = gSession.exprStart
  dim savedParseError as Boolean = gSession.parseError
  dim savedWasPercentage as Boolean = gSession.wasPercentage
  dim savedBaseCol as Integer = gSession.errorBaseCol
  dim savedRootLoc as Boolean = gSession.rootErrorLocationEnabled
  dim savedSuppress as Boolean = gSession.suppressBareFunctionTailHint
  dim savedRootStart as ZString ptr = gSession.rootEvalStart
  dim savedRootLen as Integer = gSession.rootEvalLen
  dim savedAllowYield as Boolean = gSession.nestAllowYield
  dim nested as Boolean = (stopDepth > 0)

  dim savedDriveKind as Integer = gSession.nestDriveKind
  if nested = FALSE andalso gSession.nestDriveKind = NEST_DRIVE_IDLE then gSession.nestDriveKind = NEST_DRIVE_EVAL
  dim evalError as Boolean = FALSE
  dim result as EvalValue
  ValueSetSmInt(result, 0)

  do while nestStack.Depth() > stopDepth
    dim frBase as NestFrameBase ptr = NestTopBase()
    gSession.nestYield = FALSE
    gSession.parseError = FALSE
    '' Each frame reparse is a fresh pass; drop wait-offsets left by a prior yield restart.
    NestClearCallWaitOffsets()
    if smBoundEvalDepthMaxOverride > 0 andalso NestAssertEvalSlotCountMatchesStack() = FALSE then
      SetParseErrorById(PARSE_ERR_INTERNAL_EVAL_ERROR)
      evalError = TRUE
      if nested then NestDisposeAbove(stopDepth) else NestClearStack()
      exit do
    end if

    '' sortby/filter continuation: drive next element or finalize; no body parse.
    if frBase->kind = NEST_KIND_HO_CONT then
      dim hoFr as NestHoContFrame ptr = cast(NestHoContFrame ptr, frBase)
      if NestHoDrive(hoFr) = FALSE then
        RemapParseErrorToUnaryFuncColumn(hoFr->hoFnArg)
        evalError = TRUE
        if nested then NestDisposeAbove(stopDepth) else NestClearStack()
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
      gSession.rootEvalStart = gSession.pStream
      gSession.rootEvalLen = len(rf->bodyText)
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
    elseif frBase->kind = NEST_KIND_EXPR andalso gSession.rootEvalStart <> 0 andalso gSession.exprStart <> 0 then
      '' Flyweight span of the ROOT buffer: keep the root column instead of dropping ``at col``.
      if gSession.exprStart >= gSession.rootEvalStart andalso _
         gSession.exprStart <= gSession.rootEvalStart + gSession.rootEvalLen then
        gSession.errorBaseCol = savedBaseCol + CInt(gSession.exprStart - gSession.rootEvalStart)
        gSession.rootErrorLocationEnabled = TRUE
      else
        gSession.errorBaseCol = 1
        gSession.rootErrorLocationEnabled = FALSE
      end if
    else
      gSession.errorBaseCol = 1
      gSession.rootErrorLocationEnabled = FALSE
    end if
    gSession.wasPercentage = FALSE
    if suppressTail then gSession.suppressBareFunctionTailHint = TRUE
    gSession.nestAllowYield = TRUE
    NestApplyFrameSyntaxCheck(frBase)
    '' ROOT is the first materialization of user text: keep inline lambda syntax checks.
    '' Nested UDF/lambda/EXPR bodies reparse stored text already validated once.
    dim savedInlineSyn as Boolean = gSession.inlineLambdaSyntaxCheck
    '' Syntax-check EXPR spans are first materialization of an unselected iif arm:
    '' keep inline-lambda body checks. Other nested frames reparse already validated text.
    if frBase->kind <> NEST_KIND_ROOT andalso frBase->syntaxCheck = FALSE then gSession.inlineLambdaSyntaxCheck = FALSE
    dim bodyOut as EvalValue = NestParseFrameBody()
    gSession.inlineLambdaSyntaxCheck = savedInlineSyn
    gSession.nestAllowYield = FALSE
    if suppressTail then gSession.suppressBareFunctionTailHint = savedSuppress

    if gSession.nestYield then
      '' Restore ancestor byte before switching to the child frame.
      NestRestoreExprTermPunch(exprTermPtr, exprSavedTerm)
      '' Keep this frame's param bindings visible to EXPR children; a child UDF/lambda
      '' shadows via NestBindFrameParams and restores on its own unbind.
      continue do
    end if

    SkipSpaces()
    if NestParseStopped() = FALSE andalso gSession.pStream[0] = CHAR_SEMICOLON then
      gSession.pStream += 1
      SkipSpaces()
    end if
    if NestParseStopped() = FALSE andalso gSession.pStream[0] <> CHAR_NUL then
      if frBase->kind = NEST_KIND_ROOT andalso gSession.nestDriveKind <> NEST_DRIVE_SYNTAX then
        if gSession.pStream[0] = CHAR_COMMA then
          SetParseErrorById(PARSE_ERR_UNEXPECTED_COMMA)
        elseif gSession.pStream[0] = CHAR_RPAREN then
          SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN_AFTER_EXPRESSION)
        else
          SetMismatchedBracketBraceOrUnexpectedToken(asc(gSession.pStream[0]))
        end if
      else
        SetLeftoverAfterExpressionError()
      end if
    end if
    '' Restore before pop/clear so ancestor text stays intact for siblings / re-calls.
    NestRestoreExprTermPunch(exprTermPtr, exprSavedTerm)
    dim bodyErr as Boolean = gSession.parseError
    if bodyErr = FALSE andalso frBase->kind = NEST_KIND_UDF then
      dim ufWrap as NestUdfFrame ptr = cast(NestUdfFrame ptr, frBase)
      if ufWrap->tailWrapCount > 0 then
        if ApplyUdfTailWraps(ufWrap->tailWrapUnary(), ufWrap->tailWrapName(), ufWrap->tailWrapCount, bodyOut) = FALSE then
          bodyErr = TRUE
          gSession.parseError = TRUE
        end if
      end if
    end if
    if captureLamCol then
      if bodyErr then
        gSession.unaryLambdaEvalBodyErrorCol = CurrentParseErrorColumn()
      else
        gSession.unaryLambdaEvalBodyErrorCol = 0
      end if
    end if

    dim waitOff as Integer = frBase->parentWaitOffset
    dim fragLen as Integer = frBase->fragLen
    dim skipMemo as Boolean = frBase->skipParentMemo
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
      if nested then NestDisposeAbove(stopDepth) else NestClearStack()
      exit do
    end if

    ValueAssignEval(result, bodyOut)
    if nestStack.Depth() > stopDepth then
      if skipMemo = FALSE then
        dim parent as NestFrameBase ptr = NestTopBase()
        if parent->kind = NEST_KIND_HO_CONT then
          dim parentHo as NestHoContFrame ptr = cast(NestHoContFrame ptr, parent)
          if NestHoAcceptChild(parentHo, result) = FALSE then
            RemapParseErrorToUnaryFuncColumn(parentHo->hoFnArg)
            evalError = TRUE
            if nested then NestDisposeAbove(stopDepth) else NestClearStack()
            exit do
          end if
          if parentHo->hoFinished then
            if NestFinishHoAndMemo(parentHo, result) = FALSE then exit do
          end if
        else
          NestMemoStore(NestMemoOf(parent), waitOff, fragLen, result)
        end if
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
  gSession.rootEvalStart = savedRootStart
  gSession.rootEvalLen = savedRootLen
  gSession.nestAllowYield = savedAllowYield
  gSession.nestDriveKind = savedDriveKind
  gSession.nestYield = FALSE
  if evalError then
    gSession.parseError = TRUE
  else
    gSession.parseError = savedParseError
    ValueAssignEval(outV, result)
  end if
  return evalError
end function

private function NestRunTrampoline(byref outV as EvalValue) as Boolean
  return NestRunTrampolineAt(0, outV)
end function

'' Heap-parse a UDF/lambda body syntax check while a parent trampoline is live.
private function NestDriveOwnedSyntaxBody(byref body as String, byref outV as EvalValue) as Boolean
  if NestDepth() <= 0 then return NestRun(body, outV)
  dim stopDepth as Integer = NestDepth()
  dim fr as NestRootFrame ptr = NestNewRoot(body, 0, len(body))
  fr->hdr.syntaxCheck = TRUE
  fr->hdr.skipParentMemo = TRUE
  '' Capture the body-local column before the nested trampoline restores the parent cursor.
  fr->captureLambdaCol = TRUE
  NestPushCounted(@fr->hdr)
  return NestRunTrampolineAt(stopDepth, outV)
end function

'' Bound ROOT trampoline: params + optional suppress/capture flags (UDF/lambda idle entry).
private function NestRunBound(byref bodyText as String, paramNames() as string, byval paramBase as Integer, args() as EvalValue, byval argBase as Integer, byval pCount as Integer, byval suppressTailHint as Boolean, byval captureLambdaCol as Boolean, byref outV as EvalValue) as Boolean
  '' Fresh ROOT only: never NestClearStack under a live trampoline (SYNTAX idle NestRun is OK).
  if NestDepth() > 0 then
    SetParseErrorById(PARSE_ERR_INTERNAL_EVAL_ERROR)
    return TRUE
  end if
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

'' Run the already-skipped tail of exprInput. Reuse the owned buffer when the tail
'' starts at offset 0; otherwise copy only the remaining suffix. Pointers must stay
'' inside [StrPtr(exprInput), StrPtr(exprInput) + Len(exprInput)].
private function NestRunOwnedExprTail(byref exprInput as String, byref outV as EvalValue) as Boolean
  dim n as Integer = Len(exprInput)
  dim p0 as ZString ptr = StrPtr(exprInput)
  if p0 = 0 orelse n <= 0 then
    dim emptyBody as String = ""
    return NestRun(emptyBody, outV)
  end if
  if gSession.pStream = 0 then
    gSession.pStream = NestStableEmptyZString()
  end if
  dim pEnd as ZString ptr = p0 + n
  if gSession.pStream < p0 orelse gSession.pStream > pEnd then
    return NestRun(exprInput, outV)
  end if
  dim bodyOff as Integer = CInt(gSession.pStream - p0)
  if bodyOff <= 0 then
    return NestRun(exprInput, outV)
  end if
  if bodyOff >= n then
    dim emptyTail as String = ""
    return NestRun(emptyTail, outV)
  end if
  dim bodyText as String = Mid(exprInput, bodyOff + 1)
  return NestRun(bodyText, outV)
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

  dim pCount as Integer = CountedStringArrayLen(userFunctions(idx).params())
  dim aCount as Integer = EvalArgCount(args())
  if NestCheckEvalDepth(fnName) = FALSE then return TRUE
  if pCount <> aCount then
    SetExactArgCountError(fnName, pCount, aCount)
    return TRUE
  end if

  dim lowNm as String = LowerIdentCopyIfNeeded(fnName)
  if UdfRecursionNameBlocked(fnName, lowNm) then return TRUE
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
  dim idleBody as String = userFunctions(idx).expr
  dim idleInner as String = idleBody
  dim idleWrapUnary() as Integer
  dim idleWrapName() as String
  dim idleWrapCount as Integer = 0
  if TryPeelUdfTailWraps(idleBody, idleInner, idleWrapUnary(), idleWrapName(), idleWrapCount) = FALSE then
    idleInner = idleBody
    idleWrapCount = 0
  end if
  gSession.udfCallStack(gSession.udfCallStackSp) = lowNm
  gSession.udfCallStackSp += 1
  gSession.boundEvalDepth += 1
  dim evalError as Boolean = EvaluateBoundBody(userFunctions(idx).params(), 0, args(), 0, pCount, idleInner, FALSE, FALSE, outV)
  if evalError = FALSE andalso idleWrapCount > 0 then
    if ApplyUdfTailWraps(idleWrapUnary(), idleWrapName(), idleWrapCount, outV) = FALSE then evalError = TRUE
  end if
  gSession.boundEvalDepth -= 1
  gSession.udfCallStackSp -= 1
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

private const MAP_UNARY_KIND_BUILTIN as Integer = 1
private const MAP_UNARY_KIND_CLAMP as Integer = 2
private const MAP_UNARY_KIND_TIME as Integer = 3
private const MAP_UNARY_KIND_FACTORIAL as Integer = 4

private type MapUnaryCtx
  mapKind as Integer
  fnId as Integer
  minSv as ScalarValue
  maxSv as ScalarValue
  fnName as String
end type

declare function MapUnaryOverValue(byref ctx as MapUnaryCtx, byref inV as EvalValue, byref outV as EvalValue) as Boolean

private sub MapUnaryCtxInit(byref ctx as MapUnaryCtx, byval mapKind as Integer, byval fnId as Integer)
  ctx.mapKind = mapKind
  ctx.fnId = fnId
  ctx.fnName = ""
end sub

private function MapClampOverValue(byref valueV as EvalValue, byref minSv as ScalarValue, byref maxSv as ScalarValue, byref outV as EvalValue) as Boolean
  dim ctx as MapUnaryCtx
  MapUnaryCtxInit(ctx, MAP_UNARY_KIND_CLAMP, 0)
  ctx.minSv = minSv
  ctx.maxSv = maxSv
  return MapUnaryOverValue(ctx, valueV, outV)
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
  return SmCInt(GcdSmUInt(UIntMagnitudeOfSmInt(a), UIntMagnitudeOfSmInt(b)))
end function

private sub ScalarClearCartesianRenderExact(byref sv as ScalarValue)
  sv.flags = sv.flags and not (SVF_RENDER_RATIONAL or SVF_IMAG_RENDER_RATIONAL)
  ScalarSetExactSmUIntValid(sv, FALSE)
  ScalarSetImagExactSmUIntValid(sv, FALSE)
end sub

private sub ScalarApplyExactSmIntPart(byref sv as ScalarValue, byval imagPart as Boolean, byval n as SmInt)
  if imagPart then
    if n = SM_INT_MIN then
      sv.imag = SM_FLOAT_SMINT_MIN
    else
      sv.imag = SmCFloat(n)
    end if
    ScalarSyncImagExactSmIntWithSmUIntMirror(sv, n)
    sv.flags = sv.flags and not SVF_IMAG_RENDER_RATIONAL
  else
    if n = SM_INT_MIN then
      sv.scalar = SM_FLOAT_SMINT_MIN
    else
      sv.scalar = SmCFloat(n)
    end if
    sv.scalarStorageKind = SSK_SMINT
    ScalarSyncExactSmIntWithSmUIntMirror(sv, n)
    sv.flags = sv.flags and not SVF_RENDER_RATIONAL
  end if
end sub

private sub ReduceSignedRational(byref n as SmInt, byref d as SmUInt)
  dim nMag as SmUInt = UIntMagnitudeOfSmInt(n)
  dim g as SmUInt = GcdSmUInt(nMag, d)
  if g > SmCUInt(1) then
    d = d \ g
    dim reducedMag as SmUInt = nMag \ g
    if n < 0 then
      if reducedMag = SM_INT_MIN_MAG then
        n = SM_INT_MIN
      else
        n = -SmCInt(reducedMag)
      end if
    else
      n = SmCInt(reducedMag)
    end if
  end if
end sub

private sub ScalarApplyReducedRationalPart(byref sv as ScalarValue, byval imagPart as Boolean, byval num as SmInt, byval den as SmUInt)
  dim n as SmInt = num
  dim d as SmUInt = den
  ReduceSignedRational(n, d)
  if imagPart then
    if d = SmCUInt(1) then
      if n = SM_INT_MIN then
        sv.imag = SM_FLOAT_SMINT_MIN
      else
        sv.imag = SmCFloat(n)
      end if
      ScalarSyncImagExactSmIntWithSmUIntMirror(sv, n)
      sv.flags = sv.flags and not SVF_IMAG_RENDER_RATIONAL
    else
      sv.imagExactInt = n
      ScalarSetImagExactSmIntValid(sv, TRUE)
      sv.imagExactUInt = d
      ScalarSetImagExactSmUIntValid(sv, TRUE)
      sv.flags = sv.flags or SVF_IMAG_RENDER_RATIONAL
    end if
  else
    if d = SmCUInt(1) then
      if n = SM_INT_MIN then
        sv.scalar = SM_FLOAT_SMINT_MIN
      else
        sv.scalar = SmCFloat(n)
      end if
      sv.scalarStorageKind = SSK_SMINT
      ScalarSyncExactSmIntWithSmUIntMirror(sv, n)
      sv.flags = sv.flags and not SVF_RENDER_RATIONAL
    else
      sv.exactInt = n
      ScalarSetExactSmIntValid(sv, TRUE)
      sv.exactUInt = d
      ScalarSetExactSmUIntValid(sv, TRUE)
      sv.flags = sv.flags or SVF_RENDER_RATIONAL
    end if
  end if
end sub

private sub RawCartesianAssignReducedRational(byval num as SmInt, byval den as SmUInt, byref outC as RawCartesianScalar)
  dim n as SmInt = num
  dim d as SmUInt = den
  ReduceSignedRational(n, d)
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

'' preferSmInt: signed gcd/lcm stay signed when the magnitude fits SmInt.
private sub FinishGcdLcmFromMagnitudes(byval aU as SmUInt, byval bU as SmUInt, byval doLcm as Boolean, byval preferSmInt as Boolean, byref outV as EvalValue)
  if aU = SmCUInt(0) andalso bU = SmCUInt(0) then
    ValueSetSmInt(outV, 0)
    exit sub
  end if
  dim mag as SmUInt
  if doLcm = FALSE then
    mag = GcdSmUInt(aU, bU)
  else
    if TryLcmSmUInt(aU, bU, mag) = FALSE then
      dim g as SmUInt = GcdSmUInt(aU, bU)
      ValueSetScalar(outV, SmCFloat(aU \ g) * SmCFloat(bU))
      exit sub
    end if
  end if
  if preferSmInt then
    ValueSetSmUIntPreferSmInt(outV, mag)
  else
    ValueSetSmUInt(outV, mag)
  end if
end sub

'' Returns 0 = ok, 1 = operands not exact integers. gcd(0,0) and lcm(0,0) are 0.
'' An SmUInt lcm that does not fit stays a float success, not an error.
private function TryApplyGcdLcmScalarPair(byref aV as EvalValue, byref bV as EvalValue, byval doLcm as Boolean, byref outV as EvalValue) as Integer
  dim aU as SmUInt, bU as SmUInt
  if TryGetExactNonNegativeSmUIntPair(aV, bV, aU, bU) then
    FinishGcdLcmFromMagnitudes(aU, bU, doLcm, FALSE, outV)
    return 0
  end if
  if aV.kind <> VK_SCALAR orelse bV.kind <> VK_SCALAR then return 1
  dim aNeg as Boolean, bNeg as Boolean
  if TryGetExactSignMagnitudeScalar(aV.scalarValue, aNeg, aU) = FALSE then return 1
  if TryGetExactSignMagnitudeScalar(bV.scalarValue, bNeg, bU) = FALSE then return 1
  FinishGcdLcmFromMagnitudes(aU, bU, doLcm, TRUE, outV)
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
  dim a0 as ULongInt = ai and &hFFFFFFFFull
  dim a1 as ULongInt = ai shr 32
  dim b0 as ULongInt = bi and &hFFFFFFFFull
  dim b1 as ULongInt = bi shr 32
  dim p00 as ULongInt = a0 * b0
  dim p01 as ULongInt = a0 * b1
  dim p10 as ULongInt = a1 * b0
  dim p11 as ULongInt = a1 * b1
  dim midU as ULongInt = (p00 shr 32) + (p01 and &hFFFFFFFFull) + (p10 and &hFFFFFFFFull)
  dim plo as ULongInt = (p00 and &hFFFFFFFFull) or ((midU and &hFFFFFFFFull) shl 32)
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
  dim multipleN as SmFloat
  if TryMultipleQuotient(x, FB_PI_VAL, multipleN) then return 0.0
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
  dim multipleN as SmFloat
  if TryMultipleQuotient(x, FB_PI_VAL, multipleN) then return 0.0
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

declare sub ValueSetTrigSnapMaybeExact(byref outV as EvalValue, byval r as SmFloat)
declare function MapUnaryEvalValueById(byval fnId as Integer, byref inV as EvalValue, byref outV as EvalValue) as Boolean
declare function TryApplyFactorial(byref v as EvalValue, byref outV as EvalValue) as Boolean
declare sub ValueFromTimeMs(byval ms as SmInt, byval fnId as Integer, byref outV as EvalValue)
declare function MapTimeUnitOverArray(byref fnName as String, byref arrV as EvalValue, byval fnId as Integer, byref outV as EvalValue) as Boolean
declare function TryNormalizeUnaryScalarInput(byref inV as EvalValue, byref outScalarV as EvalValue) as Boolean
declare function TryCartFromPolarScalars(byval rMag as SmFloat, byval rAng as SmFloat, byref outV as EvalValue) as Boolean
declare function TryCartFromRealPolarPair(byref rMagSv as ScalarValue, byref rAngSv as ScalarValue, byref fnName as String, byref outV as EvalValue) as Boolean
declare function TryBuiltinPolarCart(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
declare function TryQuotExactSmInt(byval num as SmInt, byval den as SmInt, byref quo as SmInt) as Boolean
declare function TryQuotExactSmUInt(byval num as SmUInt, byval den as SmUInt, byref quo as SmUInt) as Boolean
declare function RelCloseFloat(byval a as SmFloat, byval b as SmFloat) as Boolean
declare function TryRecoverReducedRationalFromFloatAbs(byval absFVal as SmFloat, byref outNum as SmInt, byref outDen as SmInt) as Boolean
declare function TryPassExactAbsFloatFactorGates(byval floatV as SmFloat, byval strictAbsFAboveOne as Boolean) as Boolean
declare function TryGetExactRoundedIntFromFloatResult(byval r as SmFloat, byval boundAbsResultTo2_53 as Boolean, byref outI as SmInt) as Boolean
declare function TryVerifyExactIntFloatOpResidue(byval kind as ScalarExactKind, byval intSigned as SmInt, byval intUnsigned as SmUInt, byval floatV as SmFloat, byval resultSigned as SmInt, byval resultUnsigned as SmUInt, byval isMultiply as Boolean) as Boolean
declare function TryVerifyExactIntFloatOpCrossMultiply(byval kind as ScalarExactKind, byval intSigned as SmInt, byval intUnsigned as SmUInt, byval floatV as SmFloat, byval resultSigned as SmInt, byval resultUnsigned as SmUInt, byval ratA as SmInt, byval ratB as SmInt, byval isMultiply as Boolean) as Boolean
declare function TryPromoteExactIntFromFloatOp(byval kind as ScalarExactKind, byval intSigned as SmInt, byval intUnsigned as SmUInt, byval floatV as SmFloat, byval r as SmFloat, byval isMultiply as Boolean, byref outV as EvalValue) as Boolean
declare function TryNearIntReciprocal(byval floatV as SmFloat, byval bound as SmFloat, byval useAbs as Boolean, byref outRounded as SmFloat) as Boolean
declare function TryApplyExactIntFloatOpFromFloatSide(byval kind as ScalarExactKind, byval isMultiply as Boolean, byval intSigned as SmInt, byval intUnsigned as SmUInt, byval floatV as SmFloat, byval r as SmFloat, byref outV as EvalValue) as Boolean
declare function TryApplyExactIntegerDivisionFromQuotient(byref leftS as ScalarValue, byref rightS as ScalarValue, byval r as SmFloat, byref outV as EvalValue) as Boolean
declare function TryApplyExactIntegerMultiplicationFromProduct(byref leftS as ScalarValue, byref rightS as ScalarValue, byval r as SmFloat, byref outV as EvalValue) as Boolean
declare function TryNegateEvalScalarUnary(byref v as EvalValue, byref outV as EvalValue) as Boolean
declare function FactorialFloatFromInt(byval n as SmInt) as SmFloat
declare function TryApplyExactSmUIntBinaryScalarOp(byval op as UByte, byval lu as SmUInt, byval ru as SmUInt, byref outV as EvalValue) as Boolean
declare function TryApplyCheckedAddSubMulOrSignedSmUIntPromote(byval op as UByte, byval li as SmInt, byval ri as SmInt, byref outV as EvalValue) as Boolean

declare function ArgScalarValueWalkNext(args() as EvalValue, byref argIdx as Integer, byref elemIdx as Integer, byref outV as ScalarValue) as Boolean

#include once "MathParserComplex.bas"

private sub ValueSetTrigSnapMaybeExact(byref outV as EvalValue, byval r as SmFloat)
  if IsNonFiniteValue(r) = FALSE then
    if (r = 0.0) orelse (r = 1.0) orelse (r = -1.0) then
      ValueSetSmInt(outV, SmCInt(r))
      exit sub
    end if
  end if
  ValueSetScalarMaybeExact(outV, r)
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
        ValueSetScalarMaybeExact(outV, asin(x))
      elseif fnId = FUNC_ACOS then
        ValueSetScalarMaybeExact(outV, acos(x))
      else
        ValueSetScalarMaybeExact(outV, atn(x))
      end if
    case USK_HYPERBOLIC_TRIG
      if fnId = FUNC_SINH then
        ValueSetScalarMaybeExact(outV, sinh(x))
      elseif fnId = FUNC_COSH then
        ValueSetScalarMaybeExact(outV, cosh(x))
      else
        ValueSetScalarMaybeExact(outV, tanh(x))
      end if
    case USK_INVERSE_HYPERBOLIC_TRIG
      if fnId = FUNC_ACOSH then
        ValueSetScalarMaybeExact(outV, acosh(x))
      elseif fnId = FUNC_ASINH then
        if abs(x) > SM_LARGE_MAGNITUDE_MIN andalso IsNonFiniteValue(x) = FALSE then
          ValueSetScalarMaybeExact(outV, Sgn(x) * (log(abs(x)) + log(2.0)))
        else
          ValueSetScalarMaybeExact(outV, asinh(x))
        end if
      else
        ValueSetScalarMaybeExact(outV, atanh(x))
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
        ValueSetScalarMaybeExact(outV, x * x)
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

private function ApplyUnaryMapScalar(byref ctx as MapUnaryCtx, byref sv as ScalarValue, byref outV as EvalValue) as Boolean
  select case ctx.mapKind
    case MAP_UNARY_KIND_BUILTIN
      return ApplyUnaryBuiltin(ctx.fnId, sv, outV)
    case MAP_UNARY_KIND_CLAMP
      return ApplyClampScalar(sv, ctx.minSv, ctx.maxSv, outV)
    case MAP_UNARY_KIND_TIME
      if ScalarIsTime(sv) = FALSE then
        SetParseError(ctx.fnName & FB_STR_TIME_EXPECTS_TIME_ARG)
        return FALSE
      end if
      ValueFromTimeMs(TimeTotalMsFromScalarValue(sv), ctx.fnId, outV)
      return TRUE
    case MAP_UNARY_KIND_FACTORIAL
      dim elem as EvalValue
      EvalScalarFromScalarValue(sv, elem)
      return TryApplyFactorial(elem, outV)
  end select
  return FALSE
end function

private function MapUnaryOverValue(byref ctx as MapUnaryCtx, byref inV as EvalValue, byref outV as EvalValue) as Boolean
  if inV.kind = VK_SCALAR then
    return ApplyUnaryMapScalar(ctx, inV.scalarValue, outV)
  end if
  ValueInitArrayLike(outV, lbound(inV.arr), ubound(inV.arr))
  if ubound(inV.arr) < lbound(inV.arr) then return TRUE
  dim i as Integer
  for i = lbound(inV.arr) to ubound(inV.arr)
    dim tmpOut as EvalValue
    if ApplyUnaryMapScalar(ctx, inV.arr(i), tmpOut) = FALSE then return FALSE
    ValueSetArrayElemFromScalar(outV, i, tmpOut)
  next i
  return TRUE
end function

private function MapUnaryEvalValueById(byval fnId as Integer, byref inV as EvalValue, byref outV as EvalValue) as Boolean
  dim ctx as MapUnaryCtx
  MapUnaryCtxInit(ctx, MAP_UNARY_KIND_BUILTIN, fnId)
  return MapUnaryOverValue(ctx, inV, outV)
end function

private sub ValueFromTimeMs(byval ms as SmInt, byval fnId as Integer, byref outV as EvalValue)
  select case fnId
    case FUNC_MILLISECONDS
      ValueSetSmInt(outV, ms)
    case FUNC_SECONDS
      ValueSetScalarMaybeExact(outV, SmCFloat(ms) / 1000.0)
    case FUNC_MINUTES
      ValueSetScalarMaybeExact(outV, SmCFloat(ms) / 60000.0)
    case FUNC_HOURS
      ValueSetScalarMaybeExact(outV, SmCFloat(ms) / 3600000.0)
    case else
      ValueSetScalarMaybeExact(outV, SmCFloat(ms) / 86400000.0)
  end select
end sub

private function MapTimeUnitOverArray(byref fnName as String, byref arrV as EvalValue, byval fnId as Integer, byref outV as EvalValue) as Boolean
  dim ctx as MapUnaryCtx
  MapUnaryCtxInit(ctx, MAP_UNARY_KIND_TIME, fnId)
  ctx.fnName = fnName
  return MapUnaryOverValue(ctx, arrV, outV)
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

'' Shared by cart((r,angle)) and cart(r,angle): both parts must be real scalars.
private function TryCartFromRealPolarPair(byref rMagSv as ScalarValue, byref rAngSv as ScalarValue, byref fnName as String, byref outV as EvalValue) as Boolean
  if ScalarHasNonzeroImaginaryPart(rMagSv) orelse ScalarHasNonzeroImaginaryPart(rAngSv) then
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    return TRUE
  end if
  if TryCartFromPolarScalars(rMagSv.scalar, rAngSv.scalar, outV) = FALSE andalso NestParseStopped() = FALSE then SetNumericErrorInFunction(fnName)
  return TRUE
end function

private function TryBuiltinPolarCart(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if fnId = FUNC_POLAR then
    dim polarIn as EvalValue
    if TryNormalizeUnaryScalarInput(args(0), polarIn) = FALSE then
      SetScalarValuesError(fnName)
      return TRUE
    end if
    if MapUnaryEvalValueById(FUNC_POLAR, polarIn, outV) = FALSE then SetNumericErrorInFunction(fnName)
    return TRUE
  end if
  if fnId <> FUNC_CART then return FALSE

  if ubound(args) = 0 then
    '' Scalar or 1-element array: same unwrap as polar, then cart identity (keep imag).
    '' Do not treat a lone array element as polar magnitude with angle 0 (drops imag).
    dim cartIn as EvalValue
    if TryNormalizeUnaryScalarInput(args(0), cartIn) then
      if ApplyUnaryBuiltin(FUNC_CART, cartIn.scalarValue, outV) = FALSE then SetNumericErrorInFunction(fnName)
      return TRUE
    end if
    if args(0).kind = VK_ARRAY andalso ValueArrayLen(args(0)) = 2 then
      return TryCartFromRealPolarPair(args(0).arr(lbound(args(0).arr)), args(0).arr(lbound(args(0).arr) + 1), fnName, outV)
    end if
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    return TRUE
  elseif ubound(args) = 1 then
    if args(0).kind <> VK_SCALAR orelse args(1).kind <> VK_SCALAR then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
    end if
    return TryCartFromRealPolarPair(args(0).scalarValue, args(1).scalarValue, fnName, outV)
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

'' Unary minus on time, exact SmInt/SmUInt, and complex scalars (avoids float multiply for large magnitudes).
private function TryNegateEvalScalarUnary(byref v as EvalValue, byref outV as EvalValue) as Boolean
  if v.kind <> VK_SCALAR then return FALSE
  if ScalarIsTime(v.scalarValue) then
    dim timeMs as SmInt = TimeTotalMsFromScalarValue(v.scalarValue)
    '' Most-negative millisecond total cannot be negated in SmInt; caller reports overflow.
    if timeMs = SM_INT_MIN then return FALSE
    ValueSetTimeMs(outV, -timeMs)
    return TRUE
  end if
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
  ' A nonzero imag part of sin/cos/tan/sinh/cosh/tanh that is outside the trig
  ' range is a numeric error, the same as the real-only out-of-range path.
  ' Do not evaluate the real part instead.
  if Parser_SupportComplexNumbers andalso ScalarHasNonzeroImaginaryPart(scalarV) andalso IsUnaryTrigFnId(fnId) then
    dim arR as SmFloat
    dim aiR as SmFloat
    ScalarLoadCartesian(scalarV, arR, aiR)
    if IsTrigCartesianInRange(arR, aiR) = FALSE then return FALSE
  end if
  return TryApplyUnaryRealByKind(fnId, scalarV, outV)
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
  '' Ordered strategy (parity with C++): pow-special -> complex -> exact -> float fallback.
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
private const MAP_BINARY_OP_INTEGER_BUILTIN as Integer = 4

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
  if kind = MAP_BINARY_OP_SMINT then
    if RejectSmIntBinaryOperands(leftV, rightV, intOp = OP_BIT_MOD) then
      return APPLY_FAIL
    end if
  end if
  select case kind
    case MAP_BINARY_OP_NUMERIC, MAP_BINARY_OP_SMINT, MAP_BINARY_OP_SCALAR_MATH
      return MapBinaryBroadcastScalarsImpl(FALSE, kind, leftV, rightV, op, intOp, fnId, outV)
  end select
  return APPLY_FAIL
end function

private function TryMapBinaryPair(byval mode as Integer, byref leftS as ScalarValue, byref rightS as ScalarValue, byval op as UByte, byval intOp as OperatorBitNameId, byval fnId as Integer, byref outV as EvalValue) as Integer
  select case mode
    case MAP_BINARY_OP_NUMERIC
      return ApplyStatusFromBoolean(ValueApplyBinaryScalars(leftS, rightS, op, outV))
    case MAP_BINARY_OP_SMINT
      return ValueApplyBinarySmIntScalars(leftS, rightS, intOp, outV)
    case MAP_BINARY_OP_SCALAR_MATH
      return ApplyStatusFromBoolean(ApplyScalarBinaryMathFunctionScalars(leftS, rightS, fnId, outV))
    case MAP_BINARY_OP_INTEGER_BUILTIN
      dim leftV as EvalValue
      dim rightV as EvalValue
      EvalScalarFromScalarValue(leftS, leftV)
      EvalScalarFromScalarValue(rightS, rightV)
      return ApplyIntegerBuiltinPair(fnId, leftV, rightV, outV)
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

private function TryApplyScalarBinaryIntegerBuiltin(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if (fnId <> FUNC_GCD) andalso (fnId <> FUNC_LCM) andalso (fnId <> FUNC_NCR) andalso (fnId <> FUNC_NPR) then return FALSE
  if Parser_SupportComplexNumbers then
    if CallArgsInvolveComplex(args()) then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
    end if
  end if
  dim pairStatus as Integer = MapBinaryBroadcastScalarsImpl(FALSE, MAP_BINARY_OP_INTEGER_BUILTIN, args(0), args(1), 0, OP_BIT_NONE, fnId, outV)
  if pairStatus <> APPLY_OK then
    if EvalValuesHaveMismatchedArrayLengths(args(0), args(1)) then pairStatus = 3
    SetBinaryBuiltinBroadcastFailure(fnName, args(0), args(1), pairStatus)
  end if
  return TRUE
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
        ValueSetScalarMaybeExact(outV, ratio)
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
  return ApplyBinaryEvalPolicy(MAP_BINARY_OP_NUMERIC, leftV, rightV, op, OP_BIT_NONE, -1, outV, FALSE) = APPLY_OK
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
    ValueSetScalarComplexFromFloats(outV, outR, outI)
    return TRUE
  end if
  if fnId = FUNC_ATAN2 then
    if Parser_SupportComplexNumbers andalso (ScalarHasNonzeroImaginaryPart(leftS) orelse ScalarHasNonzeroImaginaryPart(rightS)) then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
    end if
    ValueSetScalarMaybeExact(outV, CalcAtan2(leftS.scalar, rightS.scalar))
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
  return ApplyBinaryEvalPolicy(MAP_BINARY_OP_SCALAR_MATH, leftV, rightV, 0, OP_BIT_NONE, fnId, outV, FALSE) = APPLY_OK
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
  return ApplyBinaryEvalPolicy(MAP_BINARY_OP_SMINT, leftV, rightV, 0, op, -1, outV, FALSE)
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

  dim na as Integer = EvalValueScalarCount(leftV)
  dim nb as Integer = EvalValueScalarCount(rightV)

  dim minLen as Integer = IIf(na < nb, na, nb)
  dim i as Integer
  dim lsv as ScalarValue
  dim rsv as ScalarValue
  dim c as Integer

  for i = 0 to minLen - 1
    EvalValueScalarAt(leftV, i, lsv)
    EvalValueScalarAt(rightV, i, rsv)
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
    if NestParseStopped() = FALSE andalso op = OP_BIT_MOD andalso st = MOD_ERR_RANGE then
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
  if ApplyBinaryEvalPolicy(MAP_BINARY_OP_NUMERIC, leftV, rightV, op, OP_BIT_NONE, -1, outV, TRUE) <> APPLY_OK then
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

private function ArgsContainNonFiniteCartesian(args() as EvalValue) as Boolean
  dim argIdx as Integer = lbound(args)
  dim elemIdx as Integer = -1
  dim sv as ScalarValue
  dim ar as SmFloat, ai as SmFloat
  while ArgScalarValueWalkNext(args(), argIdx, elemIdx, sv)
    ScalarLoadCartesian(sv, ar, ai)
    if IsNonFiniteValue(ar) then return TRUE
    if Parser_SupportComplexNumbers andalso IsNonFiniteValue(ai) then return TRUE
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
      if FormatRadixScalar(ar, 16, tmpRe, TRUE) = FALSE then return FALSE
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
    ' fact(inf) with complex support is Gamma, which returns nan. A finite non-integer still fails here.
    if fnId = FUNC_FACT then
      if Parser_SupportComplexNumbers andalso ArgsContainNonFinite(args()) then return TRUE
    end if
    return ValidateIntegerRepresentableArgs(args(), fnName, FALSE)
  end if
  if HasBuiltinFlag(fnId, BUILTIN_FLAG_NON_CALCULATING) then
    return TRUE
  end if
  if HasBuiltinFlag(fnId, BUILTIN_FLAG_FINITE_REQUIRED) andalso ArgsContainNonFiniteCartesian(args()) then
    SetNumericErrorInFunction(fnName)
    return FALSE
  end if
  return TRUE
end function

private function IsPercentageTail() as Boolean
  dim p as ZString ptr = gSession.pStream
  if p = 0 then p = NestStableEmptyZString()
  while IsParserSpaceChar(asc(p[0]))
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
declare sub SetFilterOrSortbyExpects(byref fnLower as String, byref expectsOne as String, byref expectsUnary as String)
declare function TryParseUnaryFunctionRef(byref outV as EvalValue, byref expectsOne as String, byref expectsUnary as String) as Boolean
declare function TryBuiltinFilter(byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
declare function TryEvaluateStatementCore(byref exprInput as String, byref result as SmFloat, byref resultText as String, byref isArray as Boolean, byval suppressTailHint as Boolean, byval needResultText as Boolean) as Boolean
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
  redim args(0 to expandedCount - 1)
  dim i as Integer
  for i = 0 to expandedCount - 1
    args(i) = expandedArgs(i)
  next i
end sub

private function CallArgExpandedCount(byref arg as EvalValue, byref known as Boolean) as Integer
  known = TRUE
  '' A plain value stays one argument even when its shape is still unknown.
  if arg.expandArgs = FALSE then return 1
  if arg.expandCountUnknown then
    known = FALSE
    return 1
  end if
  if arg.kind = VK_ARRAY then
    dim n as Integer = ValueArrayLen(arg)
    '' Empty unpack arrays stay one call argument.
    if n <= 0 then return 1
    return n
  end if
  return 1
end function

private function TryKnownExpandedCallArgCount(args() as EvalValue, byval argsCount as Integer, byref expandedCount as Integer) as Boolean
  expandedCount = 0
  if argsCount <= 0 then return TRUE
  dim i as Integer
  dim known as Boolean
  for i = 0 to argsCount - 1
    expandedCount += CallArgExpandedCount(args(i), known)
    if known = FALSE then return FALSE
  next i
  return TRUE
end function

private sub ValueApplyUnpack(args() as EvalValue, byref outV as EvalValue)
  dim vals() as ScalarValue
  dim c as Integer
  dim i as Integer
  dim countUnknown as Boolean = FALSE
  if ubound(args) >= 0 then
    for i = lbound(args) to ubound(args)
      if args(i).expandCountUnknown then countUnknown = TRUE
    next i
  end if
  if countUnknown then
    ValueSetSmInt(outV, 0)
    outV.expandArgs = TRUE
    outV.expandCountUnknown = TRUE
    exit sub
  end if
  if ubound(args) = 0 then
    if args(0).kind = VK_ARRAY andalso ValueArrayLen(args(0)) = 1 then
      EvalScalarFromScalarValue(args(0).arr(lbound(args(0).arr)), outV)
    else
      outV = args(0)
    end if
  else
    c = CollectArgsAsScalarValues(args(), vals())
    if c <= 0 then
      ValueInitArrayLike(outV, 0, -1)
    elseif c = 1 then
      EvalScalarFromScalarValue(vals(0), outV)
    else
      ValueSetArrayFromScalarValues(outV, vals())
    end if
  end if
  outV.expandArgs = TRUE
end sub

private function TryUnwrapSingleExpandArg(byref valueV as EvalValue, byref fnName as String) as Boolean
  if valueV.expandArgs = FALSE then return TRUE
  dim nItems as Integer = 1
  if valueV.kind = VK_ARRAY then nItems = ValueArrayLen(valueV)
  if nItems <> 1 then
    SetExactArgCountError(fnName, 2, nItems + 1)
    return FALSE
  end if
  if valueV.kind = VK_ARRAY then
    dim elemV as EvalValue
    ValueGetArrayElemAsScalar(valueV, lbound(valueV.arr), elemV)
    valueV = elemV
  end if
  return TRUE
end function

'' TRUE when a sole iif argument can be unpack-formed, so the argument must be evaluated.
private function IifSoleArgMayYieldExpandArgs() as Boolean
  SkipSpaces()
  if gSession.pStream = 0 then return FALSE
  dim ch as UByte = gSession.pStream[0]
  if IsNumericLiteralStartChar(ch) then return FALSE
  if ch = CHAR_PLUS orelse ch = CHAR_MINUS orelse ch = CHAR_TILDE orelse ch = CHAR_EXCLAMATION then return FALSE
  if ch = CHAR_LPAREN then
    dim openPtr as ZString ptr = gSession.pStream
    dim depth as Integer = 0
    dim sawComma as Boolean = FALSE
    do
      ch = gSession.pStream[0]
      if ch = CHAR_NUL then exit do
      if ch = CHAR_LPAREN then
        depth += 1
      elseif ch = CHAR_RPAREN then
        depth -= 1
        if depth = 0 then exit do
      elseif ch = CHAR_COMMA andalso depth = 1 then
        sawComma = TRUE
      end if
      gSession.pStream += 1
    loop
    if sawComma then return FALSE
    dim afterGroup as ZString ptr = gSession.pStream
    gSession.pStream = openPtr + 1
    dim innerYield as Boolean = IifSoleArgMayYieldExpandArgs()
    gSession.pStream = afterGroup
    return innerYield
  end if
  if IsIdentStartChar(ch) then
    dim nam as String = ConsumeIdentTokenFromStream()
    SkipSpaces()
    if gSession.pStream[0] = CHAR_LPAREN then
      if IdentEqualsNoCase(nam, FB_STR_UNPACK) then return TRUE
      if IdentEqualsNoCase(nam, FB_STR_IIF) then return TRUE
      if TryFindBuiltinFunctionId(nam) >= 0 then return FALSE
      return TRUE
    end if
    dim dummy as EvalValue
    if TryGetConstant(nam, dummy) then return FALSE
    return TRUE
  end if
  return TRUE
end function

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
  ValueAssignEval(args(argsCount), value)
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
    if NestParseStopped() then return FALSE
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
  dim pCount as Integer = CountedStringArrayLen(userFunctions(idx).params())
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

private sub CopyStreamSpanToString(byval startP as ZString ptr, byval endP as ZString ptr, byref dst as String)
  dim n as Integer = endP - startP
  if n <= 0 then
    dst = ""
    exit sub
  end if
  dst = Space(n)
  memcpy(StrPtr(dst), startP, n)
end sub

private function LambdaBodyTake(byref body as string, byval stopMode as Integer, byval lambdaArgStart as ZString ptr) as Boolean
  body = ""
  dim startP as ZString ptr = gSession.pStream
  dim g as Integer = 0
  while gSession.pStream[0] <> CHAR_NUL
    dim cu as UByte = gSession.pStream[0]
    if g = 0 then
      select case stopMode
      case LAMBDA_BODY_UNTIL_RPAREN
        if cu = CHAR_RPAREN then
          CopyStreamSpanToString(startP, gSession.pStream, body)
          return TRUE
        end if
      case LAMBDA_BODY_UNTIL_ARG_DELIM
        if (cu = CHAR_COMMA orelse cu = CHAR_RPAREN) andalso lambdaArgStart <> 0 then
          if NetRoundParenDepthBetween(lambdaArgStart, gSession.pStream) = 0 then
            CopyStreamSpanToString(startP, gSession.pStream, body)
            return TRUE
          end if
        end if
      case LAMBDA_BODY_UNTIL_SEMICOLON_EOF
        if cu = CHAR_SEMICOLON then
          CopyStreamSpanToString(startP, gSession.pStream, body)
          return TRUE
        end if
      end select
    end if
    select case cu
    case CHAR_LPAREN, CHAR_LBRACKET, CHAR_LBRACE
      g += 1
    case CHAR_RPAREN, CHAR_RBRACKET, CHAR_RBRACE
      g -= 1
      if g < 0 then
        CopyStreamSpanToString(startP, gSession.pStream, body)
        return FALSE
      end if
    end select
    gSession.pStream += 1
  wend
  CopyStreamSpanToString(startP, gSession.pStream, body)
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
  dim paramCount as Integer = CountedStringArrayLen(fnParams())
  if paramCount <= 0 then exit sub
  dim nameBase as Integer = gSession.functionVariableCount
  redim preserve gSession.functionVariableNames(0 to nameBase + paramCount - 1)
  for iParam as Integer = 0 to paramCount - 1
    gSession.functionVariableNames(nameBase + iParam) = LowerIdentCopyIfNeeded(fnParams(lbound(fnParams) + iParam))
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
  dim savedIifArmCheck as Integer = gSession.iifArmSyntaxCheck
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
  gSession.iifArmSyntaxCheck = 0

  dim dummy as EvalValue
  dim runErr as Boolean = FALSE
  if gSession.nestDriveKind <> NEST_DRIVE_IDLE then
    '' Already inside a trampoline frame (e.g. inline-lambda finalize). Must not
    '' NestClearStack via NestRun; heap-drive the body so syntax cannot OS-recurse.
    dim savedDrive as Integer = gSession.nestDriveKind
    gSession.nestDriveKind = NEST_DRIVE_SYNTAX
    gSession.unaryLambdaEvalBodyErrorCol = 0
    runErr = NestDriveOwnedSyntaxBody(body, dummy)
    gSession.nestDriveKind = savedDrive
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
    if gSession.unaryLambdaEvalBodyErrorCol > 0 then
      bodyCol = gSession.unaryLambdaEvalBodyErrorCol
    else
      bodyCol = CurrentParseErrorColumn()
    end if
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
  gSession.iifArmSyntaxCheck = savedIifArmCheck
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
      gSession.functionVariableNames(i) = LowerIdentCopyIfNeeded(names(lbound(names) + i))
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
    '' Copy queue slots first: nested checks can redim preserve these arrays.
    dim nestedBody as String = gSession.syntaxCheckDeferredBodies(qi)
    dim nestedParamList as String = gSession.syntaxCheckDeferredParamLists(qi)
    dim nestedParams() as String
    SyntaxCheckSplitDeferredParams(nestedParamList, nestedParams())
#ifdef __FB_FUNC_VARS_OVERRIDE_GLOBALS__
    dim nestedEnclosingList as String = gSession.syntaxCheckDeferredEnclosing(qi)
    dim enclosing() as String
    SyntaxCheckSplitDeferredParams(nestedEnclosingList, enclosing())
    SyntaxCheckSetFunctionVariableNames(enclosing())
#endif
    ok = SyntaxCheckBodyWithParams(nestedBody, nestedParams(), errText, bodyCol, TRUE)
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
  dim pcount as Integer = CountedStringArrayLen(fnParams())
  if pcount <> 1 then
    SetParseError(expectsUnary)
    return FALSE
  end if
  if gSession.inlineLambdaSyntaxCheck then
    if FailIfBodyEffectivelyEmpty(body) then return FALSE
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
    '' Same wrapped form as assignment ``f=(x:body)``: consume the wrapper ``)``.
    if TryParseWrappedParenLambdaSuffix(fnParams(), body, LAMBDA_BODY_UNTIL_RPAREN) then
      SkipSpaces()
      if gSession.pStream[0] = CHAR_COMMA orelse gSession.pStream[0] = CHAR_RPAREN orelse gSession.pStream[0] = CHAR_NUL then
        return TryFinalizeUnaryInlineLambda(fnParams(), body, outV, expectsUnary, (gSession.pStream[0] <> CHAR_NUL))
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
    if NestParseStopped() then return FALSE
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

private function TryParseCallArgumentsForFunction(byref fnLower as String, args() as EvalValue, byref argsCount as Integer, byref argsCap as Integer) as Boolean
  if fnLower = FB_STR_SORTBY orelse fnLower = FB_STR_FILTER then
    dim expectsOne as String
    dim expectsUnary as String
    SetFilterOrSortbyExpects(fnLower, expectsOne, expectsUnary)
    return TryParseUnaryFunctionCallArguments(args(), argsCount, argsCap, expectsOne, expectsUnary)
  end if
  return TryParseCallArguments(args(), argsCount, argsCap)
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
  if NestParseStopped() then return FALSE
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

private sub EvalValueSetFromScalarElem(byref outV as EvalValue, byref elem as ScalarValue)
  outV.kind = VK_SCALAR
  outV.scalarValue = elem
  outV.flags = 0
end sub

private function InvokeUnaryFunctionOnElement(byref funcName as String, byref elem as ScalarValue, byref outV as EvalValue, byref expectsUnary as String) as Boolean
  dim args(0 to 0) as EvalValue
  EvalValueSetFromScalarElem(args(0), elem)
  dim fnId as Integer = TryFindBuiltinFunctionId(funcName)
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

const RATIO_WIDE_LIMBS as Integer = 8

private sub RatioWideClear(limb() as SmUInt)
  dim i as Integer
  for i = 0 to RATIO_WIDE_LIMBS - 1
    limb(i) = 0
  next i
end sub

private sub RatioWideFromSmUInt(limb() as SmUInt, byval v as SmUInt)
  RatioWideClear(limb())
  limb(0) = v
end sub

private function RatioWideIsZero(limb() as SmUInt) as Boolean
  dim i as Integer
  for i = 0 to RATIO_WIDE_LIMBS - 1
    if limb(i) <> 0 then return FALSE
  next i
  return TRUE
end function

private function RatioWideCmp(a() as SmUInt, b() as SmUInt) as Integer
  dim i as Integer
  for i = RATIO_WIDE_LIMBS - 1 to 0 step -1
    if a(i) < b(i) then return -1
    if a(i) > b(i) then return 1
  next i
  return 0
end function

private sub RatioWideMulSmUIntFull(byval a as SmUInt, byval b as SmUInt, byref lo as SmUInt, byref hi as SmUInt)
  dim half as Integer = SM_INT_BITS \ 2
  dim mask as SmUInt = (SmCUInt(1) shl half) - 1u
  dim a0 as SmUInt = a and mask
  dim a1 as SmUInt = a shr half
  dim b0 as SmUInt = b and mask
  dim b1 as SmUInt = b shr half
  dim p00 as SmUInt = a0 * b0
  dim p01 as SmUInt = a0 * b1
  dim p10 as SmUInt = a1 * b0
  dim p11 as SmUInt = a1 * b1
  dim midProd as SmUInt = (p00 shr half) + (p01 and mask) + (p10 and mask)
  lo = (p00 and mask) or ((midProd and mask) shl half)
  hi = p11 + (p01 shr half) + (p10 shr half) + (midProd shr half)
end sub

private function RatioWideMulSmUInt(limb() as SmUInt, byval m as SmUInt) as Boolean
  dim carry as SmUInt = 0
  dim i as Integer
  dim lo as SmUInt
  dim hi as SmUInt
  dim sum as SmUInt
  dim carryFromAdd as SmUInt
  for i = 0 to RATIO_WIDE_LIMBS - 1
    RatioWideMulSmUIntFull(limb(i), m, lo, hi)
    sum = lo + carry
    if sum < lo then carryFromAdd = 1u else carryFromAdd = 0u
    limb(i) = sum
    carry = hi + carryFromAdd
  next i
  return carry = 0
end function

private function RatioWideShl(limb() as SmUInt, byval bits as Integer) as Boolean
  dim i as Integer
  dim carry as SmUInt
  dim nextCarry as SmUInt
  dim remain as Integer
  if bits < 0 then return FALSE
  do while bits >= SM_INT_BITS
    for i = RATIO_WIDE_LIMBS - 1 to 1 step -1
      limb(i) = limb(i - 1)
    next i
    limb(0) = 0
    bits -= SM_INT_BITS
    if limb(RATIO_WIDE_LIMBS - 1) <> 0 andalso bits > 0 then return FALSE
  loop
  if bits = 0 then return TRUE
  carry = 0
  remain = SM_INT_BITS - bits
  for i = 0 to RATIO_WIDE_LIMBS - 1
    nextCarry = limb(i) shr remain
    limb(i) = (limb(i) shl bits) or carry
    carry = nextCarry
  next i
  return carry = 0
end function

private sub RatioWideAbsDiff(outLimb() as SmUInt, a() as SmUInt, b() as SmUInt)
  dim i as Integer
  dim borrow as SmUInt = 0
  dim subV as SmUInt
  dim nextBorrow as SmUInt
  dim cmp as Integer = RatioWideCmp(a(), b())
  for i = 0 to RATIO_WIDE_LIMBS - 1
    if cmp >= 0 then
      subV = b(i) + borrow
      if a(i) < subV orelse subV < b(i) then nextBorrow = 1u else nextBorrow = 0u
      outLimb(i) = a(i) - subV
    else
      subV = a(i) + borrow
      if b(i) < subV orelse subV < a(i) then nextBorrow = 1u else nextBorrow = 0u
      outLimb(i) = b(i) - subV
    end if
    borrow = nextBorrow
  next i
end sub

private function RatioWideFromFloatSignificand(limb() as SmUInt, byval mantissaFrac as SmFloat) as Boolean
  dim i as Integer
  dim t as SmFloat = mantissaFrac
  dim mantBit as Boolean
  RatioWideClear(limb())
  for i = 1 to SM_FLOAT_MANT_DIGITS
    t = LibLdexp(t, 1)
    mantBit = (t >= 1.0)
    if mantBit then t = t - 1.0
    if RatioWideShl(limb(), 1) = FALSE then return FALSE
    if mantBit then limb(0) = limb(0) or 1u
  next i
  return RatioWideIsZero(limb()) = FALSE
end function

private function RatioExactAbsError(byval v as SmFloat, byval p as SmInt, byval q as SmUInt, errLimb() as SmUInt) as Boolean
  dim expn as Long
  dim mantissaFrac as SmFloat
  dim k as Integer
  dim leftLimb(0 to RATIO_WIDE_LIMBS - 1) as SmUInt
  dim rightLimb(0 to RATIO_WIDE_LIMBS - 1) as SmUInt
  RatioWideClear(errLimb())
  if q = 0 orelse p < 0 then return FALSE
  mantissaFrac = LibFrexp(v, expn)
  k = expn - SM_FLOAT_MANT_DIGITS
  if RatioWideFromFloatSignificand(leftLimb(), mantissaFrac) = FALSE then return FALSE
  if RatioWideMulSmUInt(leftLimb(), q) = FALSE then return FALSE
  RatioWideFromSmUInt(rightLimb(), SmCUInt(p))
  if k >= 0 then
    if RatioWideShl(leftLimb(), k) = FALSE then return FALSE
  else
    if RatioWideShl(rightLimb(), -k) = FALSE then return FALSE
  end if
  RatioWideAbsDiff(errLimb(), leftLimb(), rightLimb())
  return TRUE
end function

private function RatioExactErrLess(byval v as SmFloat, byval p1 as SmInt, byval q1 as SmUInt, byval p2 as SmInt, byval q2 as SmUInt) as Boolean
  dim e1(0 to RATIO_WIDE_LIMBS - 1) as SmUInt
  dim e2(0 to RATIO_WIDE_LIMBS - 1) as SmUInt
  if RatioExactAbsError(v, p1, q1, e1()) = FALSE then return FALSE
  if RatioExactAbsError(v, p2, q2, e2()) = FALSE then return FALSE
  if RatioWideMulSmUInt(e1(), q2) = FALSE then return FALSE
  if RatioWideMulSmUInt(e2(), q1) = FALSE then return FALSE
  return RatioWideCmp(e1(), e2()) < 0
end function

private function TryRatioCfTerm(byval a as SmInt, byval p0 as SmInt, byval p1 as SmInt, byval q0 as SmInt, byval q1 as SmInt, byref p as SmInt, byref q as SmInt) as Boolean
  dim ap as SmInt
  dim aq as SmInt
  if a < 0 then return FALSE
  if TryMulSmInt(a, p1, ap) = FALSE then return FALSE
  if TryAddSmInt(ap, p0, p) = FALSE then return FALSE
  if TryMulSmInt(a, q1, aq) = FALSE then return FALSE
  if TryAddSmInt(aq, q0, q) = FALSE then return FALSE
  return q > 0
end function

private function TryRatioSemiconvergent(byval p1 as SmInt, byval q1 as SmInt, byval p0 as SmInt, byval q0 as SmInt, byval h as SmInt, byref p as SmInt, byref q as SmInt) as Boolean
  dim hp as SmInt
  dim hq as SmInt
  if h < 0 then return FALSE
  '' Intermediate fractions toward the next convergent: (h * p1 + p0) / (h * q1 + q0).
  if TryMulSmInt(h, p1, hp) = FALSE then return FALSE
  if TryAddSmInt(hp, p0, p) = FALSE then return FALSE
  if TryMulSmInt(h, q1, hq) = FALSE then return FALSE
  if TryAddSmInt(hq, q0, q) = FALSE then return FALSE
  return q > 0
end function

private function TryExactPower10Rational(byval v as SmFloat, byref bestNum as SmInt, byref bestDen as SmUInt, byref haveBest as Boolean) as Boolean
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
  dim candErr(0 to RATIO_WIDE_LIMBS - 1) as SmUInt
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
    if RatioExactAbsError(v, candNum, candDen, candErr()) = FALSE then continue for
    if haveBest = FALSE orelse RatioExactErrLess(v, candNum, candDen, bestNum, bestDen) then
      haveBest = TRUE
      bestNum = candNum
      bestDen = candDen
      if RatioWideIsZero(candErr()) then foundExact = TRUE
    end if
  next k
  return foundExact
end function

private function RatioConsiderCandidate(byval v as SmFloat, byval p as SmInt, byval q as SmUInt, byref bestNum as SmInt, byref bestDen as SmUInt, byref haveBest as Boolean) as Boolean
  dim candErr(0 to RATIO_WIDE_LIMBS - 1) as SmUInt
  if q = 0 orelse q > SmCUInt(RATIO_MAX_DENOMINATOR) then return FALSE
  if p < 0 then return FALSE
  if RatioExactAbsError(v, p, q, candErr()) = FALSE then return FALSE
  if haveBest = FALSE orelse RatioExactErrLess(v, p, q, bestNum, bestDen) then
    haveBest = TRUE
    bestNum = p
    bestDen = q
    if RatioWideIsZero(candErr()) then return TRUE
  end if
  return FALSE
end function

private function RatioSemiconvergentAbsNumLess(byval v as SmFloat, byval p1 as SmInt, byval q1 as SmInt, byval p0 as SmInt, byval q0 as SmInt, byval h1 as SmInt, byval h2 as SmInt) as Boolean
  dim qh1 as SmInt
  dim qh2 as SmInt
  dim ph1 as SmInt
  dim ph2 as SmInt
  if TryRatioSemiconvergent(p1, q1, p0, q0, h1, ph1, qh1) = FALSE then return FALSE
  if TryRatioSemiconvergent(p1, q1, p0, q0, h2, ph2, qh2) = FALSE then return FALSE
  if ph1 < 0 orelse ph2 < 0 then return FALSE
  return RatioExactErrLess(v, ph1, SmCUInt(qh1), ph2, SmCUInt(qh2))
end function

private function RatioScanSemiconvergentRange(byval v as SmFloat, byval p1 as SmInt, byval q1 as SmInt, byval p0 as SmInt, byval q0 as SmInt, byval hMax as SmInt, byref bestNum as SmInt, byref bestDen as SmUInt, byref haveBest as Boolean) as Boolean
  dim p as SmInt
  dim q as SmInt
  if hMax < 0 then return FALSE
  if hMax <= RATIO_SEMICONV_LINEAR_THRESH then
    dim hLin as SmInt
    for hLin = 0 to hMax
      if TryRatioSemiconvergent(p1, q1, p0, q0, hLin, p, q) = FALSE then continue for
      if RatioConsiderCandidate(v, p, SmCUInt(q), bestNum, bestDen, haveBest) then return TRUE
    next hLin
    return FALSE
  end if
  dim lo as SmInt = 0
  dim hi as SmInt = hMax
  if RatioConsiderCandidate(v, p1, SmCUInt(q1), bestNum, bestDen, haveBest) then return TRUE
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
    if TryRatioSemiconvergent(p1, q1, p0, q0, hFin, p, q) = FALSE then continue for
    if RatioConsiderCandidate(v, p, SmCUInt(q), bestNum, bestDen, haveBest) then return TRUE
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
  dim haveBest as Boolean = FALSE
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
    if TryRatioCfTerm(a, p0, p1, q0, q1, p, q) = FALSE then exit for
    if q > RATIO_MAX_DENOMINATOR then
      if q1 > 0 andalso q0 > 0 then
        hMax = (RATIO_MAX_DENOMINATOR - q0) \ q1
        if RatioScanSemiconvergentRange(v, p1, q1, p0, q0, hMax, bestNum, bestDen, haveBest) then cfDone = TRUE
      end if
      exit for
    end if
    if RatioConsiderCandidate(v, p, SmCUInt(q), bestNum, bestDen, haveBest) then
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
    TryExactPower10Rational(v, bestNum, bestDen, haveBest)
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
    ValueSetScalarMaybeExact(outV, 0.0)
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
    if NestParseStopped() then return FALSE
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
    ValueAssignEval(fr->hoKeys(fr->hoIndex), v)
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
    if FailIfBodyEffectivelyEmpty(.lambdaBody) then return FALSE
    dim pCount as Integer = CountedStringArrayLen(.lambdaParams())
    dim la(0 to 0) as EvalValue
    EvalValueSetFromScalarElem(la(0), elem)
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
  dim pCount as Integer = CountedStringArrayLen(userFunctions(idx).params())
  dim lowNm as String = LowerIdentCopyIfNeeded(fnName)
  if NestCheckEvalDepth(fnName) = FALSE then return FALSE
  if pCount <> 1 then
    SetExactArgCountError(fnName, pCount, 1)
    return FALSE
  end if
  if UdfRecursionNameBlocked(fnName, lowNm) then return FALSE
  dim la(0 to 0) as EvalValue
  EvalValueSetFromScalarElem(la(0), elem)
  return NestPushUdfFrame(lowNm, userFunctions(idx).expr, userFunctions(idx).params(), lbound(userFunctions(idx).params), la(), 0, 1, -1, fnName)
end function

private function NestHoStartElement(byval fr as NestHoContFrame ptr) as Boolean
  dim elem as ScalarValue = fr->hoVals(fr->hoIndex)
  if fr->hoIsLambda then
    return NestHoPushLambda(fr, elem)
  end if
  dim fnName as String = fr->hoFnArg.funcRefName
  dim fnId as Integer = TryFindBuiltinFunctionId(fnName)
  if fnId < 0 then
    return NestHoPushUdf(fr, elem)
  end if
  dim outV as EvalValue
  InvokeUnaryFunctionOnElement(fnName, elem, outV, fr->hoExpectsUnary)
  if NestParseStopped() then return FALSE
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
  '' Deferred unknown names in a sortby/filter body do not set parseError, so remap
  '' never ran. Publish them here and let the HO caller remap onto the lambda argument.
  if gSession.unknownVarsText <> fr->hoUnknownVarsAtStart orelse _
      gSession.unknownFuncsText <> fr->hoUnknownFuncsAtStart then
    '' Match C++ finishSubEvalFromCompiledProgram: unknown-var remap searches from the body start.
    if gSession.unknownVarsText <> fr->hoUnknownVarsAtStart then
      if gSession.unaryLambdaEvalBodyErrorCol <= 0 then
        gSession.unaryLambdaEvalBodyErrorCol = 1
      end if
    end if
    ApplyUnknownNameErrors()
    return FALSE
  end if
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
  ValueAssignEval(fr->hoFnArg, fnArg)
  fr->hoExpectsUnary = expectsUnary
  fr->hoUnknownVarsAtStart = gSession.unknownVarsText
  fr->hoUnknownFuncsAtStart = gSession.unknownFuncsText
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

private function TryBuiltinHoUnary(byval fnId as Integer, byval hoOp as Integer, byref fnName as String, byref expectsOne as String, byref expectsUnary as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if ValidateBuiltinCallArity(fnId, fnName, args()) = FALSE then return TRUE
  dim vals() as ScalarValue
  dim isLambda as Boolean
  dim c as Integer
  dim prep as Integer = PrepareUnaryCallableScalars(fnName, args(0), args(1), expectsOne, expectsUnary, vals(), isLambda, c)
  if prep = 2 then
    ValueInitArrayLike(outV, 0, -1)
    return TRUE
  end if
  if prep <> 0 then return TRUE
  '' HO-only: filter/sortby run under NestRun (NestCanYield). Syntax-check never reaches here.
  if NestHoTryBegin(hoOp, args(1), isLambda, vals(), c, expectsUnary, outV) = FALSE then
    ValueInitArrayLike(outV, 0, -1)
  end if
  return TRUE
end function

private function TryBuiltinFilter(byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  return TryBuiltinHoUnary(FUNC_FILTER, NEST_HO_FILTER, fnName, FB_STR_FILTER_EXPECTS_ONE_FUNCTION, FB_STR_FILTER_EXPECTS_UNARY_FUNCTION, args(), outV)
end function

private function TryBuiltinSortby(byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  return TryBuiltinHoUnary(FUNC_SORTBY, NEST_HO_SORTBY, fnName, FB_STR_SORTBY_EXPECTS_ONE_FUNCTION, FB_STR_SORTBY_EXPECTS_UNARY_FUNCTION, args(), outV)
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

' Returns: 1 ok, 0 not an integer count (SetIntegerValuesError), -1 non-positive integer (SetPositiveIntegerError),
' 2 positive count that does not fit SmInt (empty source -> (), otherwise too many values).
private function TryGetRepeatCountArg(byref v as EvalValue, byref outN as SmInt) as Integer
  if v.kind = VK_ARRAY then return 0
  if EvalValueInvolvesTime(v) then return 0
  if Parser_SupportComplexNumbers andalso EvalValueHasNonzeroImaginary(v) then return 0
  dim n as SmInt
  if TryGetExactSignedIntNoSmUIntWrapScalar(v.scalarValue, n) then
    if n <= 0 then return -1
    outN = n
    return 1
  end if
  dim mag as SmUInt
  if TryGetExactNonNegativeSmUIntScalar(v.scalarValue, mag) then
    if mag = SmCUInt(0) then return -1
    return 2
  end if
  return 0
end function

' Returns 1 when v is a scalar exact integer; 0 otherwise (integer-values error).
private function TryGetRangeIntegerScalarArg(byref v as EvalValue, byref isNeg as Boolean, byref mag as SmUInt) as Integer
  if v.kind = VK_ARRAY then return 0
  if EvalValueInvolvesTime(v) then return 0
  if Parser_SupportComplexNumbers andalso EvalValueHasNonzeroImaginary(v) then return 0
  if TryGetExactSignMagnitudeScalar(v.scalarValue, isNeg, mag) = FALSE then return 0
  return 1
end function

private function TryGetRangeIntegerScalarArgOrError(byref v as EvalValue, byref fnName as String, byref isNeg as Boolean, byref mag as SmUInt) as Boolean
  if TryGetRangeIntegerScalarArg(v, isNeg, mag) = 0 then
    SetIntegerValuesError(fnName)
    return FALSE
  end if
  return TRUE
end function

private function TryHandleBuiltinRange(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if fnId <> FUNC_RANGE then return FALSE

  dim startNeg as Boolean, stopNeg as Boolean, stepNeg as Boolean
  dim startMag as SmUInt, stopMag as SmUInt, stepMag as SmUInt
  if TryGetRangeIntegerScalarArgOrError(args(0), fnName, startNeg, startMag) = FALSE then return TRUE
  if TryGetRangeIntegerScalarArgOrError(args(1), fnName, stopNeg, stopMag) = FALSE then return TRUE
  if ubound(args) >= 2 then
    if TryGetRangeIntegerScalarArgOrError(args(2), fnName, stepNeg, stepMag) = FALSE then return TRUE
  else
    stepNeg = FALSE
    stepMag = SmCUInt(1)
  end if

  if stepMag = SmCUInt(0) then
    SetRangeStepZeroError(fnName)
    return TRUE
  end if

  dim estimated as SmUInt = EstimateRangeItemCountSignMag(startNeg, startMag, stopNeg, stopMag, stepNeg, stepMag)
  if estimated = SmCUInt(0) then
    ValueInitArrayLike(outV, 0, -1)
    return TRUE
  end if
  if AcceptProducedItemCount(fnName, estimated) = FALSE then return TRUE

  dim count as Integer = CInt(estimated)
  dim vals() as ScalarValue
  redim vals(0 to count - 1)
  dim curNeg as Boolean = startNeg
  dim curMag as SmUInt = startMag
  dim i as Integer
  for i = 0 to count - 1
    dim tmp as EvalValue
    ValueSetFromSignMagnitude(tmp, curNeg, curMag)
    vals(i) = tmp.scalarValue
    if i < count - 1 then
      if TryAddSignMagnitudeStep(curNeg, curMag, stepNeg, stepMag) = FALSE then
        SetTooManyValuesError(fnName)
        return TRUE
      end if
    end if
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
  if countStatus = 2 then
    SetTooManyValuesError(fnName)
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
  if TryGetExactSignedIntNoSmUIntWrapScalar(v.scalarValue, n) then
    return TryApplyFactorialScalarInt(n, outV)
  end if
  dim mag as SmUInt
  if TryGetExactNonNegativeSmUIntScalar(v.scalarValue, mag) then
    ValueSetScalar(outV, 1.0 / 0.0)
    return TRUE
  end if
  return FALSE
end function

private function TryMapFactorialIntegerArray(byref arrV as EvalValue, byref outV as EvalValue) as Boolean
  dim ctx as MapUnaryCtx
  MapUnaryCtxInit(ctx, MAP_UNARY_KIND_FACTORIAL, FUNC_FACT)
  return MapUnaryOverValue(ctx, arrV, outV)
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

private function CollectRequiredArgsAsTimeScalarValues(args() as EvalValue, vals() as ScalarValue, byref fnName as String) as Integer
  dim count as Integer = CountFlattenedArgs(args())
  if count <= 0 then
    SetAtLeastOneArgError(fnName)
    return -1
  end if
  redim vals(0 to count - 1)
  dim argIdx as Integer = lbound(args)
  dim elemIdx as Integer = -1
  dim sv as ScalarValue
  dim outPos as Integer = 0
  while ArgScalarValueWalkNext(args(), argIdx, elemIdx, sv)
    if ScalarIsTime(sv) = FALSE then
      SetTimeArrayMixedError(fnName & FB_STR_PAR)
      return -1
    end if
    vals(outPos) = sv
    outPos += 1
  wend
  return count
end function

'' Even time median: half away from zero on the exact millisecond pair, overflow-safe.
private function TimeMsEvenMidpointHalfAway(byval lo as SmInt, byval hi as SmInt) as SmInt
  if lo = hi then return lo
  dim loNeg as Boolean = (lo < 0)
  dim hiNeg as Boolean = (hi < 0)
  dim loMag as SmUInt = UIntMagnitudeOfSmInt(lo)
  dim hiMag as SmUInt = UIntMagnitudeOfSmInt(hi)
  dim d as SmUInt
  if loNeg = hiNeg then
    if hiMag >= loMag then
      d = hiMag - loMag
    else
      d = loMag - hiMag
    end if
    dim halfSame as SmUInt = d \ SmCUInt(2)
    if (d and SmCUInt(1)) <> SmCUInt(0) then halfSame += SmCUInt(1)
    if loNeg then
      return lo - SmCInt(halfSame)
    end if
    return lo + SmCInt(halfSame)
  end if
  if hiMag >= loMag then
    d = hiMag - loMag
    dim halfPos as SmUInt = d \ SmCUInt(2)
    if (d and SmCUInt(1)) <> SmCUInt(0) then halfPos += SmCUInt(1)
    return SmCInt(halfPos)
  end if
  d = loMag - hiMag
  dim halfNeg as SmUInt = d \ SmCUInt(2)
  if (d and SmCUInt(1)) <> SmCUInt(0) then halfNeg += SmCUInt(1)
  if halfNeg = SM_INT_MIN_MAG then return SM_INT_MIN
  return -SmCInt(halfNeg)
end function

'' Midpoint of lower <= upper without overflow: opposite signs cannot overflow when added, same signs use the half distance.
private function FloatMidpoint(byval lower as SmFloat, byval upper as SmFloat) as SmFloat
  if (lower < 0) <> (upper < 0) then return (lower + upper) / 2
  return lower + (upper - lower) / 2
end function

' TRUE when the call is finished: no arguments (error), or arguments that flatten to no scalars (()).
private function TryFinishEmptyAggregate(args() as EvalValue, byref fnName as String, byref outV as EvalValue) as Boolean
  if ubound(args) < lbound(args) then
    SetAtLeastOneArgError(fnName)
    return TRUE
  end if
  if CountFlattenedArgs(args()) <= 0 then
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
  dim n as Integer = CountFlattenedArgs(args())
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

private function TryFoldAggregateComplex(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  '' Empty args already handled by TryFinishEmptyAggregate above.
  if ubound(args) = 0 andalso args(0).kind = VK_SCALAR then
    outV = args(0)
    return TRUE
  end if
  dim itemCountCx as Integer = CountFlattenedArgs(args())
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
end function

private function TryFoldAggregateTime(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if fnId = FUNC_MEDIAN then
    dim timeVals() as ScalarValue
    dim cM as Integer = CollectRequiredArgsAsTimeScalarValues(args(), timeVals(), fnName)
    if cM < 0 then return TRUE
    SortScalarValueArray(timeVals())
    dim hiTime as Integer = cM \ 2
    if (cM mod 2) = 1 then
      ValueSetTimeMs(outV, TimeTotalMsFromScalarValue(timeVals(hiTime)))
      return TRUE
    end if
    dim loMs as SmInt = TimeTotalMsFromScalarValue(timeVals(hiTime - 1))
    dim hiMs as SmInt = TimeTotalMsFromScalarValue(timeVals(hiTime))
    ValueSetTimeMs(outV, TimeMsEvenMidpointHalfAway(loMs, hiMs))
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
end function

private function TryFoldAggregateReal(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  dim c as Integer
  dim medVals() as ScalarValue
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
        if TryExactAvgFromIntegerSum(sumExact, CountFlattenedArgs(args()), outV) then return TRUE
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
    c = CollectArgsAsScalarValues(args(), medVals())
    if c <= 0 then
      SetAtLeastOneArgError(fnName)
      return TRUE
    end if
    if TryMedianExactLargeIntegers(args(), outV) then return TRUE
    dim medI as Integer
    for medI = 0 to c - 1
      if IsNaNValue(medVals(medI).scalar) then
        ValueSetScalar(outV, medVals(medI).scalar)
        return TRUE
      end if
    next medI
    SortScalarValueArray(medVals())
    dim medHi as Integer = c \ 2
    if (c mod 2) = 1 then
      EvalScalarFromScalarValue(medVals(medHi), outV)
      return TRUE
    end if
    dim medExact as EvalValue
    dim medFloat as SmFloat
    dim medIsExact as Boolean
    if TryExactIntegerMidpoint(medVals(medHi - 1), medVals(medHi), medExact, medFloat, medIsExact) then
      if medIsExact then
        outV = medExact
      else
        ValueSetScalarMaybeExact(outV, medFloat)
      end if
      return TRUE
    end if
    ValueSetScalarMaybeExact(outV, FloatMidpoint(medVals(medHi - 1).scalar, medVals(medHi).scalar))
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
end function

private function TryAggregateFoldByMode(byval mode as AggregateFoldMode, byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if TryFinishEmptyAggregate(args(), fnName, outV) then return TRUE
  select case mode
  case AFM_COMPLEX
    return TryFoldAggregateComplex(fnId, fnName, args(), outV)
  case AFM_TIME
    return TryFoldAggregateTime(fnId, fnName, args(), outV)
  case AFM_REAL
    return TryFoldAggregateReal(fnId, fnName, args(), outV)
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

  if fnId = FUNC_SORT then
    SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
    return TRUE
  end if
  return FALSE
end function

private function TryBuiltinDispatchWithTime(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  if Parser_SupportTimeValues = FALSE then
    if GetBuiltinCategory(fnId) = BC_TIME_UNIT then
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return TRUE
    end if
    return FALSE
  end if
  if GetBuiltinCategory(fnId) = BC_TIME_UNIT then
    if args(0).kind = VK_SCALAR then
      if ScalarIsTime(args(0).scalarValue) = FALSE then
        SetParseError(fnName & FB_STR_TIME_EXPECTS_TIME_ARG)
        return TRUE
      end if
      ValueFromTimeMs(TimeTotalMsFromScalarValue(args(0).scalarValue), fnId, outV)
      return TRUE
    elseif args(0).kind = VK_ARRAY then
      MapTimeUnitOverArray(fnName, args(0), fnId, outV)
      return TRUE
    else
      SetParseError(fnName & FB_STR_TIME_EXPECTS_TIME_ARG)
      return TRUE
    end if
  end if

  if CallArgsInvolveTime(args()) = FALSE then return FALSE

  if IsBuiltinAggregateFnId(fnId) then return FALSE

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
    case FUNC_MOD
      SetParseErrorById(PARSE_ERR_MODULO_INTEGER_OPERANDS)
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
    dim key as SmUInt
    if useTimeUnique then
      key = UniqueHashKeyForTimeDomain(uniqueVals(i))
    else
      key = UniqueHashKeyFromScalarValue(uniqueVals(i), useComplexUnique)
    end if
    dim idx as Integer = CInt(key and SmCUInt(cap - 1))
    do
      if used(idx) = 0 then exit do
      if keys(idx) = key then
        ' A time and a number are different elements, even when compare treats the
        ' number as the same number of seconds (1s and 1).
        dim aTime as Boolean = ScalarIsTime(uniqueVals(i))
        dim bTime as Boolean = ScalarIsTime(tmp(slotOf(idx)))
        if aTime = bTime then
          ' Same kind: hash equality is not value equality. A small real's IEEE
          ' bit key can equal a large exact integer's magnitude key.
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
      ValueApplyUnpack(args(), outV)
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

private sub FinishBinaryBuiltinApply(byval ok as Boolean, byref fnName as String, args() as EvalValue)
  if ok = FALSE andalso NestParseStopped() = FALSE then
    SetBinaryBuiltinBroadcastFailure(fnName, args(0), args(1), 2)
  end if
end sub

private function TryHandleBuiltinScalarBinary(byval fnId as Integer, byref fnName as String, args() as EvalValue, byref outV as EvalValue) as Boolean
  select case fnId
    case FUNC_LOG, FUNC_HYPOT
      FinishBinaryBuiltinApply(TryBuiltinMapBinaryTwoArgCore(args(), fnName, fnId, FALSE, outV), fnName, args())
      return TRUE
    case FUNC_ATAN2
      FinishBinaryBuiltinApply(TryBuiltinMapBinaryTwoArgCore(args(), fnName, FUNC_ATAN2, TRUE, outV), fnName, args())
      return TRUE
    case FUNC_MOD
      FinishBinaryBuiltinApply(ValueApplyBinarySmInt(args(0), args(1), OP_BIT_MOD, outV) = APPLY_OK, fnName, args())
      return TRUE
    case FUNC_POW
      FinishBinaryBuiltinApply(ValueApplyBinary(args(0), args(1), CHAR_CARET, outV), fnName, args())
      return TRUE
    case FUNC_RANDOM
      if args(0).kind <> VK_SCALAR orelse args(1).kind <> VK_SCALAR then
        SetScalarValuesError(fnName)
        return TRUE
      end if
      if Parser_SupportComplexNumbers then
        if EvalValueHasNonzeroImaginary(args(0)) orelse EvalValueHasNonzeroImaginary(args(1)) then
          SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
          return TRUE
        end if
      end if
      ValueSetScalarMaybeExact(outV, args(0).scalar + (args(1).scalar - args(0).scalar) * rnd)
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

private function ScalarIsNegativeIntegerFact(byref s as ScalarValue) as Boolean
  if ScalarHasNonzeroImaginaryPart(s) then return FALSE
  dim n as SmInt
  if TryGetExactSignedIntNoSmUIntWrapScalar(s, n) = FALSE then return FALSE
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
        elseif MapUnaryEvalValueById(TryFindBuiltinFunctionId(fn), args(0), outV) = FALSE then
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
      dim factorIn as EvalValue
      if TryNormalizeUnaryScalarInput(args(0), factorIn) = FALSE then
        SetScalarValuesError(fnName)
        return TRUE
      end if
      if Parser_SupportComplexNumbers andalso EvalValueHasNonzeroImaginary(factorIn) then
        SetIntegerValuesError(fnName)
        return TRUE
      end if
      dim factorintTooWide as Boolean
      dim factorintUnfactorable as Boolean
      if TryApplyFactorint(factorIn, outV, factorintTooWide, factorintUnfactorable) = FALSE then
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
    case else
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
    if MapUnaryEvalValueById(TryFindBuiltinFunctionId(fn), args(0), outV) = FALSE then SetNumericErrorInFunction(fnName)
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
  ' Domain guards stay first: time, then aggregates (including complex/time folds), then complex rejects.
  if TryBuiltinDispatchWithTime(fnId, fnName, args(), outV) then return TRUE
  if TryEvaluateBuiltinAggregate(fnId, fnName, args(), outV) then return TRUE
  if TryBuiltinDispatchWithComplex(fnId, fnName, args(), outV) then return TRUE

  select case GetBuiltinCategory(fnId)
    case BC_RANGE
      return TryHandleBuiltinRange(fnId, fnName, args(), outV)
    case BC_REPEAT
      return TryHandleBuiltinRepeat(fnId, fnName, args(), outV)
    case BC_ARRAY_TRANSFORM
      return TryHandleBuiltinArrayTransform(fnId, fnName, args(), outV)
    case BC_POW, BC_LOG, BC_MOD
      return TryHandleBuiltinScalarBinary(fnId, fnName, args(), outV)
    case BC_SCALAR_BINARY
      return TryHandleBuiltinScalarBinary(fnId, fnName, args(), outV)
    case BC_FACTORIAL, BC_FACTORINT, BC_RAND
      return TryHandleBuiltinSpecialScalars(fnId, fn, fnName, args(), outV)
    case BC_BASE_FORMAT
      return TryHandleBuiltinBaseFormat(fnId, fnName, args(), outV)
    case BC_POLAR_CART
      TryBuiltinPolarCart(fnId, fnName, args(), outV)
      return TRUE
    case BC_DEG_RAD
      return TryHandleBuiltinDegRad(fnId, fn, fnName, args(), outV)
    case BC_UNARY_MATH
      if MapUnaryEvalValueById(TryFindBuiltinFunctionId(fn), args(0), outV) = FALSE then SetNumericErrorInFunction(fnName)
      return TRUE
    case else
      return FALSE
  end select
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
    dim sawNest as Boolean = FALSE
    NestAdvanceExprSpan(fragLen, sawNest)
    if NestParseStopped() then return FALSE
    if validateFrags then
      dim savedArmCheck as Integer = gSession.iifArmSyntaxCheck
      '' First written iif argument is the condition, or the sole packed value.
      '' Later fragments are arms: keep shape checks, defer argument counts.
      if spanCount > 1 then gSession.iifArmSyntaxCheck = savedArmCheck + 1
      dim armEnd as ZString ptr = gSession.pStream
      if armStart = 0 orelse armEnd = 0 then
        gSession.iifArmSyntaxCheck = savedArmCheck
        return FALSE
      end if
      dim savedStream as ZString ptr = gSession.pStream
      dim savedExprStart as ZString ptr = gSession.exprStart
      dim savedByte as UByte = armEnd[0]
      dim armOff as Integer = 0
      if armStart <> 0 andalso gSession.exprStart <> 0 then armOff = CInt(armStart - gSession.exprStart)
      dim memoLen as Integer = 0
      dim armMemoHit as Boolean = FALSE
      if NestCanYield() andalso NestDepth() > 0 then
        armMemoHit = (NestMemoSlot(NestMemoOf(NestTopBase()), armOff, memoLen) <> 0)
      end if
      if armMemoHit then
        '' Arm already syntax-checked on a prior trampoline pass.
      elseif NestCanYield() then
        '' Yield the punched arm to the live trampoline. A nested trampoline call
        '' would OS-recurse once per nested iif and overflow a short host stack.
        dim detailArm as String = ""
        if NestTryPushExprSpan(armStart, armOff, fragLen, detailArm) = FALSE then
          armEnd[0] = savedByte
          gSession.pStream = savedStream
          gSession.exprStart = savedExprStart
          gSession.iifArmSyntaxCheck = savedArmCheck
          return FALSE
        end if
        armEnd[0] = savedByte
        gSession.pStream = savedStream
        gSession.exprStart = savedExprStart
        gSession.iifArmSyntaxCheck = savedArmCheck
        return FALSE
      else
        dim savedAllow as Boolean = gSession.nestAllowYield
        gSession.nestAllowYield = FALSE
        armEnd[0] = CHAR_NUL
        gSession.pStream = armStart
        gSession.exprStart = gSession.pStream
        dim ignored as EvalValue = NestParseFrameBody()
        gSession.nestAllowYield = savedAllow
        if NestParseStopped() then
          armEnd[0] = savedByte
          gSession.pStream = savedStream
          gSession.exprStart = savedExprStart
          gSession.iifArmSyntaxCheck = savedArmCheck
          return FALSE
        end if
        SkipSpaces()
        if gSession.pStream[0] <> CHAR_NUL then
          SetLeftoverAfterExpressionError()
          armEnd[0] = savedByte
          gSession.pStream = savedStream
          gSession.exprStart = savedExprStart
          gSession.iifArmSyntaxCheck = savedArmCheck
          return FALSE
        end if
        armEnd[0] = savedByte
        gSession.pStream = savedStream
        gSession.exprStart = savedExprStart
      end if
      gSession.iifArmSyntaxCheck = savedArmCheck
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

'' While gSession.syntaxCheckDepth > 0, calls are parsed for shape. Arity is checked
'' unless gSession.iifArmSyntaxCheck > 0, in which case counts wait for the selected arm.
private function ParseCallInIifSyntaxCheck(byref fnName as String) as EvalValue
  dim outV as EvalValue
  ValueSetSmInt(outV, 0)
  dim args() as EvalValue
  dim argsCount as Integer = 0
  dim argsCap as Integer = 0
  dim fnLower as String = LowerIdentCopyIfNeeded(fnName)
  if TryParseCallArgumentsForFunction(fnLower, args(), argsCount, argsCap) = FALSE then return outV
  if TryConsumeClosingParenOrSetError() = FALSE then return outV
  if NestParseStopped() then return outV

  dim fnId as Integer = TryFindBuiltinFunctionId(fnName)
  dim arityCount as Integer = argsCount
  dim countKnown as Boolean = TryKnownExpandedCallArgCount(args(), argsCount, arityCount)
  if countKnown then
    if gSession.iifDeferCallArity = 0 then
      if gSession.iifArmSyntaxCheck = 0 then
        if fnId >= 0 then
          dim minArgs as Integer = 0
          dim maxArgs as Integer = 0
          GetBuiltinArity(fnId, minArgs, maxArgs)
          if minArgs >= 0 then
            if ValidateCallArity(minArgs, maxArgs, arityCount, fnName) = FALSE then return outV
          end if
        else
          dim udfIdx as Integer = FindFunctionIndex(fnName)
          if udfIdx >= 0 then
            dim pCount as Integer = CountedStringArrayLen(userFunctions(udfIdx).params())
            if pCount <> arityCount then
              SetExactArgCountError(fnName, pCount, arityCount)
              return outV
            end if
          end if
        end if
      end if
    end if
  end if
  if fnId = FUNC_UNPACK then
    if argsCount = 0 then
      erase args
    elseif argsCount > 0 then
      redim preserve args(0 to argsCount - 1)
    end if
    ValueApplyUnpack(args(), outV)
  end if
  return outV
end function

'' After an iif arm expression, the cursor must sit on the arm delimiter (``,`` or ``)``).
private function TryConsumeIifArmEnd() as Boolean
  SkipSpaces()
  if gSession.pStream[0] = CHAR_COMMA orelse gSession.pStream[0] = CHAR_RPAREN then return TRUE
  if gSession.pStream[0] = CHAR_COLON then
    SetParseErrorById(PARSE_ERR_UNEXPECTED_COLON)
  elseif gSession.pStream[0] = CHAR_NUL then
    SetParseErrorById(PARSE_ERR_MISSING_CLOSING_PARENTHESIS)
  else
    SetParseErrorById(PARSE_ERR_UNEXPECTED_TOKEN)
  end if
  return FALSE
end function

'' iif(condition, expr_if_true, expr_if_false). Both branches are syntax-checked.
'' Only the selected branch is evaluated. A sole unpack-formed argument expands
'' to the three iif values. Unpack among written iif arguments stays one value.
private function ParseIifCall() as EvalValue
  dim outV as EvalValue
  ValueSetSmInt(outV, 0)
  if gSession.syntaxCheckDepth > 0 then
    dim nested() as ZString ptr
    dim nestedCount as Integer = 0
    if ParseIifArgSpans(nested(), nestedCount, TRUE) = FALSE then return outV
    if TryConsumeClosingParenOrSetError() = FALSE then return outV
    if NestParseStopped() then return outV
    if gSession.iifDeferCallArity = 0 then
      if nestedCount = 1 then
        dim savedCheckStream as ZString ptr = gSession.pStream
        gSession.pStream = nested(0)
        dim nestedArg as EvalValue = NestEval()
        gSession.pStream = savedCheckStream
        if NestParseStopped() then return outV
        dim soleArgs(0 to 0) as EvalValue
        soleArgs(0) = nestedArg
        dim soleCount as Integer = 1
        if nestedArg.expandCountUnknown then
          '' Param or late-bound name: the expanded count is not known yet.
        elseif TryKnownExpandedCallArgCount(soleArgs(), 1, soleCount) then
          if soleCount <> 3 then
            SetExactArgCountError(GetFunctionName(FUNC_IIF), 3, soleCount)
          end if
        elseif nestedArg.expandArgs = FALSE then
          SetExactArgCountError(GetFunctionName(FUNC_IIF), 3, 1)
        end if
      elseif nestedCount <> 3 then
        SetExactArgCountError(GetFunctionName(FUNC_IIF), 3, nestedCount)
      elseif nestedCount = 3 then
        dim savedArmStream as ZString ptr = gSession.pStream
        dim savedArmCheck as Integer = gSession.iifArmSyntaxCheck
        gSession.iifArmSyntaxCheck = savedArmCheck + 1
        gSession.pStream = nested(1)
        dim trueArm as EvalValue = NestEval()
        if NestParseStopped() then
          gSession.iifArmSyntaxCheck = savedArmCheck
          gSession.pStream = savedArmStream
          return outV
        end if
        gSession.pStream = nested(2)
        dim falseArm as EvalValue = NestEval()
        gSession.iifArmSyntaxCheck = savedArmCheck
        gSession.pStream = savedArmStream
        if NestParseStopped() then return outV
        if trueArm.expandArgs orelse falseArm.expandArgs orelse trueArm.expandCountUnknown orelse falseArm.expandCountUnknown then
          outV.expandArgs = TRUE
          outV.expandCountUnknown = TRUE
        end if
      end if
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
  if spanCount = 1 then
    '' Classify first so a sole argument that cannot be unpack-formed is an arity
    '' error without evaluation, and so a syntax-check walk cannot memoize a dummy.
    gSession.pStream = spanStart(0)
    dim mayYield as Boolean = IifSoleArgMayYieldExpandArgs()
    gSession.pStream = endPtr
    if mayYield = FALSE then
      SetExactArgCountError(GetFunctionName(FUNC_IIF), 3, 1)
      return outV
    end if
    gSession.pStream = spanStart(0)
    dim soleCharged as Boolean = FALSE
    SkipSpaces()
    if gSession.pStream <> 0 andalso gSession.pStream[0] = CHAR_LPAREN then
      if NestChargeIifParenArg() = FALSE then
        gSession.pStream = endPtr
        return outV
      end if
      soleCharged = TRUE
    end if
    gSession.pStream = spanStart(0)
    dim packed as EvalValue = NestEval()
    NestReleaseIifParenArg(soleCharged)
    if NestParseStopped() then
      gSession.pStream = endPtr
      return packed
    end if
    if TryConsumeIifArmEnd() = FALSE then
      gSession.pStream = endPtr
      return outV
    end if
    gSession.pStream = endPtr
    dim packedArgs() as EvalValue
    redim packedArgs(0 to 0)
    packedArgs(0) = packed
    NormalizeCallArgs(packedArgs())
    if EvalArgCount(packedArgs()) <> 3 then
      SetExactArgCountError(GetFunctionName(FUNC_IIF), 3, EvalArgCount(packedArgs()))
      return outV
    end if
    if EvalValueIsTruthy(packedArgs(0)) then
      return packedArgs(1)
    end if
    return packedArgs(2)
  end if
  if spanCount <> 3 then
    SetExactArgCountError(GetFunctionName(FUNC_IIF), 3, spanCount)
    return outV
  end if

  gSession.pStream = spanStart(0)
  dim condCharged as Boolean = FALSE
  SkipSpaces()
  if gSession.pStream <> 0 andalso gSession.pStream[0] = CHAR_LPAREN then
    if NestChargeIifParenArg() = FALSE then
      gSession.pStream = endPtr
      return outV
    end if
    condCharged = TRUE
  end if
  gSession.pStream = spanStart(0)
  dim cond as EvalValue = NestEval()
  NestReleaseIifParenArg(condCharged)
  if NestParseStopped() then
    gSession.pStream = endPtr
    return cond
  end if
  if TryConsumeIifArmEnd() = FALSE then
    gSession.pStream = endPtr
    return outV
  end if
  gSession.pStream = endPtr

  dim takeTrue as Boolean = EvalValueIsTruthy(cond)
  dim otherIdx as Integer = 2
  dim selectedIdx as Integer = 1
  if takeTrue = FALSE then
    otherIdx = 1
    selectedIdx = 2
  end if

  gSession.syntaxCheckDepth += 1
  gSession.iifArmSyntaxCheck += 1
  gSession.pStream = spanStart(otherIdx)
  NestEval()
  dim otherOk as Boolean = (NestParseStopped() = FALSE)
  if otherOk then otherOk = TryConsumeIifArmEnd()
  gSession.iifArmSyntaxCheck -= 1
  gSession.syntaxCheckDepth -= 1
  gSession.pStream = endPtr
  if otherOk = FALSE then return outV

  gSession.pStream = spanStart(selectedIdx)
  dim branch as EvalValue = NestEval()
  if NestParseStopped() then
    gSession.pStream = endPtr
    return branch
  end if
  if TryConsumeIifArmEnd() = FALSE then
    gSession.pStream = endPtr
    return outV
  end if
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
    if gSession.iifDeferCallArity = 0 then
      if gSession.iifArmSyntaxCheck = 0 then SetExactArgCountError(fnName, 2, 0)
    end if
    return outV
  end if
  if gSession.pStream[0] = CHAR_COMMA then
    SetParseErrorById(PARSE_ERR_UNEXPECTED_COMMA)
    return outV
  end if

  dim valueV as EvalValue = NestEval()
  if NestParseStopped() then return outV
  SkipSpaces()
  dim hasComma as Boolean
  if TryConsumeCommaArgSeparator(hasComma) = FALSE then return outV
  if hasComma = FALSE then
    if TryConsumeClosingParenOrSetError() = FALSE then return outV
    if gSession.iifDeferCallArity = 0 then
      if gSession.iifArmSyntaxCheck = 0 then SetExactArgCountError(fnName, 2, 1)
    end if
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
    if NestParseStopped() then return outV
    argc += 1
  loop
  if TryConsumeClosingParenOrSetError() = FALSE then return outV
  if argc <> 2 then
    if gSession.iifDeferCallArity = 0 then
      if gSession.iifArmSyntaxCheck = 0 then SetExactArgCountError(fnName, 2, argc)
    end if
    return outV
  end if
  if gSession.syntaxCheckDepth > 0 then return outV

  if TryUnwrapSingleExpandArg(valueV, fnName) = FALSE then return outV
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
  if IdentEqualsNoCase(fnName, FB_STR_IIF) then return ParseIifCall()
  if IdentEqualsNoCase(fnName, FB_STR_ISINSTANCE) then return ParseIsInstanceCall()
  if gSession.syntaxCheckDepth > 0 then return ParseCallInIifSyntaxCheck(fnName)

  dim args() as EvalValue
  dim argsCount as Integer = 0
  dim argsCap as Integer = 0
  dim fnLower as String = LowerIdentCopyIfNeeded(fnName)
  if TryParseCallArgumentsForFunction(fnLower, args(), argsCount, argsCap) = FALSE then return outV

  if TryConsumeClosingParenOrSetError() = FALSE then return outV
  if NestParseStopped() then return outV

  if argsCount = 0 then
    erase args
  elseif argsCap <> argsCount then
    redim preserve args(0 to argsCount - 1)
  end if

  dim fnId as Integer = TryFindBuiltinFunctionId(fnName)
  NormalizeCallArgs(args())
  if GetBuiltinCategory(fnId) = BC_SORTBY then
    TryBuiltinSortby(fnName, args(), outV)
  elseif GetBuiltinCategory(fnId) = BC_FILTER then
    TryBuiltinFilter(fnName, args(), outV)
  elseif GetBuiltinCategory(fnId) = BC_RATIO then
    TryBuiltinRatio(fnName, args(), outV)
  else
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
        AccumulateSmUIntDecimalDigit(decIntAcc, digit, decIntOverflow, SMUINT_MAX_DIV10, SMUINT_MAX_MOD10)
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
        AccumulateSmUIntDecimalDigit(decFracAcc, digit, decIntOverflow, SMUINT_MAX_DIV10, SMUINT_MAX_MOD10)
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
  if NestParseStopped() = FALSE andalso allowIndex then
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
  if NestParseStopped() = FALSE andalso skipTightImagSuffix = FALSE then TryApplyTightImagSuffixToEvalValue(n)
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
          if NestParseStopped() then return n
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
      dim waitSpBefore as Integer = gSession.nestPendingCallOffsetSp
      dim pushedWait as Boolean = FALSE
      if gSession.nestDriveKind <> NEST_DRIVE_IDLE andalso gSession.exprStart <> 0 then
        if NestPushCallWaitOffset(CInt(identStart - gSession.exprStart)) then
          pushedWait = TRUE
        else
          return n
        end if
      end if
      n = ParseFunctionCall(nam)
      '' UDF/HO Take() the push; builtins leave it -- drop unused so nested f(g()) stays correct.
      if pushedWait andalso gSession.nestYield = FALSE andalso gSession.nestPendingCallOffsetSp > waitSpBefore then
        NestDropCallWaitOffset()
      end if
      if NestParseStopped() then return n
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
    if NestParseStopped() then return n
    SkipSpaces()
    if gSession.pStream[0] = CHAR_COMMA then
      dim elems() as EvalValue
      dim elemCap as Integer = 8
      dim elemCount as Integer = 1
      redim elems(0 to elemCap - 1)
      ValueAssignEval(elems(0), firstVal)
      dim hasComma as Boolean = TRUE
      do
        if TryConsumeCommaArgSeparator(hasComma) = FALSE then return n
        if hasComma = FALSE then exit do
        dim nextVal as EvalValue = NestEval()
        if NestParseStopped() then return n
        if elemCount >= elemCap then
          elemCap *= 2
          redim preserve elems(0 to elemCap - 1)
        end if
        ValueAssignEval(elems(elemCount), nextVal)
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
    dim p as ZString ptr = SkipParserSpacesPtr(gSession.pStream)
    ok = (p[0] = CHAR_ASTERISK andalso p[1] = CHAR_ASTERISK)
  end if
  gSession.pStream = saved
  return ok
end function

private sub ApplyMultiplicativeOpInPlace(byref leftV as EvalValue, byref rightV as EvalValue, byval useInt as Boolean, byval intOp as OperatorBitNameId, byval op as UByte)
  if useInt then
    ApplySmIntParserOpInPlace(leftV, rightV, intOp)
  else
    ApplyBinaryParserOpInPlace(leftV, rightV, op)
  end if
end sub

private function ApplyOneUnaryPrefixOp(byval op as UByte, byref v as EvalValue) as EvalValue
  if NestParseStopped() then return v
  select case op
  case CHAR_PLUS
    return v
  case CHAR_MINUS
    dim outV as EvalValue
    if TryNegateEvalScalarUnary(v, outV) then return outV
    if v.kind = VK_SCALAR andalso ScalarIsTime(v.scalarValue) then
      '' Time unary minus already handled ordinary durations; remaining case is SmInt overflow.
      SetParseErrorById(PARSE_ERR_INCOMPATIBLE_OPERANDS)
      return v
    end if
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

private function IsAdditiveTermBoundary() as Boolean
  return (gSession.pStream[0] = CHAR_NUL) orelse (gSession.pStream[0] = CHAR_RPAREN) orelse (gSession.pStream[0] = CHAR_PLUS) orelse (gSession.pStream[0] = CHAR_MINUS) orelse (gSession.pStream[0] = CHAR_COMMA) orelse (gSession.pStream[0] = CHAR_SEMICOLON) _
         orelse (gSession.pStream[0] = CHAR_LESS_THAN) orelse (gSession.pStream[0] = CHAR_GREATER_THAN) orelse (gSession.pStream[0] = CHAR_AMPERSAND) orelse (gSession.pStream[0] = CHAR_CARET) orelse (gSession.pStream[0] = CHAR_PIPE) _
         orelse (gSession.pStream[0] = CHAR_RBRACKET) orelse (gSession.pStream[0] = CHAR_RBRACE)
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

private const PREC_OR as Integer = 2
private const PREC_AND as Integer = 4
private const PREC_NOT as Integer = 6
private const PREC_CMP as Integer = 8
private const PREC_BITOR as Integer = 10
private const PREC_BITXOR as Integer = 12
private const PREC_BITAND as Integer = 14
private const PREC_SHIFT as Integer = 16
private const PREC_ADD as Integer = 18
private const PREC_MUL as Integer = 20
private const MODE_EXPR as Integer = 0
private const MODE_UNARY as Integer = 1
private const MODE_POSTFIX as Integer = 2

private const INFIX_OR as Integer = 1
private const INFIX_AND as Integer = 2
private const INFIX_CMP as Integer = 3
private const INFIX_BITOR as Integer = 4
private const INFIX_BITXOR as Integer = 5
private const INFIX_BITAND as Integer = 6
private const INFIX_SHL as Integer = 7
private const INFIX_SHR as Integer = 8
private const INFIX_ADD as Integer = 9
private const INFIX_SUB as Integer = 10
private const INFIX_MUL as Integer = 11
private const INFIX_DIV as Integer = 12
private const INFIX_MOD as Integer = 13
private const INFIX_IMPLICIT_MUL as Integer = 14

private sub PeekInfix(byref prec as Integer, byref kind as Integer, byref detail as Integer, byref advance as Integer, byref isKeyword as Boolean)
  prec = 0
  kind = 0
  detail = 0
  advance = 0
  isKeyword = FALSE
  dim p as UByte ptr = cast(UByte ptr, gSession.pStream)
  if p = 0 then exit sub
  if p[0] = CHAR_PIPE andalso p[1] = CHAR_PIPE then
    prec = PREC_OR: kind = INFIX_OR: advance = 2: exit sub
  end if
  if PeekMatchKeywordOperatorNoConsume(OpName(OP_OR)) then
    prec = PREC_OR: kind = INFIX_OR: isKeyword = TRUE: exit sub
  end if
  if p[0] = CHAR_AMPERSAND andalso p[1] = CHAR_AMPERSAND then
    prec = PREC_AND: kind = INFIX_AND: advance = 2: exit sub
  end if
  if PeekMatchKeywordOperatorNoConsume(OpName(OP_AND)) then
    prec = PREC_AND: kind = INFIX_AND: isKeyword = TRUE: exit sub
  end if
  if p[0] = CHAR_LESS_THAN andalso p[1] = CHAR_LESS_THAN then
    prec = PREC_SHIFT: kind = INFIX_SHL: advance = 2: exit sub
  end if
  if p[0] = CHAR_GREATER_THAN andalso p[1] = CHAR_GREATER_THAN then
    prec = PREC_SHIFT: kind = INFIX_SHR: advance = 2: exit sub
  end if
  if p[0] = CHAR_LESS_THAN andalso p[1] = CHAR_EQUALS then
    prec = PREC_CMP: kind = INFIX_CMP: detail = OP_CMP_LE: advance = 2: exit sub
  end if
  if p[0] = CHAR_GREATER_THAN andalso p[1] = CHAR_EQUALS then
    prec = PREC_CMP: kind = INFIX_CMP: detail = OP_CMP_GE: advance = 2: exit sub
  end if
  if p[0] = CHAR_EQUALS andalso p[1] = CHAR_EQUALS then
    prec = PREC_CMP: kind = INFIX_CMP: detail = OP_CMP_EQ: advance = 2: exit sub
  end if
  if (p[0] = CHAR_EXCLAMATION andalso p[1] = CHAR_EQUALS) orelse (p[0] = CHAR_LESS_THAN andalso p[1] = CHAR_GREATER_THAN) then
    prec = PREC_CMP: kind = INFIX_CMP: detail = OP_CMP_NE: advance = 2: exit sub
  end if
  if p[0] = CHAR_EQUALS then
    prec = PREC_CMP: kind = INFIX_CMP: detail = OP_CMP_EQ: advance = 1: exit sub
  end if
  if p[0] = CHAR_LESS_THAN then
    prec = PREC_CMP: kind = INFIX_CMP: detail = OP_CMP_LT: advance = 1: exit sub
  end if
  if p[0] = CHAR_GREATER_THAN then
    prec = PREC_CMP: kind = INFIX_CMP: detail = OP_CMP_GT: advance = 1: exit sub
  end if
  if p[0] = CHAR_PIPE then
    prec = PREC_BITOR: kind = INFIX_BITOR: advance = 1: exit sub
  end if
  if p[0] = CHAR_CARET then
    prec = PREC_BITXOR: kind = INFIX_BITXOR: advance = 1: exit sub
  end if
  if p[0] = CHAR_AMPERSAND then
    prec = PREC_BITAND: kind = INFIX_BITAND: advance = 1: exit sub
  end if
  if p[0] = CHAR_PLUS then
    prec = PREC_ADD: kind = INFIX_ADD: advance = 1: exit sub
  end if
  if p[0] = CHAR_MINUS then
    prec = PREC_ADD: kind = INFIX_SUB: advance = 1: exit sub
  end if
  if p[0] = CHAR_ASTERISK andalso p[1] <> CHAR_ASTERISK then
    prec = PREC_MUL: kind = INFIX_MUL: advance = 1: exit sub
  end if
  if p[0] = CHAR_DIVIDE then
    prec = PREC_MUL: kind = INFIX_DIV: advance = 1: exit sub
  end if
  if p[0] = CHAR_PERCENT then
    prec = PREC_MUL: kind = INFIX_MOD: advance = 1: exit sub
  end if
  if p[0] = CHAR_LPAREN then
    prec = PREC_MUL: kind = INFIX_IMPLICIT_MUL: advance = 0: exit sub
  end if
end sub

private function DepthFailValue() as EvalValue
  SetMaxEvaluationDepthReachedError("")
  dim errV as EvalValue
  ValueSetSmInt(errV, 0)
  return errV
end function

private function OsDepthFailValue() as EvalValue
  SetOsEvalDepthReachedError()
  dim errV as EvalValue
  ValueSetSmInt(errV, 0)
  return errV
end function

private function WrapLogicalNot(byref v as EvalValue) as EvalValue
  if NestParseStopped() then return v
  ValueSetBoolResult(not EvalValueIsTruthy(v), v)
  return v
end function

private function ParsePrecedence(byval minPrec as Integer, byval operandMode as Integer) as EvalValue
  dim result as EvalValue
  ValueSetSmInt(result, 0)
  dim maxDepth as Integer = BoundEvalDepthMaxEffective()

  if operandMode = MODE_POSTFIX then
    result = ParsePrecedence(0, MODE_UNARY)
    if NestParseStopped() then return result
    TryConsumePostfixPercent(result)
    return result
  end if

  if operandMode = MODE_UNARY then
    dim ops() as UByte
    dim nOps as Integer = 0
    dim opCap as Integer = 0
    do
      SkipSpaces()
      if StreamPtrIsNullOrBeforeExpr(gSession.pStream) then exit do
      dim ch as UByte = gSession.pStream[0]
      dim bangNextIsEq as Integer = 0
      if ch = CHAR_EXCLAMATION then
        '' ``!`` is unary unless the next byte is ``=``. Do not read past this string.
        if StreamIndexIsReadable(gSession.pStream, 1) then
          if gSession.pStream[1] = CHAR_EQUALS then bangNextIsEq = 1
        end if
      end if
      if ch = CHAR_PLUS orelse ch = CHAR_MINUS orelse ch = CHAR_TILDE orelse _
         (ch = CHAR_EXCLAMATION andalso bangNextIsEq = 0) then
        if nOps >= maxDepth then return DepthFailValue()
        if nOps >= opCap then
          if opCap <= 0 then
            opCap = 8
            redim ops(0 to opCap - 1)
          else
            opCap *= 2
            redim preserve ops(0 to opCap - 1)
          end if
        end if
        ops(nOps) = ch
        nOps += 1
        gSession.pStream += 1
      else
        exit do
      end if
    loop

    if MatchKeywordOperator(OpName(OP_NOT)) then
      if nOps >= maxDepth then return DepthFailValue()
      dim extraNot as Integer = 0
      do
        SkipSpaces()
        if MatchKeywordOperator(OpName(OP_NOT)) = FALSE then exit do
        extraNot += 1
        if extraNot > maxDepth then return DepthFailValue()
      loop
      result = ParsePrecedence(PREC_CMP, MODE_EXPR)
      if NestParseStopped() then return result
      dim ni as Integer
      for ni = 1 to extraNot
        result = WrapLogicalNot(result)
        if NestParseStopped() then return result
      next ni
      result = WrapLogicalNot(result)
    else
      result = ParseFactor()
      if NestParseStopped() then return result
      SkipSpaces()
      if PercentBeforePower() then
        if TryConsumePostfixPercent(result) = FALSE then return result
        if NestParseStopped() then return result
        gSession.wasPercentage = FALSE
        SkipSpaces()
      end if
      if StreamIndexIsReadable(gSession.pStream, 1) andalso gSession.pStream[0] = CHAR_ASTERISK andalso gSession.pStream[1] = CHAR_ASTERISK then
        '' Match C++ eval: 96 nested ** operators hit the fixed OS ceiling.
        if gSession.nativeExprDepth >= BOUND_EVAL_DEPTH_MAX - 1 then return OsDepthFailValue()
        gSession.pStream += 2
        gSession.nativeExprDepth += 1
        dim rhsPow as EvalValue = ParsePrecedence(0, MODE_UNARY)
        gSession.nativeExprDepth -= 1
        if NestParseStopped() then return result
        ApplyBinaryParserOpInPlace(result, rhsPow, CHAR_CARET)
        gSession.wasPercentage = FALSE
      end if
    end if
    if NestParseStopped() then return result
    dim pi as Integer
    for pi = nOps - 1 to 0 step -1
      result = ApplyOneUnaryPrefixOp(ops(pi), result)
      if NestParseStopped() then return result
    next pi
    return result
  end if

  dim notCount as Integer = 0
  if minPrec <= PREC_NOT then
    do
      SkipSpaces()
      if MatchKeywordOperator(OpName(OP_NOT)) = FALSE then exit do
      notCount += 1
      if notCount > maxDepth then return DepthFailValue()
    loop
  end if
  if notCount > 0 then
    result = ParsePrecedence(PREC_CMP, MODE_EXPR)
    if NestParseStopped() then return result
    dim nti as Integer
    for nti = 1 to notCount
      result = WrapLogicalNot(result)
      if NestParseStopped() then return result
    next nti
  else
    result = ParsePrecedence(0, MODE_POSTFIX)
    if NestParseStopped() then return result
  end if

  do
    if NestParseStopped() then return result
    SkipSpaces()
    dim prec as Integer = 0
    dim kind as Integer = 0
    dim detail as Integer = 0
    dim advance as Integer = 0
    dim isKeyword as Boolean = FALSE
    PeekInfix(prec, kind, detail, advance, isKeyword)
    if prec < minPrec orelse prec > PREC_MUL then exit do
    if isKeyword then
      if kind = INFIX_OR then
        if MatchKeywordOperator(OpName(OP_OR)) = FALSE then exit do
      else
        if MatchKeywordOperator(OpName(OP_AND)) = FALSE then exit do
      end if
    elseif advance > 0 then
      gSession.pStream += advance
    end if
    dim rhs as EvalValue = ParsePrecedence(prec + 1, MODE_EXPR)
    if NestParseStopped() then return result
    select case kind
    case INFIX_ADD
      ApplyPercentageRhsByContext(result, rhs)
      ApplyBinaryParserOpInPlace(result, rhs, CHAR_PLUS)
    case INFIX_SUB
      ApplyPercentageRhsByContext(result, rhs)
      ApplyBinaryParserOpInPlace(result, rhs, CHAR_MINUS)
    case INFIX_MUL, INFIX_IMPLICIT_MUL
      ApplyBinaryParserOpInPlace(result, rhs, CHAR_ASTERISK)
      gSession.wasPercentage = FALSE
    case INFIX_DIV
      ApplyBinaryParserOpInPlace(result, rhs, CHAR_DIVIDE)
      gSession.wasPercentage = FALSE
    case INFIX_MOD
      ApplyMultiplicativeOpInPlace(result, rhs, TRUE, OP_BIT_MOD, 0)
      gSession.wasPercentage = FALSE
    case INFIX_SHL
      ApplySmIntParserOpInPlace(result, rhs, OP_BIT_SHL)
    case INFIX_SHR
      ApplySmIntParserOpInPlace(result, rhs, OP_BIT_SHR)
    case INFIX_BITAND
      ApplySmIntParserOpInPlace(result, rhs, OP_BIT_AND)
    case INFIX_BITXOR
      ApplySmIntParserOpInPlace(result, rhs, OP_BIT_XOR)
    case INFIX_BITOR
      ApplySmIntParserOpInPlace(result, rhs, OP_BIT_OR)
    case INFIX_CMP
      ApplyComparisonParserOpInPlace(result, rhs, detail)
    case INFIX_AND
      ValueSetBoolResult(EvalValueIsTruthy(result) andalso EvalValueIsTruthy(rhs), result)
    case INFIX_OR
      ValueSetBoolResult(EvalValueIsTruthy(result) orelse EvalValueIsTruthy(rhs), result)
    end select
    if NestParseStopped() then return result
  loop
  return result
end function

private function NestParseFrameBody() as EvalValue
  gSession.wasPercentage = FALSE
  return ParsePrecedence(PREC_OR, MODE_EXPR)
end function

private function TryValidateUserFunctionBodyExpression(byref body as String, fnParams() as String, byref errText as String, byref bodyCol as Integer) as Boolean
  return SyntaxCheckBodyWithParams(body, fnParams(), errText, bodyCol, FALSE)
end function

private sub ResetTopLevelEvaluationState(byref exprInput as String)
  gSession.lastErrorText = ""
  gSession.unknownVarsText = ""
  gSession.unknownFuncsText = ""
  gSession.deferredEvalErrorText = ""
  gSession.udfCallStackSp = 0
  gSession.nativeExprDepth = 0
  '' Clear leftover frames before applying the seed so dispose cannot undercut it.
  NestClearStack()
  gSession.nestDriveKind = NEST_DRIVE_IDLE
  gSession.nestYield = FALSE
  gSession.nestAllowYield = FALSE
  NestClearCallWaitOffsets()
  gSession.nestEvalSlotCount = 0
  gSession.iifNestCharge = 0
  gSession.boundEvalDepth = smBoundEvalDepthSeed
  smBoundEvalDepthSeed = 0
  gSession.syntaxCheckDepth = 0
  gSession.iifArmSyntaxCheck = 0
  gSession.syntaxCheckDeferNestedLambdas = FALSE
  SyntaxCheckClearDeferredLambdas()
  gSession.unaryLambdaEvalBodyErrorCol = 0
  gSession.unaryFuncParseErrorCol = 0
  gSession.unaryFuncBodyParseErrorCol = 0
  gSession.errorBaseCol = 1
  gSession.rootInputExpr = exprInput
  gSession.rootErrorLocationEnabled = FALSE
  gSession.rootEvalStart = 0
  gSession.rootEvalLen = 0
  gSession.parseError = FALSE
  gSession.pStream = 0
  gSession.exprStart = 0
  gSession.lastRawResultValid = FALSE
  RawResultClear(gSession.lastRawResult)
end sub

private sub RawCartesianAssignExactInt(byval n as SmInt, byref outC as RawCartesianScalar)
  outC.kind = RSK_SMINT
  outC.intValue = n
end sub

private sub RawCartesianAssignExactUInt(byval u as SmUInt, byref outC as RawCartesianScalar)
  outC.kind = RSK_SMUINT
  outC.uintValue = u
end sub

'' Imaginary uint may still fit SmInt; real path keeps full SmUInt when that is the provenance kind.
private sub RawCartesianAssignExactUIntPreferInt(byval u as SmUInt, byref outC as RawCartesianScalar)
  if u <= SM_INT_MAX_U then
    RawCartesianAssignExactInt(SmCInt(u), outC)
  else
    RawCartesianAssignExactUInt(u, outC)
  end if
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
      RawCartesianAssignExactInt(sv.exactInt, outC)
      exit sub
    end if
    if ScalarExactSmUIntValid(sv) then
      RawCartesianAssignExactUInt(sv.exactUInt, outC)
      exit sub
    end if
    if sv.scalarStorageKind = SSK_SMINT then
      RawCartesianAssignExactInt(sv.exactInt, outC)
      exit sub
    end if
    if sv.scalarStorageKind = SSK_SMUINT then
      RawCartesianAssignExactUInt(sv.exactUInt, outC)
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
    RawCartesianAssignExactInt(sv.imagExactInt, outC)
    exit sub
  end if
  if ScalarImagExactSmUIntValid(sv) then
    RawCartesianAssignExactUIntPreferInt(sv.imagExactUInt, outC)
    exit sub
  end if
  if sv.imagExactInt <> 0 orelse sv.imagExactUInt <> 0 then
    if sv.imagExactInt <> 0 then
      RawCartesianAssignExactInt(sv.imagExactInt, outC)
    else
      RawCartesianAssignExactUIntPreferInt(sv.imagExactUInt, outC)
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
  dim ans0 as EvalValue
  ValueSetSmInt(ans0, 0)
  SetAnsValue(ans0)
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

declare function Parser_TryEvaluateExCore(byref sExpr as String, byref result as SmFloat, byref resultText as String, byref isArray as Boolean, byval needResultText as Boolean) as Boolean

function Parser_TryEvaluateExRaw(byref sExpr as String, byref rawOut as RawResult) as Boolean
  dim result as SmFloat
  dim resultText as String
  dim isArray as Boolean
  if Parser_TryEvaluateExCore(sExpr, result, resultText, isArray, FALSE) = FALSE then
    RawResultClear(rawOut)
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

'' Copy ``exprInput[start1, end1Exclusive)`` with FB ``trim`` (spaces only).
'' ``leadWs`` counts leading SPACE/TAB on the raw span, matching the previous Mid walk.
'' Rejects a reversed or out-of-range span. A NULL StrPtr falls back to Mid/trim.
private sub CopyTrimmedExprSpan(byref exprInput as String, byval start1 as Integer, byval end1Exclusive as Integer, byref outStmt as String, byref leadWs as Integer)
  outStmt = ""
  leadWs = 0
  dim n as Integer = Len(exprInput)
  if start1 < 1 then start1 = 1
  if end1Exclusive > n + 1 then end1Exclusive = n + 1
  if end1Exclusive < start1 then exit sub
  dim raw0 as Integer = start1 - 1
  dim raw1 as Integer = end1Exclusive - 1
  if raw0 < 0 then raw0 = 0
  if raw1 > n then raw1 = n
  if raw0 >= raw1 then exit sub

  dim p as UByte ptr = cast(UByte ptr, StrPtr(exprInput))
  if p = 0 then
    dim rawStmt as String = Mid(exprInput, raw0 + 1, raw1 - raw0)
    outStmt = Trim(rawStmt)
    while leadWs < Len(rawStmt)
      dim wsCh as UByte = rawStmt[leadWs]
      if wsCh = CHAR_SPACE orelse wsCh = CHAR_TAB then
        leadWs += 1
      else
        exit while
      end if
    wend
    exit sub
  end if

  dim i as Integer = raw0
  while i < raw1
    dim leadCh as UByte = p[i]
    if leadCh = CHAR_SPACE orelse leadCh = CHAR_TAB then
      leadWs += 1
      i += 1
    else
      exit while
    end if
  wend

  dim t0 as Integer = raw0
  dim t1 as Integer = raw1
  while t0 < t1 andalso p[t0] = CHAR_SPACE
    t0 += 1
  wend
  while t1 > t0 andalso p[t1 - 1] = CHAR_SPACE
    t1 -= 1
  wend
  if t0 < 0 orelse t1 > n orelse t0 >= t1 then exit sub
  outStmt = Mid(exprInput, t0 + 1, t1 - t0)
end sub

private function TryEvaluateTopLevelStatements(byref exprInput as String, byref result as SmFloat, byref resultText as String, byref isArray as Boolean, byref handled as Boolean, byval needResultText as Boolean) as Boolean
  handled = FALSE
  if instr(exprInput, ";") <= 0 then return TRUE

  dim hasTopLevelSep as Boolean = FALSE
  dim scanParen as Integer = 0
  dim scanBracket as Integer = 0
  dim scanBrace as Integer = 0
  dim scanP as ZString ptr = StrPtr(exprInput)
  if scanP = 0 then return TRUE
  dim scanStart as ZString ptr = scanP
  dim scanN as Integer = Len(exprInput)
  while scanP <> 0 andalso (scanP - scanStart) >= 0 andalso (scanP - scanStart) < scanN andalso scanP[0] <> CHAR_NUL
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
  dim exprN as Integer = Len(exprInput)
  dim exprP as UByte ptr = cast(UByte ptr, StrPtr(exprInput))
  dim iStmt as Integer
  for iStmt = 1 to exprN + 1
    dim chByte as UByte
    if iStmt <= exprN then
      if exprP = 0 orelse iStmt < 1 then
        chByte = 0
      else
        chByte = exprP[iStmt - 1]
      end if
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
      dim stmt as String
      dim leadWs as Integer = 0
      CopyTrimmedExprSpan(exprInput, stmtStart, iStmt, stmt, leadWs)
      if stmt = "" then
        ' Trailing ';' already flushed the last statement; artificial EOF has nothing left.
        if iStmt > exprN andalso stmtStart > exprN then
          exit for
        end if
        SetEmptyStatementError()
        return FALSE
      end if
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
      if TryEvaluateStatementCore(stmtParse, result, resultText, isArray, stmtSuppress, needResultText) = FALSE then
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
  if NestParseStopped() then return FALSE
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

private function TryEvaluateElementAssignStatement(byref result as SmFloat, byref resultText as String, byref isArray as Boolean, byval needResultText as Boolean) as Boolean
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
  if NestParseStopped() then return FALSE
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
  if NestRunFromStreamToEnd(rhs) orelse NestParseStopped() then
    FinalizeDeferredEvalErrors()
    return FALSE
  end if
  FinalizeDeferredEvalErrors()
  if NestParseStopped() then return FALSE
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
  if needResultText then resultText = ValueToString(newV)
  isArray = TRUE
  result = 0
  CommitLastRawResult(newV)
  return TRUE
end function

'' Validate, store, and publish ``defined f(...)``. Empty-body rejection stays in the validation.
private function TryCommitDefinedUserFunction(byref fnName as String, fnParams() as String, byref body as String, byref result as SmFloat, byref resultText as String, byref isArray as Boolean, byval needResultText as Boolean) as Boolean
  dim errText as String = ""
  dim bodyCol as Integer = 0
  if TryValidateUserFunctionDefinition(fnName, fnParams(), body, errText, bodyCol) = FALSE then
    dim msg as String = StripErrorLocationSuffix(errText)
    dim bodyStartCol as Integer = 0
    if len(body) > 0 andalso len(gSession.rootInputExpr) > 0 then
      bodyStartCol = instr(gSession.rootInputExpr, body)
    end if
    dim remapCol as Integer = 0
    if bodyCol > 0 then
      remapCol = UnaryBodyErrorColumn(bodyStartCol, bodyCol, msg)
    end if
    if remapCol > 0 then
      SetParseErrorAtColumn(msg, remapCol)
    else
      SetValidationError(msg)
    end if
    return FALSE
  end if
  SetUserFunction(fnName, fnParams(), body)
  if needResultText then resultText = FB_STR_DEFINED & FormatFunctionSignatureText(fnName, fnParams())
  isArray = FALSE
  result = 0
  InvalidateLastRawResult()
  return TRUE
end function

private function TryEvaluateStatementCore(byref exprInput as String, byref result as SmFloat, byref resultText as String, byref isArray as Boolean, byval suppressTailHint as Boolean, byval needResultText as Boolean) as Boolean
  dim savedSuppressTailHint as Boolean = gSession.suppressBareFunctionTailHint
  gSession.suppressBareFunctionTailHint = suppressTailHint
  dim i as Integer, hasNonSpace as Boolean = FALSE
  dim en as Integer = Len(exprInput)
  if en > 0 then
    dim ep as UByte ptr = cast(UByte ptr, StrPtr(exprInput))
    if ep <> 0 then
      for i = 0 to en - 1
        dim c as Integer = ep[i]
        if not (c = CHAR_SPACE orelse c = CHAR_TAB orelse c = CHAR_LF orelse c = CHAR_CR) then
          hasNonSpace = TRUE
          exit for
        end if
      next i
    end if
  end if
  if hasNonSpace = FALSE then
    gSession.suppressBareFunctionTailHint = savedSuppressTailHint
    return FALSE
  end if

  gSession.pStream = StrPtr(exprInput)
  if gSession.pStream = 0 then gSession.pStream = NestStableEmptyZString()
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
            if TryCommitDefinedUserFunction(varName, lamP(), lamB, result, resultText, isArray, needResultText) = FALSE then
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
        if NestRunFromStreamToEnd(exprV) orelse NestParseStopped() then
          FinalizeDeferredEvalErrors()
          gSession.suppressBareFunctionTailHint = savedSuppressTailHint
          return FALSE
        end if
        FinalizeDeferredEvalErrors()
        if gSession.parseError = FALSE then
          RemoveUserFunctionByName(varName)
          SetVariable(varName, exprV)
          SetAnsValue(exprV)
          if needResultText then resultText = ValueToString(exprV)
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
      if TryEvaluateElementAssignStatement(result, resultText, isArray, needResultText) = FALSE then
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
            if TryCommitDefinedUserFunction(varName, fnParams(), body, result, resultText, isArray, needResultText) = FALSE then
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
  if gSession.pStream = 0 then gSession.pStream = NestStableEmptyZString()
  SkipSpaces()
  gSession.exprStart = gSession.pStream
  gSession.parseError = FALSE
  dim outV as EvalValue
  dim nestErr as Boolean = NestRunOwnedExprTail(exprInput, outV)
  '' Missing closers win; otherwise a deferred index error still beats a later eval error.
  FinalizeDeferredEvalErrors()
  if nestErr orelse NestParseStopped() orelse gSession.parseError then
    gSession.suppressBareFunctionTailHint = savedSuppressTailHint
    return FALSE
  end if
  if needResultText then resultText = ValueToString(outV)
  isArray = (outV.kind = VK_ARRAY)
  if outV.kind = VK_SCALAR then result = outV.scalar
  SetAnsValue(outV)
  CommitLastRawResult(outV)
  gSession.suppressBareFunctionTailHint = savedSuppressTailHint
  return TRUE
end function

function Parser_TryEvaluateEx(byref sExpr as String, byref result as SmFloat, byref resultText as String, byref isArray as Boolean) as Boolean
  return Parser_TryEvaluateExCore(sExpr, result, resultText, isArray, TRUE)
end function

function Parser_TryEvaluateExCore(byref sExpr as String, byref result as SmFloat, byref resultText as String, byref isArray as Boolean, byval needResultText as Boolean) as Boolean
  dim commentCut as Integer = FindLineCommentCut(sExpr)
  dim exprInput as String
  if commentCut < Len(sExpr) then
    exprInput = Left(sExpr, commentCut)
  else
    exprInput = sExpr
  end if
  dim nonemptyAfterComment as Boolean = (Len(exprInput) > 0)
  const PARSER_MAX_EXPR_LEN as Integer = 32760
  gSession.evalDepth += 1
  if gSession.evalDepth = 1 then
    ResetTopLevelEvaluationState(exprInput)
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
    if nonemptyAfterComment then
      SetEmptyStatementError()
    end if
    return FinishParserEvaluateEx(FALSE)
  end if
  if Len(exprInput) > PARSER_MAX_EXPR_LEN then
    SetExpressionTooLongError()
    return FinishParserEvaluateEx(FALSE)
  end if

  dim handledTopLevel as Boolean = FALSE
  if TryEvaluateTopLevelStatements(exprInput, result, resultText, isArray, handledTopLevel, needResultText) = FALSE then
    return FinishParserEvaluateEx(FALSE)
  end if
  if handledTopLevel then
    return FinishParserEvaluateEx(TRUE)
  end if

  if TryEvaluateStatementCore(exprInput, result, resultText, isArray, stripSuppressTailHint, needResultText) = FALSE then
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
