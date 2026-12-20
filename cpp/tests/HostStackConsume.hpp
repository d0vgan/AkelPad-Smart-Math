#pragma once

#include <cstddef>

// Emulate a host that already used 600 kB of the native stack. Keep the
// process default stack size; occupy pages in 4 kB frames so each frame
// stays small, then run the test entry while those frames remain live.
constexpr std::size_t kHostStackConsumeBytes = 600u * 1024u;
constexpr std::size_t kHostStackConsumePage = 4096u;

inline int consumeHostStackThenRun(std::size_t bytesToConsume,
                                   int (*run)(int, char**),
                                   int argc,
                                   char** argv) {
  volatile unsigned char page[kHostStackConsumePage];
  page[0] = static_cast<unsigned char>(bytesToConsume);
  page[kHostStackConsumePage - 1u] = 1;
  int rc = 0;
  if (bytesToConsume > kHostStackConsumePage) {
    rc = consumeHostStackThenRun(bytesToConsume - kHostStackConsumePage, run, argc, argv);
  } else {
    rc = run(argc, argv);
  }
  page[0] = static_cast<unsigned char>(page[0] + static_cast<unsigned char>(rc));
  return rc;
}

inline int runAfterHostStackConsume(int (*run)(int, char**), int argc, char** argv) {
  return consumeHostStackThenRun(kHostStackConsumeBytes, run, argc, argv);
}
