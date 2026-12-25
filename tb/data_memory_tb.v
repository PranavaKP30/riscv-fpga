`timescale 1ns/1ps

module data_memory_tb;

    reg clk = 0;
    always #5 clk = ~clk;

    reg  [3:0]  byte_we;
    reg  [31:0] addr;
    reg  [31:0] wdata;
    wire [31:0] rdata;

    integer errors = 0;

    data_memory dut (
        .clk(clk),
        .byte_we(byte_we),
        .addr(addr),
        .wdata(wdata),
        .rdata(rdata)
    );

    task check(input [31:0] exp, input [8*16-1:0] name);
        begin
            if (rdata !== exp) begin
                $display("FAIL %0s: got=%h expected=%h", name, rdata, exp);
                errors = errors + 1;
            end else $display("PASS %0s", name);
        end
    endtask

    task write_mem(input [3:0] we, input [31:0] ad, input [31:0] d);
        begin
            @(negedge clk);
            addr = ad; wdata = d; byte_we = we;
            @(posedge clk);
            #1;
            byte_we = 4'b0000;
        end
    endtask

    initial begin
        $dumpfile("data_memory.vcd");
        $dumpvars(0, data_memory_tb);

        // Init: memory starts at 0
        write_mem(4'b0000, 32'd0, 32'd0);
        check(32'h0, "Init");

        // First word
        write_mem(4'b1111, 32'd0, 32'hCAFEBABE);
        check(32'hCAFEBABE, "Fst Word");

        // Second word at a different address
        write_mem(4'b1111, 32'd8, 32'h12345678);
        check(32'h12345678, "Snd Word");

        // First word not overwritten
        write_mem(4'b0000, 32'd0, 32'd0);
        check(32'hCAFEBABE, "Fst Check");

        // Byte write (byte 2)
        write_mem(4'b0100, 32'd0, 32'h00110000);
        check(32'hCA11BABE, "Byte");

        // Halfword write (low half)
        write_mem(4'b0011, 32'd0, 32'h0000ABCD);
        check(32'hCA11ABCD, "Halfword");

        // No write when byte_we = 0
        write_mem(4'b0000, 32'd0, 32'h12345678);
        check(32'hCA11ABCD, "No write");

        // addr 2 reads the same word as addr 0
        write_mem(4'b0000, 32'd2, 32'd0);
        check(32'hCA11ABCD, "same word addr2");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule
