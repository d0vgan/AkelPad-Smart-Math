// Nest-stack stress: elevated soft cap (setMaxEvalDepthOverride) above production 128.
// Run via RunStressTests_vc2022_x64.bat (not part of regular Tests_MathParser).
//
// Abs, paren, iif, and index towers are heap-iterative, so these depths match Basic
// (STRESS_DEPTH 1280, STRESS_EXPR 400). The soft cap is still the only user-visible limit.

#include "MathParser.hpp"

#include <chrono>
#include <cstdio>
#include <functional>
#include <iostream>
#include <string>
#include <vector>

namespace {

// Match Basic stress: UDF / abs / parens at 1280, iif / index / sortby at 400.
constexpr int kStressUdf = 1280;
constexpr int kStressAbsParen = 1280;
constexpr int kStressExpr = 400;

struct TestCase {
  std::string name;
  std::function<bool(std::string&)> run;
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

std::vector<TestCase> buildStressCases() {
  std::vector<TestCase> t;

  t.push_back({"stress/1280 UDF chain with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 p.setMaxEvalDepthOverride(kStressUdf);
                 const bool ok = expectEval(p, buildUdfChainExpr(kStressUdf, false), "1", why);
                 p.setMaxEvalDepthOverride(0);
                 return ok;
               }});
  t.push_back({"stress/1280 UDF chain abs(g(x)) with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 p.setMaxEvalDepthOverride(kStressUdf);
                 const bool ok = expectEval(p, buildUdfChainExpr(kStressUdf, true), "1", why);
                 p.setMaxEvalDepthOverride(0);
                 return ok;
               }});
  t.push_back({"stress/1280 nested abs with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 p.setMaxEvalDepthOverride(kStressUdf);
                 const bool ok = expectEval(p, buildNestedAbsExpr(kStressAbsParen), "1", why);
                 p.setMaxEvalDepthOverride(0);
                 return ok;
               }});
  t.push_back({"stress/1280 nested parens with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 p.setMaxEvalDepthOverride(kStressUdf);
                 const bool ok = expectEval(p, buildNestedParenExpr(kStressAbsParen), "1", why);
                 p.setMaxEvalDepthOverride(0);
                 return ok;
               }});
#if SMARTMATH_LAMBDA_FUNCTIONS
  t.push_back({"stress/400 nested sortby lambdas with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 p.setSupportLambdaFunctions(true);
                 p.setMaxEvalDepthOverride(kStressUdf);
                 const bool ok = expectEval(p, buildNestedSortbyLambdaExpr(kStressExpr), "(1)", why);
                 p.setMaxEvalDepthOverride(0);
                 return ok;
               }});
#endif
  t.push_back({"stress/400 nested sortby UDFs with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 p.setMaxEvalDepthOverride(kStressUdf);
                 const bool ok = expectEval(p, buildNestedSortbyUdfExpr(kStressExpr), "(1)", why);
                 p.setMaxEvalDepthOverride(0);
                 return ok;
               }});
  t.push_back({"stress/400 nested iif with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 p.setMaxEvalDepthOverride(kStressUdf);
                 const bool ok = expectEval(p, buildNestedIifExpr(kStressExpr), "1", why);
                 p.setMaxEvalDepthOverride(0);
                 return ok;
               }});
  t.push_back({"stress/400 nested index with elevated nest cap", [](std::string& why) {
                 MathParser p;
                 p.setMaxEvalDepthOverride(kStressUdf);
                 const bool ok = expectEval(p, buildNestedIndexExpr(kStressExpr), "0", why);
                 p.setMaxEvalDepthOverride(0);
                 return ok;
               }});
  return t;
}

}  // namespace

int main() {
  std::cout << "=== SmartMath C++ nest-stack stress tests ===" << std::endl;
  const auto cases = buildStressCases();
  int passed = 0;
  int failed = 0;
  for (const auto& tc : cases) {
    std::string why;
    const auto t0 = std::chrono::steady_clock::now();
    const bool ok = tc.run(why);
    const double secs =
        std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
    if (ok) {
      std::cout << "[PASS] " << tc.name << " (" << formatSeconds5(secs) << " s)" << std::endl;
      ++passed;
    } else {
      std::cout << "[FAIL] " << tc.name << " -- " << why << " (" << formatSeconds5(secs) << " s)"
                << std::endl;
      ++failed;
    }
  }
  std::cout << std::endl << "=== Result ===" << std::endl;
  std::cout << "Passed: " << passed << std::endl;
  std::cout << "Failed: " << failed << std::endl;
  return failed > 0 ? 1 : 0;
}
