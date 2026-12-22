module comparator(
    input [31:0] a, b,
    output reg [31:0] slt_out, sltu_out);

    always @(*) begin        
        sltu_out[31:0] = (a[31:0] < b[31:0]) ? 32'd1 : 32'd0;
        slt_out[31:0] = ($signed(a[31:0]) < $signed(b[31:0])) ? 32'd1 : 32'd0;
    end
    
endmodule
