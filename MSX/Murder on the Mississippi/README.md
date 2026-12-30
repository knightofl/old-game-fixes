# Murder on the Mississippi - Korean Patch (MSX2)

[English](#english) | [한국어](#한국어)

| Title / 타이틀 | On deck / 갑판 | Cabin / 선실 |
|---|---|---|
| ![Title](screenshots/aa.png) | ![On deck](screenshots/bb.png) | ![Cabin](screenshots/cc.png) |

## English

A Korean translation patch for the Japanese MSX2 cartridge version of *Murder on the Mississippi* (ミシシッピー殺人事件, Jaleco, 1987).
The game ROM is not included. Apply the patch to your own copy of the original ROM.

**Current version: v1.0** (2026-12-30)

### How to apply

1. Prepare the original ROM (`.rom`, 128KB).
2. Open a patcher that supports BPS, such as [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/), and select the original ROM and `Murder_on_the_Mississippi_KO_v1.0.bps` from the [`release`](release) folder.
3. Start the game with the patched ROM. **Set the mapper type to ASCII8** if your emulator or flash cartridge asks for it or does not start the game.

In openMSX, the mapper can be set on the command line:

```
openmsx -cart "patched.rom" -romtype ASCII8
```

A BPS patch will not apply if your original differs from the values below.

| | Original | Patched (v1.0) |
|---|---|---|
| Size | 131,072 bytes (128KB) | 262,144 bytes (256KB) |
| CRC32 | `3f69a464` | `2030edc0` |
| MD5 | `5564c666d127fa6765b756311a19f45d` | `549c843b4718be81d7cf0fdf31955486` |
| SHA-1 | `d53a8efefe3714269538a91e5256c2938fe13239` | `6e99db7ec3d70c9cd9c251f052296386764f5a14` |

### Requirements

- An MSX2 or later. The original also requires MSX2.
- An emulator or flash cartridge that supports 256KB ASCII8 ROMs.

### Playing

These points are the same in the original game.

- **Starting:** right after power-on, pressing Space on the first title screen plays the opening demo. When the title returns with "PUSH SPACE KEY", press Space once to start.
- **Yes and no keys change:** when asked whether to take an item, Space means yes and Z means no. When asked whether to write a memo, Z means yes and Space means no. The keys are shown on screen.
- **After a game over:** both keys return to the title screen. Z (continue) keeps your notebook, evidence and investigation record. Space (start over) erases them.

### What was changed

**Text**

- All 484 dialogue and narration entries, including the opening, testimony and game over messages.
- Command menus for moving, searching, talking, showing evidence or memos, and making an accusation.
- The names of 17 evidence items and 7 characters.
- System messages, and the seven search results that name furniture, such as "침대가 있다" (There is a bed).

**Title screen**

- The Japanese logo was redrawn as "미시시피 살인사건", keeping the red letters, white shadow and position of the original. The sky behind it was filled in with the original dither pattern.

**Font and text display**

- Dialogue and menus use Galmuri11 Condensed, and the evidence and character lists use Galmuri7. Both keep their original shape and are not stretched.
- The original text routine handles 8x8 kana with voicing marks above them. A new routine draws Korean characters in 8x16 cells and keeps the original text colors.
- The original prints dialogue at slightly random intervals. The patch prints it at an even speed.
- The ROM was expanded from 128KB to 256KB to hold the Korean fonts and text.

**Memos**

- Memos store the first two lines of a statement, as in the original. The copy routine was rewritten for Korean text, and the statements you can write down were worded so that these two lines fit.

### Tested on

- The game runs in openMSX as a Panasonic FS-A1ST. The screenshots above were taken there.
- The opening, menus, early dialogue, search results, memo copying and the game over flow were checked in openMSX with a C-BIOS MSX2 setup.
- The patch has not been tested on real hardware.

### Known issues

- The game has not been played from start to finish with the patch. Mid-game and late-game scenes, the alibi testimony and the ending have not been checked in the game itself.

If you find a problem or an awkward line, please open an issue with a screenshot.

### Changelog

- **v1.0** (2026-12-30): First public release. Full Korean text and title logo.

### Fonts and rights

- Text: [Galmuri](https://github.com/quiple/galmuri) 2.40.4, SIL Open Font License 1.1.
- Title logo: based on East Sea Dokdo and Nanum Myeongjo ExtraBold, SIL Open Font License 1.1.
- All rights to the game and its artwork belong to their respective owners. This is an unofficial fan patch.

---

## 한국어

일본판 MSX2 카트리지 게임 *미시시피 살인사건* (ミシシッピー殺人事件, 자레코, 1987)의 한글패치입니다.
게임 롬은 들어 있지 않습니다. 가지고 계신 원본 롬에 패치를 적용해서 쓰세요.

**현재 버전: v1.0** (2026-12-30)

### 적용 방법

1. 원본 롬(`.rom`, 128KB)을 준비합니다.
2. [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/)처럼 BPS를 지원하는 프로그램에서 원본 롬과 [`release`](release) 폴더의 `Murder_on_the_Mississippi_KO_v1.0.bps`를 고릅니다.
3. 만들어진 롬으로 게임을 시작합니다. 에뮬레이터나 플래시 카트리지가 매퍼를 묻거나 게임이 시작되지 않으면 **매퍼를 ASCII8로 지정**하세요.

openMSX에서는 명령줄로 매퍼를 지정할 수 있습니다.

```
openmsx -cart "patched.rom" -romtype ASCII8
```

BPS 패치는 원본이 아래 값과 다르면 적용되지 않습니다.

| | 원본 | 패치 적용 후 (v1.0) |
|---|---|---|
| 크기 | 131,072바이트 (128KB) | 262,144바이트 (256KB) |
| CRC32 | `3f69a464` | `2030edc0` |
| MD5 | `5564c666d127fa6765b756311a19f45d` | `549c843b4718be81d7cf0fdf31955486` |
| SHA-1 | `d53a8efefe3714269538a91e5256c2938fe13239` | `6e99db7ec3d70c9cd9c251f052296386764f5a14` |

### 필요 사양

- MSX2 이상. 원본도 MSX2가 필요합니다.
- 256KB ASCII8 롬을 지원하는 에뮬레이터나 플래시 카트리지.

### 플레이 안내

아래 내용은 원본 게임도 같습니다.

- **시작:** 전원을 켠 직후 첫 타이틀에서 스페이스를 누르면 오프닝 데모가 나옵니다. 데모가 끝나고 "PUSH SPACE KEY"가 있는 타이틀이 나오면 스페이스 한 번으로 시작합니다.
- **예/아니요 키가 바뀝니다:** 물건을 가져갈지 물을 때는 스페이스가 예, Z가 아니요입니다. 메모할지 물을 때는 Z가 예, 스페이스가 아니요입니다. 키는 화면에 나옵니다.
- **게임 오버 뒤:** 두 키 모두 타이틀로 돌아갑니다. Z(계속하기)는 수첩, 증거품, 조사 기록을 남기고, 스페이스(처음부터)는 모두 지웁니다.

### 바뀐 내용

**글**

- 대사와 지문 484개 전체. 오프닝, 증언, 게임 오버 문구도 들어갑니다.
- 이동, 찾기, 말하기, 증거품과 메모 보여 주기, 고발 등 명령 메뉴.
- 증거품 17개와 인물 7명의 이름.
- 시스템 문구와 "침대가 있다"처럼 가구를 알려 주는 조사 결과 7개.

**타이틀 화면**

- 일본어 로고를 "미시시피 살인사건"으로 다시 그렸습니다. 빨간 글자, 흰 그림자, 위치는 원본에 맞췄고, 로고를 지운 하늘은 원본의 점 무늬로 메웠습니다.

**글꼴과 글자 출력**

- 대사와 메뉴는 갈무리11 Condensed, 증거품과 인물 목록은 갈무리7입니다. 둘 다 늘리지 않고 원래 모양대로 넣었습니다.
- 원본은 8x8 가나 위에 탁점을 따로 찍는 방식입니다. 한글을 8x16 칸에 찍는 새 출력 코드를 넣었고, 글자색은 원본 그대로입니다.
- 원본은 대사가 조금씩 불규칙한 간격으로 나옵니다. 패치에서는 일정한 속도로 나옵니다.
- 한글 글꼴과 문장을 넣기 위해 롬을 128KB에서 256KB로 늘렸습니다.

**메모**

- 메모에는 원본처럼 증언의 앞 두 줄이 저장됩니다. 복사 코드를 한글에 맞게 다시 만들고, 메모할 수 있는 증언은 앞 두 줄이 다 들어가도록 문장을 다듬었습니다.

### 확인한 환경

- openMSX의 Panasonic FS-A1ST에서 실행됩니다. 위 스크린샷도 이 환경에서 찍었습니다.
- 오프닝, 메뉴, 초반 대사, 조사 결과, 메모 복사, 게임 오버 동작은 openMSX의 C-BIOS MSX2 환경에서 확인했습니다.
- 실제 기기에서는 시험하지 않았습니다.

### 알려진 문제

- 패치를 적용하고 처음부터 끝까지 이어서 플레이해 보지는 않았습니다. 중후반 장면, 알리바이 증언, 엔딩은 게임 안에서 직접 확인하지 못했습니다.

이상한 곳이나 어색한 문장을 발견하면 화면과 함께 이슈로 알려 주세요.

### 변경 내역

- **v1.0** (2026-12-30): 첫 공개. 글 전체와 타이틀 로고 한글화.

### 글꼴과 권리

- 본문: [갈무리(Galmuri)](https://github.com/quiple/galmuri) 2.40.4, SIL Open Font License 1.1.
- 타이틀 로고: 동해독도체와 나눔명조 ExtraBold를 바탕으로 다듬음, SIL Open Font License 1.1.
- 게임과 그림의 권리는 원저작권자에게 있습니다. 이 패치는 비공식 팬 작업물입니다.
