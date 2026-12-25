`timescale 1ns/1ps

module load_extender_tb;

    reg  [31:0] rdata;
    reg  [1:0]  addr_lo;
    reg  [2:0]  sel;
    wire [31:0] load_data;

    integer errors = 0;

    load_extender dut (
        .rdata(rdata),
        .addr_lo(addr_lo),
        .sel(sel),
        .load_data(load_data)
    );

    task check(input [2:0] s, input [1:0] lo, input [31:0] exp, input [8*16-1:0] name);
        begin
            sel = s; addr_lo = lo;
            #1;
            if (load_data !== exp) begin
                $display("FAIL %0s: sel=%b addr_lo=%b got=%h expected=%h", name, sel, addr_lo, load_data, exp);
                errors = errors + 1;
            end else $display("PASS %0s", name);
        end
    endtask

    localparam [2:0] LB = 3'b000, LH = 3'b001, LW = 3'b010, LBU = 3'b100, LHU = 3'b101;

    initial begin
        $dumpfile("load_extender.vcd");
        $dumpvars(0, load_extender_tb);

        // bytes: [3]=80  [2]=FF  [1]=7F  [0]=01
        rdata = 32'h80FF7F01;

        // ---------- LB (sign-extend byte) ----------
        check(LB,  2'b00, 32'h00000001, "LB byte0 +");
        check(LB,  2'b01, 32'h0000007F, "LB byte1 +");
        check(LB,  2'b10, 32'hFFFFFFFF, "LB byte2 -");
        check(LB,  2'b11, 32'hFFFFFF80, "LB byte3 -");

        // ---------- LBU (zero-extend byte) ----------
        check(LBU, 2'b11, 32'h00000080, "LBU byte3");
        check(LBU, 2'b10, 32'h000000FF, "LBU byte2");

        // ---------- LH (sign-extend halfword) ----------
        check(LH,  2'b00, 32'h00007F01, "LH low +");
        check(LH,  2'b10, 32'hFFFF80FF, "LH high -");

        // ---------- LHU (zero-extend halfword) ----------
        check(LHU, 2'b10, 32'h000080FF, "LHU high");

        // ---------- LW (full word) ----------
        check(LW,  2'b00, 32'h80FF7F01, "LW");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule