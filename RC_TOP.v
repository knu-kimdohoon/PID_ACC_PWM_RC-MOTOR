module RC_TOP(
    input                   i_CLK,
    input                   i_RESETB,
    input   signed [31:0]   i_FRONT_CAR_VELOCITY,
    input   signed [31:0]   i_CAPACITOR_VOLTAGE,

    output  signed [31:0]   o_DISTANCE,
    output  signed [31:0]   o_SET_POINT,
    output  signed [31:0]   o_ERROR,
    output  signed [31:0]   o_NEXT_DRIVE,
    output  signed [7:0]    o_T0LR,
    output  signed [7:0]    o_T0HR,
    output                  o_PWM,
    output  signed [31:0]   o_SENSED_OUTPUT,
    output  signed [31:0]   o_CAPACITOR_VOLTAGE,
    output         [31:0]   o_CLK_CNT  // 포트 선언의 signed 속성을 내부 reg와 일치시킴
);

wire signed [31:0] w_distance;
wire signed [31:0] w_sensed_output;
wire signed [31:0] w_set_point;
wire signed [31:0] w_error;
wire signed [31:0] w_next_drive;
wire signed [7:0]  w_T0LR;
wire signed [7:0]  w_T0HR;
wire               w_PWM;

reg signed [31:0]  r_distance;
reg signed [31:0]  r_sensed_output;
reg signed [31:0]  r_set_point;
reg signed [31:0]  r_error;
reg signed [31:0]  r_next_drive;
reg signed [7:0]   r_T0LR;
reg signed [7:0]   r_T0HR;

reg [31:0]         r_clk_cnt;

// -------------------------------------------------------------------------
// 출력 할당 (Assign Outputs)
// -------------------------------------------------------------------------
assign o_DISTANCE        = r_distance;
assign o_SENSED_OUTPUT   = r_sensed_output;
assign o_SET_POINT       = r_set_point;
assign o_ERROR           = r_error;
assign o_NEXT_DRIVE      = r_next_drive;
assign o_T0LR            = r_T0LR;
assign o_T0HR            = r_T0HR;
assign o_PWM             = w_PWM; // PWM은 타이밍 지연을 줄이기 위해 wire 조합회로로 직결
assign o_CLK_CNT         = r_clk_cnt;

// -------------------------------------------------------------------------
// 내부 상태 업데이트 및 출력 레지스터 래치
// -------------------------------------------------------------------------
always @ (negedge i_RESETB or posedge i_CLK) begin
    if(~i_RESETB) begin
        r_distance      <= 0;
        r_sensed_output <= 0;
        r_set_point     <= 0;
        r_error         <= 0;
        r_next_drive    <= 0;
        r_T0LR          <= 8'd5;
        r_T0HR          <= 8'd10;
        r_clk_cnt       <= 0;
    end 
    else begin
        // 하위 모듈에서 연산된 wire 값을 클락 상승에지에 맞춰 레지스터에 저장합니다.
        r_distance      <= w_distance;
        r_sensed_output <= w_sensed_output;
        r_set_point     <= w_set_point;
        r_error         <= w_error;
        r_next_drive    <= w_next_drive;
        r_T0LR          <= w_T0LR;
        r_T0HR          <= w_T0HR;
        r_clk_cnt       <= r_clk_cnt + 1'b1; // 클락 카운터 정상 동작 추가
    end
end

// 커패시터 전압 입력 버퍼링
reg signed [31:0] r_capacitor_voltage;
always @ (negedge i_RESETB or posedge i_CLK) begin
    if(~i_RESETB)
        r_capacitor_voltage <= 0;
    else
        r_capacitor_voltage <= i_CAPACITOR_VOLTAGE;
end
assign o_CAPACITOR_VOLTAGE = r_capacitor_voltage;

// -------------------------------------------------------------------------
// 하위 모듈 인스턴스화 (Sub-module Instantiations)
// -------------------------------------------------------------------------
distance u_distance(
    .i_CLK                  (i_CLK),
    .i_RESETB               (i_RESETB),
    .i_FRONT_CAR_VELOCITY   (i_FRONT_CAR_VELOCITY),
    .i_SENSED_OUTPUT        (w_sensed_output),
    .o_DISTANCE             (w_distance)
);

set_point_sensor u_set_point_sensor(
    .i_CLK                  (i_CLK),
    .i_RESETB               (i_RESETB),
    .i_DISTANCE             (w_distance),
    .i_FRONT_CAR_VELOCITY   (i_FRONT_CAR_VELOCITY),
    .o_SET_POINT            (w_set_point)
);

compare u_compare(
    .i_SET_POINT            (w_set_point),
    .i_SENSED_OUTPUT        (r_sensed_output),
    .o_ERROR                (w_error)
);

pid_control u_pid_control(
    .i_CLK                  (i_CLK),
    .i_RESETB               (i_RESETB),
    .i_ERROR                (w_error),
    .o_NEXT_DRIVE           (w_next_drive)
);

duty_cycle_control u_duty_cycle_control(
    .i_CLK                  (i_CLK),
    .i_RESETB               (i_RESETB),
    .i_NEXT_DRIVE           (w_next_drive),
    .o_T0LR                 (w_T0LR),
    .o_T0HR                 (w_T0HR)
);

PWM u_PWM(
    .i_CLK                  (i_CLK),
    .i_RESETB               (i_RESETB),
    .i_T0LR                 (w_T0LR),
    .i_T0HR                 (w_T0HR),
    .o_PWM                  (w_PWM)
);

sensor u_sensor(
    .i_CLK                  (i_CLK),
    .i_RESETB               (i_RESETB),
    .i_CAPACITOR_VOLTAGE    (i_CAPACITOR_VOLTAGE),
    .o_SENSED_OUTPUT        (w_sensed_output)
);

endmodule