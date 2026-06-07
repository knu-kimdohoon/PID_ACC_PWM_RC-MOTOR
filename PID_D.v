// 앞차의 속도 변화의 노이즈에 너무 민감하지 않게 미분 항 LPF 추가
// 미분항에 LPF를 하나 걸어준다. (왜냐하면 미분항의 제어가 너무 과도해지면 모터에 너무 많은 무리가 갈 수도 있기 때문)

module pid_d#(
    //parameter signed [31:0] Kd_new = 32'sd500 // Kd_new = Kd(=0.01)/Delta(=0.1)=0.1 -> 0
)(
    input i_CLK,
    input i_RESETB,
    input signed [31:0] i_KD_NEW,
    input signed [31:0] i_ERR, 

    output reg signed [31:0] o_DOUT
);
wire signed [31:0] o_mult;

reg signed [31:0] prev_err;

wire signed [32:0] sub_err_ext = $signed (i_ERR) - $signed (prev_err);

wire signed  [31:0] sub_err;

assign sub_err = (sub_err_ext > $signed(33'sh0_7FFF_FFFF)) ? 32'sh7FFF_FFFF : // 양수 한계 돌파 시 최대값 고정
                 (sub_err_ext < $signed(33'sh1_8000_0000)) ? 32'sh8000_0000 : // 음수 한계 돌파 시 최소값 고정
                 sub_err_ext[31:0]; // 안전 범위 내일 때는 하위 32비트 컷 (부호 안전함)

multiplier u_mult(
    .i_CLK(i_CLK),
    .i_RESETB(i_RESETB),
    .i_IN1(i_KD_NEW),
    .i_IN2(sub_err),

    .o_OUT(o_mult)
);

always @ (negedge i_RESETB or posedge i_CLK)
    if(~i_RESETB) begin 
        prev_err    <= 0;
        o_DOUT      <= 0; 
    end
    else begin 
        prev_err <= i_ERR;

        o_DOUT   <= o_mult;
    end
        



endmodule