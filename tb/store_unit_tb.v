`timescale 1ns/1ps

module store_unit_tb;

    reg         mem_we;
    reg  [31:0] data_in;
    reg  [1:0]  sel, addr_lo;
    wire [3:0]  byte_we;
    wire [31:0] store_data;

    integer errors = 0;

    store_unit dut (
        .mem_we(mem_we),
        .data_in(data_in),
        .sel(sel),
        .addr_lo(addr_lo),
        .byte_we(byte_we),
        .store_data(store_data)
    );

    // checks byte_we and store_data
    task check(input we, input [1:0] s, input [1:0] lo,
               input [3:0] exp_we, input [31:0] exp_data, input [8*16-1:0] name);
        begin
            mem_we = we; sel = s; addr_lo = lo;
            #1;
            if (byte_we !== exp_we || store_data !== exp_data) begin
                $display("FAIL %0s: byte_we got=%b exp=%b | store_data got=%h exp=%h",
                         name, byte_we, exp_we, store_data, exp_data);
                errors = errors + 1;
            end else $display("PASS %0s", name);
        end
    endtask

    // checks only byte_we (store_data doesn't matter when nothing is written)
    task check_no_write(input we, input [1:0] s, input [1:0] lo, input [8*16-1:0] name);
        begin
            mem_we = we; sel = s; addr_lo = lo;
            #1;
            if (byte_we !== 4'b0000) begin
                $display("FAIL %0s: byte_we got=%b expected=0000", name, byte_we);
                errors = errors + 1;
            end else $display("PASS %0s", name);
        end
    endtask

    localparam [1:0] SB = 2'b00, SH = 2'b01, SW = 2'b10;

    initial begin
        $dumpfile("store_unit.vcd");
        $dumpvars(0, store_unit_tb);

        data_in = 32'hAABBCCDD;

        // ---------- SB ----------
        check(1, SB, 2'b00, 4'b0001, 32'h000000DD, "SB byte0");
        check(1, SB, 2'b01, 4'b0010, 32'h0000DD00, "SB byte1");
        check(1, SB, 2'b10, 4'b0100, 32'h00DD0000, "SB byte2");
        check(1, SB, 2'b11, 4'b1000, 32'hDD000000, "SB byte3");

        // ---------- SH ----------
        check(1, SH, 2'b00, 4'b0011, 32'h0000CCDD, "SH low");
        check(1, SH, 2'b10, 4'b1100, 32'hCCDD0000, "SH high");

        // ---------- SW ----------
        check(1, SW, 2'b00, 4'b1111, 32'hAABBCCDD, "SW");

        // ---------- no writes ----------
        check_no_write(0, SW, 2'b00, "not a store");
        check_no_write(0, SB, 2'b01, "not a store SB");
        check_no_write(1, SW, 2'b01, "misaligned SW");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule