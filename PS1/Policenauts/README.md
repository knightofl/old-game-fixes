# Policenauts (PlayStation, Japan) — Korean Translation

**Unofficial Korean Translation Patch — v1.03**

An unofficial patch that translates the Japanese PlayStation version of *Policenauts* (2 discs) into Korean. Voices stay in the original Japanese.

[한국어 설명](#한국어)

## Screenshots

| | | |
|---|---|---|
| ![Title menu](./screenshots/1.png) | ![Dialogue](./screenshots/2.png) | ![Opening movie](./screenshots/3.png) |
| ![Opening subtitles](./screenshots/4.png) | ![Opening credits](./screenshots/5.png) | ![Character caption](./screenshots/6.png) |

## What's Translated

- Dialogue, choices, voice subtitles and movie subtitles
- System messages, settings, memory card screens and speaker name tags
- Text drawn into pictures and movies: opening credits, character and place captions, newspaper headlines, staff roll, disc-change screens

**Not translated:** a tiny trademark notice next to an opening logo, and unused development images.

## Files

| File | Description |
|---|---|
| `releases/Policenauts_KR_v1.03_Disc1.xdelta` | Patch for disc 1 |
| `releases/Policenauts_KR_v1.03_Disc2.xdelta` | Patch for disc 2 |
| `releases/*.cue` | CUE sheets for the patched images |

**The original game is not included in this repository.** You need your own disc images.

## Original Disc Images

Raw 2352-byte `.bin` images matching these hashes:

| Disc | Size (bytes) | SHA-1 |
|---|---|---|
| `Policenauts (Japan) (Disc 1).bin` | 747,752,544 | `46cc4a4efcebebb3bfba7ff941312665f7903b65` |
| `Policenauts (Japan) (Disc 2).bin` | 612,905,328 | `f6b37e7c1b03ee59dc07fbc80d75d6df57f7bb59` |

ISO, CHD and other formats must be converted to `.bin` first.

## Installation

1. Check that the SHA-1 of your images matches the table above.
2. Patch both discs with [xdelta3](https://github.com/jmacd/xdelta), or a graphical tool that supports xdelta patches:

   ```sh
   xdelta3 -d -s "Policenauts (Japan) (Disc 1).bin" Policenauts_KR_v1.03_Disc1.xdelta "Policenauts (Korean) (Disc 1).bin"
   xdelta3 -d -s "Policenauts (Japan) (Disc 2).bin" Policenauts_KR_v1.03_Disc2.xdelta "Policenauts (Korean) (Disc 2).bin"
   ```

3. Check the result:

   | Disc | SHA-1 after patching |
   |---|---|
   | `Policenauts (Korean) (Disc 1).bin` | `439e20ad0a5a371a2c568167cdf70c4ff622d983` |
   | `Policenauts (Korean) (Disc 2).bin` | `d08a9622854cea64d88ba2ca1db753b6d9fb9f7c` |

4. Put the `.cue` files from `releases/` next to the patched `.bin` files and open the `.cue` in your emulator.

**Updating from an older version:** apply the new patch to the original Japanese images, not to patched ones. Continue from an in-game memory card save. Emulator save states keep the old font and text in memory and may show garbled text.

## Differences from the Original

- Lines wrap at word boundaries. Furigana is not used, so the ruby setting has no effect.
- The Gothic/Mincho font setting is now Regular (default)/Bold.
- Memory card save titles use Latin letters, because the console's built-in font has no Hangul.
- Lines that sexualize Anna, a minor, were toned down or replaced.

## Compatibility & Testing

- **Tested:** PCSX-Redux, by checking selected scenes on both discs, including the opening, ending, staff roll, saving and loading, and changing discs. This was not a full playthrough.
- **Checked in the data only, not seen in game:** speaker name tags in the bomb-defusal scene, the disc-change picture shown mid-story, and the power-off notice.
- **Not tested:** real PlayStation hardware.

## Known Limitations

- Some staff names are written only in kanji, so their Korean readings may be wrong.
- The translation was made from the Japanese text with AI assistance. Reports of mistakes or untranslated text are welcome.

## Changelog

- **v1.03** (2026-12-27): Centred the "Yes" option in Yes/No boxes. Fixed wording and alignment in memory card messages.
- **v1.02** (2026-12-27): Fixed the garbled "automatic recovery" entry in the Continue list. Translated a missing memory card error message. Removed the grey shading from the font.
- **v1.01** (2026-12-27): Made the regular-weight font the default. Changed ellipses to the Korean style. Fixed garbled text when loading save states made before v1.00.
- **v1.00** (2026-12-27): First release.

## Credits

Patch by **ManiacMansion**.

Fonts: [Galmuri](https://github.com/quiple/galmuri), Nanum Gothic and Nanum Myeongjo, all under the SIL Open Font License 1.1. See [`licenses/`](./licenses/).

## Disclaimer

This is an independent, unofficial fan-made patch project.

It is not affiliated with, endorsed by, or associated with the original game's developers, publishers, or copyright holders.

*Policenauts* and all related trademarks and copyrights belong to their respective owners.

---

# 한국어

# 폴리스노츠 (PlayStation, 일본판) 한국어 패치

**비공식 한국어 번역 패치 — v1.03**

플레이스테이션용 *폴리스노츠(Policenauts)* 일본판(디스크 2장)을 한국어로 옮긴 비공식 패치입니다. 음성은 일본어 원음 그대로입니다.

스크린샷은 [위쪽](#screenshots)에 있습니다.

## 번역 범위

- 대사, 선택지, 음성 자막, 동영상 자막
- 시스템 메시지, 환경설정, 메모리 카드 화면, 화자 이름표
- 그림과 영상 속 글자: 오프닝 크레딧, 인물·장소 소개 자막, 신문 제목, 스태프롤, 디스크 교체 화면

**번역하지 않은 것:** 오프닝 로고 옆의 아주 작은 상표 표시, 게임에서 쓰이지 않는 개발용 그림.

## 파일

| 파일 | 설명 |
|---|---|
| `releases/Policenauts_KR_v1.03_Disc1.xdelta` | 디스크 1 패치 |
| `releases/Policenauts_KR_v1.03_Disc2.xdelta` | 디스크 2 패치 |
| `releases/*.cue` | 패치한 이미지용 CUE 파일 |

**원본 게임은 이 저장소에 포함되어 있지 않습니다.** 디스크 이미지는 직접 준비해야 합니다.

## 원본 디스크 이미지

아래 해시와 일치하는 2352바이트 섹터의 `.bin` 이미지가 필요합니다.

| 디스크 | 크기(바이트) | SHA-1 |
|---|---|---|
| `Policenauts (Japan) (Disc 1).bin` | 747,752,544 | `46cc4a4efcebebb3bfba7ff941312665f7903b65` |
| `Policenauts (Japan) (Disc 2).bin` | 612,905,328 | `f6b37e7c1b03ee59dc07fbc80d75d6df57f7bb59` |

ISO, CHD 등 다른 형식은 먼저 `.bin`으로 변환해야 합니다.

## 적용 방법

1. 가지고 있는 이미지의 SHA-1이 위 표와 같은지 확인합니다.
2. [xdelta3](https://github.com/jmacd/xdelta)나 xdelta 패치를 지원하는 그래픽 도구로 두 디스크를 각각 패치합니다.

   ```sh
   xdelta3 -d -s "Policenauts (Japan) (Disc 1).bin" Policenauts_KR_v1.03_Disc1.xdelta "Policenauts (Korean) (Disc 1).bin"
   xdelta3 -d -s "Policenauts (Japan) (Disc 2).bin" Policenauts_KR_v1.03_Disc2.xdelta "Policenauts (Korean) (Disc 2).bin"
   ```

3. 결과를 확인합니다.

   | 디스크 | 패치 후 SHA-1 |
   |---|---|
   | `Policenauts (Korean) (Disc 1).bin` | `439e20ad0a5a371a2c568167cdf70c4ff622d983` |
   | `Policenauts (Korean) (Disc 2).bin` | `d08a9622854cea64d88ba2ca1db753b6d9fb9f7c` |

4. `releases/`의 `.cue` 파일을 패치한 `.bin`과 같은 폴더에 두고, 에뮬레이터에서 `.cue`를 엽니다.

**이전 버전에서 올릴 때:** 새 패치는 이미 패치한 이미지가 아니라 일본판 원본에 적용합니다. 게임은 메모리 카드 저장으로 이어서 하세요. 에뮬레이터 상태 저장에는 이전 버전의 글꼴과 대사가 남아 있어 글자가 깨질 수 있습니다.

## 원작과 다른 점

- 어절 단위로 줄을 바꿉니다. 독음(루비)은 쓰지 않으므로 환경설정의 '루비'는 효과가 없습니다.
- 글꼴 선택의 고딕체/명조체는 보통체(기본)/굵은체로 바뀌었습니다.
- 메모리 카드의 저장 제목은 영문입니다. 본체 내장 글꼴에 한글이 없기 때문입니다.
- 미성년자인 애나를 성적으로 다루는 대사는 순화하거나 다른 내용으로 바꿨습니다.

## 호환성 및 테스트

- **테스트함:** PCSX-Redux에서 두 디스크의 주요 장면을 골라 확인했습니다(오프닝, 엔딩, 스태프롤, 저장과 불러오기, 디스크 교체 등). 처음부터 끝까지 이어서 플레이한 것은 아닙니다.
- **데이터로만 확인하고 게임에서는 보지 못함:** 폭탄 해체 장면의 화자 이름표, 이야기 도중에 나오는 디스크 교체 그림, 전원 종료 안내.
- **테스트하지 않음:** 실제 플레이스테이션 본체.

## 알려진 한계

- 한자로만 표기된 일부 스태프 이름은 실제 독음과 다를 수 있습니다.
- 일본어 원문에서 AI의 도움을 받아 번역했습니다. 오역이나 번역되지 않은 부분을 발견하면 제보해 주세요.

## 변경 기록

- **v1.03** (2026-12-27): 예/아니요 선택창의 '예'를 가운데로 정렬. 메모리 카드 안내문의 표현과 줄 정렬 수정.
- **v1.02** (2026-12-27): 이어하기 목록의 '자동 복귀 장치' 항목이 깨져 보이던 문제 해결. 빠져 있던 메모리 카드 이상 안내문 번역. 글꼴의 회색 음영 제거.
- **v1.01** (2026-12-27): 기본 글꼴을 보통 굵기로 변경. 말줄임표를 한국식으로 변경. v1.00 이전의 상태 저장을 불러올 때 글자가 깨지던 문제 해결.
- **v1.00** (2026-12-27): 첫 공개판.

## 제작

패치 제작: **ManiacMansion**

글꼴: [갈무리](https://github.com/quiple/galmuri), 나눔고딕, 나눔명조 (모두 SIL Open Font License 1.1). 전문은 [`licenses/`](./licenses/)에 있습니다.

## 저작권 및 면책 안내

본 프로젝트는 독립적으로 제작되는 비공식 팬 패치 프로젝트입니다.

원작의 개발사, 배급사 또는 저작권자와 어떠한 제휴나 공식적인 관계도 없습니다.

*Policenauts* 및 관련 상표와 저작권은 해당 권리자에게 귀속됩니다.
