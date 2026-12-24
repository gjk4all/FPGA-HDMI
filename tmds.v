module tmds (
    input  wire      clk,
    input  wire[7:0] data,
    input  wire[1:0] control,
    input  wire      visible,
    output reg[9:0]  code = 0
);
    wire[3:0] ones;
    assign ones = data[0] + data[1] + data[2] + data[3]
                + data[4] + data[5] + data[6] + data[7];

    wire use_xnor;
    assign use_xnor = (ones > 4) | ((ones == 4) & ~data[0]);

    wire [8:0] chained;
    assign chained[0] = data[0];
    assign chained[1] = chained[0] ^ data[1] ^ use_xnor;
    assign chained[2] = chained[1] ^ data[2] ^ use_xnor;
    assign chained[3] = chained[2] ^ data[3] ^ use_xnor;
    assign chained[4] = chained[3] ^ data[4] ^ use_xnor;
    assign chained[5] = chained[4] ^ data[5] ^ use_xnor;
    assign chained[6] = chained[5] ^ data[6] ^ use_xnor;
    assign chained[7] = chained[6] ^ data[7] ^ use_xnor;
    assign chained[8] = ~use_xnor;

    wire[3:0] chained_ones;
    assign chained_ones = chained[0] + chained[1] + chained[2] + chained[3]
                        + chained[4] + chained[5] + chained[6] + chained[7];

    wire signed[4:0] excess;
    assign excess = {1'b0, chained_ones, 1'b0} - 5'sd8;

    reg signed[4:0] balance = 0;

    wire invert;
    assign invert = ((balance == 0) | (excess == 0)) ? ~chained[8]
                                                     : ((balance > 0) == (excess > 0));

    wire signed[4:0] sent;
    assign sent = (invert ? -excess : excess)
                + (invert ? 5'sd1 : -5'sd1)
                + (chained[8] ? 5'sd1 : -5'sd1);

    always @(posedge clk) begin
        if (visible) begin
            code <= {invert, chained[8], invert ? ~chained[7:0] : chained[7:0]};
            balance <= balance + sent;
        end
        else begin
            case (control)
                2'b00: code <= 10'b1101010100;
                2'b01: code <= 10'b0010101011;
                2'b10: code <= 10'b0101010100;
                2'b11: code <= 10'b1010101011;
            endcase
            balance <= 0;
        end
    end
endmodule

