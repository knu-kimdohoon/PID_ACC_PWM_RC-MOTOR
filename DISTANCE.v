// (앞 차의 속도) - (내 차의 속도) 단위 : m/s

// 거리를 계산 : 

// 1CLK의 주기 = 1000ns

// CLK이 1000번 움직여야 distance를 내보내줌

module distance#(
    // DELTA를 1ms으로 했을 떄의 상수 : 1ms = 0.001s. Q12 : 0.001 * 4096 * 4096 = 
    parameter  signed [31:0] DELTA = 32'sd16777
)(

    input                       i_CLK,

    input                       i_RESETB,



    input signed [31:0]         i_FRONT_CAR_VELOCITY,       // 단위 : m/s

    input signed [31:0]         i_SENSED_OUTPUT,            // 단위 : m/s



    output signed [31:0]        o_DISTANCE                  // 단위 : m

);



// CLK을 100번을 세기 위한 레지스터

reg [7:0] clk_cnt;

reg signed [31:0] sum_diff;



// 거리를 초기화 없이 평생 누적할 레지스터

reg signed [31:0] accumulated_distance;



reg signed [31:0] final_distance;



wire signed [31:0] current_diff = i_FRONT_CAR_VELOCITY - i_SENSED_OUTPUT;

wire signed [31:0] total_sum    = sum_diff + current_diff;



wire signed [63:0] temp_dis     = $signed (total_sum) *  $signed(DELTA);

wire signed [63:0] shifted_dis  = temp_dis >>> 24;



always @ (negedge i_RESETB or posedge i_CLK)

    if(~i_RESETB)

        clk_cnt <= 0;

    else if(clk_cnt == 99)

        clk_cnt <= 0;

    else

        clk_cnt <= clk_cnt + 1;



// (front car velocity - sensed output)을 저장하기 위한 레지스터



always @ (negedge i_RESETB or posedge i_CLK)

    if(~i_RESETB)

        sum_diff <= 0;

    else if(clk_cnt == 99) 

        sum_diff <= 0;

    else

        sum_diff <= sum_diff + current_diff;



always @(negedge i_RESETB or posedge i_CLK) begin

    if(~i_RESETB)

        accumulated_distance <= $signed(32'sd327680);
        // 초기 거리 = 80m ( 80 * 4096 = 327680 )

    else if(clk_cnt == 99)

        accumulated_distance <= accumulated_distance + shifted_dis[31:0];

    else

        accumulated_distance <= accumulated_distance;

end

assign o_DISTANCE = accumulated_distance;

endmodule

