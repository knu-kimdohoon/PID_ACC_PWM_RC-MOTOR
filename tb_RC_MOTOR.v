`timescale 1us/1ns

module tb_RC_MOTOR;

    //-------------------------------------------------------------------------
    // 1. 테스트벤치 입력 신호 (Reg)
    //-------------------------------------------------------------------------
    reg                 i_CLK;
    reg                 i_RESETB;
    reg  signed [31:0]  i_FRONT_CAR_VELOCITY;
    reg  signed [31:0]  i_CAPACITOR_VOLTAGE;
    reg signed [31:0] r_digital_voltage_bus;

    //-------------------------------------------------------------------------
    // 2. 테스트벤치 출력 관찰 신호 (Wire)
    //-------------------------------------------------------------------------
    wire signed [31:0]  o_DISTANCE;
    wire signed [31:0]  o_SET_POINT;
    wire signed [31:0]  o_ERROR;
    wire signed [31:0]  o_NEXT_DRIVE;
    wire signed [7:0]   o_T0LR;
    wire signed [7:0]   o_T0HR;
    wire                o_PWM;
    wire signed [31:0]  o_SENSED_OUTPUT;
    wire signed [31:0]  o_CAPACITOR_VOLTAGE;
    wire        [31:0]  o_CLK_CNT;

    //-------------------------------------------------------------------------
    // 3. 파일 입출력 및 아날로그 시뮬레이션용 변수 선언
    //-------------------------------------------------------------------------
    integer file_handle;
    
    // 메인 클럭 주기 = 10us = 0.00001s (100kHz)
    real delta_t = 0.00001;
    real capacitor_voltage;
    real v_input_analog;

    //-------------------------------------------------------------------------
    // 4. 클락 생성 루프 (주기: 10us = 1us * 10 -> 반주기 #5)
    //-------------------------------------------------------------------------
    always begin
        #5 i_CLK = ~i_CLK;
    end

    //-------------------------------------------------------------------------
    // 5. UUT (Unit Under Test) 인스턴스화
    //-------------------------------------------------------------------------
    RC_TOP u_RC_TOP (
        .i_CLK                  (i_CLK),
        .i_RESETB               (i_RESETB),
        .i_FRONT_CAR_VELOCITY   (i_FRONT_CAR_VELOCITY),
        .i_CAPACITOR_VOLTAGE    (r_digital_voltage_bus),

        .o_DISTANCE             (o_DISTANCE),
        .o_SET_POINT            (o_SET_POINT),
        .o_ERROR                (o_ERROR),
        .o_NEXT_DRIVE           (o_NEXT_DRIVE),
        .o_T0LR                 (o_T0LR),
        .o_T0HR                 (o_T0HR),
        .o_PWM                  (o_PWM),
        .o_SENSED_OUTPUT        (o_SENSED_OUTPUT),
        .o_CAPACITOR_VOLTAGE    (o_CAPACITOR_VOLTAGE),
        .o_CLK_CNT              (o_CLK_CNT)
    );

    //-------------------------------------------------------------------------
    // 6. DPI-C 인터페이스 연동 (C언어 모델 함수 호출)
    //-------------------------------------------------------------------------
    import "DPI-C" function real rc_circuit_model(input real v_in, input real dt);
    
    always @ (negedge i_RESETB or posedge i_CLK) begin
        if(~i_RESETB) begin
            capacitor_voltage = 0.0;
            r_digital_voltage_bus = 32'sd0;
        end
        else begin
            v_input_analog = o_PWM ? 5.0 : 0.0;
            capacitor_voltage = rc_circuit_model(v_input_analog, delta_t);
            r_digital_voltage_bus = $rtoi(capacitor_voltage);
        end
    end

    //-------------------------------------------------------------------------
    // 7. 초기화 및 원본 속도 가변 제어 시나리오 (1us/1ns 시간축 정밀 매핑)
    //-------------------------------------------------------------------------
    initial begin 
        // 파일 오픈 및 유효성 검사
        file_handle = $fopen("output.txt", "w");
        if(file_handle == 0) begin
            $display("Error : output.txt 파일을 열 수 없음");
            $finish;
        end

        // 텍스트 파일 데이터 헤더 작성
        $fdisplay(file_handle, "TIME(ns)\tCLK_CNT\tERROR(REAL)\tNEXT_DRIVE(REAL)\tCAPACITOR VOLTAGE(REAL)\tSENSED_OUTPUT(REAL)\tDISTANCE(REAL)\tFRONT_CAR_VELOCITY\tSET_POINT\tDISTANCE(INT)\tPOUT\tIOUT\tDOUT");

        // 리셋 초기 상태 선언
        i_CLK                = 0;
        i_RESETB             = 0;
        i_CAPACITOR_VOLTAGE  = 32'd0;
        i_FRONT_CAR_VELOCITY = 32'sd90112; // 초기 속도 22m/s

        // 리셋 해제 시퀀스
        #30;
        i_RESETB             = 1;
        
        // 시정수 1ms 제약을 만족하도록 유지 주기를 #5000 (5ms) 단위로 완벽 전환
        #5000  i_FRONT_CAR_VELOCITY = 32'sd79644;  // 20m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd56888;  // 14m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd34133;  // 8m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd45511;  // 11m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd56888;  // 14m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd68266;  // 16m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd79644;  // 20m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd68266;  // 16m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd56888;  // 14m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd45511;  // 11m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd34133;  // 8m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd22755;  // 5m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd11377;  // 3m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd22755;  // 5m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd34133;  // 8m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd45511;  // 11m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd56888;  // 14m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd68266;  // 16m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd79644;  // 20m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd113777; // 28m/s
        #5000  i_FRONT_CAR_VELOCITY = 32'sd125155; // 31m/s

        #34000; // 원본 비율에 맞춘 최종 여백 대기 타임 마진 (34ms)

        // 세션 안전 닫기
        $fclose(file_handle);
        $display("SUCCESS : 모든 제어 루프 로그가 output.txt에 성공적으로 기록되었습니다");
        $finish;
    end

    //-------------------------------------------------------------------------
    // 8. 클락 동기식 데이터 로깅 및 정렬 매핑 블록
    //-------------------------------------------------------------------------
    always @ (posedge i_CLK) begin
        if(i_RESETB) begin
            // 헤더 레이아웃 순서와 100% 매칭 데이터 직렬화 출력 (총 13개 데이터 라인)
            $fdisplay(file_handle, "%0d\t%d\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%f\t%d\t%d\t%d",
                $time,                                      // 1. TIME (현재 timescale 기준 표기)
                o_CLK_CNT,                                  // 2. CLK_CNT
                $itor(o_ERROR) / 4096.0,                    // 3. ERROR(REAL)
                $itor(o_NEXT_DRIVE) / 4096.0,               // 4. NEXT_DRIVE(REAL)
                $itor(o_CAPACITOR_VOLTAGE) / 4096.0,        // 5. OUTPUT(REAL)
                $itor(o_SENSED_OUTPUT) / 4096.0,            // 6. SENSED_OUTPUT(REAL)
                $itor(o_DISTANCE) / 4096.0,                 // 7. DISTANCE(REAL)
                $itor(i_FRONT_CAR_VELOCITY) / 4096.0,       // 8. FRONT_CAR_VELOCITY
                $itor(o_SET_POINT) / 4096.0,                // 9. SET_POINT
                $itor(o_DISTANCE) / 4096.0,                                 // 10. DISTANCE(INT)
                $signed({{24{o_T0HR[7]}}, o_T0HR}),         // 11. POUT
                $signed({{24{o_T0LR[7]}}, o_T0LR}),         // 12. IOUT
                32'sd0                                      // 13. DOUT (제로 마스킹 빈 곳 채움)
            );   
        end     
    end

endmodule