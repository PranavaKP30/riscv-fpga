`timescale 1ns/1ps

module instr_memory_tb;

    reg [31:0] pc;
    wire [31:0] instr;

    integer errors = 0;

    instr_memory #(.MEM_FILE("tb/imem_test.hex")) dut(
        .pc(pc),
        .instr(instr)
    );

    task check(input [31:0] ad, input [31:0] exp, input [8*16-1:0] name);
        begin
            pc = ad;
            #1;
            if(exp !== instr) begin
                $display("FAIL %0s: pc addr=%h got=%h expected=%h", name, pc, instr, exp);
                errors = errors + 1;
            end else $display("PASS %0s", name);
        end
    endtask

    initial begin
        $dumpfile("instr_memory.vcd");
        $dumpvars(0, instr_memory_tb);

        check(32'd0, 32'h11111111, "Word0");
        check(32'd4, 32'h22222222, "Word1");
        check(32'd8, 32'h33333333, "Word2");
        check(32'hC, 32'hCAFEBABE, "Word3");
        check(32'd2, 32'h11111111, "Low bits ignored");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule