module pattern (
    input  wire[9:0] x,
    input  wire[9:0] y,
    input  wire      visible,
    output wire[7:0] red,
    output wire[7:0] green,
    output wire[7:0] blue
);
    localparam BLACK  = 24'h000000;
    localparam BORDER = 24'h3A4FA0;
    localparam LIGHT  = 24'hD8D8D8;
    localparam DARK   = 24'h404040;

    localparam TOP    = 40;
    localparam BOTTOM = 440;
    localparam BARS   = 192;

    wire in_window;
    assign in_window = (y >= TOP) & (y < BOTTOM);

    wire[9:0] line;
    assign line = y - TOP;

    wire[2:0] bar;
    assign bar = (x <  80) ? 0 :
                 (x < 160) ? 1 :
                 (x < 240) ? 2 :
                 (x < 320) ? 3 :
                 (x < 400) ? 4 :
                 (x < 480) ? 5 :
                 (x < 560) ? 6 : 7;

    wire[23:0] bar_color;
    assign bar_color = { bar[1] ? 8'h00 : 8'hFF,
                         bar[2] ? 8'h00 : 8'hFF,
                         bar[0] ? 8'h00 : 8'hFF };

    wire dark_cell;
    assign dark_cell = x[4] ^ line[4];

    wire[23:0] color;
    assign color = ~visible      ? BLACK     :
                   ~in_window    ? BORDER    :
                   (line < BARS) ? bar_color :
                   dark_cell     ? DARK      : LIGHT;

    assign red   = color[23:16];
    assign green = color[15:8];
    assign blue  = color[7:0];
endmodule

