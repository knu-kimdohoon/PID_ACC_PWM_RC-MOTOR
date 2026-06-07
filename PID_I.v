//  i_term = Ki * (ERR * Delta)
// 두 번 계산하면 clk이 2클럭 지연되어서 그냥 Ki_new = Ki * Delta으로 해줌
module pid_i#(
    //parameter signed [31:0] Ki_new = 0  // Ki_new = Ki * Delta = 0.001
    
    //parameter signed [31:0] Ki =        32'd4,      // Ki = 1 -> 0.01
    //parameter signed [31:0] Delta =     32'd410     // Delta = 0.1
)(
    input i_CLK,
    input i_RESETB,
    input signed [31:0] i_KI_NEW, 
    input signed [31:0] i_ERR,

    output signed [31:0] o_IOUT
);

wire signed [63:0] next_i_long = $signed(i_temp) + $signed(o_mult);

wire signed [31:0] o_mult;

reg signed [31:0] i_temp;

assign o_IOUT = i_temp;

multiplier u_mult(
    .i_CLK(i_CLK),
    .i_RESETB(i_RESETB),
    .i_IN1(i_KI_NEW),
    .i_IN2(i_ERR),

    .o_OUT(o_mult)
);

// Clamping 기능을 추가
always @ (negedge i_RESETB or posedge i_CLK)
    if(~i_RESETB)
        i_temp <= 0;
    else begin 
        if(next_i_long > $signed(32'sh7FFF_FFFF)) 
            i_temp <= 32'sh7FFF_FFFF;
        else if(next_i_long < $signed (32'sh8000_0000))
            i_temp <= 32'sh8000_0000;
        else
            i_temp <= next_i_long[31:0];
    end


endmodule