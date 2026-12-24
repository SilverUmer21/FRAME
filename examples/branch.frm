slot[score :: 2]
choose[score < 3] {
    change[score :: score + 5]
} otherwise {
    change[score :: 0]
}
print[score]
