# Vigilante (PC Engine) — Bug Fixes and Full Disassembly

**Unofficial bug-fix version, with a complete commented source of the game**

The whole 384 KB ROM of the PC Engine version of *Vigilante* (Irem, 1989) has been turned into HuC6280 assembly source. The source builds a ROM that is byte-identical to the original, and the same source also builds a version with 11 bugs of the original game fixed.

[한국어 설명](#한국어)

![Stage 1 map, drawn from the ROM data](analysis/phase6/gfx/map_stage1.png)

## What's Fixed

| # | Where | Original | Fixed |
|---|---|---|---|
| 1 | Stage 1 boss | Freezes for 96 frames after a double strike | 64 frames after a hit, 16 after a miss |
| 2 | Stick enemy | Its stagger for standing punches never appears | Appears |
| 3 | Stage 5 boss | The punch hits with a wrong hit area | Hits where the fist is |
| 4 | Chain and bare-handed enemies | Some attack frames read a wrong hit area | No longer |
| 5 | Stage 3 boss | Cannot back off, so it throws again and again on the spot | Backs off to 80 px, steps in, throws |
| 6 | Stage 5 gap | Left/Right cannot climb while facing right | The key for the facing side climbs |
| 7 | Stage 5 gap | A hit while hanging repeats 63 damage every frame | The damage is applied once |
| 8 | Motorcycle | The score is picked with a video chip status value | Fixed at the observed value (10 points) |
| 9 | Stage loading | Unpacks more tiles than are stored | Unpacks the stored tiles only |
| 10 | Gunman zone, motorcycle | Read or clear a value of another object | Use their own value |
| 11 | Climbing thugs | The falling speed is ignored | Fall at the intended speed |

The intent of the original is not known for certain in 5, 6, 7 and 8, so these fixes include a judgement. The stage 3 boss becomes a little easier and the stage 1 boss a little harder. Causes and measurements: [phase 8 report](analysis/phase8/REPORT.md) (Korean).

## Building

You need `ca65` and `ld65` from [cc65](https://cc65.github.io/) (checked with 2.19).

```sh
cd disasm
CA65=ca65 LD65=ld65 sh build.sh          # build/vigilante.pce        same as the original
CA65=ca65 LD65=ld65 sh build.sh fixed    # build/vigilante_fixed.pce  bug-fix version
```

Both commands check the SHA-256 of the result.

| | Original | Fixed |
|---|---|---|
| Size (bytes) | 393,216 | 393,216 |
| CRC32 | `e4124fe0` | `5913189a` |
| MD5 | `4333192a22a121772356d3821d445a69` | `e7a11ea9251de52c536c2217315e7308` |
| SHA-1 | `a43ddb6b9d70c7597788abd363b5df719b70bc46` | `64f20c992cfcb21ce959ed370cce72d6153b3296` |
| SHA-256 | `2581fae9ab10ca6da900c09c68594e632d394b9a1eb885f4cd01e0f1382a1cb6` | `5d03de5e83255d04015d61fe1fcc1601be2dc0dac16a4f86ee2a7b6e29f5417e` |

## Tested On

The original and the fixed version were compared in MesenCE with 24 automated runs each. All five bosses were beaten and stages 1 to 5 were completed in a row. Many of these runs kept health and time topped up. The fixed version has not been played through by a person or tested on real hardware.

## Files

Documents and source comments are in Korean.

| Path | Description |
|---|---|
| [`disasm/`](disasm/README.md) | Assembly source and build script |
| [`analysis/phase6/`](analysis/phase6/REPORT.md) | How the game works. Start here |
| [`analysis/phase5/`](analysis/phase5/REPORT.md) | Enemies and bosses: states, attacks, damage, spawn rules |
| [`analysis/phase3/`](analysis/phase3/REPORT.md) | Player states |
| [`analysis/phase8/`](analysis/phase8/REPORT.md) | Bug fixes and test results |
| [`phase1`](analysis/phase1/REPORT.md), [`phase2`](analysis/phase2/REPORT.md), [`phase4`](analysis/phase4/REPORT.md), [`phase7`](analysis/phase7/REPORT.md) | ROM layout, state tables, source generation, rare behaviour |
| `analysis/scripts/` | Source generator, extractors, emulator bot |
| `references/` | Notes on the HuC6280 and the emulator |

## Rights

All rights to the game belong to their respective owners. This is an unofficial fan project for research and preservation. Files under `references/raw/` and `analysis/third_party/` belong to their own projects and keep their own licenses.

---

## 한국어

**비공식 버그 수정판과 주석을 단 전체 소스**

PC엔진판 *비질란테*(아이렘, 1989)의 ROM 384KB 전체를 HuC6280 어셈블리 소스로 풀었습니다. 소스를 조립하면 원본과 바이트까지 같은 ROM이 나오고, 같은 소스로 원본의 버그 11건을 고친 판도 만들 수 있습니다.

### 고친 버그

| # | 대상 | 원본 | 수정판 |
|---|---|---|---|
| 1 | 1면 보스 | 연속 치기 뒤 96프레임 동안 굳는다 | 맞았으면 64, 빗나갔으면 16프레임 |
| 2 | 막대 적 | 서서 친 펀치 전용 비틀거림이 나오지 않는다 | 나온다 |
| 3 | 5면 보스 | 펀치가 엉뚱한 범위로 맞는다 | 주먹 위치로 맞는다 |
| 4 | 사슬·맨손 적 | 일부 공격 동작이 엉뚱한 범위를 읽는다 | 읽지 않는다 |
| 5 | 3면 보스 | 물러나지 못하고 제자리에서 연속으로 던진다 | 80px까지 물러났다가 다가와 던진다 |
| 6 | 5면 매달리기 | 오른쪽을 볼 때 좌우 키로 오를 수 없다 | 바라보는 쪽 키로 오른다 |
| 7 | 5면 매달리기 | 맞으면 피해 63이 매 프레임 반복된다 | 한 번만 들어간다 |
| 8 | 오토바이 | 점수를 그래픽 칩 상태값으로 고른다 | 관측된 값(10점)으로 고정 |
| 9 | 면 로드 | 저장된 것보다 많은 타일을 푼다 | 저장된 만큼만 푼다 |
| 10 | 권총 적 구역, 오토바이 | 다른 객체의 값을 읽거나 지운다 | 자기 값을 쓴다 |
| 11 | 올라오는 졸개 | 떨어질 때 속도가 무시된다 | 의도한 속도로 떨어진다 |

5·6·7·8번은 원래 의도를 확실히 알 수 없어 추정이 들어 있습니다. 3면 보스는 조금 쉬워지고 1면 보스는 조금 어려워집니다. 원인과 측정 결과는 [phase 8 보고서](analysis/phase8/REPORT.md)에 있습니다.

### 빌드

[cc65](https://cc65.github.io/)의 `ca65`와 `ld65`가 필요합니다(2.19에서 확인).

```sh
cd disasm
CA65=ca65 LD65=ld65 sh build.sh          # build/vigilante.pce        원본과 같은 ROM
CA65=ca65 LD65=ld65 sh build.sh fixed    # build/vigilante_fixed.pce  버그 수정판
```

두 명령 모두 결과의 SHA-256을 확인합니다.

| | 원본 | 수정판 |
|---|---|---|
| 크기(바이트) | 393,216 | 393,216 |
| CRC32 | `e4124fe0` | `5913189a` |
| MD5 | `4333192a22a121772356d3821d445a69` | `e7a11ea9251de52c536c2217315e7308` |
| SHA-1 | `a43ddb6b9d70c7597788abd363b5df719b70bc46` | `64f20c992cfcb21ce959ed370cce72d6153b3296` |
| SHA-256 | `2581fae9ab10ca6da900c09c68594e632d394b9a1eb885f4cd01e0f1382a1cb6` | `5d03de5e83255d04015d61fe1fcc1601be2dc0dac16a4f86ee2a7b6e29f5417e` |

### 분석으로 알아낸 것

| 규칙 | 값 |
|---|---|
| 플레이어 체력 | 112 (화면 막대 한 칸 = 8) |
| 제한 시간 | 99에서 시작해 120프레임마다 1 감소 |
| 추가 목숨 | 5,000점에서 한 번 |
| 졸개에게 잡혔을 때 | 좌·우·I·II를 새로 누른 프레임이 4번이면 탈출 |
| 보스에게 주는 피해 | 킥·펀치 4, 무기 2. 점프 킥은 1면 8, 5면 12, 나머지 4 |
| 피해가 큰 공격 | 오토바이 60, 총알 56, 칼 40, 폭발 40 |
| 3·4면 보스 | 서서 친 공격과 점프 공격의 절반을 막는다 |

등장하지 않는 적, 쓰이지 않는 음악과 음성, 개발용 모니터 프로그램도 ROM에 남아 있습니다. 점수, 판정 상자, 출현 규칙은 [phase 5](analysis/phase5/REPORT.md)와 [phase 6](analysis/phase6/REPORT.md) 보고서에 있습니다.

### 시험

MesenCE에서 원본과 수정판을 자동 조작으로 24번씩 돌려 비교했습니다. 5개 면 보스를 모두 격파했고 1면부터 5면까지 이어서 통과했습니다. 체력과 시간을 계속 채운 실행이 많습니다. 사람이 끝까지 플레이하거나 실기에서 시험하지는 않았습니다.

### 파일

| 경로 | 설명 |
|---|---|
| [`disasm/`](disasm/README.md) | 한글 주석을 단 어셈블리 소스와 빌드 스크립트 |
| [`analysis/phase6/`](analysis/phase6/REPORT.md) | 게임 전체 해석. 여기서 시작하세요 |
| [`analysis/phase5/`](analysis/phase5/REPORT.md) | 적과 보스의 상태, 공격, 피해, 출현 규칙 |
| [`analysis/phase3/`](analysis/phase3/REPORT.md) | 플레이어 동작 상태 |
| [`analysis/phase8/`](analysis/phase8/REPORT.md) | 버그 수정과 시험 결과 |
| [`phase1`](analysis/phase1/REPORT.md), [`phase2`](analysis/phase2/REPORT.md), [`phase4`](analysis/phase4/REPORT.md), [`phase7`](analysis/phase7/REPORT.md) | ROM 구조, 상태 표, 소스 생성, 드문 동작 |
| `analysis/scripts/` | 소스 생성기, 추출기, 에뮬레이터 봇 |
| `references/` | HuC6280과 에뮬레이터 자료 |

루틴과 변수의 이름은 분석하면서 붙인 것이고 원래 소스의 이름이 아닙니다. 확정하지 못한 해석에는 `[추정]`이라고 적었습니다.

### 권리

게임에 대한 모든 권리는 해당 권리자에게 있습니다. 연구와 보존을 위한 비공식 팬 프로젝트입니다. `references/raw/`와 `analysis/third_party/`의 파일은 각 프로젝트의 것이며 해당 라이선스를 따릅니다.
