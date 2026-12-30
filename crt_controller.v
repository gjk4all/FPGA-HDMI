module crt_controller (
    input  wire[9:0]  x,
    input  wire[9:0]  y,
    input  wire       visible,
    output wire[11:0] address,
    output wire[4:0]  row,
    output wire       rd
);
    localparam LINE_SIZE   = 80;
    localparam CHAR_WIDTH  = 8;
    localparam CHAR_HEIGHT = 16;
    localparam SCREEN_SIZE = 30;

    assign row = (y % CHAR_HEIGHT);
    assign address = (visible) ? ((x / CHAR_WIDTH) + ((y / CHAR_HEIGHT) * LINE_SIZE)) : 12'hFFF;
    assign rd = (((x % CHAR_WIDTH) ? 0 : 1) & visible);
endmodule

