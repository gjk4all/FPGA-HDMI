module shift_reg (
    input  wire clk,
    input  wire load,
    input  wire[7:0] attribute,
    input  wire[7:0] character,
    output reg[23:0] color
);
    reg[6:0] sr;
    wire     pixel;

    always @(posedge clk) begin
        if (load) begin
            sr <= character[6:0];
            color <= (character[7]) ? 24'h7F7F7F : 24'h000000;
        end
        else begin
            color <= (sr[6]) ? 24'h7F7F7F : 24'h000000;
            sr <= {sr[5:0], 1'b0};
        end
    end
endmodule

