module instr_memory(
    /* verilator lint_off UNUSEDSIGNAL */
    input [31:0] pc, 
    /* verilator lint_on UNUSEDSIGNAL */
    output [31:0] instr);
    
    reg [31:0] mem [1023:0];

    parameter MEM_FILE = "program.hex";
    initial $readmemh(MEM_FILE, mem);
    
    assign instr[31:0] = mem[pc[11:2]][31:0];
    
endmodule
