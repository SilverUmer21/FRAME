#pragma once

#include <cstdint>
#include <memory>
#include <string>
#include <variant>
#include <vector>

namespace frame {

struct Sum;
struct Index {
    std::string name;
    std::unique_ptr<Sum> offset;
    int line;
};
struct Size {
    std::string name;
    int line;
};
using Operand = std::variant<std::int64_t, std::string, Index, Size>;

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

struct Array {
    std::string name;
    std::vector<Sum> values;
    int line;
};

struct ElementStore {
    Index target;
    Sum value;
};

struct Branch;
struct Cycle;
using Statement = std::variant<Print, Store, Array, ElementStore, std::unique_ptr<Branch>, std::unique_ptr<Cycle>>;
using Block = std::vector<Statement>;

enum class Relation { less, less_equal, greater, greater_equal, equal, not_equal };

struct Comparison {
    Sum left;
    Relation relation;
    Sum right;
    int line;
};

struct Branch {
    std::vector<Comparison> condition;
    Block then_body;
    Block else_body;
};

struct Cycle {
    std::vector<Comparison> condition;
    Block body;
};

struct Program {
    Block statements;
};

} // namespace frame
