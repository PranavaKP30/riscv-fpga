module add_sub_32(
    input [31:0] a, b,
    input cin,
    output [31:0] sum, 
    output cout);
	
    genvar i;
    wire cout_inter[31:0];
    
    add_sub instance0(.a(a[0]), .b(b[0]), .cin(cin), .sum(sum[0]), .cout(cout_inter[0]));
    
    generate
        for (i = 1; i < 32; i = i + 1) begin
            add_sub instancei(.a(a[i]), .b(b[i]), .cin(cout_inter[i-1]), .sum(sum[i]), .cout(cout_inter[i]));
        end
    endgenerate
    
    assign cout = cout_inter[31];
    
endmodule
