#pragma once

#include <cstdint>
#include <memory>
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

struct Branch;
struct Cycle;
using Statement = std::variant<Print, Store, std::unique_ptr<Branch>, std::unique_ptr<Cycle>>;
using Block = std::vector<Statement>;

enum class Relation { less, less_equal, greater, greater_equal, equal, not_equal };

struct Comparison {
    Sum left;
    Relation relation;
    Sum right;
    int line;
};

struct Branch {
    Comparison condition;
    Block then_body;
    Block else_body;
};

struct Cycle {
    Comparison condition;
    Block body;
};

struct Program {
    Block statements;
};

} // namespace frame
