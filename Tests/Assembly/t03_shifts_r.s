# Test 3 - R-type shifts: shift by 31, 32, 33 (only the low 5 bits count)
    addi x1, x0, -1
    addi x2, x0, 31
    sll  x3, x1, x2
    srl  x4, x1, x2
    sra  x5, x1, x2
    addi x6, x0, 32
    sll  x7, x1, x6
    addi x6, x0, 33
    srl  x8, x1, x6
done: ebreak
