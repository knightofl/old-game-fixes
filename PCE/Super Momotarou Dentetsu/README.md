# Super Momotarou Dentetsu (PC Engine, Japan) — Korean Translation

**Unofficial Korean Translation Patch — v1.0**

An unofficial patch that translates the Japanese PC Engine version of *Super Momotarou Dentetsu* (スーパー桃太郎電鉄, Hudson Soft, 1989) into Korean.

[한국어 설명](#한국어)

## Screenshots

| | | |
|---|---|---|
| ![Title screen](./screenshots/aa.png) | ![Dialogue](./screenshots/bb.png) | ![Map](./screenshots/cc.png) |

## What's Translated

- Dialogue, menus, name entry, quizzes and system messages
- Title logo (the English "SUPER" is kept)
- Text drawn as graphics: the month display, station names, station and ferry signs on the map, the remaining-spaces display and the baseball scoreboard

## Files

| File | Description |
|---|---|
| `releases/Super_Momotarou_Dentetsu_PCE_KR_v1.0.bps` | Patch for the original ROM |

**The original game is not included in this repository.** You need your own ROM.

## Installation

1. Check that your ROM matches the "Original" column below.
2. Open [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/) or another patcher that supports BPS. Select your original ROM and the `.bps` file, and save the result as a new `.pce` file.
3. Start the game with the patched ROM.

| | Original | Patched (v1.0) |
|---|---|---|
| Size | 393,216 bytes | 1,048,576 bytes |
| CRC32 | `3eb5304a` | `eb086f29` |
| MD5 | `f365369bf476cebccb48f3a38fe39cc6` | `897affbe0b73587534ababf5bdc1dea3` |
| SHA-1 | `353a1ff7997df5d7be6ee03f1157fd746939ed61` | `0be23a985074bdd9c92b42cb857b5b25ad0883c1` |

A BPS patch is refused if the original does not match.

- The patched ROM grows from 384KB to 1MB. Your emulator or flash cartridge has to support 1MB HuCard ROMs.
- The table is for a ROM without a 512-byte copier header.

When a new version comes out, apply it to the original ROM again, not to an already patched one.

## Secret Names

The names that open hidden screens now work in Korean. With three players, enter `모모타로`, `음악`, `실` for the sound test, `모모타로`, `미술`, `실` for the picture viewer, or `모모타로`, `도서`, `실` for the text viewer.

## Tested On

Tested in Mednafen: title screen, name entry, the start of a game, map and dialogue, saving and continuing, and the secret names. The baseball scoreboard was checked by jumping to it directly. The patch has not been tested on real hardware.

## Known Issues

- The ending, staff roll and rare events have not been seen in the game itself.
- The translation is a first version. The game has not been played from start to finish with the patch.

If you find a problem or an awkward line, please open an issue with a screenshot.

## Changelog

- **v1.0** (2026-12-30): First public release

## Fonts and Rights

- Text: [Galmuri](https://github.com/quiple/galmuri) 7 / 9 / 11 / 11 Condensed, Noto Sans Black. Title logo: redrawn from Black Han Sans. All are under the SIL Open Font License 1.1.
- All rights to the game and its artwork belong to their respective owners. This is an unofficial fan patch.

---

## 한국어

**비공식 한글패치 — v1.0**

일본판 PC엔진 게임 *슈퍼 모모타로 전철* (スーパー桃太郎電鉄, 허드슨, 1989)의 한글패치입니다.

### 번역한 것

- 대사, 메뉴, 이름 입력, 퀴즈, 시스템 문구
- 제목 로고 (영문 "SUPER"는 그대로 둠)
- 그림으로 된 글자: 달 표시, 지도 위 역 이름, 역과 페리 간판, 남은 칸 표시, 야구 점수판

### 파일

| 파일 | 설명 |
|---|---|
| `releases/Super_Momotarou_Dentetsu_PCE_KR_v1.0.bps` | 원본 롬용 패치 |

**게임 롬은 들어 있지 않습니다.** 가지고 계신 원본 롬에 패치를 적용해서 쓰세요.

### 적용 방법

1. 가지고 계신 롬이 아래 표의 "원본"과 같은지 확인합니다.
2. [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/)처럼 BPS를 지원하는 프로그램에서 원본 롬과 `.bps` 파일을 고르고, 결과를 새 `.pce` 파일로 저장합니다.
3. 패치한 롬으로 게임을 시작합니다.

| | 원본 | 패치 적용 후 (v1.0) |
|---|---|---|
| 크기 | 393,216바이트 | 1,048,576바이트 |
| CRC32 | `3eb5304a` | `eb086f29` |
| MD5 | `f365369bf476cebccb48f3a38fe39cc6` | `897affbe0b73587534ababf5bdc1dea3` |
| SHA-1 | `353a1ff7997df5d7be6ee03f1157fd746939ed61` | `0be23a985074bdd9c92b42cb857b5b25ad0883c1` |

BPS 패치는 원본이 다르면 적용되지 않습니다.

- 패치한 롬은 384KB에서 1MB로 커집니다. 1MB 휴카드 롬을 지원하는 에뮬레이터나 플래시 카트리지가 필요합니다.
- 표의 값은 512바이트 카피어 헤더가 없는 롬 기준입니다.

새 버전이 나오면 이미 패치한 롬이 아니라 원본 롬에 다시 적용하세요.

### 비밀 이름

숨은 화면을 여는 이름도 한글로 바꿨습니다. 세 명으로 시작해 이름을 `모모타로`, `음악`, `실`로 넣으면 사운드 테스트, `모모타로`, `미술`, `실`은 그림 보기, `모모타로`, `도서`, `실`은 글 보기가 열립니다.

### 확인한 환경

Mednafen에서 제목 화면, 이름 입력, 게임 시작, 지도와 대사, 저장하고 이어서 하기, 비밀 이름을 확인했습니다. 야구 점수판은 그 화면으로 바로 넘어가서 확인했습니다. 실제 기기에서는 시험하지 않았습니다.

### 알려진 문제

- 엔딩, 스태프 롤, 드물게 나오는 이벤트는 게임 안에서 직접 보지 못했습니다.
- 번역은 첫 판입니다. 패치를 적용하고 처음부터 끝까지 이어서 플레이해 보지는 않았습니다.

이상한 곳이나 어색한 문장을 발견하면 화면과 함께 이슈로 알려 주세요.

### 변경 내역

- **v1.0** (2026-12-30): 첫 공개

### 글꼴과 권리

- 본문: [Galmuri](https://github.com/quiple/galmuri) 7 / 9 / 11 / 11 Condensed, Noto Sans Black. 제목 로고: Black Han Sans를 바탕으로 다시 그림. 모두 SIL Open Font License 1.1.
- 게임과 그림의 권리는 원저작권자에게 있습니다. 이 패치는 비공식 팬 작업물입니다.
