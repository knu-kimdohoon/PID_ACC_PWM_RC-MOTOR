// pid_p

// p_term = Kp * ERR
module pid_p#(
    //parameter signed [31:0] Kp = 32'sd150  // Kp = 0.1
)(
    input i_CLK,
    input i_RESETB,
    input signed [31:0] i_KP,
    input signed [31:0] i_ERR,

    //output reg signed [31:0] o_POUT
    output signed [31:0] o_POUT
);

multiplier u_mult(
    .i_CLK(i_CLK),
    .i_RESETB(i_RESETB),
    .i_IN1(i_KP),
    .i_IN2(i_ERR),

    //.o_OUT(o_mult)
    .o_OUT(o_POUT)
);

endmodule