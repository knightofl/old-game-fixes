# antxiko/Hinotori-disassembly (GitHub 저장소, 2차 자료)

조사일: 2026-12-21. 검색·추출: Tavily extract(저장소 트리·문서), 소스 파일은 `raw.githubusercontent.com`에서 격리된 임시 폴더로 받아 대조에만 사용(프로젝트에 원문을 두지 않음). 웹 내용은 신뢰하지 않는 데이터로 취급하고 우리 코드·바이트와 대조한 것만 근거로 썼다.
비교 결과는 `analysis/archive/`의 external-comparison-antxiko.md. 이전 조사는 `references/external-hinotori-disassembly.md`(사이트 두 쪽만 확인).

## 출처
- https://github.com/antxiko/Hinotori-disassembly (README, `docs/`, `src/`, `tools/`, `tests/`, `work/msx.sym`)
- 사이트: https://antxiko.github.io/Hinotori-disassembly/
- 원문 문서: `docs/CURIOSITIES.md`(발견·미해결 질문), `docs/UNDER-THE-HOOD.md`(재현 방법·구조), `docs/THE-GAME.md`, `docs/THE-MUSIC.md`, `docs/THE-PICTURES.md`. `docs/*.html` 중 `FINDINGS`·`OPEN-QUESTIONS` 등은 `CURIOSITIES.html`로 리다이렉트하는 빈 페이지다.
- `src/hinotori_pNN.asm`(뱅크별, 생성물), `src/pNN.notes`·`pNN.entries`·`pNN.nocode`, `src/semillas.txt`, `tools/ram.py`(RAM 이름 100개).
- 라이선스·법적 고지: 저장소에 `LICENSE`, `LEGAL-NOTICE.md`. ROM은 배포하지 않는다. 소스·문서를 이쪽 산출물에 복제하지 말고 사실만 요약해 출처를 적는다.

## 기술 정보
- 대상 덤프 SHA-256 `d4d443c18203f1a463b4d0b356a95c5dc578e24e47e5ea596c773b63ad20fba0`(131,072바이트). 우리 ROM `79bfdbbd…f05b3`과 다르다(다른 판).
- 그쪽 `.asm`을 Pasmo로 재조립하면 뱅크별 8,192바이트가 되고 16개를 이으면 `d4d443c1…`가 된다(우리가 확인).
- 주장 수치: 코드 32,229바이트·데이터 98,843바이트, 주석 40.4%, 루틴 1,944개, openMSX 대조(로고·타이틀·메뉴 0바이트 차이, 영역 0·1 타일 시트·팔레트 일치).
- 방법: 3뱅크 매핑 상태를 추적하는 전체 카트리지 추적기(`tools/bancos.py`), 노트 파일에서 생성. 디스패처 표 목록은 `p*.nocode`에 있다.
- openMSX 측정 항목(그쪽 주장, 우리가 재현하지 않음): 암호 효과(17개 중 15개 RAM 변화 확인), King Kong 2 부팅과 F4 저장 화면, 방별 보스 스프라이트 세트, PSG 프레임 비교(트랙 0x37·0x6A).
- 한계: 측정 덤프(`work/`)와 읽기 감시 결과는 저장소에 없다. `sin_lector`("openMSX 프로브가 읽지 않음") 표시는 검증할 수 없다.
- 다른 Konami 카트리지와의 코드 공유 표(41/57개와 공통 블록)가 `UNDER-THE-HOOD.md` 끝에 있다: https://antxiko.github.io/MSX-disassembly-database/THE-ROUTINES.html
