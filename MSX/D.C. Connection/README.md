# J.B. Harold 3: D.C. Connection (MSX2, Japan) — Korean Translation

**Unofficial Korean Translation Patch — v1.0**

An unofficial patch that translates the Japanese MSX2 version of *J.B. Harold 3: D.C. Connection* (Riverhill Soft, 1989) into Korean.

[한국어 설명](#한국어)

## Screenshots

| | | |
|---|---|---|
| ![Title screen](./screenshots/aa.png) | ![Map and place name](./screenshots/bb.png) | ![Dialogue](./screenshots/cc.png) |

## What's Translated

- Dialogue and narration
- Menus, place names and system messages
- The story text that scrolls up the title screen
- The setup screen, disk-swap prompts and save list

**Not translated:** the title logo, and the English text drawn into the opening pictures.

## Files

| File | Description |
|---|---|
| `releases/DC_Connection_MSX_KR_v1.0_Disk1.ips` | Patch for disk 1 |
| `releases/DC_Connection_MSX_KR_v1.0_Disk2.ips` | Patch for disk 2 |
| `releases/DC_Connection_MSX_KR_v1.0_Disk3.ips` | Patch for disk 3 |
| `releases/Galmuri_LICENSE.txt` | License of the Korean font used in the patch |

**The original game is not included in this repository.** You need your own disk images.

## Original Disk Images

| Image | Size (bytes) | SHA-1 |
|---|---|---|
| Disk 1 | 737,280 | `9b2919c1c7725458305f8120975d94c2f6524d19` |
| Disk 2 | 737,280 | `6a6e5caaf72d3f9285bf5adc11e90ab7242f22c7` |
| Disk 3 | 737,280 | `c2bf5d6aff3b5b676fccdd010eedd67a4a2523ff` |

Use images that have **never been played**. The game writes settings and saves to its disks, so their hashes no longer match.

## Installation

1. Check that the SHA-1 of all three images matches the table above. IPS patchers do not check this for you.
2. Apply each `.ips` file to its own disk with any IPS patcher (for example Floating IPS or Lunar IPS). Save the results as new files and keep the originals.
3. Check the results before running the game:

   | Image | SHA-1 after patching |
   |---|---|
   | Disk 1 | `7909c6024357460e5b7adf9e00025b45a4c92895` |
   | Disk 2 | `5f26e0bf75807f808dade29160fb0a88ffae3546` |
   | Disk 3 | `bb573a7037052e75a23e1f08a324aef7e34bb236` |

4. Boot from disk 1 and follow the on-screen prompts to change disks.

**Always use three disks patched with the same version.** The Korean font and text data on disk 1 have to match disks 2 and 3.

Without an IPS tool, you can save this as `apply_ips.py` and use Python 3:

```python
import sys

def apply_ips(image, patch):
    assert patch[:5] == b"PATCH"
    out = bytearray(image)
    i = 5
    while patch[i:i + 3] != b"EOF":
        off = int.from_bytes(patch[i:i + 3], "big")
        size = int.from_bytes(patch[i + 3:i + 5], "big")
        i += 5
        if size:
            out[off:off + size] = patch[i:i + size]
            i += size
        else:  # RLE record
            run = int.from_bytes(patch[i:i + 2], "big")
            out[off:off + run] = bytes([patch[i + 2]]) * run
            i += 3
    return bytes(out)

original, patch, output = sys.argv[1:4]
data = apply_ips(open(original, "rb").read(), open(patch, "rb").read())
open(output, "wb").write(data)
```

Usage: `python apply_ips.py disk1.dsk DC_Connection_MSX_KR_v1.0_Disk1.ips disk1_kr.dsk`

## Requirements

- MSX2 or later with a **memory mapper of 128 KB or more**. The Korean font and text data are kept there. With less memory, the patch shows a message in English and stops.

## Playing

- **Setup screen:** hold SELECT while booting disk 1. Mouse and number of drives are set here.
- **Saving:** the game saves to disk 2 or to a separate data disk made on the setup screen. Back up your saves, and do not overwrite them when updating the patch.
- **Starting from disk 2:** the patch first asks for disk 1 to load the Korean data, then for disk 2 again.

## Compatibility & Testing

- **Tested:** openMSX, Panasonic FS-A1ST. Boot and opening, disk swaps, dialogue on disks 2 and 3, setup, starting from disk 2, and saving and loading on both disk 2 and a data disk. This was not a full playthrough.
- **Not tested:** real MSX hardware and other emulators.

## Known Limitations

- Many late-game lines have not been seen in the game itself, so awkward wording or line breaks may remain.
- Any text drawn into the ending pictures has not been checked.

## Changelog

- **v1.0** (2026-12-30): First public release.

## Credits

Patch by **ManiacMansion**.

Font: [Galmuri](https://github.com/quiple/galmuri), under the SIL Open Font License 1.1.

## Disclaimer

This is an independent, unofficial fan-made patch project.

It is not affiliated with, endorsed by, or associated with the original game's developers, publishers, or copyright holders.

*J.B. Harold 3: D.C. Connection* and all related trademarks and copyrights belong to their respective owners.

---

# 한국어

# J.B. 해롤드 3: D.C. 커넥션 (MSX2, 일본판) 한국어 패치

**비공식 한국어 번역 패치 — v1.0**

리버힐소프트가 1989년에 발매한 MSX2용 *J.B. 해롤드 3: D.C. 커넥션(J.B. Harold 3: D.C. Connection)* 일본판을 한국어로 옮긴 비공식 패치입니다.

스크린샷은 [위쪽](#screenshots)에 있습니다.

## 번역 범위

- 대사와 지문
- 메뉴, 장소 이름, 시스템 메시지
- 타이틀 화면에서 올라오는 줄거리
- 설정 화면, 디스크 교체 안내, 저장 목록

**번역하지 않은 것:** 타이틀 로고, 오프닝 그림 속 영어 문구.

## 파일

| 파일 | 설명 |
|---|---|
| `releases/DC_Connection_MSX_KR_v1.0_Disk1.ips` | 디스크 1 패치 |
| `releases/DC_Connection_MSX_KR_v1.0_Disk2.ips` | 디스크 2 패치 |
| `releases/DC_Connection_MSX_KR_v1.0_Disk3.ips` | 디스크 3 패치 |
| `releases/Galmuri_LICENSE.txt` | 패치에 쓰인 한글 글꼴의 라이선스 |

**원본 게임은 이 저장소에 포함되어 있지 않습니다.** 디스크 이미지는 직접 준비해야 합니다.

## 원본 디스크 이미지

| 이미지 | 크기(바이트) | SHA-1 |
|---|---|---|
| 디스크 1 | 737,280 | `9b2919c1c7725458305f8120975d94c2f6524d19` |
| 디스크 2 | 737,280 | `6a6e5caaf72d3f9285bf5adc11e90ab7242f22c7` |
| 디스크 3 | 737,280 | `c2bf5d6aff3b5b676fccdd010eedd67a4a2523ff` |

**한 번도 플레이하지 않은 이미지**를 쓰세요. 게임이 설정과 저장 내용을 디스크에 기록하기 때문에, 플레이한 이미지는 해시가 달라집니다.

## 적용 방법

1. 세 이미지의 SHA-1이 모두 위 표와 같은지 확인합니다. IPS 도구는 원본이 맞는지 검사하지 않습니다.
2. Floating IPS나 Lunar IPS 같은 IPS 도구로 `.ips` 파일을 각각 같은 번호의 디스크에 적용합니다. 결과는 새 파일로 저장하고 원본은 보관합니다.
3. 게임을 실행하기 전에 결과를 확인합니다.

   | 이미지 | 패치 후 SHA-1 |
   |---|---|
   | 디스크 1 | `7909c6024357460e5b7adf9e00025b45a4c92895` |
   | 디스크 2 | `5f26e0bf75807f808dade29160fb0a88ffae3546` |
   | 디스크 3 | `bb573a7037052e75a23e1f08a324aef7e34bb236` |

4. 디스크 1로 부팅하고, 화면 안내에 따라 디스크를 바꿔 넣습니다.

**세 장 모두 같은 버전으로 패치한 디스크를 쓰세요.** 디스크 1에 든 한글 글꼴과 문장 데이터가 디스크 2·3과 맞아야 합니다.

IPS 도구가 없으면 [위쪽](#installation)의 Python 3 코드를 `apply_ips.py`로 저장해 쓸 수 있습니다.

사용법: `python apply_ips.py disk1.dsk DC_Connection_MSX_KR_v1.0_Disk1.ips disk1_kr.dsk`

## 필요 사양

- **메모리 매퍼 128KB 이상**인 MSX2 이상 기종. 한글 글꼴과 문장 데이터를 여기에 올립니다. 메모리가 모자라면 영어 안내문을 띄우고 멈춥니다.

## 플레이 안내

- **설정 화면:** SELECT 키를 누른 채 디스크 1로 부팅합니다. 마우스 사용과 드라이브 수를 여기서 정합니다.
- **저장:** 디스크 2나, 설정 화면에서 만든 별도 데이터 디스크에 저장됩니다. 저장한 디스크는 따로 백업해 두고, 패치를 새 버전으로 올릴 때 덮어쓰지 마세요.
- **디스크 2로 바로 시작할 때:** 한글 데이터를 읽기 위해 먼저 디스크 1을, 이어서 다시 디스크 2를 넣으라고 안내합니다.

## 호환성 및 테스트

- **테스트함:** openMSX, Panasonic FS-A1ST. 부팅과 오프닝, 디스크 교체, 디스크 2·3의 대사, 설정, 디스크 2로 바로 시작하기, 디스크 2와 데이터 디스크의 저장·불러오기를 확인했습니다. 처음부터 끝까지 이어서 플레이한 것은 아닙니다.
- **테스트하지 않음:** 실제 MSX 본체와 다른 에뮬레이터.

## 알려진 한계

- 후반부 대사 가운데 게임 화면에서 직접 확인하지 못한 것이 많아, 어색한 표현이나 줄바꿈이 남아 있을 수 있습니다.
- 엔딩 그림 속에 글자가 있는지는 확인하지 못했습니다.

## 변경 기록

- **v1.0** (2026-12-30): 첫 공개판.

## 제작

패치 제작: **ManiacMansion**

글꼴: [갈무리](https://github.com/quiple/galmuri) (SIL Open Font License 1.1).

## 저작권 및 면책 안내

본 프로젝트는 독립적으로 제작되는 비공식 팬 패치 프로젝트입니다.

원작의 개발사, 배급사 또는 저작권자와 어떠한 제휴나 공식적인 관계도 없습니다.

*J.B. Harold 3: D.C. Connection* 및 관련 상표와 저작권은 해당 권리자에게 귀속됩니다.
