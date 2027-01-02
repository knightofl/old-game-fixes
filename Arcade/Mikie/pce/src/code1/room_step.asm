; CODE1: 아케이드 코드 C0D2 - C311 를 옮긴 것(원본: src/main/room_step.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- room_step: 게임 중 매 프레임, 주인공과 적이 움직인 뒤에 부르는 처리 목록 ($6863)
room_step:
        ; C0D2 JSR check_player_hit ; 적이나 물건에 맞았는가
        jsr check_player_hit
        ; C0D5 JSR pick_hearts ; 하트와 물건 줍기
        jsr pick_hearts
        ; C0D8 JSR hearts_update ; 모은 하트에 따라 편지 글자 보이기
        jsr hearts_update
        ; C0DB JSR draw_hearts ; 주울 것을 화면에 놓기
        jsr draw_hearts
        ; C0DE JSR update_doors ; 복도의 문 뒤 사건
        jsr update_doors
        ; C0E1 JSR draw_hall_marker ; 복도의 깜박이는 표시
        jsr draw_hall_marker
        ; C0E4 JSR hall_arrow_blink ; 복도의 화살표 점멸
        jsr hall_arrow_blink
        ; C0E7 JSR heart_fly_start ; 주운 하트를 날릴 준비
        jsr heart_fly_start
        ; C0EA JSR heart_fly_move ; 날아가는 하트의 이동
        jsr heart_fly_move
        ; C0ED JSR blink_and_mark ; 방 4, 5의 깜박이는 표식
        jsr blink_and_mark
        ; C0F0 JSR last_heart_students ; 방 시작 직후의 정리
        jsr last_heart_students
        ; C0F3 JSR secret_room4_near ; 방 4의 숨은 보너스 자리
        jsr secret_room4_near
        ; C0F6 JSR door_hit_obj1 ; 문에 맞은 obj1
        jsr door_hit_obj1
        ; C0F9 JSR door_hit_obj13 ; 문에 맞은 obj13
        jsr door_hit_obj13
        ; C0FC JSR door_hit_obj3 ; 문에 맞은 obj3
        jsr door_hit_obj3
        ; C0FF JSR check_enemy_hit ; 던진 물건이 적에 맞았는가
        jsr check_enemy_hit
        ; C102 JSR door_timer_step ; 열린 문 닫기
        jsr door_timer_step
        ; C105 JSR garden_exit_check ; 방 6의 끝
        jsr garden_exit_check
        ; C108 JSR door_control ; 문 열고 나가기
        jsr door_control
        ; C10B LDA <stage ; 방마다 다른 처리
        lda a:stage
        ; C10D BEQ room_step_students ; 방 0
        beq room_step_students
        ; C10F CMPA #$02 ; 방 2가 아니면 끝
        cmp #$02
        ; C111 BNE room_step_popups ; (방 1, 3-7)
        bne room_step_popups
        ; C113 LDA obj0_state ; 방 2: 이미 넘어지는 중(동작 6)이면
        lda a:obj0_state
        ; C116 CMPA #$06
        cmp #$06
        ; C118 BEQ room_step_popups ; 검사하지 않는다
        beq room_step_popups
        ; C11A JSR bump_objects ; 춤추는 인물과 부딪혔는가
        jsr bump_objects
        ; C11D BRA room_step_popups
        bra room_step_popups
room_step_students:
        ; C11F JSR students_step ; 방 0: 밀려난 학생의 이동
        jsr students_step
        ; C122 JSR student_shove ; 오래 붙어 있으면 학생이 밀쳐 낸다
        jsr student_shove
room_step_popups:
        ; C125 JSR popup_timers ; 점수 글자의 표시 시간
        jsr popup_timers
        ; C128 RTS
        rts

; ---- garden_exit_check: 방 6에서 하트를 다 모으고 위쪽 가운데로 가면 방 7(엔딩)로 넘어간다
garden_exit_check:
        ; C129 LDA <stage ; 방 6에서만
        lda a:stage
        ; C12B CMPA #$06
        cmp #$06
        ; C12D BNE loc_C159 ; 다른 방이면 끝
        bne loc_C159
        ; C12F LDA exit_open ; 하트를 다 모았는가
        lda a:exit_open
        ; C132 BEQ loc_C159 ; 아직 다 모으지 않았다
        beq loc_C159
        ; C134 LDA obj0_y ; Y $8C 이상이고
        lda a:obj0_y
        ; C137 CMPA #$8C
        cmp #$8C
        ; C139 BCS loc_C159 ; 아직 아래쪽이다
        bcc loc_C159
        ; C13B LDA obj0_x ; X $68부터
        lda a:obj0_x
        ; C13E CMPA #$68
        cmp #$68
        ; C140 BCS loc_C159 ; 왼쪽 밖이면 아직
        bcc loc_C159
        ; C142 CMPA #$98 ; $98까지면
        cmp #$98
        ; C144 BHI loc_C159
        beq L590_
        bcs loc_C159
L590_:
        ; C146 CLR obj0_flags ; 주인공 표시와
        stz a:obj0_flags
        ; C149 CLR obj15_12 ; obj15 표시를 지우고
        stz a:obj15_12
        ; C14C JSR snd_stop ; 소리를 멈춘 뒤
        jsr snd_stop
        ; C14F JSR snd_garden_done ; 완료 음악
        jsr snd_garden_done
        ; C152 LDD #$0705 ; 방 7, 단계 5(다음 방 준비)로
        ldx #$05
        stx z:rB
        lda #$07
        ; C155 STA <stage
        sta a:stage
        ; C157 STB <game_state
        ldx z:rB
        stx a:game_state
loc_C159:
        ; C159 RTS
        rts

; ---- door_open_sound: 문(U)을 여는 소리. 문 $0A, $12는 다른 소리를 쓴다
door_open_sound:
        ; C30F LDA #$01 ; 1 = 열기
        lda #$01
        ; C311 BRA door_sound
        bra door_sound
