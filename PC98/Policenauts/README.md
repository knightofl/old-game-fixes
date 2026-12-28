# Policenauts (PC-98, Japan) — Korean Translation

**Unofficial Korean Translation Patch — v1.02**

An unofficial patch that translates the Japanese PC-9821 version of *Policenauts* into Korean and adds Korean subtitles to the voices. Voices stay in the original Japanese.

[한국어 설명](#한국어)

## Screenshots

| | | |
|---|---|---|
| ![Title menu](./screenshots/1.png) | ![Opening caption](./screenshots/2.png) | ![Opening credits and newspaper](./screenshots/3.png) |
| ![Voice subtitles](./screenshots/4.png) | ![Dialogue](./screenshots/5.png) | ![Character caption](./screenshots/6.png) |

## What's Translated

- Dialogue, choices, menus, system messages and speaker names
- **Voice subtitles:** in voice mode, the original shows no text while voiced lines play. The patch adds timed Korean subtitles to them.
- Text drawn into pictures: opening credits and newspaper headlines
- Ending staff roll

**Not translated:** English signs and place names, illegible newspaper mastheads, a hanging scroll, and unused developer menus.

## Fixes

- **Voice stopping at low CPU speed:** in the original, if the sound driver misses an interrupt, the voice stops and does not come back. It happened in 2 of 9 test runs at CPU multiplier 4. The patch detects this and restarts playback.

## Files

| File | Description |
|---|---|
| `releases/Policenauts_PC98_KR_v1.02_HDI.xdelta` | Patch for the hard disk image |
| `releases/Policenauts_PC98_KR_v1.02_HDM.xdelta` | Patch for the boot floppy image |
| `releases/policenauts.cmd` | Launch file for the RetroArch NP2kai core |

**The original game is not included in this repository.** You need your own disk and CD images.

## Original Images

| Image | Size (bytes) | SHA-1 |
|---|---|---|
| `Policenauts [for Neko Project II].hdi` | 20,955,136 | `d061ceec64e4d4b55cd89d16086aea8376dc7e52` |
| `Policenauts (User boot disk) [for Neko Project II].hdm` | 1,261,568 | `ef1691ad47d89da97ae74154c55644fdf3554c68` |
| `Policenauts.img` | 629,421,072 | `56c1c2f5d4fdbcb7e282da37842bb854e7d53a38` |

The CD image (`.ccd`, `.img`, `.sub`) is used as is and is not patched.

Use hard disk and floppy images that have **never been run**. Running the game writes to them, so their hashes no longer match and the patch will fail.

## Installation

1. Check that the SHA-1 of your images matches the table above.
2. Put the `.xdelta` files next to the original images and patch both with [xdelta3](https://github.com/jmacd/xdelta), or a graphical tool that supports xdelta patches:

   ```sh
   mkdir korean
   xdelta3 -d -s "Policenauts [for Neko Project II].hdi" Policenauts_PC98_KR_v1.02_HDI.xdelta "korean/Policenauts [for Neko Project II].hdi"
   xdelta3 -d -s "Policenauts (User boot disk) [for Neko Project II].hdm" Policenauts_PC98_KR_v1.02_HDM.xdelta "korean/Policenauts (User boot disk) [for Neko Project II].hdm"
   ```

3. Check the result before running the game:

   | Image | SHA-1 after patching |
   |---|---|
   | `Policenauts [for Neko Project II].hdi` | `87609fdd269ae664dfbcb99f608883fa9f34586b` |
   | `Policenauts (User boot disk) [for Neko Project II].hdm` | `482997e74b3da1c31d00cb552d7560d8aa9e6fe4` |

4. Copy `Policenauts.ccd`, `Policenauts.img`, `Policenauts.sub` and `releases/policenauts.cmd` into the `korean` folder.
5. Open `policenauts.cmd` with the NP2kai core in RetroArch.

### Emulator Settings (NP2kai)

- Memory: 7 MB or more
- CPU multiplier: 8 or higher is recommended. 4 also works.
- The core needs its usual PC-98 BIOS and font files, which are not provided here.

**Saves:** the game saves to the boot floppy image (`.hdm`). Back it up, and do not overwrite it when updating. Do not load emulator save states made with the original game or another version of the patch.

## Differences from the Original

- Furigana is not used.
- Lines that sexualize Anna, a minor, were toned down or replaced.

## Compatibility & Testing

- **Tested:** the NP2kai core, by checking selected scenes, including the opening, the ending staff roll, and voice playback in the early part of the game at CPU multipliers 4 and 8. This was not a full playthrough.
- **Not tested:** real PC-98 hardware and other emulators.

## Known Limitations

- Voice subtitles were timed with the help of speech recognition, so some may appear slightly early or late.
- A few non-verbal sounds, such as screams and laughter, have no subtitles.
- Some staff names are written only in kanji, so their Korean readings may be wrong.
- The translation was made from the Japanese text with AI assistance. Reports of mistakes or untranslated text are welcome.

## Changelog

- **v1.02** (2026-12-27): First public release.

## Credits

Patch by **ManiacMansion**.

Font: [Galmuri](https://github.com/quiple/galmuri), under the SIL Open Font License 1.1. See [`licenses/`](./licenses/).

See also: [Korean patch for the PlayStation version](../../PS1/Policenauts/).

## Disclaimer

This is an independent, unofficial fan-made patch project.

It is not affiliated with, endorsed by, or associated with the original game's developers, publishers, or copyright holders.

*Policenauts* and all related trademarks and copyrights belong to their respective owners.

---

# 한국어

# 폴리스노츠 (PC-98, 일본판) 한국어 패치

**비공식 한국어 번역 패치 — v1.02**

PC-9821용 *폴리스노츠(Policenauts)* 일본판을 한국어로 옮기고, 음성에 한글 자막을 붙인 비공식 패치입니다. 음성은 일본어 원음 그대로입니다.

스크린샷은 [위쪽](#screenshots)에 있습니다.

## 번역 범위

- 대사, 선택지, 메뉴, 시스템 메시지, 화자 이름
- **음성 자막:** 원작은 음성 모드에서 음성이 나오는 동안 글자를 보여 주지 않습니다. 이 패치는 음성에 맞춰 한글 자막을 띄웁니다.
- 그림 속 글자: 오프닝 제작진 이름, 신문 제목
- 엔딩 스태프롤

**번역하지 않은 것:** 영문 간판과 장소명, 알아볼 수 없는 신문 제호, 족자, 게임에서 쓰이지 않는 개발용 메뉴.

## 고친 점

- **낮은 CPU 속도에서 음성이 끊기는 문제:** 원작은 사운드 드라이버가 인터럽트를 한 번 놓치면 음성이 멈춘 뒤 돌아오지 않습니다. CPU 배수 4로 시험했을 때 9번 중 2번 발생했습니다. 패치가 이를 감지해 재생을 다시 이어 줍니다.

## 파일

| 파일 | 설명 |
|---|---|
| `releases/Policenauts_PC98_KR_v1.02_HDI.xdelta` | 하드디스크 이미지 패치 |
| `releases/Policenauts_PC98_KR_v1.02_HDM.xdelta` | 부팅 플로피 이미지 패치 |
| `releases/policenauts.cmd` | RetroArch NP2kai 코어용 실행 파일 |

**원본 게임은 이 저장소에 포함되어 있지 않습니다.** 디스크와 CD 이미지는 직접 준비해야 합니다.

## 원본 이미지

| 이미지 | 크기(바이트) | SHA-1 |
|---|---|---|
| `Policenauts [for Neko Project II].hdi` | 20,955,136 | `d061ceec64e4d4b55cd89d16086aea8376dc7e52` |
| `Policenauts (User boot disk) [for Neko Project II].hdm` | 1,261,568 | `ef1691ad47d89da97ae74154c55644fdf3554c68` |
| `Policenauts.img` | 629,421,072 | `56c1c2f5d4fdbcb7e282da37842bb854e7d53a38` |

CD 이미지(`.ccd`, `.img`, `.sub`)는 패치하지 않고 그대로 씁니다.

하드디스크와 플로피 이미지는 **한 번도 실행하지 않은 것**이어야 합니다. 게임을 실행하면 이미지에 기록이 남아 해시가 달라지고 패치가 적용되지 않습니다.

## 적용 방법

1. 가지고 있는 이미지의 SHA-1이 위 표와 같은지 확인합니다.
2. `.xdelta` 파일을 원본 이미지와 같은 폴더에 두고, [xdelta3](https://github.com/jmacd/xdelta)나 xdelta 패치를 지원하는 그래픽 도구로 두 이미지를 각각 패치합니다.

   ```sh
   mkdir korean
   xdelta3 -d -s "Policenauts [for Neko Project II].hdi" Policenauts_PC98_KR_v1.02_HDI.xdelta "korean/Policenauts [for Neko Project II].hdi"
   xdelta3 -d -s "Policenauts (User boot disk) [for Neko Project II].hdm" Policenauts_PC98_KR_v1.02_HDM.xdelta "korean/Policenauts (User boot disk) [for Neko Project II].hdm"
   ```

3. 게임을 실행하기 전에 결과를 확인합니다.

   | 이미지 | 패치 후 SHA-1 |
   |---|---|
   | `Policenauts [for Neko Project II].hdi` | `87609fdd269ae664dfbcb99f608883fa9f34586b` |
   | `Policenauts (User boot disk) [for Neko Project II].hdm` | `482997e74b3da1c31d00cb552d7560d8aa9e6fe4` |

4. `Policenauts.ccd`, `Policenauts.img`, `Policenauts.sub`와 `releases/policenauts.cmd`를 `korean` 폴더에 복사합니다.
5. RetroArch의 NP2kai 코어로 `policenauts.cmd`를 엽니다.

### 에뮬레이터 설정 (NP2kai)

- 메모리: 7MB 이상
- CPU 배수: 8 이상을 권장합니다. 4에서도 동작합니다.
- 코어에 필요한 PC-98 BIOS와 글꼴 파일은 제공하지 않습니다.

**저장:** 게임은 부팅 플로피 이미지(`.hdm`)에 저장됩니다. 따로 백업해 두고, 새 버전으로 올릴 때 덮어쓰지 마세요. 원본이나 다른 버전의 패치에서 만든 에뮬레이터 상태 저장은 불러오지 마세요.

## 원작과 다른 점

- 독음(루비)은 쓰지 않습니다.
- 미성년자인 애나를 성적으로 다루는 대사는 순화하거나 다른 내용으로 바꿨습니다.

## 호환성 및 테스트

- **테스트함:** NP2kai 코어에서 주요 장면을 골라 확인했습니다(오프닝, 엔딩 스태프롤, CPU 배수 4와 8에서 게임 초반의 음성 재생 등). 처음부터 끝까지 이어서 플레이한 것은 아닙니다.
- **테스트하지 않음:** 실제 PC-98 본체와 다른 에뮬레이터.

## 알려진 한계

- 음성 자막의 시각은 음성 인식의 도움을 받아 맞췄기 때문에 조금 이르거나 늦은 곳이 있을 수 있습니다.
- 비명이나 웃음처럼 말이 아닌 소리 일부에는 자막이 없습니다.
- 한자로만 표기된 일부 스태프 이름은 실제 독음과 다를 수 있습니다.
- 일본어 원문에서 AI의 도움을 받아 번역했습니다. 오역이나 번역되지 않은 부분을 발견하면 제보해 주세요.

## 변경 기록

- **v1.02** (2026-12-27): 첫 공개판.

## 제작

패치 제작: **ManiacMansion**

글꼴: [갈무리](https://github.com/quiple/galmuri) (SIL Open Font License 1.1). 전문은 [`licenses/`](./licenses/)에 있습니다.

함께 보기: [플레이스테이션판 한국어 패치](../../PS1/Policenauts/)

## 저작권 및 면책 안내

본 프로젝트는 독립적으로 제작되는 비공식 팬 패치 프로젝트입니다.

원작의 개발사, 배급사 또는 저작권자와 어떠한 제휴나 공식적인 관계도 없습니다.

*Policenauts* 및 관련 상표와 저작권은 해당 권리자에게 귀속됩니다.
