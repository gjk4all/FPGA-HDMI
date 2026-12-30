//`timescale 1ns/1ns
module character_ram_tb;
    reg        clk = 0;
    wire[9:0]  x;
    wire[9:0]  y;
    wire       hsync;
    wire       vsync;
    wire       visible;
    wire[9:0]  x2;
    wire[9:0]  y2;
    wire       hsync2;
    wire       vsync2;
    wire       visible2;
    wire[11:0] address;
    wire[4:0]  row;
    wire       rd;
    wire[15:0] data;
    wire       ack;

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

    character_ram ram (
        .clk        (clk),
        .d_address  (address),
        .d_rd       (rd),
        .d_data_out (data),
        .d_ack      (ack)
    );

    delay delay_line (
        .clk         (clk),
        .x_in        (x),
        .y_in        (y),
        .hsync_in    (hsync),
        .vsync_in    (vsync),
        .visible_in  (visible),
        .x_out       (x2),
        .y_out       (y2),
        .hsync_out   (hsync2),
        .vsync_out   (vsync2),
        .visible_out (visible2)
    );

    always #20 clk = ~clk;

    integer file;
    integer characters;

    task write_byte;
        input [7:0] value;
        begin
            $fwrite(file, "%c", value);
        end
    endtask

    always @(posedge ack) begin
        if (row % 10 === 0) begin
            write_byte(data[7:0]);
            characters = characters + 1;
        end
    end

    always @(negedge hsync2) begin
        if (row % 10 === 0) begin
            write_byte("\n");
        end
    end

    initial begin
        file = $fopen("build/character_ram.txt", "w");
        characters = 0;

        repeat (800 * 525) @(negedge clk);
        $fclose(file);

        $display("character_ram.txt: %0d characters written", characters);
        if (characters === 80 * 48) begin
            $display("PASS: a text screen of 80 x 48 characters");
            $finish;
        end
        else begin
            $display("FAIL: %0d characters expected", 80 * 48);
            $fatal;
        end;
    end
endmodule

