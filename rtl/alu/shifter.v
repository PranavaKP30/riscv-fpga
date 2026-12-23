module shifter(
    input [31:0] data_in, 
    input [4:0] shamt,
    output [31:0] sll_out, srl_out, sra_out);
    
    assign sll_out[31:0] = data_in[31:0] << shamt[4:0];
    assign srl_out[31:0] = data_in[31:0] >> shamt[4:0];
    assign sra_out[31:0] = $signed(data_in[31:0]) >>> shamt[4:0];
    
endmodule
