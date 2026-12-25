`timescale 1ns/1ps

module pc_src_logic_tb;

    reg        jal, jalr, branch, taken;
    wire [1:0] pc_src;

    integer errors = 0;

    pc_src_logic dut (
        .jal(jal),
        .jalr(jalr),
        .branch(branch),
        .taken(taken),
        .pc_src(pc_src)
    );

    task check(input j, input jr, input br, input tk, input [1:0] exp, input [8*20-1:0] name);
        begin
            jal = j; jalr = jr; branch = br; taken = tk;
            #1;
            if (pc_src !== exp) begin
                $display("FAIL %0s: jal=%b jalr=%b branch=%b taken=%b got=%b expected=%b",
                         name, jal, jalr, branch, taken, pc_src, exp);
                errors = errors + 1;
            end else $display("PASS %0s", name);
        end
    endtask

    initial begin
        $dumpfile("pc_src_logic.vcd");
        $dumpvars(0, pc_src_logic_tb);

        //     jal jalr br tk  expected
        check(0,  0,   0, 0, 2'b00, "normal");
        check(0,  0,   0, 1, 2'b00, "taken ignored");
        check(0,  0,   1, 0, 2'b00, "branch not taken");
        check(0,  0,   1, 1, 2'b01, "branch taken");
        check(1,  0,   0, 0, 2'b01, "jal");
        check(0,  1,   0, 0, 2'b10, "jalr");
        check(1,  1,   1, 1, 2'b10, "jalr priority");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule