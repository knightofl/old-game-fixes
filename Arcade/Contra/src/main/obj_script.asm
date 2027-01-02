* obj_script - 시작 주소 $BDDD
* 물체 스크립트의 공통 진행기.

* 플레이어의 몸 스크립트: 표 U, 그다음 플레이어 번호, 상태, 무기(+5 비트 1-2). 9176 과 98E6 에서 점프해 온다
player_set_body
        LDA    #$0A                     ; BDDD 860a  뱅크 A에 스크립트가 있다
        STA    IO_BANKSWITCH            ; BDDF b77000
        LDA    <<-$0D,X                 ; BDE2 a613  첫째 인덱스: 플레이어 번호
        LSLA                            ; BDE4 48
        LDU    A,U                      ; BDE5 eec6
        LDA    <<-$0F,X                 ; BDE7 a611  둘째 인덱스: 종류
        LSLA                            ; BDE9 48
        LDU    A,U                      ; BDEA eec6
        LDA    <<5,X                    ; BDEC a605  셋째 인덱스: +5 비트 1-2
        ANDA   #$06                     ; BDEE 8406
        LDU    A,U                      ; BDF0 eec6
        CLR    <$38,X                   ; BDF2 6f8838  넷째 부분 없음
        JMP    script_set               ; BDF5 7ebe31

* X의 부분 2와 3의 스크립트를 시작한다. 입력: U = 표; 인덱스는 -$0D, 다음 +5 비트 1-2, 다음 방향 -3
script_set_upper_dir
        LDA    #$0A                     ; BDF8 860a
        STA    IO_BANKSWITCH            ; BDFA b77000
        LDA    <<-$0D,X                 ; BDFD a613  플레이어 번호 / 유형
        LSLA                            ; BDFF 48
        LDU    A,U                      ; BE00 eec6
        LDA    <<5,X                    ; BE02 a605  무기 비트 1-2
        ANDA   #$06                     ; BE04 8406
        LDU    A,U                      ; BE06 eec6
        JMP    comp_start_lower_by_dir  ; BE08 7e72e0  방향별, 둘째 타이머 +$14

* 방향 없는 script_set_upper_dir
script_set_upper
        LDA    #$0A                     ; BE0B 860a
        STA    IO_BANKSWITCH            ; BE0D b77000
        LDA    <<-$0D,X                 ; BE10 a613  첫째 인덱스: 플레이어 번호
        LSLA                            ; BE12 48
        LDU    A,U                      ; BE13 eec6
        LDA    <<5,X                    ; BE15 a605  둘째 인덱스: +5 비트 1-2
        ANDA   #$06                     ; BE17 8406
        LDU    A,U                      ; BE19 eec6
        JMP    comp_start_lower         ; BE1B 7e72e5

* X의 첫 부분(또는 전체)의 스크립트를 시작한다. 입력: U = 표; 인덱스는 -$0D, 다음 +5 비트 1-2
script_set_body
        LDA    #$0A                     ; BE1E 860a
        STA    IO_BANKSWITCH            ; BE20 b77000
        LDA    <<-$0D,X                 ; BE23 a613  첫째 인덱스: 플레이어 번호
        LSLA                            ; BE25 48
        LDU    A,U                      ; BE26 eec6
        LDA    <<5,X                    ; BE28 a605  둘째 인덱스: +5 비트 1-2
        ANDA   #$06                     ; BE2A 8406
        LDU    A,U                      ; BE2C eec6
        CLR    <$38,X                   ; BE2E 6f8838  넷째 부분 없음; script_set 에서 이어진다

* 물체 X에 스크립트 U(뱅크 A)를 시작한다. 스크립트: 속성, 유형 / 코드 상위, 그다음 코드와 시간의 항목들. +3, +4, -4, -6과 코드를 설정. A, B, U, Y를 파괴; 뱅크 A가 선택된 채로 남는다
script_set
        LDA    #$0A                     ; BE31 860a
        STA    IO_BANKSWITCH            ; BE33 b77000
        JMP    comp_start               ; BE36 7e72ca

* 물체 X의 실행 중인 스크립트를 한 프레임 진행하고 부분을 배치한다. 뱅크 A가 선택된 채로 남는다
obj_animate
        LDA    #$0A                     ; BE39 860a
        STA    IO_BANKSWITCH            ; BE3B b77000
        JMP    comp_animate             ; BE3E 7e73a9

* 표 U가 방향(-3, b0-3)에 주는 스크립트를 시작한다. -3의 b4-5 를 속성에 더한다
script_set_by_dir
        LDA    #$0A                     ; BE41 860a
        STA    IO_BANKSWITCH            ; BE43 b77000
        JMP    shot_set_picture         ; BE46 7e7662

* 물체 기록에서 두 스프라이트 버퍼를 쓴다
sprites_build
        CLRA                            ; BE49 4f  뱅크 0
        STA    IO_BANKSWITCH            ; BE4A b77000
        JMP    sprite_list_build        ; BE4D 7e6000
