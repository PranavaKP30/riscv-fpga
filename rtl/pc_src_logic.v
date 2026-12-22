module pc_src_logic(
    input jal, jalr, branch, taken,
    output [1:0] pc_src);

    assign pc_src = (jalr)            ? 2'b10 :
                    (jal)             ? 2'b01 :
                    (branch && taken) ? 2'b01 : 2'b00;

endmodule
