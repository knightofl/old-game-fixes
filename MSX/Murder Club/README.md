# J.B. Harold: Murder Club - Korean Patch (MSX2)

[English](#english) | [한국어](#한국어)

| Title / 타이틀 | Opening / 오프닝 |
|---|---|
| ![Title](screenshots/aa.png) | ![Opening](screenshots/bb.png) |
| **Police station / 경찰서** | **Questioning / 탐문** |
| ![Police station](screenshots/cc.png) | ![Questioning](screenshots/dd.png) |

## English

A Korean translation patch for the MSX2 disk version of *Murder Club* (殺人倶楽部, Riverhill Soft / Microcabin), the first game in the J.B. Harold series.
The game disk image is not included. Apply the patch to your own copy of the original disk image.

**Current version: v1.0** (2026-12-30)

### How to apply

1. Prepare the original disk image (`.dsk`, 720KB).
2. Open a patcher that supports BPS, such as [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/), and select the original disk and `Murder_Club_KO_v1.0.bps` from the [`release`](release) folder.
3. Start the game with the patched disk image.

A BPS patch will not apply if your original differs from the values below. A disk you have already saved a game on may also be refused, because its contents have changed.

| | Original | Patched (v1.0) |
|---|---|---|
| Size | 737,280 bytes | 737,280 bytes |
| CRC32 | `d7387eda` | `11f3d612` |
| MD5 | `5cbdee3ecb14c4057c187386c9e4a62b` | `4d590da9b2bca71aa414780a1a331df0` |
| SHA-1 | `c4b3bc5fc1c70352be39cb2846c6bffdaf128138` | `60476681eaa82d9dfca9861809652a8cb72e7260` |

### What was changed

- Dialogue, menus, the names of people and places, hints and system messages are now in Korean.
- The Japanese title "殺人倶楽部" on the title screen was redrawn as "살인클럽". The English logo is unchanged.
- The font is Galmuri11 Condensed, fitted to the game's 16x10 character cells. Letters that lost their shape at that height were adjusted.
- You can now save on the game disk. In the original, saving without changing disks overwrote game data and damaged the disk.

### Saving and loading

At the police station, choose "수사 휴식" (take a break) to save and "수사 재개" (resume investigation) to load. When the game asks for a data disk, you can do either of these:

- **Save on the game disk:** leave the disk in and continue.
- **Save on a separate disk:** insert a formatted 720KB disk image and continue. Use a disk kept only for saves, because the game writes directly to its sectors and can overwrite files on it.

Save disks made with the Japanese original also load.
A new version must be applied to the original disk again, and the resulting disk will not contain saves made on the game disk. Saves on a separate disk can still be used.

### Tested on

- The game runs in openMSX as a Panasonic FS-A1ST. The screenshots above were taken there.
- Dialogue, menus, the map, and saving and loading on both kinds of disk were checked in openMSX with a C-BIOS MSX2 setup that emulates disk access.
- The patch has not been tested on real hardware.

### Known issues

- Late-game scenes, naming the culprit and the ending have not been checked in the game itself.

If you find a problem or an awkward line, please open an issue with a screenshot.

### Changelog

- **v1.0** (2026-12-30): First public release

### Fonts and rights

- Text: [Galmuri](https://github.com/quiple/galmuri) 2.40.4, SIL Open Font License 1.1.
- Title lettering: based on Nanum Myeongjo ExtraBold, SIL Open Font License 1.1.
- All rights to the game and its artwork belong to their respective owners. This is an unofficial fan patch.

---

## 한국어

J.B. 해럴드 시리즈 1편 *Murder Club* (殺人倶楽部, 리버힐소프트 / 마이크로캐빈) MSX2 디스크판의 한글패치입니다.
게임 디스크 이미지는 들어 있지 않습니다. 가지고 계신 원본 디스크 이미지에 패치를 적용해서 쓰세요.

**현재 버전: v1.0** (2026-12-30)

### 적용 방법

1. 원본 디스크 이미지(`.dsk`, 720KB)를 준비합니다.
2. [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/)처럼 BPS를 지원하는 프로그램에서 원본 디스크와 [`release`](release) 폴더의 `Murder_Club_KO_v1.0.bps`를 고릅니다.
3. 만들어진 디스크 이미지로 게임을 시작합니다.

BPS 패치는 원본이 아래 값과 다르면 적용되지 않습니다. 이미 게임을 저장한 디스크도 내용이 바뀌어 있어 적용되지 않을 수 있습니다.

| | 원본 | 패치 적용 후 (v1.0) |
|---|---|---|
| 크기 | 737,280바이트 | 737,280바이트 |
| CRC32 | `d7387eda` | `11f3d612` |
| MD5 | `5cbdee3ecb14c4057c187386c9e4a62b` | `4d590da9b2bca71aa414780a1a331df0` |
| SHA-1 | `c4b3bc5fc1c70352be39cb2846c6bffdaf128138` | `60476681eaa82d9dfca9861809652a8cb72e7260` |

### 바뀐 내용

- 대사, 메뉴, 인물·장소 이름, 힌트, 시스템 문구를 한글로 옮겼습니다.
- 타이틀 화면의 일본어 제목 "殺人倶楽部"를 "살인클럽"으로 다시 그렸습니다. 영문 로고는 그대로입니다.
- 글꼴은 갈무리11 Condensed를 게임의 16x10 글자 칸에 맞춰 넣었습니다. 높이를 줄이면서 모양이 상한 글자는 따로 다듬었습니다.
- 게임 디스크에도 저장할 수 있습니다. 원본은 디스크를 바꾸지 않고 저장하면 게임 데이터를 덮어써서 디스크가 망가졌습니다.

### 저장과 불러오기

경찰서에서 "수사 휴식"으로 저장하고 "수사 재개"로 불러옵니다. 데이터 디스크를 넣으라고 나오면 둘 중 하나를 고를 수 있습니다.

- **게임 디스크에 저장:** 디스크를 바꾸지 않고 그대로 진행합니다.
- **별도 디스크에 저장:** 포맷한 720KB 디스크 이미지로 바꾸고 진행합니다. 섹터에 바로 기록해서 디스크 안의 파일을 덮어쓸 수 있으니, 저장용으로만 쓰는 디스크를 넣으세요.

일본어 원본으로 만든 저장 디스크도 불러올 수 있습니다.
새 버전이 나오면 원본 디스크에 다시 적용해야 하며, 이때 만들어지는 디스크에는 게임 디스크에 했던 저장이 들어 있지 않습니다. 별도 디스크에 한 저장은 계속 쓸 수 있습니다.

### 확인한 환경

- openMSX의 Panasonic FS-A1ST에서 실행됩니다. 위 스크린샷도 이 환경에서 찍었습니다.
- 대사, 메뉴, 지도, 두 가지 디스크의 저장과 불러오기는 디스크 접근을 흉내 낸 openMSX의 C-BIOS MSX2 환경에서 확인했습니다.
- 실제 기기에서는 시험하지 않았습니다.

### 알려진 문제

- 게임 후반 장면, 범인 지목, 엔딩은 게임 안에서 직접 확인하지 못했습니다.

이상한 곳이나 어색한 문장을 발견하면 화면과 함께 이슈로 알려 주세요.

### 변경 내역

- **v1.0** (2026-12-30): 첫 공개

### 글꼴과 권리

- 본문: [갈무리(Galmuri)](https://github.com/quiple/galmuri) 2.40.4, SIL Open Font License 1.1.
- 타이틀 글자: 나눔명조 ExtraBold를 바탕으로 다듬음, SIL Open Font License 1.1.
- 게임과 그림의 권리는 원저작권자에게 있습니다. 이 패치는 비공식 팬 작업물입니다.
