`timescale 1ns/1ps

module pc_tb;
    reg  [1:0]  pc_src;
    reg  [31:0] imm_res;
    reg  [31:0] alu_res;
    reg         reset;
    reg         clk = 0;
    always #5 clk = ~clk;
    wire [31:0] pc_out;

    integer errors = 0;

    pc dut (
        .pc_src(pc_src),
        .imm_res(imm_res),
        .alu_res(alu_res[31:1]),
        .reset(reset),
        .clk(clk),
        .pc_out(pc_out)
    );

    task check(input [31:0] exp, input [8*16-1:0] name);
        begin
            if (pc_out !== exp) begin
                $display("FAIL %0s: got=%h expected=%h", name, pc_out, exp);
                errors = errors + 1;
            end else $display("PASS %0s", name);
        end
    endtask

    // set inputs on negedge, PC updates on posedge, check just after
    task pc_write(input [1:0] src, input [31:0] imm, input [31:0] alu, input re);
        begin
            @(negedge clk);
            pc_src  = src;
            imm_res = imm;
            alu_res = alu;
            reset   = re;
            @(posedge clk);
            #1;
        end
    endtask

    localparam [1:0] PC4 = 2'b00, IMM = 2'b01, ALU = 2'b10;

    initial begin
        $dumpfile("pc.vcd");
        $dumpvars(0, pc_tb);

        // 1. reset -> 0
        pc_write(PC4, 32'd0, 32'd0, 1'b1);
        check(32'h00000000, "reset");

        // 2. PC + 4
        pc_write(PC4, 32'd0, 32'd0, 1'b0);
        check(32'h00000004, "pc+4");

        // 3. PC + 4 again
        pc_write(PC4, 32'd0, 32'd0, 1'b0);
        check(32'h00000008, "pc+4 again");

        // 4. PC + imm (8 + 16 = 24)
        pc_write(IMM, 32'h00000010, 32'd0, 1'b0);
        check(32'h00000018, "pc+imm");

        // 5. PC + negative imm (24 - 8 = 16)
        pc_write(IMM, 32'hFFFFFFF8, 32'd0, 1'b0);
        check(32'h00000010, "pc+neg imm");

        // 6. JALR target, bit 0 cleared (0x101 -> 0x100)
        pc_write(ALU, 32'd0, 32'h00000101, 1'b0);
        check(32'h00000100, "jalr bit0 clear");

        // 7. reset wins over pc_src
        pc_write(IMM, 32'h00000010, 32'd0, 1'b1);
        check(32'h00000000, "reset wins");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule