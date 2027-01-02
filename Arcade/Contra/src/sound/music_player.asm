* music_player - 시작 주소 $C594
* 음악 재생기: 트랙 해석, 음표, 음량 곡선.

* cur_channel 에서 트랙 기록 X를 한 틱 연주한다. 출력: 트랙이 끝났으면 A = $FF
* 기록($10 바이트): +0 이벤트의 남은 단위 수($FF = 끝남), +1 단위의 남은 틱, +2 다음 바이트의 주소, +4 옥타브, +5 키 오프할 때의 남은 단위 수,
* +6 게이트(음표에서 소리 없는 부분, n/256), +7 음색의 연결 * 2, +8 드럼 모드, +9 연주 중인 드럼의 루틴, +$0B 템포 = 단위당 틱,
* +$0C 호출의 복귀 주소, +$0E 음량(캐리어의 TL), +$0F 반복 구간의 카운터
music_track_tick
        LDA    ,X                       ; C594 a684
        CMPA   #$FF                     ; C596 81ff
        BEQ    loc_C5B3                 ; C598 2719  이미 끝났음
        DEC    <<1,X                    ; C59A 6a01  단위 안의 틱
        BNE    loc_C5DF                 ; C59C 2641
        LDA    <<$0B,X                  ; C59E a60b  다음 단위
        STA    <<1,X                    ; C5A0 a701
        DEC    ,X                       ; C5A2 6a84  이벤트의 단위 수
        BEQ    music_next_event         ; C5A4 2742  이벤트 끝: 다음 것을 읽음
        LDA    <<8,X                    ; C5A6 a608
        BNE    loc_C5E3                 ; C5A8 2639  드럼 모드: 게이트 없음
        LDA    ,X                       ; C5AA a684
        CMPA   <<5,X                    ; C5AC a105  음표를 놓을 때?
        LBEQ   ym_key_off               ; C5AE 1027bf4a
        CLRA                            ; C5B2 4f  $FF 아님: 계속
loc_C5B3
        RTS                             ; C5B3 39
loc_C5B4
        LDA    >fade_active             ; C5B4 b6602c  페이드는 울리는 음표의 음량도 바꾼다
        BEQ    loc_C5B3                 ; C5B7 27fa
        LDB    <<7,X                    ; C5B9 e607
        LDU    #alg_carriers            ; C5BB cec720  어느 오퍼레이터가 들리는지
        LDD    B,U                      ; C5BE ecc5
        ADDA   >cur_channel             ; C5C0 bb601b
        STB    >tl_count                ; C5C3 f7601e
loc_C5C6
        LDB    <<$0E,X                  ; C5C6 e60e  트랙의 음량
        ADDB   >fade_atten              ; C5C8 fb602e  페이드
        ADDB   >music_atten             ; C5CB fb6031  마스터 레벨
        CMPB   #$7F                     ; C5CE c17f
        BLS    loc_C5D4                 ; C5D0 2302
        LDB    #$7F                     ; C5D2 c67f  제한: 가장 작은 소리
loc_C5D4
        JSR    ym_write                 ; C5D4 bd8000
        ADDA   #$08                     ; C5D7 8b08  다음 오퍼레이터
        DEC    >tl_count                ; C5D9 7a601e
        BNE    loc_C5C6                 ; C5DC 26e8
        RTS                             ; C5DE 39
loc_C5DF
        LDA    <<8,X                    ; C5DF a608  선율인가 드럼인가?
        BEQ    loc_C5B4                 ; C5E1 27d1
loc_C5E3
        JSR    [<9,X]                   ; C5E3 ad9809  틱마다: 드럼의 루틴
        CLRA                            ; C5E6 4f
        RTS                             ; C5E7 39

* 시간을 쓰는 이벤트(음표, 쉼표, 끝)가 나올 때까지 읽는다
music_next_event
        LDA    [<2,X]                   ; C5E8 a69802  이벤트 바이트
        STA    >trk_event               ; C5EB b76027
        ANDA   #$0F                     ; C5EE 840f
        LBEQ   music_rest               ; C5F0 10270082  하위 니블 0: 쉼표
        LDA    >trk_event               ; C5F4 b66027
        ANDA   #$F0                     ; C5F7 84f0
        LBEQ   music_command            ; C5F9 102700a8  상위 니블 0: 명령
        LBSR   music_set_length         ; C5FD 170085  길이
        LDA    >trk_event               ; C600 b66027
        LDB    <<8,X                    ; C603 e608  드럼 모드?
        BNE    music_play_drum          ; C605 2634
        ANDA   #$0F                     ; C607 840f
        DECA                            ; C609 4a  음 1-15
        LDU    #music_note_keycodes     ; C60A cec667
        LDB    <<4,X                    ; C60D e604  옥타브를 b6-4로
        LSLB                            ; C60F 58
        LSLB                            ; C610 58
        LSLB                            ; C611 58
        LSLB                            ; C612 58
        ADDB   A,U                      ; C613 ebc6
        LDA    >cur_channel             ; C615 b6601b
        ADDA   #$28                     ; C618 8b28
        JSR    ym_write                 ; C61A bd8000  키 코드. 키 소수부는 음색에서 온다
        LDB    <<6,X                    ; C61D e606  게이트
        LDA    ,X                       ; C61F a684  길이(단위)
        BEQ    loc_C629                 ; C621 2706
        MUL                             ; C623 3d
        BITB   #$80                     ; C624 c580  반올림
        BEQ    loc_C629                 ; C626 2701
        INCA                            ; C628 4c
loc_C629
        STA    <<5,X                    ; C629 a705  음표를 놓을 때의 남은 단위 수. 0 = 다음 이벤트 전에는 놓지 않음
        JSR    ym_key_on                ; C62B bd84e3
        JSR    music_track_advance      ; C62E bdc633
        CLRA                            ; C631 4f
        RTS                             ; C632 39

* 트랙 X의 데이터 포인터 + 1
music_track_advance
        LDD    <<2,X                    ; C633 ec02
        ADDD   #$0001                   ; C635 c30001
        STD    <<2,X                    ; C638 ed02
        RTS                             ; C63A 39
music_play_drum
        ANDA   #$0F                     ; C63B 840f
        DECA                            ; C63D 4a  드럼 1-15
        LSLA                            ; C63E 48
        LDU    #music_drum_table        ; C63F cec649
        JSR    [A,U]                    ; C642 add6  시작 루틴: 음색을 싣고 키 온, +9 설정
        JSR    music_track_advance      ; C644 bdc633
        CLRA                            ; C647 4f
        RTS                             ; C648 39

* 드럼 1-15 의 시작 루틴. 인덱스는 이벤트의 하위 니블 - 1. 곡들은 5, 6, 9, 10, 11, 13, 14 만 쓴다.
music_drum_table
        FDB    drum1_start              ; C649  드럼 1
        FDB    drum2_start              ; C64B
        FDB    drum3_start              ; C64D
        FDB    drum4_start              ; C64F
        FDB    drum5_start              ; C651  드럼 5
        FDB    drum6_start              ; C653
        FDB    drum7_start              ; C655
        FDB    drum8_start              ; C657
        FDB    drum9_start              ; C659
        FDB    drum10_start             ; C65B
        FDB    drum11_start             ; C65D  드럼 11
        FDB    drum12_start             ; C65F
        FDB    drum13_start             ; C661
        FDB    drum14_start             ; C663
        FDB    drum15_start             ; C665

* 옥타브 * 16 에 더하는 값: 음 1-15 = C, C#, ... B, C, C#, D의 키 코드. 키 코드는 C#에서 시작하므로 C는 -2(아래 옥타브의 음 $E).
music_note_keycodes
        FCB    $FE,$00,$01,$02,$04,$05,$06,$08,$09,$0A,$0C,$0D,$0E,$10,$11 ; C667
music_rest
        BSR    music_set_length         ; C676 8d0d
        JSR    ym_key_off               ; C678 bd84fc
        LDU    #loc_C5B3                ; C67B cec5b3  드럼 모드: 다음 이벤트까지 할 일 없음
        STU    <<9,X                    ; C67E ef09  드럼 모드에서만 쓰임
        JSR    music_track_advance      ; C680 bdc633
        CLRA                            ; C683 4f
        RTS                             ; C684 39

* trk_event 의 상위 니블에서 이벤트의 단위 수를 얻는다
music_set_length
        LDB    >trk_event               ; C685 f66027
        ANDB   #$F0                     ; C688 c4f0
        LSRB                            ; C68A 54
        LSRB                            ; C68B 54
        LSRB                            ; C68C 54
        LSRB                            ; C68D 54
        LDU    #music_lengths-$01       ; C68E cec695  길이는 인덱스 1부터. 항목 0은 바로 앞의 RTS 명령 코드가 된다. 인덱스 0으로 여기 오는 이벤트는 바이트 $00 뿐
        LDA    B,U                      ; C691 a6c5
        STA    ,X                       ; C693 a784
        RTS                             ; C695 39

* 길이(단위), 인덱스 1-15 ( C695 + 인덱스로 읽음). $FF (인덱스 1과 7)는 트랙을 끝낼 값이며 곡들은 쓰지 않는다.
music_lengths
        FCB    $FF,$03,$06,$0C,$18,$30,$FF,$09,$12,$24,$48,$02,$04,$08,$10 ; C696

* 이벤트 바이트 $01-$0F : $01-$07 은 옥타브 설정, $08-$0F 는 music_command_table 참고. 다음 이벤트가 곧바로 이어진다.
music_command
        LDA    >trk_event               ; C6A5 b66027
        CMPA   #$08                     ; C6A8 8108
        BCS    music_set_octave         ; C6AA 2529  옥타브
        LDD    <<2,X                    ; C6AC ec02  명령 바이트 건너뜀
        ADDD   #$0001                   ; C6AE c30001
        STD    <<2,X                    ; C6B1 ed02
        LDB    >trk_event               ; C6B3 f66027
        SUBB   #$08                     ; C6B6 c008
        LSLB                            ; C6B8 58
        LDU    #music_command_table     ; C6B9 cec6be
        JMP    [B,U]                    ; C6BC 6ed5  포인터 = 첫 피연산자

* 명령 $08-$0F
music_command_table
        FDB    music_cmd_drum_mode      ; C6BE  $08 드럼 모드
        FDB    music_cmd_tempo          ; C6C0  $09 템포
        FDB    music_cmd_volume         ; C6C2  $0A 음량
        FDB    music_cmd_gate           ; C6C4  $0B 게이트
        FDB    music_cmd_lfo            ; C6C6  $0C LFO
        FDB    music_cmd_jump           ; C6C8  $0D 반복, 호출, 복귀
        FDB    music_cmd_voice          ; C6CA  $0E 음색
        FDB    music_cmd_end            ; C6CC  $0F 끝

* $08 n: n = 1: 이어지는 음표의 하위 니블이 드럼 루틴, 0: 선율
music_cmd_drum_mode
        LDA    [<2,X]                   ; C6CE a69802
        STA    <<8,X                    ; C6D1 a708  드럼 모드
        BRA    music_next_byte          ; C6D3 2060
music_set_octave
        LDA    [<2,X]                   ; C6D5 a69802
        DECA                            ; C6D8 4a  명령 1-7 = 옥타브 0-6
        STA    <<4,X                    ; C6D9 a704
        BRA    music_next_byte          ; C6DB 2058

* $09 n: 단위당 n틱
music_cmd_tempo
        LDA    [<2,X]                   ; C6DD a69802
        STA    <<1,X                    ; C6E0 a701  이번 단위에도
        STA    <<$0B,X                  ; C6E2 a70b  이어지는 모든 단위에
        BRA    music_next_byte          ; C6E4 204f

* $0A s m: 음량 = 캐리어의 TL, 스테레오면 s, 모노면 m. 캐리어를 고르는 음색 명령 뒤에 와야 한다.
music_cmd_volume
        LDA    >stereo_mode             ; C6E6 b66035
        BNE    loc_C6EE                 ; C6E9 2603  스테레오: 첫째 피연산자
        JSR    music_track_advance      ; C6EB bdc633  모노: 둘째 피연산자
loc_C6EE
        LDB    <<7,X                    ; C6EE e607  이 연결의 캐리어
        LDU    #alg_carriers            ; C6F0 cec720
        LDD    B,U                      ; C6F3 ecc5
        ADDA   >cur_channel             ; C6F5 bb601b
        STB    >tl_count                ; C6F8 f7601e
loc_C6FB
        LDB    [<2,X]                   ; C6FB e69802
        STB    <<$0E,X                  ; C6FE e70e  페이드용으로 보관
        ADDB   >music_atten             ; C700 fb6031  마스터 레벨
        ADDB   >fade_atten              ; C703 fb602e  페이드
        CMPB   #$7F                     ; C706 c17f
        BLS    loc_C70C                 ; C708 2302
        LDB    #$7F                     ; C70A c67f  제한: 가장 작은 소리
loc_C70C
        JSR    ym_write                 ; C70C bd8000
        ADDA   #$08                     ; C70F 8b08  다음 오퍼레이터
        DEC    >tl_count                ; C711 7a601e
        BNE    loc_C6FB                 ; C714 26e5
        LDA    >stereo_mode             ; C716 b66035
        BEQ    music_next_byte          ; C719 271a  모노: 포인터가 이미 마지막 피연산자에 있음
        JSR    music_track_advance      ; C71B bdc633  스테레오: 모노용 피연산자 건너뜀
        BRA    music_next_byte          ; C71E 2015

* 연결 0-7마다: 첫 캐리어(들리는 오퍼레이터)의 TL 레지스터, 캐리어 수. 다음 캐리어는 + 8 위치. 인덱스는 연결 * 2.
alg_carriers
        FCB    $78,$01                  ; C720  연결 0: C2
        FCB    $78,$01                  ; C722
        FCB    $78,$01                  ; C724
        FCB    $78,$01                  ; C726
        FCB    $70,$02                  ; C728  연결 4: C1 과 C2
        FCB    $68,$03                  ; C72A  연결 5: M2, C1, C2
        FCB    $68,$03                  ; C72C
        FCB    $60,$04                  ; C72E  연결 7: 넷 모두

* $0B n: 음표를 끝나기 전 길이의 n/256 만큼 일찍 놓는다. 0 = 놓지 않음
music_cmd_gate
        LDA    [<2,X]                   ; C730 a69802
        STA    <<6,X                    ; C733 a706
music_next_byte
        LDD    <<2,X                    ; C735 ec02  마지막 피연산자 건너뜀
        ADDD   #$0001                   ; C737 c30001
        STD    <<2,X                    ; C73A ed02
        JMP    music_next_event         ; C73C 7ec5e8
loc_C73F
        LBSR   music_track_advance      ; C73F 17fef1  $0D 3 x: 효과 없음
        LDA    [<2,X]                   ; C742 a69802  값은 쓰이지 않음
        BRA    music_next_byte          ; C745 20ee

* $0D 0 n addr: 구간이 n번 연주될 때까지 addr부터 연주, n = 0이면 무한. $0D 1 addr: 호출. $0D 2: 복귀. $0D 3 x: 아무 일 없음.
* 트랙마다 카운터 하나와 복귀 주소 하나: 반복도 호출도 중첩할 수 없다. 1-3을 쓰는 곡은 없다.
music_cmd_jump
        LDA    [<2,X]                   ; C747 a69802
        CMPA   #$03                     ; C74A 8103
        BEQ    loc_C73F                 ; C74C 27f1  3: 건너뜀
        LDA    [<2,X]                   ; C74E a69802
        BEQ    loc_C75D                 ; C751 270a  0: 반복
        DECA                            ; C753 4a
        BEQ    loc_C782                 ; C754 272c  1: 호출
        LDD    <<$0C,X                  ; C756 ec0c  2와 그 밖: 복귀
        STD    <<2,X                    ; C758 ed02
        JMP    music_next_event         ; C75A 7ec5e8
loc_C75D
        LBSR   music_track_advance      ; C75D 17fed3
        LDA    [<2,X]                   ; C760 a69802  횟수
        BEQ    loc_C76B                 ; C763 2706  0: 무한
        INC    <<$0F,X                  ; C765 6c0f  연주한 횟수
        CMPA   <<$0F,X                  ; C767 a10f
        BEQ    loc_C776                 ; C769 270b  충분함
loc_C76B
        LBSR   music_track_advance      ; C76B 17fec5
        LDD    [<2,X]                   ; C76E ec9802  주소: 점프
        STD    <<2,X                    ; C771 ed02
        JMP    music_next_event         ; C773 7ec5e8
loc_C776
        CLR    <<$0F,X                  ; C776 6f0f  다음 반복 준비
        LDD    <<2,X                    ; C778 ec02
        ADDD   #$0003                   ; C77A c30003  횟수와 주소 건너뜀
        STD    <<2,X                    ; C77D ed02
        JMP    music_next_event         ; C77F 7ec5e8
loc_C782
        LDU    <<2,X                    ; C782 ee02
        LEAU   <<3,U                    ; C784 3343  주소 뒤
        STU    <<$0C,X                  ; C786 ef0c  복귀 주소
        LBSR   music_track_advance      ; C788 17fea8
        LDD    [<2,X]                   ; C78B ec9802  주소: 점프
        STD    <<2,X                    ; C78E ed02
        JMP    music_next_event         ; C790 7ec5e8

* $0C f a p w: LFO 주파수, 레지스터 $19 의 깊이 값 둘, w = b7 키 온 때 재시작, b1-0 파형. 어느 곡도 쓰지 않음.
music_cmd_lfo
        LDB    [<2,X]                   ; C793 e69802
        LDA    #$18                     ; C796 8618  LFO 주파수
        JSR    ym_write                 ; C798 bd8000
        JSR    music_track_advance      ; C79B bdc633
        LDB    [<2,X]                   ; C79E e69802
        LDA    #$19                     ; C7A1 8619  깊이. b7이 음높이/진폭을 고름
        JSR    ym_write                 ; C7A3 bd8000
        JSR    music_track_advance      ; C7A6 bdc633
        LDB    [<2,X]                   ; C7A9 e69802
        LDA    #$19                     ; C7AC 8619  둘째 깊이
        JSR    ym_write                 ; C7AE bd8000
        JSR    music_track_advance      ; C7B1 bdc633
        LDB    [<2,X]                   ; C7B4 e69802
        ANDB   #$80                     ; C7B7 c480  b7: ym_key_on 이 LFO를 재시작
        STB    >lfo_reset               ; C7B9 f7601d
        LDB    [<2,X]                   ; C7BC e69802
        ANDB   #$03                     ; C7BF c403  파형
        LDA    #$1B                     ; C7C1 861b
        JSR    ym_write                 ; C7C3 bd8000
        JMP    music_next_byte          ; C7C6 7ec735

* $0E addr: 27 바이트 음색을 싣는다. 음색의 TL에는 마스터 레벨이 없으므로 음량 명령이 뒤따라야 한다.
music_cmd_voice
        LDU    [<2,X]                   ; C7C9 ee9802
        LDA    ,U                       ; C7CC a6c4
        ANDA   #$07                     ; C7CE 8407  연결
        LSLA                            ; C7D0 48
        STA    <<7,X                    ; C7D1 a707  음량을 적용할 캐리어를 고름
        JSR    ym_load_voice            ; C7D3 bd83a8
        JSR    music_track_advance      ; C7D6 bdc633
        JMP    music_next_byte          ; C7D9 7ec735

* $0F : 트랙의 끝
music_cmd_end
        LDA    #$FF                     ; C7DC 86ff  A = $FF : 핸들러가 채널을 해제
        STA    ,X                       ; C7DE a784
        RTS                             ; C7E0 39

* 곡 tune_number 의 트랙 기록을 준비한다: 5개, extra_tracks 가 있으면 8개
music_init_tracks
        TST    >extra_tracks            ; C7E1 7d6036
        BEQ    loc_C7EA                 ; C7E4 2704  채널 5개
        LDB    #$08                     ; C7E6 c608  채널 8개
        BRA    loc_C7EC                 ; C7E8 2002
loc_C7EA
        LDB    #$05                     ; C7EA c605
loc_C7EC
        STB    >trk_count               ; C7EC f76026
        LDX    #trk_ch3                 ; C7EF 8e6039
loc_C7F2
        LDD    #$0101                   ; C7F2 cc0101  첫 이벤트는 다음 틱에 읽음
        STD    ,X                       ; C7F5 ed84
        CLR    <<8,X                    ; C7F7 6f08  선율
        CLR    <<$0F,X                  ; C7F9 6f0f  반복 카운터
        LEAX   <$10,X                   ; C7FB 308810
        DEC    >trk_count               ; C7FE 7a6026
        BNE    loc_C7F2                 ; C801 26ef
        LDB    #$05                     ; C803 c605  채널 3-7의 포인터
        STB    >trk_count               ; C805 f76026
        LDB    >tune_number             ; C808 f66038
        LDU    #music_tune_table        ; C80B ce9667
        LDA    #$0A                     ; C80E 860a  곡마다 2바이트 포인터 5개
        MUL                             ; C810 3d
        LDX    #trk_ch3_ptr             ; C811 8e603b  첫 기록의 데이터 포인터
        LEAU   D,U                      ; C814 33cb
loc_C816
        LDD    ,U++                     ; C816 ecc1
        STD    ,X                       ; C818 ed84
        LEAX   <$10,X                   ; C81A 308810
        DEC    >trk_count               ; C81D 7a6026
        BNE    loc_C816                 ; C820 26f4
        TST    >extra_tracks            ; C822 7d6036  끝
        BEQ    loc_C844                 ; C825 271d
        LDB    #$03                     ; C827 c603  채널 0-2의 포인터
        STB    >trk_count               ; C829 f76026
        LDU    #music_extra_table       ; C82C ce96f3  곡 $49
        LDA    >extra_tracks            ; C82F b66036
        CMPA   #$01                     ; C832 8101  1: 곡 $4D
        BNE    loc_C838                 ; C834 2602
        LEAU   <<6,U                    ; C836 3346  둘째 줄
loc_C838
        LDD    ,U++                     ; C838 ecc1
        STD    ,X                       ; C83A ed84
        LEAX   <$10,X                   ; C83C 308810
        DEC    >trk_count               ; C83F 7a6026
        BNE    loc_C838                 ; C842 26f4
loc_C844
        RTS                             ; C844 39
