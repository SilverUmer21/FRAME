slot[count :: 0]
cycle[count < 3] {
    print[count]
    change[count :: count + 1]
}
print[count]
