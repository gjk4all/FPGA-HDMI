// Chapter 5, test bench for the whole chain, up to the ten-bit codes:
// the raster, the pattern and the three encoders, wired as in screen.v.
// The test bench plays the monitor. It receives three codes at every tick,
// and from them alone it must find the picture again, and the two sync pulses.
// The PLL and the serializers are parts of the chip that the simulator
// does not know, so they are not here.
`timescale 1ns/1ns
module screen_tb;
    reg        clk = 0;

    // What the circuit produces, before the encoders.
    wire [9:0]  x;
    wire [9:0]  y;
    wire        hsync;
    wire        vsync;
    wire        visible;
    wire        hsync2;
    wire        vsync2;
    wire        visible2;
    wire [11:0] address;
    wire [4:0]  row;
    wire        rd;
    wire [15:0] data;
    wire        ack;
    wire [7:0]  attr;
    wire [7:0]  char;
    wire        ack2;
    wire [7:0]  red;
    wire [7:0]  green;
    wire [7:0]  blue;

    raster scan (
        .clk     (clk),
        .x       (x),
        .y       (y),
        .hsync   (hsync),
        .vsync   (vsync),
        .visible (visible)
    );

    crt_controller controller (
        .x       (x),
        .y       (y),
        .visible (visible),
        .address (address),
        .row     (row),
        .rd      (rd)
    );

    delay delay (
        .clk         (clk),
        .hsync_in    (hsync),
        .vsync_in    (vsync),
        .visible_in  (visible),
        .hsync_out   (hsync2),
        .vsync_out   (vsync2),
        .visible_out (visible2)
    );

    character_ram ram (
        .clk        (clk),
        .d_address  (address),
        .d_rd       (rd),
        .d_data_out (data),
        .d_ack      (ack)
    );

    character_rom rom (
        .clk         (clk),
        .enable      (ack),
        .row         (row),
        .data        (data),
        .attribute   (attr),
        .character   (char),
        .acknowledge (ack2)
    );

    shift_reg sr (
        .clk       (clk),
        .load      (ack2),
        .attribute (attr),
        .character (char),
        .color     ({red, green, blue})
    );

    // The three encoders, connected exactly as in screen.v.
    wire [9:0] blue_code;
    wire [9:0] green_code;
    wire [9:0] red_code;

    tmds blue_encoder (
        .clk     (clk),
        .data    (blue),
        .control ({vsync2, hsync2}),
        .visible (visible2),
        .code    (blue_code)
    );

    tmds green_encoder (
        .clk     (clk),
        .data    (green),
        .control (2'b00),
        .visible (visible2),
        .code    (green_code)
    );

    tmds red_encoder (
        .clk     (clk),
        .data    (red),
        .control (2'b00),
        .visible (visible2),
        .code    (red_code)
    );

    // One tick every 40 ns. In a simulation only the number of ticks matters.
    always #20 clk = ~clk;

    integer file;

    initial begin
        $dumpfile("pattern_tb.vcd");
        $dumpvars(0, screen_tb);

        repeat (800 * 525 * 2) @(negedge clk);
        $fclose(file);
        $finish;
    end
endmodule
