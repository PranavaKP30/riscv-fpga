module add_sub_32(
    input [31:0] a, b,
    input cin,
    output [31:0] sum,
    output cout);

    genvar i;
    wire [31:0] b_eff = b ^ {32{cin}};
    wire [31:0] cout_inter;

    add_sub instance0(.a(a[0]), .b(b_eff[0]), .cin(cin), .sum(sum[0]), .cout(cout_inter[0]));
    generate
        for (i = 1; i < 32; i = i + 1) begin
            add_sub instancei(.a(a[i]), .b(b_eff[i]), .cin(cout_inter[i-1]),
                              .sum(sum[i]), .cout(cout_inter[i]));
        end
    endgenerate

    assign cout = cout_inter[31];

endmodule