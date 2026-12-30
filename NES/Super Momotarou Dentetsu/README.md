# Super Momotarou Dentetsu (Famicom, Japan) — Korean Translation

**Unofficial Korean Translation Patch — v1.0**

An unofficial patch that translates the Japanese Famicom version of *Super Momotarou Dentetsu* (スーパー桃太郎電鉄, Hudson Soft, 1992) into Korean.

[한국어 설명](#한국어)

## Screenshots

| | | |
|---|---|---|
| ![Title screen](./screenshots/aa.png) | ![Dialogue](./screenshots/bb.png) | ![Map](./screenshots/cc.png) |

## What's Translated

- Dialogue, menus, name entry, property list and system messages
- Title logo and the growing "슈퍼" (Super) animation
- Text drawn as graphics: month display, station and ferry signs, city names on the map, and the monthly greeting on the scroll

## Files

| File | Description |
|---|---|
| `releases/Super_Momotarou_Dentetsu_NES_KR_v1.0.bps` | Patch for the original ROM |

**The original game is not included in this repository.** You need your own ROM.

## Installation

1. Check that your ROM matches the "Original" column below.
2. Open [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/) or another patcher that supports BPS. Select your original ROM and the `.bps` file, and save the result as a new `.nes` file.
3. Start the game with the patched ROM.

| | Original | Patched (v1.0) |
|---|---|---|
| Size | 262,160 bytes | 524,304 bytes |
| CRC32 | `4667456d` | `1f695eca` |
| MD5 | `921f02ff4d08e3843c70e0bc9e6c0932` | `9f271928c44eabdd3b2d14a98d6da92a` |
| SHA-1 | `14aa2022e2c3978ef67e4793f1253a62f4ae3184` | `3906e5a3f9f7e4e27c7303dad51106fe62441db2` |

A BPS patch is refused if the original does not match.

- The table includes the 16-byte header of the `.nes` file. If your ROM has the same game data but a different header, the patch will be refused. Without the header, the original is 262,144 bytes with SHA-1 `d144e4dc539a1b7af88f6830f815bd10dc8e74cf`.
- The patched ROM grows from 256KB to 512KB of PRG ROM. It still uses mapper 1 (MMC1) with CHR RAM and battery-backed RAM, so your emulator or flash cartridge has to support 512KB MMC1 games.

When a new version comes out, apply it to the original ROM again, not to an already patched one.

## Secret Names

The names that open hidden screens now work in Korean. With four players, enter the names `음악`, `실로`, `가` and `자` in that order to open the sound test.

## Tested On

Tested in FCEUX: title screen, name entry, the start of a game, windows and dialogue during about 40,000 frames of random play, the property list, the load menu and the secret names. The patch has not been tested on real hardware.

## Known Issues

- The ending, staff roll and rare events have not been seen in the game itself.
- Continuing from a saved game has not been checked beyond the load menu.
- Some lines show both particle forms, as in `센다이(으)로`.
- The translation is a first version. The game has not been played from start to finish with the patch.

If you find a problem or an awkward line, please open an issue with a screenshot.

## Changelog

- **v1.0** (2026-12-30): First public release

## Fonts and Rights

- Text: [Galmuri](https://github.com/quiple/galmuri) 7 / 11 Bold, NanumSquareRound ExtraBold. Title logo: redrawn from Black Han Sans. All are under the SIL Open Font License 1.1.
- All rights to the game and its artwork belong to their respective owners. This is an unofficial fan patch.

---

## 한국어

**비공식 한글패치 — v1.0**

일본판 패미컴 게임 *슈퍼 모모타로 전철* (スーパー桃太郎電鉄, 허드슨, 1992)의 한글패치입니다.

### 번역한 것

- 대사, 메뉴, 이름 입력, 자산표, 시스템 문구
- 제목 로고와 커지면서 나오는 "슈퍼"
- 그림으로 된 글자: 달 표시, 역과 페리 간판, 지도 위 도시 이름, 매달 두루마리에 나오는 인사말

### 파일

| 파일 | 설명 |
|---|---|
| `releases/Super_Momotarou_Dentetsu_NES_KR_v1.0.bps` | 원본 롬용 패치 |

**게임 롬은 들어 있지 않습니다.** 가지고 계신 원본 롬에 패치를 적용해서 쓰세요.

### 적용 방법

1. 가지고 계신 롬이 아래 표의 "원본"과 같은지 확인합니다.
2. [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/)처럼 BPS를 지원하는 프로그램에서 원본 롬과 `.bps` 파일을 고르고, 결과를 새 `.nes` 파일로 저장합니다.
3. 패치한 롬으로 게임을 시작합니다.

| | 원본 | 패치 적용 후 (v1.0) |
|---|---|---|
| 크기 | 262,160바이트 | 524,304바이트 |
| CRC32 | `4667456d` | `1f695eca` |
| MD5 | `921f02ff4d08e3843c70e0bc9e6c0932` | `9f271928c44eabdd3b2d14a98d6da92a` |
| SHA-1 | `14aa2022e2c3978ef67e4793f1253a62f4ae3184` | `3906e5a3f9f7e4e27c7303dad51106fe62441db2` |

BPS 패치는 원본이 다르면 적용되지 않습니다.

- 표의 값은 `.nes` 파일 앞의 16바이트 헤더까지 넣어 계산한 것입니다. 게임 내용이 같아도 헤더가 다르면 패치가 적용되지 않습니다. 헤더를 뺀 원본은 262,144바이트, SHA-1 `d144e4dc539a1b7af88f6830f815bd10dc8e74cf`입니다.
- 패치한 롬은 PRG 롬이 256KB에서 512KB로 커집니다. 매퍼는 그대로 1번(MMC1)이고 CHR RAM과 배터리 램을 씁니다. 512KB MMC1 게임을 지원하는 에뮬레이터나 플래시 카트리지가 필요합니다.

새 버전이 나오면 이미 패치한 롬이 아니라 원본 롬에 다시 적용하세요.

### 비밀 이름

숨은 화면을 여는 이름도 한글로 바꿨습니다. 네 명으로 시작해 이름을 차례로 `음악`, `실로`, `가`, `자`로 넣으면 사운드 테스트가 열립니다.

### 확인한 환경

FCEUX에서 제목 화면, 이름 입력, 게임 시작, 무작위로 약 4만 프레임을 진행하는 동안의 창과 대사, 자산표, 불러오기 메뉴, 비밀 이름을 확인했습니다. 실제 기기에서는 시험하지 않았습니다.

### 알려진 문제

- 엔딩, 스태프 롤, 드물게 나오는 이벤트는 게임 안에서 직접 보지 못했습니다.
- 저장한 게임을 이어서 하는 것은 불러오기 메뉴까지만 확인했습니다.
- `센다이(으)로`처럼 조사가 두 가지로 함께 나오는 문장이 있습니다.
- 번역은 첫 판입니다. 패치를 적용하고 처음부터 끝까지 이어서 플레이해 보지는 않았습니다.

이상한 곳이나 어색한 문장을 발견하면 화면과 함께 이슈로 알려 주세요.

### 변경 내역

- **v1.0** (2026-12-30): 첫 공개

### 글꼴과 권리

- 본문: [Galmuri](https://github.com/quiple/galmuri) 7 / 11 Bold, NanumSquareRound ExtraBold. 제목 로고: Black Han Sans를 바탕으로 다시 그림. 모두 SIL Open Font License 1.1.
- 게임과 그림의 권리는 원저작권자에게 있습니다. 이 패치는 비공식 팬 작업물입니다.
