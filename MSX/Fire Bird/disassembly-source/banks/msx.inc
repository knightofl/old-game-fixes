; =============================================================================================
; msx.inc - MSX BIOS 진입점, 시스템 변수, 매퍼 레지스터 (모든 뱅크 공용)
; 근거: references/msx-bios.md, references/msx-sysvars.md, references/msx-konami-mapper.md
; =============================================================================================

; ---- MSX 메인 ROM (BIOS)
VDP_DR:                          equ 0006h    ; VDP 읽기 포트 번호가 들어 있는 주소
VDP_DW:                          equ 0007h    ; VDP 쓰기 포트 번호가 들어 있는 주소
RDSLT:                           equ 000Ch    ; 다른 슬롯에서 1바이트 읽기 (A = 슬롯, HL = 주소 -> A)
ENASLT:                          equ 0024h    ; 페이지의 슬롯 전환 (A = 슬롯, H 상위 2비트 = 페이지)
WRTVDP:                          equ 0047h    ; VDP 레지스터 쓰기 (B = 값, C = 레지스터)
CHGMOD:                          equ 005Fh    ; 화면 모드 변경 (A = 모드)
WRTPSG:                          equ 0093h    ; PSG 레지스터 쓰기 (A = 레지스터, E = 값)
RDPSG:                           equ 0096h    ; PSG 레지스터 읽기 (A = 레지스터 -> A)
CHGET:                           equ 009Fh    ; 문자 1개 입력 대기 (-> A)
TAPION:                          equ 00E1h    ; 카세트 모터를 켜고 헤더 읽기 (실패하면 CF = 1)
TAPIN:                           equ 00E4h    ; 카세트에서 1바이트 읽기 (-> A, 실패하면 CF = 1)
TAPIOF:                          equ 00E7h    ; 카세트 읽기 끝
TAPOON:                          equ 00EAh    ; 카세트 모터를 켜고 헤더 쓰기 (A = 0 짧은 헤더)
TAPOUT:                          equ 00EDh    ; 카세트에 1바이트 쓰기 (A = 값, 실패하면 CF = 1)
TAPOOF:                          equ 00F0h    ; 카세트 쓰기 끝
RSLREG:                          equ 0138h    ; 기본 슬롯 레지스터 읽기 (-> A)
SNSMAT:                          equ 0141h    ; 키보드 행 읽기 (A = 행 -> A, 눌린 키의 비트 = 0)
KILBUF:                          equ 0156h    ; 키보드 버퍼 비우기

; ---- MSX 시스템 변수
CLIKSW:                          equ 0F3DBh   ; 키 클릭음 스위치
RG1SAV:                          equ 0F3E0h   ; VDP R#1에 쓴 값의 사본
BDRCLR:                          equ 0F3EBh   ; 테두리 색
EXPTBL:                          equ 0FCC1h   ; 슬롯별 확장 여부 (첫 바이트 = 메인 ROM의 슬롯)
KANAST:                          equ 0FCACh   ; 가나 입력 상태 (0 = 해제)
H_TIMI:                          equ 0FD9Fh   ; VBlank 인터럽트 훅 (5바이트)
RG8SAV:                          equ 0FFE7h   ; VDP R#8의 사본
RG23SAV:                         equ 0FFF6h   ; VDP R#23의 사본

; ---- Konami 매퍼 (SCC 없음): 이 주소에 뱅크 번호를 쓰면 8KB 창이 바뀐다
MAPPER_6000:                     equ 6000h
MAPPER_8000:                     equ 8000h
MAPPER_A000:                     equ 0A000h
