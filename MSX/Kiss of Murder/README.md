# Manhattan Requiem: Kiss of Murder - Korean Patch (MSX2)

[English](#english) | [한국어](#한국어)

| Title / 타이틀 | Opening / 오프닝 |
|---|---|
| ![Title](screenshots/aa.png) | ![Opening](screenshots/bb.png) |
| **Dialogue / 대화** | |
| ![Dialogue](screenshots/cc.png) | |

## English

A Korean translation patch for the MSX2 disk version of *Kiss of Murder* (殺意の接吻, Riverhill Soft), "another story of Manhattan Requiem" in the J.B. Harold series.
The game disk image is not included. Apply the patch to your own copy of the original disk image.

**Current version: v1.0** (2026-12-30)

### How to apply

1. Prepare the original disk image (`.dsk`, 720KB).
2. Open a patcher that supports BPS, such as [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/), and select the original disk and `Kiss_of_Murder_KO_v1.0.bps` from the [`release`](release) folder.
3. Start the game with the patched disk image.

A BPS patch will not apply if your original differs from the values below. A disk you have already saved a game on may also be refused, because its contents have changed.

| | Original | Patched (v1.0) |
|---|---|---|
| Size | 737,280 bytes | 737,280 bytes |
| CRC32 | `910ca5da` | `1a465344` |
| MD5 | `0c309542df75dce4ebc9b69aa75f4461` | `039f94a1eb9ce95c44d4bdb2df382fa8` |
| SHA-1 | `98a55569e0c84b8d07e87267e09ab265adc218d2` | `d6f9415ed55d745b276107574234bbc92c3d08b2` |

### What was changed

- Dialogue, menus, the names of people, places and items, the tagline on the logo screen, and the text in the ending picture are now in Korean.
- The title logo was already in English, so it is unchanged.
- The font is Galmuri11 in its original, unstretched shape.
- FM music now plays on machines such as the Panasonic FS-A1ST, where the original failed to find the built-in FM sound chip. This uses the [fix published by tiny-yarou](https://tiny-yarou.com/kaizoumsx_kissofmurder.html).
- The topic title above the dialogue is now cleared when you switch to another person. In the original it stayed on screen.
- The unreadable save in FILE・1 of the original dump, which only gave an error, was replaced with a new-game save.
- Restored five pictures that were corrupted in the original dump.
  - Two street pictures: taken from the MSX2 version of *Angels Flying in the Dark*, which contains the same pictures.
  - Portrait of a man: missing bytes in the lower part were filled in.
  - Roses (ending): the upper part is the original picture. The lower part was rebuilt from the X68000 version, matched to the colours and look of the MSX version.
  - Christmas tree (ending): almost all of the original was lost, so it was redrawn from the X68000 version.

### Saving and loading

To save, open the "수사 휴식" (take a break) menu, choose "수사 파일 SAVE", and pick FILE・1 or FILE・2. To load, go to the bar, "BAR 브레스", and choose "수사 재개" (resume investigation). Saves are written to the game disk image.
A new version must be applied to the original disk again, and the resulting disk will not contain your earlier saves.

### Tested on

Booting, dialogue and menus, FM music, saving and loading, the restored pictures and the ending screens were checked in openMSX as a Panasonic FS-A1ST. The patch has not been tested on real hardware.

### Known issues

- The lower part of the roses and the Christmas tree are reconstructions, so they may differ from the real MSX2 pictures. An undamaged MSX2 dump would be needed to restore them exactly.
- The game has not been played from start to finish with the patch. The ending was checked by jumping to it directly.

If you find a problem or an awkward line, please open an issue with a screenshot.

### Changelog

- **v1.0** (2026-12-30): First public release

### Font, credits and rights

- Font: [Galmuri](https://github.com/quiple/galmuri), SIL Open Font License 1.1.
- FM sound detection fix: [tiny-yarou](https://tiny-yarou.com/kaizoumsx_kissofmurder.html).
- All rights to the game and its artwork belong to their respective owners. This is an unofficial fan patch.

---

## 한국어

J.B. 해럴드 시리즈 *Manhattan Requiem*의 또 다른 이야기, *Kiss of Murder* (殺意の接吻, 리버힐소프트) MSX2 디스크판의 한글패치입니다.
게임 디스크 이미지는 들어 있지 않습니다. 가지고 계신 원본 디스크 이미지에 패치를 적용해서 쓰세요.

**현재 버전: v1.0** (2026-12-30)

### 적용 방법

1. 원본 디스크 이미지(`.dsk`, 720KB)를 준비합니다.
2. [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/)처럼 BPS를 지원하는 프로그램에서 원본 디스크와 [`release`](release) 폴더의 `Kiss_of_Murder_KO_v1.0.bps`를 고릅니다.
3. 만들어진 디스크 이미지로 게임을 시작합니다.

BPS 패치는 원본이 아래 값과 다르면 적용되지 않습니다. 이미 게임을 저장한 디스크도 내용이 바뀌어 있어 적용되지 않을 수 있습니다.

| | 원본 | 패치 적용 후 (v1.0) |
|---|---|---|
| 크기 | 737,280바이트 | 737,280바이트 |
| CRC32 | `910ca5da` | `1a465344` |
| MD5 | `0c309542df75dce4ebc9b69aa75f4461` | `039f94a1eb9ce95c44d4bdb2df382fa8` |
| SHA-1 | `98a55569e0c84b8d07e87267e09ab265adc218d2` | `d6f9415ed55d745b276107574234bbc92c3d08b2` |

### 바뀐 내용

- 대사, 메뉴, 인물·장소·물건 이름, 로고 화면의 문구, 엔딩 그림 속 글을 한글로 옮겼습니다.
- 타이틀 로고는 원본이 영문이라 그대로 두었습니다.
- 글꼴은 갈무리11을 늘리지 않고 원래 모양대로 넣었습니다.
- 원본이 내장 FM 음원을 찾지 못하던 Panasonic FS-A1ST 같은 기종에서도 FM 음악이 나옵니다. [tiny-yarou가 공개한 수정 방법](https://tiny-yarou.com/kaizoumsx_kissofmurder.html)을 적용했습니다.
- 다른 인물로 넘어가면 대사 위의 주제 제목이 지워집니다. 원본에서는 그대로 남아 있었습니다.
- 원본 덤프의 FILE・1에는 읽을 수 없는 저장 자료가 있어 오류만 나왔습니다. 이를 새 게임 상태의 저장으로 바꿨습니다.
- 원본 덤프에서 깨져 있던 그림 다섯 장을 복원했습니다.
  - 거리 그림 두 장: 같은 그림이 들어 있는 *Angels Flying in the Dark* MSX2판에서 가져왔습니다.
  - 남자 인물 그림: 아래쪽에서 빠진 바이트를 채웠습니다.
  - 장미(엔딩): 위쪽은 원본 그대로이고, 아래쪽은 X68000판을 바탕으로 MSX판 색과 느낌에 맞춰 다시 만들었습니다.
  - 크리스마스트리(엔딩): 원본이 거의 남아 있지 않아 X68000판을 바탕으로 다시 그렸습니다.

### 저장과 불러오기

"수사 휴식" 메뉴에서 "수사 파일 SAVE"를 고르고 FILE・1이나 FILE・2에 저장합니다. 불러올 때는 BAR 브레스에서 "수사 재개"를 고릅니다. 저장 내용은 게임 디스크 이미지에 기록됩니다.
새 버전이 나오면 원본 디스크에 다시 적용해야 하며, 이때 만들어지는 디스크에는 이전 저장 내용이 들어 있지 않습니다.

### 확인한 환경

openMSX의 Panasonic FS-A1ST에서 부팅, 대사와 메뉴, FM 음악, 저장과 불러오기, 복원한 그림, 엔딩 화면을 확인했습니다. 실제 기기에서는 시험하지 않았습니다.

### 알려진 문제

- 장미 아래쪽과 크리스마스트리는 다시 만든 그림이라 실제 MSX2판 그림과 다를 수 있습니다. 똑같이 되살리려면 손상되지 않은 MSX2 덤프가 필요합니다.
- 패치를 적용하고 처음부터 끝까지 이어서 플레이해 보지는 않았습니다. 엔딩은 그 장면으로 바로 넘어가서 확인했습니다.

이상한 곳이나 어색한 문장을 발견하면 화면과 함께 이슈로 알려 주세요.

### 변경 내역

- **v1.0** (2026-12-30): 첫 공개

### 글꼴, 도움, 권리

- 글꼴: [갈무리(Galmuri)](https://github.com/quiple/galmuri), SIL Open Font License 1.1.
- FM 음원 검출 수정: [tiny-yarou](https://tiny-yarou.com/kaizoumsx_kissofmurder.html).
- 게임과 그림의 권리는 원저작권자에게 있습니다. 이 패치는 비공식 팬 작업물입니다.
