module delay (
    input  wire       clk,
    input  wire       hsync_in,
    input  wire       vsync_in,
    input  wire       visible_in,
    output reg        hsync_out,
    output reg        vsync_out,
    output reg        visible_out
);
    reg hsync_buf[0:1];
    reg vsync_buf[0:1];
    reg visible_buf[0:1];

    always @(posedge clk) begin
        hsync_buf[0]   <= hsync_in;
//        hsync_buf[1]   <= hsync_buf[0];
        hsync_out   <= hsync_buf[0];
        vsync_buf[0]   <= vsync_in;
//        vsync_buf[1]   <= vsync_buf[0];
        vsync_out   <= vsync_buf[0];
        visible_buf[0] <= visible_in;
//        visible_buf[1] <= visible_buf[0];
        visible_out <= visible_buf[0];
    end
endmodule

