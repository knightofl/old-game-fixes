# Fire Bird (火の鳥 鳳凰編) — MSX2

**ROM Reverse Engineering & Korean Translation Project**

A technical study and fan-translation project for Konami's 1987 MSX2 game *Fire Bird* (*Hi no Tori: Houou Hen*). The work documents the program structure and game data in the Japanese ROM, reconstructs the game's maps and data formats, and provides an unofficial Korean translation patch.

This is primarily a reverse-engineering and documentation project. The original game has not been broadly rebalanced or redesigned. Items listed in the bug catalogue are code-level findings; they should not all be read as player-visible bugs that have been reproduced in normal gameplay.

![Reconstructed world map](./analysis/images/stagemap.png)

## Project Highlights

- **Complete ROM survey:** 128 KiB, arranged as sixteen 8 KiB banks, using Konami's standard mapper (no SCC).
- **Program structure:** bank switching, interrupt handling, game-state flow, RAM layout and object processing.
- **Game data:** six stages, eighteen regular areas, six boss areas, map data, object placement tables, enemies, devices and items.
- **Graphics:** tile and sprite data formats, compression routines, palettes and map reconstruction.
- **Sound:** the PSG driver and its music/effect sequence formats.
- **Password system:** the 21-character save-password format and built-in keyword passwords.
- **Korean translation:** all eleven statue messages and four ending text pages, including the hidden ending message.
- **Verification:** static checks and openMSX comparisons are documented separately from interpretations that remain uncertain.

## Original ROM Identification

The analysis is based on this specific Japanese ROM dump. A matching hash is required when reproducing the analysis or applying the IPS patch.

| Item | Details |
|---|---|
| Game title | *火の鳥 鳳凰編* (*Hi no Tori: Houou Hen* / *Fire Bird*) |
| Platform | MSX2 |
| Developer / publisher | Konami |
| Cartridge code | RC747 |
| Year / region | 1987 / Japan |
| ROM size | 131,072 bytes (128 KiB) |
| Mapper | Konami, 16 × 8 KiB banks; no SCC |
| Baseline filename | `Hinotori - Houou Hen (Japan).rom` |
| SHA-256 | `79bfdbbd0e9e6a6e6d49389339e02789538724fab0b8790ae0c52314887f05b3` |
| SHA-1 | `d723f2eb1c887db5448fd56be5e7c57e60d88e63` |
| CRC-32 | `3AB5AE57` |

The bank-aware address notation used in the technical notes is `bank:CPU-address`. Labels and RAM names are descriptive names assigned during this analysis; they are not claimed to be original Konami symbols.

## Documentation

The detailed reports are currently written in Korean. The README provides an English overview; the linked reports preserve the detailed observations and address-level evidence.

| Document | Contents |
|---|---|
| [Game Structure Guide](./analysis/game-guide.md) | Stage and area structure, bosses, objects, items, weapons, messages, music and passwords |
| [Technical Notes](./analysis/technical-notes.md) | Mapper and memory layout, execution flow, map and graphics formats, sound driver, code findings, verification and open questions |
| [Korean Patch Notes](./korean-patch/README.md) | Translation scope, build requirements, implementation notes and test limitations |
| [Analysis Tools](./analysis/tools/) | Python utilities for password decoding/encoding, graphics extraction, spawn-table extraction and map rendering |

The reports distinguish static code observations, runtime checks, text decoded from the game, visual descriptions and hypotheses. A finding based only on static analysis is not presented as a runtime-confirmed behaviour.

## Korean Translation Patch

The unofficial Korean patch translates:

- Eleven messages displayed by the bird-shaped statues.
- Four ending text pages, including the hidden message.

The original English screens, title logo and kanji graphics are retained. The title remains *火の鳥 鳳凰編*. The protagonist's name, 我王, is rendered as **아왕**.

### Patch status

The IPS patch has been generated and tested locally, but a public GitHub Release has not yet been published. A download link will be added here when the release is available. The original ROM and the expanded patched ROM are not distributed by this project.

### Required base ROM

Apply the IPS patch only to the exact 128 KiB ROM identified above. Do not apply it to another regional or modified dump.

| Item | Details |
|---|---|
| Patch filename | `hinotori-kr.ips` |
| Patch size | 131,121 bytes |
| Patch SHA-256 | `646afcb80a1a6965506ecd951bb50466260cbb2054732cc6cf51d77b200770de` |
| Expected patched image size | 262,144 bytes (256 KiB) |
| Expected patched image SHA-256 | `3d011036beb60ca5de5a9866292f2599ea71e3bf203a91283abd815be64512b8` |

The patch expands the image to 256 KiB and uses a Konami mapper. In openMSX, the tested launch command is:

```sh
openmsx -machine Panasonic_FS-A1 -cart hinotori-kr.rom -romtype Konami
```

The expected output hash above is provided to verify a locally patched image. The full patched ROM is not included in this repository.

## Build Notes

The translation build script is `korean-patch/build.py`. Its documented build command is:

```sh
python3 -I build.py
```

Run the command from the `korean-patch/` directory. The build requires Python 3, `sjasmplus`, the matching original ROM and the project's banked assembly source tree. The source-build workflow is intended for the local analysis workspace; the public distribution artifact is the IPS patch, not a prebuilt full ROM. The full byte-reconstructable bank assembly and the IDA/Ghidra analysis databases are not included in the public distribution at this stage. The Galmuri7 font is by Lee Minseo and is distributed under the SIL Open Font License 1.1; retain the accompanying license when redistributing the font.

## Verification and Compatibility

| Check | Result |
|---|---|
| Original-ROM identity | SHA-256, SHA-1 and CRC-32 recorded above |
| Reassembly checks | The local reconstruction was assembled with sjasmplus 1.24.0, pasmo 0.5.3 and z80asm 1.8; each output matched the original 128 KiB ROM byte-for-byte |
| Instruction-boundary comparison | No disagreement was reported by the documented comparison check; see the technical notes for its scope and exceptions |
| Runtime environment | openMSX, Panasonic FS-A1 machine profile |
| Korean patch screens | Eleven statue messages and four ending pages checked; some messages were displayed by setting the game state rather than reaching every statue through normal play |
| State comparison | Demo, area traversal and message-window checks compared game state, area, scroll, coordinates and random state |

### Known limitations

- Real MSX hardware and emulators other than the documented openMSX setup have not been tested.
- The six companion-cartridge cases, including King Kong 2 and Q*bert, have not been tested in this project.
- Not every statue message was reached naturally during playtesting; some were checked by setting the relevant game state.
- Some data and routines remain unidentified. The reports mark uncertain interpretations as inferred or unknown.
- The 256 KiB translated image requires a compatible mapper configuration. A physical cartridge implementation would need suitable 256 KiB mapper support.
- Byte-for-byte reassembly validates the reconstructed bytes, not every semantic interpretation in the comments.

## References and Credits

- **Original game:** *火の鳥 鳳凰編* by Konami. All original game rights, trademarks and copyrighted material remain with their respective owners.
- **Font:** Galmuri7 by Lee Minseo, SIL Open Font License 1.1. See the font's accompanying license in the project materials.
- **Analysis and patch:** prepared for the Old Game Fixes project.

## Copyright and Disclaimer

This is an independent, unofficial fan project. It is not affiliated with, endorsed by, or associated with Konami or the original game's developers or rights holders.

The original ROM and the complete rebuilt game image are not included. The project is intended to distribute documentation and a patch that must be applied to a separately obtained, matching ROM. All original game titles, trademarks and copyrights belong to their respective owners.

---

# 한국어

# 불새 봉황편 (火の鳥 鳳凰編) — MSX2

**ROM 역공학 분석 및 한글 번역 프로젝트**

Konami가 1987년에 발매한 MSX2 게임 *불새 봉황편(火の鳥 鳳凰編)*의 일본판 ROM을 분석하고, 프로그램 구조와 게임 데이터를 문서화하며, 비공식 한글 번역 패치를 제작한 프로젝트입니다.

이 프로젝트의 중심은 역공학 분석과 기술 문서화입니다. 원작의 밸런스나 게임 구조를 전반적으로 변경한 것은 아닙니다. 버그 목록에 기록된 항목도 코드에서 발견한 문제 후보이며, 모두 일반적인 게임 플레이에서 재현된 문제라는 뜻은 아닙니다.

![복원한 세계 지도](./analysis/images/stagemap.png)

## 주요 분석 결과

- **ROM 전체 분석:** 128KiB, 8KiB 뱅크 16개, SCC가 없는 Konami 표준 매퍼.
- **프로그램 구조:** 뱅크 전환, 인터럽트 처리, 게임 상태 흐름, RAM 배치, 객체 처리.
- **게임 데이터:** 스테이지 6개, 일반 구역 18개, 보스 구역 6개, 맵 데이터, 객체 배치표, 적·장치·아이템.
- **그래픽:** 타일 및 스프라이트 데이터 형식, 압축 해제 루틴, 팔레트, 맵 복원.
- **사운드:** PSG 드라이버와 음악·효과음 시퀀스 형식.
- **암호 체계:** 21글자 암호의 인코딩 및 디코딩, 내장 키워드 암호.
- **한글 번역:** 새 조각상 메시지 11개와 엔딩 텍스트 4쪽(숨은 메시지 포함).
- **검증:** 정적 분석 결과와 openMSX 실행 검증을 구분하고, 아직 불확실한 해석은 별도로 표시.

## 원본 ROM 식별 정보

분석 기준은 다음 일본판 ROM 덤프입니다. 분석을 재현하거나 IPS 패치를 적용하려면 해시가 일치하는 파일을 사용해야 합니다.

| 항목 | 내용 |
|---|---|
| 게임 제목 | *火の鳥 鳳凰編* (*Hinotori: Houou Hen* / *Fire Bird*) |
| 플랫폼 | MSX2 |
| 제작사 | Konami |
| 카트리지 코드 | RC747 |
| 발매 연도 / 지역 | 1987년 / 일본 |
| ROM 크기 | 131,072바이트 (128KiB) |
| 매퍼 | Konami, 8KiB 뱅크 16개, SCC 없음 |
| 기준 파일명 | `Hinotori - Houou Hen (Japan).rom` |
| SHA-256 | `79bfdbbd0e9e6a6e6d49389339e02789538724fab0b8790ae0c52314887f05b3` |
| SHA-1 | `d723f2eb1c887db5448fd56be5e7c57e60d88e63` |
| CRC-32 | `3AB5AE57` |

기술 문서의 주소 표기는 `뱅크:CPU 주소` 형식입니다. 라벨과 RAM 이름은 분석 과정에서 붙인 설명용 이름이며, Konami가 사용한 원래 심볼이라고 주장하지 않습니다.

## 분석 문서

세부 분석 보고서는 현재 한국어로 작성되어 있습니다. 아래 문서는 코드 주소와 관찰 근거를 최대한 보존한 상세 자료입니다.

| 문서 | 내용 |
|---|---|
| [게임 구조 설명서](./analysis/game-guide.md) | 스테이지·구역 구조, 보스, 객체, 아이템, 무기, 메시지, 음악, 암호 |
| [기술 노트](./analysis/technical-notes.md) | 매퍼와 메모리, 실행 흐름, 맵·그래픽 형식, 사운드 드라이버, 코드 분석, 검증 및 미확인 사항 |
| [한글 패치 안내](./korean-patch/README.md) | 번역 범위, 빌드 조건, 구현 방식 및 테스트 한계 |
| [분석 도구](./analysis/tools/) | 암호 디코딩·인코딩, 그래픽 추출, 출현 배치표 추출, 맵 렌더링용 Python 도구 |

문서에서는 정적 코드 관찰, 실행 확인, 게임 내 문자 해독, 그림의 외형 묘사, 추정을 구분합니다. 정적 분석만으로 확인한 동작을 실행으로 검증한 것처럼 서술하지 않습니다.

## 한글 번역 패치

비공식 한글 패치의 번역 범위는 다음과 같습니다.

- 새 조각상 메시지 11개.
- 숨겨진 메시지를 포함한 엔딩 텍스트 4쪽.

원래 영어로 표시되는 화면, 타이틀 로고, 그림으로 된 한자는 그대로 두었습니다. 게임 제목도 원문 *火の鳥 鳳凰編*을 유지합니다. 주인공 이름 我王은 한국 한자음에 따라 **아왕**으로 표기했습니다.

### 패치 공개 상태

IPS 패치 파일은 생성과 로컬 검증을 마쳤지만, 아직 GitHub Release로 공개하지 않았습니다. 배포가 시작되면 이곳에 다운로드 링크를 추가할 예정입니다. 원본 ROM과 확장된 패치 완료 ROM은 저장소에 포함하지 않습니다.

### 적용 대상 원본 ROM

IPS 패치는 위에서 식별한 정확한 128KiB ROM에만 적용해야 합니다. 다른 지역판이나 수정된 덤프에는 적용하지 마세요.

| 항목 | 내용 |
|---|---|
| 패치 파일명 | `hinotori-kr.ips` |
| 패치 크기 | 131,121바이트 |
| 패치 SHA-256 | `646afcb80a1a6965506ecd951bb50466260cbb2054732cc6cf51d77b200770de` |
| 패치 후 이미지 크기 | 262,144바이트 (256KiB) |
| 패치 후 이미지 SHA-256 | `3d011036beb60ca5de5a9866292f2599ea71e3bf203a91283abd815be64512b8` |

패치 결과는 256KiB로 확장되며 Konami 매퍼를 사용합니다. openMSX에서 확인한 실행 명령은 다음과 같습니다.

```sh
openmsx -machine Panasonic_FS-A1 -cart hinotori-kr.rom -romtype Konami
```

위 결과 해시는 패치가 올바르게 적용되었는지 확인하기 위한 값입니다. 패치가 적용된 전체 ROM은 저장소에 포함하지 않습니다.

## 빌드 안내

번역 빌드 스크립트는 `korean-patch/build.py`입니다. 문서에 기록된 빌드 명령은 다음과 같습니다.

```sh
python3 -I build.py
```

명령은 `korean-patch/` 디렉터리에서 실행합니다. 빌드에는 Python 3, `sjasmplus`, 일치하는 원본 ROM, 프로젝트의 뱅크별 어셈블리 소스 트리가 필요합니다. 소스 빌드는 로컬 분석 작업 공간을 위한 것이며, 공개 배포물은 완성된 전체 ROM이 아니라 IPS 패치입니다. 바이트 단위로 원본을 재구성할 수 있는 전체 뱅크 어셈블리 소스와 IDA/Ghidra 분석 데이터베이스는 현재 공개 배포에 포함하지 않습니다. 글꼴 Galmuri7은 이민서가 제작했으며 SIL Open Font License 1.1로 배포됩니다. 글꼴을 재배포할 때는 동봉된 라이선스를 함께 유지해야 합니다.

## 검증 및 호환성

| 검사 | 결과 |
|---|---|
| 원본 ROM 식별 | 위 SHA-256, SHA-1, CRC-32 기록 |
| 재조립 검증 | 로컬 복원본을 sjasmplus 1.24.0, pasmo 0.5.3, z80asm 1.8로 각각 조립했으며, 세 결과 모두 원본 128KiB와 바이트 단위로 일치 |
| 명령 경계 비교 | 기록된 비교 검사에서 불일치가 보고되지 않음. 검사 범위와 예외는 기술 노트 참조 |
| 실행 환경 | openMSX, Panasonic FS-A1 머신 프로필 |
| 한글 패치 화면 | 조각상 메시지 11개와 엔딩 텍스트 4쪽 확인. 일부 메시지는 정상 플레이로 조각상을 찾아간 것이 아니라 게임 상태를 지정해 표시 |
| 상태 비교 | 데모, 구역 이동, 메시지 창 검사에서 게임 상태·구역·스크롤·좌표·난수 상태 비교 |

### 알려진 한계

- 실제 MSX 하드웨어와 문서에 기록된 openMSX 이외의 에뮬레이터에서는 테스트하지 않았습니다.
- King Kong 2, Q*bert 등 동반 카트리지 조합은 이 프로젝트에서 테스트하지 않았습니다.
- 모든 조각상 메시지를 정상적인 플레이 경로로 확인한 것은 아닙니다. 일부는 관련 게임 상태를 지정해 확인했습니다.
- 용도를 확인하지 못한 자료와 루틴이 남아 있습니다. 불확실한 해석은 문서에서 추정 또는 미확인으로 표시합니다.
- 256KiB 번역판은 호환되는 매퍼 설정이 필요합니다. 실물 카트리지로 구현하려면 256KiB를 지원하는 적절한 매퍼가 필요합니다.
- 바이트 단위 재조립 일치는 복원된 바이트를 검증하는 것이지, 모든 주석과 의미 해석이 옳다는 것을 증명하지는 않습니다.

## 참고 자료 및 크레딧

- **원작:** Konami의 *火の鳥 鳳凰編*. 원작 게임의 권리와 상표, 저작물은 각 권리자에게 있습니다.
- **글꼴:** 이민서 제작 Galmuri7, SIL Open Font License 1.1. 프로젝트 자료에 동봉된 라이선스를 참조하세요.
- **분석 및 패치:** Old Game Fixes 프로젝트 작업물.

## 저작권 및 면책 안내

본 프로젝트는 독립적으로 제작한 비공식 팬 프로젝트이며, Konami 또는 원작 개발자·권리자와 제휴하거나 공식적으로 승인받은 프로젝트가 아닙니다.

원본 ROM과 패치가 적용된 전체 게임 이미지는 포함하지 않습니다. 이 프로젝트는 분석 문서와 별도로 확보한 호환 원본 ROM에 적용해야 하는 패치를 배포하기 위한 것입니다. 원작 게임의 명칭, 상표 및 저작권은 각 권리자에게 귀속됩니다.
