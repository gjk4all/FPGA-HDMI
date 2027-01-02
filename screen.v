// Chapter 5, on the board: the test pattern from chapter 4, on a real monitor.
module top (
    input  wire       clk,          // the board's 27 MHz clock
    output wire       tmds_clk_p,   // the four pairs of wires of the HDMI socket:
    output wire       tmds_clk_n,   // one for the pixel clock...
    output wire [2:0] tmds_d_p,     // ...and one for each color: blue, green, red
    output wire [2:0] tmds_d_n,
    input  wire       busclk,       // System bus clock input
    inout  wire [7:0] databus,      // System databus 7..0 in/out
    input  wire [3:0] addrbus,      // System address bus 3..0 input
    input  wire       rnw,          // R/W input
    input  wire       nenable,      // /Enable input
    output wire       nacknowledge  // /Acknowledge OC output
);
    // The clocks.
    wire pixel_clk;
    wire fast_clk;
    wire locked;

    pll clocks (
        .clk       (clk),
        .pixel_clk (pixel_clk),
        .fast_clk  (fast_clk),
        .locked    (locked)
    );

    // The picture from chapter 4: where we are, and which color goes there.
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

    // Generate x, y and sync signals
    raster scan (
        .clk     (pixel_clk),
        .x       (x),
        .y       (y),
        .hsync   (hsync),
        .vsync   (vsync),
        .visible (visible)
    );

    // Generate character RAM address
    crt_controller controller (
        .x       (x),
        .y       (y),
        .visible (visible),
        .address (address),
        .row     (row),
        .rd      (rd)
    );

    // Delay sync signals
    delay delay (
        .clk         (pixel_clk),
        .hsync_in    (hsync),
        .vsync_in    (vsync),
        .visible_in  (visible),
        .hsync_out   (hsync2),
        .vsync_out   (vsync2),
        .visible_out (visible2)
    );

    // Internal system<->crt wireing
    reg  [11:0] ch_address;
    reg  [15:0] bus_data_in;
    wire [15:0] ram_data_out;
    reg         wr_char;
    reg         rd_char;
    wire        rw_char_ack;

    // Character and attribute RAM
    character_ram ram (
        .clk        (pixel_clk),
        .d_address  (address),
        .d_rd       (rd),
        .b_address  (ch_address),
        .b_data_in  (bus_data_in),
        .b_read     (rd_char),
        .b_write    (wr_char),
        .d_data_out (data),
        .d_ack      (ack),
        .b_data_out (ram_data_out)
    );

    // Character font ROM
    character_rom rom (
        .clk         (pixel_clk),
        .enable      (ack),
        .row         (row),
        .data        (data),
        .attribute   (attr),
        .character   (char),
        .acknowledge (ack2)
    );

    // Character shift register
    shift_reg sr (
        .clk       (pixel_clk),
        .load      (ack2),
        .attribute (attr),
        .character (char),
        .color     ({red, green, blue})
    );

    // Three encoders, one for each color. Between the pictures, the blue one
    // carries the two sync pulses, and the other two carry nothing.
    wire [9:0] blue_code;
    wire [9:0] green_code;
    wire [9:0] red_code;

    tmds blue_encoder (
        .clk     (pixel_clk),
        .data    (blue),
        .control ({vsync2, hsync2}),
        .visible (visible2),
        .code    (blue_code)
    );

    tmds green_encoder (
        .clk     (pixel_clk),
        .data    (green),
        .control (2'b00),
        .visible (visible2),
        .code    (green_code)
    );

    tmds red_encoder (
        .clk     (pixel_clk),
        .data    (red),
        .control (2'b00),
        .visible (visible2),
        .code    (red_code)
    );

    // Three serializers: ten bits in, one wire out.
    wire [2:0] serial;

    serializer blue_serializer (
        .pixel_clk (pixel_clk),
        .fast_clk  (fast_clk),
        .reset     (~locked),
        .code      (blue_code),
        .serial    (serial[0])
    );

    serializer green_serializer (
        .pixel_clk (pixel_clk),
        .fast_clk  (fast_clk),
        .reset     (~locked),
        .code      (green_code),
        .serial    (serial[1])
    );

    serializer red_serializer (
        .pixel_clk (pixel_clk),
        .fast_clk  (fast_clk),
        .reset     (~locked),
        .code      (red_code),
        .serial    (serial[2])
    );

    // Four pairs of pins. Each pair carries one signal and its opposite.
    // TLVDS_OBUF is the part of the chip that drives such a pair.
    TLVDS_OBUF blue_pair  (.I(serial[0]), .O(tmds_d_p[0]), .OB(tmds_d_n[0]));
    TLVDS_OBUF green_pair (.I(serial[1]), .O(tmds_d_p[1]), .OB(tmds_d_n[1]));
    TLVDS_OBUF red_pair   (.I(serial[2]), .O(tmds_d_p[2]), .OB(tmds_d_n[2]));
    TLVDS_OBUF clock_pair (.I(pixel_clk), .O(tmds_clk_p),  .OB(tmds_clk_n));

    // Internal system interface wires
    reg [7:0]  attribute;
    reg [2:0]  state;
    reg [3:0]  bus_addr;
    reg [7:0]  bus_data_out;
    reg        acknowledge;
    reg        wr_attr;
    reg        rd_attr;
    reg        wr_ch_addr;
    reg        rd_ch_addr;

    initial begin
        attribute <= 8'h07;
        ch_address <= 12'h000;
        acknowledge <= 0;
    end

    always @(busclk) begin
        if (!nenable && (state == 0)) begin
            state <= 1;
        end
        else if (nenable && (state != 0)) begin
            acknowledge <= 0;
            state <= 0;
            wr_char <= 0;
            rd_char <= 0;
        end

        if (state) begin
            case (state)
                3'b001: bus_addr <= addrbus;
                3'b010: begin
                    acknowledge <= 1'b1;
                    if (rnw) begin
                        // Read cases
                        case (bus_addr)
                            // Read character from ram address
                            4'b0000: begin
                                rd_char <= 1'b1;
                            end
                            // Read attribute from ram address
                            4'b0001: begin
                                rd_char <= 1'b1;
                                rd_attr <= 1'b1;
                            end
                            // Read default attribute
                            4'b0010: begin
                                bus_data_out <= attribute;
                                acknowledge <= 1'b1;
                            end
                            // read current ram address (low/high)
                            4'b0011: begin
                                if (!wr_ch_addr)
                                    bus_data_out <= ch_address[7:0];
                                else
                                    bus_data_out <= {4'b0000, ch_address[11:8]};
                                acknowledge <= 1'b1;
                            end
                            4'b0100: ;
                            4'b0101: ;
                            4'b0110: ;
                            4'b0111: ;
                            4'b1000: ;
                            4'b1001: ;
                            4'b1010: ;
                            4'b1011: ;
                            4'b1100: ;
                            4'b1101: ;
                            4'b1110: ; 
                            4'b1111: ;
                        endcase
                    end
                    else begin
                        // Write cases
                        bus_data_in[7:0] <= databus;
                        case (bus_addr)
                            4'b0000: begin               // Write character to ram address
                                wr_char <= 1;
                                bus_data_in <= {attribute, databus};
                            end
                            4'b0001: begin               // Write attribute to RAM address
                                rd_char <= 1;
                                wr_attr <= 1;
                            end
                            4'b0010: begin               // set default attribute
                                attribute <= databus;
                                acknowledge <= 1'b1;
                            end
                            4'b0011: begin               // set ram address (low/high)
                                if (!wr_ch_addr)
                                    ch_address[7:0] <= databus;
                                else
                                    ch_address[11:8] <= datadus[3:0];
                                acknowledge <= 1'b1;
                            end
                            4'b0100: ;
                            4'b0101: ;
                            4'b0110: ;
                            4'b0111: ;
                            4'b1000: ;
                            4'b1001: ;
                            4'b1010: ;
                            4'b1011: ;
                            4'b1100: ;
                            4'b1101: ;
                            4'b1110: ;
                            4'b1111: ;
                        endcase
                    end
                end
                default: begin
                    if (bus_addr != 4'b0011) begin
                        // Reset ram address state machine
                        wr_ch_addr <= 0;
                        rd_ch_addr <= 0;
                    end

                    if (rw_char_ack) begin
                        if (rd_char && wr_attr) begin
                            bus_data_in <= {bus_data_in[7:0], ram_data_out[7:0]};
                            rd_char <= 0;
                            wr_char <= 1;
                        end
                        else if (wr_char && wr_attr) begin
                            wr_char <= 0;
                            wr_attr <= 0;
                            acknowledge <= 1'b1;
                        end
                        else if (rd_attr) begin
                            bus_data_out <= ram_data_out[15:8];
                            rd_char <= 0;
                        end
                        else if (rd_char) begin
                            bus_data_out <= ram_data_out[7:0];
                            rd_char <= 0;
                            rd_attr <= 0;
                            acknowledge <= 1'b1;
                            ch_address <= ch_address + 1;
                        end
                        else begin
                            wr_char <= 0;
                            acknowledge <= 1'b1;
                            ch_address <= ch_address + 1;
                        end
                    end
                end
            endcase

            state <= state + 1;
        end
    end

    // OC output
    assign nacknowledge = acknowledge ? 0 : 1'bz;

    if (!acknowledge)
        assign databus = 8'bZ;
    else if (rnw)
        assign databus = bus_data_out;

endmodule

