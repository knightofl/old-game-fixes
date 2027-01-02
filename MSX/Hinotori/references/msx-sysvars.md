# MSX 시스템 변수·BIOS 데이터 바이트 (bank00.asm에서 쓰는 이름)

조사일: 2026-12-20. 웹 자료는 신뢰하지 않는 데이터로 취급.

| 주소 | 이름 | 내용 | 출처 |
|---|---|---|---|
| 0006h | VDP.DR | Main-ROM 바이트: VDP 읽기 I/O 포트 번호 | https://www.msx.org/wiki/VDP_Status_Registers , https://www.msx.org/wiki/I/O_Ports_List |
| 0007h | VDP.DW | Main-ROM 바이트: VDP 쓰기 I/O 포트 번호 | 같음 |
| F3DBh | CLIKSW | 0이면 키 클릭 끔 | https://map.grauw.nl/resources/msxsystemvars.php |
| F3E0h | RG1SAV | VDP R1 사본 | 같음 |
| F3EBh | BDRCLR | 테두리 색 | 같음 |
| FCC1h | EXPTBL | 슬롯 확장 여부 (슬롯 0–3) | 같음 |
| FFE7h | RG8SAV | VDP R8 사본 | 같음 |
| FFF6h | RG23SAV | VDP R23 사본 (원문 표기 `RG23SA`) | 같음 |
| FD9Fh | H.TIMI | VBlank 훅 | https://www.msx.org/wiki/System_hooks (`msx-bios.md`) |
