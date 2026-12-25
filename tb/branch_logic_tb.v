`timescale 1ns/1ps

module branch_logic_tb;

    reg  [2:0]  sel;
    reg  [31:0] in_1, in_2;
    wire        taken;

    branch_logic dut (
        .sel(sel),
        .in_1(in_1),
        .in_2(in_2),
        .taken(taken)
    );

    integer errors = 0;

    task check(input exp, input [8*16-1:0] name);
        begin
            if (taken !== exp) begin
                $display("FAIL %0s: in_1=%h in_2=%h got=%b expected=%b", name, in_1, in_2, taken, exp);
                errors = errors + 1;
            end else $display("PASS %0s", name);
        end
    endtask

    initial begin
        $dumpfile("branch_logic.vcd");
        $dumpvars(0, branch_logic_tb);

        // BEQ equal
        sel = 3'b000; in_1 = 32'd5; in_2 = 32'd5; #1;
        check(1'b1, "BEQ equal");

        // BEQ not equal
        sel = 3'b000; in_1 = 32'd5; in_2 = 32'd6; #1;
        check(1'b0, "BEQ not equal");

        // BNE
        sel = 3'b001; in_1 = 32'd5; in_2 = 32'd6; #1;
        check(1'b1, "BNE");

        // BLT signed: -1 < 1
        sel = 3'b100; in_1 = 32'hFFFFFFFF; in_2 = 32'd1; #1;
        check(1'b1, "BLT signed");

        // BGE signed: 1 >= -1
        sel = 3'b101; in_1 = 32'd1; in_2 = 32'hFFFFFFFF; #1;
        check(1'b1, "BGE signed");

        // BGE equal
        sel = 3'b101; in_1 = 32'd7; in_2 = 32'd7; #1;
        check(1'b1, "BGE equal");

        // BLTU: 0xFFFFFFFF < 1 unsigned is false
        sel = 3'b110; in_1 = 32'hFFFFFFFF; in_2 = 32'd1; #1;
        check(1'b0, "BLTU");

        // BGEU: 0xFFFFFFFF >= 1 unsigned is true
        sel = 3'b111; in_1 = 32'hFFFFFFFF; in_2 = 32'd1; #1;
        check(1'b1, "BGEU");

        // invalid funct3 -> not taken
        sel = 3'b010; in_1 = 32'd5; in_2 = 32'd5; #1;
        check(1'b0, "invalid funct3");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule
