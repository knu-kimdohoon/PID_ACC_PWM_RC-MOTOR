// multiplier

module multiplier(
    input i_CLK,
    input i_RESETB,

    input signed [31:0] i_IN1,
    input signed [31:0] i_IN2,

    output reg signed [31:0] o_OUT
);
wire signed [63:0] full_mult = $signed(i_IN1) * $signed(i_IN2);
wire signed [63:0] shifted_mult = full_mult >>> 12;

reg [5:0] r_clk_cnt;
wire w_update_tick = (r_clk_cnt == 49);



always @ (negedge i_RESETB or posedge i_CLK) begin
    if(~i_RESETB)
        o_OUT <= 0;
    else begin
        if(shifted_mult > $signed(32'sh7FFF_FFFF))
            o_OUT <= 32'sh7FFF_FFFF;
        else if(shifted_mult < $signed(32'sh8000_0000))
            o_OUT <= 32'sh8000_0000;
        else
            o_OUT <= shifted_mult[31:0];    end
    
end

endmodule