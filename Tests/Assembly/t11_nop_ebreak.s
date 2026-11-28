# Test 11 - FENCE treated as NOP, EBREAK freezes the PC
    addi x1, x0, 5
    .word 0x0000000F          # fence (as in the document) -> NOP
    addi x1, x1, 3
done: ebreak
    addi x1, x1, 100          # must never run
