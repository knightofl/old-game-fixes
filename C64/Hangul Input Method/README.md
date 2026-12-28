# Hangul Input Method for the Commodore 64

**Korean text editor and Hangul BASIC — test version (disk V07)**

Type, edit, save and program in Korean on a Commodore 64. The disk holds two programs that work together:

- **Hangul Editor 0.7** — a full-screen Korean text editor.
- **Hangul BASIC 0.3** — a resident extension that lets the built-in BASIC V2 accept, print, list and edit Hangul.

Both support the **Dubeolsik** (두벌식) and **Sebeolsik 390** (세벌식 390) keyboard layouts and switch between them with F7.

| Editor | Hangul BASIC |
|---|---|
| ![Hangul Editor showing a Korean document](./images/editor.png) | ![A BASIC program with Korean input and output](./images/hangul-basic.png) |

## Download

[`releases/HANGUL64_V07.d64`](./releases/HANGUL64_V07.d64)

| Item | Details |
|---|---|
| Format | 1541 disk image (`.d64`), 174,848 bytes |
| SHA-256 | `a83dd496eafb7072be1aa0e67ae4668e17385d96e57f4e47d755e1fd6c508e18` |

| File on disk | Type | Contents |
|---|---|---|
| `HANGUL64` | PRG | Hangul Editor |
| `HANBASIC` | PRG | Hangul BASIC |
| `READ` | PRG | BASIC example: shows a text file written with the editor |
| `DEMO` | PRG | BASIC example: Korean `INPUT` and `PRINT` |
| `GUIDE` | SEQ | Usage notes (Korean) |
| `SAMPLE`, `LETTER` | SEQ | Sample documents |

## Quick Start

1. In VICE, set the keyboard mapping to **Positional**: *Preferences → Settings → Input devices → Keyboard*. With Symbolic mapping, ㅂ, ㅌ and several symbols end up on the wrong keys.
2. Attach the disk to drive 8.
3. Start the editor:

   ```basic
   LOAD"*",8,1
   RUN
   ```

   or Hangul BASIC:

   ```basic
   LOAD"HANBASIC",8
   RUN
   ```

At normal 1541 speed the editor takes about a minute and a half to load. Warp mode helps; turn it off before typing.

## Hangul Editor

| Key | Action |
|---|---|
| Shift+Space | Hangul / English |
| F7 | Dubeolsik / Sebeolsik 390 |
| F1 | Help |
| F2 | Symbol keys: PC layout / C64 layout |
| F3 / F5 | Open / save |
| F4 | Pick a file from the disk directory |
| F6 | File encoding: Johab (조합형) / Wansung (완성형) |
| Shift+F7 (F8) | New document |
| HOME / Shift+HOME | Start / end of line |
| C=+HOME / C=+Shift+HOME | Start / end of document |
| C=+Up / C=+Down | Page up / page down |
| DEL / Shift+DEL | Delete before / after the cursor |
| C=+Q | Leave the editor and start Hangul BASIC |

In VICE's positional mapping, the C= key is the left Ctrl key.

- 32 syllables or 64 half-width characters per line, 19 lines, in the Galmuri9 font at its original size.
- Documents of up to about 16 KB (about 8,400 syllables).
- All 11,172 modern syllables can be typed. The 2,350 syllables of KS X 1001 match the original font exactly; 682 of the rest differ slightly.
- While a syllable is being composed, DEL removes one jamo at a time.
- Files are saved as standard **Johab** (CP1361) or **Wansung** (EUC-KR) text and can be read on a PC. The encoding is detected when a file is opened.

## Hangul BASIC

| Key | Action |
|---|---|
| Shift+Space | Hangul / English |
| F7 | Dubeolsik / Sebeolsik 390 |
| F2 | Symbol keys: PC layout / C64 layout |

The cursor shows the input mode: a block for English, an underline in three pieces for Sebeolsik, and in two pieces for Dubeolsik.

```basic
10 INPUT "이름이 무엇입니까";N$
20 PRINT N$"님, 반갑습니다."
```

- One syllable takes one 8×8 cell (Galmuri7), so the screen stays 40×25.
- Hangul works in strings, `REM`, `DATA`, `INPUT`, `PRINT` and `LIST`, and with `LOAD` and `SAVE`.
- 36,863 bytes are free for BASIC programs.

### Showing a text file from BASIC

Save the document in the editor with F6 set to `완성형` (Wansung), then read it like this:

```basic
10 OPEN 2,8,2,"MEMO,S,R"
20 GET#2,A$:S=ST
30 PRINT A$;
40 IF S=0 THEN 20
50 CLOSE 2
```

`READ` on the disk is a fuller version that pauses after each screen.

### Things to know

- Put Hangul inside quotes or after `REM`. In `DATA`, use quotes as well.
- One syllable is two bytes: `LEN` counts it as 2, and `LEFT$` or `MID$` must cut at even positions.
- Only the 2,350 KS X 1001 syllables can be typed. Hangul BASIC uses Wansung because Johab codes collide with the C64's screen control codes; for example, `니` in Johab begins with `$93`, which clears the screen.
- `GET` returns single keys, not composed syllables. Use `INPUT` for Korean input.
- An input line holds up to 88 bytes (44 syllables).
- For programs that use graphics characters, turn Hangul off with `PRINT CHR$(142)` and on again with `PRINT CHR$(14)`.
- RUN/STOP+RESTORE returns to the normal screen. `SYS 49152` turns Hangul BASIC back on.

### Known limitations

- Hangul BASIC draws on a bitmap screen. Programs that use sprites or `POKE` characters to screen memory at 1024 do not display correctly.
- It cannot be combined with machine-language programs that use `$9800`–`$CFFF`.
- Cassette and printer use has not been tested.

> **Note:** After saving, close VICE normally. Force-quitting it can lose the last write to the `.d64` file.

## Compatibility & Testing

- **Tested:** VICE (`x64sc`) with the original C64 ROMs and true 1541 drive emulation: typing, saving, reopening, the directory list and switching between the two programs.
- **Also checked:** a 6502 simulator compared the editor's screen with the expected picture after random edits, and compared Hangul BASIC's line editing with an unmodified C64. Except for logical lines longer than 80 columns, which Hangul BASIC allows on purpose, no differences remained.
- **Not yet tested:** real hardware and other emulators. Reports are welcome.

The C64 and 1541 ROMs are not included in this repository.

## Building from Source

The programs are written in 6502 assembly for [64tass](https://tass64.sourceforge.net/) (built with 1.59). The generated tables and fonts are included, so only the assembler is needed.

```sh
cd source/editor
64tass -D LAYOUT=0 -C -a -B --cbm-prg -o hanedit.prg hanedit.asm

cd ../hanbasic
64tass -C -a -B --cbm-prg -o hanbas.prg hanbas.asm
```

`LAYOUT=0` starts the editor in Sebeolsik 390, `LAYOUT=128` in Dubeolsik.

The Python scripts in the `tools/` folders generated the fonts and tables and ran the tests. They are kept for reference: they contain paths from the original build environment and need files that are not in this repository.

| Folder | Contents |
|---|---|
| [`releases/`](./releases/) | Disk image |
| [`source/editor/`](./source/editor/) | Hangul Editor |
| [`source/hanbasic/`](./source/hanbasic/) | Hangul BASIC |

## Credits

- C64 version by **ManiacMansion**.
- The project grew out of **MR-128**, a Hangul input method for the Apple IIe (1988, Park.hy), and its Sebeolsik 390 conversion. The keyboard and composition tables come from that conversion; the MR-128 fonts are not used.
- Fonts: [Galmuri](https://github.com/quiple/galmuri) by Lee Minseo, under the [SIL Open Font License 1.1](./source/editor/Galmuri_LICENSE.txt).

## Disclaimer

This is an independent, unofficial hobby project. It is not affiliated with or endorsed by Commodore or the authors of the software named above. All trademarks belong to their respective owners.

---

# 한국어

# 코모도어 64 한글 입력기

**한글 에디터와 한글 베이직 — 시험판 (디스크 V07)**

코모도어 64에서 한글을 입력하고, 편집하고, 저장하고, BASIC 프로그램에 쓸 수 있게 해 줍니다. 디스크에는 함께 쓰는 두 프로그램이 들어 있습니다.

- **한글 에디터 0.7** — 전체 화면 한글 문서 편집기
- **한글 베이직 0.3** — 내장 BASIC V2에서 한글을 입력, 출력, `LIST`, 편집할 수 있게 하는 상주 프로그램

둘 다 **두벌식**과 **세벌식 390** 자판을 지원하고, F7로 바꿉니다.

## 내려받기

[`releases/HANGUL64_V07.d64`](./releases/HANGUL64_V07.d64)

| 항목 | 내용 |
|---|---|
| 형식 | 1541 디스크 이미지 (`.d64`), 174,848바이트 |
| SHA-256 | `a83dd496eafb7072be1aa0e67ae4668e17385d96e57f4e47d755e1fd6c508e18` |

| 디스크 안 파일 | 종류 | 내용 |
|---|---|---|
| `HANGUL64` | PRG | 한글 에디터 |
| `HANBASIC` | PRG | 한글 베이직 |
| `READ` | PRG | BASIC 예제: 에디터로 쓴 글을 화면에 표시 |
| `DEMO` | PRG | BASIC 예제: 한글 `INPUT`과 `PRINT` |
| `GUIDE` | SEQ | 사용 시 주의점 |
| `SAMPLE`, `LETTER` | SEQ | 예제 문서 |

## 시작하기

1. VICE의 키보드 설정을 **Positional**로 바꿉니다: *Preferences → Settings → Input devices → Keyboard*. Symbolic이면 ㅂ, ㅌ과 일부 기호의 자리가 어긋납니다.
2. 디스크를 드라이브 8에 넣습니다.
3. 에디터를 실행합니다.

   ```basic
   LOAD"*",8,1
   RUN
   ```

   한글 베이직은 이렇게 실행합니다.

   ```basic
   LOAD"HANBASIC",8
   RUN
   ```

1541 속도 그대로면 에디터를 읽는 데 1분 반 정도 걸립니다. 워프 모드를 켜면 빨라지고, 글을 쓸 때는 다시 끕니다.

## 한글 에디터

| 키 | 기능 |
|---|---|
| Shift+Space | 한글/영문 |
| F7 | 두벌식/세벌식 390 |
| F1 | 도움말 |
| F2 | 기호 키를 PC 배열/C64 배열로 |
| F3 / F5 | 열기 / 저장 |
| F4 | 디스크 목록에서 골라 열기 |
| F6 | 저장 코드: 조합형/완성형 |
| Shift+F7 (F8) | 새 문서 |
| HOME / Shift+HOME | 줄 처음 / 줄 끝 |
| C=+HOME / C=+Shift+HOME | 글 처음 / 글 끝 |
| C=+위 / C=+아래 | 한 화면씩 이동 |
| DEL / Shift+DEL | 앞 글자 / 뒤 글자 지우기 |
| C=+Q | 에디터를 끝내고 한글 베이직 실행 |

VICE의 Positional 설정에서 C= 키는 PC의 왼쪽 Ctrl입니다.

- 갈무리9를 원래 크기 그대로 써서 한 줄에 한글 32자(영문 64자), 19줄이 나옵니다.
- 문서는 약 16KB, 한글 8,400자까지 쓸 수 있습니다.
- 현대 한글 11,172자를 모두 입력할 수 있습니다. 상용한글 2,350자는 원본 글꼴과 똑같고, 나머지 중 682자는 조금 다릅니다.
- 조합 중에 DEL을 누르면 낱자 하나씩 지워집니다.
- 표준 **조합형**(CP1361)이나 **완성형**(EUC-KR) 텍스트로 저장하므로 PC에서도 읽을 수 있습니다. 파일을 열 때는 코드를 자동으로 구별합니다.

## 한글 베이직

| 키 | 기능 |
|---|---|
| Shift+Space | 한글/영문 |
| F7 | 두벌식/세벌식 390 |
| F2 | 기호 키를 PC 배열/C64 배열로 |

커서 모양으로 입력 상태를 알 수 있습니다. 영문은 네모, 세벌식은 세 토막 밑줄, 두벌식은 두 토막 밑줄입니다.

```basic
10 INPUT "이름이 무엇입니까";N$
20 PRINT N$"님, 반갑습니다."
```

- 한글 한 글자가 8×8 한 칸(갈무리7)을 차지해 화면은 40×25 그대로입니다.
- 문자열, `REM`, `DATA`, `INPUT`, `PRINT`, `LIST`에서 한글을 쓸 수 있고 `LOAD`와 `SAVE`도 됩니다.
- BASIC 프로그램에 쓸 수 있는 메모리는 36,863바이트입니다.

### BASIC에서 텍스트 파일 보여주기

에디터에서 F6으로 `완성형`을 고르고 저장한 다음, 이렇게 읽습니다.

```basic
10 OPEN 2,8,2,"MEMO,S,R"
20 GET#2,A$:S=ST
30 PRINT A$;
40 IF S=0 THEN 20
50 CLOSE 2
```

디스크의 `READ`는 한 화면씩 멈추는 기능까지 넣은 예제입니다.

### 주의점

- 한글은 따옴표 안이나 `REM` 뒤에 씁니다. `DATA`에서도 따옴표로 묶습니다.
- 한글 한 글자는 2바이트입니다. `LEN`은 2로 세고, `LEFT$`와 `MID$`는 짝수 위치에서 잘라야 합니다.
- 상용한글 2,350자만 입력됩니다. 조합형은 C64의 화면 제어 코드와 겹쳐서 완성형을 씁니다. 예를 들어 조합형 `니`의 첫 바이트 `$93`은 화면 지우기 코드입니다.
- `GET`은 조합된 한글이 아니라 키 하나를 돌려줍니다. 한글 입력에는 `INPUT`을 씁니다.
- 입력 한 줄은 88바이트(한글 44자)까지입니다.
- 그림 문자를 쓰는 프로그램에서는 `PRINT CHR$(142)`로 한글을 끄고 `PRINT CHR$(14)`로 다시 켭니다.
- RUN/STOP+RESTORE를 누르면 보통 화면으로 돌아갑니다. `SYS 49152`로 다시 켭니다.

### 알려진 제한

- 비트맵 화면에 글자를 그리므로 스프라이트를 쓰거나 화면 메모리(1024번지)에 `POKE`로 글자를 찍는 프로그램은 제대로 보이지 않습니다.
- `$9800`~`$CFFF`를 쓰는 기계어 프로그램과는 함께 쓸 수 없습니다.
- 카세트테이프와 프린터는 시험하지 않았습니다.

> **주의:** 저장한 뒤에는 VICE를 정상 종료하세요. 강제로 끄면 마지막 저장이 `.d64`에 빠질 수 있습니다.

## 호환성과 시험

- **시험함:** VICE(`x64sc`)에서 정품 C64 ROM과 1541 드라이브 정밀 에뮬레이션으로 입력, 저장, 다시 열기, 디스크 목록, 두 프로그램 사이의 전환을 확인했습니다.
- **추가 확인:** 6502 시뮬레이터로 무작위 편집 뒤의 에디터 화면을 예상 화면과 비교하고, 한글 베이직의 줄 편집을 순정 C64와 비교했습니다. 일부러 허용한 80칸 넘는 줄을 빼면 남은 차이가 없었습니다.
- **시험하지 않음:** 실제 기기와 다른 에뮬레이터. 결과를 알려 주시면 반영하겠습니다.

C64와 1541의 ROM은 이 저장소에 들어 있지 않습니다.

## 소스 빌드

[64tass](https://tass64.sourceforge.net/)용 6502 어셈블리로 작성했습니다(1.59에서 빌드). 생성된 표와 글꼴이 함께 들어 있어 어셈블러만 있으면 됩니다.

```sh
cd source/editor
64tass -D LAYOUT=0 -C -a -B --cbm-prg -o hanedit.prg hanedit.asm

cd ../hanbasic
64tass -C -a -B --cbm-prg -o hanbas.prg hanbas.asm
```

에디터는 `LAYOUT=0`이면 세벌식 390, `LAYOUT=128`이면 두벌식으로 시작합니다.

`tools/` 폴더의 파이썬 스크립트는 글꼴과 표를 만들고 시험할 때 쓴 것입니다. 만든 환경의 경로가 들어 있고 저장소에 없는 파일도 필요해서, 참고용으로만 두었습니다.

| 폴더 | 내용 |
|---|---|
| [`releases/`](./releases/) | 디스크 이미지 |
| [`source/editor/`](./source/editor/) | 한글 에디터 |
| [`source/hanbasic/`](./source/hanbasic/) | 한글 베이직 |

## 제작 및 출처

- C64판 제작: **ManiacMansion**
- Apple IIe용 한글 입력기 **MR-128**(1988, Park.hy)과 그 세벌식 390 변환판에서 출발했습니다. 자판표와 조합표는 이 변환판에서 가져왔고, MR-128의 글꼴은 쓰지 않았습니다.
- 글꼴: 이민서의 [갈무리](https://github.com/quiple/galmuri), [SIL 오픈 폰트 라이선스 1.1](./source/editor/Galmuri_LICENSE.txt)

## 면책 안내

독립적으로 만든 비공식 취미 프로젝트입니다. 코모도어나 위에 적은 소프트웨어의 제작자와 제휴하거나 승인을 받은 것이 아닙니다. 모든 상표는 해당 권리자에게 있습니다.

