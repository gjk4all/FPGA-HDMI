module character_ram (
    input  wire       clk,
    input  wire[11:0] d_address,
    input  wire       d_rd,
    input  wire[11:0] b_address,
    input  wire[15:0] b_data_in,
    input  wire       b_read,
    input  wire       b_write,
    output reg[15:0]  d_data_out,
    output reg        d_ack,
    output reg[15:0]  b_data_out,
    output reg        b_ack

);
    localparam WORDS = 4096;
    localparam FILE = "build/testscreen.hex";

    reg [15:0] cells [0:WORDS - 1];

    initial begin
        $readmemh(FILE, cells);
        b_ack <= 0;
    end

    always @(posedge clk) begin
        if (d_rd) begin
            d_data_out <= cells[d_address];
        end
        else begin
            if (b_write && !b_ack) begin
                cells[b_address] <= b_data_in;
                b_ack <= 1;
            end
            else if (b_read && !b_ack) begin
                b_data_out <= cells[b_address];
                b_ack <= 1;
            end
            else
                b_ack <= 0;
        end

        d_ack <= d_rd;
    end
endmodule

