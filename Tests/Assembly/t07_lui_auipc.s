# Test 7 - LUI and AUIPC: U-immediate placement, AUIPC adds its own PC
    lui   x1, 0x12345
    auipc x2, 0
    auipc x3, 1
    lui   x4, 0x80000
    addi  x5, x4, -1
done: ebreak
