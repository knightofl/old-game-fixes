# 분석 도구 / Analysis tools

`python3 build.py elevator.zip --lab` 으로 `build/lab/` 에 준비한 뒤 그 안에서 실행합니다. gcc, numpy, Pillow 가 필요합니다.
Run `python3 build.py elevator.zip --lab` first, then run these inside `build/lab/`. They need gcc, numpy and Pillow. The scripts print in Korean.

| 도구 | 하는 일 / What it does |
|---|---|
| `emu/`, `ea.py`, `shot.py` | 본체 Z80 과 보호칩을 함께 돌리는 에뮬레이터와 화면 그리기 / Emulator for the main Z80 and protection chip, and a screen renderer |
| `python3 egg.py` | 숨은 TAITO 글자 띄우기 / Shows the hidden TAITO text |
| `python3 states.py` | 장면별 화면 모음 / Screens of each game state |
| `python3 tamper.py`, `python3 tamper2.py` | 복제 방지 장치 건드려 보기 / Copy-protection experiments |
| `python3 scr.py` | 틸트, 무료 플레이, 롬 오류 화면 / Tilt, free play and ROM error screens |
| `python3 hb2.py` | 심장박동이 끊겼을 때 / Missing heartbeat to the protection chip |
| `python3 esc.py 1` | 왼쪽 에스컬레이터 버그 확인 / Left escalator bug |
| `python3 gfxsheet.py` | 그림 롬을 한 장으로 / Graphics ROM sheet |
| `python3 gaps.py` | 코드가 아닌 구간 찾기 / Lists regions that are not code |

PC엔진판과 견주기 / Comparing with the PC Engine version (`pce_test/`):

| 명령 | 하는 일 / What it does |
|---|---|
| `python3 pce_test/lk1.py 3000` | 데모를 나란히 돌려 램 비교 / Attract mode, RAM compared every tick |
| `python3 pce_test/lk2.py 1 3000` | 난수 조작으로 램 비교 / Random play, RAM compared |
| `python3 pce_test/pix.py 1 1500 50` | 화면을 점 단위로 비교 / Screens compared pixel by pixel |
| `python3 pce_test/late.py "[(6,1500,1,0,0,1)]"` | 뒤쪽 라운드 비교 / Later rounds |

주소 추적기와 역어셈블러(`trace.py`, `z80d.py`, `d6805.py`), 소스 생성기(`gen.py`, `gmcu.py`)는 `arcade/` 에 있습니다.
The tracer, disassemblers and source generators are in `arcade/`.
