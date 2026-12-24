/**
 * PLL configuration
 *
 * This Verilog module was generated automatically
 * using the gowin-pll tool.
 * Use at your own risk.
 *
 * Target-Device:                GW2AR-18 C8/I7
 * Given input frequency:        27.000 MHz
 * Requested output frequency:   126.000 MHz
 * Achieved output frequency:    126.000 MHz
 */

module pll(
        input  wire clk,
        output wire pixel_clk,
        output wire locked,
        output wire fast_clk
);

    rPLL #(
        .FCLKIN("27.0"),
        .IDIV_SEL(2), // -> PFD = 9.0 MHz (range: 3-500 MHz)
        .FBDIV_SEL(13), // -> CLKOUT = 126.0 MHz (range: 3.90625-625 MHz)
        .ODIV_SEL(4) // -> VCO = 504.0 MHz (range: 500-1250 MHz)
    ) pll (.CLKOUTP(), .CLKOUTD(), .CLKOUTD3(), .RESET(1'b0), .RESET_P(1'b0), .CLKFB(1'b0), .FBDSEL(6'b0), .IDSEL(6'b0), .ODSEL(6'b0), .PSDA(4'b0), .DUTYDA(4'b0), .FDLY(4'b0), 
        .CLKIN(clk), // 27.0 MHz
        .CLKOUT(fast_clk), // 126.0 MHz
        .LOCK(locked)
    );

    CLKDIV #(
        .DIV_MODE("5")
    ) divide (
        .HCLKIN(fast_clk),
        .RESETN(locked),
        .CALIB(1'b0),
        .CLKOUT(pixel_clk)
    );
endmodule

