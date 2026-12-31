module character_rom (
    input  wire       clk,
    input  wire       enable,
    input  wire[4:0]  row,
    input  wire[15:0] data,
    output reg[7:0]   attribute,
    output reg[7:0]   character,
    output reg        acknowledge
);
    localparam WORDS = 4096;
    localparam FILE = "build/font_8x16.mem";

    reg [7:0] rom [0:WORDS - 1];

    initial begin
        $readmemh(FILE, rom);
    end

    always @(posedge clk) begin
        if (enable) begin
            attribute <= data[15:8];
            character <= rom[{data[7:0], row[3:0]}];
        end
        acknowledge <= enable;
    end
endmodule

