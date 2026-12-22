module register_file (
	input clk,
	input w_e,
    input [4:0] wadd, radd1, radd2, 
    input [31:0] wdata,
    output [31:0] rdata1, rdata2);
    
    reg [31:0] regs [31:0];
    
    integer i;
    
    initial begin
        for(i = 0; i < 32; i = i + 1) begin
            regs[i] = 32'b0;
        end
    end
    
    always @(posedge clk) begin
        regs[wadd[4:0]][31:0] <= (w_e && (wadd[4:0] != 5'b0)) ? wdata[31:0] : regs[wadd[4:0]][31:0];
    end
    
    assign rdata1[31:0] = regs[radd1[4:0]][31:0];
    assign rdata2[31:0] = regs[radd2[4:0]][31:0];
    
endmodule
