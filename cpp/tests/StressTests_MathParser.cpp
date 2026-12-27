// Nest-stack stress: elevated soft cap (setMaxEvalDepthOverride) above production 96.
// Run via RunStressTests_vc2022_x64.bat (not part of regular Tests_MathParser).
//
// Abs, paren, iif, index, multi-arg Call, and HO towers are heap-iterative, so these depths
// match Basic (STRESS_DEPTH 1280, STRESS_EXPR 400). The soft cap is still the only
// user-visible limit for trampolined shapes. Residual recursive evalExpr paths keep a
// fixed OS-recursion ceiling that the override does not raise.

#include "MathParser.hpp"
#include "tests/HostStackConsume.hpp"

#include <chrono>
#include <cstdio>
#include <cstring>
#include <functional>
#include <iostream>
#include <string>
#include <vector>

namespace {

// Match Basic stress: UDF / abs / parens at 1280, iif / index / sortby / filter / pow at 400.
constexpr int kStressUdf = 1280;
constexpr int kStressAbsParen = 1280;
constexpr int kStressExpr = 400;

struct TestCase {
  std::string name;
  std::function<bool(std::string&)> run;
};

struct MaxEvalDepthOverrideGuard {
  MathParser& parser;
  explicit MaxEvalDepthOverrideGuard(MathParser& p, int depth) : parser(p) {
    parser.setMaxEvalDepthOverride(depth);
  }
  ~MaxEvalDepthOverrideGuard() { parser.setMaxEvalDepthOverride(0); }
  MaxEvalDepthOverrideGuard(const MaxEvalDepthOverrideGuard&) = delete;
  MaxEvalDepthOverrideGuard& operator=(const MaxEvalDepthOverrideGuard&) = delete;
};

// Seconds before the dot; five fractional digits (ms + rounded us).
std::string formatSeconds5(double secs) {
  char buf[64];
  std::snprintf(buf, sizeof(buf), "%.4f", secs);
  return buf;
}

bool expectEval(MathParser& p, const std::string& expr, const std::string& expected, std::string& why) {
  p.parseAndEvaluate(expr);
  if (!p.getError().empty()) {
    why = "unexpected error: " + p.getError();
    return false;
  }
  const std::string actual = p.getResult();
  if (actual != expected) {
    why = "expected \"" + expected + "\", got \"" + actual + "\"";
    return false;
  }
  return true;
}

bool expectEvalErrorContains(
    MathParser& p, const std::string& expr, const std::string& needle, std::string& why) {
  p.parseAndEvaluate(expr);
  const std::string err = p.getError();
  if (err.empty()) {
    why = "expected error containing \"" + needle + "\", got success \"" + p.getResult() + "\"";
    return false;
  }
  if (err.find(needle) == std::string::npos) {
    why = "expected error containing \"" + needle + "\", got \"" + err + "\"";
    return false;
  }
  return true;
}

std::string buildUdfChainExpr(int depth, bool wrapAbs) {
  std::string expr;
  for (int i = 1; i <= depth; ++i) {
    if (i < depth) {
      const std::string call = "f" + std::to_string(i + 1) + "(x)";
      expr += "f" + std::to_string(i) + "(x)=" + (wrapAbs ? "abs(" + call + ")" : call) + "; ";
    } else {
      expr += "f" + std::to_string(i) + "(x)=x; ";
    }
  }
  expr += "f1(1)";
  return expr;
}

std::string buildNestedAbsExpr(int depth) {
  std::string expr = "1";
  for (int i = 0; i < depth; ++i) {
    expr = "abs(" + expr + ")";
  }
  return expr;
}

std::string buildNestedParenExpr(int depth) {
  std::string expr = "1";
  for (int i = 0; i < depth; ++i) {
    expr = "(" + expr + ")";
  }
  return expr;
}

std::string buildNestedIifExpr(int depth) {
  std::string expr = "1";
  for (int i = 0; i < depth; ++i) {
    expr = "iif(1," + expr + ",0)";
  }
  return expr;
}

// unpack(1) is a single-arg Call tower. Nested unpack(unpack(...)) stays 1.
std::string buildNestedUnpackExpr(int depth) {
  std::string expr = "1";
  for (int i = 0; i < depth; ++i) {
    expr = "unpack(" + expr + ")";
  }
  return expr;
}

// range(1, 901) is 1..900. unpack flattens that to 900 call items when expanded.
std::string buildWideUnpackExpr() {
  return "unpack(range(1,901))";
}

// Unused unpack(1/0) must stay unevaluated on every nested 3-arg iif.
std::string buildNestedIifUnusedUnpackDiv0Expr(int depth) {
  std::string expr = "1";
  for (int i = 0; i < depth; ++i) {
    expr = "iif(1," + expr + ",unpack(1/0))";
  }
  return expr;
}

// Selected unpack-formed arm stays expandable through nested 3-arg iif.
std::string buildNestedIifSelectedUnpackPowExpr(int depth) {
  std::string expr = "unpack(2,3)";
  for (int i = 0; i < depth; ++i) {
    expr = "iif(1," + expr + ",0)";
  }
  return "pow(" + expr + ")";
}

// 1-arg iif expands a sole unpack of (1, inner, 20) and keeps the inner result.
std::string buildNestedIifSoleUnpackExpr(int depth) {
  std::string expr = "iif(unpack(1,10,20))";
  for (int i = 1; i < depth; ++i) {
    expr = "iif(unpack(1," + expr + ",20))";
  }
  return expr;
}

// Unused pow of an assigned two-item unpack stays valid on every nested iif.
std::string buildNestedIifUnusedAssignedPowExpr(int depth) {
  std::string expr = "10";
  for (int i = 0; i < depth; ++i) {
    expr = "iif(1," + expr + ",pow(upv))";
  }
  return expr;
}

std::string buildNestedIndexExpr(int depth) {
  std::string expr = "0";
  for (int i = 0; i < depth; ++i) {
    expr = "a[" + expr + "]";
  }
  return "a=(0,1); " + expr;
}

std::string buildNestedSortbyLambdaExpr(int depth) {
  std::string expr;
  for (int i = 0; i < depth; ++i) {
    expr += "sortby((1), x:";
  }
  expr += "x";
  for (int i = 0; i < depth; ++i) {
    expr += ")";
  }
  return expr;
}

std::string buildNestedFilterLambdaExpr(int depth) {
  std::string expr;
  for (int i = 0; i < depth; ++i) {
    expr += "filter((1), x:";
  }
  expr += "1";
  for (int i = 0; i < depth; ++i) {
    expr += ")";
  }
  return expr;
}

// Fair compare to nested sortby lambdas: each UDF body is sortby((1), nextUDF).
std::string buildNestedSortbyUdfExpr(int depth) {
  std::string expr;
  for (int i = 1; i <= depth; ++i) {
    if (i < depth) {
      expr += "f" + std::to_string(i) + "(x)=sortby((1), f" + std::to_string(i + 1) + "); ";
    } else {
      expr += "f" + std::to_string(i) + "(x)=x; ";
    }
  }
  expr += "f1(1)";
  return expr;
}

std::string buildNestedFilterUdfExpr(int depth) {
  std::string expr;
  for (int i = 1; i <= depth; ++i) {
    if (i < depth) {
      expr += "f" + std::to_string(i) + "(x)=filter((1), f" + std::to_string(i + 1) + "); ";
    } else {
      expr += "f" + std::to_string(i) + "(x)=1; ";
    }
  }
  expr += "f1(1)";
  return expr;
}

std::string buildNestedPowCallExpr(int depth) {
  std::string expr = "2";
  for (int i = 0; i < depth; ++i) {
    expr = "pow(" + expr + ",0)";
  }
  return expr;
}

std::string buildNestedAddChainExpr(int depth) {
  std::string expr = "1";
  for (int i = 0; i < depth; ++i) {
    expr += "+1";
  }
  return expr;
}

std::vector<TestCase> buildStressCases() {
  std::vector<TestCase> t;

  t.push_back({"stress/1280 UDF chain with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(p, buildUdfChainExpr(kStressUdf, false), "1", why);
               }});
  t.push_back({"stress/1280 UDF chain abs(g(x)) with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(p, buildUdfChainExpr(kStressUdf, true), "1", why);
               }});
  t.push_back({"stress/1280 nested abs with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(p, buildNestedAbsExpr(kStressAbsParen), "1", why);
               }});
  t.push_back({"stress/1280 nested parens with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(p, buildNestedParenExpr(kStressAbsParen), "1", why);
               }});
  t.push_back({"stress/400 nested ** still hits the OS recursion ceiling under elevated nest cap", [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 std::string expr = "2";
                 for (int i = 0; i < kStressExpr; ++i) expr = "2**" + expr;
                 return expectEvalErrorContains(p, expr, "max evaluation depth reached (96)", why);
               }});
#if SMARTMATH_LAMBDA_FUNCTIONS
  t.push_back({"stress/400 nested sortby lambdas with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 p.setSupportLambdaFunctions(true);
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(p, buildNestedSortbyLambdaExpr(kStressExpr), "(1)", why);
               }});
  t.push_back({"stress/400 nested filter lambdas with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 p.setSupportLambdaFunctions(true);
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(p, buildNestedFilterLambdaExpr(kStressExpr), "(1)", why);
               }});
#endif
  t.push_back({"stress/400 nested sortby UDFs with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(p, buildNestedSortbyUdfExpr(kStressExpr), "(1)", why);
               }});
  t.push_back({"stress/400 nested filter UDFs with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(p, buildNestedFilterUdfExpr(kStressExpr), "(1)", why);
               }});
  t.push_back({"stress/400 nested iif with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(p, buildNestedIifExpr(kStressExpr), "1", why);
               }});
  t.push_back({"stress/400 nested index with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(p, buildNestedIndexExpr(kStressExpr), "0", why);
               }});
  // Multi-arg Call first-arg spines heap-parse, including wide extra arguments.
  t.push_back({"stress/400 nested pow Call with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(p, buildNestedPowCallExpr(kStressExpr), "1", why);
               }});
  t.push_back({"stress/1280 nested unpack with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(p, buildNestedUnpackExpr(kStressAbsParen), "1", why);
               }});
  t.push_back({"stress/wide unpack flatten length 900", [](std::string& why) {
                 MathParser p;
                 return expectEval(p, "len(" + buildWideUnpackExpr() + ")", "900", why);
               }});
  t.push_back({"stress/wide unpack sum 405450", [](std::string& why) {
                 MathParser p;
                 return expectEval(p, "sum(" + buildWideUnpackExpr() + ")", "405450", why);
               }});
  t.push_back({"stress/UDF wide unpack sum 405450", [](std::string& why) {
                 MathParser p;
                 return expectEval(p, "uwf()=" + buildWideUnpackExpr() + "; sum(uwf())", "405450", why);
               }});
#if SMARTMATH_LAMBDA_FUNCTIONS
  t.push_back({"stress/lambda wide unpack sum 405450", [](std::string& why) {
                 MathParser p;
                 p.setSupportLambdaFunctions(true);
                 return expectEval(p, "uwfl=():" + buildWideUnpackExpr() + "; sum(uwfl())", "405450", why);
               }});
#endif
  t.push_back({"stress/400 nested iif unused unpack(1/0) with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(p, buildNestedIifUnusedUnpackDiv0Expr(kStressExpr), "1", why);
               }});
  t.push_back({"stress/400 nested iif selected unpack pow with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(p, buildNestedIifSelectedUnpackPowExpr(kStressExpr), "8", why);
               }});
  t.push_back({"stress/400 nested 1-arg iif unpack with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(p, buildNestedIifSoleUnpackExpr(kStressExpr), "10", why);
               }});
  t.push_back({"stress/400 nested iif unused assigned unpack with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(
                     p, "upv=unpack(1,2); " + buildNestedIifUnusedAssignedPowExpr(kStressExpr), "10",
                     why);
               }});
  t.push_back({"stress/unselected unpack abs arm succeeds under elevated soft cap", [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEval(
                     p, "iif(1, 0, unpack(" + buildNestedAbsExpr(kStressExpr) + "))", "0", why);
               }});
  t.push_back({"stress/400 add-chain hits OS recursion ceiling under elevated soft cap",
               [](std::string& why) {
                 MathParser p;
                 MaxEvalDepthOverrideGuard guard(p, kStressUdf);
                 return expectEvalErrorContains(
                     p, buildNestedAddChainExpr(kStressExpr), "max evaluation depth reached", why);
               }});
  t.push_back({"stress/unselected abs arm succeeds under elevated soft cap", [](std::string& why) {
                 MathParser p;
                 // Smoke locks production failure; here override lifts soft-cap at depth 98.
                 constexpr int kOk = 98;
                 MaxEvalDepthOverrideGuard guard(p, kStressExpr);
                 std::string arm = "1";
                 for (int i = 0; i < kOk; ++i) arm = "abs(" + arm + ")";
                 return expectEval(p, "iif(1, 0, " + arm + ")", "0", why);
               }});
#if SMARTMATH_LAMBDA_FUNCTIONS
  t.push_back({"stress/HO nested f(g) under elevated soft cap", [](std::string& why) {
                 MathParser p;
                 p.setSupportLambdaFunctions(true);
                 MaxEvalDepthOverrideGuard guard(p, kStressExpr);
                 return expectEval(
                     p, "f(x)=x; g(x)=x; filter((3,1,2), x:f(g(x))); sortby((3,1,2), x:f(g(x)))",
                     "(1, 2, 3)", why);
               }});
#endif
  t.push_back({"stress/deep UDF body punch integrity under elevated soft cap", [](std::string& why) {
                 MathParser p;
                 // Body syntax-check soft-cap; stay under production 96 (override may not lift that path).
                 constexpr int kBodyPunchDepth = 80;
                 MaxEvalDepthOverrideGuard guard(p, kStressExpr);
                 std::string body = "x";
                 for (int i = 0; i < kBodyPunchDepth; ++i) body = "abs(" + body + ")";
                 if (!expectEval(p, "f(x)=" + body + "; f(1)", "1", why)) return false;
                 return expectEval(p, "f(3)", "3", why);
               }});
  return t;
}

}  // namespace

int runStressTests(int argc, char** argv) {
  std::cout << "=== SmartMath C++ nest-stack stress tests ===" << std::endl;
  const auto cases = buildStressCases();
  const char* only = nullptr;
  for (int i = 1; i < argc; ++i) {
    if (std::strcmp(argv[i], "--only") == 0 && i + 1 < argc) {
      only = argv[++i];
    }
  }
  int passed = 0;
  int failed = 0;
  int ran = 0;
  for (const auto& tc : cases) {
    if (only != nullptr && tc.name.find(only) == std::string::npos) {
      continue;
    }
    ++ran;
    std::cout << "[RUN] " << tc.name << std::endl;
    std::cout.flush();
    std::string why;
    const auto t0 = std::chrono::steady_clock::now();
    const bool ok = tc.run(why);
    const double secs =
        std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
    if (ok) {
      std::cout << "[PASS] " << tc.name << " (" << formatSeconds5(secs) << "s)" << std::endl;
      ++passed;
    } else {
      std::cout << "[FAIL] " << tc.name << ": " << why << " (" << formatSeconds5(secs) << "s)"
                << std::endl;
      ++failed;
    }
    std::cout.flush();
  }
  if (only != nullptr && ran == 0) {
    std::cout << "No stress case matched --only " << only << std::endl;
    return 1;
  }
  std::cout << "Passed: " << passed << "  Failed: " << failed << std::endl;
  return failed == 0 ? 0 : 1;
}

int main(int argc, char** argv) {
  return runAfterHostStackConsume(runStressTests, argc, argv);
}
