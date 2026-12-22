module store_unit (
    input        mem_we,
    input [31:0] data_in,
    input [1:0]  sel, addr_lo,
    output reg [3:0]  byte_we,
    output reg [31:0] store_data);

    localparam [1:0] SB = 2'b00,
                     SH = 2'b01,
                     SW = 2'b10;

    always @(*) begin
        // safe defaults: no write
        byte_we    = 4'b0000;
        store_data = data_in;

        if (mem_we) begin
            case (sel[1:0])
                SB: begin
                    if (addr_lo == 2'b00) begin
                        store_data = {24'b0, data_in[7:0]};
                        byte_we    = 4'b0001;
                    end else if (addr_lo == 2'b01) begin
                        store_data = {16'b0, data_in[7:0], 8'b0};
                        byte_we    = 4'b0010;
                    end else if (addr_lo == 2'b10) begin
                        store_data = {8'b0, data_in[7:0], 16'b0};
                        byte_we    = 4'b0100;
                    end else begin
                        store_data = {data_in[7:0], 24'b0};
                        byte_we    = 4'b1000;
                    end
                end
                SH: begin
                    if (addr_lo[1] == 1'b0) begin
                        store_data = {16'b0, data_in[15:0]};
                        byte_we    = 4'b0011;
                    end else begin
                        store_data = {data_in[15:0], 16'b0};
                        byte_we    = 4'b1100;
                    end
                end
                SW: begin
                    if (addr_lo == 2'b00) begin
                        store_data = data_in;
                        byte_we    = 4'b1111;
                    end
                    // misaligned SW: no write (defaults)
                end
                default: begin
                    // defaults already set: no write
                end
            endcase
        end
    end

endmodule
