; PC 엔진 하드웨어. 입출력 페이지는 언제나 $0000에 있다. 작업 RAM 8 KB는 $2000에 있고, 그 첫 256바이트가 제로 페이지다
VDC_REG  = $0000                ; VDC(HuC6270): 쓰기 = 레지스터 번호, 읽기 = 상태(b5 수직 귀선, b2 래스터)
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
R        = $2000                ; 제로 페이지의 변수를 16비트 주소로 부를 때 더한다
; TAM / TMA의 비트: $01 = $0000, $02 = $2000, $04 = $4000, $08 = $6000, $10 = $8000, $20 = $A000, $40 = $C000, $80 = $E000
; VRAM(워드 주소). $0000-$03FF = 32 x 32칸의 맵(BAT), 그다음이 배경 타일, 스프라이트 무늬 캐시(gfx.inc의 VR_SPR)
VR_SATB  = $7E00                ; 스프라이트 표 두 벌: $7E00과 $7F00을 번갈아 쓴다
NMASK    = 4                    ; 마스크 무늬 4개를 캐시 앞에 둔다: 왼쪽 칸, 오른쪽 칸, 두 칸(위 8줄만)
VR_MASK  = VR_SPR
VR_CELL  = VR_SPR + NMASK * 64
NCEL     = (VR_SATB - VR_CELL) / 64     ; 캐시의 칸 수
.macro  farcall target, bank    ; 다른 코드 세그먼트를 부른다. A, 캐리, 제로 페이지의 레지스터는 양쪽으로 그대로 간다
        tax
        tma #$10
        pha
        lda #<(bank)
        tam #$10
        inc a
        tam #$20
        txa
        jsr target
        jmp far_ret
.endmacro
