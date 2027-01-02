* sprite_build.asm - $98D8 부터

* ---- calc_draw_flip: 이번 프레임의 스프라이트 좌표 방향을 정한다
* 2P 차례이고 $2942가 1이면 뒤집고, DIP 스위치의 화면 뒤집기로 다시 뒤집는다. 결과는 draw_flip.
* $2942는 DIP가 "테이블"일 때 1이 된다(MAME의 DSW2 비트 2 뜻과 $6146-$614E 기준).
calc_draw_flip
        LDB    <cocktail_mode           ; 98D8 d642     테이블형이고
        ANDB   <cur_player              ; 98DA d41e     2P 차례일 때만 1
        LDA    IO_DSW3                  ; 98DC b62403   화면 뒤집기 스위치 (0 = ON)
        ANDA   #$01                     ; 98DF 8401
        BNE    draw_flip_set            ; 98E1 2602     OFF면 그대로
        EORB   #$01                     ; 98E3 c801     ON이면 반대로
draw_flip_set
        STB    <draw_flip               ; 98E5 d7fa
        RTS                             ; 98E7 39

* ---- build_sprites: 객체 전체를 스프라이트 버퍼로 옮긴다. IRQ가 다음 프레임 앞에서 하드웨어로 복사한다
* 앞쪽은 큰 객체 obj0-obj16(위치 순서, 각 2장), $3740부터는 작은 객체 sub0-sub9(순서 고정).
build_sprites
        BSR    build_sorted             ; 98E8 8d15     큰 객체를 정렬해서 넣는다
        LDU    #small_sprites           ; 98EA ce3740   작은 객체의 자리
        LDA    #$0A                     ; 98ED 860a     10개
        LDX    #sub0_ix                 ; 98EF 8e2fc8   sub0부터
        STA    <tmp_50                  ; 98F2 9750
small_loop
        JSR    put_sprite               ; 98F4 bd998b   스프라이트 한 장을 쓴다
        LEAX   <$20,X                   ; 98F7 308820   다음 작은 객체
        DEC    <tmp_50                  ; 98FA 0a50     한 개 끝
        BNE    small_loop               ; 98FC 26f6
        RTS                             ; 98FE 39

* ---- build_sorted: 켜져 있는 큰 객체를 Y가 큰 순서로 정렬해 sprite_buf에 쓴다
* Y가 큰(화면 위쪽, 먼) 객체가 버퍼 앞에, 가까운 객체가 뒤에 온다. 버퍼에 14개(28장)까지만 들어간다.
* 정렬은 버블 정렬이며 목록은 $2890부터 3바이트씩이다. 17개가 모두 켜지면 $28C0-$28C2의 변수까지 덮는다.
* ? 켜진 객체가 정확히 하나면 반복 횟수가 0 - 1로 넘쳐 목록 밖까지 정렬하게 된다. 원작 버그 후보(실제로 일어나는지는 미확인).
build_sorted
        LDX    #obj0_ix                 ; 98FF 8e2c10
        LDU    #draw_list               ; 9902 ce2890   정렬 목록
        LDB    #$11                     ; 9905 c611     객체 17개
        CLR    <tmp_51                  ; 9907 0f51     켜진 객체 수
collect_loop
        LDA    <<-$10,X                 ; 9909 a610     켜져 있는가
        BEQ    collect_next             ; 990B 2708
        INC    <tmp_51                  ; 990D 0c51
        LDA    <<-$0A,X                 ; 990F a616     정렬 기준은 Y좌표
        STA    ,U+                      ; 9911 a7c0     Y와
        STX    ,U++                     ; 9913 afc1     객체 포인터를 목록에
collect_next
        LEAX   <$38,X                   ; 9915 308838   다음 객체
        DECB                            ; 9918 5a       17개를 모두 본다
        BNE    collect_loop             ; 9919 26ee
        LDA    <tmp_51                  ; 991B 9651     켜진 객체 수
        BEQ    no_objects               ; 991D 2767     하나도 없으면 버퍼만 비운다
        CMPA   #$0E                     ; 991F 810e     14개 이상이면 목록 뒤를 지우지 않는다 (끝 표시는 원래 0인 자리에 기댄다)
        BCC    sort_start               ; 9921 2409
        CLRB                            ; 9923 5f
clear_rest
        STB    ,U+                      ; 9924 e7c0     남은 칸을 0으로. 포인터 0이 목록의 끝이다
        CMPU   #$28BA                   ; 9926 118328ba 목록의 14번째 자리 끝까지
        BCS    clear_rest               ; 992A 25f8
sort_start
        LDA    <tmp_51                  ; 992C 9651
        STA    <tmp_52                  ; 992E 9752     이번 회에 비교할 개수
        DECA                            ; 9930 4a       회수 = 개수 - 1
        STA    <tmp_50                  ; 9931 9750
sort_pass
        LDU    #draw_list               ; 9933 ce2890   목록 처음부터
sort_compare
        DEC    <tmp_51                  ; 9936 0a51     이번 회가 끝났는가
        BEQ    sort_pass_end            ; 9938 271c
        LDA    ,U                       ; 993A a6c4     앞 항목의 Y
        LEAU   <<3,U                    ; 993C 3343
        CMPA   ,U                       ; 993E a1c4     뒤 항목의 Y와 비교
        BCC    sort_compare             ; 9940 24f4     앞이 크거나 같으면 그대로
        LDX    ,U                       ; 9942 aec4     두 항목(3바이트)을 맞바꾼다
        LDA    <<2,U                    ; 9944 a642
        LDY    <<-3,U                   ; 9946 10ae5d   앞 항목
        LDB    <<-1,U                   ; 9949 e65f
        STX    <<-3,U                   ; 994B af5d     큰 쪽을 앞으로
        STA    <<-1,U                   ; 994D a75f     옮긴 항목의 Y
        STY    ,U                       ; 994F 10afc4   작은 쪽을 뒤로
        STB    <<2,U                    ; 9952 e742     옮긴 항목의 Y
        BRA    sort_compare             ; 9954 20e0
sort_pass_end
        DEC    <tmp_50                  ; 9956 0a50     남은 회수
        BEQ    emit_sorted              ; 9958 2708
        DEC    <tmp_52                  ; 995A 0a52     맨 뒤는 정해졌으므로 하나 줄인다
        LDA    <tmp_52                  ; 995C 9652     새 비교 개수
        STA    <tmp_51                  ; 995E 9751
        BRA    sort_pass                ; 9960 20d1
emit_sorted
        LDY    #draw_list_ptr           ; 9962 108e2891 정렬된 객체 포인터
        LDU    #sprite_buf              ; 9966 ce36d0   스프라이트 버퍼 처음
emit_loop
        LDX    ,Y                       ; 9969 aea4     다음 객체
        BEQ    hide_rest                ; 996B 270b     0이면 끝
        BSR    put_sprite               ; 996D 8d1c     첫 번째 스프라이트
        LEAX   <$28,X                   ; 996F 308828   객체 안의 두 번째 스프라이트(+$28)로
        BSR    put_sprite               ; 9972 8d17     같은 형식이라 같은 루틴으로 쓴다
        LEAY   <<3,Y                    ; 9974 3123     목록의 다음 항목
        BRA    emit_loop                ; 9976 20f1
hide_rest
        LDA    #$FC                     ; 9978 86fc     Y = $FC는 화면 밖(표시 안 함)
hide_loop
        CMPU   #small_sprites           ; 997A 11833740 작은 객체 자리 앞까지
        BCC    put_sprite_rts           ; 997E 2426
        STA    <<1,U                    ; 9980 a741     남은 칸을 감춘다
        LEAU   <<4,U                    ; 9982 3344
        BRA    hide_loop                ; 9984 20f4
no_objects
        LDU    #sprite_buf              ; 9986 ce36d0   버퍼 전체를 감춘다
        BRA    hide_rest                ; 9989 20ed

* ---- put_sprite: 객체의 스프라이트 한 장을 하드웨어 형식 4바이트로 쓴다
* X = 객체 + $10, U = 버퍼(4 증가). 속성, Y, 타일, X의 순서다.
* 화면이 90도 돌아 있어 게임의 X좌표가 하드웨어 Y로, 게임의 Y좌표가 하드웨어 X로 들어간다.
put_sprite
        LDB    <draw_flip               ; 998B d6fa     좌표 방향
        BEQ    put_sprite_rev           ; 998D 2718     뒤집힌 배치
        LDB    <<-$10,X                 ; 998F e610     켜져 있는가
        BEQ    put_sprite_off           ; 9991 272d
        LDD    <<-8,X                   ; 9993 ec18     A = 타일, B = 속성
        EORB   #$10                     ; 9995 c810     뒤집기 비트를 반대로
        STB    ,U+                      ; 9997 e7c0     하드웨어 +0
        LDB    <<-$0C,X                 ; 9999 e614     게임 X
        COMB                            ; 999B 53       방향을 뒤집어
        SUBB   #$03                     ; 999C c003     위치 보정
        STB    ,U+                      ; 999E e7c0     하드웨어 Y
        STA    ,U+                      ; 99A0 a7c0     타일
        LDB    <<-$0A,X                 ; 99A2 e616     게임 Y를 그대로 하드웨어 X로
        STB    ,U+                      ; 99A4 e7c0     하드웨어 X
put_sprite_rts
        RTS                             ; 99A6 39
put_sprite_rev
        LDB    <<-$10,X                 ; 99A7 e610     켜져 있는가
        BEQ    put_sprite_off           ; 99A9 2715
        LDD    <<-8,X                   ; 99AB ec18     A = 타일, B = 속성
        STB    ,U+                      ; 99AD e7c0     속성은 그대로
        LDB    <<-$0C,X                 ; 99AF e614     게임 X
        COMB                            ; 99B1 53       방향을 뒤집어
        SUBB   #$05                     ; 99B2 c005     위치 보정
        STB    ,U+                      ; 99B4 e7c0     하드웨어 Y
        STA    ,U+                      ; 99B6 a7c0     타일
        LDB    <<-$0A,X                 ; 99B8 e616     게임 Y
        COMB                            ; 99BA 53       이쪽도 뒤집는다
        SUBB   #$0F                     ; 99BB c00f     위치 보정
        STB    ,U+                      ; 99BD e7c0     하드웨어 X
        RTS                             ; 99BF 39
put_sprite_off
        LDA    #$FC                     ; 99C0 86fc     꺼진 객체는 화면 밖으로
        STA    <<1,U                    ; 99C2 a741     하드웨어 Y
        LEAU   <<4,U                    ; 99C4 3344     자리는 하나 쓴다
        RTS                             ; 99C6 39
