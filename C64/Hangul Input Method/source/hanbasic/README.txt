한글 베이직 64 시험판 0.3  (C64 BASIC 상주 한글 입출력)

어셈블:  64tass -C -a -B --cbm-prg -o hanbas.prg hanbas.asm
*.inc 는 tools/build.py 가 만든 표와 글꼴입니다. tools 의 스크립트에는 만든 환경의 경로가 들어 있습니다.

메모리:  $0400 화면 글자  $9800-$9FFF 표  $A000-$BFFF 글꼴(ROM 밑)  $C000-$CFFF 프로그램
         $D000-$DFFF 색/글자/글꼴(I/O 밑)  $E000-$FF3F 비트맵(ROM 밑)
문자 코드: KS X 1001 완성형(EUC-KR) 2,350자와 낱자
자판표: MR128_HANGUL390_V10 (원본 1988 Park.hy)   글꼴: 갈무리7, SIL OFL 1.1 / 영문은 C64 문자 ROM
