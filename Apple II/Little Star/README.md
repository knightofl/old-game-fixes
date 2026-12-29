# Little Star (작은별) for the Apple //e

**A 1988 Korean word processor, now with both Dubeolsik and Sebeolsik 390 keyboards — V1.20 / V1.21**

*Little Star* is a Korean word processor for the 128K Apple //e, written by Park.hy in 1988. It shows 40 × 12 Hangul characters on the double hi-res screen and holds about 12,000 characters.

The original V1.1 supports only the **Dubeolsik** (두벌식) keyboard. This version adds **Sebeolsik 390** (세벌식 390), lets you switch between the two while editing, and fixes 25 bugs, including several that crashed the program or damaged the document.

| Main menu | Editing |
|---|---|
| ![Main menu of V1.21](./images/menu.png) | ![Editing screen with the status line](./images/edit.png) |

## Download

| Version | Disk image | IPS patch for V1.1 | Normal save format |
|---|---|---|---|
| **V1.21** (recommended) | [`LITSTAR_V1.21.dsk`](./releases/LITSTAR_V1.21.dsk) | [`.ips`](./releases/LITSTAR_V1.1_to_V1.21.ips) | Same as V1.1. Documents can be used in both versions |
| V1.20 | [`LITSTAR_V1.20.dsk`](./releases/LITSTAR_V1.20.dsk) | [`.ips`](./releases/LITSTAR_V1.1_to_V1.20.ips) | Standard Johab. V1.1 cannot open the files correctly |

The save format is the only functional difference; keyboards, keys and bug fixes are the same. Both versions open documents from V1.1, V1.20 and V1.21.

| Image | SHA-256 |
|---|---|
| Original V1.1 | `785772533535e11ea23a8a2d50b246196f4a9b8a1b7da1fbe27788acf6084d08` |
| V1.20 | `6a546b5df8abce10a838c82a4666d82e059877dc38ad798866942d85087d93d2` |
| V1.21 | `b0a183df15e67d7bc268e0d2480444af88f55db9c67d06f5ec13777733d18bb5` |

All images are DOS 3.3 disk images of 143,360 bytes.

**Requirements:** a 128K Apple //e with double hi-res graphics, or an emulator. Printing needs an Epson, Star or Goldstar PT-80T compatible printer in slot 1.

## Quick Start

1. Boot the disk from slot 6, drive 1, and press `1` to start editing.
2. Turn Caps Lock off, or letters are treated as shifted keys.
3. The program starts in Sebeolsik 390. Press **Ctrl-O, K** for Dubeolsik.
4. Tap **Solid Apple** or press **Ctrl-O, H** to switch between Hangul and English. In Aiie, Solid Apple is the right Alt key.
5. Press **Ctrl-K, D** to return to the menu, then `4` to save. A separate data disk is recommended.

The status line shows the current mode: 세벌 (Sebeolsik), 두벌 (Dubeolsik) or 영문 (English).

![Sebeolsik 390 layout](./images/sebeolsik390.png)

*Sebeolsik 390. Large: the key alone. Small: with Shift. Blue: initial consonants, green: vowels, red: final consonants.*

## Main Keys

| Key | Action |
|---|---|
| Ctrl-E / X / S / D | Up / down / left / right |
| Ctrl-R / C | Previous / next screen |
| Ctrl-V | Insert / overwrite |
| Ctrl-G, DELETE | Delete at / before the cursor |
| Ctrl-U | Restore the last deleted text |
| Ctrl-Q, F / Ctrl-L / Ctrl-Q, A | Find / find next / replace |
| Ctrl-K, B / K / C / V / Y | Block start / end / copy / move / delete |
| **Ctrl-O, K** | Sebeolsik 390 / Dubeolsik *(new)* |
| **Ctrl-O, H** | Hangul / English, same as Solid Apple *(new)* |
| **Ctrl-O, S** | Normal / text-only saving *(new)* |

The arrow keys do not move the cursor while editing: ← deletes and → restores deleted text, as in the original. All keys are described in the [manual](./docs/LITSTAR_V1.21_MANUAL.ko.pdf) (Korean, PDF).

## What's Changed since V1.1

### Added

| Feature | V1.1 | V1.20 / V1.21 |
|---|---|---|
| Keyboards | Dubeolsik | Dubeolsik and Sebeolsik 390, switched with Ctrl-O, K |
| Hangul / English | Solid Apple | Solid Apple or Ctrl-O, H |
| Text-only saving | – | Plain standard Johab without printer codes and special characters, for use on a PC |
| Opening files | V1.1 format | V1.1 format and standard Johab, detected automatically |
| `RUN PRINTER` | V1.1 format | Both formats |

### Saving

| | Normal (default) | Text only (Ctrl-O, S) |
|---|---|---|
| Format | V1.21: same as V1.1<br>V1.20: standard Johab, printer codes kept | Standard Johab |
| Printer codes and special characters | Kept | Removed |
| Opens in V1.1 | V1.21: yes / V1.20: no | No |

Text-only saving does not change the document being edited. Use a different file name, or the printer codes in the file on disk are lost. To use a V1.20 document in V1.1, open it in V1.21 and save it normally.

### Fixed

| # | Problem in V1.1 |
|---|---|
| **Crashes and damaged documents** | |
| 1 | Crashed when moving the cursor in a paragraph longer than about 2,100 characters |
| 2 | Typing on after memory was full wrote past the document into DOS |
| 3 | Inserting with memory full overwrote the following text |
| 4 | Deleting a block with the cursor inside it, or moving a block to its own start, put the cursor outside the document |
| 5 | Deleting text that contained a block left the block marks pointing outside the document |
| 6 | Restoring a deletion of 512 bytes or more garbled the text after it |
| 7 | Trying to open a file that does not exist erased the current document |
| 8 | The first character was damaged after leaving the print menu |
| 9 | Reading a file into the document (Ctrl-K, R) lost the last character of the document |
| **Hangul input** | |
| 10 | At the end of the last screen line, typing ㄸ, ㅃ or ㅉ after a syllable without a final consonant stored the previous syllable twice |
| 11 | In insert mode, a vowel typed alone overwrote the next character |
| 12 | In Dubeolsik, Shift with a key that has no shifted letter typed a blank |
| **Editing** | |
| 13 | Find and replace missed overlapping matches (`aab` in `aaab`) and a match at the cursor |
| 14 | Ctrl-Y and Ctrl-Q, H did nothing on a last line or paragraph without a RETURN |
| 15 | End-of-text and end-of-line commands stopped on the last character instead of after it |
| 16 | The cursor could not move down from the bottom of the screen to a shorter last line |
| 17 | Inserting text at the start of a document created a block nobody had marked |
| 18 | A block of one character could not be marked |
| 19 | After moving a block forward, the marks and the cursor were in the wrong place |
| 20 | Changing letter case also changed symbols such as `@`, `[` and `_` |
| 21 | Search text and file names had no length limit (now 30 characters) |
| **Screen and printing** | |
| 22 | The title box had gaps in its right corners and sides |
| 23 | A `"` in a file name broke the line in the disk catalog |
| 24 | The final consonant ㄻ was printed as ㄺ |
| 25 | The printer codes for centering and a new page did not match the manual, and centered lines with English text were too far to the left |

![Title box before and after](./images/title.png)

*Title box in V1.1 (top) and V1.21 (bottom).*

Causes, solutions and a few further corrections are described in [`docs/CHANGES.ko.md`](./docs/CHANGES.ko.md) (Korean).

## Compatibility & Testing

- **Tested:** Aiie emulator (start screen and typing).
- **Also checked:** a purpose-built Apple //e emulator was used to run V1.1 and the new versions side by side.
  - All 11,172 modern Hangul syllables were typed with both keyboards and stored with the correct codes.
  - 500 random editing sessions with V1.21 (22,500 operations) matched a reference model for text, cursor and screen.
  - The same text typed in V1.1 and V1.21 gave the same file, apart from one blank at the end. V1.1 opened V1.21 documents up to the maximum size.
  - `RUN PRINTER` sent exactly the same data as V1.1 for four sample documents.
- **Not yet tested:** real hardware, real printers and other emulators. Reports are welcome.

The Apple ROMs are not included in this repository.

## Using the IPS Patches

The patches apply to the original V1.1 image with the SHA-256 shown above. Use any IPS patcher, such as Floating IPS or Lunar IPS, save the result as a new file and compare its SHA-256. The original V1.1 image is not included.

## Files

| Folder | Contents |
|---|---|
| [`releases/`](./releases/) | Disk images and IPS patches |
| [`docs/`](./docs/) | Manual and detailed change notes (Korean) |
| [`source/`](./source/) | Commented source of V1.21 |
| [`source/tools/`](./source/tools/) | Assembler and disk builder |

| Source | Program on disk | Contents |
|---|---|---|
| `LS.START.S` | `LS.START.121` | Startup, keyboard, command table, file conversion |
| `LS.EDIT.S` | `LS.EDIT.121` | Menu, screen output, Sebeolsik 390 |
| `LS.EDIT1.S` | `LS.EDIT1.121` | Hangul composition, editing commands, file commands |
| `LS.PRT.MOD.S` | `LS.PRT.MOD.121` | Printing from the menu |
| `PRINT.S` | `PRINT` | Machine-language part of `RUN PRINTER` |
| `HELLO.bas`, `PRINTER.bas` | `HELLO`, `PRINTER` | BASIC listings, for reference |

`PRINT.S` is the author's own source from the V1.1 disk with the changes added. No source of the editor has survived, so the other four files were reconstructed by disassembly; their labels and comments (in Korean) are new. Assembling them gives exactly the programs on the V1.21 disk.

## Building from Source

You need Python 3 and the original V1.1 disk image. Fonts, DOS, BASIC programs and sample documents are taken from it.

```sh
cd source
python3 tools/build.py LITSTAR_V1.1.dsk new.dsk
```

The result is identical to `LITSTAR_V1.21.dsk`. The source uses Merlin syntax, but assembling it with Merlin has not been tested.

## Credits

- Original *Little Star* V1.1 (1988): **Park.hy**
- Sebeolsik 390, improvements and fixes (V1.20, V1.21): **ManiacMansion**

See also the [Hangul Input Method for the Apple //e](../Hangul%20Input%20Method/).

## Disclaimer

This is an independent, unofficial hobby project. It is not affiliated with or endorsed by Apple or the original author. All trademarks and copyrights belong to their respective owners.

---

# 한국어

# 작은별 (Apple //e)

**1988년 애플 //e용 한글 워드 프로세서 — 두벌식과 세벌식 390을 함께 (V1.20 / V1.21)**

『작은별』은 1988년에 Park.hy가 만든 128K 애플 //e용 한글 워드 프로세서입니다. 더블 하이레스 화면에 한글을 40 × 12자로 보여 주고, 약 12,000자까지 쓸 수 있습니다.

원본 V1.1은 **두벌식**만 지원합니다. 이 버전에서는 **세벌식 390**을 더해 편집 중에 두 자판을 바꿀 수 있습니다. 프로그램이 멈추거나 문서가 깨지는 문제를 비롯해 버그 25건도 고쳤습니다.

## 내려받기

| 버전 | 디스크 이미지 | V1.1용 IPS 패치 | 일반 저장 형식 |
|---|---|---|---|
| **V1.21** (권장) | [`LITSTAR_V1.21.dsk`](./releases/LITSTAR_V1.21.dsk) | [`.ips`](./releases/LITSTAR_V1.1_to_V1.21.ips) | V1.1과 같음. 문서를 두 버전에서 함께 쓸 수 있음 |
| V1.20 | [`LITSTAR_V1.20.dsk`](./releases/LITSTAR_V1.20.dsk) | [`.ips`](./releases/LITSTAR_V1.1_to_V1.20.ips) | 표준 조합형. V1.1에서는 제대로 열리지 않음 |

기능의 차이는 저장 형식뿐이고 자판, 단축키, 버그 수정은 같습니다. 두 버전 모두 V1.1, V1.20, V1.21 문서를 읽습니다.

| 이미지 | SHA-256 |
|---|---|
| 원본 V1.1 | `785772533535e11ea23a8a2d50b246196f4a9b8a1b7da1fbe27788acf6084d08` |
| V1.20 | `6a546b5df8abce10a838c82a4666d82e059877dc38ad798866942d85087d93d2` |
| V1.21 | `b0a183df15e67d7bc268e0d2480444af88f55db9c67d06f5ec13777733d18bb5` |

모두 143,360바이트짜리 DOS 3.3 디스크 이미지입니다.

**필요한 기기:** 더블 하이레스를 지원하는 128K 애플 //e나 에뮬레이터. 인쇄하려면 슬롯 1에 엡슨, 스타 계열이나 금성 PT-80T 호환 프린터가 필요합니다.

## 시작하기

1. 슬롯 6, 드라이브 1에 디스크를 넣고 부팅한 뒤 `1`을 눌러 편집을 시작합니다.
2. Caps Lock을 끕니다. 켜져 있으면 Shift를 누른 것으로 처리됩니다.
3. 처음에는 세벌식 390입니다. **Ctrl-O, K**를 누르면 두벌식으로 바뀝니다.
4. **Solid Apple**을 눌렀다 떼거나 **Ctrl-O, H**를 누르면 한글과 영문이 바뀝니다. Aiie에서는 오른쪽 Alt가 Solid Apple입니다.
5. **Ctrl-K, D**로 메뉴에 나가 `4`를 누르면 저장합니다. 문서는 따로 데이터 디스크에 저장하기를 권합니다.

지금 상태는 맨 윗줄에 `세벌`, `두벌`, `영문`으로 나옵니다.

![세벌식 390 글자판](./images/sebeolsik390.png)

*세벌식 390. 큰 글자는 그냥 누를 때, 작은 글자는 Shift와 함께 누를 때. 파랑 초성, 초록 중성, 빨강 종성*

## 주요 단축키

| 글쇠 | 기능 |
|---|---|
| Ctrl-E / X / S / D | 위 / 아래 / 왼쪽 / 오른쪽 |
| Ctrl-R / C | 앞 화면 / 다음 화면 |
| Ctrl-V | 삽입 / 겹침 |
| Ctrl-G, DELETE | 커서 글자 / 앞 글자 지우기 |
| Ctrl-U | 방금 지운 내용 되살리기 |
| Ctrl-Q, F / Ctrl-L / Ctrl-Q, A | 찾기 / 다음 찾기 / 바꾸기 |
| Ctrl-K, B / K / C / V / Y | 블록 시작 / 끝 / 복사 / 이동 / 삭제 |
| **Ctrl-O, K** | 세벌식 390 / 두벌식 *(새 기능)* |
| **Ctrl-O, H** | 한글 / 영문, Solid Apple과 같음 *(새 기능)* |
| **Ctrl-O, S** | 일반 저장 / 텍스트만 저장 *(새 기능)* |

편집 중에 화살표 글쇠로는 커서를 옮기지 않습니다. 원본과 마찬가지로 ←는 지우기, →는 되살리기입니다. 전체 사용법은 [매뉴얼](./docs/LITSTAR_V1.21_MANUAL.ko.pdf)(PDF)에 있습니다.

## V1.1에서 달라진 점

### 추가한 기능

| 기능 | V1.1 | V1.20 / V1.21 |
|---|---|---|
| 자판 | 두벌식 | 두벌식과 세벌식 390, Ctrl-O, K로 전환 |
| 한영 전환 | Solid Apple | Solid Apple 또는 Ctrl-O, H |
| 텍스트만 저장 | – | 인쇄 제어 문자와 특수 문자를 뺀 순수 표준 조합형으로 저장(PC로 보낼 때) |
| 읽을 수 있는 문서 | V1.1 형식 | V1.1 형식과 표준 조합형을 자동으로 구별 |
| `RUN PRINTER` | V1.1 형식 | 두 형식 모두 |

### 저장 방법

| | 일반 (기본) | 텍스트만 (Ctrl-O, S) |
|---|---|---|
| 형식 | V1.21: V1.1과 같음<br>V1.20: 표준 조합형, 제어 문자는 남김 | 표준 조합형 |
| 인쇄 제어 문자와 특수 문자 | 남김 | 버림 |
| V1.1에서 열기 | V1.21: 됨 / V1.20: 안 됨 | 안 됨 |

텍스트만 저장해도 편집 중인 문서는 바뀌지 않습니다. 같은 이름으로 저장하면 디스크에 있던 인쇄 제어 문자가 사라지니 다른 이름을 쓰세요. V1.20 문서를 V1.1에서 쓰려면 V1.21에서 읽어 일반으로 다시 저장하면 됩니다.

### 고친 버그

| 번호 | V1.1의 문제 |
|---|---|
| **멈춤과 문서 손상** | |
| 1 | 약 2,100자가 넘는 문단에서 커서를 옮기면 멈춤 |
| 2 | 메모리가 가득 찬 뒤 계속 치면 문서 영역을 넘어 DOS까지 덮어씀 |
| 3 | 메모리가 가득 찼을 때 글을 끼워 넣으면 뒤의 글을 덮어씀 |
| 4 | 커서가 블록 안에 있을 때 블록을 지우거나, 블록을 제자리로 옮기면 커서가 문서 밖으로 나감 |
| 5 | 블록이 든 글을 지우면 블록 표시가 문서 밖을 가리킴 |
| 6 | 512바이트 이상 지웠다가 되살리면 그 뒤의 글이 깨짐 |
| 7 | 없는 파일을 읽으려 하면 쓰던 문서가 지워짐 |
| 8 | 인쇄 메뉴에서 나오면 문서의 첫 글자가 깨짐 |
| 9 | 문서 안에 파일을 읽어 넣으면(Ctrl-K, R) 문서의 마지막 글자가 사라짐 |
| **한글 입력** | |
| 10 | 화면 맨 아랫줄 끝에서 받침 없는 글자 뒤에 ㄸ, ㅃ, ㅉ을 치면 앞 글자가 한 번 더 들어감 |
| 11 | 삽입 모드에서 모음만 치면 다음 글자를 덮어씀 |
| 12 | 두벌식에서 Shift에 글자가 없는 글쇠를 Shift와 함께 치면 빈칸이 들어감 |
| **편집** | |
| 13 | 찾기와 바꾸기가 겹치는 자리(`aaab`의 `aab`)와 커서 자리의 낱말을 빠뜨림 |
| 14 | 줄바꿈이 없는 마지막 줄이나 문단에서 Ctrl-Y와 Ctrl-Q, H가 듣지 않음 |
| 15 | 문서 끝, 줄 끝으로 가는 명령이 마지막 글자 뒤가 아니라 그 글자 위에서 멈춤 |
| 16 | 마지막 줄이 짧으면 화면 맨 아랫줄에서 그 줄로 내려가지 못함 |
| 17 | 문서 첫머리에 글을 끼워 넣으면 지정하지 않은 블록이 생김 |
| 18 | 한 글자짜리 블록을 지정하지 못함 |
| 19 | 블록을 뒤쪽으로 옮기면 블록 표시와 커서가 어긋남 |
| 20 | 대소문자 바꾸기가 `@`, `[`, `_` 같은 기호도 바꿈 |
| 21 | 검색어와 파일 이름의 길이 제한이 없음(30자로 제한) |
| **화면과 인쇄** | |
| 22 | 시작 화면 제목 테두리의 오른쪽 모서리와 세로줄이 끊김 |
| 23 | 파일 이름에 `"`가 있으면 디스크 목록의 줄이 바뀜 |
| 24 | 받침 ㄻ이 ㄺ으로 인쇄됨 |
| 25 | 중심 맞추기와 새 페이지 제어 문자가 설명서와 다르게 동작하고, 영문이 든 줄은 중심이 왼쪽으로 치우침 |

![제목 테두리의 전후](./images/title.png)

*제목 테두리. 위 V1.1, 아래 V1.21*

원인과 해결 방법, 그 밖의 작은 수정은 [`docs/CHANGES.ko.md`](./docs/CHANGES.ko.md)에 있습니다.

## 호환성과 시험

- **시험함:** Aiie 에뮬레이터(시작 화면과 입력)
- **추가 확인:** 시험용 애플 //e 에뮬레이터를 만들어 V1.1과 새 버전을 나란히 돌려 보았습니다.
  - 현대 한글 11,172자를 두 자판으로 모두 입력해 저장 코드가 맞는지 확인했습니다.
  - V1.21에서 무작위 편집 500회(명령 22,500번)의 글, 커서, 화면이 기준 모델과 일치했습니다.
  - 같은 글을 V1.1과 V1.21에서 치면 문서 끝의 빈칸 하나를 빼고 똑같은 파일이 나왔습니다. V1.21에서 저장한 최대 크기 문서도 V1.1에서 열렸습니다.
  - 예제 문서 네 개를 `RUN PRINTER`로 찍은 데이터가 V1.1과 똑같았습니다.
- **시험하지 않음:** 실제 기기, 실제 프린터, 다른 에뮬레이터. 결과를 알려 주시면 반영하겠습니다.

애플 ROM은 이 저장소에 들어 있지 않습니다.

## IPS 패치 쓰기

위의 SHA-256과 일치하는 원본 V1.1 이미지에 적용합니다. Floating IPS나 Lunar IPS 같은 도구로 패치해 새 파일로 저장한 뒤 SHA-256을 비교하세요. 원본 V1.1 이미지는 들어 있지 않습니다.

## 파일

| 폴더 | 내용 |
|---|---|
| [`releases/`](./releases/) | 디스크 이미지와 IPS 패치 |
| [`docs/`](./docs/) | 매뉴얼과 자세한 변경 내역 |
| [`source/`](./source/) | 주석이 달린 V1.21 소스 |
| [`source/tools/`](./source/tools/) | 어셈블러와 디스크 제작 도구 |

| 소스 | 디스크 안의 프로그램 | 내용 |
|---|---|---|
| `LS.START.S` | `LS.START.121` | 시작, 키보드, 명령표, 파일 형식 변환 |
| `LS.EDIT.S` | `LS.EDIT.121` | 메뉴, 화면 출력, 세벌식 390 |
| `LS.EDIT1.S` | `LS.EDIT1.121` | 한글 조합, 편집 명령, 파일 명령 |
| `LS.PRT.MOD.S` | `LS.PRT.MOD.121` | 메뉴의 인쇄 |
| `PRINT.S` | `PRINT` | `RUN PRINTER`의 기계어 |
| `HELLO.bas`, `PRINTER.bas` | `HELLO`, `PRINTER` | BASIC 목록(참고용) |

`PRINT.S`는 V1.1 디스크에 있던 원작자의 소스에 수정을 더한 것입니다. 편집기의 소스는 남아 있지 않아 나머지 네 개는 역어셈블해서 복원했고, 이름과 주석은 새로 붙였습니다. 어셈블하면 V1.21 디스크의 프로그램과 똑같은 코드가 나옵니다.

## 소스 빌드

파이썬 3과 원본 V1.1 디스크 이미지가 필요합니다. 글꼴, DOS, BASIC 프로그램, 예제 문서는 원본에서 가져옵니다.

```sh
cd source
python3 tools/build.py LITSTAR_V1.1.dsk new.dsk
```

결과는 `LITSTAR_V1.21.dsk`와 똑같습니다. 소스는 Merlin 문법이지만 Merlin에서 어셈블해 보지는 않았습니다.

## 제작 및 출처

- 원본 『작은별』 V1.1 (1988): **Park.hy**
- 세벌식 390 추가, 기능 개선과 버그 수정 (V1.20, V1.21): **ManiacMansion**

[애플 //e 한글 입력기](../Hangul%20Input%20Method/)도 있습니다.

## 면책 안내

독립적으로 만든 비공식 취미 프로젝트입니다. 애플이나 원작자와 제휴하거나 승인을 받은 것이 아닙니다. 모든 상표와 저작권은 해당 권리자에게 있습니다.
