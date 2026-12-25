`timescale 1ns/1ps

module alu_tb;
    // inputs are regs and outputs are wires
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;

    integer errors = 0;

    alu dut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result)
    );

    task check(input [31:0] exp, input [8*16-1:0] name);
        begin
            if (result !== exp) begin
                $display("FAIL %0s: a=%h b=%h got=%h expected=%h", name, a, b, result, exp);
                errors = errors + 1;
            end else $display("PASS %0s", name);
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        // ADD
        a = 32'd3; b = 32'd4; alu_ctrl = 4'b0000; #1;
        check(32'd7, "ADD");

        // ADD wrap
        a = 32'hFFFFFFFF; b = 32'd1; alu_ctrl = 4'b0000; #1;
        check(32'd0, "ADD wrap");

        // SUB
        a = 32'd10; b = 32'd3; alu_ctrl = 4'b1000; #1;
        check(32'd7, "SUB");

        // SUB negative: 3 - 7 = -4
        a = 32'd3; b = 32'd7; alu_ctrl = 4'b1000; #1;
        check(32'hFFFFFFFC, "SUB neg");

        // AND
        a = 32'hF0F0; b = 32'hFF00; alu_ctrl = 4'b0111; #1;
        check(32'hF000, "AND");

        // OR
        a = 32'hF0F0; b = 32'h0F0F; alu_ctrl = 4'b0110; #1;
        check(32'hFFFF, "OR");

        // XOR
        a = 32'hFFFF; b = 32'h0F0F; alu_ctrl = 4'b0100; #1;
        check(32'hF0F0, "XOR");

        // SLL: 1 << 4 = 0x10
        a = 32'd1; b = 32'd4; alu_ctrl = 4'b0001; #1;
        check(32'h10, "SLL");

        // SLL only uses low 5 bits of b: 0x24 -> shift by 4
        a = 32'd1; b = 32'h24; alu_ctrl = 4'b0001; #1;
        check(32'h10, "SLL low5");

        // SRL
        a = 32'h80000000; b = 32'd4; alu_ctrl = 4'b0101; #1;
        check(32'h08000000, "SRL");

        // SRA (keeps sign bit)
        a = 32'h80000000; b = 32'd4; alu_ctrl = 4'b1101; #1;
        check(32'hF8000000, "SRA");

        // SLT true: -1 < 1 (signed)
        a = 32'hFFFFFFFF; b = 32'd1; alu_ctrl = 4'b0010; #1;
        check(32'd1, "SLT true");

        // SLT false: 5 < 3
        a = 32'd5; b = 32'd3; alu_ctrl = 4'b0010; #1;
        check(32'd0, "SLT false");

        // SLTU: 0xFFFFFFFF < 1 (unsigned) is false
        a = 32'hFFFFFFFF; b = 32'd1; alu_ctrl = 4'b0011; #1;
        check(32'd0, "SLTU");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule
