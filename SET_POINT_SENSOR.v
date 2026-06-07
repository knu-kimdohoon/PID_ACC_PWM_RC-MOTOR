
// 그냥 distance_sensor에서 적분되어온 거리를 3단계로 나눠서 진행
`define ZERO_DISTANCE           32'sd245760            // 60m
`define FIRST_DISTANCE          32'sd286720        // 70m
`define SECOND_DISTANCE         32'sd327680           // 80m


// Q12 포맷 기준 최대/최소 속도 정의 (5V = 20480, 0V = 0)
`define MAX_SPEED               32'sd90112      // 80m/s
`define MIN_SPEED               32'sd0          // 0V 
`define ACCEL_STEP              32'sd1      // 10m/s
`define DECEL_STEP              32'sd2       // 10m/s

module set_point_sensor(
    input i_CLK,
    input i_RESETB,

    input signed [31:0] i_FRONT_CAR_VELOCITY,
    input signed [31:0] i_DISTANCE,

    output signed [31:0] o_SET_POINT
);

// FSM 상태 선언 (One-Hot 코딩 또는 순차 인코딩)
parameter STATE_MAINTAIN = 2'b00;
parameter STATE_ACCEL    = 2'b01;
parameter STATE_DECEL    = 2'b10;

reg signed [1:0] STATE;
reg signed [1:0] NEXT_STATE;

reg signed [31:0] SET_POINT;

// plant가 반응할 시간을 벌어주기 위한 타이밍 카운터 추가 (50클럭 주기 마다 변경)
reg [9:0] r_tick_cnt;
wire      w_update_tick = (r_tick_cnt == 99);

assign o_SET_POINT = SET_POINT;

always @ (negedge i_RESETB or posedge i_CLK) begin
    if(~i_RESETB)
        r_tick_cnt <= 0;
    else if(w_update_tick) 
        r_tick_cnt <= 0;
    else
        r_tick_cnt <= r_tick_cnt + 1;
end


// [1단계] 현재 상태 레지스터 엡데이트 (순차 회로 블록)
always @ (negedge i_RESETB or posedge i_CLK)
    if(~i_RESETB)
        STATE <= STATE_MAINTAIN;
    else if(w_update_tick)
        STATE <= NEXT_STATE;

always @ (*) begin
    // 1. 거리가 너무 가까우면 (60m) 미만 -> 무조건 감속 구역
    if(i_DISTANCE < `ZERO_DISTANCE) begin
        NEXT_STATE <= STATE_DECEL;
    end
    // 2. 거리가 안전 상한선보다 멀면 (80m 초과) -> 가속 구역
    else if(i_DISTANCE > `SECOND_DISTANCE) begin
        // 이미 80m/s 목표치에 도달했다면 가속을 멈추고 정속 유지
        if(SET_POINT >= `MAX_SPEED)
            NEXT_STATE <= STATE_MAINTAIN; 
        else
            NEXT_STATE <= STATE_ACCEL;
    end
    // 3. 거리가 60m ~ 80m 사이의 안전 구역에 안착했을 때 -> 앞차 속도 동기화 구역
    else begin
        NEXT_STATE <= STATE_MAINTAIN;
    end
end
// [3단계] 상태에 따른 출력 및 SET_POINT 조절 로직 
// 조합회로에서 값을 더하면 Glitch가 발생하므로, 클럭과 동기화하여 안전하게 출력(SET_POINT)을 제어한다
always @ (negedge i_RESETB or posedge i_CLK) begin
    if(~i_RESETB)
        SET_POINT <= 0;
    else if(w_update_tick) begin
        case(STATE)
            STATE_ACCEL : begin
                // 최대 속도 (`MAX_SPEED`)를 넘지 않는 선에서 순차적으로 가속 스텝을 누적 증가
                if(SET_POINT > `MAX_SPEED - `ACCEL_STEP)
                    SET_POINT <= `MAX_SPEED;
                else
                    SET_POINT <= SET_POINT + `ACCEL_STEP; 
            end 

            STATE_DECEL : begin
                // 최저 속도(`MIN_SPEED`) 미만으로 떨어지지 않는 선에서 안전하게 순차 감소
                if(SET_POINT <= `MIN_SPEED + `DECEL_STEP)
                    SET_POINT <= `MIN_SPEED;
                else
                    SET_POINT <= SET_POINT - `DECEL_STEP; 
            end

            STATE_MAINTAIN : begin
                // [핵심] 그냥 유지하는게 아니라, 거리가 안전권일 땐 앞차 속도를 그대로 추종
                // 만약 거리가 안전권인데 앞차 속도가 내 한계값들을 벗어나 있다면 클램핑 처리를 해준다
                if(i_FRONT_CAR_VELOCITY > `MAX_SPEED)
                    SET_POINT <= `MAX_SPEED;
                else if(i_FRONT_CAR_VELOCITY < `MIN_SPEED)
                    SET_POINT <= `MIN_SPEED;
                else
                    SET_POINT <= i_FRONT_CAR_VELOCITY;
            end
            default : begin
                SET_POINT <= SET_POINT;
            end
        endcase
    end
end
endmodule
