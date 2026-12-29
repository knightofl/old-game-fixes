# Manhattan Requiem: Angels Flying in the Dark - Korean Patch (MSX2)

[English](#english) | [한국어](#한국어)

| Title / 타이틀 | Opening / 오프닝 |
|---|---|
| ![Title](screenshots/title.png) | ![Opening](screenshots/opening.png) |
| **Street / 거리** | **Dialogue / 대화** |
| ![Street](screenshots/street.png) | ![Dialogue](screenshots/office.png) |
| **Relationship chart / 인간관계 분석** | |
| ![Relationship chart](screenshots/chart.png) | |

## English

A Korean translation patch for the MSX2 version of *Manhattan Requiem: Angels Flying in the Dark* (Riverhill Soft), the second game in the J.B. Harold series.
The game disk image is not included. Apply the patch to your own copy of the original disk image.

**Current version: v1.0** (2026-12-30)

### How to apply

1. Prepare the original disk image (`.dsk`, 720KB).
2. Open a patcher that supports BPS, such as [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/), and select the original disk and `Manhattan_Requiem_KO_v1.0.bps` from the [`release`](release) folder.
3. Start the game with the patched disk image.

A BPS patch will not apply if your original differs from the values below. A disk you have already saved a game on may also be refused, because its contents have changed.

| | Original | Patched (v1.0) |
|---|---|---|
| Size | 737,280 bytes | 737,280 bytes |
| CRC32 | `6a3ec7ce` | `805fdb75` |
| MD5 | `e0cc8bcbb0983dfe30ca783e707cc1df` | `5e13e6078d07b21dc48c871a2f1b667d` |
| SHA-1 | `00422d4b82dfdac398063a0937b169275f0c656b` | `3744492aec4777fa3197f5757923dfa11b981012` |

### What was changed

- Dialogue, menus, the names of people, places and items, the suspend and analysis screens, and the opening text are now in Korean.
- The title logo was already in English, so it is unchanged.
- The font is Galmuri11 Condensed, fitted to the game's character cells.
- Fixed the cause of the "unsafe PSG port directions" warning in openMSX.
- Restored pictures that were corrupted in the original dump.
  - Record store interior: taken from the MSX2 version of *Kiss of Murder*, which contains the same picture.
  - Theatre street, ticket office and two newspapers: rebuilt from the X68000 pictures and the surviving MSX pictures, matched to the colours and look of the MSX version.
  - Relationship chart: the corrupted lower part was redrawn using the coordinates in the game and the X68000 version.

### Saving and loading

Go to the bar, "BAR 블레스", and choose "수사 중단" (suspend investigation) to save and "수사 재개" (resume investigation) to load. Saves are written to the game disk image.
A new version must be applied to the original disk again, and the resulting disk will not contain your earlier saves.

### Tested on

Booting, the opening, the restored pictures, saving and loading were checked in openMSX as a Panasonic FS-A1ST. The patch has not been tested on real hardware.

### Known issues

- In the opening, part of the picture beside the window scene and the screens after the text could not be restored, because the data is missing from the original dump.
- The ending and late-game scenes have not been checked in the game itself.

If you find a problem or an awkward line, please open an issue with a screenshot.

### Changelog

- **v1.0** (2026-12-30): First public release

### Font and rights

- Font: [Galmuri](https://github.com/quiple/galmuri) 2.40.3, SIL Open Font License 1.1. The full text is in the [`license`](license) folder.
- All rights to the game and its artwork belong to their respective owners. This is an unofficial fan patch.

---

## 한국어

J.B. 해럴드 시리즈 2편 *Manhattan Requiem: Angels Flying in the Dark* (리버힐소프트) MSX2판의 한글패치입니다.
게임 디스크 이미지는 들어 있지 않습니다. 가지고 계신 원본 디스크 이미지에 패치를 적용해서 쓰세요.

**현재 버전: v1.0** (2026-12-30)

### 적용 방법

1. 원본 디스크 이미지(`.dsk`, 720KB)를 준비합니다.
2. [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/)처럼 BPS를 지원하는 프로그램에서 원본 디스크와 [`release`](release) 폴더의 `Manhattan_Requiem_KO_v1.0.bps`를 고릅니다.
3. 만들어진 디스크 이미지로 게임을 시작합니다.

BPS 패치는 원본이 아래 값과 다르면 적용되지 않습니다. 이미 게임을 저장한 디스크도 내용이 바뀌어 있어 적용되지 않을 수 있습니다.

| | 원본 | 패치 적용 후 (v1.0) |
|---|---|---|
| 크기 | 737,280바이트 | 737,280바이트 |
| CRC32 | `6a3ec7ce` | `805fdb75` |
| MD5 | `e0cc8bcbb0983dfe30ca783e707cc1df` | `5e13e6078d07b21dc48c871a2f1b667d` |
| SHA-1 | `00422d4b82dfdac398063a0937b169275f0c656b` | `3744492aec4777fa3197f5757923dfa11b981012` |

### 바뀐 내용

- 대사, 메뉴, 인물·장소·물건 이름, 수사 중단·분석 화면, 오프닝 문장을 한글로 옮겼습니다.
- 타이틀 로고는 원본이 영문이라 그대로 두었습니다.
- 글꼴은 갈무리11 Condensed를 게임의 글자 칸에 맞춰 넣었습니다.
- openMSX에서 나오던 PSG 포트 방향 경고(unsafe PSG port directions)의 원인을 고쳤습니다.
- 원본 덤프에서 깨져 있던 그림을 복원했습니다.
  - 레코드 가게 안: 같은 그림이 들어 있는 *Kiss of Murder* MSX2판에서 가져왔습니다.
  - 극장 거리, 매표소, 신문 두 장: X68000판 그림과 MSX판의 남은 그림을 바탕으로 MSX판 색과 느낌에 맞춰 다시 만들었습니다.
  - 인간관계 분석 화면: 깨진 아래쪽을 게임 안의 좌표와 X68000판을 참고해 다시 그렸습니다.

### 저장과 불러오기

BAR 블레스에서 "수사 중단"으로 저장하고 "수사 재개"로 불러옵니다. 저장 내용은 게임 디스크 이미지에 기록됩니다.
새 버전이 나오면 원본 디스크에 다시 적용해야 하며, 이때 만들어지는 디스크에는 이전 저장 내용이 들어 있지 않습니다.

### 확인한 환경

openMSX의 Panasonic FS-A1ST에서 부팅, 오프닝, 복원한 그림, 저장과 불러오기를 확인했습니다. 실제 기기에서는 시험하지 않았습니다.

### 알려진 문제

- 오프닝에서 창밖 장면 옆에 나오는 그림 일부와 문장 뒤쪽 화면은 원본 덤프의 자료가 없어져 복원하지 못했습니다.
- 엔딩과 게임 후반 장면은 게임 안에서 직접 확인하지 못했습니다.

이상한 곳이나 어색한 문장을 발견하면 화면과 함께 이슈로 알려 주세요.

### 변경 내역

- **v1.0** (2026-12-30): 첫 공개

### 글꼴과 권리

- 글꼴: [갈무리(Galmuri)](https://github.com/quiple/galmuri) 2.40.3, SIL Open Font License 1.1. 전문은 [`license`](license) 폴더에 있습니다.
- 게임과 그림의 권리는 원저작권자에게 있습니다. 이 패치는 비공식 팬 작업물입니다.
