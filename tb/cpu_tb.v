`timescale 1ns/1ps
module cpu_tb;
    reg clk = 0;
    reg reset = 1;
    integer errors = 0;
    integer cycles;

    cpu dut (.clk(clk), .reset(reset));
    defparam dut.u_imem.MEM_FILE = "sw/test_1.hex";

    always #5 clk = ~clk;   // 10 ns clock

    task check_reg(input [4:0] r, input [31:0] expected, input [8*16-1:0] name);
        begin
            if (dut.u_regfile.regs[r] !== expected) begin
                $display("FAIL x%0d (%0s): got %h, expected %h", r, name, dut.u_regfile.regs[r], expected);
                errors = errors + 1;
            end else
                $display("PASS x%0d (%0s) = %h", r, name, expected);
        end
    endtask

    task check_mem(input [9:0] w, input [31:0] expected, input [8*16-1:0] name);
        begin
            if (dut.u_dmem.words[w] !== expected) begin
                $display("FAIL mem[%0d] (%0s): got %h, expected %h", w, name, dut.u_dmem.words[w], expected);
                errors = errors + 1;
            end else
                $display("PASS mem[%0d] (%0s) = %h", w, name, expected);
        end
    endtask

    initial begin
        $dumpfile("cpu_tb.vcd");
        $dumpvars(0, cpu_tb);

        repeat (2) @(posedge clk);
        #1 reset = 0;

        // program halts at PC 0x11C (beq x0,x0,0); wait for it, with a timeout
        cycles = 0;
        while (dut.pc_out !== 32'h0000011C && cycles < 500) begin
            @(posedge clk);
            cycles = cycles + 1;
        end
        if (cycles == 500) begin
            $display("TIMEOUT: never reached halt, PC = %h", dut.pc_out);
            errors = errors + 1;
        end
        repeat (2) @(posedge clk);
        #1;

        check_reg( 0, 32'h00000000, "x0 stays 0");
        check_reg( 1, 32'h00000005, "addi 5");
        check_reg( 2, 32'hFFFFFFFD, "addi -3");
        check_reg( 3, 32'h0000000F, "addi x1+10");
        check_reg( 4, 32'h00000001, "slti");
        check_reg( 5, 32'h00000000, "sltiu");
        check_reg( 6, 32'hFFFFFFFA, "xori");
        check_reg( 7, 32'h00000035, "ori");
        check_reg( 8, 32'h00000006, "andi");
        check_reg( 9, 32'h00000028, "slli");
        check_reg(10, 32'h0000000F, "srli");
        check_reg(11, 32'hFFFFFFFE, "srai");
        check_reg(12, 32'h00000014, "add");
        check_reg(13, 32'hFFFFFFF6, "sub");
        check_reg(14, 32'h000000A0, "sll");
        check_reg(15, 32'h00000001, "slt");
        check_reg(16, 32'h00000000, "sltu");
        check_reg(17, 32'h0000000A, "xor");
        check_reg(18, 32'h07FFFFFF, "srl");
        check_reg(19, 32'hFFFFFFFF, "sra");
        check_reg(20, 32'h00000007, "or");
        check_reg(21, 32'h0000000A, "and");
        check_reg(22, 32'h12345000, "lui");
        check_reg(23, 32'h00001058, "auipc");
        check_reg(24, 32'h00000118, "jal link");
        check_reg(25, 32'h00000021, "lb");
        check_reg(26, 32'hFFFFFF87, "lb sign");
        check_reg(27, 32'h00000087, "lbu");
        check_reg(28, 32'hFFFF8765, "lh sign");
        check_reg(29, 32'h00008765, "lhu");
        check_reg(30, 32'h87654321, "lw");
        check_reg(31, 32'h00000000, "branch errors");
        check_mem(0, 32'h87654321, "sw");
        check_mem(1, 32'h05000005, "sb x2");
        check_mem(2, 32'h0005000F, "sh x2");
        check_mem(3, 32'h00000005, "sw in func");
        check_mem(4, 32'h0000000F, "sw after ret");

        if (errors == 0) $display("ALL CPU TESTS PASSED");
        else             $display("%0d CPU TESTS FAILED", errors);
        $finish;
    end
endmodule