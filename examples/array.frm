slot[data :: [5, -2, 4]]
slot[i :: 0]
slot[total :: 0]
change[at[data :: 0] :: 3]
cycle[i < size[data]] {
    change[total :: total + at[data :: i]]
    change[i :: i + 1]
}
print[total]
