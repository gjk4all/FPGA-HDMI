module shift_reg (
    input  wire clk,
    input  wire load,
    input  wire[7:0] attribute,
    input  wire[7:0] character,
    output reg[23:0] color
);
    reg[6:0]  sr;
    wire      pixel;
    reg[23:0] palette[0:15];

    initial begin
        palette[0]  <= 24'h000000;
        palette[1]  <= 24'h0000AA;
        palette[2]  <= 24'h00AA00;
        palette[3]  <= 24'h00AAAA;
        palette[4]  <= 24'hAA0000;
        palette[5]  <= 24'hAA00AA;
        palette[6]  <= 24'hAA5500;
        palette[7]  <= 24'hAAAAAA;
        palette[8]  <= 24'h555555;
        palette[9]  <= 24'h5555FF;
        palette[10] <= 24'h55FF55;
        palette[11] <= 24'h55FFFF;
        palette[12] <= 24'hFF5555;
        palette[13] <= 24'hFF55FF;
        palette[14] <= 24'hFFFF55;
        palette[15] <= 24'hFFFFFF;
    end

    always @(posedge clk) begin
        if (load) begin
            sr <= character[6:0];
            color <= (character[7]) ? palette[{attribute[3:0]}] : palette[{attribute[6:4]}];
        end
        else begin
            color <= (sr[6]) ? palette[{attribute[3:0]}] : palette[{attribute[6:4]}];
            sr <= {sr[5:0], 1'b0};
        end
    end
endmodule

