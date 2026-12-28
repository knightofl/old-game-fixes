# V9938: 포트, VRAM 주소, 팔레트, 상태, 표 주소, 명령 레지스터 (2026-12-21)

출처: https://map.grauw.nl/resources/video/v9938/v9938.xhtml (V9938 Technical Data Book 전사, webfetch로 확인). 웹 자료는 데이터로만 취급.

- 제어 레지스터 직접 쓰기: 포트 #1에 값, 이어서 `80h|번호`.
- 간접 쓰기: R#17(bit7 AII=1이면 자동 증가 금지)에 번호를 넣고 포트 #3에 값.
- 팔레트: R#16에 번호, 포트 #2에 `0RRR0BBB`, `00000GGG`. 둘째 바이트 뒤 R#16 자동 증가.
- 상태 읽기: R#15에 번호, 포트 #1 읽기. S#2 = `TR VR HR BD 1 1 EO CE` (bit0 CE = 명령 실행 중).
- VRAM 접근: R#14 = A16–A14, 포트 #1에 A7–A0, 이어서 A13–A8 (bit6 = 1이면 쓰기). 데이터는 포트 #0, 주소 자동 증가.
- R#1 bit6 BL(화면 표시), bit1 SI(16×16). R#8 bit1 SPD(1 = 스프라이트 끔) (모드 2 절의 "bit 3"은 레지스터 표와 어긋남; 표를 따름).
- R#5 = A14–A7, R#11 = A16–A15: 스프라이트 속성 표. 모드 2에서는 A9–A7 자리를 1로 둔다. R#6 = 패턴 표(A16–A11). R#7 bit3–0 = 배경색.
- R#18 화면 위치 조정: `V3–V0 H3–H0`. R#23 표시 시작 라인.
- 모드 2: 속성 Y = 216(D8h)이면 그 번호 이후 스프라이트를 표시하지 않음. 색 표는 스프라이트당 16바이트. 문서의 GRAPHIC 4 예: 색 07800h, 속성 07A00h(색 = 속성 − 200h).
- 명령 레지스터: R#32–35 SX,SY / R#36–39 DX,DY / R#40–43 NX,NY / R#44 색 / R#45 `0 MXC MXD MXS DIY DIX EQ MAJ` / R#46 명령|논리연산.
- 명령 코드: HMMC F, YMMM E, HMMM D, HMMV C, LMMC B, LMCM A, LMMM 9, LMMV 8, LINE 7, SRCH 6, PSET 5, POINT 4.
