module logic_unit (
    input [31:0] a, b,
    output [31:0] and_out, or_out, xor_out);
    
    assign and_out = a[31:0] & b[31:0];
    assign or_out = a[31:0] | b[31:0];
    assign xor_out = a[31:0] ^ b[31:0];
    
endmodule
