module sensor#(
    parameter signed [31:0] Ksa = 32'sd18022   // Q12 format. Ksa = 4.4. 
)(
    input i_CLK,
    input i_RESETB,
    input signed [31:0] i_CAPACITOR_VOLTAGE,      // Q12 포멧 입력

    // [수정] 하위 모듈의 reg 출력을 정상적으로 받기 위해 reg 타입으로 변경
    output signed [31:0] o_SENSED_OUTPUT 
);

// 내부에서 하위 모듈의 출력을 받아줄 wire 선언
wire signed [31:0] w_mult_out;

assign o_SENSED_OUTPUT = w_mult_out;

// 안정성을 위해 곱셈 연산은 클럭과 동기화를 해준다
multiplier u_mult(
    .i_CLK(i_CLK),
    .i_RESETB(i_RESETB),

    .i_IN1(Ksa),
    .i_IN2(i_CAPACITOR_VOLTAGE),

    .o_OUT(w_mult_out) // 내부 wire에 연결
);


endmodule
