# riscv-fpga

A RISC-V (RV32I) CPU written from scratch in Verilog. It's verified in simulation, from individual modules up to compiled C code.

---

## 1. Project scope

The goal is to design a RISC-V CPU from the ground up, verify it thoroughly, and grow it step by step:

1. **Single-cycle RV32I CPU** (done)
2. **Pipelined CPU** (5 stages, with hazard detection and forwarding)
3. **Running on an FPGA board**

**Current status:**
- The single-cycle core is complete and passes every test:
  - a testbench for each module
  - a test that runs every RV32I instruction on the full CPU
  - a Fibonacci program written in C, compiled with RISC-V GCC, that runs on the CPU
- Lint-clean under Verilator (`-Wall`).

**Supported:** all 37 RV32I user-level instructions:
- R-type ALU ops (`add`, `sub`, `sll`, `slt`, `sltu`, `xor`, `srl`, `sra`, `or`, `and`)
- I-type ALU ops
- Loads (`lb`, `lh`, `lw`, `lbu`, `lhu`)
- Stores (`sb`, `sh`, `sw`)
- All 6 branches
- `jal`, `jalr`, `lui`, `auipc`

**Not supported yet:**
- `fence`, `ecall`/`ebreak`, CSRs
- Misaligned memory accesses

---

## 2. RTL and datapath

### How it works

Every instruction finishes in one clock cycle:

1. The **PC** sends an address to **instruction memory**, which returns the instruction.
2. The **decoder** reads the opcode and sets every control signal.
3. The **register file** reads `rs1` and `rs2`, and the **immediate generator** builds the immediate for the instruction format (I, S, B, U or J).
4. The **ALU** computes a result:
   - Input A is `rs1`, or the PC (for `auipc`).
   - Input B is `rs2`, or the immediate.
5. **Data memory** is read or written at the ALU result address:
   - The **store unit** picks which bytes to write.
   - The **load extender** picks the right byte or halfword and sign- or zero-extends it.
6. The **writeback mux** picks what goes back into `rd`.
7. **Next-PC logic** picks the next PC on the clock edge.

### Modules (`rtl/`)

| File | Purpose |
|---|---|
| `cpu.v` | Top level. Wires all modules together, plus the writeback mux |
| `pc.v` | Program counter. Next PC is PC+4, PC+imm (branch/jal), or `{alu_result[31:1], 0}` (jalr) |
| `pc_src_logic.v` | Picks the next-PC source from `jal`, `jalr`, `branch` and `taken` |
| `instr_memory.v` | 1024-word instruction memory loaded with `$readmemh` |
| `decoder.v` | Opcode → control signals (`alu_ctrl`, ALU input selects, `imm_type`, `reg_write`, `mem_we`, `wr_src`, `branch`, `jal`, `jalr`) |
| `register_file.v` | 32 × 32-bit registers, 2 read ports, 1 write port. Writes to x0 are ignored |
| `immgen.v` | Builds sign-extended I/S/B/U/J immediates |
| `branch_logic.v` | Evaluates `beq`, `bne`, `blt`, `bge`, `bltu`, `bgeu` |
| `store_unit.v` | Generates per-byte write enables and shifts store data into position for `sb`, `sh`, `sw` |
| `data_memory.v` | 1024-word data memory with byte write enables |
| `load_extender.v` | Selects and extends data for `lb`, `lh`, `lw`, `lbu`, `lhu` |
| `alu/alu.v` | ALU: add, sub, shifts, set-less-than, logic |
| `alu/add_sub_32.v`, `alu/add_sub.v` | 32-bit ripple-carry adder/subtractor built from 1-bit full adders |
| `alu/shifter.v` | SLL, SRL, SRA |
| `alu/comparator.v` | Signed and unsigned less-than |
| `alu/logic_unit.v` | AND, OR, XOR |

### Control encoding

**`alu_ctrl` = `{funct7[5], funct3}`**

| Op | ADD | SUB | SLL | SLT | SLTU | XOR | SRL | SRA | OR | AND |
|---|---|---|---|---|---|---|---|---|---|---|
| Code | 0000 | 1000 | 0001 | 0010 | 0011 | 0100 | 0101 | 1101 | 0110 | 0111 |

For I-type instructions, `funct7[5]` only counts for shifts (`funct3 = 101`). Otherwise an immediate with bit 30 set (like `xori x6, x1, -1`) would turn into a SUB.

**Writeback (`wr_src`):**

| Code | Written to `rd` |
|---|---|
| `00` | ALU result |
| `01` | Load data |
| `10` | PC+4 (`jal`, `jalr`) |
| `11` | Immediate (`lui`) |

### Memory map

Instruction and data memory are separate (Harvard architecture), each 4 KB.

- Code starts at address 0.
- In compiled programs, the stack starts at the top of data memory (0x1000) and grows down.

---

## 3. Module testbenches (`tb/`)

Every module has its own self-checking testbench:
- Each check compares the output to an expected value with `!==`, so X and Z values are caught too.
- It prints PASS or FAIL per check and gives a total at the end.
- Combinational modules get a `#1` delay to settle before checking.
- Clocked modules change their inputs on the falling edge and check after the rising edge.

| Testbench | What it covers |
|---|---|
| `alu_tb.v` | All 10 operations, including negative results, signed vs unsigned compares, and arithmetic vs logical right shift |
| `branch_logic_tb.v` | All 6 branch types, taken and not taken, including signed vs unsigned cases |
| `decoder_tb.v` | Control signals for 28 instructions across every opcode type |
| `immgen_tb.v` | All 5 immediate formats, positive and negative |
| `register_file_tb.v` | Writes, both read ports, write enable, and that x0 stays 0 |
| `data_memory_tb.v` | Word and single-byte writes with byte enables |
| `store_unit_tb.v` | `sb` at all 4 byte offsets, `sh` at both halves, `sw`, and no write when `mem_we` is low |
| `load_extender_tb.v` | All 5 load types at different offsets, including sign extension |
| `pc_tb.v` | Reset, PC+4, branch/jal offset, jalr target |
| `pc_src_logic_tb.v` | Next-PC selection for each combination of `jal`, `jalr`, `branch` and `taken` |
| `instr_memory_tb.v` | Loading a hex file and reading words back by address |

Run a module testbench from the repo root, for example:

```bash
iverilog -o alu_sim rtl/alu/*.v tb/alu_tb.v && vvp alu_sim
```

---

## 4. Full CPU tests

### Full instruction test (`sw/test_1.hex`, `tb/cpu_tb.v`)

A 74-instruction program that runs every RV32I instruction on the full CPU. `test_1.s` is the commented assembly source.

**What it covers:**
- **ALU:** all I-type and R-type operations, with values chosen so signed and unsigned results differ (for example x2 = -3).
- **`lui` / `auipc`:** `auipc` proves the PC is used as an ALU input.
- **x0:** a write to x0 is ignored.
- **Stores:** `sb` at byte 0 and byte 3, `sh` at the low and high halves, and `sw`.
- **Loads:** all 5 load types on data chosen to show sign extension (0x87 → 0xFFFFFF87).
- **Branches:** all 6 types, each both taken and not taken. Any wrong decision adds 1 to x31, so x31 must end at 0.
- **Function call:** `jal` saves the return address and the function stores a marker. `jalr` returns, and a store after the return is only reached if the return worked.

**How the testbench checks it:**
- It waits for the program's halt instruction, with a timeout.
- It then checks all 31 registers, x0, and 5 memory words straight through the design hierarchy (`dut.u_regfile.regs[...]`, `dut.u_dmem.words[...]`).
- Expected values come from a separate instruction-level reference model, not from the CPU itself.

```bash
iverilog -o cpu_sim rtl/*.v rtl/alu/*.v tb/cpu_tb.v && vvp cpu_sim
```

### Compiled C: Fibonacci (`sw/fib/`, `tb/fib_tb.v`)

A C program compiled with `riscv64-unknown-elf-gcc` for plain RV32I that runs on the CPU. It writes the first 12 Fibonacci numbers to data memory.

| File | Role |
|---|---|
| `fib.c` | The program. Writes results through a `volatile` pointer to 0x100 and uses only locals, because the memories are separate |
| `crt0.s` | Startup code: sets the stack pointer to 0x1000, calls `main`, then loops forever (`j .`) |
| `link.ld` | Linker script that puts the code at address 0 with `crt0` first |
| `build.sh` | Compiles (`-march=rv32i -mabi=ilp32 -O1 -nostdlib`), converts to `fib.hex`, and writes the disassembly to `fib.dump` |

**How the testbench checks it:**
- It waits for the halt loop (`0000006F`).
- It then checks memory words 64–75 against 0, 1, 1, 2 … 89, and checks that `main` returned 0 in `a0`.
- The program finishes in 80 cycles.

```bash
sudo apt install gcc-riscv64-unknown-elf   # once
cd sw/fib && ./build.sh && cd ../..
iverilog -o fib_sim rtl/*.v rtl/alu/*.v tb/fib_tb.v && vvp fib_sim
```

Waveforms are written to `cpu_tb.vcd` and `fib_tb.vcd`. Open them with `gtkwave`.

---

## 5. What's next

- **Pipeline the core:** 5 stages (IF, ID, EX, MEM, WB), with:
  - forwarding to resolve data hazards
  - a stall for load-use hazards
  - flushes on taken branches and jumps
- **FPGA:** synthesize the design and run it on a board.
- **More verification:** run the official `riscv-tests` suite, and add more compiled C programs.

---

## Tools

- **Simulation:** Icarus Verilog, with GTKWave for waveforms
- **Lint:** Verilator (`verilator --lint-only -Wall rtl/*.v rtl/alu/*.v --top-module cpu`)
- **Software:** RISC-V GNU toolchain (`riscv64-unknown-elf-gcc`)