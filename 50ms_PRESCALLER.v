module LARGE_PRESCALLER(
    input i_CLK,
    input i_RESETB,

    output o_CLK
);

reg [31:0] clk_cnt;
wire r_tick_clk = (clk_cnt == 99);

assign o_CLK = r_tick_clk;

always @ (negedge i_RESETB or posedge i_CLK)
    if(~i_RESETB)
        clk_cnt <= 0;
    else if(r_tick_clk)
        clk_cnt <= 0;
    else
        clk_cnt <= clk_cnt + 1;

endmodule