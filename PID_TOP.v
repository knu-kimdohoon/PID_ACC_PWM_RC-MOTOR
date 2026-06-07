module pid_control(
    input i_CLK,
    input i_RESETB,
    input signed [31:0] i_ERROR,
    output reg signed [31:0] o_NEXT_DRIVE
);

wire signed [31:0] p_out, i_out, d_out;

// overflow 방지를 위해 34비트 안전 가방을 만든다
wire signed [33:0] pid_temp = $signed(p_out) + $signed(i_out) + $signed(d_out);

assign o_POUT = p_out;
assign o_IOUT = i_out;
assign o_DOUT = d_out;                                                              

reg         [7:0] clk_cnt;
wire        r_tick_clk = (clk_cnt == 99);
always @ (negedge i_RESETB or posedge i_CLK)
    if(~i_RESETB)
        clk_cnt <= 0;
    else if(r_tick_clk)
        clk_cnt <= 0;
    else
        clk_cnt <= clk_cnt + 1;

always @(negedge i_RESETB or posedge i_CLK) begin
    if (~i_RESETB) begin
        o_NEXT_DRIVE <= 0;
    end
    else if(r_tick_clk) begin
        if(pid_temp > $signed(32'sh7FFF_FFFF))
            o_NEXT_DRIVE <= 32'sh7FFF_FFFF;
        else if(pid_temp < $signed(32'sh8000_0000))
            o_NEXT_DRIVE <= 32'sh8000_0000;
        else
            o_NEXT_DRIVE <= pid_temp[31:0];
    end
    else
        o_NEXT_DRIVE <= o_NEXT_DRIVE;
end

pid_p u_pid_p(
    .i_CLK              (i_CLK),
    .i_RESETB           (i_RESETB),
    .i_KP               (32'sd200),
    .i_ERR              (i_ERROR),

    .o_POUT             (p_out)
);

pid_i u_pid_i(
    .i_CLK              (i_CLK),
    .i_RESETB           (i_RESETB),
    .i_KI_NEW           (32'sd2),
    .i_ERR              (i_ERROR),

    .o_IOUT             (i_out)
);

pid_d u_pid_d(
    .i_CLK              (i_CLK),
    .i_RESETB           (i_RESETB),
    .i_KD_NEW           (32'sd500),
    .i_ERR              (i_ERROR),

    .o_DOUT             (d_out)
);


endmodule