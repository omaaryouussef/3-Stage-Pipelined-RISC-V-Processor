# Test 13 - I-type compare and logic (not in the MS2 set): SLTI, SLTIU, XORI, ORI, ANDI
    addi  x1, x0, -5         # 0xFFFFFFFB
    addi  x2, x0, 1
    slti  x3, x1, -4         # -5 < -4                 -> 1
    slti  x4, x1, -5         # -5 < -5                 -> 0
    sltiu x5, x1, -1         # 0xFFFFFFFB < 0xFFFFFFFF -> 1 (imm sign-extended, then unsigned)
    sltiu x6, x0, 1          # seqz                    -> 1
    xori  x7, x1, -1         # NOT -5                  -> 4
    ori   x8, x2, 2047       # 0x7FF
    ori   x9, x0, -2048      # 0xFFFFF800
    andi  x10, x1, 255       # 0xFB
    andi  x11, x1, -2048     # 0xFFFFF800
    xori  x12, x2, 0x555     # 0x554
done: ebreak
