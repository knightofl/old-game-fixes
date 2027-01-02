; PC 엔진 하드웨어. 입출력 페이지는 io_on 과 io_off 사이에서만 $0000에 있다. 작업 RAM 8 KB는 언제나 $2000에도 보인다(R + 주소)
VDC_REG  = $0000                ; VDC(HuC6270): 쓰기 = 레지스터 번호, 읽기 = 상태(b5 수직 귀선)
VDC_LO   = $0002                ; VDC 자료, 아래 바이트
VDC_HI   = $0003                ; VDC 자료, 위 바이트: 이때 VRAM으로 넘어간다
VCE_CTL  = $0400                ; VCE(HuC6260): 점 클록
VCE_ADR  = $0402                ; 색 번호 0-511, 16비트
VCE_DAT  = $0404                ; 색 G R B 3비트씩, 16비트
PSG_SEL  = $0800                ; PSG: 아래 레지스터들의 채널 0-5
PSG_MAIN = $0801                ; 전체 음량, 왼쪽과 오른쪽
PSG_FLO  = $0802                ; 주기, 아래 8비트
PSG_FHI  = $0803                ; 주기, 위 4비트
PSG_CTL  = $0804                ; b7 켬, b6 직접 출력, b4-0 음량
PSG_PAN  = $0805                ; 채널의 좌우 음량
PSG_WAVE = $0806                ; 파형 자료 5비트, 파형마다 32개
PSG_NOISE= $0807                ; b7 잡음(채널 4와 5만), b4-0 잡음의 높이
PSG_LFO  = $0809                ; 저주파 발진기, 쓰지 않음
TIM_CNT  = $0C00                ; 타이머: 다시 채우는 값, 한 칸에 CPU 1024 사이클
TIM_CTL  = $0C01                ; 타이머: b0 = 동작
PAD      = $1000                ; 패드: 쓰기 b0 SEL, b1 CLR; 읽기 b3-0 = 키, 0 = 눌림
IRQ_OFF  = $1402                ; 끈 인터럽트: b0 IRQ2, b1 VDC, b2 타이머
IRQ_ACK  = $1403                ; 아무 값이나 쓰면 타이머 인터럽트를 확인한다
R        = $2000                ; R + x = RAM의 바이트 x, 0번지에 무엇이 있든
; VRAM(워드 주소)
VR_BG    = $0800                ; 배경 타일 880개(번호 128부터). $0000-$07FF = 64 x 32 칸의 맵
VR_FONT  = FONT0 * 16           ; 글자 타일 64개(번호 1008-1071): 배경 타일 바로 뒤
FONTX    = 728                  ; 글자 화면에서만: 번호 64-255의 타일
VR_HUD   = $4380                ; 점수 줄: 16 x 16 스프라이트 14개
VR_SPR   = $4700                ; 스프라이트 캐시: 256워드짜리 묶음(32 x 32 하나 또는 16 x 16 네 개)
NBLK     = 55                   ; 그 묶음의 수
VR_SATB  = $7E00                ; 스프라이트 표
.macro  io_on
        lda #$FF                ; 페이지 $FF = 하드웨어 레지스터
        tam #$01                ; $0000-$1FFF
.endmacro
.macro  io_off
        lda #$F8                ; 페이지 $F8 = 작업 RAM
        tam #$01
.endmacro
.macro  vreg n                  ; VDC 레지스터를 고른다. 인터럽트는 끝날 때 vdc_sel 의 것을 다시 고른다
        lda #n
        sta z:vdc_sel
        sta a:VDC_REG
.endmacro
.macro  farcall target, bank    ; 다른 코드 세그먼트를 부른다. A, 캐리, 제로 페이지의 레지스터는 양쪽으로 그대로 간다
        tax
        tma #$20
        pha
        lda #<(bank)
        tam #$20
        inc a
        tam #$40
        txa
        jsr target
        jmp far_ret
.endmacro
