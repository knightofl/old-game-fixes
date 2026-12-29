# Hangul Input Method for the Apple //e

**MR-128 Hangul V1.10 — Dubeolsik and Sebeolsik 390 in one program**

Type, print and program in Korean from Applesoft BASIC on a 128K Apple //e.

This is an updated version of *HANGUL //e*, written by Park.hy in 1988. Until now each keyboard layout needed its own build. V1.10 supports both **Dubeolsik** (두벌식) and **Sebeolsik 390** (세벌식 390), fixes 12 bugs and adds a new gothic font based on Galmuri. The program is 3,135 bytes long, 628 bytes more than V1.7.

| Start screen | Hangul in BASIC |
|---|---|
| ![Start screen with the key list](./images/manual.png) | ![A BASIC program with Korean input and output](./images/basic.png) |

## Download

[`releases/MR128_HANGUL_V1.10.dsk`](./releases/MR128_HANGUL_V1.10.dsk)

| Item | Details |
|---|---|
| Format | DOS 3.3 disk image (`.dsk`), 143,360 bytes |
| SHA-256 | `8a91139642965817fb99771001c5507e4b3e08fd143aa71382587de51ce890e7` |

**Requirements:** a 128K Apple //e (original or Enhanced) with double hi-res graphics, or an emulator.

## Quick Start

1. Boot the disk from slot 6, drive 1. The key list appears when Hangul is ready.
2. **Turn Caps Lock off.** Aiie and AppleWin both start with it *on*. To check, press the `A` key without Shift in English mode: you should see a small `a`.
3. Press **Ctrl-W** for Dubeolsik or **Ctrl-K** for Sebeolsik 390, and type. Press **Ctrl-A** to return to English.

With Caps Lock on, every letter counts as a shifted key: Dubeolsik gives doubled consonants, and Sebeolsik 390 gives digits and symbols. Aiie's Caps Lock can be the opposite of the light on your PC keyboard, so trust the letter on the screen.

On an original //e, BASIC commands must be in capitals: hold Shift while typing them. The Enhanced //e accepts small letters too.

## Keys

| Key | Action |
|---|---|
| Ctrl-K | Hangul, Sebeolsik 390 |
| Ctrl-W | Hangul, Dubeolsik |
| Ctrl-A | English |
| Ctrl-B / Ctrl-I | Gothic font (Galmuri) / Myeongjo font (default) |
| ← or DELETE | Delete one jamo or character at a time |
| → | Bring back what was just deleted |
| Ctrl-L | Clear the screen |
| Ctrl-O / Ctrl-N | Inverse / normal |
| Ctrl-V | Underline on/off |
| Ctrl-T | Line-drawing characters on/off |
| Ctrl-G / Ctrl-J | Bell / line feed |
| Ctrl-X / Ctrl-C | Cancel the line / break |

## Using Hangul in BASIC

```basic
10 INPUT "이름이 무엇입니까? ";N$
20 PRINT N$;"님, 반갑습니다."
```

Put Hangul inside quotes or after `REM`, and press Ctrl-A before the closing quote.

- Text is stored as the **keys you typed**, not as character codes. The Ctrl-K or Ctrl-W is stored with it, so a program can mix both layouts and still display correctly.
- `LEN`, `LEFT$` and `MID$` therefore count keys, not syllables. The same word typed in different layouts is not equal.
- Hangul programs made with Sebeolsik 390 V1.7 work unchanged.
- `HOME` does not clear the Hangul screen. Use `PRINT CHR$(12)`.
- `HTAB` moves the cursor only to the right.
- `GET` returns single keys, not composed syllables. Use `INPUT` for Korean input.

### Making Ctrl-K Dubeolsik

Change line 35 of `HELLO` to `POKE 16393,128`. Ctrl-K then selects Dubeolsik and Ctrl-W selects 390. Do this for programs written for the 1988 Dubeolsik version. Programs made with the 390 version will not display correctly in this mode.

## What's Changed since V1.7

### Additions

- Dubeolsik and Sebeolsik 390 in one program.
- Deleting one jamo at a time, and → to undo the deletion.
- A gothic font rebuilt from Galmuri11, the same size as the old one (5,152 bytes).

![Font comparison](./images/fonts.png)

*Top to bottom: Myeongjo (default), the old gothic font, the new gothic font.*

### Fixes

| # | Problem in V1.7 |
|---|---|
| 1 | The last syllable vanished from the screen when RETURN was pressed while composing it |
| 2 | Keys were lost during fast typing |
| 3 | After deleting Hangul, the screen no longer matched the actual input |
| 4 | Deleting at the start of a screen line sent the cursor to the wrong place |
| 5 | → inserted blanks into the input |
| 6 | Double finals such as ㅄ or ㄻ typed on their own in 390 were not shown |
| 7 | After RETURN at a `GET`, the next character was drawn several lines below |
| 8 | A syllable being composed joined with the next jamo after a `VTAB` |
| 9 | Depending on memory contents at power-on, the start screen filled with hatching |
| 10 | `RUN HELLO` failed while Hangul was active |
| 11 | Text-window and memory-bank settings were left changed |
| 12 | The last column was skipped when Hangul ended just before it |

Causes and solutions are described in [`docs/CHANGES.ko.md`](./docs/CHANGES.ko.md) (Korean).

## Compatibility & Testing

- **Tested:** Aiie emulator (booting and typing).
- **Also checked:** a purpose-built //e emulator running the original and Enhanced //e ROMs. About 50,000 syllables composed with both layouts matched the font, and 1,500 random typing runs with deletions left the same screen as typing the text correctly.
- **Not yet tested:** real hardware. Reports are welcome.

The Apple ROMs are not included in this repository.

## Files

| File on disk | Contents |
|---|---|
| `HELLO` | Startup program |
| `HANGUL` | The input method |
| `HAN.FONT2` | Myeongjo font |
| `GALMURI.FONT` | Gothic font (`GALMURI.OFL` is its license) |
| `ENG.FONT.SMALL` | English font |
| `MANUAL` | Key list shown at startup |
| `HANGUL4.S` | Source of V1.10 |

The remaining files are earlier sources (`HANGUL.S` and `HANGUL1.S`: Dubeolsik V1.0, `HANGUL3.S`: Sebeolsik 390 V1.7), unused fonts and sample programs. They are not needed to run the input method.

| Folder | Contents |
|---|---|
| [`releases/`](./releases/) | Disk image |
| [`source/`](./source/) | Assembly source, listing, program and font |
| [`source/tools/`](./source/tools/) | Assembler, font and disk builders, and tests |
| [`docs/`](./docs/) | Detailed change notes (Korean) |

### Memory

The input method runs in auxiliary memory, so BASIC keeps the same free memory as with V1.7.

| Auxiliary memory | Use |
|---|---|
| `$2000`–`$3FFF` (also in main memory) | Double hi-res screen |
| `$4000`–`$4C3E` | Program |
| `$5000`–`$5FFF` | Record of typed keys, for deleting |
| `$6000` / `$7800` / `$8000` | Gothic / English / Myeongjo font |

## Building from Source

The source uses Merlin syntax. The released program was built with the included Python assembler, which also reproduces the V1.7 program byte for byte. Assembling V1.10 with Merlin on an Apple II has not been tested.

```sh
cd source
pip install py65
python3 tools/masm.py HANGUL4.S HANGUL.bin HANGUL.lst
python3 tools/mkdisk.py ../releases/MR128_HANGUL_V1.10.dsk new.dsk
```

`mkfont.py` rebuilds the gothic font from `Galmuri11.bdf`. `test.py` runs the automatic tests and needs your own copies of the ROMs. Each script explains its use at the top.

## Credits

- Original *HANGUL //e* (1988): **Park.hy**
- Sebeolsik 390 version (V1.7) and V1.10: **ManiacMansion**
- Gothic font: based on [Galmuri](https://github.com/quiple/galmuri) by Lee Minseo, under the [SIL Open Font License 1.1](./source/Galmuri_LICENSE.txt)

See also the [Hangul Input Method for the Commodore 64](../../C64/Hangul%20Input%20Method/).

## Disclaimer

This is an independent, unofficial hobby project. It is not affiliated with or endorsed by Apple or the authors of the software named above. All trademarks belong to their respective owners.

---

# 한국어

# 애플 //e 한글 입력기

**MR-128 한글 V1.10 — 두벌식과 세벌식 390을 한 프로그램으로**

128K 애플 //e의 애플소프트 BASIC에서 한글을 입력하고, 출력하고, 프로그램에 쓸 수 있게 해 줍니다.

1988년에 Park.hy가 만든 *HANGUL //e*를 개선한 것입니다. 지금까지는 자판마다 프로그램이 따로 있었습니다. V1.10은 **두벌식**과 **세벌식 390**을 모두 지원하고, 버그 12건을 고쳤으며, 갈무리로 만든 새 고딕체를 넣었습니다. 프로그램 크기는 3,135바이트로, V1.7보다 628바이트 늘었습니다.

## 내려받기

[`releases/MR128_HANGUL_V1.10.dsk`](./releases/MR128_HANGUL_V1.10.dsk)

| 항목 | 내용 |
|---|---|
| 형식 | DOS 3.3 디스크 이미지 (`.dsk`), 143,360바이트 |
| SHA-256 | `8a91139642965817fb99771001c5507e4b3e08fd143aa71382587de51ce890e7` |

**필요한 기기:** 더블 하이레스를 지원하는 128K 애플 //e(일반 또는 Enhanced)나 에뮬레이터

## 시작하기

1. 슬롯 6, 드라이브 1에 디스크를 넣고 부팅합니다. 글쇠 안내가 나오면 준비된 것입니다.
2. **Caps Lock을 끕니다.** Aiie와 AppleWin은 *켜진* 상태로 시작합니다. 영문 상태에서 Shift 없이 `A` 키를 눌러 소문자 `a`가 나오면 꺼진 것입니다.
3. **Ctrl-W**(두벌식)나 **Ctrl-K**(세벌식 390)를 누르고 한글을 칩니다. **Ctrl-A**를 누르면 영문으로 돌아갑니다.

Caps Lock이 켜져 있으면 모든 글쇠가 Shift를 누른 것으로 처리됩니다. 두벌식은 된소리가 나오고, 세벌식 390은 숫자와 기호가 나옵니다. Aiie의 Caps Lock은 PC 키보드 불빛과 반대일 수 있으니 화면에 나오는 글자로 확인하세요.

일반 //e에서는 BASIC 명령을 대문자로 쳐야 하므로 Shift를 누르고 칩니다. Enhanced //e는 소문자도 됩니다.

## 글쇠

| 글쇠 | 기능 |
|---|---|
| Ctrl-K | 세벌식 390 한글 |
| Ctrl-W | 두벌식 한글 |
| Ctrl-A | 영문 |
| Ctrl-B / Ctrl-I | 고딕체(갈무리) / 명조체(기본) |
| ← 또는 DELETE | 낱자나 글자를 하나씩 지우기 |
| → | 방금 지운 것 되살리기 |
| Ctrl-L | 화면 지우기 |
| Ctrl-O / Ctrl-N | 반전 / 보통 |
| Ctrl-V | 밑줄 켜기/끄기 |
| Ctrl-T | 그래픽 문자 켜기/끄기 |
| Ctrl-G / Ctrl-J | 소리 / 줄 바꿈 |
| Ctrl-X / Ctrl-C | 입력 취소 / 멈춤 |

## BASIC에서 한글 쓰기

```basic
10 INPUT "이름이 무엇입니까? ";N$
20 PRINT N$;"님, 반갑습니다."
```

한글은 따옴표 안이나 `REM` 뒤에 씁니다. 닫는 따옴표를 치기 전에 Ctrl-A로 영문으로 돌아옵니다.

- 한글은 문자 코드가 아니라 **친 글쇠 그대로** 저장됩니다. Ctrl-K나 Ctrl-W도 함께 저장되어, 한 프로그램에서 두 자판을 섞어 써도 바르게 나옵니다.
- 그래서 `LEN`, `LEFT$`, `MID$`는 글자 수가 아니라 글쇠 수로 셉니다. 같은 낱말도 다른 자판으로 치면 서로 다른 문자열입니다.
- 세벌식 390 V1.7에서 만든 한글 프로그램은 고치지 않고 쓸 수 있습니다.
- `HOME`으로는 한글 화면이 지워지지 않습니다. `PRINT CHR$(12)`를 씁니다.
- `HTAB`은 커서를 오른쪽으로만 옮깁니다.
- `GET`은 조합된 한글이 아니라 글쇠 하나를 돌려줍니다. 한글 입력에는 `INPUT`을 씁니다.

### Ctrl-K를 두벌식으로 쓰기

`HELLO` 35행을 `POKE 16393,128`로 바꾸면 Ctrl-K가 두벌식, Ctrl-W가 390이 됩니다. 1988년 두벌식판용 프로그램을 쓸 때 필요합니다. 이 상태에서는 390판으로 만든 프로그램의 한글이 바르게 나오지 않습니다.

## V1.7에서 달라진 점

### 추가한 기능

- 두벌식과 세벌식 390을 한 프로그램에서 전환
- 낱자 하나씩 지우기, →로 되살리기
- 갈무리11로 다시 만든 고딕체(크기는 기존과 같은 5,152바이트)

![글꼴 비교](./images/fonts.png)

*위에서부터 명조체(기본), 기존 고딕체, 새 고딕체*

### 고친 버그

| 번호 | V1.7의 문제 |
|---|---|
| 1 | 조합 중에 RETURN을 누르면 마지막 글자가 화면에서 사라짐 |
| 2 | 빨리 치면 글자가 빠짐 |
| 3 | 한글을 지우면 화면과 실제 입력이 어긋남 |
| 4 | 줄 첫 칸에서 지우면 커서가 엉뚱한 곳으로 감 |
| 5 | →를 누르면 입력에 빈칸이 들어감 |
| 6 | 390에서 ㅄ, ㄻ 같은 겹받침만 치면 보이지 않음 |
| 7 | `GET`에서 RETURN을 누르면 다음 글자가 몇 줄 아래에 찍힘 |
| 8 | 조합 중에 `VTAB`을 쓰면 다음 낱자와 합쳐짐 |
| 9 | 켤 때의 메모리 값에 따라 시작 화면이 빗금으로 채워짐 |
| 10 | 한글이 켜진 상태에서 `RUN HELLO`가 실패함 |
| 11 | 텍스트 창과 메모리 뱅크 설정이 바뀐 채 남음 |
| 12 | 한글이 줄의 마지막 칸 바로 앞에서 끝나면 그 칸을 건너뜀 |

원인과 해결 방법은 [`docs/CHANGES.ko.md`](./docs/CHANGES.ko.md)에 있습니다.

## 호환성과 시험

- **시험함:** Aiie 에뮬레이터(부팅과 입력)
- **추가 확인:** 일반 //e와 Enhanced //e의 ROM으로 도는 시험용 에뮬레이터를 만들어 확인했습니다. 두 자판으로 조합한 약 5만 글자가 글꼴과 일치했습니다. 지우기를 섞은 무작위 입력 1,500회의 화면도 처음부터 바르게 친 화면과 같았습니다.
- **시험하지 않음:** 실제 기기. 결과를 알려 주시면 반영하겠습니다.

애플 ROM은 이 저장소에 들어 있지 않습니다.

## 파일

| 디스크 안 파일 | 내용 |
|---|---|
| `HELLO` | 시작 프로그램 |
| `HANGUL` | 입력기 |
| `HAN.FONT2` | 명조체 |
| `GALMURI.FONT` | 고딕체(`GALMURI.OFL`은 라이선스) |
| `ENG.FONT.SMALL` | 영문 글꼴 |
| `MANUAL` | 시작할 때 나오는 글쇠 안내 |
| `HANGUL4.S` | V1.10 소스 |

나머지는 이전 소스(`HANGUL.S`, `HANGUL1.S`는 두벌식 V1.0, `HANGUL3.S`는 세벌식 390 V1.7)와 쓰지 않는 글꼴, 예제입니다. 입력기를 쓰는 데는 없어도 됩니다.

| 폴더 | 내용 |
|---|---|
| [`releases/`](./releases/) | 디스크 이미지 |
| [`source/`](./source/) | 어셈블리 소스, 리스팅, 프로그램, 글꼴 |
| [`source/tools/`](./source/tools/) | 어셈블러, 글꼴·디스크 제작 도구, 시험 도구 |
| [`docs/`](./docs/) | 자세한 수정 내역 |

### 메모리

입력기는 보조 메모리에서 돌아가므로 BASIC에서 쓸 수 있는 메모리는 V1.7과 같습니다.

| 보조 메모리 | 용도 |
|---|---|
| `$2000`~`$3FFF`(주 메모리도 함께) | 더블 하이레스 화면 |
| `$4000`~`$4C3E` | 프로그램 |
| `$5000`~`$5FFF` | 지우기에 쓰는 글쇠 기록 |
| `$6000` / `$7800` / `$8000` | 고딕체 / 영문 / 명조체 |

## 소스 빌드

소스는 Merlin 문법으로 썼습니다. 배포한 프로그램은 함께 넣은 파이썬 어셈블러로 만들었으며, 이 어셈블러로 V1.7을 만들면 원래 프로그램과 한 바이트도 다르지 않습니다. 애플투의 Merlin에서 V1.10을 어셈블해 보지는 않았습니다.

```sh
cd source
pip install py65
python3 tools/masm.py HANGUL4.S HANGUL.bin HANGUL.lst
python3 tools/mkdisk.py ../releases/MR128_HANGUL_V1.10.dsk new.dsk
```

`mkfont.py`는 `Galmuri11.bdf`로 고딕체를 다시 만들고, `test.py`는 자동 시험을 돌립니다. 시험에는 ROM 파일을 따로 준비해야 합니다. 사용법은 각 파일의 첫머리에 있습니다.

## 제작 및 출처

- 원작 *HANGUL //e* (1988): **Park.hy**
- 세벌식 390판(V1.7)과 V1.10: **ManiacMansion**
- 고딕체: 이민서의 [갈무리](https://github.com/quiple/galmuri)를 바탕으로 제작, [SIL 오픈 폰트 라이선스 1.1](./source/Galmuri_LICENSE.txt)

[코모도어 64 한글 입력기](../../C64/Hangul%20Input%20Method/)도 있습니다.

## 면책 안내

독립적으로 만든 비공식 취미 프로젝트입니다. 애플이나 위에 적은 소프트웨어의 제작자와 제휴하거나 승인을 받은 것이 아닙니다. 모든 상표는 해당 권리자에게 있습니다.
