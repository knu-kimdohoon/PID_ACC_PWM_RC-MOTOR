set env(TMP) .
set env(TEMP) .

vlib work
vmap work work
# C++ (또는 C) 소스 코드를 먼저 컴파일하여 DPI 헤더 및 객체 생성
vlog -dpiheader dpi_header.h RC_MOTOR.cpp
#vlog *.v +acc
# tb 파일에 -sv 옵션을 주어 시스템베릴로그(DPI-C) 모드로 컴파일
vlog -sv *.v +acc

vsim -voptargs="+acc" work.tb_RC_MOTOR

#vsim work.tb_pid
#add wave *

# 'add_wave *'는 최상위 포트만 보여주므로, 내부에 묶인 모든 아날로그/디지털 신호를 보기 위해 -r(Recursive) 옵션 추천
add wave -r *

# 아날로그 전압 파형을 실수(Real) 형태로 보기 위해 Radix 설정
add wave -radix signed /tb_RC_MOTOR/capacitor_voltage

run -all