;==============================================================================
; 엘리베이터 액션 (Elevator Action, 타이토 1983) 사운드 Z80 프로그램
; ROM: ba3__09.2732.ic70, ba3__10.2732.ic71 (0000h~1FFFh, 8KB)
;
; 조립: pasmo --bin elevator_sound.asm sound.bin
;
; 하는 일
;   - 본체가 명령을 쓰면 NMI(66h)가 대기열에 넣고, 타이머 인터럽트(38h)가 꺼내 실행한다.
;   - 효과음 채널 셋은 소리 칩 1, 2, 3번에 하나씩 묶여 있다. 드라이버는 본체의 음악 드라이버와 같은 코드다.
;   - 주 반복은 디지털 채널만 돌본다. 파형을 CPU 가 직접 소리 칩의 포트로 내보낸다.
;   - 배경음악은 여기 없다. 본체가 0번 소리 칩으로 직접 연주한다.
;
; 소리 자료의 꼴
;   명령 표 > 곡 머리(우선순위, 반복, 마디 수) > 마디(음표 주소, 음색 변화 주소, 반복)
;   음표 한 줄: 길이 + 80h, 이어서 (종류와 레지스터, 값...). 80h 하나만 있으면 마디의 끝.
;   오른쪽에 풀어 쓴 음 이름은 소리 칩 클럭 1.5MHz 로 계산한 것이다(라4 = 440Hz).
;==============================================================================

;------------------------------------------------------------------------------
; 작업 램 (4000h~43FFh)
;------------------------------------------------------------------------------
dig              equ 4000h        ; 디지털 채널 구조체(파형을 직접 재생하는 채널. DIG_ 필드 참고)
dig_seg          equ 400ch        ; 재생 중인 구간의 자료 복사본
dig_seg1         equ 400dh        ; 구간 자료의 두 번째 바이트(표본 사이의 간격 또는 파형 주소)
dig_seg2         equ 400eh        ; 구간 자료의 세 번째 바이트
dig_seg5         equ 4011h        ; 구간 자료의 여섯 번째 바이트
ch1              equ 4020h        ; 효과음 채널 1(1번 소리 칩, SND_ 필드 참고)
ch2              equ 4080h        ; 효과음 채널 2(2번 소리 칩)
ch3              equ 40e0h        ; 효과음 채널 3(3번 소리 칩)
q_head           equ 4140h        ; 명령 대기열의 쓰는 위치
q_tail           equ 4141h        ; 명령 대기열의 읽는 위치
q_buf            equ 4142h        ; 명령 대기열 16칸
seq_left         equ 4152h        ; 묶음 명령에서 남은 개수
seq_ptr          equ 4153h        ; 묶음 명령의 다음 번호 주소
snd_ch_left      equ 4155h        ; 남은 채널 수
snd_ff           equ 4156h        ; 명령 FFh 가 왔다는 표시(읽는 곳이 없다)
snd_reg_no       equ 4157h        ; 처리 중인 레지스터 번호
snd_ch_ptr       equ 4158h        ; 처리 중인 채널 구조체 주소
snd_mark_lo      equ 415ah        ; 이번 틱에 바뀐 레지스터 비트(0~7)
snd_mark_hi      equ 415bh        ; 이번 틱에 바뀐 레지스터 비트(8~15)
stack_top        equ 4400h        ; 스택의 처음 자리(램의 끝)

;------------------------------------------------------------------------------
; 소리 칩과 명령 창구
;------------------------------------------------------------------------------
AY1_ADDR         equ 4800h        ; 1번 소리 칩의 레지스터 번호. 포트 A 는 파형 출력, 포트 B 는 그 소리의 크기
AY1_DATA         equ 4801h        ; 1번 소리 칩의 자료
AY2_ADDR         equ 4802h        ; 2번 소리 칩의 레지스터 번호. 포트 A 의 위 4비트를 본체가 읽을 수 있다
AY2_DATA         equ 4803h        ; 2번 소리 칩의 자료
AY3_ADDR         equ 4804h        ; 3번 소리 칩의 레지스터 번호. 포트 B 비트0 = 1 이면 이 CPU 로 오는 NMI 를 막는다
AY3_DATA         equ 4805h        ; 3번 소리 칩의 자료
CMD_IN           equ 5000h        ; 본체가 보낸 명령
CMD_CLR          equ 5001h        ; 쓰면 명령이 왔다는 표시를 지운다

;------------------------------------------------------------------------------
; 개발용 롬 (실제 기판에는 없다)
;------------------------------------------------------------------------------
dbg_rom          equ 0e000h       ; 개발용 롬이 꽂히던 자리. 첫 바이트가 C3h(JP)면 있는 것으로 본다
dbg_getkey       equ 0e009h       ; 개발용 롬: 글자 하나 받기(추측)
dbg_putc         equ 0e00ch       ; 개발용 롬: 글자 하나 내보내기(추측)
dbg_keyhit       equ 0e00fh       ; 개발용 롬: 글자가 왔는지 보기(추측)
dbg_puthex       equ 0e02dh       ; 개발용 롬: 두 자리 숫자 내보내기(추측)

;------------------------------------------------------------------------------
; 디지털 채널 구조체(4000h). 32바이트
;------------------------------------------------------------------------------
DIG_FLAGS        equ 00h          ; 비트0 새 소리, 비트1 재생 중, 비트5 세기 변화를 인터럽트가 맡음
DIG_HDRLO        equ 01h          ; 소리 머리 주소(아래)
DIG_HDRHI        equ 02h          ; 소리 머리 주소(위)
DIG_PRIO         equ 03h          ; 방식(위 3비트)과 우선순위(아래 5비트)
DIG_REPEAT       equ 04h          ; 전체 반복 횟수(FF 무한)
DIG_NSEG         equ 05h          ; 구간 수
DIG_PTRLO        equ 06h          ; 구간 표 주소(아래)
DIG_PTRHI        equ 07h          ; 구간 표 주소(위)
DIG_GAP          equ 08h          ; 표본 사이의 기본 간격 또는 변화 간격
DIG_SEGLEN       equ 09h          ; 방식별 구간 자료의 길이
DIG_ENVT         equ 0ah          ; 다음 변화까지 남은 틱
DIG_SEGLEFT      equ 0bh          ; 남은 구간 수
DIG_S0           equ 0ch          ; 구간 자료 0: 표본 수
DIG_S1           equ 0dh          ; 구간 자료 1: 간격
DIG_S2           equ 0eh          ; 구간 자료 2: 되풀이 수
DIG_S3           equ 0fh          ; 구간 자료 3: 간격 변화
DIG_S4           equ 10h          ; 구간 자료 4: 파형 주소(아래)
DIG_S5           equ 11h          ; 구간 자료 5: 파형 주소(위)
DIG_S6           equ 12h          ; 구간 자료 6: 세기
DIG_S7           equ 13h          ; 구간 자료 7: 세기 변화
DIG_S8           equ 14h          ; 구간 자료 8
DIG_S9           equ 15h          ; 구간 자료 9

;------------------------------------------------------------------------------
; 효과음 채널 구조체(4020h, 4080h, 40E0h). 96바이트
;------------------------------------------------------------------------------
SND_FLAGS        equ 00h          ; 비트0 새 곡, 비트1 연주 중
SND_HDRLO        equ 01h          ; 곡 머리 주소(아래)
SND_HDRHI        equ 02h          ; 곡 머리 주소(위)
SND_PRIO         equ 03h          ; 우선순위
SND_REPEAT       equ 04h          ; 전체 반복 횟수(FF 무한)
SND_NSEG         equ 05h          ; 마디 수
SND_PTRLO        equ 06h          ; 읽는 위치(아래)
SND_PTRHI        equ 07h          ; 읽는 위치(위)
SND_FXLO         equ 08h          ; 음색 변화 표 주소(아래)
SND_FXHI         equ 09h          ; 음색 변화 표 주소(위)
SND_SEGREP       equ 0ah          ; 마디 반복 횟수
SND_WAIT         equ 0bh          ; 다음 줄까지 남은 시간
SND_SEGLEFT      equ 0ch          ; 남은 마디 수
SND_DIRTYLO      equ 0dh          ; 바뀐 AY 레지스터 0~7
SND_DIRTYHI      equ 0eh          ; 바뀐 AY 레지스터 8~15
SND_REG          equ 0fh          ; AY 레지스터 값 16개
SND_REGHI        equ 10h          ; 바로 다음 AY 레지스터 값
SND_REG7         equ 16h          ; AY 7번(믹서) 값
SND_SLIDE        equ 1fh          ; 레지스터별 미끄러짐 상태(4바이트씩)
SND_FXSTATE      equ 43h          ; 음색 변화 상태(2바이트씩)

;------------------------------------------------------------------------------
; 레지스터의 미끄러짐 상태. 4바이트
;------------------------------------------------------------------------------
SLD_STATE        equ 00h          ; 미끄러짐 상태(비트7 16비트 값, 비트6 켜짐, 비트5 표를 읽음, 비트4 증가, 비트0~3 남은 틱)
SLD_RATE         equ 01h          ; 빠르기(위 4비트 = 틱 간격, 아래 4비트 = 크기)
SLD_TABLO        equ 02h          ; 표를 읽는 위치(아래)
SLD_TABHI        equ 03h          ; 표를 읽는 위치(위)

;------------------------------------------------------------------------------
; 음색 변화 표의 한 칸(롬). 4바이트
;------------------------------------------------------------------------------
SFX_TYPE         equ 00h          ; 종류(비트4~6)와 AY 레지스터(비트0~3). 비트7 은 16비트 값
SFX_RATE         equ 01h          ; 빠르기(위 4비트 = 틱 간격, 아래 4비트 = 크기)
SFX_MAX          equ 02h          ; 올라갈 한도 또는 표 주소(아래)
SFX_MIN          equ 03h          ; 내려갈 한도 또는 표 주소(위)

;------------------------------------------------------------------------------
; 음색 변화의 진행 상태. 2바이트
;------------------------------------------------------------------------------
FXS_STATE        equ 00h          ; 상태(비트6 올라가는 중, 비트5 음수, 비트0~3 남은 틱)
FXS_PHASE        equ 01h          ; 지금까지 더한 양 또는 표의 위치

        org 0

;==============================================================================
; 시작과 인터럽트
;==============================================================================

;------------------------------------------------------------------------------
; 전원이 들어오면 여기부터
;   쓰는 곳: dbg_check
reset:
        nop                                 ; 0000
        nop                                 ; 0001
        nop                                 ; 0002
        jp init                             ; 0003  처음 한 번: 램과 소리 칩을 지운다

;------------------------------------------------------------------------------
; 빈 자리
pad_06:
        ds 50,00h                           ; 0006

;------------------------------------------------------------------------------
; 타이머 인터럽트. 소리를 한 틱 진행시킨다
irq:
        push af                             ; 0038
        push bc                             ; 0039
        push de                             ; 003A
        push hl                             ; 003B
        push ix                             ; 003C
        push iy                             ; 003E
        call dbg_check                      ; 0040  개발용 롬이 있으면 다시 시작 명령을 본다
        call snd_ay_all                     ; 0043  지난 틱에 바뀐 값을 소리 칩에 내보낸다
        call cmd_fetch                      ; 0046  새 명령을 채널에 건다
        call snd_channels                   ; 0049  효과음 세 채널의 다음 값을 계산한다
        call dig_env                        ; 004C  디지털 채널의 세기 변화
        pop iy                              ; 004F
        pop ix                              ; 0051
        pop hl                              ; 0053
        pop de                              ; 0054
        pop bc                              ; 0055
        pop af                              ; 0056
        ei                                  ; 0057
        ret                                 ; 0058

;------------------------------------------------------------------------------
; 빈 자리. 첫 바이트의 CA 는 개발 중의 찌꺼기로 보인다(추측)
pad_59:
        db 0cah,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h ; 0059

;------------------------------------------------------------------------------
; 본체가 명령을 보내면 걸린다. 명령을 대기열에 넣는다
nmi:
        push hl                             ; 0066
        ld hl,010fh                         ; 0067  처리하는 동안 새 NMI 를 막는다
        ld (AY3_ADDR),hl                    ; 006A  3번 소리 칩의 레지스터 번호
        push af                             ; 006D
        push bc                             ; 006E
        ld a,(CMD_IN)                       ; 006F  본체가 보낸 명령
        ld b,a                              ; 0072
        ; [개발용] E000h 에 롬이 꽂혀 있으면 받은 명령을 16진수로 찍는다
        ld a,(dbg_rom)                      ; 0073  개발용 롬이 꽂히던 자리
        cp 0c3h                             ; 0076
        jr nz,L_0083                        ; 0078
        ld a,b                              ; 007A
        call dbg_puthex                     ; 007B
        ld c,20h                            ; 007E  빈칸 하나
        call dbg_putc                       ; 0080
L_0083:
        ld a,(q_tail)                       ; 0083  명령 대기열의 읽는 위치
        ld c,a                              ; 0086
        ld a,(q_head)                       ; 0087  명령 대기열의 쓰는 위치
        inc a                               ; 008A
        and 0fh                             ; 008B
        cp c                                ; 008D
        jr nz,L_0091                        ; 008E
        inc c                               ; 0090  가득 차면 가장 오래된 것을 버린다
L_0091:
        ld l,a                              ; 0091
        ld h,00h                            ; 0092
        ld (q_head),a                       ; 0094
        ld a,c                              ; 0097
        and 0fh                             ; 0098
        ld (q_tail),a                       ; 009A  명령 대기열의 읽는 위치
        ld a,b                              ; 009D
        ld bc,q_buf                         ; 009E  명령 대기열 16칸
        add hl,bc                           ; 00A1
        ld (hl),a                           ; 00A2
        ld hl,000fh                         ; 00A3
        ld (AY3_ADDR),hl                    ; 00A6  3번 소리 칩의 레지스터 번호
        pop bc                              ; 00A9
        pop af                              ; 00AA
        pop hl                              ; 00AB
        retn                                ; 00AC

;------------------------------------------------------------------------------
; 빈 자리
pad_ae:
        ds 82,00h                           ; 00AE

; 처음 한 번: 램과 소리 칩을 지운다
init:
        ld (CMD_CLR),a                      ; 0100  와 있던 명령의 표시를 지우고
        ld a,(CMD_IN)                       ; 0103  한 번 읽어 버린다
        ld hl,010fh                         ; 0106
        ld (AY3_ADDR),hl                    ; 0109  3번 소리 칩의 레지스터 번호
        ld hl,0ff07h                        ; 010C  믹서를 모두 끈다
        ld (AY3_ADDR),hl                    ; 010F
        di                                  ; 0112
        im 1                                ; 0113
        ld sp,stack_top                     ; 0115  스택의 처음 자리
        ld hl,dig                           ; 0118  디지털 채널 구조체
        ld bc,stack_top                     ; 011B
        ld a,b                              ; 011E

; 4000h~43FFh 를 0 으로
init_ram:
        ld (hl),00h                         ; 011F
        inc hl                              ; 0121
        cp h                                ; 0122
        jr nz,init_ram                      ; 0123
        ld ix,ch1                           ; 0125  효과음 채널 1
        ld a,03h                            ; 0129
        ld de,0060h                         ; 012B

; 채널 셋: 레지스터는 믹서만 바꾼 것으로, 믹서 값은 FFh(끔)
init_ch:
        ld (ix+SND_DIRTYHI),3fh             ; 012E  바뀐 AY 레지스터 8~15
        ld (ix+SND_DIRTYLO),0ffh            ; 0132  바뀐 AY 레지스터 0~7
        ld (ix+SND_REG7),0ffh               ; 0136  AY 7번 값
        add ix,de                           ; 013A
        dec a                               ; 013C
        jr nz,init_ch                       ; 013D
        ld hl,0ff07h                        ; 013F
        ld (AY1_ADDR),hl                    ; 0142  1번 소리 칩의 레지스터 번호
        ld (AY2_ADDR),hl                    ; 0145  2번 소리 칩의 레지스터 번호
        ld hl,800eh                         ; 0148  파형 출력은 가운데 값 80h
        ld (AY1_ADDR),hl                    ; 014B
        ld hl,0ff0fh                        ; 014E  파형 소리의 세기는 가장 크게
        ld (AY1_ADDR),hl                    ; 0151
        ld hl,000eh                         ; 0154
        ld (AY2_ADDR),hl                    ; 0157
        ld (AY3_ADDR),hl                    ; 015A  3번 소리 칩의 레지스터 번호
        inc l                               ; 015D
        ld (AY2_ADDR),hl                    ; 015E
        ld (AY3_ADDR),hl                    ; 0161

; 디지털 채널만 여기서 돌본다. 파형을 CPU 가 한 칸씩 내보내야 하기 때문이다
main_loop:
        ei                                  ; 0164
        ld ix,dig                           ; 0165  디지털 채널 구조체
        bit 0,(ix+DIG_FLAGS)                ; 0169  "새 소리" 인가
        jp z,dm_done                        ; 016D  새 소리가 없다
        res 0,(ix+DIG_FLAGS)                ; 0170  "새 소리" 표시를 지움
        res 5,(ix+DIG_FLAGS)                ; 0174  "변화를 인터럽트가 맡음" 표시를 지움
        set 1,(ix+DIG_FLAGS)                ; 0178  "재생 중" 표시
        ld l,(ix+DIG_HDRLO)                 ; 017C  소리 머리 주소
        ld h,(ix+DIG_HDRHI)                 ; 017F
        ld de,4003h                         ; 0182  머리 6바이트를 복사한다
        ld bc,0006h                         ; 0185
        ldir                                ; 0188
        ld hl,tbl_dig_len                   ; 018A  방식마다 구간 자료의 길이가 다르다
        call dig_mode_word                  ; 018D  방식 번호로 표에서 16비트 값을 꺼낸다
        ld (ix+DIG_SEGLEN),c                ; 0190
        ld de,dig_seg                       ; 0193  재생 중인 구간의 자료 복사본
        ld l,(ix+DIG_PTRLO)                 ; 0196  구간 표 주소
        ld h,(ix+DIG_PTRHI)                 ; 0199
        ldir                                ; 019C  첫 구간을 복사한다
        ld hl,tbl_dig_mode                  ; 019E  방식별 처리 주소
        call dig_mode_word                  ; 01A1
        push bc                             ; 01A4
        pop iy                              ; 01A5
        jp (iy)                             ; 01A7  방식별 처리로

;------------------------------------------------------------------------------
; 방식 0
dm0:
        call dig_wave                       ; 01A9  방식 0: 파형표를 되풀이해서 재생한다
        jr dm_done                          ; 01AC  다시 처음으로

;------------------------------------------------------------------------------
; 방식 1
dm1:
        call dig_pulse                      ; 01AE  [안 쓰임] 방식 1: 표본마다 앞부분만 내보내고 나머지는 가운데 값으로 둔다
        jr dm_done                          ; 01B1  다시 처음으로

;------------------------------------------------------------------------------
; 방식 2
dm2:
        call dig_stop                       ; 01B3  방식 3: 소리를 멈춘다
        jr dm_done                          ; 01B6  다시 처음으로

;------------------------------------------------------------------------------
; 방식 3
dm3:
        call dig_fast                       ; 01B8  [안 쓰임] 방식 2: 긴 표본을 기다리지 않고 그대로 내보낸다
        jr dm_done                          ; 01BB  다시 처음으로

;------------------------------------------------------------------------------
; 방식 4
dm4:
        call dig_noise_init                 ; 01BD  [안 쓰임] 잡음 방식 셋이 함께 쓰는 준비
        call dig_noise_a                    ; 01C0  [안 쓰임] 방식 4: 높낮이만 뒤집는 파형을 난수 간격으로 내보낸다
        jr dm_done                          ; 01C3  다시 처음으로

;------------------------------------------------------------------------------
; 방식 5
dm5:
        call dig_noise_init                 ; 01C5  [안 쓰임] 잡음 방식 셋이 함께 쓰는 준비
        call dig_noise_b                    ; 01C8  [안 쓰임] 방식 5: 난수를 그대로 내보낸다
        jr dm_done                          ; 01CB  다시 처음으로

;------------------------------------------------------------------------------
; 방식 6
dm6:
        call dig_noise_init                 ; 01CD  [안 쓰임] 잡음 방식 셋이 함께 쓰는 준비
        call dig_noise_c                    ; 01D0  [안 쓰임] 방식 6: 난수로 크기와 간격을 함께 바꾼다
        jr dm_done                          ; 01D3  다시 처음으로

;------------------------------------------------------------------------------
; 방식 7
dm7:
        call dig_delta                      ; 01D5  [안 쓰임] 방식 7: 한 비트에 표본 하나씩 푸는 압축 음성

; 다시 처음으로
dm_done:
        jp main_loop                        ; 01D8  디지털 채널만 여기서 돌본다

;------------------------------------------------------------------------------
; 방식 번호(위 3비트)로 표에서 16비트 값을 꺼낸다(BC)
;   쓰는 곳: main_loop, dig_env
dig_mode_word:
        ld a,(ix+DIG_PRIO)                  ; 01DB  방식과 우선순위
        and 0e0h                            ; 01DE
        srl a                               ; 01E0
        srl a                               ; 01E2
        srl a                               ; 01E4
        srl a                               ; 01E6
        ld b,00h                            ; 01E8
        ld c,a                              ; 01EA
        add hl,bc                           ; 01EB
        ld c,(hl)                           ; 01EC
        inc hl                              ; 01ED
        ld b,(hl)                           ; 01EE
        ret                                 ; 01EF

;------------------------------------------------------------------------------
; 방식별 처리 주소
tbl_dig_mode:
        dw dm0                              ; 01F0  방식 0
        dw dm1                              ; 01F2  방식 1
        dw dm2                              ; 01F4  방식 2
        dw dm3                              ; 01F6  방식 3
        dw dm4                              ; 01F8  방식 4
        dw dm5                              ; 01FA  방식 5
        dw dm6                              ; 01FC  방식 6
        dw dm7                              ; 01FE  방식 7

;------------------------------------------------------------------------------
; 방식별 구간 자료의 길이
tbl_dig_len:
        dw 0008h                            ; 0200
        dw 000ah                            ; 0202
        dw 0013h                            ; 0204
        dw 0005h                            ; 0206
        dw 0007h                            ; 0208
        dw 0006h                            ; 020A
        dw 0006h                            ; 020C
        dw 0005h                            ; 020E

;------------------------------------------------------------------------------
; 방식 0: 파형표를 되풀이해서 재생한다. 이 게임이 쓰는 방식은 이것 하나뿐이다
;   쓰는 곳: dm0
dig_wave:
        ld a,(ix+DIG_NSEG)                  ; 0210  구간 수
        ld (ix+DIG_SEGLEFT),a               ; 0213  남은 구간 수
        res 5,(ix+DIG_FLAGS)                ; 0216  세기 변화를 인터럽트에 맡기지 않는다

; 구간 하나를 재생한다
dig_wave_seg:
        ld d,(ix+DIG_S6)                    ; 021A  구간 자료 6: 세기
        ld e,0fh                            ; 021D
        ld (AY1_ADDR),de                    ; 021F  1번 소리 칩의 레지스터 번호
        ld b,(ix+DIG_S0)                    ; 0223  구간 자료 0: 표본 수
        ld l,(ix+DIG_S4)                    ; 0226  구간 자료 4: 파형 주소
        ld h,(ix+DIG_S5)                    ; 0229  구간 자료 5: 파형 주소

; 표본 하나
dig_wave_smp:
        ld a,(ix+DIG_S1)                    ; 022C  구간 자료 1: 간격
        ld d,(hl)                           ; 022F
        ld e,0eh                            ; 0230
        ld (AY1_ADDR),de                    ; 0232  파형 출력

; 구간의 간격만큼 기다린다
dig_wave_w1:
        dec a                               ; 0236
        jr nz,dig_wave_w1                   ; 0237
        ld a,(ix+DIG_GAP)                   ; 0239  표본 사이의 기본 간격 또는 변화 간격

; 기본 간격만큼 더 기다린다
dig_wave_w2:
        dec a                               ; 023C
        jr nz,dig_wave_w2                   ; 023D
        inc hl                              ; 023F
        dec b                               ; 0240
        jr nz,dig_wave_smp                  ; 0241  표본 하나
        ; 한 바퀴마다 간격과 세기를 조금씩 바꾼다
        ld a,(ix+DIG_S1)                    ; 0243  구간 자료 1: 간격
        add a,(ix+DIG_S3)                   ; 0246  구간 자료 3: 간격 변화
        ld (ix+DIG_S1),a                    ; 0249
        ld a,(ix+DIG_S6)                    ; 024C  구간 자료 6: 세기
        add a,(ix+DIG_S7)                   ; 024F  구간 자료 7: 세기 변화
        ld (ix+DIG_S6),a                    ; 0252
        dec (ix+DIG_S2)                     ; 0255  구간 자료 2: 되풀이 수
        jr nz,dig_wave_chk                  ; 0258  이 구간의 되풀이가 남았다
        dec (ix+DIG_SEGLEFT)                ; 025A  남은 구간 수
        jr nz,dig_wave_next                 ; 025D  다음 구간이 남았다
        ; 처음부터 되풀이할지 정한다(FFh 면 끝없이)
        ld a,0ffh                           ; 025F
        cp (ix+DIG_REPEAT)                  ; 0261  전체 반복 횟수
        jr z,dig_wave_again                 ; 0264  처음 구간부터 다시
        dec (ix+DIG_REPEAT)                 ; 0266
        jr z,dig_wave_end                   ; 0269  재생이 끝났다

; 처음 구간부터 다시
dig_wave_again:
        ld a,(ix+DIG_NSEG)                  ; 026B  구간 수
        ld (ix+DIG_SEGLEFT),a               ; 026E  남은 구간 수
        call dig_next_seg                   ; 0271  다음 구간의 자료를 복사한다
        jr L_027A                           ; 0274

; 재생이 끝났다
dig_wave_end:
        res 1,(ix+DIG_FLAGS)                ; 0276  "재생 중" 표시를 지움
L_027A:
        jr dig_wave_chk                     ; 027A  멈추라는 명령이 오면 비트1 이 꺼져 있다

; 다음 구간으로
dig_wave_next:
        call dig_next_seg                   ; 027C  다음 구간의 자료를 복사한다

; 멈추라는 명령이 오면 비트1 이 꺼져 있다
dig_wave_chk:
        bit 1,(ix+DIG_FLAGS)                ; 027F  "재생 중" 인가
        jp nz,dig_wave_seg                  ; 0283  구간 하나를 재생한다
        ret                                 ; 0286

;------------------------------------------------------------------------------
; [안 쓰임] 방식 1: 표본마다 앞부분만 내보내고 나머지는 가운데 값으로 둔다
;   쓰는 곳: dm1
dig_pulse:
        ld d,(ix+DIG_S6)                    ; 0287  구간 자료 6: 세기
        ld e,0fh                            ; 028A
        ld (AY1_ADDR),de                    ; 028C  1번 소리 칩의 레지스터 번호
        ld a,(ix+DIG_NSEG)                  ; 0290  구간 수
        ld (ix+DIG_SEGLEFT),a               ; 0293  남은 구간 수
        ld a,(ix+DIG_GAP)                   ; 0296  표본 사이의 기본 간격 또는 변화 간격
        ld (ix+DIG_ENVT),a                  ; 0299  다음 변화까지 남은 틱
        set 5,(ix+DIG_FLAGS)                ; 029C  "변화를 인터럽트가 맡음" 표시

; 구간 하나
dig_pulse_seg:
        ld b,(ix+DIG_S0)                    ; 02A0  구간 자료 0: 표본 수
        ld l,(ix+DIG_S4)                    ; 02A3  구간 자료 4: 파형 주소
        ld h,(ix+DIG_S5)                    ; 02A6  구간 자료 5: 파형 주소

; 표본 하나
dig_pulse_smp:
        ld a,(ix+DIG_S1)                    ; 02A9  구간 자료 1: 간격
        ld c,(ix+DIG_S8)                    ; 02AC  구간 자료 8
        ld d,(hl)                           ; 02AF
        ld e,0eh                            ; 02B0
        ld (AY1_ADDR),de                    ; 02B2  1번 소리 칩의 레지스터 번호
L_02B6:
        dec c                               ; 02B6
        jr nz,L_02BF                        ; 02B7
        ld d,80h                            ; 02B9  정해진 시간이 지나면 가운데 값
        ld (AY1_ADDR),de                    ; 02BB
L_02BF:
        dec a                               ; 02BF
        jr nz,L_02B6                        ; 02C0
        inc hl                              ; 02C2
        dec b                               ; 02C3
        jr nz,dig_pulse_smp                 ; 02C4
        bit 1,(ix+DIG_FLAGS)                ; 02C6  "재생 중" 인가
        jp nz,dig_pulse_seg                 ; 02CA  구간 하나
        ret                                 ; 02CD

;------------------------------------------------------------------------------
; [안 쓰임] 방식 2: 긴 표본을 기다리지 않고 그대로 내보낸다
;   쓰는 곳: dm3
dig_fast:
        ld a,(ix+DIG_NSEG)                  ; 02CE  구간 수
        ld (ix+DIG_SEGLEFT),a               ; 02D1  남은 구간 수
        res 5,(ix+DIG_FLAGS)                ; 02D4  "변화를 인터럽트가 맡음" 표시를 지움

; 구간 하나
dig_fast_seg:
        ld d,(ix+DIG_S4)                    ; 02D8  구간 자료 4: 파형 주소
        ld e,0fh                            ; 02DB
        ld (AY1_ADDR),de                    ; 02DD  1번 소리 칩의 레지스터 번호
        ld e,0eh                            ; 02E1
L_02E3:
        ld b,(ix+DIG_S0)                    ; 02E3  구간 자료 0: 표본 수
        ld hl,(dig_seg1)                    ; 02E6  구간 자료의 두 번째 바이트
L_02E9:
        ld d,(hl)                           ; 02E9
        ld (AY1_ADDR),de                    ; 02EA
        inc hl                              ; 02EE
        djnz L_02E9                         ; 02EF
        dec (ix+DIG_S3)                     ; 02F1  구간 자료 3: 간격 변화
        jr nz,L_02E3                        ; 02F4
        dec (ix+DIG_SEGLEFT)                ; 02F6  남은 구간 수
        jr nz,L_0318                        ; 02F9
        ld a,0ffh                           ; 02FB
        cp (ix+DIG_REPEAT)                  ; 02FD  전체 반복 횟수
        jr z,L_0307                         ; 0300
        dec (ix+DIG_REPEAT)                 ; 0302
        jr z,L_0312                         ; 0305
L_0307:
        ld a,(ix+DIG_NSEG)                  ; 0307  구간 수
        ld (ix+DIG_SEGLEFT),a               ; 030A
        call dig_next_seg                   ; 030D  다음 구간의 자료를 복사한다
        jr L_0316                           ; 0310
L_0312:
        res 1,(ix+DIG_FLAGS)                ; 0312  "재생 중" 표시를 지움
L_0316:
        jr L_031B                           ; 0316
L_0318:
        call dig_next_seg                   ; 0318
L_031B:
        bit 1,(ix+DIG_FLAGS)                ; 031B  "재생 중" 인가
        jp nz,dig_fast_seg                  ; 031F
        ret                                 ; 0322

;------------------------------------------------------------------------------
; 방식 3: 소리를 멈춘다
;   쓰는 곳: dm2, de2
dig_stop:
        ld (ix+DIG_FLAGS),00h               ; 0323  비트0 새 소리, 비트1 재생 중, 비트5 세기 변화를 인터럽트가 맡음
        ei                                  ; 0327
        ret                                 ; 0328

;------------------------------------------------------------------------------
; [안 쓰임] 잡음 방식 셋이 함께 쓰는 준비
;   쓰는 곳: dm4, dm5, dm6
dig_noise_init:
        ld d,(ix+DIG_S3)                    ; 0329  구간 자료 3: 간격 변화
        ld e,0fh                            ; 032C
        ld (AY1_ADDR),de                    ; 032E  1번 소리 칩의 레지스터 번호
        ld a,(ix+DIG_NSEG)                  ; 0332  구간 수
        ld (ix+DIG_SEGLEFT),a               ; 0335  남은 구간 수
        ld a,(ix+DIG_GAP)                   ; 0338  표본 사이의 기본 간격 또는 변화 간격
        ld (ix+DIG_ENVT),a                  ; 033B  다음 변화까지 남은 틱
        set 5,(ix+DIG_FLAGS)                ; 033E  "변화를 인터럽트가 맡음" 표시
        ld e,0eh                            ; 0342
        ret                                 ; 0344

;------------------------------------------------------------------------------
; [안 쓰임] 방식 4: 높낮이만 뒤집는 파형을 난수 간격으로 내보낸다
;   쓰는 곳: dm4
dig_noise_a:
        ld b,80h                            ; 0345
        ld c,(ix+DIG_S5)                    ; 0347  구간 자료 5: 파형 주소
        ld d,(ix+DIG_S6)                    ; 034A  구간 자료 6: 세기
L_034D:
        ld a,d                              ; 034D
        cpl                                 ; 034E
        ld d,a                              ; 034F
        ld (AY1_ADDR),de                    ; 0350  1번 소리 칩의 레지스터 번호
        ; HL 을 되먹임 난수로 굴린다. 처음 값은 바로 앞의 복사가 끝난 주소다
        add hl,hl                           ; 0354
        rla                                 ; 0355
        rla                                 ; 0356
        xor l                               ; 0357
        rla                                 ; 0358
        xor l                               ; 0359
        rra                                 ; 035A
        rra                                 ; 035B
        cpl                                 ; 035C
        and 01h                             ; 035D
        or l                                ; 035F
        ld l,a                              ; 0360
        and c                               ; 0361
        inc a                               ; 0362
L_0363:
        dec a                               ; 0363
        jp nz,L_0363                        ; 0364
        ld a,(dig_seg1)                     ; 0367  구간 자료의 두 번째 바이트
        inc a                               ; 036A
L_036B:
        dec a                               ; 036B
        jp nz,L_036B                        ; 036C
        djnz L_034D                         ; 036F
        bit 1,(ix+DIG_FLAGS)                ; 0371  "재생 중" 인가
        jp nz,dig_noise_a                   ; 0375
        ret                                 ; 0378

;------------------------------------------------------------------------------
; [안 쓰임] 방식 5: 난수를 그대로 내보낸다
;   쓰는 곳: dm5
dig_noise_b:
        ld b,80h                            ; 0379
        ld c,(ix+DIG_S5)                    ; 037B  구간 자료 5: 파형 주소
L_037E:
        ld d,l                              ; 037E
        ld (AY1_ADDR),de                    ; 037F  1번 소리 칩의 레지스터 번호
        add hl,hl                           ; 0383
        rla                                 ; 0384
        rla                                 ; 0385
        xor l                               ; 0386
        rla                                 ; 0387
        xor l                               ; 0388
        rra                                 ; 0389
        rra                                 ; 038A
        cpl                                 ; 038B
        and 01h                             ; 038C
        or l                                ; 038E
        ld l,a                              ; 038F
        and c                               ; 0390
        inc a                               ; 0391
L_0392:
        dec a                               ; 0392
        jp nz,L_0392                        ; 0393
        ld a,(dig_seg1)                     ; 0396  구간 자료의 두 번째 바이트
        inc a                               ; 0399
L_039A:
        dec a                               ; 039A
        jp nz,L_039A                        ; 039B
        djnz L_037E                         ; 039E
        bit 1,(ix+DIG_FLAGS)                ; 03A0  "재생 중" 인가
        jp nz,dig_noise_b                   ; 03A4
        ret                                 ; 03A7

;------------------------------------------------------------------------------
; [안 쓰임] 방식 6: 난수로 크기와 간격을 함께 바꾼다
;   쓰는 곳: dm6
dig_noise_c:
        ld b,80h                            ; 03A8
        ld c,3fh                            ; 03AA
L_03AC:
        add hl,hl                           ; 03AC
        rla                                 ; 03AD
        rla                                 ; 03AE
        xor l                               ; 03AF
        rla                                 ; 03B0
        xor l                               ; 03B1
        rra                                 ; 03B2
        rra                                 ; 03B3
        cpl                                 ; 03B4
        and 01h                             ; 03B5
        or l                                ; 03B7
        ld l,a                              ; 03B8
        and c                               ; 03B9
        ld d,a                              ; 03BA
        ld e,a                              ; 03BB
        sla d                               ; 03BC
        sla d                               ; 03BE
        ld a,(dig_seg5)                     ; 03C0  구간 자료의 여섯 번째 바이트
        sub d                               ; 03C3
        jr nc,L_03C8                        ; 03C4
        neg                                 ; 03C6
L_03C8:
        srl a                               ; 03C8
        bit 0,e                             ; 03CA
        jr z,L_03CF                         ; 03CC
        cpl                                 ; 03CE
L_03CF:
        ld d,a                              ; 03CF
        ld a,e                              ; 03D0
        ld e,0eh                            ; 03D1
        ld (AY1_ADDR),de                    ; 03D3  1번 소리 칩의 레지스터 번호
        inc a                               ; 03D7
L_03D8:
        dec a                               ; 03D8
        jp nz,L_03D8                        ; 03D9
        ld a,(dig_seg1)                     ; 03DC  구간 자료의 두 번째 바이트
        inc a                               ; 03DF
L_03E0:
        dec a                               ; 03E0
        jp nz,L_03E0                        ; 03E1
        djnz L_03AC                         ; 03E4
        bit 1,(ix+DIG_FLAGS)                ; 03E6  "재생 중" 인가
        jp nz,dig_noise_c                   ; 03EA
        ret                                 ; 03ED

;------------------------------------------------------------------------------
; [안 쓰임] 방식 7: 한 비트에 표본 하나씩 푸는 압축 음성
;   비트가 1 이면 값을 올리고 0 이면 내린다. 가운데에서 멀어질 때는 0Eh, 돌아올 때는 13h 씩 움직인다.
;   음성을 넣을 준비가 된 코드인데, 이 게임의 롬에는 여기에 맞는 자료가 없다.
;   쓰는 곳: dm7
dig_delta:
        ld a,(ix+DIG_NSEG)                  ; 03EE  구간 수
        ld (ix+DIG_SEGLEFT),a               ; 03F1  남은 구간 수
        res 5,(ix+DIG_FLAGS)                ; 03F4  "변화를 인터럽트가 맡음" 표시를 지움
L_03F8:
        ld d,(ix+DIG_S4)                    ; 03F8  구간 자료 4: 파형 주소
        ld e,0fh                            ; 03FB
        ld (AY1_ADDR),de                    ; 03FD  1번 소리 칩의 레지스터 번호
        ld hl,(dig_seg)                     ; 0401  재생 중인 구간의 자료 복사본
        ld de,(dig_seg2)                    ; 0404  구간 자료의 세 번째 바이트
        ld a,80h                            ; 0408  가운데 값에서 시작
        ld b,a                              ; 040A
        exx                                 ; 040B
        ld hl,800eh                         ; 040C
        ld de,0e13h                         ; 040F  멀어지는 걸음과 돌아오는 걸음
        exx                                 ; 0412

; 한 바이트 = 표본 8개
dig_delta_byte:
        ld c,(hl)                           ; 0413
        push bc                             ; 0414
        exx                                 ; 0415
        pop bc                              ; 0416
        ld a,b                              ; 0417
        ld b,08h                            ; 0418

; 비트 하나
dig_delta_bit:
        rl c                                ; 041A
        jr c,L_042B                         ; 041C
        bit 7,a                             ; 041E
        jr nz,L_0428                        ; 0420
        sub d                               ; 0422
        jr nc,dig_delta_out                 ; 0423  값을 내보내고 조금 기다린다
        add a,d                             ; 0425
        jr dig_delta_out                    ; 0426
L_0428:
        sub e                               ; 0428
        jr dig_delta_out                    ; 0429
L_042B:
        bit 7,a                             ; 042B
        jr nz,L_0432                        ; 042D
        add a,e                             ; 042F
        jr dig_delta_out                    ; 0430
L_0432:
        add a,d                             ; 0432
        jr nc,dig_delta_out                 ; 0433
        sub d                               ; 0435

; 값을 내보내고 조금 기다린다
dig_delta_out:
        ld h,a                              ; 0436
        ld (AY1_ADDR),hl                    ; 0437  1번 소리 칩의 레지스터 번호
        ld h,10h                            ; 043A
L_043C:
        dec h                               ; 043C
        jr nz,L_043C                        ; 043D
        djnz dig_delta_bit                  ; 043F  비트 하나
        exx                                 ; 0441
        ld b,a                              ; 0442
        inc hl                              ; 0443
        ld a,e                              ; 0444
        cp l                                ; 0445
        jr nz,dig_delta_byte                ; 0446  한 바이트 = 표본 8개
        ld a,d                              ; 0448
        cp h                                ; 0449
        jr nz,dig_delta_byte                ; 044A
        dec (ix+DIG_SEGLEFT)                ; 044C  남은 구간 수
        jr nz,L_046E                        ; 044F
        ld a,0ffh                           ; 0451
        cp (ix+DIG_REPEAT)                  ; 0453  전체 반복 횟수
        jr z,L_045D                         ; 0456
        dec (ix+DIG_REPEAT)                 ; 0458
        jr z,L_0468                         ; 045B
L_045D:
        ld a,(ix+DIG_NSEG)                  ; 045D  구간 수
        ld (ix+DIG_SEGLEFT),a               ; 0460
        call dig_next_seg                   ; 0463  다음 구간의 자료를 복사한다
        jr L_046C                           ; 0466
L_0468:
        res 1,(ix+DIG_FLAGS)                ; 0468  "재생 중" 표시를 지움
L_046C:
        jr L_0471                           ; 046C
L_046E:
        call dig_next_seg                   ; 046E
L_0471:
        bit 1,(ix+DIG_FLAGS)                ; 0471  "재생 중" 인가
        jp nz,L_03F8                        ; 0475
        ret                                 ; 0478

;------------------------------------------------------------------------------
; 디지털 채널의 세기와 간격을 인터럽트마다 바꾼다(방식 1, 4, 5, 6 만)
;   쓰는 곳: irq
dig_env:
        ld ix,dig                           ; 0479  디지털 채널 구조체
        bit 1,(ix+DIG_FLAGS)                ; 047D  "재생 중" 인가
        jr z,de_ret                         ; 0481  방식 7 은 할 일이 없다
        bit 5,(ix+DIG_FLAGS)                ; 0483  "변화를 인터럽트가 맡음" 인가
        jr z,de_ret                         ; 0487
        ld hl,tbl_dig_env                   ; 0489  방식별 처리 주소
        call dig_mode_word                  ; 048C  방식 번호로 표에서 16비트 값을 꺼낸다
        push bc                             ; 048F
        pop iy                              ; 0490
        jp (iy)                             ; 0492

;------------------------------------------------------------------------------
; 방식 0
de0:
        jr de_ret                           ; 0494  방식 7 은 할 일이 없다

;------------------------------------------------------------------------------
; 방식 1
de1:
        call dig_env_pulse                  ; 0496  [안 쓰임] 방식 1 의 변화
        jr de_ret                           ; 0499  방식 7 은 할 일이 없다

;------------------------------------------------------------------------------
; 방식 2
de2:
        call dig_stop                       ; 049B  방식 3: 소리를 멈춘다
        jr de_ret                           ; 049E  방식 7 은 할 일이 없다

;------------------------------------------------------------------------------
; 방식 3
de3:
        jr de_ret                           ; 04A0  방식 7 은 할 일이 없다

;------------------------------------------------------------------------------
; 방식 4
de4:
        call dig_env_noise                  ; 04A2  [안 쓰임] 방식 4~6 의 변화
        jr de_ret                           ; 04A5  방식 7 은 할 일이 없다

;------------------------------------------------------------------------------
; 방식 5
de5:
        call dig_env_noise                  ; 04A7  [안 쓰임] 방식 4~6 의 변화
        jr de_ret                           ; 04AA  방식 7 은 할 일이 없다

;------------------------------------------------------------------------------
; 방식 6
de6:
        call dig_env_noise                  ; 04AC  [안 쓰임] 방식 4~6 의 변화
        jr de_ret                           ; 04AF  방식 7 은 할 일이 없다

; 방식 7 은 할 일이 없다
de_ret:
        ret                                 ; 04B1

;------------------------------------------------------------------------------
; 방식별 처리 주소
tbl_dig_env:
        dw de0                              ; 04B2  방식 0
        dw de1                              ; 04B4  방식 1
        dw de2                              ; 04B6  방식 2
        dw de3                              ; 04B8  방식 3
        dw de4                              ; 04BA  방식 4
        dw de5                              ; 04BC  방식 5
        dw de6                              ; 04BE  방식 6
        dw de_ret                           ; 04C0  방식 7 은 할 일이 없다

;------------------------------------------------------------------------------
; [안 쓰임] 방식 1 의 변화
;   쓰는 곳: de1
dig_env_pulse:
        dec (ix+DIG_ENVT)                   ; 04C2  다음 변화까지 남은 틱
        jr nz,L_04EF                        ; 04C5
        ld a,(ix+DIG_GAP)                   ; 04C7  표본 사이의 기본 간격 또는 변화 간격
        ld (ix+DIG_ENVT),a                  ; 04CA
        ld a,(ix+DIG_S1)                    ; 04CD  구간 자료 1: 간격
        add a,(ix+DIG_S3)                   ; 04D0  구간 자료 3: 간격 변화
        ld (ix+DIG_S1),a                    ; 04D3
        ld a,(ix+DIG_S8)                    ; 04D6  구간 자료 8
        add a,(ix+DIG_S9)                   ; 04D9  구간 자료 9
        ld (ix+DIG_S8),a                    ; 04DC
        ld a,(ix+DIG_S6)                    ; 04DF  구간 자료 6: 세기
        add a,(ix+DIG_S7)                   ; 04E2  구간 자료 7: 세기 변화
        ld (ix+DIG_S6),a                    ; 04E5
        ld d,a                              ; 04E8
        ld e,0fh                            ; 04E9
        ld (AY1_ADDR),de                    ; 04EB  1번 소리 칩의 레지스터 번호
L_04EF:
        dec (ix+DIG_S2)                     ; 04EF  구간 자료 2: 되풀이 수
        jp nz,L_051E                        ; 04F2
        dec (ix+DIG_SEGLEFT)                ; 04F5  남은 구간 수
        jr nz,L_051B                        ; 04F8
        ld a,0ffh                           ; 04FA
        cp (ix+DIG_REPEAT)                  ; 04FC  전체 반복 횟수
        jr z,L_0506                         ; 04FF
        dec (ix+DIG_REPEAT)                 ; 0501
        jr z,L_0511                         ; 0504
L_0506:
        ld a,(ix+DIG_NSEG)                  ; 0506  구간 수
        ld (ix+DIG_SEGLEFT),a               ; 0509
        call dig_next_seg                   ; 050C  다음 구간의 자료를 복사한다
        jr L_0519                           ; 050F
L_0511:
        res 1,(ix+DIG_FLAGS)                ; 0511  "재생 중" 표시를 지움
        res 5,(ix+DIG_FLAGS)                ; 0515  "변화를 인터럽트가 맡음" 표시를 지움
L_0519:
        jr L_051E                           ; 0519
L_051B:
        call dig_next_seg                   ; 051B
L_051E:
        ei                                  ; 051E
        ret                                 ; 051F

;------------------------------------------------------------------------------
; [안 쓰임] 방식 4~6 의 변화
;   쓰는 곳: de4, de5, de6
dig_env_noise:
        dec (ix+DIG_ENVT)                   ; 0520  다음 변화까지 남은 틱
        jr nz,L_0544                        ; 0523
        ld a,(ix+DIG_GAP)                   ; 0525  표본 사이의 기본 간격 또는 변화 간격
        ld (ix+DIG_ENVT),a                  ; 0528
        ld a,(ix+DIG_S1)                    ; 052B  구간 자료 1: 간격
        add a,(ix+DIG_S2)                   ; 052E  구간 자료 2: 되풀이 수
        ld (ix+DIG_S1),a                    ; 0531
        ld a,(ix+DIG_S3)                    ; 0534  구간 자료 3: 간격 변화
        add a,(ix+DIG_S4)                   ; 0537  구간 자료 4: 파형 주소
        ld (ix+DIG_S3),a                    ; 053A
        ld d,a                              ; 053D
        ld e,0fh                            ; 053E
        ld (AY1_ADDR),de                    ; 0540  1번 소리 칩의 레지스터 번호
L_0544:
        dec (ix+DIG_S0)                     ; 0544  구간 자료 0: 표본 수
        jp nz,L_0573                        ; 0547
        dec (ix+DIG_SEGLEFT)                ; 054A  남은 구간 수
        jr nz,L_0570                        ; 054D
        ld a,0ffh                           ; 054F
        cp (ix+DIG_REPEAT)                  ; 0551  전체 반복 횟수
        jr z,L_055B                         ; 0554
        dec (ix+DIG_REPEAT)                 ; 0556
        jr z,L_0566                         ; 0559
L_055B:
        ld a,(ix+DIG_NSEG)                  ; 055B  구간 수
        ld (ix+DIG_SEGLEFT),a               ; 055E
        call dig_next_seg                   ; 0561  다음 구간의 자료를 복사한다
        jr L_056E                           ; 0564
L_0566:
        res 1,(ix+DIG_FLAGS)                ; 0566  "재생 중" 표시를 지움
        res 5,(ix+DIG_FLAGS)                ; 056A  "변화를 인터럽트가 맡음" 표시를 지움
L_056E:
        jr L_0573                           ; 056E
L_0570:
        call dig_next_seg                   ; 0570
L_0573:
        ei                                  ; 0573
        ret                                 ; 0574

;------------------------------------------------------------------------------
; 다음 구간의 자료를 복사한다
;   쓰는 곳: dig_wave_again, dig_wave_next, dig_fast_seg, dig_delta_out, dig_env_pulse, dig_env_noise
dig_next_seg:
        ld a,(ix+DIG_NSEG)                  ; 0575  구간 수
        ld b,(ix+DIG_SEGLEFT)               ; 0578  남은 구간 수
        ld c,(ix+DIG_SEGLEN)                ; 057B  방식별 구간 자료의 길이
        ld de,dig_seg                       ; 057E  재생 중인 구간의 자료 복사본
        ld h,(ix+DIG_PTRHI)                 ; 0581  구간 표 주소
        ld l,(ix+DIG_PTRLO)                 ; 0584
        push de                             ; 0587
        ; (전체 - 남은 수) 번째 구간의 주소를 곱셈 대신 더하기로 구한다
        sub b                               ; 0588
        ld b,a                              ; 0589
        ld d,00h                            ; 058A
        ld e,c                              ; 058C
        ld a,00h                            ; 058D
L_058F:
        cp b                                ; 058F
        jr z,L_0596                         ; 0590
        add hl,de                           ; 0592
        dec b                               ; 0593
        jr L_058F                           ; 0594
L_0596:
        pop de                              ; 0596
        ldir                                ; 0597
        ret                                 ; 0599

;------------------------------------------------------------------------------
; [개발용] E000h 에 개발용 롬이 있고 글자 S 가 들어왔으면 다시 시작한다
;   쓰는 곳: irq
dbg_check:
        ld a,(dbg_rom)                      ; 059A  개발용 롬이 꽂히던 자리
        cp 0c3h                             ; 059D  JP 명령이 있나
        jp nz,L_05B0                        ; 059F
        call dbg_keyhit                     ; 05A2
        jp z,L_05B0                         ; 05A5
        call dbg_getkey                     ; 05A8
        cp 53h                              ; 05AB  글자 S
        jr nz,L_05B0                        ; 05AD
        rst 000h                            ; 05AF  처음부터
L_05B0:
        ret                                 ; 05B0

;------------------------------------------------------------------------------
; 바뀐 레지스터를 소리 칩 세 개에 내보낸다
;   쓰는 곳: irq
snd_ay_all:
        ld ix,ch1                           ; 05B1  효과음 채널 1
        res 6,(ix+SND_DIRTYHI)              ; 05B5  1, 2번 칩은 포트 A 를 다른 일에 쓰므로 건드리지 않는다
        ld ix,ch2                           ; 05B9  효과음 채널 2
        res 6,(ix+SND_DIRTYHI)              ; 05BD
        ld ix,ch1                           ; 05C1
        ld hl,AY1_ADDR                      ; 05C5  1번 소리 칩의 레지스터 번호
        ld c,03h                            ; 05C8

; 칩 하나
snd_ay_chip:
        set 6,(ix+SND_REG7)                 ; 05CA  믹서의 포트 방향은 늘 출력으로
        set 7,(ix+SND_REG7)                 ; 05CE
        res 7,(ix+SND_DIRTYHI)              ; 05D2  포트 B 는 건드리지 않는다
        ld b,00h                            ; 05D6
        push ix                             ; 05D8
        pop iy                              ; 05DA
        ld e,(ix+SND_DIRTYLO)               ; 05DC  바뀐 AY 레지스터 0~7
        ld d,(ix+SND_DIRTYHI)               ; 05DF
        ld (ix+SND_DIRTYLO),00h             ; 05E2
        ld (ix+SND_DIRTYHI),00h             ; 05E6

; 레지스터 하나
snd_ay_reg:
        srl d                               ; 05EA
        rr e                                ; 05EC
        jr nc,L_05F7                        ; 05EE
        ld a,(iy+SND_REG)                   ; 05F0  AY 레지스터 값 16개
        ld (hl),b                           ; 05F3
        inc hl                              ; 05F4
        ld (hl),a                           ; 05F5
        dec hl                              ; 05F6
L_05F7:
        inc iy                              ; 05F7
        inc b                               ; 05F9
        ld a,b                              ; 05FA
        cp 10h                              ; 05FB
        jr c,snd_ay_reg                     ; 05FD
        inc hl                              ; 05FF
        inc hl                              ; 0600
        ld de,0060h                         ; 0601
        add ix,de                           ; 0604
        dec c                               ; 0606
        jr nz,snd_ay_chip                   ; 0607  칩 하나
        ret                                 ; 0609

;------------------------------------------------------------------------------
; 대기열에서 명령 하나를 꺼내 시작한다
;   쓰는 곳: irq
cmd_fetch:
        ld hl,010fh                         ; 060A  대기열을 만지는 동안 NMI 를 막는다
        ld (AY3_ADDR),hl                    ; 060D  3번 소리 칩의 레지스터 번호
        ld a,(q_head)                       ; 0610  명령 대기열의 쓰는 위치
        ld b,a                              ; 0613
        ld a,(q_tail)                       ; 0614  명령 대기열의 읽는 위치
        cp b                                ; 0617
        jr z,cmd_done                       ; 0618  NMI 를 다시 허락한다
        inc a                               ; 061A
        and 0fh                             ; 061B
        ld (q_tail),a                       ; 061D
        ld hl,q_buf                         ; 0620  명령 대기열 16칸
        ld b,00h                            ; 0623
        ld c,a                              ; 0625
        add hl,bc                           ; 0626
        ld a,(hl)                           ; 0627
        ld hl,000fh                         ; 0628
        ld (AY3_ADDR),hl                    ; 062B  3번 소리 칩의 레지스터 번호
        ; 명령을 받았다고 본체에 알린다. 표에 있는 명령만 4비트 번호로 바꿔 내보낸다
        ; 본체는 이 값을 읽을 수 있지만, 이 게임의 본체에는 읽는 코드가 없다
        ld hl,tbl_ack                       ; 062E  명령 번호와 알림 값 16쌍
        ld b,10h                            ; 0631

; 표에서 명령을 찾는다
cmd_ack:
        cp (hl)                             ; 0633
        jr nz,L_0640                        ; 0634
        inc hl                              ; 0636
        ld b,(hl)                           ; 0637
        ld c,0eh                            ; 0638
        ld (AY2_ADDR),bc                    ; 063A  2번 소리 칩의 레지스터 번호
        jr cmd_run                          ; 063E  명령을 실행한다
L_0640:
        inc hl                              ; 0640
        inc hl                              ; 0641
        dec b                               ; 0642
        jr nz,cmd_ack                       ; 0643

; 명령을 실행한다
cmd_run:
        cp 0ffh                             ; 0645
        jr nz,L_0650                        ; 0647
        ld a,01h                            ; 0649  FF 는 표시만 하고 지나간다
        ld (snd_ff),a                       ; 064B  명령 FFh 가 왔다는 표시
        jr cmd_done                         ; 064E  NMI 를 다시 허락한다
L_0650:
        call snd_start                      ; 0650  명령 번호로 곡을 찾아 채널에 건다

; 묶음 명령이면 들어 있는 번호를 차례로 건다
cmd_seq:
        ld a,(seq_left)                     ; 0653  묶음 명령에서 남은 개수
        and 0fh                             ; 0656
        jr z,cmd_done                       ; 0658  NMI 를 다시 허락한다
        dec a                               ; 065A
        ld (seq_left),a                     ; 065B
        ld hl,(seq_ptr)                     ; 065E  묶음 명령의 다음 번호 주소
        ld a,(hl)                           ; 0661
        inc hl                              ; 0662
        ld (seq_ptr),hl                     ; 0663
        call snd_start                      ; 0666  명령 번호로 곡을 찾아 채널에 건다
        jr cmd_seq                          ; 0669

; NMI 를 다시 허락한다
cmd_done:
        ld hl,000fh                         ; 066B
        ld (AY3_ADDR),hl                    ; 066E  3번 소리 칩의 레지스터 번호
        ret                                 ; 0671

;------------------------------------------------------------------------------
; 명령 번호와 알림 값 16쌍
tbl_ack:
        db 0c0h,00h                         ; 0672
        db 00h,10h                          ; 0674
        db 30h,20h                          ; 0676
        db 60h,30h                          ; 0678
        db 90h,40h                          ; 067A
        db 01h,50h                          ; 067C
        db 02h,60h                          ; 067E
        db 31h,70h                          ; 0680
        db 32h,80h                          ; 0682
        db 61h,90h                          ; 0684
        db 62h,0a0h                         ; 0686
        db 91h,0b0h                         ; 0688
        db 92h,0c0h                         ; 068A
        db 0c1h,0d0h                        ; 068C
        db 0c2h,0e0h                        ; 068E
        db 0ffh,0f0h                        ; 0690

;==============================================================================
; 소리 드라이버(본체의 음악 드라이버와 같은 코드)
;==============================================================================

;------------------------------------------------------------------------------
; 명령 번호로 곡을 찾아 채널에 건다
;   쓰는 곳: cmd_run, cmd_seq
snd_start:
        ld bc,0006h                         ; 0692
        ld hl,tbl_commands-6                ; 0695  명령 표의 한 칸 앞에서 시작
L_0698:
        ; 첫 번호가 더 큰 칸이 나올 때까지 간 다음 한 칸 되돌아온다
        add hl,bc                           ; 0698
        cp (hl)                             ; 0699
        jr nc,L_0698                        ; 069A
        ccf                                 ; 069C
        sbc hl,bc                           ; 069D
        ld b,(hl)                           ; 069F
        sub b                               ; 06A0
        ld b,a                              ; 06A1
        inc hl                              ; 06A2
        ld a,(hl)                           ; 06A3
        cp b                                ; 06A4
        jr nc,L_06A9                        ; 06A5
        ld b,00h                            ; 06A7  범위를 넘는 번호는 첫 곡으로
L_06A9:
        inc hl                              ; 06A9
        ld e,(hl)                           ; 06AA
        inc hl                              ; 06AB
        ld d,(hl)                           ; 06AC
        push de                             ; 06AD
        inc hl                              ; 06AE
        ld e,(hl)                           ; 06AF
        inc hl                              ; 06B0
        ld d,(hl)                           ; 06B1
        ld a,d                              ; 06B2
        push de                             ; 06B3
        pop ix                              ; 06B4
        pop de                              ; 06B6
        ld h,00h                            ; 06B7
        ld l,b                              ; 06B9
        add hl,hl                           ; 06BA
        add hl,de                           ; 06BB
        ld c,(hl)                           ; 06BC
        inc hl                              ; 06BD
        ld b,(hl)                           ; 06BE
        cp 00h                              ; 06BF
        jr nz,L_06CE                        ; 06C1
        ld a,(bc)                           ; 06C3
        ld (seq_left),a                     ; 06C4  묶음 명령에서 남은 개수
        inc bc                              ; 06C7
        ld (seq_ptr),bc                     ; 06C8  묶음 명령의 다음 번호 주소
        jr L_06EE                           ; 06CC
L_06CE:
        ; 연주 중인 곡의 우선순위 숫자가 더 작으면 새 곡을 버린다
        ld a,(bc)                           ; 06CE
        and 1fh                             ; 06CF
        ld d,a                              ; 06D1
        ld a,(ix+SND_PRIO)                  ; 06D2  우선순위
        and 1fh                             ; 06D5
        cp d                                ; 06D7
        jr nc,snd_start_ok                  ; 06D8  새 곡의 머리 주소를 넣고 표시한다
        bit 1,(ix+SND_FLAGS)                ; 06DA  "연주 중" 인가
        jr nz,L_06EE                        ; 06DE

; 새 곡의 머리 주소를 넣고 표시한다
snd_start_ok:
        set 0,(ix+SND_FLAGS)                ; 06E0  "새 곡" 표시
        res 1,(ix+SND_FLAGS)                ; 06E4  "연주 중" 표시를 지움
        ld (ix+SND_HDRLO),c                 ; 06E8  곡 머리 주소
        ld (ix+SND_HDRHI),b                 ; 06EB
L_06EE:
        ret                                 ; 06EE

;------------------------------------------------------------------------------
; 효과음 세 채널을 진행시킨다
;   쓰는 곳: irq
snd_channels:
        ld ix,ch1                           ; 06EF  효과음 채널 1
        ld a,03h                            ; 06F3
L_06F5:
        ld (snd_ch_left),a                  ; 06F5  남은 채널 수
        bit 0,(ix+SND_FLAGS)                ; 06F8  "새 곡" 인가
        jr z,L_0724                         ; 06FC
        ; 새 곡이면 머리 8바이트를 채널 구조체에 옮긴다
        push ix                             ; 06FE
        pop de                              ; 0700
        inc de                              ; 0701
        inc de                              ; 0702
        inc de                              ; 0703
        ld h,(ix+SND_HDRHI)                 ; 0704  곡 머리 주소
        ld l,(ix+SND_HDRLO)                 ; 0707
        ld bc,0008h                         ; 070A
        ldir                                ; 070D
        ld a,(ix+SND_NSEG)                  ; 070F  마디 수
        ld (ix+SND_SEGLEFT),a               ; 0712  남은 마디 수
        ld (ix+SND_WAIT),01h                ; 0715  다음 줄까지 남은 시간
        set 1,(ix+SND_FLAGS)                ; 0719  "연주 중" 표시
        res 0,(ix+SND_FLAGS)                ; 071D  "새 곡" 표시를 지움
        call snd_clear                      ; 0721  채널의 레지스터와 변화 상태를 지운다
L_0724:
        bit 1,(ix+SND_FLAGS)                ; 0724  "연주 중" 인가
        jr z,L_072D                         ; 0728
        call snd_row                        ; 072A  곡의 다음 줄을 읽는다
L_072D:
        bit 1,(ix+SND_FLAGS)                ; 072D  "연주 중" 인가
        jr z,L_073F                         ; 0731
        ld a,(ix+SND_FXHI)                  ; 0733  음색 변화 표 주소
        and a                               ; 0736
        jr z,L_073C                         ; 0737
        call snd_fx                         ; 0739  곡에 딸린 음색 변화 최대 8개를 진행시킨다
L_073C:
        call snd_slides                     ; 073C  레지스터 16개의 미끄러짐을 진행시킨다
L_073F:
        ld b,00h                            ; 073F
        ld c,60h                            ; 0741
        add ix,bc                           ; 0743
        ld a,(snd_ch_left)                  ; 0745  남은 채널 수
        dec a                               ; 0748
        jp nz,L_06F5                        ; 0749
        ret                                 ; 074C

;------------------------------------------------------------------------------
; 곡의 다음 줄을 읽는다
;   한 줄 = 길이(비트7 = 1), 그 뒤로 (종류+레지스터, 값 ...) 이 이어지고, 다음 길이에서 끝난다. 80h 는 마디의 끝.
;   쓰는 곳: snd_channels
snd_row:
        dec (ix+SND_WAIT)                   ; 074D  다음 줄까지 남은 시간
        jp nz,L_088E                        ; 0750
        ld l,(ix+SND_PTRLO)                 ; 0753  읽는 위치
        ld h,(ix+SND_PTRHI)                 ; 0756
        ld a,(hl)                           ; 0759
        cp 80h                              ; 075A  마디의 끝
        jr nz,snd_row_data                  ; 075C  줄의 자료를 읽어 레지스터 값에 넣는다
        ; 마디를 정해진 횟수만큼 되풀이한다
        ld a,0ffh                           ; 075E
        cp (ix+SND_SEGREP)                  ; 0760  마디 반복 횟수
        jr z,snd_repeat_seg                 ; 0763  같은 마디를 다시
        dec (ix+SND_SEGREP)                 ; 0765
        jr nz,snd_repeat_seg                ; 0768
        dec (ix+SND_SEGLEFT)                ; 076A  남은 마디 수
        jr nz,L_078A                        ; 076D
        ld a,0ffh                           ; 076F
        cp (ix+SND_REPEAT)                  ; 0771  전체 반복 횟수
        jr z,snd_loop                       ; 0774  곡을 처음부터 되풀이한다
        dec (ix+SND_REPEAT)                 ; 0776
        jr z,snd_finish                     ; 0779  곡이 끝났다

; 곡을 처음부터 되풀이한다
snd_loop:
        ld a,(ix+SND_NSEG)                  ; 077B  마디 수
        ld (ix+SND_SEGLEFT),a               ; 077E  남은 마디 수
        jr L_078A                           ; 0781

; 곡이 끝났다
snd_finish:
        res 1,(ix+SND_FLAGS)                ; 0783  "연주 중" 표시를 지움

;------------------------------------------------------------------------------
; 다음 마디로
snd_next_seg:
        call snd_clear                      ; 0787  채널의 레지스터와 변화 상태를 지운다
L_078A:
        call snd_seg_info                   ; 078A  지금 마디의 자료 주소, 음색 변화 표, 반복 횟수를 꺼낸다
        ld (ix+SND_SEGREP),a                ; 078D  마디 반복 횟수
        ld (ix+SND_PTRHI),b                 ; 0790  읽는 위치
        ld (ix+SND_PTRLO),c                 ; 0793
        ld (ix+SND_FXHI),d                  ; 0796  음색 변화 표 주소
        ld (ix+SND_FXLO),e                  ; 0799
        jr L_07A7                           ; 079C

; 같은 마디를 다시
snd_repeat_seg:
        call snd_seg_info                   ; 079E  지금 마디의 자료 주소, 음색 변화 표, 반복 횟수를 꺼낸다
        ld (ix+SND_PTRHI),b                 ; 07A1  읽는 위치
        ld (ix+SND_PTRLO),c                 ; 07A4
L_07A7:
        ld (ix+SND_WAIT),01h                ; 07A7  다음 줄까지 남은 시간
        jp L_088E                           ; 07AB

; 줄의 자료를 읽어 레지스터 값에 넣는다
snd_row_data:
        and 7fh                             ; 07AE
        ld (ix+SND_WAIT),a                  ; 07B0  다음 줄까지 남은 시간

; 항목 하나
snd_row_item:
        inc hl                              ; 07B3
        ld a,(hl)                           ; 07B4
        bit 7,a                             ; 07B5
        jp nz,snd_row_end                   ; 07B7  읽던 위치를 저장한다
        ld b,a                              ; 07BA
        and 0fh                             ; 07BB
        ld c,a                              ; 07BD
        ld a,b                              ; 07BE
        and 70h                             ; 07BF
        ld b,a                              ; 07C1
        push ix                             ; 07C2
        ld e,c                              ; 07C4
        ld d,00h                            ; 07C5
        add ix,de                           ; 07C7
        inc hl                              ; 07C9
        ld a,(hl)                           ; 07CA
        ld (ix+SND_REG),a                   ; 07CB  레지스터 값
        pop ix                              ; 07CE
        ld a,b                              ; 07D0
        srl a                               ; 07D1
        srl a                               ; 07D3
        srl a                               ; 07D5
        ld e,a                              ; 07D7
        ld d,00h                            ; 07D8
        ld iy,tbl_snd_item                  ; 07DA  항목 종류별 처리 주소
        add iy,de                           ; 07DE
        ld e,(iy+0)                         ; 07E0
        inc iy                              ; 07E3
        ld d,(iy+0)                         ; 07E5
        push de                             ; 07E8
        pop iy                              ; 07E9
        jp (iy)                             ; 07EB  종류별 처리로 간다

;------------------------------------------------------------------------------
; 종류 0: 값만 넣는다
snd_it_set:
        call snd_slide_addr                 ; 07ED  레지스터 C 의 미끄러짐 상태 주소를 IY 에
        cp 00h                              ; 07F0
        jr z,L_07FA                         ; 07F2
        ld b,00h                            ; 07F4
        ld (iy+SLD_STATE),01h               ; 07F6  미끄러짐 상태
L_07FA:
        jr snd_item_mark                    ; 07FA  바뀐 레지스터로 표시한다

;------------------------------------------------------------------------------
; 종류 1, 5: 값을 넣고 조금씩 올린다
snd_it_up:
        call snd_slide_addr                 ; 07FC  레지스터 C 의 미끄러짐 상태 주소를 IY 에
        cp 00h                              ; 07FF
        jr z,L_0813                         ; 0801
        ld b,50h                            ; 0803
        call snd_is_tone                    ; 0805  음높이 레지스터면 16비트 표시를 붙인다
        ld (iy+SLD_STATE),b                 ; 0808  미끄러짐 상태
        inc (iy+SLD_STATE)                  ; 080B
        inc hl                              ; 080E
        ld a,(hl)                           ; 080F
        ld (iy+SLD_RATE),a                  ; 0810  빠르기
L_0813:
        jr snd_item_mark                    ; 0813  바뀐 레지스터로 표시한다

;------------------------------------------------------------------------------
; 종류 2, 6: 값을 넣고 조금씩 내린다
snd_it_down:
        call snd_slide_addr                 ; 0815  레지스터 C 의 미끄러짐 상태 주소를 IY 에
        cp 00h                              ; 0818
        jr z,L_082C                         ; 081A
        ld b,40h                            ; 081C
        call snd_is_tone                    ; 081E  음높이 레지스터면 16비트 표시를 붙인다
        ld (iy+SLD_STATE),b                 ; 0821  미끄러짐 상태
        inc (iy+SLD_STATE)                  ; 0824
        inc hl                              ; 0827
        ld a,(hl)                           ; 0828
        ld (iy+SLD_RATE),a                  ; 0829  빠르기
L_082C:
        jr snd_item_mark                    ; 082C  바뀐 레지스터로 표시한다

;------------------------------------------------------------------------------
; 종류 3, 7: 16비트 값(음높이)을 넣는다
snd_it_word:
        inc hl                              ; 082E
        ld a,c                              ; 082F
        cp 0fh                              ; 0830  15번 뒤에는 자리가 없음
        jr z,L_0841                         ; 0832
        push ix                             ; 0834
        ld e,c                              ; 0836
        ld d,00h                            ; 0837
        add ix,de                           ; 0839
        ld a,(hl)                           ; 083B
        ld (ix+SND_REGHI),a                 ; 083C  바로 다음 AY 레지스터 값
        pop ix                              ; 083F
L_0841:
        call snd_slide_addr                 ; 0841  레지스터 C 의 미끄러짐 상태 주소를 IY 에
        cp 00h                              ; 0844
        jr z,L_084E                         ; 0846
        ld b,80h                            ; 0848
        ld (iy+SLD_STATE),81h               ; 084A  미끄러짐 상태
L_084E:
        jr snd_item_mark                    ; 084E  바뀐 레지스터로 표시한다

;------------------------------------------------------------------------------
; 종류 4: 값을 넣고 표를 따라 바꾼다
snd_it_env:
        call snd_slide_addr                 ; 0850  레지스터 C 의 미끄러짐 상태 주소를 IY 에
        cp 00h                              ; 0853
        jr z,snd_item_mark                  ; 0855  바뀐 레지스터로 표시한다
        ld b,60h                            ; 0857
        call snd_is_tone                    ; 0859  음높이 레지스터면 16비트 표시를 붙인다
        ld (iy+SLD_STATE),b                 ; 085C  미끄러짐 상태
        inc (iy+SLD_STATE)                  ; 085F
        inc hl                              ; 0862
        ld a,(hl)                           ; 0863
        ld (iy+SLD_RATE),a                  ; 0864  빠르기
        inc hl                              ; 0867
        ld a,(hl)                           ; 0868
        ld (iy+SLD_TABLO),a                 ; 0869  표를 읽는 위치
        inc hl                              ; 086C
        ld a,(hl)                           ; 086D
        ld (iy+SLD_TABHI),a                 ; 086E

; 바뀐 레지스터로 표시한다
snd_item_mark:
        ld a,b                              ; 0871
        or c                                ; 0872
        ld c,a                              ; 0873
        call snd_reg_mask                   ; 0874  레지스터 번호를 비트로 바꾼다
        ld a,(ix+SND_DIRTYLO)               ; 0877  바뀐 AY 레지스터 0~7
        or e                                ; 087A
        ld (ix+SND_DIRTYLO),a               ; 087B
        ld a,(ix+SND_DIRTYHI)               ; 087E  바뀐 AY 레지스터 8~15
        or d                                ; 0881
        ld (ix+SND_DIRTYHI),a               ; 0882
        jp snd_row_item                     ; 0885  항목 하나

; 읽던 위치를 저장한다
snd_row_end:
        ld (ix+SND_PTRHI),h                 ; 0888  읽는 위치
        ld (ix+SND_PTRLO),l                 ; 088B
L_088E:
        ret                                 ; 088E

;------------------------------------------------------------------------------
; 항목 종류별 처리 주소
tbl_snd_item:
        dw snd_it_set                       ; 088F  종류 0: 값만 넣는다
        dw snd_it_up                        ; 0891  종류 1, 5: 값을 넣고 조금씩 올린다
        dw snd_it_down                      ; 0893  종류 2, 6: 값을 넣고 조금씩 내린다
        dw snd_it_word                      ; 0895  종류 3, 7: 16비트 값을 넣는다
        dw snd_it_env                       ; 0897  종류 4: 값을 넣고 표를 따라 바꾼다
        dw snd_it_up                        ; 0899  종류 1, 5: 값을 넣고 조금씩 올린다
        dw snd_it_down                      ; 089B  종류 2, 6: 값을 넣고 조금씩 내린다
        dw snd_it_word                      ; 089D  종류 3, 7: 16비트 값을 넣는다

;------------------------------------------------------------------------------
; 지금 마디의 자료 주소(BC), 음색 변화 표(DE), 반복 횟수(A)를 꺼낸다
;   쓰는 곳: snd_next_seg, snd_repeat_seg
snd_seg_info:
        ld e,(ix+SND_HDRLO)                 ; 089F  곡 머리 주소
        ld d,(ix+SND_HDRHI)                 ; 08A2
        inc de                              ; 08A5
        inc de                              ; 08A6
        inc de                              ; 08A7
        ld a,(ix+SND_NSEG)                  ; 08A8  마디 수
        ld b,(ix+SND_SEGLEFT)               ; 08AB  남은 마디 수
        sub b                               ; 08AE
        ld b,00h                            ; 08AF
        ld c,a                              ; 08B1
        push bc                             ; 08B2
        pop hl                              ; 08B3
        add hl,hl                           ; 08B4  마디 하나에 5바이트
        add hl,hl                           ; 08B5
        add hl,bc                           ; 08B6
        add hl,de                           ; 08B7
        ld c,(hl)                           ; 08B8
        inc hl                              ; 08B9
        ld b,(hl)                           ; 08BA
        inc hl                              ; 08BB
        ld e,(hl)                           ; 08BC
        inc hl                              ; 08BD
        ld d,(hl)                           ; 08BE
        inc hl                              ; 08BF
        ld a,(hl)                           ; 08C0
        ret                                 ; 08C1

;------------------------------------------------------------------------------
; 레지스터 C 의 미끄러짐 상태 주소를 IY 에(A = 0 이면 없음)
;   쓰는 곳: snd_it_set, snd_it_up, snd_it_down, snd_it_word, snd_it_env, snd_slides
snd_slide_addr:
        push de                             ; 08C2
        ld iy,tbl_slide_ofs                 ; 08C3  레지스터 0~15 의 상태 위치
        ld e,c                              ; 08C7
        ld d,00h                            ; 08C8
        add iy,de                           ; 08CA
        ld a,(iy+0)                         ; 08CC
        ld e,a                              ; 08CF
        ld d,00h                            ; 08D0
        push ix                             ; 08D2
        pop iy                              ; 08D4
        add iy,de                           ; 08D6
        pop de                              ; 08D8
        ret                                 ; 08D9

;------------------------------------------------------------------------------
; 레지스터 0~15 의 상태 위치(0 은 미끄러질 수 없는 레지스터)
tbl_slide_ofs:
        db 1fh,00h,23h,00h,27h,00h,2bh,00h,2fh,33h,37h,00h,00h,00h,3bh,3fh ; 08DA

;------------------------------------------------------------------------------
; 음높이 레지스터(0, 2, 4)면 16비트 표시를 붙인다
;   쓰는 곳: snd_it_up, snd_it_down, snd_it_env
snd_is_tone:
        ld a,c                              ; 08EA
        cp 00h                              ; 08EB
        jr z,L_08F9                         ; 08ED
        cp 02h                              ; 08EF
        jr z,L_08F9                         ; 08F1
        cp 04h                              ; 08F3
        jr z,L_08F9                         ; 08F5
        jr L_08FB                           ; 08F7
L_08F9:
        set 7,b                             ; 08F9
L_08FB:
        ret                                 ; 08FB

;------------------------------------------------------------------------------
; 레지스터 번호를 비트로 바꾼다(DE). 16비트 값이면 두 비트
;   쓰는 곳: snd_item_mark, snd_slides, snd_fx_one, fx_store
snd_reg_mask:
        ld de,0001h                         ; 08FC
        bit 7,c                             ; 08FF
        jr z,L_0906                         ; 0901
        ld de,0003h                         ; 0903
L_0906:
        ld a,c                              ; 0906
        and 0fh                             ; 0907
L_0909:
        cp 00h                              ; 0909
        jr z,L_0914                         ; 090B
        sla e                               ; 090D
        rl d                                ; 090F
        dec a                               ; 0911
        jr L_0909                           ; 0912
L_0914:
        ret                                 ; 0914

;------------------------------------------------------------------------------
; 레지스터 16개의 미끄러짐을 진행시킨다
;   쓰는 곳: snd_channels
snd_slides:
        sub a                               ; 0915
L_0916:
        ld (snd_reg_no),a                   ; 0916  처리 중인 레지스터 번호
        ld c,a                              ; 0919
        call snd_slide_addr                 ; 091A  레지스터 C 의 미끄러짐 상태 주소를 IY 에
        cp 00h                              ; 091D
        jp z,snd_slide_next                 ; 091F  다음 레지스터
        bit 6,(iy+SLD_STATE)                ; 0922  미끄러짐 상태
        jp z,snd_slide_next                 ; 0926
        dec (iy+SLD_STATE)                  ; 0929
        ld a,(iy+SLD_STATE)                 ; 092C
        and 0fh                             ; 092F
        jp nz,snd_slide_next                ; 0931  아직 때가 아님
        ld a,(iy+SLD_RATE)                  ; 0934  빠르기
        and 0f0h                            ; 0937
        srl a                               ; 0939
        srl a                               ; 093B
        srl a                               ; 093D
        srl a                               ; 093F
        or (iy+SLD_STATE)                   ; 0941
        ld (iy+SLD_STATE),a                 ; 0944
        ld a,(snd_reg_no)                   ; 0947  처리 중인 레지스터 번호
        bit 7,(iy+SLD_STATE)                ; 094A
        jr z,L_0952                         ; 094E
        set 7,a                             ; 0950
L_0952:
        ld c,a                              ; 0952
        call snd_reg_mask                   ; 0953  레지스터 번호를 비트로 바꾼다
        ld a,e                              ; 0956
        or (ix+SND_DIRTYLO)                 ; 0957  바뀐 AY 레지스터 0~7
        ld (ix+SND_DIRTYLO),a               ; 095A
        ld a,d                              ; 095D
        or (ix+SND_DIRTYHI)                 ; 095E  바뀐 AY 레지스터 8~15
        ld (ix+SND_DIRTYHI),a               ; 0961
        push ix                             ; 0964
        ld a,(snd_reg_no)                   ; 0966  처리 중인 레지스터 번호
        ld e,a                              ; 0969
        ld d,00h                            ; 096A
        add ix,de                           ; 096C
        ld l,(ix+SND_REG)                   ; 096E  AY 레지스터 값 16개
        ld h,(ix+SND_REGHI)                 ; 0971  바로 다음 AY 레지스터 값
        pop ix                              ; 0974
        bit 5,(iy+SLD_STATE)                ; 0976  미끄러짐 상태
        jr z,snd_slide_step                 ; 097A  한 단계 올리거나 내린다
        ld e,(iy+SLD_TABLO)                 ; 097C  표를 읽는 위치
        ld d,(iy+SLD_TABHI)                 ; 097F
        ld a,(de)                           ; 0982
        ld c,a                              ; 0983
        inc de                              ; 0984
        ld a,(de)                           ; 0985
        ld (iy+SLD_TABLO),e                 ; 0986
        ld (iy+SLD_TABHI),d                 ; 0989
        cp 00h                              ; 098C
        jr z,L_09A9                         ; 098E
        ld a,(iy+SLD_RATE)                  ; 0990  빠르기
        and 0fh                             ; 0993
        call snd_mul                        ; 0995  표의 값에 A 를 곱한다
        call neg_bc                         ; 0998  BC 의 부호를 바꾼다
        add hl,bc                           ; 099B
        ld a,(de)                           ; 099C
        ld c,a                              ; 099D
        ld a,(iy+SLD_RATE)                  ; 099E
        and 0fh                             ; 09A1
        call snd_mul                        ; 09A3
        add hl,bc                           ; 09A6
        jr L_09AD                           ; 09A7
L_09A9:
        res 6,(iy+SLD_STATE)                ; 09A9  미끄러짐 상태
L_09AD:
        jr L_09C4                           ; 09AD

; 한 단계 올리거나 내린다
snd_slide_step:
        ld a,(iy+SLD_RATE)                  ; 09AF  빠르기
        and 0fh                             ; 09B2
        ld c,a                              ; 09B4
        ld b,00h                            ; 09B5
        bit 4,(iy+SLD_STATE)                ; 09B7  미끄러짐 상태
        jr z,L_09C0                         ; 09BB
        add hl,bc                           ; 09BD
        jr L_09C4                           ; 09BE
L_09C0:
        call neg_bc                         ; 09C0  BC 의 부호를 바꾼다
        add hl,bc                           ; 09C3
L_09C4:
        push ix                             ; 09C4
        ld a,(snd_reg_no)                   ; 09C6  처리 중인 레지스터 번호
        ld e,a                              ; 09C9
        ld d,00h                            ; 09CA
        add ix,de                           ; 09CC
        ld (ix+SND_REG),l                   ; 09CE  AY 레지스터 값 16개
        bit 7,(iy+SLD_STATE)                ; 09D1  미끄러짐 상태
        jr z,L_09DA                         ; 09D5
        ld (ix+SND_REGHI),h                 ; 09D7  바로 다음 AY 레지스터 값
L_09DA:
        pop ix                              ; 09DA

; 다음 레지스터
snd_slide_next:
        ld a,(snd_reg_no)                   ; 09DC  처리 중인 레지스터 번호
        inc a                               ; 09DF
        cp 10h                              ; 09E0
        jp c,L_0916                         ; 09E2
        ret                                 ; 09E5

;------------------------------------------------------------------------------
; 표의 값(80h 가 0)에 A 를 곱한다(BC)
;   쓰는 곳: snd_slides, fx_table
snd_mul:
        push hl                             ; 09E6
        push af                             ; 09E7
        ld a,c                              ; 09E8
        add a,80h                           ; 09E9
        ld c,a                              ; 09EB
        pop af                              ; 09EC
        ld b,00h                            ; 09ED
        bit 7,c                             ; 09EF
        jr z,L_09F5                         ; 09F1
        ld b,0ffh                           ; 09F3
L_09F5:
        ld hl,0000h                         ; 09F5
L_09F8:
        cp 00h                              ; 09F8
        jr z,L_0A00                         ; 09FA
        add hl,bc                           ; 09FC
        dec a                               ; 09FD
        jr L_09F8                           ; 09FE
L_0A00:
        push hl                             ; 0A00
        pop bc                              ; 0A01
        pop hl                              ; 0A02
        ret                                 ; 0A03

;------------------------------------------------------------------------------
; 곡에 딸린 음색 변화(떨림 등) 최대 8개를 진행시킨다
;   쓰는 곳: snd_channels
snd_fx:
        ld (snd_ch_ptr),ix                  ; 0A04  처리 중인 채널 구조체 주소
        push ix                             ; 0A08
        pop iy                              ; 0A0A
        ld de,0043h                         ; 0A0C
        add iy,de                           ; 0A0F
        ld e,(ix+SND_FXLO)                  ; 0A11  음색 변화 표 주소
        ld d,(ix+SND_FXHI)                  ; 0A14
        push de                             ; 0A17
        pop ix                              ; 0A18
        sub a                               ; 0A1A

; 변화 하나
snd_fx_one:
        ld (snd_reg_no),a                   ; 0A1B  처리 중인 레지스터 번호
        cp 08h                              ; 0A1E
        jp nc,fx_finish                     ; 0A20  바뀐 레지스터 표시를 합친다
        ld a,(ix+SFX_TYPE)                  ; 0A23  종류와 AY 레지스터
        and 70h                             ; 0A26
        jp z,fx_finish                      ; 0A28
        ld c,(ix+SFX_TYPE)                  ; 0A2B
        call fx_reg_ok                      ; 0A2E  그 레지스터에 변화를 걸 수 있는가
        jp c,L_0B35                         ; 0A31
        call snd_reg_mask                   ; 0A34  레지스터 번호를 비트로 바꾼다
        push ix                             ; 0A37
        ld ix,(snd_ch_ptr)                  ; 0A39  처리 중인 채널 구조체 주소
        ld a,(ix+SND_DIRTYLO)               ; 0A3D  바뀐 AY 레지스터 0~7
        and e                               ; 0A40
        jp nz,fx_reset                      ; 0A41  방금 새 값이 들어온 레지스터는 처음부터
        ld a,(ix+SND_DIRTYHI)               ; 0A44  바뀐 AY 레지스터 8~15
        and d                               ; 0A47
        jp nz,fx_reset                      ; 0A48
        pop ix                              ; 0A4B
        dec (iy+FXS_STATE)                  ; 0A4D  상태
        ld a,(iy+FXS_STATE)                 ; 0A50
        and 0fh                             ; 0A53
        jp nz,L_0B11                        ; 0A55
        ld a,(ix+SFX_RATE)                  ; 0A58  빠르기
        and 0f0h                            ; 0A5B
        srl a                               ; 0A5D
        srl a                               ; 0A5F
        srl a                               ; 0A61
        srl a                               ; 0A63
        or (iy+FXS_STATE)                   ; 0A65
        ld (iy+FXS_STATE),a                 ; 0A68
        ld a,c                              ; 0A6B
        and 70h                             ; 0A6C
        srl a                               ; 0A6E
        srl a                               ; 0A70
        srl a                               ; 0A72
        ld e,a                              ; 0A74
        ld d,00h                            ; 0A75
        ld hl,tbl_fx                        ; 0A77  변화 종류별 처리 주소
        add hl,de                           ; 0A7A
        ld e,(hl)                           ; 0A7B
        inc hl                              ; 0A7C
        ld d,(hl)                           ; 0A7D
        push de                             ; 0A7E
        pop hl                              ; 0A7F
        push ix                             ; 0A80
        ld a,c                              ; 0A82
        and 0fh                             ; 0A83
        ld e,a                              ; 0A85
        ld d,00h                            ; 0A86
        ld ix,(snd_ch_ptr)                  ; 0A88  처리 중인 채널 구조체 주소
        add ix,de                           ; 0A8C
        ld e,(ix+SND_REG)                   ; 0A8E  AY 레지스터 값 16개
        ld d,(ix+SND_REGHI)                 ; 0A91  바로 다음 AY 레지스터 값
        pop ix                              ; 0A94
        jp (hl)                             ; 0A96

;------------------------------------------------------------------------------
; 종류 0: 없음
fx_0:
        jr fx_store                         ; 0A97  바뀐 값을 레지스터에 넣는다

;------------------------------------------------------------------------------
; 종류 1: 올라가다가 한도에서 내려앉는다
fx_1:
        call fx_up                          ; 0A99  한 단계 올린다
        jr nc,L_0AB6                        ; 0A9C
        ld a,(ix+SFX_MIN)                   ; 0A9E  내려갈 한도 또는 표 주소
        cpl                                 ; 0AA1
        ld l,a                              ; 0AA2
        ld h,0ffh                           ; 0AA3
        inc hl                              ; 0AA5
        ld (iy+FXS_PHASE),l                 ; 0AA6  지금까지 더한 양 또는 표의 위치
        set 5,(iy+FXS_STATE)                ; 0AA9  상태
        bit 7,h                             ; 0AAD
        jr nz,L_0AB5                        ; 0AAF
        res 5,(iy+FXS_STATE)                ; 0AB1
L_0AB5:
        add hl,de                           ; 0AB5
L_0AB6:
        jr fx_store                         ; 0AB6  바뀐 값을 레지스터에 넣는다

;------------------------------------------------------------------------------
; 종류 2: 내려가다가 한도에서 튀어 오른다
fx_2:
        call fx_down                        ; 0AB8  한 단계 내린다
        jr nc,L_0ACA                        ; 0ABB
        ld l,(ix+SFX_MAX)                   ; 0ABD  올라갈 한도 또는 표 주소
        ld h,00h                            ; 0AC0
        ld (iy+FXS_PHASE),l                 ; 0AC2  지금까지 더한 양 또는 표의 위치
        res 5,(iy+FXS_STATE)                ; 0AC5  상태
        add hl,de                           ; 0AC9
L_0ACA:
        jr fx_store                         ; 0ACA  바뀐 값을 레지스터에 넣는다

;------------------------------------------------------------------------------
; 종류 3: 오르내린다
fx_3:
        call fx_triangle                    ; 0ACC  한도에서 방향을 바꾼다
        jr fx_store                         ; 0ACF  바뀐 값을 레지스터에 넣는다

;------------------------------------------------------------------------------
; 종류 4: 오르내린다(3 과 같음)
fx_4:
        call fx_triangle                    ; 0AD1  한도에서 방향을 바꾼다
        jr fx_store                         ; 0AD4  바뀐 값을 레지스터에 넣는다

;------------------------------------------------------------------------------
; 종류 5: 올렸다 내렸다 하며 원래 값에서 다시 시작
fx_5:
        call fx_triangle0                   ; 0AD6  한도에서 방향을 바꾸고 원래 값부터 다시
        jr fx_store                         ; 0AD9  바뀐 값을 레지스터에 넣는다

;------------------------------------------------------------------------------
; 종류 6: 5 와 같음
fx_6:
        call fx_triangle0                   ; 0ADB  한도에서 방향을 바꾸고 원래 값부터 다시
        jr fx_store                         ; 0ADE  바뀐 값을 레지스터에 넣는다

;------------------------------------------------------------------------------
; 종류 7: 표를 따라 바꾼다
fx_7:
        call fx_table                       ; 0AE0  표의 다음 값을 더한다

; 바뀐 값을 레지스터에 넣는다
fx_store:
        ld c,(ix+SFX_TYPE)                  ; 0AE3  종류와 AY 레지스터
        push ix                             ; 0AE6
        ld a,c                              ; 0AE8
        and 0fh                             ; 0AE9
        ld e,a                              ; 0AEB
        ld d,00h                            ; 0AEC
        ld ix,(snd_ch_ptr)                  ; 0AEE  처리 중인 채널 구조체 주소
        add ix,de                           ; 0AF2
        ld (ix+SND_REG),l                   ; 0AF4  AY 레지스터 값 16개
        bit 7,c                             ; 0AF7
        jr z,L_0AFE                         ; 0AF9
        ld (ix+SND_REGHI),h                 ; 0AFB  바로 다음 AY 레지스터 값
L_0AFE:
        pop ix                              ; 0AFE
        call snd_reg_mask                   ; 0B00  레지스터 번호를 비트로 바꾼다
        ld a,(snd_mark_lo)                  ; 0B03  이번 틱에 바뀐 레지스터 비트
        or e                                ; 0B06
        ld (snd_mark_lo),a                  ; 0B07
        ld a,(snd_mark_hi)                  ; 0B0A
        or d                                ; 0B0D
        ld (snd_mark_hi),a                  ; 0B0E
L_0B11:
        jr fx_next                          ; 0B11  다음 변화

; 새 음이 시작되면 변화도 처음으로
fx_reset:
        pop ix                              ; 0B13
        ld a,(ix+SFX_RATE)                  ; 0B15  빠르기
        and 0f0h                            ; 0B18
        srl a                               ; 0B1A
        srl a                               ; 0B1C
        srl a                               ; 0B1E
        srl a                               ; 0B20
        bit 4,(ix+SFX_TYPE)                 ; 0B22  종류와 AY 레지스터
        jr z,L_0B2A                         ; 0B26
        set 6,a                             ; 0B28
L_0B2A:
        ld (iy+FXS_STATE),a                 ; 0B2A  상태
        ld (iy+FXS_PHASE),00h               ; 0B2D  지금까지 더한 양 또는 표의 위치

; 다음 변화
fx_next:
        inc iy                              ; 0B31
        inc iy                              ; 0B33
L_0B35:
        ld bc,0004h                         ; 0B35
        add ix,bc                           ; 0B38
        ld a,(snd_reg_no)                   ; 0B3A  처리 중인 레지스터 번호
        inc a                               ; 0B3D
        jp snd_fx_one                       ; 0B3E  변화 하나

; 바뀐 레지스터 표시를 합친다
fx_finish:
        ld ix,(snd_ch_ptr)                  ; 0B41  처리 중인 채널 구조체 주소
        ld a,(snd_mark_lo)                  ; 0B45  이번 틱에 바뀐 레지스터 비트
        or (ix+SND_DIRTYLO)                 ; 0B48  바뀐 AY 레지스터 0~7
        ld (ix+SND_DIRTYLO),a               ; 0B4B
        ld a,(snd_mark_hi)                  ; 0B4E
        or (ix+SND_DIRTYHI)                 ; 0B51  바뀐 AY 레지스터 8~15
        ld (ix+SND_DIRTYHI),a               ; 0B54
        ret                                 ; 0B57

;------------------------------------------------------------------------------
; 변화 종류별 처리 주소
tbl_fx:
        dw fx_0                             ; 0B58  종류 0: 없음
        dw fx_1                             ; 0B5A  종류 1: 올라가다가 한도에서 내려앉는다
        dw fx_2                             ; 0B5C  종류 2: 내려가다가 한도에서 튀어 오른다
        dw fx_3                             ; 0B5E  종류 3: 오르내린다
        dw fx_4                             ; 0B60  종류 4: 오르내린다
        dw fx_5                             ; 0B62  종류 5: 올렸다 내렸다 하며 원래 값에서 다시 시작
        dw fx_6                             ; 0B64  종류 6: 5 와 같음
        dw fx_7                             ; 0B66  종류 7: 표를 따라 바꾼다

;------------------------------------------------------------------------------
; 그 레지스터에 변화를 걸 수 있는가(안 되면 자리올림 1)
;   쓰는 곳: snd_fx_one
fx_reg_ok:
        push hl                             ; 0B68
        push de                             ; 0B69
        ld a,c                              ; 0B6A
        and 0fh                             ; 0B6B
        ld e,a                              ; 0B6D
        ld d,00h                            ; 0B6E
        ld hl,tbl_fx_reg                    ; 0B70  레지스터별 허용 표
        add hl,de                           ; 0B73
        ld a,(hl)                           ; 0B74
        cp 00h                              ; 0B75
        jr nz,L_0B7D                        ; 0B77
        scf                                 ; 0B79
        ccf                                 ; 0B7A
        jr L_0B8A                           ; 0B7B
L_0B7D:
        cp 01h                              ; 0B7D
        jr nz,L_0B89                        ; 0B7F
        scf                                 ; 0B81
        bit 7,c                             ; 0B82
        jr nz,L_0B87                        ; 0B84
        ccf                                 ; 0B86
L_0B87:
        jr L_0B8A                           ; 0B87
L_0B89:
        scf                                 ; 0B89
L_0B8A:
        pop de                              ; 0B8A
        pop hl                              ; 0B8B
        ret                                 ; 0B8C

;------------------------------------------------------------------------------
; 레지스터별 허용 표(0 됨, 1 16비트일 때만 안 됨, 10h 안 됨)
tbl_fx_reg:
        db 00h,00h,00h,00h,00h,00h,01h,10h,00h,00h,01h,10h,10h,10h,00h,01h ; 0B8D

;------------------------------------------------------------------------------
; 한 단계 올린다. 한도를 넘으면 자리올림 1
;   쓰는 곳: fx_1, fx_triangle, fx_triangle0
fx_up:
        ex de,hl                            ; 0B9D
        ld c,(iy+FXS_PHASE)                 ; 0B9E  지금까지 더한 양 또는 표의 위치
        ld b,00h                            ; 0BA1
        bit 5,(iy+FXS_STATE)                ; 0BA3  상태
        jr z,L_0BAB                         ; 0BA7
        ld b,0ffh                           ; 0BA9
L_0BAB:
        push bc                             ; 0BAB
        call neg_bc                         ; 0BAC  BC 의 부호를 바꾼다
        add hl,bc                           ; 0BAF
        ex de,hl                            ; 0BB0
        pop hl                              ; 0BB1
        ld a,(ix+SFX_RATE)                  ; 0BB2  빠르기
        and 0fh                             ; 0BB5
        ld c,a                              ; 0BB7
        ld b,00h                            ; 0BB8
        add hl,bc                           ; 0BBA
        set 5,(iy+FXS_STATE)                ; 0BBB  상태
        bit 7,h                             ; 0BBF
        jr nz,L_0BD4                        ; 0BC1
        res 5,(iy+FXS_STATE)                ; 0BC3
        sub a                               ; 0BC7
        cp h                                ; 0BC8
        jr c,L_0BD1                         ; 0BC9
        ld a,(ix+SFX_MAX)                   ; 0BCB  올라갈 한도 또는 표 주소
        cp l                                ; 0BCE
        jr nc,L_0BD4                        ; 0BCF
L_0BD1:
        scf                                 ; 0BD1
        jr L_0BDA                           ; 0BD2
L_0BD4:
        ld (iy+FXS_PHASE),l                 ; 0BD4  지금까지 더한 양 또는 표의 위치
        add hl,de                           ; 0BD7
        scf                                 ; 0BD8
        ccf                                 ; 0BD9
L_0BDA:
        ret                                 ; 0BDA

;------------------------------------------------------------------------------
; 한 단계 내린다. 한도를 넘으면 자리올림 1
;   쓰는 곳: fx_2, fx_triangle, fx_triangle0
fx_down:
        ex de,hl                            ; 0BDB
        ld c,(iy+FXS_PHASE)                 ; 0BDC  지금까지 더한 양 또는 표의 위치
        ld b,00h                            ; 0BDF
        bit 5,(iy+FXS_STATE)                ; 0BE1  상태
        jr z,L_0BE9                         ; 0BE5
        ld b,0ffh                           ; 0BE7
L_0BE9:
        push bc                             ; 0BE9
        call neg_bc                         ; 0BEA  BC 의 부호를 바꾼다
        add hl,bc                           ; 0BED
        ex de,hl                            ; 0BEE
        pop hl                              ; 0BEF
        ld a,(ix+SFX_RATE)                  ; 0BF0  빠르기
        and 0fh                             ; 0BF3
        ld c,a                              ; 0BF5
        ld b,00h                            ; 0BF6
        call neg_bc                         ; 0BF8
        add hl,bc                           ; 0BFB
        res 5,(iy+FXS_STATE)                ; 0BFC  상태
        bit 7,h                             ; 0C00
        jr z,L_0C17                         ; 0C02
        set 5,(iy+FXS_STATE)                ; 0C04
        ld a,h                              ; 0C08
        cp 0ffh                             ; 0C09
        jr c,L_0C14                         ; 0C0B
        ld a,(ix+SFX_MIN)                   ; 0C0D  내려갈 한도 또는 표 주소
        cpl                                 ; 0C10
        cp l                                ; 0C11
        jr c,L_0C17                         ; 0C12
L_0C14:
        scf                                 ; 0C14
        jr L_0C1D                           ; 0C15
L_0C17:
        ld (iy+FXS_PHASE),l                 ; 0C17  지금까지 더한 양 또는 표의 위치
        add hl,de                           ; 0C1A
        scf                                 ; 0C1B
        ccf                                 ; 0C1C
L_0C1D:
        ret                                 ; 0C1D

;------------------------------------------------------------------------------
; 한도에서 방향을 바꾼다
;   쓰는 곳: fx_3, fx_4
fx_triangle:
        bit 6,(iy+FXS_STATE)                ; 0C1E  상태
        jr z,L_0C43                         ; 0C22
        call fx_up                          ; 0C24  한 단계 올린다
        jr nc,L_0C41                        ; 0C27
        call neg_bc                         ; 0C29  BC 의 부호를 바꾼다
        add hl,bc                           ; 0C2C
        res 6,(iy+FXS_STATE)                ; 0C2D
        ld (iy+FXS_PHASE),l                 ; 0C31  지금까지 더한 양 또는 표의 위치
        res 5,(iy+FXS_STATE)                ; 0C34
        bit 7,h                             ; 0C38
        jr z,L_0C40                         ; 0C3A
        set 5,(iy+FXS_STATE)                ; 0C3C
L_0C40:
        add hl,de                           ; 0C40
L_0C41:
        jr L_0C60                           ; 0C41
L_0C43:
        call fx_down                        ; 0C43  한 단계 내린다
        jr nc,L_0C60                        ; 0C46
        call neg_bc                         ; 0C48  BC 의 부호를 바꾼다
        add hl,bc                           ; 0C4B
        set 6,(iy+FXS_STATE)                ; 0C4C
        ld (iy+FXS_PHASE),l                 ; 0C50  지금까지 더한 양 또는 표의 위치
        set 5,(iy+FXS_STATE)                ; 0C53
        bit 7,h                             ; 0C57
        jr nz,L_0C40                        ; 0C59
        res 5,(iy+FXS_STATE)                ; 0C5B
        add hl,de                           ; 0C5F
L_0C60:
        ret                                 ; 0C60

;------------------------------------------------------------------------------
; 한도에서 방향을 바꾸고 원래 값부터 다시
;   쓰는 곳: fx_5, fx_6
fx_triangle0:
        bit 6,(iy+FXS_STATE)                ; 0C61  상태
        jr z,L_0C7B                         ; 0C65
        call fx_up                          ; 0C67  한 단계 올린다
        jr nc,L_0C79                        ; 0C6A
        res 6,(iy+FXS_STATE)                ; 0C6C
        res 5,(iy+FXS_STATE)                ; 0C70
        ld (iy+FXS_PHASE),00h               ; 0C74  지금까지 더한 양 또는 표의 위치
        ex de,hl                            ; 0C78
L_0C79:
        jr L_0C8D                           ; 0C79
L_0C7B:
        call fx_down                        ; 0C7B  한 단계 내린다
        jr nc,L_0C8D                        ; 0C7E
        set 6,(iy+FXS_STATE)                ; 0C80
        res 5,(iy+FXS_STATE)                ; 0C84
        ld (iy+FXS_PHASE),00h               ; 0C88
        ex de,hl                            ; 0C8C
L_0C8D:
        ret                                 ; 0C8D

;------------------------------------------------------------------------------
; 표의 다음 값을 더한다(0 이면 처음으로)
;   쓰는 곳: fx_7
fx_table:
        ld l,(ix+SFX_MAX)                   ; 0C8E  올라갈 한도 또는 표 주소
        ld h,(ix+SFX_MIN)                   ; 0C91  내려갈 한도 또는 표 주소
        ld c,(iy+FXS_PHASE)                 ; 0C94  지금까지 더한 양 또는 표의 위치
        ld b,00h                            ; 0C97
        add hl,bc                           ; 0C99
        ld c,(hl)                           ; 0C9A
        ld a,(ix+SFX_RATE)                  ; 0C9B  빠르기
        and 0fh                             ; 0C9E
        call snd_mul                        ; 0CA0  표의 값에 A 를 곱한다
        call neg_bc                         ; 0CA3  BC 의 부호를 바꾼다
        ex de,hl                            ; 0CA6
        add hl,bc                           ; 0CA7
        ex de,hl                            ; 0CA8
        inc hl                              ; 0CA9
        inc (iy+FXS_PHASE)                  ; 0CAA  지금까지 더한 양 또는 표의 위치
        ld a,(hl)                           ; 0CAD
        cp 00h                              ; 0CAE
        jr nz,L_0CBD                        ; 0CB0
        ld l,(ix+SFX_MAX)                   ; 0CB2  올라갈 한도 또는 표 주소
        ld h,(ix+SFX_MIN)                   ; 0CB5  내려갈 한도 또는 표 주소
        ld a,(hl)                           ; 0CB8
        ld (iy+FXS_PHASE),00h               ; 0CB9
L_0CBD:
        ld c,a                              ; 0CBD
        ld a,(ix+SFX_RATE)                  ; 0CBE  빠르기
        and 0fh                             ; 0CC1
        call snd_mul                        ; 0CC3  표의 값에 A 를 곱한다
        ex de,hl                            ; 0CC6
        add hl,bc                           ; 0CC7
        ret                                 ; 0CC8

;------------------------------------------------------------------------------
; BC 의 부호를 바꾼다
;   쓰는 곳: snd_slides, snd_slide_step, fx_up, fx_down, fx_triangle, fx_table
neg_bc:
        ld a,b                              ; 0CC9
        cpl                                 ; 0CCA
        ld b,a                              ; 0CCB
        ld a,c                              ; 0CCC
        cpl                                 ; 0CCD
        ld c,a                              ; 0CCE
        inc bc                              ; 0CCF
        ret                                 ; 0CD0

;------------------------------------------------------------------------------
; 채널의 레지스터와 변화 상태를 지운다
;   쓰는 곳: snd_channels, snd_next_seg
snd_clear:
        push ix                             ; 0CD1
        pop hl                              ; 0CD3
        ld bc,000fh                         ; 0CD4
        add hl,bc                           ; 0CD7
        ld b,51h                            ; 0CD8
L_0CDA:
        ld (hl),00h                         ; 0CDA
        inc hl                              ; 0CDC
        djnz L_0CDA                         ; 0CDD
        ld (ix+SND_REG7),0ffh               ; 0CDF  AY 7번 값
        ld (ix+SND_DIRTYHI),0ffh            ; 0CE3  바뀐 AY 레지스터 8~15
        ld (ix+SND_DIRTYLO),0ffh            ; 0CE7  바뀐 AY 레지스터 0~7
        ret                                 ; 0CEB

;==============================================================================
; 소리 자료
;==============================================================================

;------------------------------------------------------------------------------
; 명령 번호로 소리를 찾는 표(첫 번호, 개수 - 1, 주소 표, 채널 구조체)
;   채널 자리가 0000h 인 C0h~CBh 는 여러 번호를 한꺼번에 거는 묶음 명령이다.
tbl_commands:
        db 00h,06h                          ; 0CEC  명령 00h 부터 7개
        dw tbl_cmd_00,dig
        db 30h,0eh                          ; 0CF2  명령 30h 부터 15개
        dw tbl_cmd_30,ch1
        db 60h,09h                          ; 0CF8  명령 60h 부터 10개
        dw tbl_cmd_60,ch2
        db 90h,06h                          ; 0CFE  명령 90h 부터 7개
        dw tbl_cmd_90,ch3
        db 0c0h,0bh                         ; 0D04  명령 C0h 부터 12개
        dw tbl_cmd_C0,0000h
        db 0ffh                             ; 0D0A  명령 표의 끝

;------------------------------------------------------------------------------
; 명령 30h, 60h, 69h: 멈춤, 뛰어내림, 빈 소리(쓰이지 않음)
snd_30:
        db 00h,01h,01h                      ; 0D0B  우선순위 0, 반복 1, 마디 1개
        db 17h,0dh,01h                      ; 0D0E  다음 자료와 겹쳐 쓰인다

;------------------------------------------------------------------------------
; 명령 90h, 95h, 96h: 멈춤, 빈 소리(쓰이지 않음)
snd_90:
        db 00h,01h,01h                      ; 0D11  우선순위 0, 반복 1, 마디 1개
        db 21h,0dh,01h                      ; 0D14  다음 자료와 겹쳐 쓰인다

;------------------------------------------------------------------------------
; 음표 자료
mus_0D17:
        db 81h,07h,0ffh,08h,00h,09h,00h,0ah,00h ; 0D17  1틱: 믹서=255, A세기=0, B세기=0, C세기=0
        db 80h                              ; 0D20  마디 끝

;------------------------------------------------------------------------------
; 음표 자료
mus_0D21:
        db 81h,07h,0ffh,08h,00h,09h,00h,0ah,00h,0eh ; 0D21  1틱: 믹서=255, A세기=0, B세기=0, C세기=0, 포트A=0
        db 00h
        db 80h                              ; 0D2C  마디 끝

;------------------------------------------------------------------------------
; 명령 00h, 05h, 06h: 멈춤, 빈 소리(쓰이지 않음)
snd_00:
        db 00h,01h,01h                      ; 0D2D  방식 0, 우선순위 0, 반복 1, 구간 1개
        dw dig_0D34                         ; 구간 표
        db 0ffh                             ; 표본 사이의 기본 간격
        db 00h                              ; 0D33  안 쓰이는 자리

;------------------------------------------------------------------------------
; 파형 재생 구간
dig_0D34:
        db 01h,10h,01h,00h,3bh,0dh,01h      ; 0D34  다음 자료와 겹쳐 쓰인다

;------------------------------------------------------------------------------
; 파형 표본
wave_0D3B:
        db 80h                              ; 0D3B  파형
        db 80h                              ; 0D3C  안 쓰이는 자리

;------------------------------------------------------------------------------
; 명령 00h~06h 의 곡 주소
tbl_cmd_00:
        dw snd_00                           ; 0D3D  명령 00h
        dw snd_01                           ; 0D3F  명령 01h
        dw snd_02                           ; 0D41  명령 02h
        dw snd_03                           ; 0D43  명령 03h
        dw snd_04                           ; 0D45  명령 04h
        dw snd_00                           ; 0D47  명령 05h
        dw snd_00                           ; 0D49  명령 06h

;------------------------------------------------------------------------------
; 명령 30h~3Eh 의 곡 주소
tbl_cmd_30:
        dw snd_30                           ; 0D4B  명령 30h
        dw snd_31                           ; 0D4D  명령 31h
        dw snd_32                           ; 0D4F  명령 32h
        dw snd_33                           ; 0D51  명령 33h
        dw snd_34                           ; 0D53  명령 34h
        dw snd_35                           ; 0D55  명령 35h
        dw snd_36                           ; 0D57  명령 36h
        dw snd_37                           ; 0D59  명령 37h
        dw snd_38                           ; 0D5B  명령 38h
        dw snd_39                           ; 0D5D  명령 39h
        dw snd_3A                           ; 0D5F  명령 3Ah
        dw snd_3B                           ; 0D61  명령 3Bh
        dw snd_3C                           ; 0D63  명령 3Ch
        dw snd_3D                           ; 0D65  명령 3Dh
        dw snd_3E                           ; 0D67  명령 3Eh

;------------------------------------------------------------------------------
; 명령 60h~69h 의 곡 주소
tbl_cmd_60:
        dw snd_30                           ; 0D69  명령 60h
        dw snd_61                           ; 0D6B  명령 61h
        dw snd_62                           ; 0D6D  명령 62h
        dw snd_63                           ; 0D6F  명령 63h
        dw snd_64                           ; 0D71  명령 64h
        dw snd_65                           ; 0D73  명령 65h
        dw snd_66                           ; 0D75  명령 66h
        dw snd_67                           ; 0D77  명령 67h
        dw snd_68                           ; 0D79  명령 68h
        dw snd_30                           ; 0D7B  명령 69h

;------------------------------------------------------------------------------
; 명령 90h~96h 의 곡 주소
tbl_cmd_90:
        dw snd_90                           ; 0D7D  명령 90h
        dw snd_91                           ; 0D7F  명령 91h
        dw snd_92                           ; 0D81  명령 92h
        dw snd_93                           ; 0D83  명령 93h
        dw snd_68                           ; 0D85  명령 94h
        dw snd_90                           ; 0D87  명령 95h
        dw snd_90                           ; 0D89  명령 96h

;------------------------------------------------------------------------------
; 명령 C0h~CBh 의 곡 주소
tbl_cmd_C0:
        dw snd_C0                           ; 0D8B  명령 C0h
        dw snd_C1                           ; 0D8D  명령 C1h
        dw snd_C2                           ; 0D8F  명령 C2h
        dw snd_C3                           ; 0D91  명령 C3h
        dw snd_C4                           ; 0D93  명령 C4h
        dw snd_C5                           ; 0D95  명령 C5h
        dw snd_C6                           ; 0D97  명령 C6h
        dw snd_C7                           ; 0D99  명령 C7h
        dw snd_C8                           ; 0D9B  명령 C8h
        dw snd_C9                           ; 0D9D  명령 C9h
        dw snd_CA                           ; 0D9F  명령 CAh
        dw snd_CB                           ; 0DA1  명령 CBh

;------------------------------------------------------------------------------
; 명령 C0h: 모든 소리 멈춤
snd_C0:
        db 04h,00h,30h,60h,90h              ; 0DA3  4개를 한꺼번에: 00h, 30h, 60h, 90h

;------------------------------------------------------------------------------
; 명령 C1h: 동전
snd_C1:
        db 01h,01h                          ; 0DA8  1개를 한꺼번에: 01h

;------------------------------------------------------------------------------
; 명령 C2h: 옥상에 줄이 날아옴
snd_C2:
        db 01h,31h                          ; 0DAA  1개를 한꺼번에: 31h

;------------------------------------------------------------------------------
; 명령 C3h: 떨어지기 시작할 때의 비명
snd_C3:
        db 04h,00h,34h,68h,94h              ; 0DAC  4개를 한꺼번에: 00h, 34h, 68h, 94h

;------------------------------------------------------------------------------
; 명령 C4h: 주인공이 맞거나 바닥에 부딪힘
snd_C4:
        db 04h,00h,35h,68h,94h              ; 0DB1  4개를 한꺼번에: 00h, 35h, 68h, 94h

;------------------------------------------------------------------------------
; 명령 C5h: 주인공의 비명
snd_C5:
        db 04h,00h,3bh,68h,94h              ; 0DB6  4개를 한꺼번에: 00h, 3Bh, 68h, 94h

;------------------------------------------------------------------------------
; 명령 C6h: 쓰이지 않음(본체가 보내지 않는다)
snd_C6:
        db 01h,03h                          ; 0DBB  1개를 한꺼번에: 03h

;------------------------------------------------------------------------------
; 명령 C7h: 전등 줄이 끊어짐
snd_C7:
        db 01h,3ch                          ; 0DBD  1개를 한꺼번에: 3Ch

;------------------------------------------------------------------------------
; 명령 C8h: 도주 차
snd_C8:
        db 03h,02h,32h,61h                  ; 0DBF  3개를 한꺼번에: 02h, 32h, 61h

;------------------------------------------------------------------------------
; 명령 C9h: 적의 비명
snd_C9:
        db 01h,04h                          ; 0DC3  1개를 한꺼번에: 04h

;------------------------------------------------------------------------------
; 명령 CAh: 게임 오버
snd_CA:
        db 01h,67h                          ; 0DC5  1개를 한꺼번에: 67h

;------------------------------------------------------------------------------
; 명령 CBh: 차이거나 전등에 맞은 적
snd_CB:
        db 02h,03h,3ah                      ; 0DC7  2개를 한꺼번에: 03h, 3Ah

;------------------------------------------------------------------------------
; 명령 01h: C1h의 한 부분
snd_01:
        db 0fh,01h,07h                      ; 0DCA  방식 0, 우선순위 15, 반복 1, 구간 7개
        dw dig_0DD1                         ; 구간 표
        db 01h                              ; 표본 사이의 기본 간격
        db 00h                              ; 0DD0  안 쓰이는 자리

;------------------------------------------------------------------------------
; 파형 재생 구간
dig_0DD1:
        db 30h,0a0h,01h,00h                 ; 0DD1  표본 48개, 간격 160, 되풀이 1, 간격 변화 +0
        dw wave_0EC3                        ; 파형
        db 00h,00h                          ; 세기 0, 세기 변화 +0
        db 30h,80h,05h,0f0h                 ; 0DD9  표본 48개, 간격 128, 되풀이 5, 간격 변화 -16
        dw wave_0EC3                        ; 파형
        db 00h,08h                          ; 세기 0, 세기 변화 +8
        db 30h,78h,05h,0f0h                 ; 0DE1  표본 48개, 간격 120, 되풀이 5, 간격 변화 -16
        dw wave_0EC3                        ; 파형
        db 10h,08h                          ; 세기 16, 세기 변화 +8
        db 30h,70h,05h,0f0h                 ; 0DE9  표본 48개, 간격 112, 되풀이 5, 간격 변화 -16
        dw wave_0EC3                        ; 파형
        db 20h,08h                          ; 세기 32, 세기 변화 +8
        db 30h,68h,05h,0f0h                 ; 0DF1  표본 48개, 간격 104, 되풀이 5, 간격 변화 -16
        dw wave_0EC3                        ; 파형
        db 30h,08h                          ; 세기 48, 세기 변화 +8
        db 30h,60h,05h,0f0h                 ; 0DF9  표본 48개, 간격 96, 되풀이 5, 간격 변화 -16
        dw wave_0EC3                        ; 파형
        db 40h,08h                          ; 세기 64, 세기 변화 +8
        db 30h,58h,05h,0f0h                 ; 0E01  표본 48개, 간격 88, 되풀이 5, 간격 변화 -16
        dw wave_0EC3                        ; 파형
        db 50h,08h                          ; 세기 80, 세기 변화 +8

;------------------------------------------------------------------------------
; 명령 02h: C8h의 한 부분
snd_02:
        db 01h,01h,0ch                      ; 0E09  방식 0, 우선순위 1, 반복 1, 구간 12개
        dw dig_0E0F                         ; 구간 표
        db 08h                              ; 표본 사이의 기본 간격

;------------------------------------------------------------------------------
; 파형 재생 구간
dig_0E0F:
        db 40h,90h,01h,00h                  ; 0E0F  표본 64개, 간격 144, 되풀이 1, 간격 변화 +0
        dw wave_0F0B                        ; 파형
        db 40h,00h                          ; 세기 64, 세기 변화 +0
        db 40h,88h,01h,00h                  ; 0E17  표본 64개, 간격 136, 되풀이 1, 간격 변화 +0
        dw wave_0F0B                        ; 파형
        db 30h,00h                          ; 세기 48, 세기 변화 +0
        db 40h,80h,01h,00h                  ; 0E1F  표본 64개, 간격 128, 되풀이 1, 간격 변화 +0
        dw wave_0F0B                        ; 파형
        db 20h,00h                          ; 세기 32, 세기 변화 +0
        db 40h,78h,02h,00h                  ; 0E27  표본 64개, 간격 120, 되풀이 2, 간격 변화 +0
        dw wave_0F0B                        ; 파형
        db 10h,00h                          ; 세기 16, 세기 변화 +0
        db 40h,70h,01h,00h                  ; 0E2F  표본 64개, 간격 112, 되풀이 1, 간격 변화 +0
        dw wave_0F0B                        ; 파형
        db 00h,00h                          ; 세기 0, 세기 변화 +0
        db 40h,70h,01h,00h                  ; 0E37  표본 64개, 간격 112, 되풀이 1, 간격 변화 +0
        dw wave_0F0B                        ; 파형
        db 00h,00h                          ; 세기 0, 세기 변화 +0
        db 40h,68h,01h,00h                  ; 0E3F  표본 64개, 간격 104, 되풀이 1, 간격 변화 +0
        dw wave_0F0B                        ; 파형
        db 00h,00h                          ; 세기 0, 세기 변화 +0
        db 40h,68h,01h,00h                  ; 0E47  표본 64개, 간격 104, 되풀이 1, 간격 변화 +0
        dw wave_0F0B                        ; 파형
        db 05h,00h                          ; 세기 5, 세기 변화 +0
        db 40h,70h,01h,00h                  ; 0E4F  표본 64개, 간격 112, 되풀이 1, 간격 변화 +0
        dw wave_0F0B                        ; 파형
        db 0ah,00h                          ; 세기 10, 세기 변화 +0
        db 40h,80h,01h,00h                  ; 0E57  표본 64개, 간격 128, 되풀이 1, 간격 변화 +0
        dw wave_0F0B                        ; 파형
        db 0fh,00h                          ; 세기 15, 세기 변화 +0
        db 40h,80h,0ah,00h                  ; 0E5F  표본 64개, 간격 128, 되풀이 10, 간격 변화 +0
        dw wave_0F0B                        ; 파형
        db 10h,10h                          ; 세기 16, 세기 변화 +16
        db 40h,80h,0ffh,00h                 ; 0E67  표본 64개, 간격 128, 되풀이 255, 간격 변화 +0
        dw wave_0F0B                        ; 파형
        db 0ffh,00h                         ; 세기 255, 세기 변화 +0

;------------------------------------------------------------------------------
; 명령 03h: C6h의 한 부분, CBh의 한 부분
snd_03:
        db 01h,01h,02h                      ; 0E6F  방식 0, 우선순위 1, 반복 1, 구간 2개
        dw dig_0E75                         ; 구간 표
        db 08h                              ; 표본 사이의 기본 간격

;------------------------------------------------------------------------------
; 파형 재생 구간
dig_0E75:
        db 18h,08h,02h,0e0h                 ; 0E75  표본 24개, 간격 8, 되풀이 2, 간격 변화 -32
        dw wave_0EF3                        ; 파형
        db 00h,20h                          ; 세기 0, 세기 변화 +32
        db 18h,8ah,08h,0c8h                 ; 0E7D  표본 24개, 간격 138, 되풀이 8, 간격 변화 -56
        dw wave_0EF3                        ; 파형
        db 00h,10h                          ; 세기 0, 세기 변화 +16

;------------------------------------------------------------------------------
; 명령 04h: C9h의 한 부분
snd_04:
        db 01h,02h,07h                      ; 0E85  방식 0, 우선순위 1, 반복 2, 구간 7개
        dw dig_0E8B                         ; 구간 표
        db 0d0h                             ; 표본 사이의 기본 간격

;------------------------------------------------------------------------------
; 파형 재생 구간
dig_0E8B:
        db 0eh,0ffh,03h,80h                 ; 0E8B  표본 14개, 간격 255, 되풀이 3, 간격 변화 -128
        dw wave_0ED3                        ; 파형
        db 00h,66h                          ; 세기 0, 세기 변화 +102
        db 0eh,0c0h,03h,80h                 ; 0E93  표본 14개, 간격 192, 되풀이 3, 간격 변화 -128
        dw wave_0ED3                        ; 파형
        db 00h,66h                          ; 세기 0, 세기 변화 +102
        db 0eh,0a0h,03h,80h                 ; 0E9B  표본 14개, 간격 160, 되풀이 3, 간격 변화 -128
        dw wave_0ED3                        ; 파형
        db 00h,66h                          ; 세기 0, 세기 변화 +102
        db 0eh,80h,03h,80h                  ; 0EA3  표본 14개, 간격 128, 되풀이 3, 간격 변화 -128
        dw wave_0ED3                        ; 파형
        db 00h,66h                          ; 세기 0, 세기 변화 +102
        db 0eh,60h,03h,80h                  ; 0EAB  표본 14개, 간격 96, 되풀이 3, 간격 변화 -128
        dw wave_0ED3                        ; 파형
        db 00h,66h                          ; 세기 0, 세기 변화 +102
        db 0eh,40h,03h,80h                  ; 0EB3  표본 14개, 간격 64, 되풀이 3, 간격 변화 -128
        dw wave_0ED3                        ; 파형
        db 00h,66h                          ; 세기 0, 세기 변화 +102
        db 0eh,20h,03h,80h                  ; 0EBB  표본 14개, 간격 32, 되풀이 3, 간격 변화 -128
        dw wave_0ED3                        ; 파형
        db 00h,66h                          ; 세기 0, 세기 변화 +102

;------------------------------------------------------------------------------
; 파형 표본
wave_0EC3:
        db 80h,88h,78h,92h,6eh,9ch,64h,0a8h,58h,0b7h,49h,0c6h,3ah,0d5h,2bh,0e5h ; 0EC3  파형

;------------------------------------------------------------------------------
; 파형 표본
wave_0ED3:
        db 1bh,0f0h,10h,0fah,06h,0ffh,01h,0ffh,01h,0fah,06h,0f0h,10h,0e5h ; 0ED3  파형
        db 1bh,0d5h,2bh,0c6h,3ah,0b7h,49h,0a8h,58h,9ch,64h,92h,6eh,88h,78h,80h ; 0EE1  안 쓰이는 자리
        db 80h,80h                          ; 0EF1  안 쓰이는 자리

;------------------------------------------------------------------------------
; 파형 표본
wave_0EF3:
        db 0ffh,0ffh,0ffh,0ffh,0ffh,00h,00h,00h,00h,00h,00h,0ffh,0ffh,0ffh,00h,00h ; 0EF3  파형
        db 00h,00h,0ffh,00h,00h,0ffh,0ffh,0ffh ; 0F03  파형

;------------------------------------------------------------------------------
; 파형 표본
wave_0F0B:
        db 0a4h,0feh,00h,21h,0b3h,91h,21h,0d1h,08h,32h,81h,0ffh,60h,0c1h,20h,0e3h ; 0F0B  파형
        db 85h,02h,0a4h,28h,05h,80h,0ffh,70h,00h,14h,87h,0d4h,01h,0ffh,00h,0b5h ; 0F1B  파형
        db 28h,55h,20h,00h,02h,0a0h,02h,90h,0a8h,0f0h,02h,61h,20h,0c9h,21h,0feh ; 0F2B  파형
        db 00h,40h,85h,0e0h,00h,01h,30h,0ffh,0a4h,60h,0b4h,0f4h,22h,0ffh,20h,0dh ; 0F3B  파형

;------------------------------------------------------------------------------
; 명령 31h: C2h의 한 부분
snd_31:
        db 01h,01h,06h                      ; 0F4B  우선순위 1, 반복 1, 마디 6개
        dw mus_104A,0000h                   ; 0F4E
        db 01h                              ; 음표, 음색 변화, 반복 1
        dw mus_1060,0000h                   ; 0F53
        db 01h                              ; 음표, 음색 변화, 반복 1
        dw mus_1084,0000h                   ; 0F58
        db 01h                              ; 음표, 음색 변화, 반복 1
        dw mus_10A5,0000h                   ; 0F5D
        db 01h                              ; 음표, 음색 변화, 반복 1
        dw mus_10C5,vib_10E2                ; 0F62
        db 06h                              ; 음표, 음색 변화, 반복 6
        dw mus_10EA,vib_111C                ; 0F67
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 32h: C8h의 한 부분
snd_32:
        db 01h,01h,01h                      ; 0F6C  우선순위 1, 반복 1, 마디 1개
        dw mus_1124,vib_1151                ; 0F6F
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 33h: 뛰기와 발차기
snd_33:
        db 06h,01h,01h                      ; 0F74  우선순위 6, 반복 1, 마디 1개
        dw mus_1161,0000h                   ; 0F77
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 34h: C3h의 한 부분
snd_34:
        db 01h,01h,01h                      ; 0F7C  우선순위 1, 반복 1, 마디 1개
        dw mus_1191,vib_11B3                ; 0F7F
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 35h: C4h의 한 부분
snd_35:
        db 01h,01h,05h                      ; 0F84  우선순위 1, 반복 1, 마디 5개
        dw mus_11C3,0000h                   ; 0F87
        db 03h                              ; 음표, 음색 변화, 반복 3
        dw mus_11E7,0000h                   ; 0F8C
        db 02h                              ; 음표, 음색 변화, 반복 2
        dw mus_1205,0000h                   ; 0F91
        db 02h                              ; 음표, 음색 변화, 반복 2
        dw mus_1224,0000h                   ; 0F96
        db 03h                              ; 음표, 음색 변화, 반복 3
        dw mus_1243,0000h                   ; 0F9B
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 36h: 문서를 얻음
snd_36:
        db 05h,01h,01h                      ; 0FA0  우선순위 5, 반복 1, 마디 1개
        dw mus_12B8,0000h                   ; 0FA3
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 37h: 빨간 문으로 들어감
snd_37:
        db 05h,01h,01h                      ; 0FA8  우선순위 5, 반복 1, 마디 1개
        dw mus_12EE,vib_1332                ; 0FAB
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 38h: 갈고리
snd_38:
        db 02h,01h,02h                      ; 0FB0  우선순위 2, 반복 1, 마디 2개
        dw mus_133F,0000h                   ; 0FB3
        db 01h                              ; 음표, 음색 변화, 반복 1
        dw mus_1373,vib_139C                ; 0FB8
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 39h: 도착
snd_39:
        db 02h,01h,01h                      ; 0FBD  우선순위 2, 반복 1, 마디 1개
        dw mus_13AC,vib_139C                ; 0FC0
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 3Ah: 적이 맞음
snd_3A:
        db 06h,01h,01h                      ; 0FC5  우선순위 6, 반복 1, 마디 1개
        dw mus_13D2,0000h                   ; 0FC8
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 3Bh: C5h의 한 부분
snd_3B:
        db 02h,01h,02h                      ; 0FCD  우선순위 2, 반복 1, 마디 2개
        dw mus_1408,0000h                   ; 0FD0
        db 06h                              ; 음표, 음색 변화, 반복 6
        dw mus_144A,0000h                   ; 0FD5
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 3Ch: C7h의 한 부분
snd_3C:
        db 05h,01h,01h                      ; 0FDA  우선순위 5, 반복 1, 마디 1개
        dw mus_14AD,0000h                   ; 0FDD
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 3Dh: 보너스
snd_3D:
        db 04h,01h,01h                      ; 0FE2  우선순위 4, 반복 1, 마디 1개
        dw mus_1501,0000h                   ; 0FE5
        db 02h                              ; 음표, 음색 변화, 반복 2

;------------------------------------------------------------------------------
; 명령 3Eh: 경보음
snd_3E:
        db 03h,01h,01h                      ; 0FEA  우선순위 3, 반복 1, 마디 1개
        dw mus_1529,0000h                   ; 0FED
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 61h: C8h의 한 부분
snd_61:
        db 01h,01h,01h                      ; 0FF2  우선순위 1, 반복 1, 마디 1개
        dw mus_15F4,vib_162C                ; 0FF5
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 62h: 에스컬레이터 올라감
snd_62:
        db 01h,01h,01h                      ; 0FFA  우선순위 1, 반복 1, 마디 1개
        dw mus_163C,vib_1672                ; 0FFD
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 63h: 에스컬레이터 내려감
snd_63:
        db 01h,01h,01h                      ; 1002  우선순위 1, 반복 1, 마디 1개
        dw mus_1682,vib_16B8                ; 1005
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 64h: 엘리베이터가 움직임
snd_64:
        db 01h,01h,01h                      ; 100A  우선순위 1, 반복 1, 마디 1개
        dw mus_16C8,0000h                   ; 100D
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 65h: 엘리베이터가 멈춤
snd_65:
        db 01h,01h,01h                      ; 1012  우선순위 1, 반복 1, 마디 1개
        dw mus_1702,0000h                   ; 1015
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 66h: 발소리
snd_66:
        db 0fh,01h,01h                      ; 101A  우선순위 15, 반복 1, 마디 1개
        dw mus_1718,0000h                   ; 101D
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 67h: CAh의 한 부분
snd_67:
        db 01h,01h,01h                      ; 1022  우선순위 1, 반복 1, 마디 1개
        dw mus_173B,vib_1817                ; 1025
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 68h, 94h: C3h의 한 부분, C4h의 한 부분, C5h의 한 부분
snd_68:
        db 00h,01h,01h                      ; 102A  우선순위 0, 반복 1, 마디 1개
        dw mus_1827,0000h                   ; 102D
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 91h: 주인공의 총
snd_91:
        db 02h,01h,01h                      ; 1032  우선순위 2, 반복 1, 마디 1개
        dw mus_1831,0000h                   ; 1035
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 92h: 적의 총
snd_92:
        db 02h,01h,01h                      ; 103A  우선순위 2, 반복 1, 마디 1개
        dw mus_185B,0000h                   ; 103D
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 93h: 총알이 벽에 맞음
snd_93:
        db 02h,01h,01h                      ; 1042  우선순위 2, 반복 1, 마디 1개
        dw mus_1885,0000h                   ; 1045
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 음표 자료
mus_104A:
        db 0a8h,07h,0feh,08h,10h,0ch,03h,0dh,0dh,10h ; 104A  40틱: 믹서=254, A세기=16, 엔벨로프 주기(위)=3, 엔벨로프 모양=13, A음(아래)=48↑3/4틱
        db 30h,43h
        db 80h                              ; 1056  마디 끝
        db 0c9h,00h,00h,00h,00h,00h,00h,00h,00h ; 1057  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_1060:
        db 93h,07h,0f8h,08h,10h,09h,10h,0ah,10h,0ch ; 1060  19틱: 믹서=248, A세기=16, B세기=16, C세기=16, 엔벨로프 주기(위)=10, 엔벨로프 모양=9, A음(아래)=30, B음(아래)=32, C음(아래)=24
        db 0ah,0dh,09h,00h,1eh,02h,20h,04h,18h
        db 80h                              ; 1073  마디 끝
        ds 16,00h                           ; 1074  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_1084:
        db 90h,07h,0c7h,08h,10h,09h,10h,0ah,10h,0ch ; 1084  16틱: 믹서=199, A세기=16, B세기=16, C세기=16, 엔벨로프 주기(위)=7, 엔벨로프 모양=9, 잡음 높이=11↓3/1틱
        db 07h,0dh,09h,26h,0bh,13h
        db 80h                              ; 1094  마디 끝
        db 0d5h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h ; 1095  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_10A5:
        db 0a3h,07h,0fch,08h,0fh,09h,0fh,0ah,0fh,10h ; 10A5  35틱: 믹서=252, A세기=15, B세기=15, C세기=15, A음(아래)=179↑2/1틱, B음(아래)=179↑2/1틱
        db 0b3h,12h,12h,0b3h,12h
        db 80h                              ; 10B4  마디 끝
        ds 16,00h                           ; 10B5  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_10C5:
        db 88h,07h,0feh,08h,0eh,10h,78h,36h,09h,00h ; 10C5  8틱: 믹서=254, A세기=14, A음(아래)=120↑6/3틱, B세기=0, C세기=0
        db 0ah,00h
        db 80h                              ; 10D1  마디 끝
        db 39h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h ; 10D2  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음색 변화 표
vib_10E2:
        db 38h,11h,00h,02h                  ; 10E2  A세기 오르내림: 1틱마다 1, 한도 +0/-2
        db 00h                              ; 10E6  변화 끝
        db 00h,00h,00h                      ; 10E7  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_10EA:
        db 9dh,07h,0ffh,08h,00h,09h,00h,0ah,00h ; 10EA  29틱: 믹서=255, A세기=0, B세기=0, C세기=0
        db 9ah,07h,0f8h,08h,10h,09h,10h,0ah,10h,0bh ; 10F3  26틱: 믹서=248, A세기=16, B세기=16, C세기=16, 엔벨로프 주기=0, 엔벨로프 주기(위)=36, 엔벨로프 모양=9, A=도4, B=파3, C=파2
        db 00h,0ch,24h,0dh,09h,30h,66h,01h,32h,19h
        db 02h,34h,32h,04h
        db 94h,0dh,09h                      ; 110B  20틱: 엔벨로프 모양=9
        db 88h,0dh,09h                      ; 110E  8틱: 엔벨로프 모양=9
        db 0ach,0dh,09h                     ; 1111  44틱: 엔벨로프 모양=9
        db 80h                              ; 1114  마디 끝
        db 5ch,00h,00h,00h,00h,00h,00h      ; 1115  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음색 변화 표
vib_111C:
        db 0b0h,12h,03h,03h                 ; 111C  A음(아래) 오르내림: 1틱마다 2, 한도 +3/-3
        db 00h                              ; 1120  변화 끝
        db 00h,00h,00h                      ; 1121  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_1124:
        db 0a8h,07h,0ffh,08h,00h,09h,00h,0ah,00h ; 1124  40틱: 믹서=255, A세기=0, B세기=0, C세기=0
        db 0a8h,07h,0fch,08h,0fh,09h,0fh,0ah,00h,30h ; 112D  40틱: 믹서=252, A세기=15, B세기=15, C세기=0, A=솔#7, B=파#7
        db 1ch,00h,32h,20h,00h
        db 0c0h,08h,10h,09h,10h,0bh,00h,0ch,20h,0dh ; 113C  64틱: A세기=16, B세기=16, 엔벨로프 주기=0, 엔벨로프 주기(위)=32, 엔벨로프 모양=9
        db 09h
        db 80h                              ; 1147  마디 끝
        ds 9,00h                            ; 1148  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음색 변화 표
vib_1151:
        db 0b0h,14h,02h,08h                 ; 1151  A음(아래) 오르내림: 1틱마다 4, 한도 +2/-8
        db 0b2h,13h,02h,07h                 ; 1155  B음(아래) 오르내림: 1틱마다 3, 한도 +2/-7
        db 00h                              ; 1159  변화 끝
        ds 7,00h                            ; 115A  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_1161:
        db 83h,07h,0feh,08h,10h,0ch,08h,0dh,09h,00h ; 1161  3틱: 믹서=254, A세기=16, 엔벨로프 주기(위)=8, 엔벨로프 모양=9, A음(아래)=179
        db 0b3h
        db 84h,0dh,09h                      ; 116C  4틱: 엔벨로프 모양=9
        db 82h,0dh,09h,00h,86h              ; 116F  2틱: 엔벨로프 모양=9, A음(아래)=134
        db 82h,0dh,09h,00h,78h              ; 1174  2틱: 엔벨로프 모양=9, A음(아래)=120
        db 8ah,0dh,09h,00h,6bh,0ch,10h      ; 1179  10틱: 엔벨로프 모양=9, A음(아래)=107, 엔벨로프 주기(위)=16
        db 80h                              ; 1180  마디 끝
        ds 16,00h                           ; 1181  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_1191:
        db 0f0h,07h,0fch,08h,10h,09h,10h,0ch,40h,0dh ; 1191  112틱: 믹서=252, A세기=16, B세기=16, 엔벨로프 주기(위)=64, 엔벨로프 모양=9, A음(아래)=95↑1/3틱, B음(아래)=94↑1/3틱
        db 09h,10h,5fh,31h,12h,5eh,31h
        db 80h                              ; 11A2  마디 끝
        ds 16,00h                           ; 11A3  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음색 변화 표
vib_11B3:
        db 0b0h,12h,00h,02h                 ; 11B3  A음(아래) 오르내림: 1틱마다 2, 한도 +0/-2
        db 0b2h,12h,00h,02h                 ; 11B7  B음(아래) 오르내림: 1틱마다 2, 한도 +0/-2
        db 00h                              ; 11BB  변화 끝
        ds 7,00h                            ; 11BC  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_11C3:
        db 83h,07h,0fch,08h,10h,09h,10h,0bh,0f0h,0ch ; 11C3  3틱: 믹서=252, A세기=16, B세기=16, 엔벨로프 주기=240, 엔벨로프 주기(위)=3, 엔벨로프 모양=9, A=도6, B=도7
        db 03h,0dh,09h,30h,5ah,00h,32h,2dh,00h
        db 80h                              ; 11D6  마디 끝
        ds 16,00h                           ; 11D7  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_11E7:
        db 84h,07h,0fch,08h,10h,09h,10h,0dh,09h,00h ; 11E7  4틱: 믹서=252, A세기=16, B세기=16, 엔벨로프 모양=9, A음(아래)=85, B음(아래)=42
        db 55h,02h,2ah
        db 80h                              ; 11F4  마디 끝
        ds 16,00h                           ; 11F5  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_1205:
        db 84h,0dh,09h,00h,0c9h,02h,65h     ; 1205  4틱: 엔벨로프 모양=9, A음(아래)=201, B음(아래)=101
        db 84h,0dh,09h,00h,0beh,02h,5fh     ; 120C  4틱: 엔벨로프 모양=9, A음(아래)=190, B음(아래)=95
        db 80h                              ; 1213  마디 끝
        db 0ebh,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h ; 1214  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_1224:
        db 83h,0dh,09h,00h,0b3h,02h,5ah     ; 1224  3틱: 엔벨로프 모양=9, A음(아래)=179, B음(아래)=90
        db 83h,0dh,09h,00h,0a9h,02h,55h     ; 122B  3틱: 엔벨로프 모양=9, A음(아래)=169, B음(아래)=85
        db 80h                              ; 1232  마디 끝
        db 0d1h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h ; 1233  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_1243:
        db 82h,0dh,09h,00h,0a0h,02h,50h     ; 1243  2틱: 엔벨로프 모양=9, A음(아래)=160, B음(아래)=80
        db 82h,0dh,09h,00h,97h,02h,4bh      ; 124A  2틱: 엔벨로프 모양=9, A음(아래)=151, B음(아래)=75
        db 82h,0dh,09h,00h,0a0h,02h,50h     ; 1251  2틱: 엔벨로프 모양=9, A음(아래)=160, B음(아래)=80
        db 82h,0dh,09h,00h,97h,02h,4bh      ; 1258  2틱: 엔벨로프 모양=9, A음(아래)=151, B음(아래)=75
        db 82h,0dh,09h,00h,8eh,02h,47h      ; 125F  2틱: 엔벨로프 모양=9, A음(아래)=142, B음(아래)=71
        db 82h,0dh,09h,00h,86h,02h,43h      ; 1266  2틱: 엔벨로프 모양=9, A음(아래)=134, B음(아래)=67
        db 82h,0dh,09h,00h,7fh,02h,3fh      ; 126D  2틱: 엔벨로프 모양=9, A음(아래)=127, B음(아래)=63
        db 82h,0dh,09h,00h,78h,02h,3ch      ; 1274  2틱: 엔벨로프 모양=9, A음(아래)=120, B음(아래)=60
        db 81h,0dh,09h,00h,0a0h,02h,50h     ; 127B  1틱: 엔벨로프 모양=9, A음(아래)=160, B음(아래)=80
        db 81h,0dh,09h,00h,97h,02h,4bh      ; 1282  1틱: 엔벨로프 모양=9, A음(아래)=151, B음(아래)=75
        db 81h,0dh,09h,00h,8eh,02h,47h      ; 1289  1틱: 엔벨로프 모양=9, A음(아래)=142, B음(아래)=71
        db 81h,0dh,09h,00h,7fh,02h,3fh      ; 1290  1틱: 엔벨로프 모양=9, A음(아래)=127, B음(아래)=63
        db 87h,0dh,09h,00h,0a0h,02h,50h     ; 1297  7틱: 엔벨로프 모양=9, A음(아래)=160, B음(아래)=80
        db 98h,0dh,09h,0ch,08h,00h,2dh,02h,3ch ; 129E  24틱: 엔벨로프 모양=9, 엔벨로프 주기(위)=8, A음(아래)=45, B음(아래)=60
        db 80h                              ; 12A7  마디 끝
        db 22h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h ; 12A8  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_12B8:
        db 84h,07h,0f8h,08h,10h,09h,10h,0ah,10h,0ch ; 12B8  4틱: 믹서=248, A세기=16, B세기=16, C세기=16, 엔벨로프 주기(위)=10, 엔벨로프 모양=9, A=라#5, B=라#5, C=파#5
        db 0ah,0dh,09h,30h,65h,00h,32h,64h,00h,34h
        db 7fh,00h
        db 84h,0dh,09h                      ; 12CE  4틱: 엔벨로프 모양=9
        db 84h,0dh,09h                      ; 12D1  4틱: 엔벨로프 모양=9
        db 8ah,0dh,09h                      ; 12D4  10틱: 엔벨로프 모양=9
        db 84h,0dh,09h                      ; 12D7  4틱: 엔벨로프 모양=9
        db 8ch,0dh,09h                      ; 12DA  12틱: 엔벨로프 모양=9
        db 80h                              ; 12DD  마디 끝
        ds 16,00h                           ; 12DE  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_12EE:
        db 87h,07h,0fch,08h,10h,09h,10h,0ah,00h,0bh ; 12EE  7틱: 믹서=252, A세기=16, B세기=16, C세기=0, 엔벨로프 주기=0, 엔벨로프 주기(위)=16, 엔벨로프 모양=9, A=라3, B=라2
        db 00h,0ch,10h,0dh,09h,30h,0aah,01h,32h,54h
        db 03h
        db 87h,0dh,09h,00h,66h,02h,0cdh,03h,02h ; 1303  7틱: 엔벨로프 모양=9, A음(아래)=102, B음(아래)=205, B음(위)=2
        db 85h,0dh,09h,00h,7ch,02h,0f7h     ; 130C  5틱: 엔벨로프 모양=9, A음(아래)=124, B음(아래)=247
        db 86h,0dh,09h,00h,3fh,02h,7eh      ; 1313  6틱: 엔벨로프 모양=9, A음(아래)=63, B음(아래)=126
        db 8ah,0dh,09h,00h,52h,02h,0a4h     ; 131A  10틱: 엔벨로프 모양=9, A음(아래)=82, B음(아래)=164
        db 80h                              ; 1321  마디 끝
        ds 16,00h                           ; 1322  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음색 변화 표
vib_1332:
        db 0b0h,25h,05h,05h                 ; 1332  A음(아래) 오르내림: 2틱마다 5, 한도 +5/-5
        db 0b2h,2bh,0bh,0bh                 ; 1336  B음(아래) 오르내림: 2틱마다 11, 한도 +11/-11
        db 00h                              ; 133A  변화 끝
        ds 4,00h                            ; 133B  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_133F:
        db 81h,07h,0feh,08h,10h,09h,00h,0ah,00h,0bh ; 133F  1틱: 믹서=254, A세기=16, B세기=0, C세기=0, 엔벨로프 주기=0, 엔벨로프 주기(위)=4, 엔벨로프 모양=9, A=파#5
        db 00h,0ch,04h,0dh,09h,30h,80h,00h
        db 82h,0dh,09h,00h,70h              ; 1351  2틱: 엔벨로프 모양=9, A음(아래)=112
        db 8ah,0dh,09h,00h,78h,0ch,0ch      ; 1356  10틱: 엔벨로프 모양=9, A음(아래)=120, 엔벨로프 주기(위)=12
        db 0a8h,07h,0ffh,08h,00h            ; 135D  40틱: 믹서=255, A세기=0
        db 80h                              ; 1362  마디 끝
        db 0e6h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h ; 1363  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_1373:
        db 0ffh,07h,0fch,08h,10h,09h,10h,0ah,00h,0bh ; 1373  127틱: 믹서=252, A세기=16, B세기=16, C세기=0, 엔벨로프 주기=0, 엔벨로프 주기(위)=5, 엔벨로프 모양=13, A=미5, B=미5
        db 00h,0ch,05h,0dh,0dh,30h,8ch,00h,32h,90h
        db 00h
        db 0ffh                             ; 1388  127틱: 그대로
        db 0ffh                             ; 1389  127틱: 그대로
        db 0ffh                             ; 138A  127틱: 그대로
        db 80h                              ; 138B  마디 끝
        db 5eh,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h ; 138C  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음색 변화 표
vib_139C:
        db 0b0h,1ah,0ah,0ah                 ; 139C  A음(아래) 오르내림: 1틱마다 10, 한도 +10/-10
        db 0c2h,15h,05h,05h                 ; 13A0  B음(아래) 오르내림: 1틱마다 5, 한도 +5/-5
        db 00h                              ; 13A4  변화 끝
        ds 7,00h                            ; 13A5  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_13AC:
        db 0c0h,07h,0fch,08h,10h,09h,10h,0ah,00h,0bh ; 13AC  64틱: 믹서=252, A세기=16, B세기=16, C세기=0, 엔벨로프 주기=0, 엔벨로프 주기(위)=32, 엔벨로프 모양=9, A=미5, B=미5
        db 00h,0ch,20h,0dh,09h,30h,8ch,00h,32h,90h
        db 00h
        db 80h                              ; 13C1  마디 끝
        ds 16,00h                           ; 13C2  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_13D2:
        db 81h,07h,0c0h,08h,10h,09h,10h,0ah,10h,0bh ; 13D2  1틱: 믹서=192, A세기=16, B세기=16, C세기=16, 엔벨로프 주기=0, 엔벨로프 주기(위)=1, 엔벨로프 모양=9, A음(아래)=102, A음(위)=1, B음(아래)=205, B음(위)=2, C음(아래)=57, C음(위)=2, 잡음 높이=31
        db 00h,0ch,01h,0dh,09h,00h,66h,01h,01h,02h
        db 0cdh,03h,02h,04h,39h,05h,02h,06h,1fh
        db 0b0h,20h,60h,13h,0ch,03h,0dh,09h ; 13EF  48틱: A음(아래)=96↓3/1틱, 엔벨로프 주기(위)=3, 엔벨로프 모양=9
        db 88h,07h,0feh,09h,00h,0ah,00h,20h,60h,14h ; 13F7  8틱: 믹서=254, B세기=0, C세기=0, A음(아래)=96↓4/1틱, 엔벨로프 주기(위)=4, 엔벨로프 모양=9, A음(위)=0
        db 0ch,04h,0dh,09h,01h,00h
        db 80h                              ; 1407  마디 끝

;------------------------------------------------------------------------------
; 음표 자료
mus_1408:
        db 81h,07h,0fch,08h,0fh,09h,0fh,0ah,00h,30h ; 1408  1틱: 믹서=252, A세기=15, B세기=15, C세기=0, A=도3, B=도4
        db 0cdh,02h,32h,66h,01h
        db 82h,00h,0a4h,02h,52h             ; 1417  2틱: A음(아래)=164, B음(아래)=82
        db 82h,00h,7eh,02h,3fh              ; 141C  2틱: A음(아래)=126, B음(아래)=63
        db 81h,00h,5bh,02h,2dh              ; 1421  1틱: A음(아래)=91, B음(아래)=45
        db 81h,00h,39h,02h,1ch              ; 1426  1틱: A음(아래)=57, B음(아래)=28
        db 81h,00h,19h,02h,0ch              ; 142B  1틱: A음(아래)=25, B음(아래)=12
        db 82h,00h,99h,01h,05h,02h,0cdh,03h,02h ; 1430  2틱: A음(아래)=153, A음(위)=5, B음(아래)=205, B음(위)=2
        db 80h                              ; 1439  마디 끝
        ds 16,00h                           ; 143A  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_144A:
        db 81h,00h,5bh,01h,02h,02h,2dh,03h,01h ; 144A  1틱: A음(아래)=91, A음(위)=2, B음(아래)=45, B음(위)=1
        db 81h,00h,39h,02h,1ch              ; 1453  1틱: A음(아래)=57, B음(아래)=28
        db 81h,00h,19h,02h,0ch              ; 1458  1틱: A음(아래)=25, B음(아래)=12
        db 81h,00h,0fbh,01h,01h,02h,0fdh,03h,00h ; 145D  1틱: A음(아래)=251, A음(위)=1, B음(아래)=253, B음(위)=0
        db 81h,00h,0deh,02h,0efh            ; 1466  1틱: A음(아래)=222, B음(아래)=239
        db 81h,00h,0c3h,02h,0e2h            ; 146B  1틱: A음(아래)=195, B음(아래)=226
        db 81h,00h,0fbh,02h,0fdh            ; 1470  1틱: A음(아래)=251, B음(아래)=253
        db 81h,00h,0deh,02h,0efh            ; 1475  1틱: A음(아래)=222, B음(아래)=239
        db 81h,00h,0c3h,02h,0e2h            ; 147A  1틱: A음(아래)=195, B음(아래)=226
        db 81h,00h,0aah,02h,0d5h            ; 147F  1틱: A음(아래)=170, B음(아래)=213
        db 81h,00h,92h,02h,0c9h             ; 1484  1틱: A음(아래)=146, B음(아래)=201
        db 81h,00h,7ch,02h,0beh             ; 1489  1틱: A음(아래)=124, B음(아래)=190
        db 82h,00h,5ah,01h,00h,02h,2dh      ; 148E  2틱: A음(아래)=90, A음(위)=0, B음(아래)=45
        db 85h,30h,0cdh,02h,32h,0deh,01h    ; 1495  5틱: A=도3, B=솔3
        db 80h                              ; 149C  마디 끝
        db 20h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h ; 149D  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_14AD:
        db 83h,07h,0c7h,08h,10h,09h,10h,0ah,10h,0bh ; 14AD  3틱: 믹서=199, A세기=16, B세기=16, C세기=16, 엔벨로프 주기=192, 엔벨로프 주기(위)=1, 엔벨로프 모양=9, 잡음 높이=16
        db 0c0h,0ch,01h,0dh,09h,06h,10h
        db 0ach,07h,0feh,09h,00h,0ah,00h,0ch,01h,0dh ; 14BE  44틱: 믹서=254, B세기=0, C세기=0, 엔벨로프 주기(위)=1, 엔벨로프 모양=13, A음(아래)=80↑1/1틱, A음(위)=0
        db 0dh,10h,50h,11h,01h,00h
        db 82h,07h,0c7h,09h,10h,0ah,10h,0ch,00h,0dh ; 14CE  2틱: 믹서=199, B세기=16, C세기=16, 엔벨로프 주기(위)=0, 엔벨로프 모양=9, 잡음 높이=31
        db 09h,06h,1fh
        db 0a8h,07h,0f5h,09h,10h,0ah,00h,0bh,00h,0ch ; 14DB  40틱: 믹서=245, B세기=16, C세기=0, 엔벨로프 주기=0, 엔벨로프 주기(위)=32, 엔벨로프 모양=9, 잡음 높이=8↓1/4틱, B음(위)=0, B음(아래)=16↑2/4틱
        db 20h,0dh,09h,26h,08h,41h,03h,00h,12h,10h
        db 42h
        db 80h                              ; 14F0  마디 끝
        ds 16,00h                           ; 14F1  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_1501:
        db 86h,07h,0fch,08h,10h,09h,10h,0ah,00h,0bh ; 1501  6틱: 믹서=252, A세기=16, B세기=16, C세기=0, 엔벨로프 주기=0, 엔벨로프 주기(위)=2, 엔벨로프 모양=14, A음(아래)=120↓2/1틱, B음(아래)=118↓2/1틱
        db 00h,0ch,02h,0dh,0eh,20h,78h,12h,22h,76h
        db 12h
        db 86h,0dh,0eh,20h,6bh,12h,22h,69h,12h ; 1516  6틱: 엔벨로프 모양=14, A음(아래)=107↓2/1틱, B음(아래)=105↓2/1틱
        db 86h,0dh,0eh,20h,5fh,12h,22h,5dh,12h ; 151F  6틱: 엔벨로프 모양=14, A음(아래)=95↓2/1틱, B음(아래)=93↓2/1틱
        db 80h                              ; 1528  마디 끝

;------------------------------------------------------------------------------
; 음표 자료
mus_1529:
        db 82h,07h,0f8h,08h,05h,09h,05h,0ah,05h,30h ; 1529  2틱: 믹서=248, A세기=5, B세기=5, C세기=5, A=도3, B=도4, C음(아래)=179
        db 0cdh,02h,32h,66h,01h,04h,0b3h
        db 90h,20h,39h,1fh,22h,1ch,18h,24h,8eh,14h ; 153A  16틱: A음(아래)=57↓15/1틱, B음(아래)=28↓8/1틱, C음(아래)=142↓4/1틱
        db 82h,08h,07h,09h,07h,0ah,07h,30h,0cdh,02h ; 1544  2틱: A세기=7, B세기=7, C세기=7, A=도3, B=도4, C음(아래)=179
        db 32h,66h,01h,04h,0b3h
        db 90h,20h,39h,1fh,22h,1ch,18h,24h,8eh,14h ; 1553  16틱: A음(아래)=57↓15/1틱, B음(아래)=28↓8/1틱, C음(아래)=142↓4/1틱
        db 82h,08h,08h,09h,08h,0ah,08h,30h,0cdh,02h ; 155D  2틱: A세기=8, B세기=8, C세기=8, A=도3, B=도4, C음(아래)=179
        db 32h,66h,01h,04h,0b3h
        db 90h,20h,39h,1fh,22h,1ch,18h,24h,8eh,14h ; 156C  16틱: A음(아래)=57↓15/1틱, B음(아래)=28↓8/1틱, C음(아래)=142↓4/1틱
        db 82h,08h,09h,09h,09h,0ah,09h,30h,0cdh,02h ; 1576  2틱: A세기=9, B세기=9, C세기=9, A=도3, B=도4, C음(아래)=179
        db 32h,66h,01h,04h,0b3h
        db 90h,20h,39h,1fh,22h,1ch,18h,24h,8eh,14h ; 1585  16틱: A음(아래)=57↓15/1틱, B음(아래)=28↓8/1틱, C음(아래)=142↓4/1틱
        db 82h,08h,0ah,09h,0ah,0ah,0ah,30h,0cdh,02h ; 158F  2틱: A세기=10, B세기=10, C세기=10, A=도3, B=도4, C음(아래)=179
        db 32h,66h,01h,04h,0b3h
        db 90h,20h,39h,1fh,22h,1ch,18h,24h,8eh,14h ; 159E  16틱: A음(아래)=57↓15/1틱, B음(아래)=28↓8/1틱, C음(아래)=142↓4/1틱
        db 82h,08h,0ch,09h,0ch,0ah,0ch,30h,0cdh,02h ; 15A8  2틱: A세기=12, B세기=12, C세기=12, A=도3, B=도4, C음(아래)=179
        db 32h,66h,01h,04h,0b3h
        db 90h,20h,39h,1fh,22h,1ch,18h,24h,8eh,14h ; 15B7  16틱: A음(아래)=57↓15/1틱, B음(아래)=28↓8/1틱, C음(아래)=142↓4/1틱
        db 82h,08h,0eh,09h,0eh,0ah,0eh,30h,0cdh,02h ; 15C1  2틱: A세기=14, B세기=14, C세기=14, A=도3, B=도4, C음(아래)=179
        db 32h,66h,01h,04h,0b3h
        db 90h,20h,39h,1fh,22h,1ch,18h,24h,8eh,14h ; 15D0  16틱: A음(아래)=57↓15/1틱, B음(아래)=28↓8/1틱, C음(아래)=142↓4/1틱
        db 82h,08h,0fh,09h,0fh,0ah,0fh,30h,0cdh,02h ; 15DA  2틱: A세기=15, B세기=15, C세기=15, A=도3, B=도4, C음(아래)=179
        db 32h,66h,01h,04h,0b3h
        db 90h,20h,39h,1fh,22h,1ch,18h,24h,8eh,14h ; 15E9  16틱: A음(아래)=57↓15/1틱, B음(아래)=28↓8/1틱, C음(아래)=142↓4/1틱
        db 80h                              ; 15F3  마디 끝

;------------------------------------------------------------------------------
; 음표 자료
mus_15F4:
        db 0e0h,07h,0ffh,08h,00h,09h,00h,0ah,00h ; 15F4  96틱: 믹서=255, A세기=0, B세기=0, C세기=0
        db 84h,07h,0f8h,08h,10h,09h,10h,0ah,10h,0bh ; 15FD  4틱: 믹서=248, A세기=16, B세기=16, C세기=16, 엔벨로프 주기=0, 엔벨로프 주기(위)=12, 엔벨로프 모양=9, A=레#6, B=레#6, C=레6
        db 00h,0ch,0ch,0dh,09h,30h,4dh,00h,32h,4ah
        db 00h,34h,50h,00h
        db 84h,0dh,09h                      ; 1615  4틱: 엔벨로프 모양=9
        db 84h,0dh,09h                      ; 1618  4틱: 엔벨로프 모양=9
        db 80h                              ; 161B  마디 끝
        db 8bh,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h ; 161C  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음색 변화 표
vib_162C:
        db 0b0h,16h,04h,00h                 ; 162C  A음(아래) 오르내림: 1틱마다 6, 한도 +4/-0
        db 0b2h,16h,07h,00h                 ; 1630  B음(아래) 오르내림: 1틱마다 6, 한도 +7/-0
        db 0b4h,16h,06h,00h                 ; 1634  C음(아래) 오르내림: 1틱마다 6, 한도 +6/-0
        db 00h                              ; 1638  변화 끝
        db 00h,00h,00h                      ; 1639  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_163C:
        db 8ah,07h,0fch,08h,0fh,09h,0fh,0ah,00h,20h ; 163C  10틱: 믹서=252, A세기=15, B세기=15, C세기=0, A음(아래)=225↓8/1틱, A음(위)=1, B음(아래)=211↓8/1틱, B음(위)=1
        db 0e1h,18h,01h,01h,22h,0d3h,18h,03h,01h
        db 0d0h,00h,0a1h,02h,93h            ; 164F  80틱: A음(아래)=161, B음(아래)=147
        db 8ah,10h,0a1h,18h,12h,93h,18h,28h,0fh,21h ; 1654  10틱: A음(아래)=161↑8/1틱, B음(아래)=147↑8/1틱, A세기=15↓1/2틱, B세기=15↓1/2틱
        db 29h,0fh,21h
        db 80h                              ; 1661  마디 끝
        ds 16,00h                           ; 1662  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음색 변화 표
vib_1672:
        db 0b0h,26h,06h,06h                 ; 1672  A음(아래) 오르내림: 2틱마다 6, 한도 +6/-6
        db 0b2h,26h,06h,06h                 ; 1676  B음(아래) 오르내림: 2틱마다 6, 한도 +6/-6
        db 00h                              ; 167A  변화 끝
        ds 7,00h                            ; 167B  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_1682:
        db 8ah,07h,0fch,08h,0fh,09h,0fh,0ah,00h,10h ; 1682  10틱: 믹서=252, A세기=15, B세기=15, C세기=0, A음(아래)=129↑8/1틱, A음(위)=1, B음(아래)=115↑8/1틱, B음(위)=1
        db 81h,18h,01h,01h,12h,73h,18h,03h,01h
        db 0d0h,00h,0c1h,02h,0b3h           ; 1695  80틱: A음(아래)=193, B음(아래)=179
        db 8ah,10h,0c1h,18h,12h,0b3h,18h,28h,0fh,21h ; 169A  10틱: A음(아래)=193↑8/1틱, B음(아래)=179↑8/1틱, A세기=15↓1/2틱, B세기=15↓1/2틱
        db 29h,0fh,21h
        db 80h                              ; 16A7  마디 끝
        ds 16,00h                           ; 16A8  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음색 변화 표
vib_16B8:
        db 0c0h,26h,06h,06h                 ; 16B8  A음(아래) 오르내림: 2틱마다 6, 한도 +6/-6
        db 0c2h,26h,06h,06h                 ; 16BC  B음(아래) 오르내림: 2틱마다 6, 한도 +6/-6
        db 00h                              ; 16C0  변화 끝
        ds 7,00h                            ; 16C1  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_16C8:
        db 86h,07h,0fch,08h,10h,09h,10h,0ah,00h,0bh ; 16C8  6틱: 믹서=252, A세기=16, B세기=16, C세기=0, 엔벨로프 주기=0, 엔벨로프 주기(위)=5, 엔벨로프 모양=13, A음(아래)=150↓2/1틱, B음(아래)=160↓2/1틱, A음(위)=1, B음(위)=1
        db 00h,0ch,05h,0dh,0dh,20h,96h,12h,22h,0a0h
        db 12h,01h,01h,03h,01h
        db 94h,08h,0bh,09h,0bh              ; 16E1  20틱: A세기=11, B세기=11
        db 0ffh,00h,66h,02h,70h             ; 16E6  127틱: A음(아래)=102, B음(아래)=112
        db 0ffh                             ; 16EB  127틱: 그대로
        db 0ffh                             ; 16EC  127틱: 그대로
        db 0ffh                             ; 16ED  127틱: 그대로
        db 0ffh                             ; 16EE  127틱: 그대로
        db 0ffh                             ; 16EF  127틱: 그대로
        db 0ffh                             ; 16F0  127틱: 그대로
        db 80h                              ; 16F1  마디 끝
        ds 16,00h                           ; 16F2  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_1702:
        db 8bh,07h,0fch,28h,0bh,11h,29h,0bh,11h,0ah ; 1702  11틱: 믹서=252, A세기=11↓1/1틱, B세기=11↓1/1틱, C세기=0, A음(아래)=102↑6/1틱, B음(아래)=112↑6/1틱, A음(위)=1, B음(위)=1
        db 00h,10h,66h,16h,12h,70h,16h,01h,01h,03h
        db 01h
        db 80h                              ; 1717  마디 끝

;------------------------------------------------------------------------------
; 음표 자료
mus_1718:
        db 81h,07h,0feh,08h,10h,09h,00h,0ah,00h,0bh ; 1718  1틱: 믹서=254, A세기=16, B세기=0, C세기=0, 엔벨로프 주기=192, 엔벨로프 주기(위)=0, 엔벨로프 모양=9, A=라#5
        db 0c0h,0ch,00h,0dh,09h,30h,63h,00h
        db 80h                              ; 172A  마디 끝
        db 4fh,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h ; 172B  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_173B:
        db 85h,07h,0f8h,08h,10h,09h,10h,0ah,10h,0bh ; 173B  5틱: 믹서=248, A세기=16, B세기=16, C세기=16, 엔벨로프 주기=0, 엔벨로프 주기(위)=6, 엔벨로프 모양=9, A=도5, B=도4, C=라3
        db 00h,0ch,06h,0dh,09h,30h,0b3h,00h,32h,66h
        db 01h,34h,0aah,01h
        db 85h,0dh,09h,00h,0d5h,02h,0aah,04h,0fbh ; 1753  5틱: 엔벨로프 모양=9, A음(아래)=213, B음(아래)=170, C음(아래)=251
        db 85h,0dh,00h,00h,0b3h,02h,66h,34h,0aah,01h ; 175C  5틱: 엔벨로프 모양=0, A음(아래)=179, B음(아래)=102, C=라3
        db 84h,0dh,00h,00h,97h,02h,2dh,04h,3fh ; 1766  4틱: 엔벨로프 모양=0, A음(아래)=151, B음(아래)=45, C음(아래)=63
        db 84h,0dh,09h,00h,0b3h,02h,66h,04h,0aah ; 176F  4틱: 엔벨로프 모양=9, A음(아래)=179, B음(아래)=102, C음(아래)=170
        db 84h,0dh,09h,00h,97h,02h,2dh,04h,66h ; 1778  4틱: 엔벨로프 모양=9, A음(아래)=151, B음(아래)=45, C음(아래)=102
        db 84h,0dh,09h,00h,7fh,32h,0fdh,00h,04h,2dh ; 1781  4틱: 엔벨로프 모양=9, A음(아래)=127, B=파#4, C음(아래)=45
        db 84h,0dh,09h,00h,97h,32h,2dh,01h,04h,66h ; 178B  4틱: 엔벨로프 모양=9, A음(아래)=151, B=레#4, C음(아래)=102
        db 84h,0dh,09h,00h,7fh,32h,0fdh,00h,04h,2dh ; 1795  4틱: 엔벨로프 모양=9, A음(아래)=127, B=파#4, C음(아래)=45
        db 84h,0dh,09h,00h,6bh,32h,0d5h,00h,34h,0fdh ; 179F  4틱: 엔벨로프 모양=9, A음(아래)=107, B=라4, C=파#4
        db 00h
        db 84h,0dh,09h,00h,7fh,02h,0fdh,34h,2dh,01h ; 17AA  4틱: 엔벨로프 모양=9, A음(아래)=127, B음(아래)=253, C=레#4
        db 84h,0dh,00h,00h,6bh,32h,0d5h,00h,34h,0fdh ; 17B4  4틱: 엔벨로프 모양=0, A음(아래)=107, B=라4, C=파#4
        db 00h
        db 82h,0dh,09h,00h,5ah,02h,0b3h,34h,0d5h,00h ; 17BF  2틱: 엔벨로프 모양=9, A음(아래)=90, B음(아래)=179, C=라4
        db 82h,0dh,09h,00h,6bh,02h,0d5h,34h,0fdh,00h ; 17C9  2틱: 엔벨로프 모양=9, A음(아래)=107, B음(아래)=213, C=파#4
        db 82h,0dh,09h,00h,5ah,02h,0b3h,34h,0d5h,00h ; 17D3  2틱: 엔벨로프 모양=9, A음(아래)=90, B음(아래)=179, C=라4
        db 82h,0dh,09h,00h,4bh,02h,97h,04h,0b3h ; 17DD  2틱: 엔벨로프 모양=9, A음(아래)=75, B음(아래)=151, C음(아래)=179
        db 82h,0dh,09h,00h,5ah,02h,0b3h,04h,0d5h ; 17E6  2틱: 엔벨로프 모양=9, A음(아래)=90, B음(아래)=179, C음(아래)=213
        db 82h,0dh,09h,00h,4bh,02h,97h,04h,0b3h ; 17EF  2틱: 엔벨로프 모양=9, A음(아래)=75, B음(아래)=151, C음(아래)=179
        db 0e0h,0ch,40h,0dh,09h,10h,3fh,12h,12h,7fh ; 17F8  96틱: 엔벨로프 주기(위)=64, 엔벨로프 모양=9, A음(아래)=63↑2/1틱, B음(아래)=127↑2/1틱, C음(아래)=151↑2/1틱
        db 12h,14h,97h,12h
        db 80h                              ; 1806  마디 끝
        ds 16,00h                           ; 1807  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음색 변화 표
vib_1817:
        db 90h,11h,02h,02h                  ; 1817  A음(아래) 올라가다 내려앉음: 1틱마다 1, 한도 +2/-2
        db 92h,32h,03h,03h                  ; 181B  B음(아래) 올라가다 내려앉음: 3틱마다 2, 한도 +3/-3
        db 94h,12h,06h,06h                  ; 181F  C음(아래) 올라가다 내려앉음: 1틱마다 2, 한도 +6/-6
        db 00h                              ; 1823  변화 끝
        db 00h,00h,00h                      ; 1824  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_1827:
        db 0c5h,07h,0ffh,08h,00h,09h,00h,0ah,00h ; 1827  69틱: 믹서=255, A세기=0, B세기=0, C세기=0
        db 80h                              ; 1830  마디 끝

;------------------------------------------------------------------------------
; 음표 자료
mus_1831:
        db 98h,07h,0e4h,28h,0bh,21h,29h,0bh,21h,0ah ; 1831  24틱: 믹서=228, A세기=11↓1/2틱, B세기=11↓1/2틱, C세기=0, A음(아래)=38↓1/4틱, B음(아래)=39↓1/4틱, A음(위)=0, B음(위)=0, 잡음 높이=9, 포트A=0
        db 00h,20h,26h,41h,22h,27h,41h,01h,00h,03h
        db 00h,06h,09h,0eh,00h
        db 80h                              ; 184A  마디 끝
        ds 16,00h                           ; 184B  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_185B:
        db 94h,07h,0f4h,28h,0ah,21h,29h,0ah,21h,0ah ; 185B  20틱: 믹서=244, A세기=10↓1/2틱, B세기=10↓1/2틱, C세기=0, A음(아래)=46↓1/4틱, B음(아래)=47↓1/4틱, A음(위)=0, B음(위)=0, 잡음 높이=9, 포트A=0
        db 00h,20h,2eh,41h,22h,2fh,41h,01h,00h,03h
        db 00h,06h,09h,0eh,00h
        db 80h                              ; 1874  마디 끝
        ds 16,00h                           ; 1875  안 쓰이는 자리

;------------------------------------------------------------------------------
; 음표 자료
mus_1885:
        db 89h,07h,0e0h,28h,09h,11h,29h,09h,11h,2ah ; 1885  9틱: 믹서=224, A세기=9↓1/1틱, B세기=9↓1/1틱, C세기=9↓1/1틱, 엔벨로프 주기=0, 엔벨로프 주기(위)=8, 엔벨로프 모양=9, A=시7, B=라7, C=파#7, 잡음 높이=10, 포트A=0
        db 09h,11h,0bh,00h,0ch,08h,0dh,09h,30h,18h
        db 00h,32h,1ah,00h,34h,20h,00h,06h,0ah,0eh
        db 00h
        db 80h                              ; 18A4  마디 끝

;==============================================================================
; 남은 자리
;==============================================================================

;------------------------------------------------------------------------------
; [찌꺼기] 어디서도 부르지 않는 효과음 자료의 조각 셋
leftover:
        db 80h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h ; 18A5
        db 00h,21h,29h,0bh,21h,0ah,00h,20h,26h,41h,22h,27h,41h,01h,00h,03h ; 18B5
        db 00h,06h,09h,0eh,00h,80h,00h,00h,00h,00h,00h,00h,00h,00h,00h,00h ; 18C5
        db 00h,00h,00h,00h,00h,00h,94h,07h,0f4h,28h,0ah,21h,29h,0ah,21h,0ah ; 18D5
        db 00h,20h,2eh,41h,22h,2fh,41h,01h,00h,03h,00h,06h,09h,0eh,00h,80h ; 18E5

;------------------------------------------------------------------------------
; 빈 자리
pad_end:
        ds 1803,00h                         ; 18F5
        end
