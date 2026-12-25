`timescale 1ns/1ps
// Runs the compiled C Fibonacci program (sw/fib/fib.hex) and checks its output.
module fib_tb;
    reg clk = 0;
    reg reset = 1;
    integer errors = 0;
    integer cycles;
    integer i;
    reg [31:0] expected [0:11];

    cpu dut (.clk(clk), .reset(reset));
    defparam dut.u_imem.MEM_FILE = "sw/fib/fib.hex";

    always #5 clk = ~clk;   // 10 ns clock

    initial begin
        $dumpfile("fib_tb.vcd");
        $dumpvars(0, fib_tb);

        expected[0]  = 0;  expected[1]  = 1;  expected[2]  = 1;  expected[3]  = 2;
        expected[4]  = 3;  expected[5]  = 5;  expected[6]  = 8;  expected[7]  = 13;
        expected[8]  = 21; expected[9]  = 34; expected[10] = 55; expected[11] = 89;

        repeat (2) @(posedge clk);
        #1 reset = 0;

        // main returns to crt0, which loops on "j halt" (jal x0,0 = 0000006F)
        cycles = 0;
        while (dut.instr !== 32'h0000006F && cycles < 1000) begin
            @(posedge clk);
            #1;
            cycles = cycles + 1;
        end
        if (cycles == 1000) begin
            $display("TIMEOUT: program never reached halt, PC = %h", dut.pc_out);
            errors = errors + 1;
        end else
            $display("Program finished in %0d cycles", cycles);

        // results are at byte address 0x100 = data memory word 64
        for (i = 0; i < 12; i = i + 1) begin
            if (dut.u_dmem.words[64 + i] !== expected[i]) begin
                $display("FAIL fib[%0d]: got %0d, expected %0d", i, dut.u_dmem.words[64 + i], expected[i]);
                errors = errors + 1;
            end else
                $display("PASS fib[%0d] = %0d", i, expected[i]);
        end

        // main should also return 0 in a0 (x10)
        if (dut.u_regfile.regs[10] !== 32'd0) begin
            $display("FAIL main return value: got %h, expected 0", dut.u_regfile.regs[10]);
            errors = errors + 1;
        end else
            $display("PASS main returned 0");

        if (errors == 0) $display("ALL FIB TESTS PASSED");
        else             $display("%0d FIB TESTS FAILED", errors);
        $finish;
    end
endmodule
