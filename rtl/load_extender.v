module load_extender(
    input [31:0] rdata,
    input [1:0] addr_lo,
    input [2:0] sel,
    output reg [31:0] load_data);
    
    localparam [2:0] LB = 3'b000,
    				 LH = 3'b001,
    				 LW = 3'b010,
    				 LBU = 3'b100,
    				 LHU = 3'b101;
    
    localparam[1:0] LOW = 2'b00,
    				MID1 = 2'b01,
    				MID2 = 2'b10,
    				HIGH = 2'b11;
    
    reg [7:0] byteword;
    reg [15:0] halfword;
    
    always @(*) begin
        case (addr_lo)
        	LOW: begin
                byteword[7:0] = rdata[7:0];
                halfword[15:0] = rdata[15:0];
            end
            MID1: begin
                byteword[7:0] = rdata[15:8];
                halfword[15:0] = rdata[15:0];
            end
            MID2: begin
                byteword[7:0] = rdata[23:16];
                halfword[15:0] = rdata[31:16];
            end
            HIGH: begin
                byteword[7:0] = rdata[31:24];
                halfword[15:0] = rdata[31:16];
            end
        endcase
        
        case (sel[2:0]) 
            LB: load_data[31:0] = {{24{byteword[7]}}, byteword[7:0]};
            LH: load_data[31:0] = {{16{halfword[15]}}, halfword[15:0]};
            LW: load_data[31:0] = rdata[31:0];
            LBU: load_data[31:0] = {24'b0, byteword[7:0]};
            LHU: load_data[31:0] = {16'b0, halfword[15:0]};
            default: load_data[31:0] = rdata[31:0];
        endcase
    end
    
endmodule
