module pc(
    input [1:0] pc_src, 
    input [31:0] imm_res, 
    input [31:1] alu_res,
	input clk, reset,
    output reg [31:0] pc_out);
    
    localparam [1:0] regular = 2'b0,
    				 imm = 2'b01,
    				 alu = 2'b10;
    
    always @(posedge clk) begin
        if (reset) pc_out <= 32'b0;
        else begin 
                case (pc_src) 
                regular: pc_out[31:0] <= pc_out[31:0] + 32'd4;
                imm: pc_out[31:0] <= pc_out[31:0] + imm_res;
                alu: pc_out[31:0] <= {alu_res[31:1], 1'b0};
                default: pc_out[31:0] <= pc_out[31:0] + 32'd4;
        	endcase
        end
    end
    
endmodule
