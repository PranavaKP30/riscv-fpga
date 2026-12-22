module data_memory(
	input clk,
    input [3:0] byte_we,
    /* verilator lint_off UNUSEDSIGNAL */
    input [31:0] addr, 
    /* verilator lint_on UNUSEDSIGNAL */
    input [31:0] wdata,
    output [31:0] rdata);
    
    reg [31:0] words [1023:0];
    integer i;
    
    initial begin
        for(i = 0; i < 1024; i = i + 1) begin
            words[i][31:0] = 32'b0;
        end
    end
    
    always @(posedge clk) begin
        if (byte_we[0]) words[addr[11:2]][7:0]   <= wdata[7:0];
        if (byte_we[1]) words[addr[11:2]][15:8]  <= wdata[15:8];
        if (byte_we[2]) words[addr[11:2]][23:16] <= wdata[23:16];
        if (byte_we[3]) words[addr[11:2]][31:24] <= wdata[31:24];   
    end

    assign rdata[31:0] = words[addr[11:2]][31:0];
    
endmodule
