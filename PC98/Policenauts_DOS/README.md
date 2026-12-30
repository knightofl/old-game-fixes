# Policenauts (Korean) for MS-DOS — PC-98 to IBM PC Port

**Unofficial Korean Translation + DOS Port Patch — v1.01**

An unofficial patch that lets the Korean-translated PC-9821 version of *Policenauts* run on IBM PC compatible MS-DOS, mainly in DOSBox. It contains the same translation and voice subtitles as the [PC-98 Korean patch v1.02](../Policenauts/). The game text is in Korean only.

[한국어 설명](#한국어)

## Screenshots

| | | |
|---|---|---|
| ![Title menu](./screenshots/1.png) | ![Voice subtitles](./screenshots/2.png) | ![Command menu](./screenshots/3.png) |
| ![Dialogue](./screenshots/4.png) | ![Shootout](./screenshots/5.png) | ![Bomb disposal](./screenshots/6.png) |

## How It Works

The original PC-98 game program is kept and patched, not rewritten. Added programs stand in for the PC-98 hardware:

- **Graphics:** PC-98 graphics and text are drawn on a VESA 640×400, 256-color screen.
- **Sound:** voices and effects play through a Sound Blaster, and CD audio plays from the game CD.
- **Input, timer and CD:** PC-98 mouse, timer and CD access are replaced with their PC equivalents.

## Files

| File | Description |
|---|---|
| `releases/Policenauts_DOS_KR_v1.01.xdelta` | Turns the original PC-98 hard disk image into a ZIP with the DOS version |

**The original game is not included in this repository.** You need your own disk and CD images.

## Original Images

| Image | Size (bytes) | SHA-1 |
|---|---|---|
| `Policenauts [for Neko Project II].hdi` | 20,955,136 | `d061ceec64e4d4b55cd89d16086aea8376dc7e52` |
| `Policenauts.img` | 629,421,072 | `56c1c2f5d4fdbcb7e282da37842bb854e7d53a38` |

- Use the **original Japanese** hard disk image, not one with the PC-98 Korean patch applied. You do not need to apply that patch first.
- The hard disk image must have **never been run**. Running the game writes to it, and the patch will fail.
- The CD image is used as is. The boot floppy image is not needed.

## Installation

1. Check that the SHA-1 of your images matches the table above.
2. Put the `.xdelta` file next to the hard disk image and apply it with [xdelta3](https://github.com/jmacd/xdelta). **The output is a ZIP file**, not a disk image:

   ```sh
   xdelta3 -d -s "Policenauts [for Neko Project II].hdi" Policenauts_DOS_KR_v1.01.xdelta Policenauts_DOS_KR_v1.01.zip
   ```

   With a graphical tool, set the output name to end in `.zip`. The tool must support LZMA-compressed xdelta patches.

3. Check the result (16,205,892 bytes): SHA-1 `5523ec4cbd5d524eb976a02301c85bccedd637a4`
4. Extract the ZIP and copy `Policenauts.img` into the `Policenauts_DOS` folder, next to `Policenauts.cue`.

The ZIP contains original game data. Please do not redistribute it.

### Running in DOSBox

Run one of these inside the `Policenauts_DOS` folder. The game starts by itself.

```sh
dosbox --noprimaryconf --conf dosbox-staging.conf      # DOSBox Staging
dosbox-x -conf dosbox-x.conf -nopromptfolder           # DOSBox-X
```

Use the configuration file made for each program. If DOSBox-X is given the DOSBox Staging file, it ignores the CPU speed setting and runs at full speed, which can make the sound stutter.

Click the window to capture the mouse.

### Running on Real DOS

This has only been tested with FreeDOS 1.4 inside DOSBox-X, **not on a real computer**.

- Pentium-class CPU and 20 MB of free disk space. Tested with 32 MB of memory.
- VESA 2.0 graphics card with a linear frame buffer in 640×400, 256 colors
- CD-ROM drive with MSCDEX or SHSUCDX, holding a CD burned from the game image
- Mouse driver
- Sound Blaster compatible card. The game also runs without one.

Copy the `PNAUTS` folder to `C:\PNAUTS`, edit `CONFIG.SYS` and `AUTOEXEC.BAT` as shown in `PNAUTS\CONFIG.TXT`, reboot, and run `C:\PNAUTS\NAUTS.BAT`. Other memory managers (HIMEM, EMM386) cannot be used. Reboot after playing.

## Controls and Saves

- **Mouse only**, like the original. Left click selects, advances text and shoots. Right click is used in some scenes.
- **Saving:** click an empty part of the screen and choose `시스템` (System) → `저장` (Save).
- Saves are the `PNAUTS.SV*` files in the `PNAUTS` folder. They use the same format as the PC-98 version, so they can be moved between the two. Back them up before updating.

## Compatibility & Testing

- **Tested:** DOSBox Staging 0.83.1 and DOSBox-X 2026.12.01 on macOS. 63 scenes from the prologue to the epilogue were run in DOSBox Staging and compared with the PC-98 version. These include shootouts, the car chase, bomb disposal and game over. Selected scenes were also run in DOSBox-X.
- **Shootout wins:** what follows a win was checked in three shootouts, using a test build that forces the win.
- **Not tested:** a full playthrough, a successful bomb disposal, and real hardware.

## Known Differences

- Letters, digits and symbols use a different font from the one built into PC-98 machines.
- The [limitations of the PC-98 Korean patch](../Policenauts/#known-limitations) also apply here.

## Changelog

- **v1.01** (2026-12-30): Larger sound buffer, so voices and effects are less likely to stutter when the computer is briefly busy.
- **v1.00** (2026-12-30): First public release.

## Credits

Patch by **ManiacMansion**.

- [Jemm](https://github.com/Baron-von-Riedesel/Jemm) 5.87 (JEMMEX, JLOAD), under the Artistic License
- [Galmuri](https://github.com/quiple/galmuri) font, under the SIL Open Font License 1.1
- Shinonome font, public domain

## Disclaimer

This is an independent, unofficial fan-made patch project.

It is not affiliated with, endorsed by, or associated with the original game's developers, publishers, or copyright holders.

*Policenauts* and all related trademarks and copyrights belong to their respective owners.

---

# 한국어

# 폴리스노츠 한국어판 for MS-DOS — PC-98판의 IBM PC 이식

**비공식 한국어 번역 + DOS 이식 패치 — v1.01**

한국어로 옮긴 PC-9821용 *폴리스노츠(Policenauts)*를 IBM PC 호환기의 MS-DOS(주로 DOSBox)에서 실행할 수 있게 하는 비공식 패치입니다. 번역과 음성 자막은 [PC-98판 한국어 패치 v1.02](../Policenauts/)와 같습니다.

스크린샷은 [위쪽](#screenshots)에 있습니다.

## 동작 방식

게임을 새로 만든 것이 아니라, PC-98용 원본 프로그램을 고치고 PC-98 하드웨어를 대신하는 프로그램을 붙였습니다.

- **화면:** PC-98의 그래픽과 글자를 VESA 640×400 256색 화면에 그립니다.
- **소리:** 음성과 효과음은 사운드 블라스터로, CD 음악은 게임 CD에서 재생합니다.
- **입력·타이머·CD:** PC-98의 마우스, 타이머, CD 접근을 PC 방식으로 바꿨습니다.

## 파일

| 파일 | 설명 |
|---|---|
| `releases/Policenauts_DOS_KR_v1.01.xdelta` | PC-98판 원본 하드디스크 이미지를 DOS판이 든 ZIP으로 바꾸는 패치 |

**원본 게임은 이 저장소에 포함되어 있지 않습니다.** 디스크와 CD 이미지는 직접 준비해야 합니다.

## 원본 이미지

| 이미지 | 크기(바이트) | SHA-1 |
|---|---|---|
| `Policenauts [for Neko Project II].hdi` | 20,955,136 | `d061ceec64e4d4b55cd89d16086aea8376dc7e52` |
| `Policenauts.img` | 629,421,072 | `56c1c2f5d4fdbcb7e282da37842bb854e7d53a38` |

- 하드디스크 이미지는 PC-98판 한국어 패치를 적용한 것이 아니라 **일본어 원본**이어야 합니다. PC-98판 패치를 먼저 적용할 필요는 없습니다.
- **한 번도 실행하지 않은** 이미지여야 합니다. 게임을 실행하면 이미지에 기록이 남아 패치가 적용되지 않습니다.
- CD 이미지는 고치지 않고 그대로 씁니다. 부팅 플로피 이미지는 필요 없습니다.

## 적용 방법

1. 가지고 있는 이미지의 SHA-1이 위 표와 같은지 확인합니다.
2. `.xdelta` 파일을 하드디스크 이미지와 같은 폴더에 두고 [xdelta3](https://github.com/jmacd/xdelta)로 적용합니다. **결과물은 디스크 이미지가 아니라 ZIP 파일**입니다.

   ```sh
   xdelta3 -d -s "Policenauts [for Neko Project II].hdi" Policenauts_DOS_KR_v1.01.xdelta Policenauts_DOS_KR_v1.01.zip
   ```

   그래픽 도구를 쓸 때는 출력 파일 이름을 `.zip`으로 끝나게 정하세요. LZMA로 압축된 xdelta 패치를 지원하는 도구여야 합니다.

3. 결과를 확인합니다(16,205,892바이트). SHA-1: `5523ec4cbd5d524eb976a02301c85bccedd637a4`
4. ZIP을 풀고, `Policenauts.img`를 `Policenauts_DOS` 폴더 안의 `Policenauts.cue` 옆에 복사합니다.

이 ZIP에는 원작 게임 데이터가 들어 있으니 다시 배포하지 마세요.

### DOSBox에서 실행

`Policenauts_DOS` 폴더 안에서 아래 중 하나를 실행하면 게임이 바로 시작됩니다.

```sh
dosbox --noprimaryconf --conf dosbox-staging.conf      # DOSBox Staging
dosbox-x -conf dosbox-x.conf -nopromptfolder           # DOSBox-X
```

프로그램마다 맞는 설정 파일을 쓰세요. DOSBox-X에 DOSBox Staging용 파일을 주면 CPU 속도 설정이 무시되고 최대 속도로 돌아 소리가 끊길 수 있습니다.

창을 클릭하면 마우스가 게임에 잡힙니다.

### 실제 DOS에서 실행

DOSBox-X 안에 설치한 FreeDOS 1.4에서만 확인했고, **실제 컴퓨터에서는 시험하지 못했습니다.**

- 펜티엄급 CPU, 빈 하드디스크 20MB. 메모리는 32MB에서 시험했습니다.
- 640×400 256색 선형 프레임 버퍼를 지원하는 VESA 2.0 그래픽 카드
- CD-ROM 드라이브와 MSCDEX 또는 SHSUCDX, 게임 이미지를 구운 CD
- 마우스 드라이버
- 사운드 블라스터 호환 카드. 없어도 게임은 진행됩니다.

`PNAUTS` 폴더를 `C:\PNAUTS`로 복사하고, `PNAUTS\CONFIG.TXT`를 참고해 `CONFIG.SYS`와 `AUTOEXEC.BAT`을 고친 뒤 재부팅해서 `C:\PNAUTS\NAUTS.BAT`을 실행합니다. HIMEM, EMM386 같은 다른 메모리 관리자는 함께 쓸 수 없습니다. 게임을 끝낸 뒤에는 재부팅하세요.

## 조작과 저장

- 원작처럼 **마우스만** 씁니다. 왼쪽 클릭으로 결정, 대사 넘기기, 발사를 하고, 오른쪽 클릭은 일부 장면에서 씁니다.
- **저장:** 화면의 빈 곳을 클릭하고 `시스템` → `저장`을 고릅니다.
- 저장 파일은 `PNAUTS` 폴더의 `PNAUTS.SV*`입니다. PC-98판과 형식이 같아 서로 옮겨 쓸 수 있습니다. 새 버전으로 올리기 전에 백업하세요.

## 호환성 및 테스트

- **테스트함:** macOS의 DOSBox Staging 0.83.1과 DOSBox-X 2026.12.01. 프롤로그부터 에필로그까지 63개 장면을 DOSBox Staging에서 실행해 PC-98판과 비교했습니다. 총격전, 추격전, 폭탄 해체, 게임 오버가 포함됩니다. DOSBox-X에서는 일부 장면을 확인했습니다.
- **총격전 승리 후:** 강제로 이기게 만든 시험용 프로그램으로 총격전 세 곳의 이후 진행을 확인했습니다.
- **테스트하지 않음:** 처음부터 끝까지 이어서 하는 플레이, 폭탄 해체 성공, 실제 컴퓨터.

## 알려진 차이

- 영문, 숫자, 기호의 글꼴이 PC-98 본체에 내장된 것과 다릅니다.
- [PC-98판 한국어 패치의 한계](../Policenauts/#알려진-한계)는 여기에도 해당합니다.

## 변경 기록

- **v1.01** (2026-12-30): 소리 버퍼를 늘려, 컴퓨터가 잠깐 바쁠 때 음성과 효과음이 덜 끊기게 했습니다.
- **v1.00** (2026-12-30): 첫 공개판.

## 제작

패치 제작: **ManiacMansion**

- [Jemm](https://github.com/Baron-von-Riedesel/Jemm) 5.87 (JEMMEX, JLOAD): Artistic License
- [갈무리](https://github.com/quiple/galmuri) 글꼴: SIL Open Font License 1.1
- 시노노메 글꼴: 퍼블릭 도메인

## 저작권 및 면책 안내

본 프로젝트는 독립적으로 제작되는 비공식 팬 패치 프로젝트입니다.

원작의 개발사, 배급사 또는 저작권자와 어떠한 제휴나 공식적인 관계도 없습니다.

*Policenauts* 및 관련 상표와 저작권은 해당 권리자에게 귀속됩니다.
