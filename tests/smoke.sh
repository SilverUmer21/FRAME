#!/bin/sh
set -eu

clang=${CLANG:-clang}
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT

compile_and_run() {
    ./build/framec "$1" --emit-llvm -o "$test_dir/program.ll"
    "$clang" -Wno-override-module -x ir "$test_dir/program.ll" -o "$test_dir/program"
    "$test_dir/program" > "$test_dir/actual"
    diff -u "$2" "$test_dir/actual"
}

printf '5\n' > "$test_dir/expected"
compile_and_run examples/hello.frm "$test_dir/expected"
grep -F 'add i64 2, 3' "$test_dir/program.ll" >/dev/null

printf 'print[9 + 1 + 2]\nprint[7]\n' > "$test_dir/multiple.frm"
printf '12\n7\n' > "$test_dir/expected"
compile_and_run "$test_dir/multiple.frm" "$test_dir/expected"

printf 'print[9223372036854775807 + 1]\n' > "$test_dir/wrap.frm"
printf '%s\n' '-9223372036854775808' > "$test_dir/expected"
compile_and_run "$test_dir/wrap.frm" "$test_dir/expected"

printf '5\n9\n' > "$test_dir/expected"
compile_and_run examples/variables.frm "$test_dir/expected"

printf 'slot[x :: 9223372036854775807]\nchange[x :: x + 1]\nprint[x]\n' > "$test_dir/var-wrap.frm"
printf '%s\n' '-9223372036854775808' > "$test_dir/expected"
compile_and_run "$test_dir/var-wrap.frm" "$test_dir/expected"

cat > "$test_dir/branches.frm" <<'FRAME'
slot[x :: 2]
choose[x < 3] { change[x :: x + 5] } otherwise { print[999] }
choose[x > 9] { print[999] } otherwise { change[x :: x + 1] }
print[x]
choose[x <= 8] {
    slot[x :: x + 1]
    choose[x == 9] { print[x] }
}
print[x]
choose[x != 8] { print[999] }
choose[x >= 8] {}
choose[0 == 1] {} otherwise {}
slot[wrapped :: 9223372036854775807 + 1]
choose[wrapped < 0] { print[42] } otherwise { print[999] }
FRAME
printf '8\n9\n8\n42\n' > "$test_dir/expected"
compile_and_run "$test_dir/branches.frm" "$test_dir/expected"
grep -F 'icmp slt i64' "$test_dir/program.ll" >/dev/null
grep -F 'br i1' "$test_dir/program.ll" >/dev/null

printf '7\n' > "$test_dir/expected"
compile_and_run examples/branch.frm "$test_dir/expected"

expect_failure() {
    if ./build/framec "$test_dir/$1.frm" --emit-llvm -o "$test_dir/rejected.ll" \
        > "$test_dir/stdout" 2> "$test_dir/stderr"; then
        printf 'Expected %s to fail\n' "$1" >&2
        exit 1
    fi
    grep -F "$1.frm:$2:" "$test_dir/stderr" >/dev/null
    grep -F "$3" "$test_dir/stderr" >/dev/null
    test ! -e "$test_dir/rejected.ll"
}

printf 'print[1]\nprint[2 + ]\n' > "$test_dir/syntax.frm"
expect_failure syntax 2 'syntax error'
printf 'print[1]\n\nprint[2 @ 3]\n' > "$test_dir/character.frm"
expect_failure character 3 'unexpected character'
printf 'print[9223372036854775808]\n' > "$test_dir/range.frm"
expect_failure range 1 'out of range'
printf '\n' > "$test_dir/empty.frm"
expect_failure empty 2 'syntax error'

printf 'print[1\n' > "$test_dir/unclosed.frm"
expect_failure unclosed 2 'syntax error'

printf 'print[1]\nprint[missing]\n' > "$test_dir/undeclared.frm"
expect_failure undeclared 2 "undeclared variable 'missing'"
printf 'slot[x :: 1]\nslot[x :: 2]\n' > "$test_dir/duplicate.frm"
expect_failure duplicate 2 "duplicate variable 'x'"
printf 'change[x :: 1]\n' > "$test_dir/assignment.frm"
expect_failure assignment 1 "undeclared variable 'x'"
printf 'slot[x :: x + 1]\n' > "$test_dir/self.frm"
expect_failure self 1 "undeclared variable 'x'"

printf 'choose[1 < 2] { slot[hidden :: 1] }\nprint[hidden]\n' > "$test_dir/hidden.frm"
expect_failure hidden 2 "undeclared variable 'hidden'"
printf 'choose[1 > 2] {} otherwise { change[missing :: 1] }\n' > "$test_dir/branch-name.frm"
expect_failure branch-name 1 "undeclared variable 'missing'"
printf 'choose[1 > 2] { print[unknown] }\n' > "$test_dir/unreachable.frm"
expect_failure unreachable 1 "undeclared variable 'unknown'"
printf 'choose[1] {}\n' > "$test_dir/no-relation.frm"
expect_failure no-relation 1 'syntax error'
printf 'otherwise {}\n' > "$test_dir/stray-else.frm"
expect_failure stray-else 1 'syntax error'

cp examples/hello.frm "$test_dir/same.frm"
if ./build/framec "$test_dir/same.frm" --emit-llvm -o "$test_dir/same.frm" 2> "$test_dir/stderr"; then
    printf 'Expected compiler to protect the source file\n' >&2
    exit 1
fi
grep -F 'different file' "$test_dir/stderr" >/dev/null
cmp examples/hello.frm "$test_dir/same.frm"

printf 'FRAME smoke tests passed.\n'
