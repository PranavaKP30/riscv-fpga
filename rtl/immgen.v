module immgen (
    input [31:7] instr,
    input [2:0] imm_type,
    output reg [31:0] imm);

    localparam [2:0] I = 3'b000,
    				 S = 3'b001,
    				 B = 3'b010,
    				 U = 3'b011,
    				 J = 3'b100;
    
    always @(*) begin
        case (imm_type[2:0]) 
            I: imm = {{20{instr[31]}}, instr[31:20]};
            S: imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            B: imm = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
            U: imm = {instr[31:12], 12'b0};
            J: imm = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};
            default: imm[31:0] = 32'b0;
        endcase
    end
    
endmodule
