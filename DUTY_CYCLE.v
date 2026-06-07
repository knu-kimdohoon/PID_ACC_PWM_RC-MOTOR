// NEXT_DRIVE의 값에 따라서 PWM의 duty cycle을 조절하는 센서
// new_pid_control 모듈로 부터 NEXT_DRIVE를 입력으로 받는다
module duty_cycle_control(
    input                       i_CLK,
    input                       i_RESETB,

    input signed        [31:0]  i_NEXT_DRIVE,

    output reg          [7:0]   o_T0HR,
    output reg          [7:0]   o_T0LR
);

reg [9:0] r_tick_cnt;
wire      w_update_tick = (r_tick_cnt == 99);
always @ (negedge i_RESETB or posedge i_CLK) begin
    if(~i_RESETB)
        r_tick_cnt <= 0;
    else if(w_update_tick) 
        r_tick_cnt <= 0;
    else
        r_tick_cnt <= r_tick_cnt + 1;
end

wire signed [32:0] temp_T0LR = $signed(32'sd5) + (i_NEXT_DRIVE >>> 12);  

always @ (negedge i_RESETB or posedge i_CLK)
    if(~i_RESETB)
        o_T0LR <= 8'd5;  // 50으로 초기에 고정
    else if(r_tick_cnt) begin
        if(i_NEXT_DRIVE == 0)
            o_T0LR <= 8'd5;
        else
            if(temp_T0LR > $signed(33'sd10))
                o_T0LR <= 8'd10;
            else if(temp_T0LR < $signed(33'sd0))
                o_T0LR <= 0;
            else        
                o_T0LR <= $signed(temp_T0LR[7:0]);  
            // PWM은 1kHz. 기본 클럭은 10kHz.
            // 따라서 기본 클럭이 PWM 한 클럭에 10번 들어갈 수 있다. 
            // 만약 5 + i_NEXT_DRIVE의 값이 10보다 크면 오버플로우 발생
            // 만약 5- + i_NEXT_DRIVE값이 0보다 작아지면 언더플로우 발생
            // 따라서 클램핑을 해 주는 것이 필요하다. 
    end
    
// T0HR은 10으로 고정
always @ (negedge i_RESETB or posedge i_CLK)
    if(~i_RESETB)
        o_T0HR <= 8'd10;
    else if(r_tick_cnt)
        o_T0HR <= 8'd10;

endmodule