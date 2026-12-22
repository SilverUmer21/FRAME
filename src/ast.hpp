#pragma once

#include <cstdint>
#include <string>
#include <variant>
#include <vector>

namespace frame {

using Operand = std::variant<std::int64_t, std::string>;

// Keep operands in source order without a deep tree for long sums.
struct Sum {
    std::vector<Operand> terms;
};

struct Print {
    Sum value;
    int line;
};

struct Store {
    std::string name;
    Sum value;
    int line;
    bool declaration;
};

struct Program {
    std::vector<std::variant<Print, Store>> statements;
};

} // namespace frame
