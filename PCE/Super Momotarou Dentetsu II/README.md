# Super Momotarou Dentetsu II (PC Engine, Japan) — Korean Translation

**Unofficial Korean Translation Patch — v1.0**

An unofficial patch that translates the Japanese PC Engine version of *Super Momotarou Dentetsu II* (スーパー桃太郎電鉄II, Hudson Soft, 1991) into Korean.

[한국어 설명](#한국어)

## Screenshots

| | | |
|---|---|---|
| ![Title screen](./screenshots/aa.png) | ![Dialogue](./screenshots/bb.png) | ![Map](./screenshots/cc.png) |

## What's Translated

- Dialogue, menus, name entry and system messages
- Title logo (the English "SUPER" and "II" are kept)
- Text drawn as graphics: the PBS news sign, month and calendar displays, station names, map signs and the computer player screen

## Files

| File | Description |
|---|---|
| `releases/Super_Momotarou_Dentetsu_II_PCE_KR_v1.0.bps` | Patch for the original ROM |

**The original game is not included in this repository.** You need your own ROM.

## Installation

1. Check that your ROM matches the "Original" column below.
2. Open [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/) or another patcher that supports BPS. Select your original ROM and the `.bps` file, and save the result as a new `.pce` file.
3. Start the game with the patched ROM.

| | Original | Patched (v1.0) |
|---|---|---|
| Size | 786,432 bytes | 786,432 bytes |
| CRC32 | `2bc023fc` | `c74052a5` |
| MD5 | `093ace8d5348cc81501ce292a7f34f62` | `f16803b79e669f80bd6b484a8467edcf` |
| SHA-1 | `a9e874453d18738d63523ace2419b7cd95a381a7` | `169ed520ed8e2cacbfeaf6683b5bf03afa0b56f2` |

A BPS patch is refused if the original does not match.

- The table is for a ROM without a 512-byte copier header.

When a new version comes out, apply it to the original ROM again, not to an already patched one.

## Secret Names

The names that open hidden screens now work in Korean. With two players, enter `음악` and `실` for the sound test, `미술` and `실` for the picture viewer, or `스태프` and `롤` for the staff roll. The name `에노피` changes the player's title.

## Tested On

Tested in a build of the Beetle PCE Fast emulator core: title screen, name entry, the start of a game, map and dialogue, saving and continuing, the secret names and the staff roll. The patch has not been tested on real hardware.

## Known Issues

- The year-end settlement and rare events have not been seen in the finished version.
- Some lines show both particle forms, as in `구시로(으)로`.
- The translation is a first version. The game has not been played from start to finish with the patch.

If you find a problem or an awkward line, please open an issue with a screenshot.

## Changelog

- **v1.0** (2026-12-30): First public release

## Fonts and Rights

- Text: [Galmuri](https://github.com/quiple/galmuri) 11 Condensed / 11 Bold, Black Han Sans, Noto Sans Black. Title logo: redrawn from Black Han Sans. All are under the SIL Open Font License 1.1.
- All rights to the game and its artwork belong to their respective owners. This is an unofficial fan patch.

---

## 한국어

**비공식 한글패치 — v1.0**

일본판 PC엔진 게임 *슈퍼 모모타로 전철 II* (スーパー桃太郎電鉄II, 허드슨, 1991)의 한글패치입니다.

### 번역한 것

- 대사, 메뉴, 이름 입력, 시스템 문구
- 제목 로고 (영문 "SUPER"와 "II"는 그대로 둠)
- 그림으로 된 글자: PBS 뉴스 간판, 달과 달력 표시, 역 이름, 지도 위 간판, 컴퓨터 상대 화면

### 파일

| 파일 | 설명 |
|---|---|
| `releases/Super_Momotarou_Dentetsu_II_PCE_KR_v1.0.bps` | 원본 롬용 패치 |

**게임 롬은 들어 있지 않습니다.** 가지고 계신 원본 롬에 패치를 적용해서 쓰세요.

### 적용 방법

1. 가지고 계신 롬이 아래 표의 "원본"과 같은지 확인합니다.
2. [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/)처럼 BPS를 지원하는 프로그램에서 원본 롬과 `.bps` 파일을 고르고, 결과를 새 `.pce` 파일로 저장합니다.
3. 패치한 롬으로 게임을 시작합니다.

| | 원본 | 패치 적용 후 (v1.0) |
|---|---|---|
| 크기 | 786,432바이트 | 786,432바이트 |
| CRC32 | `2bc023fc` | `c74052a5` |
| MD5 | `093ace8d5348cc81501ce292a7f34f62` | `f16803b79e669f80bd6b484a8467edcf` |
| SHA-1 | `a9e874453d18738d63523ace2419b7cd95a381a7` | `169ed520ed8e2cacbfeaf6683b5bf03afa0b56f2` |

BPS 패치는 원본이 다르면 적용되지 않습니다.

- 표의 값은 512바이트 카피어 헤더가 없는 롬 기준입니다.

새 버전이 나오면 이미 패치한 롬이 아니라 원본 롬에 다시 적용하세요.

### 비밀 이름

숨은 화면을 여는 이름도 한글로 바꿨습니다. 두 명으로 시작해 이름을 `음악`, `실`로 넣으면 사운드 테스트, `미술`, `실`은 그림 보기, `스태프`, `롤`은 스태프 롤이 열립니다. 이름을 `에노피`로 넣으면 직함이 바뀝니다.

### 확인한 환경

Beetle PCE Fast 에뮬레이터 코어에서 제목 화면, 이름 입력, 게임 시작, 지도와 대사, 저장하고 이어서 하기, 비밀 이름, 스태프 롤을 확인했습니다. 실제 기기에서는 시험하지 않았습니다.

### 알려진 문제

- 연말 결산과 드물게 나오는 이벤트는 완성판에서 직접 보지 못했습니다.
- `구시로(으)로`처럼 조사가 두 가지로 함께 나오는 문장이 있습니다.
- 번역은 첫 판입니다. 패치를 적용하고 처음부터 끝까지 이어서 플레이해 보지는 않았습니다.

이상한 곳이나 어색한 문장을 발견하면 화면과 함께 이슈로 알려 주세요.

### 변경 내역

- **v1.0** (2026-12-30): 첫 공개

### 글꼴과 권리

- 본문: [Galmuri](https://github.com/quiple/galmuri) 11 Condensed / 11 Bold, Black Han Sans, Noto Sans Black. 제목 로고: Black Han Sans를 바탕으로 다시 그림. 모두 SIL Open Font License 1.1.
- 게임과 그림의 권리는 원저작권자에게 있습니다. 이 패치는 비공식 팬 작업물입니다.
