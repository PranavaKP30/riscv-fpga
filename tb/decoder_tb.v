`timescale 1ns/1ps

module decoder_tb;

    reg  [31:0] instr;

    wire [3:0] alu_ctrl;
    wire       alu_src_a, alu_src_b;
    wire [2:0] imm_type;
    wire       reg_write, mem_we;
    wire [1:0] wr_src;
    wire       branch, jal, jalr;

    decoder dut (
        .instr(instr),
        .alu_ctrl(alu_ctrl),
        .alu_src_a(alu_src_a),
        .alu_src_b(alu_src_b),
        .imm_type(imm_type),
        .reg_write(reg_write),
        .mem_we(mem_we),
        .wr_src(wr_src),
        .branch(branch),
        .jal(jal),
        .jalr(jalr)
    );

    // All outputs packed into one 16-bit value:
    // alu_ctrl(4) | src_a(1) | src_b(1) | imm_type(3) | reg_write(1) | mem_we(1) | wr_src(2) | branch | jal | jalr
    wire [15:0] ctrl = {alu_ctrl, alu_src_a, alu_src_b, imm_type,
                        reg_write, mem_we, wr_src, branch, jal, jalr};

    integer errors = 0;

    task check(input [31:0] ins, input [15:0] exp, input [8*24-1:0] name);
        begin
            instr = ins;
            #1;
            if (ctrl !== exp) begin
                $display("FAIL %0s (instr=%h)", name, ins);
                $display("     got      alu=%b a=%b b=%b imm=%b rw=%b mw=%b wr=%b br=%b jal=%b jalr=%b",
                         ctrl[15:12], ctrl[11], ctrl[10], ctrl[9:7], ctrl[6], ctrl[5], ctrl[4:3], ctrl[2], ctrl[1], ctrl[0]);
                $display("     expected alu=%b a=%b b=%b imm=%b rw=%b mw=%b wr=%b br=%b jal=%b jalr=%b",
                         exp[15:12], exp[11], exp[10], exp[9:7], exp[6], exp[5], exp[4:3], exp[2], exp[1], exp[0]);
                errors = errors + 1;
            end else
                $display("PASS %0s", name);
        end
    endtask

    initial begin
        $dumpfile("decoder.vcd");
        $dumpvars(0, decoder_tb);

        //                                 alu  a b imm rw mw wr br j jr
        // ---------- R-type ----------
        check(32'h002081B3, 16'b0000_0_0_000_1_0_00_0_0_0, "add  x3,x1,x2");
        check(32'h402081B3, 16'b1000_0_0_000_1_0_00_0_0_0, "sub  x3,x1,x2");
        check(32'h002091B3, 16'b0001_0_0_000_1_0_00_0_0_0, "sll  x3,x1,x2");
        check(32'h0020A1B3, 16'b0010_0_0_000_1_0_00_0_0_0, "slt  x3,x1,x2");
        check(32'h0020B1B3, 16'b0011_0_0_000_1_0_00_0_0_0, "sltu x3,x1,x2");
        check(32'h0020C1B3, 16'b0100_0_0_000_1_0_00_0_0_0, "xor  x3,x1,x2");
        check(32'h0020D1B3, 16'b0101_0_0_000_1_0_00_0_0_0, "srl  x3,x1,x2");
        check(32'h4020D1B3, 16'b1101_0_0_000_1_0_00_0_0_0, "sra  x3,x1,x2");
        check(32'h0020E1B3, 16'b0110_0_0_000_1_0_00_0_0_0, "or   x3,x1,x2");
        check(32'h0020F1B3, 16'b0111_0_0_000_1_0_00_0_0_0, "and  x3,x1,x2");

        // ---------- I-type ALU ----------
        check(32'h00500093, 16'b0000_0_1_000_1_0_00_0_0_0, "addi x1,x0,5");
        check(32'hFFF00093, 16'b0000_0_1_000_1_0_00_0_0_0, "addi x1,x0,-1 (not SUB)");
        check(32'hFFF0C093, 16'b0100_0_1_000_1_0_00_0_0_0, "xori x1,x1,-1 (bit30=1)");
        check(32'h00409093, 16'b0001_0_1_000_1_0_00_0_0_0, "slli x1,x1,4");
        check(32'h0040D093, 16'b0101_0_1_000_1_0_00_0_0_0, "srli x1,x1,4");
        check(32'h4040D093, 16'b1101_0_1_000_1_0_00_0_0_0, "srai x1,x1,4");

        // ---------- Loads ----------
        check(32'h0080A283, 16'b0000_0_1_000_1_0_01_0_0_0, "lw   x5,8(x1)");
        check(32'h0000C283, 16'b0000_0_1_000_1_0_01_0_0_0, "lbu  x5,0(x1)");

        // ---------- Stores ----------
        check(32'h0020A423, 16'b0000_0_1_001_0_1_00_0_0_0, "sw   x2,8(x1)");
        check(32'h00208023, 16'b0000_0_1_001_0_1_00_0_0_0, "sb   x2,0(x1)");

        // ---------- Branches ----------
        check(32'hFE000EE3, 16'b0000_0_0_010_0_0_00_1_0_0, "beq  x0,x0,-4");
        check(32'h00209463, 16'b0000_0_0_010_0_0_00_1_0_0, "bne  x1,x2,8");

        // ---------- Jumps ----------
        check(32'h010000EF, 16'b0000_0_0_100_1_0_10_0_1_0, "jal  x1,16");
        check(32'h00008067, 16'b0000_0_1_000_1_0_10_0_0_1, "jalr x0,0(x1)");

        // ---------- Upper immediates ----------
        check(32'h123450B7, 16'b0000_0_0_011_1_0_11_0_0_0, "lui  x1,0x12345");
        check(32'h00001097, 16'b0000_1_1_011_1_0_00_0_0_0, "auipc x1,1");

        // ---------- Unknown opcodes: everything off ----------
        check(32'h00000000, 16'b0000_0_0_000_0_0_00_0_0_0, "unknown 0x00000000");
        check(32'hFFFFFFFF, 16'b0000_0_0_000_0_0_00_0_0_0, "unknown 0xFFFFFFFF");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule