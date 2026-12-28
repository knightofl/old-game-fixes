# Double Dragon (Arcade, 1987) — Reverse-Engineering Notes

**Game:** *Double Dragon* (Technos Japan, 1987)  
**MAME set:** `ddragon` — parent set, World set 1  
**Scope:** static analysis, annotated disassembly, bug research, and supporting tools.

This directory contains research material for the original arcade program. It is not a ROM distribution. Original game ROMs, ROM-derived binary assets, rebuilt ROM images, PC Engine binaries and implementation source, the generated `fixed/` build tree, captured gameplay data, and local Ghidra project databases are intentionally not included. The bug-fix behavior and PC Engine port design are documented in `docs/` and `pce/`.

## Contents

- `analysis/` — CPU/bank maps, analysis state and work log, Ghidra text exports, instruction listings, annotated analysis notes, bug-by-bug evidence, and C-like pseudocode.
- `src/` — generated, commented assembly/disassembly source for the main, sound, and sprite CPUs.
- `docs/` — readable Korean reports covering original-game bugs, the bug-fixed build, and differences in the PC Engine port.
- `references/` — hardware and graphics notes plus references to external technical sources. `mame_ddragon.h` retains its MAME BSD-3-Clause notice.
- `tools/` — scripts used to generate source, inspect coverage and control flow, validate rebuilds, and run tests.
- `pce/` — design and overview documents for the PC Engine port (documentation only; port source and binaries are not included here).

## Main findings recorded in the research

- The arcade program is divided among three CPUs: a 6309-compatible main CPU, an HD63701 sprite CPU, and a 6809 sound CPU.
- The main CPU uses a fixed ROM area and six populated 16 KB banks in the `$4000–$7FFF` window; banks 6 and 7 are not populated in the analyzed set.
- The commented source is generated from the analysis notes. The original six-ROM set was rebuilt and compared byte-for-byte with the source ROM files in the local work environment. The ROM files themselves are not part of this repository directory.
- The `analysis/BUGS.md` index and `analysis/bugs/` reports document observed defects, their evidence, and whether a correction was selected.

## Reproducing locally

The scripts expect a local MAME `ddragon` parent ROM set and the required tools. Place legally obtained ROM files in the expected local working directory (`roms/ddragon/`) before running ROM-dependent extraction or build checks. See `analysis/rom_map.json` for the ROM map and checksums.

Typical source-generation commands:

```sh
python3 -I tools/gen.py main
python3 -I tools/gen.py sound
python3 -I tools/gen.py sub
python3 -I tools/build.py
```

The final build/check command depends on the local ROM files being present. Analysis exports and notes can be read without them.

## Evidence conventions

The research distinguishes **OBSERVED**, **INFERRED**, and **UNKNOWN** conclusions. Address references distinguish the main CPU's fixed area and banked areas, and identify the sound CPU where relevant. See `analysis/STATE.md`, `analysis/ANNOTATE.md`, and `analysis/ANNOTATE2.md` for the detailed conventions and current research state.

## Language

The technical reports and most source comments are written in Korean. File names and code identifiers are preserved from the working project.

---

# 더블 드래곤 (아케이드, 1987) — 역공학 분석 기록

**게임:** *더블 드래곤* (테크노스 재팬, 1987)  
**MAME 세트:** `ddragon` — 부모 세트, 월드 세트 1  
**분석 범위:** 정적 분석, 주석이 추가된 디스어셈블리, 버그 조사 및 보조 도구.

이 디렉터리에는 원작 아케이드 프로그램에 대한 분석 자료가 들어 있습니다. ROM 배포물이 아닙니다. 원본 게임 ROM, ROM에서 추출한 바이너리 에셋, 재구성된 ROM 이미지, PC 엔진 바이너리와 구현 소스, 생성된 `fixed/` 빌드 디렉터리, 캡처한 게임플레이 데이터, 로컬 Ghidra 프로젝트 데이터베이스는 의도적으로 포함하지 않았습니다. 버그 수정 동작과 PC 엔진 이식 설계는 `docs/` 및 `pce/`에 문서로 정리되어 있습니다.

## 디렉터리 구성

- `analysis/` — CPU 및 뱅크 맵, 분석 상태와 작업 기록, Ghidra 텍스트 내보내기 파일, 명령어 목록, 주석이 포함된 분석 노트, 버그별 근거 자료 및 C 유사 의사코드.
- `src/` — 메인 CPU, 사운드 CPU, 스프라이트 CPU를 대상으로 생성한 주석 포함 어셈블리/디스어셈블리 소스.
- `docs/` — 원작의 버그, 버그 수정 빌드, PC 엔진 이식판과의 차이를 설명하는 한국어 보고서.
- `references/` — 하드웨어 및 그래픽 관련 노트와 외부 기술 자료 참조. `mame_ddragon.h`에는 MAME의 BSD-3-Clause 라이선스 고지가 유지되어 있습니다.
- `tools/` — 소스 생성, 커버리지 및 제어 흐름 검사, 재빌드 검증, 테스트 실행에 사용하는 스크립트.
- `pce/` — PC 엔진 이식판의 설계 및 개요 문서(문서만 포함하며, 이식판의 소스와 바이너리는 포함하지 않음).

## 분석에서 확인한 주요 내용

- 아케이드 프로그램은 세 개의 CPU로 나뉩니다. 6309 호환 메인 CPU, HD63701 스프라이트 CPU, 6809 사운드 CPU입니다.
- 메인 CPU는 고정 ROM 영역과 `$4000–$7FFF` 윈도에 배치된 16KB 뱅크 여섯 개를 사용합니다. 분석 대상 세트에는 뱅크 6과 7이 존재하지 않습니다.
- 주석이 포함된 소스는 분석 노트에서 생성됩니다. 로컬 작업 환경에서 원본 6개 ROM 세트를 재빌드한 뒤 소스 ROM 파일과 바이트 단위로 대조했습니다. ROM 파일 자체는 이 저장소 디렉터리에 포함되어 있지 않습니다.
- `analysis/BUGS.md` 색인과 `analysis/bugs/` 보고서에는 관찰된 결함, 그 근거, 수정 적용 여부가 정리되어 있습니다.

## 로컬 환경에서 재현하기

스크립트를 실행하려면 로컬 MAME `ddragon` 부모 ROM 세트와 필요한 도구가 있어야 합니다. ROM에 의존하는 추출 또는 빌드 검사를 실행하기 전에, 합법적으로 취득한 ROM 파일을 지정된 작업 디렉터리(`roms/ddragon/`)에 배치하십시오. ROM 구성과 체크섬은 `analysis/rom_map.json`을 참조하십시오.

일반적인 소스 생성 명령은 다음과 같습니다.

```sh
python3 -I tools/gen.py main
python3 -I tools/gen.py sound
python3 -I tools/gen.py sub
python3 -I tools/build.py
```

최종 빌드 및 검사 명령은 로컬 ROM 파일이 준비되어 있어야 실행할 수 있습니다. 분석 내보내기 파일과 노트는 ROM 없이도 읽을 수 있습니다.

## 분석 근거 표기 규칙

분석 결과는 **OBSERVED(관찰됨)**, **INFERRED(추론됨)**, **UNKNOWN(알 수 없음)**으로 구분합니다. 주소 참조는 메인 CPU의 고정 영역과 뱅크 영역을 구별하며, 필요한 경우 사운드 CPU의 주소임을 별도로 표시합니다. 자세한 표기 규칙과 현재 분석 상태는 `analysis/STATE.md`, `analysis/ANNOTATE.md`, `analysis/ANNOTATE2.md`를 참조하십시오.

## 언어

기술 보고서와 대부분의 소스 주석은 한국어로 작성되어 있습니다. 파일 이름과 코드 식별자는 작업 프로젝트에서 사용하던 형태를 유지합니다.
