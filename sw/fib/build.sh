#!/bin/bash
# Build fib.c into fib.hex for the RV32I CPU. Run from sw/fib/.
set -e
PREFIX=riscv64-unknown-elf

# 1. compile + link for plain RV32I, no standard library
$PREFIX-gcc -march=rv32i -mabi=ilp32 -O1 -nostdlib -ffreestanding \
    -T link.ld crt0.s fib.c -o fib.elf

# 2. raw machine code
$PREFIX-objcopy -O binary fib.elf fib.bin

# 3. one 32-bit hex word per line (little-endian) for $readmemh
od -An -v -tx4 -w4 fib.bin | tr -d ' ' > fib.hex

# 4. human-readable disassembly
$PREFIX-objdump -d fib.elf > fib.dump

echo "built fib.hex ($(wc -l < fib.hex) instructions)"
