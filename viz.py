import pandas as pd
df = pd.read_excel("data.xlsx")
df.info()
import pandas as pd
import matplotlib.pyplot as plt

# 1. 데이터 불러오기 (실제 파일 경로에 맞게 수정하세요)
# 만약 탭으로 구분되어 있다면 sep='\t'을 유지합니다.
#df = pd.read_csv('output.txt', sep='\t')
#df.columns = df.columns.str.strip()
# 2. 스타일 및 한글 설정 (깨짐 방지)
plt.style.use("seaborn-v0_8-whitegrid" if "seaborn-v0_8-whitegrid" in plt.style.available else "default")
plt.rcParams["font.family"] = "Malgun Gothic"  # 윈도우 기준 (맥은 'AppleGothic')
plt.rcParams["axes.unicode_minus"] = False

# 3. 4행 1열 구조의 그래프 생성
fig, axs = plt.subplots(4, 1, figsize=(14, 18), sharex=True)
time_axis = df["TIME(ns)"] / 1e6  # 보기 편하게 ns 단위를 ms 단위로 변환

# -------------------------------------------------------------------------
# Subplot 1: 속도 제어 및 추종 성능 분석 (Velocity Tracking)
# -------------------------------------------------------------------------
axs[0].plot(time_axis, df["FRONT_CAR_VELOCITY"], label="앞차 속도 (Front Car)", color="crimson", linewidth=2)
axs[0].plot(time_axis, df["SET_POINT"], label="목표 속도 (Set Point)", color="darkorange", linestyle="--", linewidth=2)
axs[0].plot(time_axis, df["SENSED_OUTPUT(REAL)"], label="현재 차량 속도 (Sensed Output)", color="royalblue", linewidth=1.5)
axs[0].set_ylabel("속도 (Velocity) [m/s]")
axs[0].set_title("1. 속도 제어 및 목표값 추종 성능 (Velocity Tracking)")
axs[0].legend(loc="upper right")

# -------------------------------------------------------------------------
# Subplot 2: 거리 제어 및 오차 분석 (Distance & Error)
# -------------------------------------------------------------------------
axs[1].plot(time_axis, df["DISTANCE(REAL)"], label="상대 거리 (Distance)", color="forestgreen", linewidth=2)
axs[1].plot(time_axis, df["ERROR(REAL)"], label="제어 오차 (Error)", color="purple", linestyle=":", linewidth=1.5)
axs[1].set_ylabel("거리 / 오차 [m]")
axs[1].set_title("2. 차량 간 상대 거리 및 PID 오차 변화 (Distance & Error)")
axs[1].legend(loc="upper right")

# -------------------------------------------------------------------------
# Subplot 3: 제어 조작량 및 RC 필터 응답 (Control Input & RC Response)
# -------------------------------------------------------------------------
axs[2].plot(time_axis, df["NEXT_DRIVE(REAL)"], label="PID 연산 조작량 (Next Drive)", color="darkgoldenrod", linewidth=1.5)
axs[2].plot(time_axis, df["CAPACITOR VOLTAGE(REAL)"], label="RC 필터 출력 전압 (CAPACITOR VOLTAGE)", color="dodgerblue", alpha=0.7, linewidth=1)
axs[2].set_ylabel("전압 / 제어량 [V]")
axs[2].set_title("3. PID 제어 조작량 및 RC 회로 필터링 전압 응답 (Control Output & RC Response)")
axs[2].legend(loc="upper right")

# -------------------------------------------------------------------------
# Subplot 4: PID 내부 이득 기여도 분석 (P, I, D Components)
# -------------------------------------------------------------------------
# 정수형(int64) 이득 데이터를 나비효과 없이 직관적으로 보려면 스케일 복원(/4096.0) 처리를 해줍니다.
p_out = df["POUT"] / 4096.0
i_out = df["IOUT"] / 4096.0
d_out = df["DOUT"] / 4096.0

axs[3].plot(time_axis, p_out, label="P 성분 (Proportional)", color="chocolate", linewidth=1.5)
axs[3].plot(time_axis, i_out, label="I 성분 (Integral)", color="teal", linewidth=1.5)
axs[3].plot(time_axis, d_out, label="D 성분 (Derivative)", color="fuchsia", linewidth=1.5)
axs[3].set_xlabel("시간 (Time) [ms]")
axs[3].set_ylabel("PID 출력 값")
axs[3].set_title("4. PID 내부 제어 성분 분할 분석 (P, I, D Gain Contributions)")
axs[3].legend(loc="upper right")

# 4. 전체 레이아웃 정돈 및 플롯 출력
plt.tight_layout()
plt.show()