`timescale 1ns/1ps

module register_file_tb;

    reg         clk = 0;
    always #5 clk = ~clk;

    reg         w_e;
    reg  [4:0]  wadd, radd1, radd2;
    reg  [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    integer errors = 0;

    register_file dut (
        .clk(clk),
        .w_e(w_e),
        .wadd(wadd),
        .radd1(radd1),
        .radd2(radd2),
        .wdata(wdata),
        .rdata1(rdata1),
        .rdata2(rdata2)
    );

    // write: set inputs on negedge, write on posedge, then turn w_e off
    task write_reg(input [4:0] ad, input [31:0] d, input we);
        begin
            @(negedge clk);
            wadd = ad; wdata = d; w_e = we;
            @(posedge clk);
            #1;
            w_e = 1'b0;
        end
    endtask

    // read both ports (combinational) and check
    task check(input [4:0] r1, input [4:0] r2, input [31:0] exp1, input [31:0] exp2,
               input [8*16-1:0] name);
        begin
            radd1 = r1; radd2 = r2;
            #1;
            if (rdata1 !== exp1 || rdata2 !== exp2) begin
                $display("FAIL %0s: rdata1 got=%h exp=%h | rdata2 got=%h exp=%h",
                         name, rdata1, exp1, rdata2, exp2);
                errors = errors + 1;
            end else $display("PASS %0s", name);
        end
    endtask

    initial begin
        $dumpfile("register_file.vcd");
        $dumpvars(0, register_file_tb);

        w_e = 0; wadd = 0; wdata = 0; radd1 = 0; radd2 = 0;

        // 1. everything starts at 0
        check(5'd5, 5'd31, 32'h0, 32'h0, "starts at 0");

        // 2. write and read back
        write_reg(5'd1, 32'hCAFEBABE, 1'b1);
        check(5'd1, 5'd0, 32'hCAFEBABE, 32'h0, "write x1");

        // 3. x0 can't be written
        write_reg(5'd0, 32'h12345678, 1'b1);
        check(5'd0, 5'd0, 32'h0, 32'h0, "x0 stays 0");

        // 4. two read ports at once
        write_reg(5'd2, 32'h0000AAAA, 1'b1);
        write_reg(5'd3, 32'h0000BBBB, 1'b1);
        check(5'd2, 5'd3, 32'h0000AAAA, 32'h0000BBBB, "two ports");

        // 5. no write when w_e = 0
        write_reg(5'd1, 32'hFFFFFFFF, 1'b0);
        check(5'd1, 5'd1, 32'hCAFEBABE, 32'hCAFEBABE, "no write w_e=0");

        // 6. highest register
        write_reg(5'd31, 32'h0BADF00D, 1'b1);
        check(5'd31, 5'd1, 32'h0BADF00D, 32'hCAFEBABE, "x31");

        // 7. overwrite
        write_reg(5'd1, 32'h00000042, 1'b1);
        check(5'd1, 5'd2, 32'h00000042, 32'h0000AAAA, "overwrite x1");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule