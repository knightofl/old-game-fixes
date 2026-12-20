# Donkey Kong (Apple II)

**Unofficial Bug Fix & Improvement Patch — v1.0**

An unofficial patch project for the Apple II version of *Donkey Kong*.

The patch corrects the jump motion, wrong notes in the game music and an overly long stage-clear scene, and adds a few polish items (sound effects, title screen, in-game sprites) inspired by the Famicom/NES and arcade versions. Gameplay rules, level layouts and scoring are not changed.

## Demo Video

[![Donkey Kong (Apple II) patch demo on YouTube](https://img.youtube.com/vi/AvHdPFmZtJw/hqdefault.jpg)](https://youtu.be/AvHdPFmZtJw)

Watch on YouTube: <https://youtu.be/AvHdPFmZtJw>

## What's Changed

### Fixes

| # | Fix | Summary |
|---|---|---|
| 1 | **Jump Timing Fix** | The original jump is a constant-speed triangle (up 2 rows/frame, down 2 rows/frame) with forward motion only in the middle. The patch gives it a gravity-like arc (fast launch, 4-frame hang at the top, accelerating fall) and moves forward from the first frame. Air time (21 frames), jump height (16 rows) and forward distance are unchanged. Only two data tables are modified. See the [6502 analysis](./docs/JUMP_TIMING.md). |
| 2 | **Music Pitch Fix** | Corrects wrong notes in the *"HOW HIGH CAN YOU GET?"* jingle, the four notes heard when Kong falls, and the heart-scene music that follows. Notes and rhythm were matched against the Famicom version; the original tempo and length are kept. |
| 3 | **Stage-Clear Pacing** | After the last rivet is removed, Kong's fall took about 3.6 s. It now takes about 0.8 s, close to the Famicom version (about 49 frames). The pre-fall chest-beat sound is reduced from 16 to 12 beats (6 pairs, as on the Famicom). |

### Additions

| # | Addition | Summary |
|---|---|---|
| 4 | **Walk & jump sound effects** | Simpler, NES-inspired effects that do not drown out other sounds. They use the same time budget per frame as the original sound calls, so game speed is unchanged. |
| 5 | **In-game Mario sprites** | Standing, walking, jumping and ladder frames redrawn in the style of the Famicom version. The hammer and death frames are unchanged. |
| 6 | **Title screen** | The Mario-and-barrel picture in the lower box is redrawn in the Famicom style, with the credit line "Patched By ManiacMansion". |
| 7 | **Title music** | The arcade coin-start tune (Kong climbing the ladders) now plays on the title screen, re-created for the Apple II speaker (about 5.3 s, lowest note about 200 Hz). Press any key to skip it and start the game. |

All changes are applied by the single patch file. Details such as the original-versus-patched 6502 code for the jump are in [`docs/`](./docs/).

## Original Disk Image

This project uses the following original Apple II disk image as its patching baseline.

| Item | Details |
|---|---|
| Filename | `430b - Donkey Kong.dsk` |
| Source | [Apple II Asimov Mirror](https://mirrors.apple2.org.za/ftp.apple.asimov.net/images/misc/dk_collection/) |
| SHA-256 | `c9c6c77306288965467f2c624d24f20c46d4fab09caebff89a84620bc7350e54` |
| SHA-1 | `6c7928a9c6d64f2c659c343189664acca3be5c28` |
| Size | 143,360 bytes |

SHA-256 is used as the primary identifier for the original disk image.

**The original game disk image is not included in this repository.**

## Patch Information

| Item | Details |
|---|---|
| Game | Donkey Kong |
| Platform | Apple II |
| Patch Type | Bug fixes and improvements |
| Current Version | v1.0 |
| Patch Format | IPS (`Donkey_Kong_Apple2_v1.0.ips`, 4,621 bytes, 116 records) |
| Original Image | `430b - Donkey Kong.dsk` |
| Patched image SHA-256 | `7d12c04cbd093e7fc74fd74c8b9488857b651c30aa5532d25937dac9b3abf3df` |
| Patched image SHA-1 | `9f54d199c721d3811aab20a10b633b4675909183` |
| Patch file SHA-256 | `f4ee7160caaaa77dada9cbbea68bbcffe85e0ad025251dea410f4a3331c16622` |

The patch changes about 3,000 bytes of the 143,360-byte image. It contains only the changed bytes, not the original game.


## Installation

1. Get a copy of `430b - Donkey Kong.dsk` and check that its SHA-256 matches the value above.
2. Apply `Donkey_Kong_Apple2_v1.0.ips` with any IPS patcher (for example Floating IPS or Lunar IPS). Save the result as a new file and keep the original.
3. Check that the patched image's SHA-256 matches the value above.
4. Boot the patched `.dsk` in your emulator or on real hardware. The game starts automatically.

Without an IPS tool, you can apply the patch with Python 3:

```python
import sys

def apply_ips(rom, patch):
    assert patch[:5] == b"PATCH"
    out = bytearray(rom)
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

Usage: `python apply_ips.py "430b - Donkey Kong.dsk" Donkey_Kong_Apple2_v1.0.ips "Donkey Kong (patched).dsk"`

## Compatibility & Testing

- **Tested:** Aiie emulator (play-tested by the author: title screen, in-game play, the stage-clear scene and the music).
- **Also checked:** a 6502 simulator was used to compare original and patched behaviour frame by frame (jump arcs, stage start with random input, landing positions, sound timing).
- **Not yet tested:** real Apple II hardware and other emulators. Reports are welcome.
- The sound routines use only the standard speaker port (`$C030`). The lowest note is about 200 Hz because of the speaker routine's timing.

## Known Limitations

- The game loop is not locked to a timer, so jump and animation speed still depend on how many objects are on screen. This is original behaviour and is not changed.
- Hammer-carrying and death Mario frames keep the original artwork, so they look different from the redrawn ones.
- In the jump-landing tests, two combinations (rightward jumps after 4 and 10 walk steps) still do not match the expected landing position. They were already present in an earlier development build.
- Stage-clear music from the second stage onward is unchanged from the original. A Famicom-style version is still being investigated.

## Project Goals

- Preserve the original gameplay and presentation.
- Correct the jump timing issue.
- Correct the incorrectly pitched music notes.
- Avoid unnecessary modifications to the original game.
- Document the patching process and verification results.

## Credits

Patch by **ManiacMansion**. The Famicom (Japan) and arcade versions were used as references for timing and notes. Their data is not included.

## Disclaimer

This is an independent, unofficial fan-made patch project.

It is not affiliated with, endorsed by, or associated with the original game's developers, publishers, or copyright holders.

*Donkey Kong* and all related trademarks and copyrights belong to their respective owners.

---

# 한국어

# 동키콩 (Apple II)

**비공식 버그 수정 및 개선 패치 — v1.0**

Apple II용 고전 게임 *동키콩(Donkey Kong)*의 비공식 패치 프로젝트입니다.

점프 동작, 게임 음악의 잘못된 음, 지나치게 긴 스테이지 클리어 연출을 수정하고, 패미컴(NES)·아케이드 버전에서 영감을 받은 효과음, 타이틀 화면, 게임 내 스프라이트 개선을 더했습니다. 게임 규칙, 맵 구성, 점수 체계는 바꾸지 않았습니다.

## 데모 영상

[![동키콩(Apple II) 패치 데모 영상 (YouTube)](https://img.youtube.com/vi/AvHdPFmZtJw/hqdefault.jpg)](https://youtu.be/AvHdPFmZtJw)

YouTube에서 보기: <https://youtu.be/AvHdPFmZtJw>

## 변경 사항

### 수정

| # | 수정 | 내용 |
|---|---|---|
| 1 | **점프 타이밍 수정** | 원본 점프는 위로 프레임당 2행, 아래로 프레임당 2행인 등속 삼각형 궤적이고 앞으로는 중간에서만 이동합니다. 수정본은 중력을 받는 궤적(빠른 도약, 정점 4프레임 체공, 가속 낙하)으로 바꾸고 첫 프레임부터 앞으로 나아가게 했습니다. 체공 시간(21프레임), 점프 높이(16행), 전진 거리는 그대로이며 데이터 테이블 두 개만 수정합니다. [6502 분석 문서](./docs/JUMP_TIMING.md)를 참고하세요. |
| 2 | **음악 음정 수정** | *"HOW HIGH CAN YOU GET?"* 음악, 킹콩이 떨어질 때 나오는 네 음, 이어지는 하트 장면 음악의 틀린 음을 바로잡았습니다. 음과 박자는 패미컴 버전에 맞췄고 원본의 템포와 길이는 유지했습니다. |
| 3 | **스테이지 클리어 연출 속도** | 마지막 리벳을 제거한 뒤 킹콩이 떨어지기까지 약 3.6초 걸리던 것을 약 0.8초로 줄여 패미컴 버전(약 49프레임)에 가깝게 맞췄습니다. 떨어지기 전 가슴을 치는 소리는 16번에서 12번(패미컴과 같은 6쌍)으로 줄였습니다. |

### 추가

| # | 추가 | 내용 |
|---|---|---|
| 4 | **걷기·점프 효과음** | 다른 소리를 덮지 않는 단순한 NES풍 효과음입니다. 프레임당 시간 사용량이 원본 효과음 호출과 같아서 게임 속도는 달라지지 않습니다. |
| 5 | **게임 내 마리오 스프라이트** | 서기, 걷기, 점프, 사다리 프레임을 패미컴 버전 스타일로 다시 그렸습니다. 망치를 든 모습과 죽는 모습은 원본 그대로입니다. |
| 6 | **타이틀 화면** | 아래 박스의 마리오와 통 그림을 패미컴 스타일로 다시 그리고 "Patched By ManiacMansion" 문구를 넣었습니다. |
| 7 | **타이틀 음악** | 아케이드의 동전 투입 후 시작 음악(콩이 사다리를 오르는 곡)을 Apple II 스피커에 맞게 다시 만들어 타이틀 화면에서 연주합니다(약 5.3초, 최저음 약 200Hz). 아무 키나 누르면 음악을 건너뛰고 게임이 시작됩니다. |

모든 변경은 하나의 패치 파일로 적용됩니다. 점프 부분의 원본·수정본 6502 코드 비교 등 자세한 내용은 [`docs/`](./docs/)에 있습니다.

## 원본 디스크 이미지

본 프로젝트는 다음 Apple II 원본 디스크 이미지를 패치 작업의 기준으로 사용합니다.

| 항목 | 내용 |
|---|---|
| 파일명 | `430b - Donkey Kong.dsk` |
| 출처 | [Apple II Asimov Mirror](https://mirrors.apple2.org.za/ftp.apple.asimov.net/images/misc/dk_collection/) |
| SHA-256 | `c9c6c77306288965467f2c624d24f20c46d4fab09caebff89a84620bc7350e54` |
| SHA-1 | `6c7928a9c6d64f2c659c343189664acca3be5c28` |
| 크기 | 143,360바이트 |

SHA-256을 원본 디스크 이미지의 주요 식별값으로 사용합니다.

**원본 게임 디스크 이미지는 본 저장소에 포함하지 않습니다.**

## 패치 정보

| 항목 | 내용 |
|---|---|
| 게임 | 동키콩 (Donkey Kong) |
| 플랫폼 | Apple II |
| 패치 유형 | 버그 수정 및 개선 |
| 현재 버전 | v1.0 |
| 패치 형식 | IPS (`Donkey_Kong_Apple2_v1.0.ips`, 4,621바이트, 116개 레코드) |
| 기준 원본 이미지 | `430b - Donkey Kong.dsk` |
| 패치 적용 후 SHA-256 | `7d12c04cbd093e7fc74fd74c8b9488857b651c30aa5532d25937dac9b3abf3df` |
| 패치 적용 후 SHA-1 | `9f54d199c721d3811aab20a10b633b4675909183` |
| 패치 파일 SHA-256 | `f4ee7160caaaa77dada9cbbea68bbcffe85e0ad025251dea410f4a3331c16622` |

143,360바이트 이미지 중 약 3,000바이트가 바뀝니다. 패치 파일에는 바뀐 바이트만 들어 있으며 원본 게임은 포함되지 않습니다.


## 설치 방법

1. `430b - Donkey Kong.dsk`를 준비하고 SHA-256이 위 값과 일치하는지 확인합니다.
2. IPS 패처(예: Floating IPS, Lunar IPS)로 `Donkey_Kong_Apple2_v1.0.ips`를 적용합니다. 결과는 새 파일로 저장하고 원본은 보관하세요.
3. 패치 적용 후 이미지의 SHA-256이 위 값과 일치하는지 확인합니다.
4. 패치된 `.dsk`를 에뮬레이터나 실제 하드웨어에서 부팅합니다. 게임이 자동으로 시작됩니다.

IPS 도구가 없으면 위 영어 섹션의 Python 3 스크립트로 적용할 수 있습니다.

## 호환성 및 테스트

- **테스트함:** Aiie 에뮬레이터(제작자가 타이틀 화면, 게임 플레이, 스테이지 클리어 연출, 음악을 직접 플레이하며 확인).
- **추가 확인:** 6502 시뮬레이터로 원본과 수정본의 동작을 프레임 단위로 비교했습니다(점프 궤적, 무작위 입력 스테이지 시작, 착지 위치, 소리 길이).
- **아직 테스트하지 않음:** 실제 Apple II 하드웨어와 다른 에뮬레이터입니다. 제보를 환영합니다.
- 소리는 표준 스피커 포트(`$C030`)만 사용합니다. 스피커 루틴의 타이밍 때문에 최저음은 약 200Hz입니다.

## 알려진 한계

- 게임 루프가 타이머에 고정되어 있지 않아서 점프와 애니메이션 속도는 화면의 오브젝트 수에 따라 달라집니다. 원본의 동작이며 수정하지 않았습니다.
- 망치를 든 마리오와 죽는 마리오 프레임은 원본 그림 그대로라서 다시 그린 프레임과 느낌이 다릅니다.
- 점프 착지 테스트에서 두 가지 조합(오른쪽으로 4걸음, 10걸음 걷고 점프)은 여전히 기대한 착지 위치와 맞지 않습니다. 이전 개발 빌드에도 있던 현상입니다.
- 두 번째 스테이지 이후의 클리어 음악은 원본 그대로이며, 패미컴 스타일로 바꾸는 방법은 아직 조사 중입니다.

## 프로젝트 목표

- 원작의 게임플레이와 화면 구성을 보존합니다.
- 점프 타이밍 문제를 수정합니다.
- 잘못된 음악 음정을 수정합니다.
- 원본 게임에 불필요한 변경을 가하지 않습니다.
- 패치 작업 과정과 검증 결과를 기록합니다.

## 제작

패치 제작: **ManiacMansion**. 타이밍과 음을 맞출 때 패미컴(일본판)과 아케이드 버전을 참고했으며, 그 데이터는 포함하지 않습니다.

## 저작권 및 면책 안내

본 프로젝트는 독립적으로 제작되는 비공식 팬 패치 프로젝트입니다.

원작의 개발사, 배급사 또는 저작권자와 어떠한 제휴나 공식적인 관계도 없습니다.

*Donkey Kong* 및 관련 상표와 저작권은 해당 권리자에게 귀속됩니다.
