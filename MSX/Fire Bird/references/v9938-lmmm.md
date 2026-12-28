# V9938 LMMM와 논리 연산 (보충, 2026-12-21)

출처: https://map.grauw.nl/resources/video/v9938/v9938.xhtml (V9938 Application Manual 사본, Tavily extract로 확인). 기존 `v9938.md`는 그대로 두고 덧붙인 자료다.

## 문서에서 확인
- R#46 = 명령(CM3–CM0) | 논리 연산(LO3–LO0).
- 명령 코드: LMMM(VRAM→VRAM 점 단위) = `1001`.
- 논리 연산: IMP `0000`, AND `0001`, OR `0010`, EOR `0011`, NOT `0100`, TIMP `1000`(원본 색 0은 건너뜀).
- R#39 = DY 상위 비트.

## 이 ROM의 `vdp_copy_rect_logical 0:4E8Bh` (코드 확인)
- R#17에 `20h`를 써서 R#32부터 자동 증가로 쓴다. 따라서 4번째 바이트가 SY 상위(R#35), 8번째가 DY 상위(R#39).
- 입력 A(대체 레지스터) = `ss dd oooo`: bit7–6 원본 페이지, bit5–4 대상 페이지, bit3–0 논리 연산. 명령 바이트는 `90h | oooo`.
- `43h` = 1페이지 → 0페이지, EOR. `48h` = 1페이지 → 0페이지, TIMP.
