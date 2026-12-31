module character_ram (
    input  wire       clk,
    input  wire[11:0] d_address,
    input  wire       d_rd,
    output reg[15:0]  d_data_out,
    output reg        d_ack
);
    localparam WORDS = 4096;
    localparam FILE = "build/testscreen.hex";

    reg [15:0] cells [0:WORDS - 1];

    initial begin
        $readmemh(FILE, cells);
    end

    always @(posedge clk) begin
        if (d_rd) begin
            d_data_out <= cells[d_address];
        end
        d_ack <= d_rd;
    end
endmodule

