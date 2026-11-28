# Test 12 - R-type compare and logic (not in the MS2 set): SLT, SLTU, XOR, OR, AND
    addi x1, x0, -5          # 0xFFFFFFFB
    addi x2, x0, 3
    slt  x3, x1, x2          # -5 < 3            -> 1
    slt  x4, x2, x1          # 3 < -5            -> 0
    sltu x5, x1, x2          # 0xFFFFFFFB < 3    -> 0 (unsigned)
    sltu x6, x2, x1          # 3 < 0xFFFFFFFB    -> 1
    xor  x7, x1, x2          # 0xFFFFFFF8
    or   x8, x1, x2          # 0xFFFFFFFB
    and  x9, x1, x2          # 3
    slt  x10, x1, x1         # equal             -> 0
    sltu x11, x0, x2         # 0 < 3 (snez)      -> 1
    lui  x12, 0x80000        # MIN_INT
    slt  x13, x12, x2        # MIN_INT < 3       -> 1
    sltu x14, x12, x2        # 0x80000000 < 3    -> 0
done: ebreak
