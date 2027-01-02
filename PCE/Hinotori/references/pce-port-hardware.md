# 이식에 필요한 PC 엔진 하드웨어 사실 (2026-12-31 확인)

CPU, 뱅크, 에뮬레이터 실행 방법은 `../../vigilante/references/`의 `pce_huc6280.md`, `mesence_testrunner.md`에 있다.

## 6버튼 패드
출처: https://github.com/dshadoff/PCE_Controller_Info (README, "6-button Controller Protocol", 원문 확인)
- 신호 방식은 2버튼 패드와 같다. CLR 펄스로 세는 스캔이 번갈아 바뀐다.
- 한 스캔은 방향과 RUN/SELECT/II/I, 다른 스캔은 SEL=HIGH에서 `0000`(방향 네 개 동시 눌림에 해당)과 SEL=LOW에서 추가 버튼.
- 추가 버튼은 RUN/SELECT/II/I 자리에 나온다. bit3 = VI, bit2 = V, bit1 = IV, bit0 = III.
- 두 번 스캔하고, 어느 스캔에 `0000`이 나올지 가정하지 말 것. 마우스도 `0000`을 낼 수 있다.
- 6버튼을 지원하지 않는 게임은 제대로 동작하지 않는다고 되어 있다.

## PSG
출처: https://github.com/mamedev/mame/blob/master/src/devices/sound/c6280.cpp (원문 확인, 에뮬레이터 구현이며 공식 문서는 아님)
- 채널 주기는 12비트. 파형 32샘플의 한 샘플마다 주기만큼 센다. 주기 0은 1000h로 취급.
- 노이즈는 채널 4·5(0부터 셈)만. 간격 = (31 - 값) x 64.
- 음량 32단계, 단계당 1.5dB.
- 계산: PCE f = 3.58MHz / (32 x N), MSX PSG f = 1.79MHz / (16 x N). 두 값이 같으므로 톤 주기를 그대로 쓸 수 있다.
  AY의 음량은 단계당 약 3dB라 PCE 값은 약 2배로 잡는다(귀로 확인할 것).

## VDC / VCE
출처: https://github.com/asterick/TurboSharp/blob/master/Text/pcetech.txt (비공식 기술 문서, 원문 확인)
- BAT는 VRAM 0번지부터. 32x32부터 128x64까지. 화면보다 작으면 되풀이된다.
- 스프라이트 64장, 16x16–32x64, 줄당 16장(16픽셀 폭 기준).
- VCE 512항목 x 9비트(RGB 각 3비트). 배경 16팔레트, 스프라이트 16팔레트.

## 도구에서 확인한 것 (2026-12-31, 실행으로 확인)
- ca65는 `sta $0002`를 제로 페이지 명령으로 조립한다. VDC 포트에는 `sta a:$0002`로 쓴다.
- MesenCE 2.2.1의 `cpu.cycleCount`는 고속 모드에서 7.16MHz cycle 수와 같다(13 cycle 루프로 확인).
- MesenCE의 6버튼 패드 이름은 `PceAvenuePad6`, 입력 키는 `iii iv v vi`.
  출처: https://raw.githubusercontent.com/nesdev-org/MesenCE/2.2.1/Core/PCE/Input/PceAvenuePad6.h

## 도구와 원본 VDP에서 확인한 것 (2027-01-01, 실행으로 확인)
- ca65 2.18: `bbr0 zp,*+n`의 `*`는 명령 시작이 아니라 거리 바이트의 주소다. 목록 파일의 거리 값으로 확인.
- V9938 화면 모드 5의 HMMV·HMMM: x와 폭의 맨 아랫비트가 무시된다. openMSX에서 뜬 VRAM의 창 테두리로 확인(문서 원문은 찾아보지 않음).
