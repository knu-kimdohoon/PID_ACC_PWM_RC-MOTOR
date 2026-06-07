#include <stdio.h>

// Verilog에서 호출할 수 있도록 명시적 링크 정의
extern "C" double rc_circuit_model(double v_in, double dt){
    // 내부적으로 이전 전압 상태를 유지하기 위해 static 변수 사용
    static double v_out = 0.0;

    // 주어진 스펙 대입
    double R = 1000.0;      // 1.0kOhm
    double C = 0.000001;    // 1uF
    double tau = R * C;     // 시상수 타우 = 1ms

    // RC 1차 차분 방정식 (Euler Method 이산화)
    // V_out(new) = V_out(old) + {(V_in - V_out(old)) / (R*C)} * dt
    v_out = v_out + ((v_in - v_out) / tau) * dt;

    // Q12 포맷 스케일 업 (V_out * 4096)
    double q12_scaled = v_out * 4096.0;

    // C언어 안에서 안전하게 클램핑 처리
    if (q12_scaled < 0.0){
        return 0;
    }
    else if(q12_scaled > 20480.0) {
        // 5V * 4096 = 20480
        return 20480;
    }
    else {
        return (int)q12_scaled;
    }
}