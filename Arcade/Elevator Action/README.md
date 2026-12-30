# Elevator Action - Commented Disassembly and PC Engine Port (Arcade)

[English](#english) | [한국어](#한국어)

| PC Engine port / PC엔진판 |
|---|
| ![PC Engine port](screenshots/dd.png) |

| Hidden "TAITO" text / 숨은 글자 "TAITO" | Building map / 건물 지도 |
|---|---|
| ![Hidden text](screenshots/aa.png) | ![Building map](screenshots/cc.png) |

| Unused early sprites (top) and final sprites (bottom) / 쓰이지 않는 옛 그림(위)과 지금 그림(아래) |
|---|
| ![Early sprites](screenshots/bb.png) |

## English

This project covers the arcade game *Elevator Action* (Taito, 1983):

- **Commented source** of all three programs on the board (main Z80, sound Z80, MC68705P3 protection chip), with comments in Korean
- **PC Engine port** (256KB HuCard) with its full commented source
- **Analysis** of hidden elements, copy protection, bugs and set differences
- **Tools** used for the analysis and for the port

The game ROMs, the finished ROM and the finished source files are not included, because they contain the original program and graphics. One command makes all of them from your own ROM set.

**Current version: v1.0** (2026-12-30)

### How to build

Use Linux, or WSL on Windows.

1. Install the tools: `sudo apt install python3-numpy pasmo dasm cc65`
2. Prepare your own ROM set (MAME set name `elevator`), as a zip or a folder.
3. In this folder, run:

```
python3 build.py elevator.zip
```

| Output in `build/` | Contents |
|---|---|
| `arcade/elevator_main.asm`, `elevator_sound.asm`, `elevator_mcu.asm` | Commented arcade sources, 21,885 lines. Reassembled and compared with your ROMs |
| `Elevator_Action_PCE_v1.0.pce` | PC Engine ROM |
| `pce_source/` | Full commented PC Engine source. `sh build.sh` in that folder makes the same ROM |

Add `--arcade` for the arcade sources only, or `--lab` to also set up the [analysis tools](analysis_tools/README.md).

PC Engine v1.0 ROM: 262,144 bytes, SHA-1 `9757f88f33df8ccfbea4dadd4cacae6ee341870b`

### Required ROMs

Files are found by SHA-1, so their names do not matter. `eb16.ic22` is needed only for `--lab`.

| File | SHA-1 |
|---|---|
| `ba3__01.2764.ic1` | `b4341d2c87285d7a3d1773e2d94b3f621ebb4489` |
| `ba3__02.2764.ic2` | `9dff36dcaf43a2403b9a3497512dfec228144a7c` |
| `ba3__03-1.2764.ic3` | `0f324c3adec27fcfebd779328db6f1da6cc8d227` |
| `ba3__04-1.2764.ic6` | `ae41e0089c7f445fa271f6af7e141b112f0009e6` |
| `ba3__09.2732.ic70` | `abb916d675ee85032697d656121d4f525202cab3` |
| `ba3__10.2732.ic71` | `9970fba3afeaaaa7fd217f0704fb9df9cf13cf65` |
| `ba3__11.mc68705p3.ic24` | `4c8f5d926ae2bec8fcb70692125b9e1c863166c6` |
| `ba3__05.2764.ic4` | `122369a0fc901b0a60a3fb3b3646427beb1cd0c6` |
| `ba3__06.2764.ic5` | `d18df5a5d054a35d20da04a3f35cf005387a1de4` |
| `ba3__07.2764.ic9` | `7815df72f0d7a5752628986ec97de96fa764699e` |
| `ba3__08.2764.ic10` | `2c2d4f82a4e6aa72510337ee330d8c22098a0944` |
| `eb16.ic22` | `d233f1bf8a3e6cd876853ffd721b9b64c61c9047` |

### PC Engine controls

| Button | Action |
|---|---|
| D-pad | Move, ride elevators |
| II / I | Shoot / jump and kick |
| SELECT | Insert coin |
| RUN | Start 1-player game (also inserts a coin when there is no credit) |
| I + RUN, or RUN on pad 2 | Start 2-player game |

2-button and 6-button pads both work, with or without a multitap.

### How close is the port?

The game code was translated instruction by instruction, and the display and sound mixing were written for the PC Engine. Running side by side with the arcade program for more than 200,000 ticks, the game state matched, apart from four bytes of an enemy sprite that is never drawn.

Differences from the arcade:

- It runs about 1% faster because of the screen refresh rate.
- With only six sound channels, quiet sounds such as footsteps drop out when many play at once.
- The protection chip and self-checks were removed. DIP switches are fixed in the source (easiest level, 3 lives, bonus life at 10,000).

### What was found in the arcade ROMs

- **Hidden text:** With default settings, insert five coins and start a 1-player game. After that game ends, hold Up + Fire and press 1P Start. "TAITO" appears while the button is held.
- **Early graphics:** An early sprite set, an old palette and an old screen layout remain. The [TCRF page](https://tcrf.net/Elevator_Action_(Arcade)) also describes the sprites.
- **Development leftovers:** A demo recording mode, and a factory test mode in the protection chip.
- **Copy protection:** The program checks itself in several ways and delays the penalty. One check freezes the game at the getaway car scene.
- **Bugs:** For example, the player's legs do not move when walking off a left-side escalator, because of a one-byte mistake.

### Folders

| Folder | Contents |
|---|---|
| `arcade/` | Tracer, disassemblers, source generator and the Korean comments (`ann/`) |
| `pce/` | Z80 to HuC6280 converter, graphics and sound converters, new display and sound code |
| `analysis_tools/` | Emulator and test scripts |
| `docs/` | [Hidden elements](docs/hidden_elements_ko.md) and [port notes](docs/pce_port_ko.md), in Korean |

### Known gaps

- The port was tested in emulators only (mednafen, MAME). It has not been tried on a real PC Engine.
- Rounds from the 5th on were tested by setting the round number, not by playing through.
- 1,941 bytes at 1E77h-260Bh in the arcade main ROM are never read, and their purpose is unknown.
- Comments marked `(추측)` are guesses.

If you find a problem, please open an issue with the address or a screenshot.

### Changelog

- **v1.0** (2026-12-30): First public release

### Credits and rights

- The code was traced with custom tools and cross-checked with Ghidra 12.2. Hardware addresses follow MAME's driver information.
- All rights to the game, its program and its artwork belong to their respective owners. This is an unofficial fan project for study and preservation.

---

## 한국어

아케이드 게임 *엘리베이터 액션* (Elevator Action, 타이토, 1983)의 분석과 이식 결과입니다.

- **한글 주석 소스:** 기판의 프로그램 세 개(본체 Z80, 사운드 Z80, 보호칩 MC68705P3)
- **PC엔진판:** 256KB HuCard 롬과 한글 주석이 달린 전체 소스
- **분석 내용:** 숨은 요소, 복제 방지 장치, 버그, 판본 차이
- **도구:** 분석과 이식에 쓴 프로그램

게임 롬, 완성된 PC엔진 롬, 완성된 소스 파일은 원본 프로그램과 그림이 담기기 때문에 넣지 않았습니다. 가지고 계신 롬으로 명령 하나를 실행하면 모두 만들어집니다.

**현재 버전: v1.0** (2026-12-30)

### 만드는 방법

리눅스나 윈도우의 WSL에서 실행합니다.

1. 필요한 프로그램을 설치합니다: `sudo apt install python3-numpy pasmo dasm cc65`
2. 가지고 계신 롬 세트(MAME 세트 이름 `elevator`)를 zip이나 폴더로 준비합니다.
3. 이 폴더에서 다음을 실행합니다.

```
python3 build.py elevator.zip
```

| `build/`에 나오는 것 | 내용 |
|---|---|
| `arcade/elevator_main.asm`, `elevator_sound.asm`, `elevator_mcu.asm` | 아케이드 한글 주석 소스 21,885줄. 다시 조립해 롬과 비교까지 합니다 |
| `Elevator_Action_PCE_v1.0.pce` | PC엔진 롬 |
| `pce_source/` | PC엔진판 한글 주석 전체 소스. 그 안의 `sh build.sh`로 같은 롬이 나옵니다 |

`--arcade`를 붙이면 아케이드 소스만 만들고, `--lab`을 붙이면 [분석 도구](analysis_tools/README.md)까지 준비합니다.

필요한 롬의 SHA-1과 PC엔진 롬의 SHA-1은 위 영문 [Required ROMs](#required-roms)와 [How to build](#how-to-build)에 있습니다. SHA-1로 찾으므로 파일 이름은 달라도 됩니다.

### PC엔진판 조작

| 버튼 | 동작 |
|---|---|
| 방향 | 이동, 엘리베이터 조종 |
| II / I | 총 / 점프와 발차기 |
| SELECT | 동전 |
| RUN | 1인용 시작(크레딧이 없으면 동전도 넣음) |
| I + RUN, 또는 2번 패드의 RUN | 2인용 시작 |

2버튼과 6버튼 패드를 모두 지원하고, 멀티탭이 있어도 없어도 됩니다.

### 아케이드와 얼마나 같은가

게임 코드는 한 명령씩 옮겼고, 화면과 소리 섞기는 PC엔진에 맞게 새로 짰습니다. 아케이드 프로그램과 나란히 20만 틱 넘게 돌려 게임 속 값을 견줬고, 화면에 그려지지 않는 적 스프라이트의 네 바이트 말고는 모두 같았습니다.

다른 점은 다음과 같습니다.

- 화면 주사율 차이로 약 1% 빠릅니다.
- 소리 채널이 여섯 개라, 소리가 한꺼번에 몰리면 발소리처럼 여린 소리가 빠집니다.
- 보호칩과 자기 검사는 뺐습니다. 딥스위치는 소스에 고정했습니다(가장 쉬움, 목숨 3, 10,000점에 보너스 목숨).

### 아케이드 롬에서 찾아낸 것

- **숨은 글자:** 기본 설정에서 동전 다섯 개를 넣고 1인용을 시작합니다. 그 판이 끝난 뒤 위 + 총을 누른 채 1인용 시작을 누르면, 누르고 있는 동안 "TAITO"가 나타납니다.
- **옛 그림:** 개발 초기의 스프라이트 한 벌, 옛 팔레트, 옛 화면 배치가 남아 있습니다. 스프라이트는 [TCRF](https://tcrf.net/Elevator_Action_(Arcade))에도 소개되어 있습니다.
- **개발용 기능:** 데모 녹화 모드와 보호칩의 공장 시험 모드가 남아 있습니다.
- **복제 방지:** 프로그램이 여러 방법으로 자신을 검사하고, 벌은 한참 뒤에 줍니다. 그중 하나는 도주 차 장면에서 게임을 멈춥니다.
- **버그:** 왼쪽 에스컬레이터에서 걸어 나갈 때 다리가 움직이지 않는 한 바이트 실수 등이 있습니다.

### 폴더

| 폴더 | 내용 |
|---|---|
| `arcade/` | 추적기, 역어셈블러, 소스 생성기, 한글 주석(`ann/`) |
| `pce/` | Z80을 HuC6280으로 옮기는 변환기, 그림과 소리 변환기, 새로 짠 화면과 소리 코드 |
| `analysis_tools/` | 에뮬레이터와 시험 프로그램 |
| `docs/` | [숨은 요소 정리](docs/hidden_elements_ko.md), [PC엔진 이식 기록](docs/pce_port_ko.md) |

### 아직 확인하지 못한 것

- PC엔진판은 에뮬레이터(mednafen, MAME)에서만 시험했습니다. 실제 PC엔진에서는 돌려 보지 못했습니다.
- 5라운드부터는 라운드 번호를 고쳐 넣고 시험했습니다. 처음부터 이어서 가 보지는 않았습니다.
- 아케이드 본체 롬 1E77h~260Bh의 1,941바이트는 아무도 읽지 않으며, 정체를 밝히지 못했습니다.
- `(추측)`이라고 적힌 주석은 확인하지 못한 풀이입니다.

이상한 곳을 발견하면 주소나 화면과 함께 이슈로 알려 주세요.

### 변경 내역

- **v1.0** (2026-12-30): 첫 공개

### 도움과 권리

- 코드는 직접 만든 도구로 추적하고 기드라 12.2와 대조했습니다. 하드웨어 주소는 MAME 드라이버 정보를 참고했습니다.
- 게임, 프로그램, 그림의 모든 권리는 각 권리자에게 있습니다. 연구와 보존을 위한 비공식 팬 프로젝트입니다.
