module branch_logic(
    input [2:0] sel,
    input [31:0] in_1, in_2,
	output reg taken);
    
    localparam [2:0] BEQ  = 3'b000,
                     BNE  = 3'b001,
                     BLT  = 3'b100,
                     BGE  = 3'b101,
                     BLTU = 3'b110,
                     BGEU = 3'b111;
    
    always @(*) begin
        case (sel[2:0]) 
            BEQ: taken = (in_1 == in_2) ? 1'b1 : 1'b0;
            BNE: taken = (in_1 != in_2) ? 1'b1 : 1'b0;
            BLT: taken = ($signed(in_1) < $signed(in_2)) ? 1'b1 : 1'b0;
            BGE: taken = ($signed(in_1) >= $signed(in_2)) ? 1'b1 : 1'b0;
            BLTU: taken = (in_1 < in_2) ? 1'b1 : 1'b0;
            BGEU: taken = (in_1 >= in_2) ? 1'b1 : 1'b0;
            default: taken = 1'b0;
        endcase
    end
    
endmodule
