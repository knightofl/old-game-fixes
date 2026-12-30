# Kohakuiro no Yuigon - Korean Patch (MSX2)

[English](#english) | [한국어](#한국어)

| Title / 타이틀 | Investigation / 수사 |
|---|---|
| ![Title](screenshots/aa.png) | ![Investigation](screenshots/bb.png) |
| **Dialogue / 대화** | **Opening demo / 오프닝 데모** |
| ![Dialogue](screenshots/cc.png) | ![Opening demo](screenshots/dd.png) |

## English

A Korean translation patch for the MSX2 disk version of *Kohakuiro no Yuigon* (琥珀色の遺言, "The Amber Will", Riverhill Soft), a Ryunosuke Todo detective adventure in the 1920 Series.
The game disk images are not included. Apply the patches to your own copies of the original disk images.

**Current version: v1.0** (2026-12-30)

### How to apply

1. Prepare the three original disk images (`.dsk`, 720KB each).
2. Open a patcher that supports BPS, such as [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/), and apply each patch from the [`release`](release) folder to the disk with the same number.

   | Disk | Contents | Patch |
   |---|---|---|
   | Disk 1 | Game (boot disk) | `Kohakuiro_no_Yuigon_KO_v1.0_Disk1.bps` |
   | Disk 2 | Game data | `Kohakuiro_no_Yuigon_KO_v1.0_Disk2.bps` |
   | Disk 3 | Opening demo | `Kohakuiro_no_Yuigon_KO_v1.0_Disk3.bps` |

3. Start the game from patched disk 1. Always use disks 1 and 2 patched with the same version.

A BPS patch will not apply if your original differs from the values below. A disk you have already saved a game on may also be refused, because its contents have changed. Every image is 737,280 bytes, before and after patching.

| Disk | | Original | Patched (v1.0) |
|---|---|---|---|
| **Disk 1** | CRC32 | `a7243795` | `8347167a` |
|  | MD5 | `941a32466ce59a357190b8e8e2dcb5c8` | `9f3b0e8b236330718f5b2b6b7a57a5a1` |
|  | SHA-1 | `db05159539daebe28b66921209161295999af6d3` | `3e69715a86ef7aa6631007f8634bb0dd264f0735` |
| **Disk 2** | CRC32 | `b0e1eae4` | `9d9094fd` |
|  | MD5 | `580f12384bde527453271001535d654a` | `1bc7ddb2bd8af77bf5816844597333e1` |
|  | SHA-1 | `a7c082f99cfa46323e641a52962e7d673fd7a6bd` | `9bdaad16ae3fc4413e752dd7689a61cc1338ac42` |
| **Disk 3** | CRC32 | `daaf92c2` | `e3ceb25e` |
|  | MD5 | `b7ef97a2cc2433f1e3eabb4c17a63925` | `5773b203714ca7739bcf165ea32251d6` |
|  | SHA-1 | `fbe01190e5b674d08b39b7d3cbca136fe52bf8a5` | `da5cfb4cddda442e1b77cab32adc3849c21e9a5c` |

There is also a 4-disk dump of this game, with the disks in a different order and damaged data in places. Its game disks do not match these patches.

### Requirements

- A **memory mapper of 128KB or more**. The Korean font and text data are kept there. With 64KB, the text is garbled.
- The opening demo on disk 3 uses MSX2+ screen modes.

### Playing

- **Disks:** boot from disk 1 and insert disk 2 when asked. After that, whenever the disk icon blinks at the bottom of the screen, insert whichever of disks 1 and 2 is not in the drive.
- **Opening demo:** disk 3 only plays the demo and is not needed during the game. Boot from it to watch it.
- **Controls:** choose with the cursor keys and confirm with Space. A mouse also works, but the game does not show a pointer, and neither does the original.

### What was changed

**Text**

- About 2,700 lines of dialogue and narration, including character profiles and investigation status.
- More than 230 menu entries: actions, rooms, people, evidence, cards, and the save and load menus.
- Disk-swap prompts and system messages.
- Scores on the evaluation screen, which the original shows in kanji numerals, are now written out in Korean.

**Pictures on the game disk**

- Title logo and the lines on both sides of it, redrawn in the style of the original.
- Prologue: the vertical story text, the series and case titles, and the production credit.
- Relationship chart: the names of all characters and the legend.
- Floor plan title, floor buttons and the "류노스케의 행동" (Ryunosuke's actions) header.
- Evidence and suspect analysis forms, evaluation screen and settings screen.
- "To be continued" at the end of a day, the closing text, the ending letter and the final "끝" (The End).
- Ending letter: the photo behind the text was filled in from the surrounding picture where the Japanese text used to be.

**Opening demo (disk 3)**

- Production credit, title, introduction, four caption screens, the vertical text over the photos, the release notice, and the advert for *Kiss of Murder*.

**Font and text display**

- The original draws dialogue with the machine's built-in Kanji ROM font, squeezed from 16 to 11 lines. The patch replaces this with its own text routine and Galmuri11 Condensed at its original 11-line height, so nothing is squeezed.
- Spaces and punctuation take half a cell, so more Korean text fits on each line.
- On the evidence and suspect forms, vertical text is set one character per cell, with full-width Galmuri11 digits. Long entries are tightened to fit the sheet.
- Labels in the game's pictures are drawn to suit the tall dots of the screen, so that Galmuri keeps its original shape.
- The font and compressed text data are stored in unused disk space and loaded into the memory mapper at start-up. They do not overlap the save area.

**Bugs fixed (all present in the original game)**

- Fixed a freeze. It could stop at random with one long note, for example while going in and out of the relationship chart. The cause was the music interrupt routine being entered again before it had finished.
- The "insert the correct disk" warning shown when loading fails stayed on the screen for good. It now disappears after about two seconds.
- Loading from a blank disk filled with zeros was accepted as a valid save and wiped the current progress. It now shows the warning instead.

### Saving and loading

Open "수사 상황 분석" (case analysis), then choose "수사 파일 저장" to save or "수사 파일 불러오기" to load. There are four files. Saves are written to the disk 1 image.

**Keep disk 1 in the drive when you save.** The game does not check which disk is inserted. With disk 2 in the drive, the save goes onto disk 2 and can overwrite game data.

A new version must be applied to the original disks again, and the resulting disk 1 will not contain your earlier saves.

### Tested on

Booting, changing disks, early dialogue and menus, the relationship chart, the evidence and suspect analysis screens, the evaluation screen, saving and loading were checked in openMSX as a Panasonic FS-A1ST. The patch has not been tested on real hardware.

### Known issues

- The game has not been played from start to finish with the patch. Many late-game lines and the ending have not been checked in the game itself.
- In the ending letter, the photo behind the text was refilled where the Japanese text used to be, so those parts differ slightly from the original.
- The room list for the second floor has two entries named "곁방". The original also uses the same name for both.

If you find a problem or an awkward line, please open an issue with a screenshot.

### Changelog

- **v1.0** (2026-12-30): First public release. Full Korean text and pictures on all three disks, and fixes for the original music freeze and load-screen bugs.
  - The disk 1 patch was replaced after the first upload. If the SHA-1 of your freshly patched disk 1 is `f0760166c24a5bb8665df5b1de2a5035356de1e6`, download the patch again. Disks 2 and 3 are unchanged.
  - Fixed in the replacement: the top-left corner of the picture was corrupted on the "insert disk 2" screen after leaving the case analysis; Japanese labels remained on the evidence form; vertical text on the evidence and suspect forms was broken after spaces and digits.

### Fonts and rights

- Text: [Galmuri](https://github.com/quiple/galmuri), SIL Open Font License 1.1.
- Title logo: based on Hahmlet, SIL Open Font License 1.1.
- Prologue, ending and opening demo lettering: Nanum Myeongjo, Hahmlet, Do Hyeon and Black Han Sans, SIL Open Font License 1.1.
- All rights to the game and its artwork belong to their respective owners. This is an unofficial fan patch.

---

## 한국어

탐정 도도 류노스케가 나오는 1920 시리즈의 추리 어드벤처 *호박색의 유언* (琥珀色の遺言, 리버힐소프트) MSX2 디스크판의 한글패치입니다.
게임 디스크 이미지는 들어 있지 않습니다. 가지고 계신 원본 디스크 이미지에 패치를 적용해서 쓰세요.

**현재 버전: v1.0** (2026-12-30)

### 적용 방법

1. 원본 디스크 이미지 3장(`.dsk`, 장당 720KB)을 준비합니다.
2. [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/)처럼 BPS를 지원하는 프로그램에서 [`release`](release) 폴더의 패치를 같은 번호의 디스크에 각각 적용합니다.

   | 디스크 | 내용 | 패치 |
   |---|---|---|
   | 디스크 1 | 게임(부팅 디스크) | `Kohakuiro_no_Yuigon_KO_v1.0_Disk1.bps` |
   | 디스크 2 | 게임 데이터 | `Kohakuiro_no_Yuigon_KO_v1.0_Disk2.bps` |
   | 디스크 3 | 오프닝 데모 | `Kohakuiro_no_Yuigon_KO_v1.0_Disk3.bps` |

3. 패치한 디스크 1로 게임을 시작합니다. 디스크 1과 2는 항상 같은 버전으로 패치한 것을 쓰세요.

BPS 패치는 원본이 아래 값과 다르면 적용되지 않습니다. 이미 게임을 저장한 디스크도 내용이 바뀌어 있어 적용되지 않을 수 있습니다. 크기는 패치 전후 모두 737,280바이트입니다.

| 디스크 | | 원본 | 패치 적용 후 (v1.0) |
|---|---|---|---|
| **디스크 1** | CRC32 | `a7243795` | `8347167a` |
|  | MD5 | `941a32466ce59a357190b8e8e2dcb5c8` | `9f3b0e8b236330718f5b2b6b7a57a5a1` |
|  | SHA-1 | `db05159539daebe28b66921209161295999af6d3` | `3e69715a86ef7aa6631007f8634bb0dd264f0735` |
| **디스크 2** | CRC32 | `b0e1eae4` | `9d9094fd` |
|  | MD5 | `580f12384bde527453271001535d654a` | `1bc7ddb2bd8af77bf5816844597333e1` |
|  | SHA-1 | `a7c082f99cfa46323e641a52962e7d673fd7a6bd` | `9bdaad16ae3fc4413e752dd7689a61cc1338ac42` |
| **디스크 3** | CRC32 | `daaf92c2` | `e3ceb25e` |
|  | MD5 | `b7ef97a2cc2433f1e3eabb4c17a63925` | `5773b203714ca7739bcf165ea32251d6` |
|  | SHA-1 | `fbe01190e5b674d08b39b7d3cbca136fe52bf8a5` | `da5cfb4cddda442e1b77cab32adc3849c21e9a5c` |

이 게임은 디스크 순서가 다르고 일부 데이터가 손상된 4장짜리 덤프도 있습니다. 그 덤프의 게임 디스크에는 이 패치가 적용되지 않습니다.

### 필요 사양

- **메모리 매퍼 128KB 이상**. 한글 글꼴과 문장 데이터를 여기에 올립니다. 64KB에서는 글자가 깨집니다.
- 디스크 3의 오프닝 데모는 MSX2+ 화면 모드를 씁니다.

### 플레이 안내

- **디스크:** 디스크 1로 부팅하고, 안내가 나오면 디스크 2를 넣습니다. 그 뒤로 화면 아래에 디스크 그림이 깜박이면 디스크 1과 2 가운데 지금 들어 있지 않은 쪽을 넣으세요.
- **오프닝 데모:** 디스크 3은 데모만 나오고 게임 중에는 쓰지 않습니다. 보려면 디스크 3으로 부팅하세요.
- **조작:** 방향키로 고르고 스페이스로 정합니다. 마우스도 쓸 수 있지만 포인터는 보이지 않습니다. 원본도 그렇습니다.

### 바뀐 내용

**글**

- 대사와 지문 약 2,700개. 인물 소개와 수사 상황 문구도 들어갑니다.
- 메뉴 항목 230여 개. 행동, 방, 인물, 증거품, 카드, 저장과 불러오기 메뉴입니다.
- 디스크 교체 안내와 시스템 문구.
- 수사 단계 평가의 점수. 원본의 한자 숫자를 "삼십오점"처럼 한글로 바꿨습니다.

**게임 디스크의 그림 속 글자**

- 타이틀 로고와 양옆의 세로줄. 원본 느낌에 맞춰 다시 그렸습니다.
- 프롤로그의 세로글, 시리즈와 사건 제목, 제작사 표기.
- 인간관계도의 인물 이름 전체와 범례.
- 평면도 제목, 층 버튼, "류노스케의 행동" 제목.
- 증거품 분석과 용의자 분석 양식, 수사 단계 평가 화면, 환경 설정 화면.
- 하루 끝의 "계속", 마지막 글, 엔딩의 편지, "끝".
- 엔딩의 편지는 일본어 글자를 지운 자리의 배경 사진을 주변 그림으로 메웠습니다.

**오프닝 데모(디스크 3)**

- 제작사 표기, 타이틀, 도입 문단, 자막 화면 4장, 사진 위 세로글, 발매 안내, *Kiss of Murder* 광고.

**글꼴과 글자 출력**

- 원본은 본체에 든 한자 롬 글꼴을 16줄에서 11줄로 눌러서 대사를 찍습니다. 이 부분을 새 출력 코드로 바꾸고, 높이가 원래 11줄인 갈무리11 Condensed를 누르지 않고 넣었습니다.
- 띄어쓰기와 문장 부호를 반 칸으로 줄여 한 줄에 더 많은 글이 들어갑니다.
- 증거품과 용의자 분석의 세로글은 한 칸에 한 글자씩 놓고, 숫자는 한글과 크기가 같은 갈무리11을 씁니다. 긴 문구는 용지 안에 들어가도록 간격을 줄입니다.
- 그림 속 갈무리 글자는 세로로 긴 화면 점에 맞춰 찍어서 원래 모양대로 보입니다.
- 글꼴과 압축한 문장 데이터는 디스크의 빈 곳에 넣고 시작할 때 메모리 매퍼에 올립니다. 저장 영역과는 겹치지 않습니다.

**버그 수정 (모두 원본 게임에 있던 것)**

- 멈춤 버그를 고쳤습니다. 인간관계도를 드나들 때처럼 음이 길게 늘어지면서 무작위로 멈추던 문제로, 음악 인터럽트 처리가 끝나기 전에 다시 실행되는 것이 원인이었습니다.
- 불러오기에 실패했을 때 나오는 "디스크를 제대로 넣어 주십시오" 경고가 화면에 계속 남았습니다. 이제 약 2초 뒤에 사라집니다.
- 0으로 채워진 빈 디스크를 정상 저장으로 읽어 진행 상태가 지워졌습니다. 이제 경고가 나오고 진행 상태는 그대로 남습니다.

### 저장과 불러오기

"수사 상황 분석"에서 "수사 파일 저장"으로 저장하고 "수사 파일 불러오기"로 불러옵니다. 파일은 네 개까지 쓸 수 있고, 저장 내용은 디스크 1 이미지에 기록됩니다.

**저장할 때는 디스크 1을 넣어 두세요.** 게임은 어느 디스크가 들어 있는지 확인하지 않습니다. 디스크 2가 들어 있으면 디스크 2에 저장되어 게임 데이터를 덮어쓸 수 있습니다.

새 버전이 나오면 원본 디스크에 다시 적용해야 하며, 이때 만들어지는 디스크 1에는 이전 저장 내용이 들어 있지 않습니다.

### 확인한 환경

openMSX의 Panasonic FS-A1ST에서 부팅, 디스크 교체, 초반 대사와 메뉴, 인간관계도, 증거품 분석과 용의자 분석, 수사 단계 평가, 저장과 불러오기를 확인했습니다. 실제 기기에서는 시험하지 않았습니다.

### 알려진 문제

- 패치를 적용하고 처음부터 끝까지 이어서 플레이해 보지는 않았습니다. 후반부 대사 상당수와 엔딩은 게임 안에서 직접 확인하지 못했습니다.
- 엔딩의 편지는 일본어 글자가 있던 자리의 배경 사진을 메워 그린 것이라 원본과 조금 다릅니다.
- 2층 방 목록에 "곁방"이 두 개 있습니다. 원본도 두 곳의 이름이 같습니다.

이상한 곳이나 어색한 문장을 발견하면 화면과 함께 이슈로 알려 주세요.

### 변경 내역

- **v1.0** (2026-12-30): 첫 공개. 디스크 3장의 글과 그림 전체 한글화, 원본의 음악 멈춤 버그와 불러오기 버그 수정.
  - 처음 올린 뒤 디스크 1 패치를 교체했습니다. 원본에 막 패치한 디스크 1의 SHA-1이 `f0760166c24a5bb8665df5b1de2a5035356de1e6`이면 패치를 다시 받아 주세요. 디스크 2와 3은 그대로입니다.
  - 교체하면서 고친 것: 수사 상황 분석에서 나올 때 "디스크 2를 드라이브에 넣어 주십시오" 화면의 왼쪽 위 그림이 깨지던 문제, 증거품 분석 양식에 남아 있던 일본어, 증거품과 용의자 분석의 세로글이 공백과 숫자 뒤에서 깨지던 문제.

### 글꼴과 권리

- 본문: [갈무리(Galmuri)](https://github.com/quiple/galmuri), SIL Open Font License 1.1.
- 타이틀 로고: 함렛(Hahmlet)을 바탕으로 다듬음, SIL Open Font License 1.1.
- 프롤로그, 엔딩, 오프닝 데모의 글자: 나눔명조, 함렛, 도현체, 검은고딕(Black Han Sans), SIL Open Font License 1.1.
- 게임과 그림의 권리는 원저작권자에게 있습니다. 이 패치는 비공식 팬 작업물입니다.
