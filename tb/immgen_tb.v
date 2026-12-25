`timescale 1ns/1ps

module immgen_tb;

    reg  [31:0] instr;
    reg  [2:0]  imm_type;
    wire [31:0] imm;

    integer errors = 0;

    immgen dut (
        .instr(instr[31:7]),
        .imm_type(imm_type),
        .imm(imm)
    );

    task check(input [31:0] in, input [2:0] t, input [31:0] exp, input [8*16-1:0] name);
        begin
            instr = in; imm_type = t;
            #1;   // let the output update before checking
            if (imm !== exp) begin
                $display("FAIL %0s: instr=%h type=%b got=%h expected=%h", name, instr, imm_type, imm, exp);
                errors = errors + 1;
            end else $display("PASS %0s", name);
        end
    endtask

    localparam [2:0] I = 3'b000, S = 3'b001, B = 3'b010, U = 3'b011, J = 3'b100;

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        // ---------- I-type ----------
        check(32'h00500093, I, 32'h00000005, "I addi +5");
        check(32'hFFF00093, I, 32'hFFFFFFFF, "I addi -1");

        // ---------- S-type ----------
        check(32'h0020A423, S, 32'h00000008, "S sw +8");
        check(32'hFE20AE23, S, 32'hFFFFFFFC, "S sw -4");

        // ---------- B-type ----------
        check(32'h00209463, B, 32'h00000008, "B bne +8");
        check(32'hFE000EE3, B, 32'hFFFFFFFC, "B beq -4");

        // ---------- U-type ----------
        check(32'h123450B7, U, 32'h12345000, "U lui 0x12345");
        check(32'h800000B7, U, 32'h80000000, "U lui 0x80000");
        check(32'h00001097, U, 32'h00001000, "U auipc 1");

        // ---------- J-type ----------
        check(32'h010000EF, J, 32'h00000010, "J jal +16");
        check(32'hFFDFF0EF, J, 32'hFFFFFFFC, "J jal -4");

        // ---------- invalid type -> 0 ----------
        check(32'hFFFFFFFF, 3'b111, 32'h00000000, "invalid type");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule