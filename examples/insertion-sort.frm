slot[data :: [5, -2, 4, 4, 1]]
slot[i :: 1]
cycle[i < size[data]] {
    slot[key :: at[data :: i]]
    slot[j :: i + -1]
    cycle[j >= 0 && at[data :: j] > key] {
        change[at[data :: j + 1] :: at[data :: j]]
        change[j :: j + -1]
    }
    change[at[data :: j + 1] :: key]
    change[i :: i + 1]
}
change[i :: 0]
cycle[i < size[data]] {
    print[at[data :: i]]
    change[i :: i + 1]
}
