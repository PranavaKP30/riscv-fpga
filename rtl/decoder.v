module decoder(
    /* verilator lint_off UNUSEDSIGNAL */
    input [31:0] instr,
    /* verilator lint_on UNUSEDSIGNAL */
    output reg [3:0] alu_ctrl,
	output reg alu_src_a, alu_src_b,
    output reg [2:0] imm_type,
	output reg reg_write, mem_we,
    output reg [1:0] wr_src,
	output reg branch, jal, jalr);
    
    always @(*) begin
        case (instr[6:0])
            7'b0110011: begin // R-type
                alu_ctrl  = {instr[30], instr[14:12]};
                alu_src_a = 1'b0;
                alu_src_b = 1'b0;
                imm_type  = 3'b000;
                reg_write = 1'b1;
                mem_we    = 1'b0;
                wr_src    = 2'b00;
                branch    = 1'b0;
                jal       = 1'b0;
                jalr      = 1'b0;
            end
            7'b0010011: begin // I-type ALU
                alu_ctrl  = {(instr[14:12] == 3'b101) & instr[30], instr[14:12]};
                alu_src_a = 1'b0;
                alu_src_b = 1'b1;
                imm_type  = 3'b000; // I
                reg_write = 1'b1;
                mem_we    = 1'b0;
                wr_src    = 2'b00;
                branch    = 1'b0;
                jal       = 1'b0;
                jalr      = 1'b0;
            end
            7'b0000011: begin // Load
                alu_ctrl  = 4'b0000;
                alu_src_a = 1'b0;
                alu_src_b = 1'b1;
                imm_type  = 3'b000; // I
                reg_write = 1'b1;
                mem_we    = 1'b0;
                wr_src    = 2'b01;
                branch    = 1'b0;
                jal       = 1'b0;
                jalr      = 1'b0;
            end
            7'b0100011: begin // Store
                alu_ctrl  = 4'b0000;
                alu_src_a = 1'b0;
                alu_src_b = 1'b1;
                imm_type  = 3'b001; // S
                reg_write = 1'b0;
                mem_we    = 1'b1;
                wr_src    = 2'b00;
                branch    = 1'b0;
                jal       = 1'b0;
                jalr      = 1'b0;
            end
            7'b1100011: begin // Branch
                alu_ctrl  = 4'b0000;
                alu_src_a = 1'b0;
                alu_src_b = 1'b0;
                imm_type  = 3'b010; // B
                reg_write = 1'b0;
                mem_we    = 1'b0;
                wr_src    = 2'b00;
                branch    = 1'b1;
                jal       = 1'b0;
                jalr      = 1'b0;
            end
            7'b1101111: begin // JAL
                alu_ctrl  = 4'b0000;
                alu_src_a = 1'b0;
                alu_src_b = 1'b0;
                imm_type  = 3'b100; // J
                reg_write = 1'b1;
                mem_we    = 1'b0;
                wr_src    = 2'b10;
                branch    = 1'b0;
                jal       = 1'b1;
                jalr      = 1'b0;
            end
            7'b1100111: begin // JALR
                alu_ctrl  = 4'b0000;
                alu_src_a = 1'b0;
                alu_src_b = 1'b1;
                imm_type  = 3'b000; // I
                reg_write = 1'b1;
                mem_we    = 1'b0;
                wr_src    = 2'b10;
                branch    = 1'b0;
                jal       = 1'b0;
                jalr      = 1'b1;
            end
            7'b0110111: begin // LUI
                alu_ctrl  = 4'b0000;
                alu_src_a = 1'b0;
                alu_src_b = 1'b0;
                imm_type  = 3'b011; // U
                reg_write = 1'b1;
                mem_we    = 1'b0;
                wr_src    = 2'b11;
                branch    = 1'b0;
                jal       = 1'b0;
                jalr      = 1'b0;
            end
            7'b0010111: begin // AUIPC
                alu_ctrl  = 4'b0000;
                alu_src_a = 1'b1;
                alu_src_b = 1'b1;
                imm_type  = 3'b011; // U
                reg_write = 1'b1;
                mem_we    = 1'b0;
                wr_src    = 2'b00;
                branch    = 1'b0;
                jal       = 1'b0;
                jalr      = 1'b0;
            end
            default: begin // unknown opcode: do nothing
                alu_ctrl  = 4'b0000;
                alu_src_a = 1'b0;
                alu_src_b = 1'b0;
                imm_type  = 3'b000;
                reg_write = 1'b0;
                mem_we    = 1'b0;
                wr_src    = 2'b00;
                branch    = 1'b0;
                jal       = 1'b0;
                jalr      = 1'b0;
            end
        endcase
    end
    
endmodule
