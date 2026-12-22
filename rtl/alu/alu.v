module alu(
    input [31:0] a, b, 
    input [3:0] alu_ctrl,
    output reg [31:0] result);

    // Case Definitions
    localparam [3:0] ADD       = 4'b0000,
                     SUB       = 4'b0001,
                     AND_LOGIC = 4'b0010,
                     OR_LOGIC  = 4'b0011,
                     XOR_LOGIC = 4'b0100,
                     SLL       = 4'b0101,
                     SRL       = 4'b0110,
                     SRA       = 4'b0111,
                     SLTU      = 4'b1000,
                     SLT       = 4'b1001;

    // Intermediate wires
    wire [31:0] add_res, sub_res;
    wire [31:0] and_res, or_res, xor_res;
    wire [31:0] sll_res, srl_res, sra_res;
    wire [31:0] slt_res, sltu_res;
    /* verilator lint_off UNUSEDSIGNAL */
    wire        cout_add, cout_sub;
    /* verilator lint_on UNUSEDSIGNAL */

    // Submodule instances
    add_sub_32 instance1 (
        .a    (a[31:0]),
        .b    (b[31:0]),
        .cin  (1'b0),
        .sum  (add_res),
        .cout (cout_add)
    );

    add_sub_32 instance2 (
        .a    (a[31:0]),
        .b    (b[31:0]),
        .cin  (1'b1),
        .sum  (sub_res),
        .cout (cout_sub)
    );

    logic_unit u_logic (
        .a       (a[31:0]),
        .b       (b[31:0]),
        .and_out (and_res),
        .or_out  (or_res),
        .xor_out (xor_res)
    );

    shifter u_shifter (
        .data_in (a[31:0]),
        .shamt   (b[4:0]),
        .sll_out (sll_res),
        .srl_out (srl_res),
        .sra_out (sra_res)
    );

    comparator u_comparator (
        .a        (a[31:0]),
        .b        (b[31:0]),
        .slt_out  (slt_res),
        .sltu_out (sltu_res)
    );

    // Case statement
    always @(*) begin
        case (alu_ctrl[3:0])
            ADD:       result[31:0] = add_res;
            SUB:       result[31:0] = sub_res;
            AND_LOGIC: result[31:0] = and_res;
            OR_LOGIC:  result[31:0] = or_res;
            XOR_LOGIC: result[31:0] = xor_res;
            SLL:       result[31:0] = sll_res;
            SRL:       result[31:0] = srl_res;
            SRA:       result[31:0] = sra_res;
            SLTU:      result[31:0] = sltu_res;
            SLT:       result[31:0] = slt_res;
            default:   result[31:0] = 32'd0;
        endcase
    end
    
endmodule
