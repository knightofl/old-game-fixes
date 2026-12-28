# Double Dragon (Technos 1987, MAME `ddragon`) - 디스어셈블 소스와 PC엔진 이식

- `src/main`, `src/sound`, `src/sub`: 주석이 달린 소스 (생성물). 고칠 때는 `analysis/notes/<cpu>/*.notes`를 고친다.
- `python3 -I tools/gen.py main|sound|sub` 소스 생성, `python3 -I tools/build.py` 재조립 후 원본 ROM과 비교 (6개 모두 IDENTICAL).
- `tools/run_ghidra.sh CPU`: Ghidra 프로젝트(`ghidra/`) 재생성, `tools/iterate.sh`: 메인 CPU 뱅크 흐름과 표까지 반복.
- `tools/show.py main b0:41BF 4260`: 구간 보기. `tools/mame.sh`: 창 없는 MAME 실행.
- `references/`: 하드웨어 자료와 출처. `pce/PLAN.md`: PC엔진 이식 설계.
- CPU: 메인 6309(6809 명령만 사용), 스프라이트 HD63701, 사운드 6809. REA는 이 CPU들을 지원하지 않아 Ghidra를 직접 썼다(REA Evidence 없음).
- PC엔진 이식판 소스: `pce/src/` (주석 포함, `sh pce/src/build.sh`만으로 같은 롬이 나온다. 안내는 `pce/src/README.md`).
- PC엔진 이식판: `pce/README.md` (빌드, 조작, 원작과의 차이, 시험 방법). 결과물 `pce/build/ddragon.pce`.

- 버그가 고쳐진 PC엔진판: `fixed/pce/src/ddragon_fixed.pce`, 소스는 같은 폴더(`sh fixed/pce/src/build.sh`). 고친 아케이드 소스는 `fixed/src/`.
- **`docs/`: 원작 버그, 수정판에서 고친 점, PC엔진판의 차이를 정리한 문서.**

## 분석 자료
- `analysis/pseudocode/`: 전체 프로그램의 C 형태 의사코드 15개 파일. 검사는 `tools/pseudo_check.py`. `14_sound.c`, `15_sub_cpu.c`는 MAME 기록과 비교해 차이 0(`tools/sound_test.sh`).
- `analysis/BUGS.md`: 원작 버그 목록. `tools/bugfix.py`가 고친 ROM 세트를 `build_fix/`에 만든다(`src/`는 원본 그대로).
- `tools/gfx.py extract|build`: 그래픽 ROM을 PNG로 풀고 다시 묶는다(`assets/`, 형식은 `references/graphics.md`).
- `tools/relocate.py`, `tools/reloc_test.sh`: 코드와 데이터를 밀어서 다시 만든 ROM이 원본과 같게 도는지 확인한다. 소스를 고쳐도 되는지 보는 시험이다.
- `tools/density.py CPU`, `tools/coverage.py CPU`: 주석 비율과 실행 확인 비율.
