C64 한글 편집기 시험판 0.7 (두벌식 + 세벌식 390)

어셈블:  64tass -D LAYOUT=0 -C -a -B --cbm-prg -o hanedit.prg hanedit.asm
          LAYOUT=0 세벌식 390으로 시작, LAYOUT=128 두벌식으로 시작
디스크:  c1541 -format "hangul64,h6" d64 HANGUL64.d64 -write hanedit.prg hangul64

gen.inc, ks.inc, *.bin 은 tools/build.py 가 만든 표와 글꼴입니다.
tools 의 스크립트에는 만든 환경의 경로가 들어 있어, 다시 돌리려면 경로를 고쳐야 합니다.
자판표와 조합표: MR128_HANGUL390_V10 (원본 1988 Park.hy)
글꼴: 갈무리9(한글) 갈무리Mono9(영문) 갈무리7(상태줄), SIL OFL 1.1
