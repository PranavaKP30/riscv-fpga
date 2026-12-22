module cpu (
    input clk,
    input reset);

    wire [1:0]  pc_src;
    wire [31:0] pc_out;
    wire [31:0] instr;

    wire [3:0]  alu_ctrl;
    wire        alu_src_a, alu_src_b;
    wire [2:0]  imm_type;
    wire        reg_write, mem_we;
    wire [1:0]  wr_src;
    wire        branch, jal, jalr;
    wire        taken;

    wire [31:0] wdata, rdata1, rdata2;
    wire [31:0] imm;
    wire [31:0] alu_result;
    wire [3:0]  byte_we;
    wire [31:0] store_data;
    wire [31:0] rdata;
    wire [31:0] load_data;

    pc u_pc (.pc_src(pc_src), .imm_res(imm), .alu_res(alu_result[31:1]),
             .clk(clk), .reset(reset), .pc_out(pc_out));

    pc_src_logic u_pc_src (.jal(jal), .jalr(jalr), .branch(branch),
                           .taken(taken), .pc_src(pc_src));

    instr_memory u_imem (.pc(pc_out), .instr(instr));

    decoder u_decoder (.instr(instr), .alu_ctrl(alu_ctrl), .alu_src_a(alu_src_a),
                       .alu_src_b(alu_src_b), .imm_type(imm_type), .reg_write(reg_write),
                       .mem_we(mem_we), .wr_src(wr_src), .branch(branch),
                       .jal(jal), .jalr(jalr));

    register_file u_regfile (.clk(clk), .w_e(reg_write), .wadd(instr[11:7]),
                             .radd1(instr[19:15]), .radd2(instr[24:20]),
                             .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

    immgen u_immgen (.instr(instr[31:7]), .imm_type(imm_type), .imm(imm));

    alu u_alu (.a(alu_src_a ? pc_out : rdata1),
               .b(alu_src_b ? imm : rdata2),
               .alu_ctrl(alu_ctrl), .result(alu_result));

    branch_logic u_branch (.sel(instr[14:12]), .in_1(rdata1), .in_2(rdata2),
                           .taken(taken));

    store_unit u_store (.mem_we(mem_we), .data_in(rdata2), .sel(instr[13:12]),
                        .addr_lo(alu_result[1:0]), .byte_we(byte_we),
                        .store_data(store_data));

    data_memory u_dmem (.clk(clk), .byte_we(byte_we), .addr(alu_result),
                        .wdata(store_data), .rdata(rdata));

    load_extender u_load_ext (.rdata(rdata), .addr_lo(alu_result[1:0]),
                              .sel(instr[14:12]), .load_data(load_data));

    assign wdata = (wr_src == 2'b11) ? imm :
                   (wr_src == 2'b10) ? (pc_out + 32'd4) :
                   (wr_src == 2'b01) ? load_data : alu_result;

endmodule
