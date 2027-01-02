# PC 엔진 이식에서 확인한 하드웨어 사실 (2027-01-01)
아케이드 ROM의 관찰이 아니라 외부 자료와 MAME 0.289 실행 결과다. 기본 자료는 `../ddragon/references/pce-hardware.md`.

| 사실 | 근거 |
|---|---|
| 래스터 인터럽트는 RCR = 64 + n일 때 줄 n - 1의 끝에서 온다. BYR에 쓴 값 v는 다음 줄에서 v + 1로 쓰인다. 그래서 줄 L부터 그림의 줄 M을 보이려면 줄 L - 1 동안 M - 1을 쓴다 | MAME huc6270.cpp(hsync_changed, next_horz_state), Mednafen pce_fast/vdc.cpp, 화면 비교 |
| 스프라이트 표의 주소(레지스터 19)는 귀선이 시작되기 전에 써 두어야 그 귀선에서 전송된다. 귀선 인터럽트에서 쓰면 한 프레임 늦다 | Mednafen vdc.cpp(SATBPending), MAME에서 고치기 전후 비교(3프레임 -> 2프레임) |
| TRB의 Z 플래그는 지운 뒤의 값으로 정해진다(65C02는 A와 메모리의 AND). MAME 0.289에서 관찰. 실제 기기는 미확인이고, 코드는 이 플래그를 쓰지 않는다 | 소리 채널이 하나 빠지던 오류 |
| PSG 톤 = 3579545 / (32 x 주기), 음량 한 단계 1.5 dB, 잡음은 64 x (31 - n) 클록마다 바뀐다 | MAME c6280.cpp |
| SN76489A: 톤 = 클록 / (32 x 주기), 음량 한 단계 2 dB, 잡음(종류 3, 7)은 톤 2의 주기마다 한 번 바뀐다 | MAME sn76496.cpp |

출처: https://github.com/mamedev/mame/tree/master/src/devices (video/huc6270.cpp, sound/c6280.cpp, sound/sn76496.cpp), https://github.com/libretro-mirrors/mednafen-git (src/pce_fast/vdc.cpp)

## 화면을 나누는 시점 (2027-01-01)
CPU 사이클, 한 줄 = 455. 5.37 MHz, HSR $0402, HDR $061B일 때.

| 항목 | 값 | 근거 |
|---|---|---|
| 래스터 인터럽트에서 다음 줄의 세로 스크롤이 정해지기까지 | MAME 약 140-165, Mednafen 125 | huc6260.cpp, huc6270.cpp(next_horz_state), pce_fast/vdc.cpp(line_leadin1)와 MAME 실험 |
| 고치기 전에 스크롤을 쓴 시점(줄 시작 기준) | 53-66. MAME의 경계 약 59와 겹쳐 프레임마다 결과가 달랐다 | tools/mame/raster.lua, 연속 화면 121장 |
| 고친 뒤 | 149-391. 안전한 구간은 MAME 약 60-515, Mednafen 약 46-501(계산) | raster.lua, 방 0-6에서 5,500프레임씩 |
