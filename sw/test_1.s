# ---------- I-type ALU ----------
addi  x1, x0, 5          # x1 = 5
addi  x2, x0, -3         # x2 = -3 (negative immediate)
addi  x3, x1, 10         # x3 = 15
slti  x4, x2, 0          # x4 = 1   (-3 < 0 signed)
sltiu x5, x2, 1          # x5 = 0   (0xFFFFFFFD < 1 unsigned is false)
xori  x6, x1, -1         # x6 = ~5  (bit 30 set by imm, must NOT become SUB)
ori   x7, x1, 0x30       # x7 = 0x35
andi  x8, x3, 6          # x8 = 6
slli  x9, x1, 3          # x9 = 40
srli  x10, x2, 28        # x10 = 0xF
srai  x11, x2, 1         # x11 = -2
# ---------- R-type ----------
add   x12, x1, x3        # 20
sub   x13, x1, x3        # -10
sll   x14, x1, x1        # 5 << 5 = 160
slt   x15, x2, x1        # 1
sltu  x16, x2, x1        # 0
xor   x17, x1, x3        # 10
srl   x18, x2, x1        # 0x07FFFFFF
sra   x19, x2, x1        # -1
or    x20, x1, x8        # 7
and   x21, x3, x6        # 15 & ~5 = 10
# ---------- upper immediates ----------
lui   x22, 0x12345       # 0x12345000
auipc x23, 1             # PC + 0x1000
addi  x0, x0, 99         # write to x0 must be ignored
# ---------- stores ----------
lui   x24, 0x87654
addi  x24, x24, 0x321    # x24 = 0x87654321
sw    x24, 0(x0)         # mem[0] = 0x87654321
sb    x1, 4(x0)          # mem[1] byte0 = 05
sb    x1, 7(x0)          # mem[1] byte3 = 05   -> 0x05000005
sh    x3, 8(x0)          # mem[2] low half = 000F
sh    x1, 10(x0)         # mem[2] high half = 0005 -> 0x0005000F
# ---------- loads ----------
lb    x25, 0(x0)         # 0x21
lb    x26, 3(x0)         # 0x87 sign-extended -> 0xFFFFFF87
lbu   x27, 3(x0)         # 0x87
lh    x28, 2(x0)         # 0x8765 sign-extended -> 0xFFFF8765
lhu   x29, 2(x0)         # 0x8765
lw    x30, 0(x0)         # 0x87654321
# ---------- branches: x31 counts errors, must end at 0 ----------
# taken: branch skips the error instruction
beq   x1, x1, t1
addi  x31, x31, 1
t1:
bne   x1, x3, t2
addi  x31, x31, 1
t2:
blt   x2, x1, t3         # -3 < 5 signed
addi  x31, x31, 1
t3:
bge   x1, x2, t4         # 5 >= -3 signed
addi  x31, x31, 1
t4:
bge   x1, x1, t5         # equal counts as >=
addi  x31, x31, 1
t5:
bltu  x1, x2, t6         # 5 < 0xFFFFFFFD unsigned
addi  x31, x31, 1
t6:
bgeu  x2, x1, t7         # 0xFFFFFFFD >= 5 unsigned
addi  x31, x31, 1
t7:
# not taken: a wrong jump lands on the error instruction
beq   x1, x3, e1
jal   x0, n1
e1:
addi  x31, x31, 1
n1:
bne   x1, x1, e2
jal   x0, n2
e2:
addi  x31, x31, 1
n2:
blt   x1, x2, e3         # 5 < -3 is false
jal   x0, n3
e3:
addi  x31, x31, 1
n3:
bge   x2, x1, e4         # -3 >= 5 is false
jal   x0, n4
e4:
addi  x31, x31, 1
n4:
bltu  x2, x1, e5         # 0xFFFFFFFD < 5 is false
jal   x0, n5
e5:
addi  x31, x31, 1
n5:
bgeu  x1, x2, e6         # 5 >= 0xFFFFFFFD is false
jal   x0, n6
e6:
addi  x31, x31, 1
n6:
# ---------- function call: JAL + JALR ----------
jal   x24, func          # x24 = return address
sw    x3, 16(x0)         # runs only after a correct return: mem[4] = 15
halt:
beq   x0, x0, halt       # stop here
func:
sw    x1, 12(x0)         # mem[3] = 5 proves the function ran
jalr  x0, 0(x24)         # return