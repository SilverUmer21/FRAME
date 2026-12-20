#pragma once

#include <cstdint>
#include <vector>

namespace frame {

// The initial expression grammar is a nonempty sum of integer literals.
// Keep the operands in source order, without a deep tree for long sums.
struct Sum {
    std::vector<std::int64_t> terms;
};

struct Print {
    Sum value;
};

struct Program {
    std::vector<Print> statements;
};

} // namespace frame
