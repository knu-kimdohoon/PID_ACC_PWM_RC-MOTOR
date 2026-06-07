module compare#(
    parameter signed [32:0] ERR_MAX = 33'sh0_7FFF_FFFF, // 
    parameter signed [32:0] ERR_MIN = 33'sh1_8000_0000
)(
    input signed [31:0] i_SET_POINT,
    input signed [31:0] i_SENSED_OUTPUT,

    output signed [31:0] o_ERROR
);
// 뺄셈 오버플로우를 안전하게 받아내기 위해 33비트 와이어 선언
wire signed [32:0] sub_result;

// 각 입력을 33비트로 부호 확장한 뒤 뺄셈 진행
assign sub_result = i_SET_POINT - i_SENSED_OUTPUT;

assign o_ERROR =            (sub_result > ERR_MAX) ?           ERR_MAX[31:0] : 
                            (sub_result < ERR_MIN) ?           ERR_MIN[31:0] :
                                                                sub_result[31:0];

endmodule
