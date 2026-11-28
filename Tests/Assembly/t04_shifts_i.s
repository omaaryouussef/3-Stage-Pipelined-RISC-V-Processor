# Test 4 - I-type shifts: zero shift, shift by 31, logical vs arithmetic
    addi x1, x0, -1
    slli x2, x1, 31
    srli x3, x1, 31
    srai x4, x1, 31
    slli x5, x1, 0
    srli x6, x2, 1
    srai x7, x2, 31
done: ebreak
