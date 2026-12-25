# Startup code: runs first, at address 0.
    .section .text.start
    .globl _start
_start:
    li   sp, 0x1000        # stack starts at the top of data memory (4 KB) and grows down
    call main              # jump to main, return address saved in ra (x1)
halt:
    j    halt              # main returned: loop forever (jal x0, 0 = 0000006F)
