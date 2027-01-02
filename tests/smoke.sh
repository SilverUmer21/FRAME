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

printf '0\n1\n2\n3\n' > "$test_dir/expected"
compile_and_run examples/cycle.frm "$test_dir/expected"
grep -E 'br label %cycle\.cond\.' "$test_dir/program.ll" >/dev/null

cat > "$test_dir/cycles.frm" <<'FRAME'
slot[i :: 0]
slot[total :: 0]
cycle[1 == 0] { print[999] }
cycle[i < 2] {
    slot[j :: 0]
    choose[total >= 0] {
        cycle[j < 2] {
            slot[i :: i + 10]
            print[i]
            change[total :: total + 1]
            change[j :: j + 1]
        }
    }
    change[i :: i + 1]
}
print[i]
print[total]
cycle[0 > 1] {}
slot[wrapped :: 9223372036854775807 + 1]
cycle[wrapped < 0] {
    print[42]
    change[wrapped :: 0]
}
FRAME
printf '10\n10\n11\n11\n2\n4\n42\n' > "$test_dir/expected"
compile_and_run "$test_dir/cycles.frm" "$test_dir/expected"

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

printf 'cycle[0 == 1] { slot[hidden :: 2] }\nprint[hidden]\n' > "$test_dir/cycle-scope.frm"
expect_failure cycle-scope 2 "undeclared variable 'hidden'"
printf 'cycle[hidden < 2] { slot[hidden :: 0] }\n' > "$test_dir/cycle-condition.frm"
expect_failure cycle-condition 1 "undeclared variable 'hidden'"
printf 'cycle[1 == 0] { change[missing :: 1] }\n' > "$test_dir/cycle-unreachable.frm"
expect_failure cycle-unreachable 1 "undeclared variable 'missing'"
printf 'cycle[1] {}\n' > "$test_dir/cycle-syntax.frm"
expect_failure cycle-syntax 1 'syntax error'

cat > "$test_dir/arrays.frm" <<'FRAME'
slot[a :: [5, -2, -9223372036854775808]]
slot[b :: [1]]
slot[empty :: []]
print[size[empty]]
print[size[a]]
print[at[a :: at[b :: 0]]]
change[at[a :: size[b] + 1] :: at[a :: 0] + at[a :: 1]]
print[at[a :: 2]]
slot[i :: 0]
cycle[i < 2] {
    slot[a :: [at[a :: 0]]]
    print[at[a :: 0]]
    change[at[a :: 0] :: 99]
    change[i :: i + 1]
}
print[at[a :: 0]]
choose[0 == 1] { print[at[empty :: 0]] }
print[-9223372036854775808]
FRAME
printf '%s\n' 0 3 -2 3 5 5 5 -9223372036854775808 > "$test_dir/expected"
compile_and_run "$test_dir/arrays.frm" "$test_dir/expected"

expect_bounds_failure() {
    ./build/framec "$test_dir/$1.frm" --emit-llvm -o "$test_dir/program.ll"
    "$clang" -O2 -Wno-override-module -x ir "$test_dir/program.ll" -o "$test_dir/program"
    status=0
    "$test_dir/program" > "$test_dir/stdout" 2> "$test_dir/stderr" || status=$?
    test "$status" -eq 1
    test ! -s "$test_dir/stdout"
    grep -Fx "FRAME runtime error at line $2: array index $3 out of bounds (length $4)" \
        "$test_dir/stderr" >/dev/null
}

printf 'slot[a :: [1]]\nprint[at[a :: -1]]\nprint[999]\n' > "$test_dir/negative-index.frm"
expect_bounds_failure negative-index 2 -1 1
printf 'slot[a :: [1]]\nslot[i :: size[a]]\nchange[at[a :: i] :: 7]\nprint[999]\n' > "$test_dir/past-end.frm"
expect_bounds_failure past-end 3 1 1
printf 'slot[a :: []]\nprint[at[a :: 0]]\n' > "$test_dir/empty-index.frm"
expect_bounds_failure empty-index 2 0 0

printf 'slot[a :: [1]]\nprint[a]\n' > "$test_dir/array-as-int.frm"
expect_failure array-as-int 2 "expected an integer, got array 'a'"
printf 'slot[a :: [1]]\nchange[a :: 7]\n' > "$test_dir/whole-array-write.frm"
expect_failure whole-array-write 2 "expected an integer, got array 'a'"
printf 'slot[x :: 1]\nprint[size[x]]\n' > "$test_dir/scalar-size.frm"
expect_failure scalar-size 2 "expected an array, got scalar 'x'"
printf 'slot[x :: 1]\nprint[at[x :: 0]]\n' > "$test_dir/scalar-index.frm"
expect_failure scalar-index 2 "expected an array, got scalar 'x'"
printf 'slot[a :: [1]]\nslot[a :: 0]\n' > "$test_dir/duplicate-array.frm"
expect_failure duplicate-array 2 "duplicate variable 'a'"
printf 'print[-9223372036854775809]\n' > "$test_dir/negative-range.frm"
expect_failure negative-range 1 'out of range'

cat > "$test_dir/guards.frm" <<'FRAME'
slot[empty :: []]
slot[a :: [2]]
slot[i :: 0]
choose[0 == 1 && at[empty :: 0] == 1] { print[999] } otherwise { print[1] }
choose[1 == 1 && 0 == 1 && at[empty :: 0] == 1] { print[999] } otherwise { print[2] }
choose[1 == 1 && at[a :: 0] == 2 && 3 == 3] { print[3] }
cycle[i < size[a] && at[a :: i] == 2] {
    print[4]
    change[i :: i + 1]
}
cycle[0 == 1 && at[empty :: 0] == 1] { print[999] }
FRAME
printf '%s\n' 1 2 3 4 > "$test_dir/expected"
compile_and_run "$test_dir/guards.frm" "$test_dir/expected"
printf 'slot[a :: []]\nchoose[1 == 1 && at[a :: 0] == 1] {}\n' > "$test_dir/choose-rhs.frm"
expect_bounds_failure choose-rhs 2 0 0
printf 'slot[a :: []]\ncycle[1 == 1 && at[a :: 0] == 1] {}\n' > "$test_dir/cycle-rhs.frm"
expect_bounds_failure cycle-rhs 2 0 0
printf 'choose[0 == 1 && missing == 1] {}\n' > "$test_dir/guard-undeclared.frm"
expect_failure guard-undeclared 1 "undeclared variable 'missing'"

printf '%s\n' -2 1 4 4 5 > "$test_dir/expected"
compile_and_run examples/insertion-sort.frm "$test_dir/expected"
for input in '[]' '[7]' '[3, 2, 1]' '[-2, -2, 0]'; do
    sed "1c\\slot[data :: $input]" examples/insertion-sort.frm > "$test_dir/sort.frm"
    case "$input" in
        '[]') : > "$test_dir/expected" ;;
        '[7]') printf '%s\n' 7 > "$test_dir/expected" ;;
        '[3, 2, 1]') printf '%s\n' 1 2 3 > "$test_dir/expected" ;;
        '[-2, -2, 0]') printf '%s\n' -2 -2 0 > "$test_dir/expected" ;;
    esac
    compile_and_run "$test_dir/sort.frm" "$test_dir/expected"
done

cp examples/hello.frm "$test_dir/same.frm"
if ./build/framec "$test_dir/same.frm" --emit-llvm -o "$test_dir/same.frm" 2> "$test_dir/stderr"; then
    printf 'Expected compiler to protect the source file\n' >&2
    exit 1
fi
grep -F 'different file' "$test_dir/stderr" >/dev/null
cmp examples/hello.frm "$test_dir/same.frm"

printf 'FRAME smoke tests passed.\n'
