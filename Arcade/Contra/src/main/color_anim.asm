* color_anim - 시작 주소 $C9AC
* 팔레트 애니메이션과 스테이지 진행에 따른 색 변화.

* 팔레트 애니메이션을 시작한다. 입력: U = 뱅크 B의 포인터 목록, B = 포인터 수. X는 유지.
* 각 포인터가 가리키는 것: 채널(b5 = 칩, b0-4 = 색), 이어서 프레임 + 색 항목들, 그다음 0, 플래그, 다음 항목의 포인터.
color_anim_start
        PSHS   X                        ; C9AC 3410
        STA    <saved_a                 ; C9AE 97e7
        LDA    #$0B                     ; C9B0 860b
        STA    IO_BANKSWITCH            ; C9B2 b77000  목록은 뱅크 B에 있다
        LDA    <saved_a                 ; C9B5 96e7
        STB    <tmpa2                   ; C9B7 d7a2  남은 포인터 수
loc_C9B9
        STU    <tmpac                   ; C9B9 dfac  포인터 목록 안의 위치
        LDX    #color_anim_tab          ; C9BB 8e3b80  color_anim_tab
        LDU    ,U                       ; C9BE eec4  애니메이션 하나
        LDY    #ctrl6_shadow_ptrs       ; C9C0 108ef2f9
        LDB    ,U                       ; C9C4 e6c4
        ANDB   #$20                     ; C9C6 c420  b5가 칩을 고른다
        LSRB                            ; C9C8 54
        LSRB                            ; C9C9 54
        LSRB                            ; C9CA 54
        LSRB                            ; C9CB 54  $00 또는 $02: 워드 인덱스
        LDB    [B,Y]                    ; C9CC e6b5  그 칩의 제어 레지스터 6의 섀도
        ANDB   #$30                     ; C9CE c430  사용 중인 팔레트 뱅크
        LSRB                            ; C9D0 54
        LSRB                            ; C9D1 54
        LSRB                            ; C9D2 54  뱅크 * 2
        LDY    #color_anim_palettes     ; C9D3 108ef2f1
        LDY    B,Y                      ; C9D7 10aea5  그 뱅크의 팔레트 RAM, 32 색
        LDB    ,U                       ; C9DA e6c4
        ANDB   #$1F                     ; C9DC c41f  뱅크 안의 색 번호
        LSLB                            ; C9DE 58  색마다 2바이트
        LEAY   B,Y                      ; C9DF 31a5
        LDB    <<2,U                    ; C9E1 e642  ROM은 상위 바이트가 먼저, 팔레트 RAM은 하위 바이트가 먼저
        LDA    <<3,U                    ; C9E3 a643
        STD    ,Y                       ; C9E5 eda4  첫 색을 표시
        LDA    ,U                       ; C9E7 a6c4
        LDB    #$03                     ; C9E9 c603  채널 기록마다 3바이트
        MUL                             ; C9EB 3d
        LEAX   D,X                      ; C9EC 308b
        LDA    <<1,U                    ; C9EE a641  첫 색의 프레임 수
        STA    ,X                       ; C9F0 a784
        LEAU   <<4,U                    ; C9F2 3344  스크립트의 다음 항목
        STU    <<1,X                    ; C9F4 ef01
        LDU    <tmpac                   ; C9F6 deac
        LEAU   <<2,U                    ; C9F8 3342  다음 포인터
        DEC    <tmpa2                   ; C9FA 0aa2
        BNE    loc_C9B9                 ; C9FC 26bb
        PULS   X,PC                     ; C9FE 3590

* 매 프레임: 팔레트 애니메이션 채널 64 개를 모두 진행한다. 먼저 칩 1의 32 개, 이어서 칩 2의 32 개.
color_anim_step
        STA    <saved_a                 ; CA00 97e7
        LDA    #$0B                     ; CA02 860b
        STA    IO_BANKSWITCH            ; CA04 b77000
        LDA    <saved_a                 ; CA07 96e7
        CLR    <script_event            ; CA09 0fa1  끝난 스크립트의 플래그를 모은다
        CLR    <tmpa3                   ; CA0B 0fa3  칩 0 또는 1
        LDX    #color_anim_tab          ; CA0D 8e3b80  color_anim_tab
loc_CA10
        LDU    #ctrl6_shadow_ptrs       ; CA10 cef2f9  제어 레지스터 6 섀도의 주소
        LDB    <tmpa3                   ; CA13 d6a3
        LSLB                            ; CA15 58
        LDB    [B,U]                    ; CA16 e6d5
        ANDB   #$30                     ; CA18 c430  사용 중인 팔레트 뱅크
        LSRB                            ; CA1A 54
        LSRB                            ; CA1B 54
        LSRB                            ; CA1C 54
        LDY    #color_anim_palettes     ; CA1D 108ef2f1
        LDY    B,Y                      ; CA21 10aea5  그 칩의 팔레트 RAM
        LDB    #$20                     ; CA24 c620  뱅크마다 32 색
        STB    <tmpa2                   ; CA26 d7a2
loc_CA28
        LDA    ,X                       ; CA28 a684  남은 프레임
        BEQ    loc_CA52                 ; CA2A 2726  0 = 채널 꺼짐
        DEC    ,X                       ; CA2C 6a84
        BNE    loc_CA52                 ; CA2E 2622  색 그대로
        LDU    <<1,X                    ; CA30 ee01  스크립트 포인터
        LDA    ,U                       ; CA32 a6c4  다음 색의 프레임 수
        BNE    loc_CA44                 ; CA34 260e  스크립트의 끝이 아님
        LDB    <<1,U                    ; CA36 e641  끝 기록: 플래그 바이트
        BEQ    loc_CA3E                 ; CA38 2704
        ADDB   <script_event            ; CA3A dba1  보고한다. 실행된 적 없음: 모든 스테이지 스크립트의 플래그가 0이다
        STB    <script_event            ; CA3C d7a1
loc_CA3E
        LDU    <<2,U                    ; CA3E ee42  이어서 진행할 항목의 포인터, 보통 첫 항목
        LDA    ,U                       ; CA40 a6c4
        BEQ    loc_CA4E                 ; CA42 270a  또 0: 채널이 멈춘다
loc_CA44
        LDB    <<2,U                    ; CA44 e642  팔레트 RAM은 하위 바이트 먼저
        STB    ,Y                       ; CA46 e7a4
        LDB    <<1,U                    ; CA48 e641
        STB    <<1,Y                    ; CA4A e721
        LEAU   <<3,U                    ; CA4C 3343  다음 항목
loc_CA4E
        STA    ,X                       ; CA4E a784  새 프레임 수
        STU    <<1,X                    ; CA50 ef01
loc_CA52
        LEAX   <<3,X                    ; CA52 3003  다음 채널, 다음 색
        LEAY   <<2,Y                    ; CA54 3122
        DEC    <tmpa2                   ; CA56 0aa2
        BNE    loc_CA28                 ; CA58 26ce
        INC    <tmpa3                   ; CA5A 0ca3  둘째 칩
        LDB    <tmpa3                   ; CA5C d6a3
        CMPB   #$02                     ; CA5E c102
        BNE    loc_CA10                 ; CA60 26ae
        RTS                             ; CA62 39

* 팔레트 애니메이션 채널 64 개를 모두 끈다.
color_anim_stop_all
        LDX    #color_anim_tab          ; CA63 8e3b80
        LDB    #$40                     ; CA66 c640  채널 64개
        CLRA                            ; CA68 4f
loc_CA69
        STA    ,X                       ; CA69 a784  0프레임 = 꺼짐
        LEAX   <<3,X                    ; CA6B 3003
        DECB                            ; CA6D 5a
        BNE    loc_CA69                 ; CA6E 26f9
        RTS                             ; CA70 39

* 매 프레임: 스크롤 거리에 따른 팔레트 변경, 스테이지마다 처리기 하나.
color_events
        LDU    #color_event_table       ; CA71 cef2fd
        LDA    <stage                   ; CA74 96c6
        LSLA                            ; CA76 48
        JMP    [A,U]                    ; CA77 6ed6  스테이지 3과 6에만 있다

* 팔레트 이벤트가 없는 스테이지.
color_events_none
        RTS                             ; CA79 39

* 스테이지 3: 스크롤 거리 $440 부터 색 세 개가 더 애니메이션된다.
color_events_stage3
        LDX    <scroll_x_dist           ; CA7A 9eb4
        LDA    stage3_color_done        ; CA7C b63b0e  한 번만
        BNE    loc_CA91                 ; CA7F 2610
        CMPX   #$0440                   ; CA81 8c0440  $440픽셀
        BCS    loc_CA91                 ; CA84 250b
        INC    stage3_color_done        ; CA86 7c3b0e
        LDU    #stage3_late_colors_list ; CA89 ce79c1
        LDB    #$03                     ; CA8C c603  애니메이션 3개
        JMP    color_anim_start         ; CA8E 7ec9ac
loc_CA91
        RTS                             ; CA91 39

* 스테이지 6: 거리 $7FE, $CFE, $11FE 에서 팔레트 뱅크와 음악을 바꾸고 난이도를 다시 시작한다. $6FE 와 $10FE 에는 표시 두 개.
color_events_stage6
        LDX    <scroll_y_dist           ; CA92 9eb0
        LDA    stage6_at_6fe            ; CA94 b63fcc  첫째 표시가 아직 남음
        BNE    loc_CAA3                 ; CA97 260a
        CMPX   #$06FE                   ; CA99 8c06fe  $6FE픽셀
        BCS    loc_CAB0                 ; CA9C 2512
        INC    stage6_at_6fe            ; CA9E 7c3fcc  쓰기만 함: 프로그램에서 이 표시를 읽는 곳이 없고, 게임 시작 때 $BE5A 가 지운다
        BRA    loc_CAB0                 ; CAA1 200d
loc_CAA3
        LDA    stage6_at_10fe           ; CAA3 b63fcd  둘째 표시
        BNE    loc_CAB0                 ; CAA6 2608
        CMPX   #$10FE                   ; CAA8 8c10fe
        BCS    loc_CAB0                 ; CAAB 2503
        INC    stage6_at_10fe           ; CAAD 7c3fcd  마찬가지로 쓰기만 함
loc_CAB0
        LDA    stage6_sect1_done        ; CAB0 b63fc9  첫 구간 변경이 아직 남음
        BNE    loc_CADC                 ; CAB3 2627
        CMPX   #$07FE                   ; CAB5 8c07fe  $7FE픽셀
        BCS    loc_CB32                 ; CAB8 2578
        INC    stage6_sect1_done        ; CABA 7c3fc9
        INC    stage6_section           ; CABD 7c3b63  구간 번호, $8536 에서 음악을 고르는 데도 쓴다
        CLR    <stage_time              ; CAC0 0f19  이 카운터는 256 프레임마다 올라가 게임을 어렵게 한다($8A04). 다시 시작
        LDB    #$43                     ; CAC2 c643  구간의 음악
        JSR    sound_request            ; CAC4 bd89a3

* 칩 1은 팔레트 뱅크 2, 칩 2는 뱅크 3을 표시한다.
palette_banks_2_3
        LDA    <shadow_k1_ctrl6         ; CAC7 96fc
        ANDA   #$CF                     ; CAC9 84cf  b4-5 = 팔레트 뱅크
        ORA    #$20                     ; CACB 8a20  뱅크 2
        STA    <shadow_k1_ctrl6         ; CACD 97fc
        STA    >K1_CTRL6                ; CACF b70006  하드웨어 레지스터, 칩 1
        LDA    <shadow_k2_ctrl6         ; CAD2 96fd
        ORA    #$30                     ; CAD4 8a30  뱅크 3
        STA    <shadow_k2_ctrl6         ; CAD6 97fd
        STA    >K2_CTRL6                ; CAD8 b70066  칩 2
        RTS                             ; CADB 39
loc_CADC
        LDA    stage6_sect2_done        ; CADC b63fca  둘째 구간 변경이 아직 남음
        BNE    loc_CB09                 ; CADF 2628
        CMPX   #$0CFE                   ; CAE1 8c0cfe  $CFE픽셀
        BCS    loc_CB32                 ; CAE4 254c
        INC    stage6_sect2_done        ; CAE6 7c3fca
        INC    stage6_section           ; CAE9 7c3b63
        CLR    <stage_time              ; CAEC 0f19  난이도 카운터를 다시 시작
        LDA    <stage_palette           ; CAEE 9692  다음 팔레트 세트
        INCA                            ; CAF0 4c
        JSR    palette_load_nr          ; CAF1 bd8157  팔레트 RAM에 올린 뒤 뱅크 0과 1을 쓴다

* 칩 1은 팔레트 뱅크 0, 칩 2는 뱅크 1을 표시한다(보통 상태).
palette_banks_0_1
        LDA    <shadow_k1_ctrl6         ; CAF4 96fc
        ANDA   #$CF                     ; CAF6 84cf  뱅크 0
        STA    <shadow_k1_ctrl6         ; CAF8 97fc
        STA    >K1_CTRL6                ; CAFA b70006
        LDA    <shadow_k2_ctrl6         ; CAFD 96fd
        ANDA   #$CF                     ; CAFF 84cf
        ORA    #$10                     ; CB01 8a10  뱅크 1
        STA    <shadow_k2_ctrl6         ; CB03 97fd
        STA    >K2_CTRL6                ; CB05 b70066
        RTS                             ; CB08 39
loc_CB09
        LDA    stage6_sect3_done        ; CB09 b63fcb  셋째 구간 변경이 아직 남음
        BNE    loc_CB32                 ; CB0C 2624
        CMPX   #$11FE                   ; CB0E 8c11fe  $11FE픽셀
        BCS    loc_CB32                 ; CB11 251f
        INC    stage6_sect3_done        ; CB13 7c3fcb
        INC    stage6_section           ; CB16 7c3b63
        CLR    <stage_time              ; CB19 0f19  난이도 카운터를 다시 시작
        LDB    #$48                     ; CB1B c648  마지막 구간의 음악
        JSR    sound_request            ; CB1D bd89a3
        BSR    palette_banks_2_3        ; CB20 8da5  $CAF1 에서 올린 세트의 뱅크 2와 3
        LDU    #stage6_end_cycle_list   ; CB22 ce7ae5
        LDB    #$01                     ; CB25 c601  애니메이션 1개
        JSR    color_anim_start         ; CB27 bdc9ac
        LDU    #stage6_end_fade_in_list ; CB2A ce7b30
        LDB    #$10                     ; CB2D c610  애니메이션 16개
        JSR    color_anim_start         ; CB2F bdc9ac
loc_CB32
        RTS                             ; CB32 39

* 기지 스테이지: 기지의 지도를 칩 2의 타일로 그리고 현재 방의 표지(적 종류 $0F, 슬롯 $1AE0)를 만든다.
base_map_draw
        STA    <saved_a                 ; CB33 97e7
        LDA    #$07                     ; CB35 8607
        STA    IO_BANKSWITCH            ; CB37 b77000  지도는 뱅크 7에 있다
        LDA    <saved_a                 ; CB3A 96e7
        LDU    #base_plans              ; CB3C ce73c4
        LDB    <stage_variant           ; CB3F d6e4  기지 0 또는 1
        LDA    #$D0                     ; CB41 86d0  지도마다 $D0 바이트
        MUL                             ; CB43 3d
        LEAU   D,U                      ; CB44 33cb
        LDX    #K2_TILE_A+$61           ; CB46 8e4461  행 3, 열 1
        LDB    #$1A                     ; CB49 c61a  26행
        STB    <tmpa3                   ; CB4B d7a3
loc_CB4D
        LDB    #$08                     ; CB4D c608  행마다 타일 8개
        STB    <tmpa2                   ; CB4F d7a2
        LDB    #$A8                     ; CB51 c6a8  속성: 색과 타일 뱅크
loc_CB53
        STB    >-$400,X                 ; CB53 e789fc00  속성 층은 타일 코드보다 $400 아래
        LDA    ,U+                      ; CB57 a6c0
        STA    ,X+                      ; CB59 a780  타일 코드
        DEC    <tmpa2                   ; CB5B 0aa2
        BNE    loc_CB53                 ; CB5D 26f4
        LEAX   <$18,X                   ; CB5F 308818  행마다 32 열
        DEC    <tmpa3                   ; CB62 0aa3
        BNE    loc_CB4D                 ; CB64 26e7
        LDX    #enemies_chip1           ; CB66 8e1ae0  표지, 칩 1 풀의 첫 슬롯
        LDA    #$03                     ; CB69 8603  사용 중, 스프라이트 있음
        STA    <<-$10,X                 ; CB6B a710  상태 바이트
        LDA    #$01                     ; CB6D 8601
        STA    <<8,X                    ; CB6F a708  둘째 슬롯은 변수용으로 예약, 그리지 않음
        LDD    #$0F00                   ; CB71 cc0f00  종류 $0F, 배치 0
        STA    <<-$0F,X                 ; CB74 a711
        STB    <<4,X                    ; CB76 e704
        LDA    #$02                     ; CB78 8602
        STA    <<5,X                    ; CB7A a705  슬롯 2개
        CLR    <<-$0E,X                 ; CB7C 6f12  상태 0, x 상위 = 0, y 상위 = 0
        CLR    <<-$0D,X                 ; CB7E 6f13
        CLR    <<3,X                    ; CB80 6f03

* 표지를 현재 방에 놓는다. 기지 스테이지에서는 스크롤 거리의 상위 바이트가 방 좌표를 담는다.
base_map_marker_place
        LDU    #base_map_corners        ; CB82 cef30d
        LDA    <stage_variant           ; CB85 96e4  이 기지의 지도 모서리
        LSLA                            ; CB87 48
        LEAU   A,U                      ; CB88 33c6
        LDX    #enemies_chip1           ; CB8A 8e1ae0
        LDA    #$0F                     ; CB8D 860f  방은 지도의 반대쪽부터 센다
        SUBA   <scroll_y_dist           ; CB8F 90b0  방의 행, 0-15
        LSLA                            ; CB91 48  x로 방마다 8픽셀
        LSLA                            ; CB92 48
        LSLA                            ; CB93 48
        ADDA   ,U                       ; CB94 abc4
        STA    <<-$0C,X                 ; CB96 a714  x
        LDB    <scroll_x_dist           ; CB98 d6b4  방의 열
        LSLB                            ; CB9A 58  y로 방마다 4픽셀
        LSLB                            ; CB9B 58
        ADDB   <<1,U                    ; CB9C eb41
        STB    <<-$0A,X                 ; CB9E e716  y
        RTS                             ; CBA0 39

* 적 종류 $0F: 기지 지도에서 현재 방의 표지.
enemy_0f_map_marker
        LDU    #map_marker_states       ; CBA1 cef313
        JMP    [B,U]                    ; CBA4 6ed5

* 상태 0: 깜박이는 애니메이션을 시작한다.
map_marker_init
        INC    <<-$0E,X                 ; CBA6 6c12
        LDU    #map_marker_anims        ; CBA8 ce608f
        JMP    enemy_anim_start         ; CBAB 7ed28b

* 상태 1: 애니메이션만 돈다.
map_marker_run
        JMP    enemy_anim_step          ; CBAE 7ed2e8

* 기지 스테이지: 카운트다운을 시작하고 숫자 세 개(적 종류 $29)를 만든다.
base_timer_start
        PSHS   X                        ; CBB1 3410
        CLR    room_time_up             ; CBB3 7f3b1e  아직 끝나지 않음
        LDU    #text_time_up_erase      ; CBB6 cef32a  빈칸 아홉 개로 이전 "TIME UP"을 지운다
        LDX    #K1_TILE_A+$28C          ; CBB9 8e268c  행 20, 열 12
        JSR    base_timer_text          ; CBBC bdcc60
        LDU    #base_timer_start_times  ; CBBF cef317  시작 시간, 기지마다 3바이트
        LDB    <stage_variant           ; CBC2 d6e4
        LSLB                            ; CBC4 58  기지 * 3
        ADDB   <stage_variant           ; CBC5 dbe4
        LEAU   B,U                      ; CBC7 33c5
        LDA    ,U                       ; CBC9 a6c4
        STA    base_timer_min           ; CBCB b73b1f  분
        LDD    <<1,U                    ; CBCE ec41  초의 십의 자리와 일의 자리
        STD    base_timer_tens          ; CBD0 fd3b1b
        LDB    #$3C                     ; CBD3 c63c  60프레임
        STB    base_timer_frames        ; CBD5 f73b1d
        LDX    #enemies                 ; CBD8 8e19c0  칩 2 풀의 첫 슬롯들
        CLR    <tmpa2                   ; CBDB 0fa2  숫자 0-2: 분, 십의 자리, 일의 자리
loc_CBDD
        LDA    #$03                     ; CBDD 8603  사용 중, 스프라이트 있음
        STA    <<-$10,X                 ; CBDF a710
        LDA    #$01                     ; CBE1 8601  둘째 슬롯은 예약
        STA    <<8,X                    ; CBE3 a708
        LDA    #$29                     ; CBE5 8629  유형 $29
        LDB    #$00                     ; CBE7 c600
        STA    <<-$0F,X                 ; CBE9 a711
        STB    <<4,X                    ; CBEB e704  배치 0
        LDA    #$02                     ; CBED 8602  슬롯 2개
        STA    <<5,X                    ; CBEF a705
        CLR    <<-$0E,X                 ; CBF1 6f12  상태 0, x와 y 상위 = 0
        CLR    <<-$0D,X                 ; CBF3 6f13
        CLR    <<3,X                    ; CBF5 6f03
        LDU    #base_timer_digit_x      ; CBF7 cef31d  각 숫자의 x: 왼쪽부터 $38, $28, $20
        LDB    <tmpa2                   ; CBFA d6a2
        LDA    B,U                      ; CBFC a6c5
        STA    <<-$0C,X                 ; CBFE a714
        LDA    #$30                     ; CC00 8630  y, 모두 같다
        STA    <<-$0A,X                 ; CC02 a716
        LEAX   <$30,X                   ; CC04 308830  숫자마다 슬롯 2개
        INC    <tmpa2                   ; CC07 0ca2
        LDA    <tmpa2                   ; CC09 96a2
        CMPA   #$03                     ; CC0B 8103  3자리
        BCS    loc_CBDD                 ; CC0D 25ce
        BSR    base_timer_show          ; CC0F 8d27  시작 시간을 표시
        PULS   X,PC                     ; CC11 3590

* 기지 스테이지의 매 프레임: 시간을 줄이고, 1초에 한 번 새 시간을 표시하고, 끝에 "TIME UP"을 쓴다.
base_timer_tick
        LDA    room_time_up             ; CC13 b63b1e
        BNE    loc_CC1D                 ; CC16 2605  이미 끝남
        DEC    base_timer_frames        ; CC18 7a3b1d  이번 초의 프레임
        BEQ    loc_CC1E                 ; CC1B 2701
loc_CC1D
        RTS                             ; CC1D 39
loc_CC1E
        LDB    #$3C                     ; CC1E c63c  60프레임
        STB    base_timer_frames        ; CC20 f73b1d
        LDD    base_timer_tens          ; CC23 fc3b1b  A = 십의 자리, B = 일의 자리
        DECB                            ; CC26 5a
        BPL    loc_CC35                 ; CC27 2a0c  빌림 없음
        LDB    #$09                     ; CC29 c609  일의 자리: 0 -> 9
        DECA                            ; CC2B 4a
        BPL    loc_CC35                 ; CC2C 2a07  빌림 없음
        LDA    #$05                     ; CC2E 8605  십의 자리: 0 -> 5
        DEC    base_timer_min           ; CC30 7a3b1f
        BMI    loc_CC57                 ; CC33 2b22  0:00 아래로 내려감
loc_CC35
        STD    base_timer_tens          ; CC35 fd3b1b  십의 자리와 일의 자리를 저장

* 숫자 세 개에 각각 그 값의 애니메이션을 준다.
base_timer_show
        LDX    #enemies                 ; CC38 8e19c0
        LDB    base_timer_min           ; CC3B f63b1f  분
        BSR    base_timer_set_digit     ; CC3E 8d0e
        LDX    #enemy_slot2             ; CC40 8e19f0
        LDB    base_timer_tens          ; CC43 f63b1b  초의 십의 자리
        BSR    base_timer_set_digit     ; CC46 8d06
        LDX    #enemy_slot4             ; CC48 8e1a20
        LDB    base_timer_ones          ; CC4B f63b1c  초의 일의 자리

* 입력: X = 숫자 적, B = 값 0-9.
base_timer_set_digit
        LDU    #digit_anims             ; CC4E ce6c0c
        LSLB                            ; CC51 58  값마다 애니메이션 목록 하나
        LEAU   B,U                      ; CC52 33c5
        JMP    enemy_anim_start         ; CC54 7ed28b
loc_CC57
        INC    room_time_up             ; CC57 7c3b1e  시간 종료
        LDU    #text_time_up            ; CC5A cef320  " TIME UP "
        LDX    #K1_TILE_A+$28C          ; CC5D 8e268c

* 모니터에서 왼쪽에서 오른쪽으로 글을 쓴다. 입력: U = $3F 로 끝나는 글, X = 칩 1의 첫 타일.
base_timer_text
        CLRB                            ; CC60 5f  속성 0
loc_CC61
        LDA    ,U+                      ; CC61 a6c0
        CMPA   #$3F                     ; CC63 813f  $3F 가 글을 끝낸다
        BNE    loc_CC68                 ; CC65 2601
        RTS                             ; CC67 39
loc_CC68
        SUBA   #$30                     ; CC68 8030  타일 번호: 문자 - $30, "@"는 빈칸
        STA    ,X                       ; CC6A a784
        STB    >-$400,X                 ; CC6C e789fc00  속성 층
        LEAX   <-$20,X                  ; CC70 3088e0  칩에서 한 행 위 = 모니터에서 오른쪽으로 8픽셀
        BRA    loc_CC61                 ; CC73 20ec

* 적 종류 $29: 기지 카운트다운의 숫자, base_timer_set_digit 이 설정한다.
enemy_29_timer_digit
        JMP    enemy_anim_step          ; CC75 7ed2e8

* 스테이지 시작: 팔레트 애니메이션을 시작한다.
stage_color_anim
        LDU    #stage_color_table       ; CC78 cef334
        LDA    <stage                   ; CC7B 96c6
        LSLA                            ; CC7D 48
        JMP    [A,U]                    ; CC7E 6ed6  스테이지의 처리기

* 스테이지 0: 팔레트 애니메이션 8개.
stage0_color_anim
        LDU    #stage0_cycles_list      ; CC80 ce762b
        LDB    #$08                     ; CC83 c608
        JMP    color_anim_start         ; CC85 7ec9ac

* 스테이지 1과 4(기지): 팔레트 애니메이션 1개.
base_color_anim
        LDU    #base_cycles_list        ; CC88 ce63c5
        LDB    #$01                     ; CC8B c601
        JMP    color_anim_start         ; CC8D 7ec9ac

* 스테이지 2: 팔레트 애니메이션 20개.
stage2_color_anim
        LDU    #stage2_cycles_list      ; CC90 ce76e7
        LDB    #$14                     ; CC93 c614  그중 20 개
        JMP    color_anim_start         ; CC95 7ec9ac

* 스테이지 3: 팔레트 애니메이션 8개.
stage3_color_anim
        LDU    #stage3_cycles_list      ; CC98 ce78cf
        LDB    #$08                     ; CC9B c608
        JMP    color_anim_start         ; CC9D 7ec9ac

* 스테이지 5: 팔레트 애니메이션 4개.
stage5_color_anim
        LDU    #stage5_cycles_list      ; CCA0 ce795b
        LDB    #$04                     ; CCA3 c604
        JMP    color_anim_start         ; CCA5 7ec9ac

* 스테이지 6과 7: 없음.
stage6_color_anim
        RTS                             ; CCA8 39

* 스테이지 뒤의 게임 단계, ending_step 이 0이 아닐 때(화면이 페이드아웃되면 $EB5D 가 1로 만든다): 다시 그리고, 계속 스크롤하고, 엔딩으로 간다.
finale_run
        LDU    #finale_table            ; CCA9 cef344
        LDB    ending_step              ; CCAC f63fe0
        LSLB                            ; CCAF 58
        JMP    [B,U]                    ; CCB0 6ed5

* 단계 0: 할 일 없음.
finale_off
        RTS                             ; CCB2 39  실행된 적 없음: 유일한 호출한 쪽이 ending_step 을 먼저 검사한다

* 단계 1: b9:6DBE 표의 팔레트 세트 0을 올리고 스테이지를 다시 준비한다(호출한 쪽이 이미 다음 스테이지 번호로 넘어갔다).
finale_redraw
        LDY    #palette_set_ending      ; CCB3 108e6dbe
        CLRA                            ; CCB7 4f  첫 세트
        JSR    palette_load             ; CCB8 bd815b
        JSR    stage_start              ; CCBB bdbf73  스테이지 변수와 첫 화면
        LDD    #$1003                   ; CCBE cc1003  명령 $10, 인자 3
        JSR    cmd_add                  ; CCC1 bd84a1
        INC    ending_step              ; CCC4 7c3fe0  다음 단계
        LDB    #$49                     ; CCC7 c649  음악
        JSR    sound_request            ; CCC9 bd89a3
        RTS                             ; CCCC 39

* 단계 2: 거리 $5DE 까지 프레임마다 반 픽셀씩 스크롤한다.
finale_scroll
        LDD    <scroll_x_want           ; CCCD dcd0
        ADDD   #$0080                   ; CCCF c30080  $80/256 픽셀, 칩 1
        STD    <scroll_x_want           ; CCD2 ddd0
        LDD    bg_scroll_x_want         ; CCD4 fc3b42
        ADDD   #$0080                   ; CCD7 c30080  칩 2도
        STD    bg_scroll_x_want         ; CCDA fd3b42
        JSR    stage_frame              ; CCDD bdbfcd  스크롤 레지스터, 맵, 적
        LDD    <scroll_x_dist           ; CCE0 dcb4
        CMPD   #$05DE                   ; CCE2 108305de  $5DE픽셀
        BCS    loc_CCF0                 ; CCE6 2508
        LDA    #$80                     ; CCE8 8680  그다음 128프레임 대기
        STA    finale_timer             ; CCEA b73fe1
        INC    ending_step              ; CCED 7c3fe0
loc_CCF0
        RTS                             ; CCF0 39

* 단계 3: 기다린 뒤 엔딩을 시작한다.
finale_wait
        DEC    finale_timer             ; CCF1 7a3fe1
        BNE    loc_CD00                 ; CCF4 260a
        LDA    #$06                     ; CCF6 8606  게임 단계 6 ($85BD)
        STA    <game_step               ; CCF8 9705
        CLR    <sub_step                ; CCFA 0f07
        LDA    #$03                     ; CCFC 8603  값이 3이면 $8607 은 곧바로 진행한다
        STA    <continue_count          ; CCFE 979a
loc_CD00
        RTS                             ; CD00 39
