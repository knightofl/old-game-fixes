; CODE1: 아케이드 코드 BC70 - BDC0 를 옮긴 것(원본: src/main/sound_request.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; ---- snd_request_always: 데모 중이라도 무조건 소리를 요청한다 (A = 소리 번호). 코인 소리만 쓴다
snd_request_always:
        ; BC70 LDB #$80 ; 큐에는 $80 표시를 먼저
        ldx #$80
        stx z:rB
        ; BC72 BSR snd_put ; 데모 여부를 묻지 않고 넣는다
        jsr snd_put
        ; BC74 TFR A,B ; 다음에 소리 번호를 넣는다
        sta z:rB
        ; BC76 BRA snd_put
        bra snd_put

; ---- snd_request: 소리 A를 요청한다. 사운드 큐에 $80, 번호를 차례로 넣는다
; 데모(game_active = 0)에서는 DIP 스위치의 데모 소리가 켜져 있어야 들어간다. Y와 B가 바뀐다.
snd_request:
        ; BC78 LDB #$80 ; $80 = 다음 바이트가 소리 번호라는 표시
        ldx #$80
        stx z:rB
        ; BC7A BSR snd_put_if_allowed ; 허락될 때만 넣는다
        jsr snd_put_if_allowed
        ; BC7C TFR A,B ; 소리 번호
        sta z:rB

; ---- snd_put_if_allowed: 소리를 내도 될 때만 B를 큐에 넣는다
snd_put_if_allowed:
        ; BC7E TST <demo_sound ; 데모에도 소리를 내는 설정이면 통과
        ldx a:demo_sound
        ; BC80 BNE snd_put
        bne snd_put
        ; BC82 TST <game_active ; 게임 중인가
        ldx a:game_active
        ; BC84 BEQ loc_BC98 ; 소리 없는 데모면 버린다
        beq loc_BC98

; ---- snd_put: B를 사운드 큐에 넣고 쓰기 위치를 한 칸 옮긴다
; 넘침 검사는 없다. 큐가 가득 차면 읽지 않은 요청을 덮어쓴다.
snd_put:
        ; BC86 LDY <sndq_wr ; 쓰기 위치
        ldx a:sndq_wr+1
        stx z:rY
        ldx a:sndq_wr
        stx z:rY+1
        ; BC89 STB ,Y+ ; 한 바이트 쓰고 다음 칸
        tax
        lda z:rB
        sta (rY)
        sax
        inc z:rY
        bne L564_
        inc z:rY+1
L564_:
        ; BC8B CMPY #$2ABF ; 큐의 끝($2ABF)을 넘으면
        ldx z:rY+1
        cpx #$2A
        bne L565_
        ldx z:rY
        cpx #$BF
L565_:
        ; BC8F BLS loc_BC95
        bcc loc_BC95
        beq loc_BC95
        ; BC91 LDY #snd_queue ; 처음으로 돌아간다
        ldx #<(snd_queue)
        stx z:rY
        ldx #>(snd_queue)
        stx z:rY+1
loc_BC95:
        ; BC95 STY <sndq_wr ; 새 쓰기 위치
        ldx z:rY
        stx a:sndq_wr+1
        ldx z:rY+1
        stx a:sndq_wr
loc_BC98:
        ; BC98 RTS
        rts

; ---- snd_stop: 소리 $00 = 명령 00 (모든 소리 정지)
; 이 아래의 루틴은 모두 번호를 A에 넣고 snd_request로 간다. 머리 주석의 명령 바이트는 snd_seq_tbl과 snd_cmds에서 찾은 것이다.
; 앞에 00이 붙은 소리는 먼저 모든 채널을 멈춘다. 방이 바뀔 때, 이름 입력이 끝날 때, 방 6을 나갈 때 등에 부른다.
snd_stop:
        ; BCE2 LDA #$00 ; 명령 00
        lda #$00
        ; BCE4 JMP snd_request
        bra snd_request

; ---- snd_bgm_room0: 소리 $02 = 명령 00, 26. 방 0의 시작 곡 (방별 곡 표 $D1B1)
snd_bgm_room0:
        ; BCE7 LDA #$02 ; 명령 00, 26
        lda #$02
        ; BCE9 JMP snd_request
        bra snd_request

; ---- snd_game_start: 소리 $03 = 명령 00, 2D. 게임을 시작해 첫 화면을 지운 뒤($672C)
snd_game_start:
        ; BCEC LDA #$03 ; 명령 00, 2D
        lda #$03
        ; BCEE JMP snd_request
        bra snd_request

; ---- snd_coin: 소리 $01 = 명령 00, 2B. 게임 중이 아닐 때 코인을 넣으면($62EB). 데모 소리 설정과 상관없이 난다
snd_coin:
        ; BCF1 LDA #$01 ; 명령 00, 2B
        lda #$01
        ; BCF3 JMP snd_request_always ; 유일하게 snd_request_always를 쓴다
        bra snd_request_always

; ---- snd_push_student: 소리 $04 = 명령 0F. 방 0에서 옆 학생을 엉덩이로 밀 때마다($95AB), 데모에서 같은 동작을 할 때($6E12)
snd_push_student:
        ; BCF6 LDA #$04 ; 명령 0F
        lda #$04
        ; BCF8 JMP snd_request
        bra snd_request

; ---- snd_knock_away: 소리 $05 = 명령 11. 학생이 의자에서 떨어질 때($9693)
snd_knock_away:
        ; BCFB LDA #$05 ; 명령 11
        lda #$05
        ; BCFD JMP snd_request
        bra snd_request

; ---- snd_throw: 소리 $06 = 명령 07. 주인공이 물건을 던질 때($8915)와 적의 투척물이 나타날 때($B2AC)
snd_throw:
        ; BD00 LDA #$06 ; 명령 07
        lda #$06
        ; BD02 JMP snd_request
        bra snd_request

; ---- snd_room_leave: 소리 $07 = 명령 2C. 방을 옮길 때 소리를 멈춘 뒤 내는 음악($68DC)
snd_room_leave:
        ; BD05 LDA #$07 ; 명령 2C
        lda #$07
        ; BD07 JMP snd_request
        bra snd_request

; ---- snd_caught: 소리 $08 = 명령 1F. 붙잡혀 game_state 6으로 넘어갈 때($6887)
snd_caught:
        ; BD0A LDA #$08 ; 명령 1F
        lda #$08
        ; BD0C JMP snd_request
        bra snd_request

; ---- snd_bgm_hall: 소리 $09 = 명령 00, 25. 방 1, 3(복도)의 시작 곡
snd_bgm_hall:
        ; BD0F LDA #$09 ; 명령 00, 25
        lda #$09
        ; BD11 JMP snd_request
        bra snd_request

; ---- snd_bgm_room4: 소리 $0A = 명령 00, 24. 방 4의 시작 곡
snd_bgm_room4:
        ; BD14 LDA #$0A ; 명령 00, 24
        lda #$0A
        ; BD16 JMP snd_request
        bra snd_request

; ---- snd_bgm_room5: 소리 $0B = 명령 00, 21. 방 5의 시작 곡
snd_bgm_room5:
        ; BD19 LDA #$0B ; 명령 00, 21
        lda #$0B
        ; BD1B JMP snd_request
        jmp snd_request

; ---- snd_thrown_hit2: 소리 $0C = 명령 09. 투척물이 벽 등에 맞을 때, 표 $F24D의 둘째 (방향 값 2)
snd_thrown_hit2:
        ; BD1E LDA #$0C ; 명령 09
        lda #$0C
        ; BD20 JMP snd_request
        jmp snd_request

; ---- snd_door_hit: 소리 $0E = 명령 19. 문에 적이 맞았을 때($C30B)
snd_door_hit:
        ; BD28 LDA #$0E ; 명령 19
        lda #$0E
        ; BD2A JMP snd_request
        jmp snd_request

; ---- snd_bgm_room2: 소리 $0F = 명령 00, 22. 방 2의 시작 곡
snd_bgm_room2:
        ; BD2D LDA #$0F ; 명령 00, 22
        lda #$0F
        ; BD2F JMP snd_request
        jmp snd_request

; ---- snd_thrown_hit4: 소리 $10 = 명령 08. 투척물이 맞을 때, 표 $F24D의 셋째 (방향 값 4)
snd_thrown_hit4:
        ; BD32 LDA #$10 ; 명령 08
        lda #$10
        ; BD34 JMP snd_request
        jmp snd_request

; ---- snd_time_warning: 소리 $11 = 명령 1C. 한 방에서 $1E00프레임(약 2분 7초)이 지났을 때($9C93)
snd_time_warning:
        ; BD37 LDA #$11 ; 명령 1C
        lda #$11
        ; BD39 JMP snd_request
        jmp snd_request

; ---- snd_extra_life: 소리 $12 = 명령 1E. 점수로 잔기가 늘 때($9BA8)
snd_extra_life:
        ; BD3C LDA #$12 ; 명령 1E
        lda #$12
        ; BD3E JMP snd_request
        jmp snd_request

; ---- snd_player_down: 소리 $13 = 명령 1A. 주인공이 튕겨 넘어질 때(문 뒤에서 튀어나온 것에 맞음 $A541, 방 2에서 춤추는 인물에 부딪힘 $C6C7)
snd_player_down:
        ; BD41 LDA #$13 ; 명령 1A
        lda #$13
        ; BD43 JMP snd_request
        jmp snd_request

; ---- snd_name_entry: 소리 $16 = 명령 00, 2A. 순위표에 들어 이름을 입력할 때의 음악($6B10)
snd_name_entry:
        ; BD50 LDA #$16 ; 명령 00, 2A
        lda #$16
        ; BD52 JMP snd_request
        jmp snd_request

; ---- snd_door_close: 소리 $18 = 명령 03. 보통 문을 닫을 때($C32D)
snd_door_close:
        ; BD5A LDA #$18 ; 명령 03
        lda #$18
        ; BD5C JMP snd_request
        jmp snd_request

; ---- snd_garden_done: 소리 $19 = 명령 00, 2F. 방 6을 끝내고 방 7로 갈 때($C14F)
snd_garden_done:
        ; BD5F LDA #$19 ; 명령 00, 2F
        lda #$19
        ; BD61 JMP snd_request
        jmp snd_request

; ---- snd_heart_out: 소리 $1A = 명령 06. 방 4의 물건이 부서져 하트가 나올 때($933E), 주운 하트가 글자 칸으로 날아갈 때($A6D3)
snd_heart_out:
        ; BD64 LDA #$1A ; 명령 06
        lda #$1A
        ; BD66 JMP snd_request
        jmp snd_request

; ---- snd_exit_open: 소리 $1B = 명령 1B. 물건을 다 모아 출구가 열릴 때 한 번($8EB3)
snd_exit_open:
        ; BD69 LDA #$1B ; 명령 1B
        lda #$1B
        ; BD6B JMP snd_request
        jmp snd_request

; ---- snd_enemy_touch: 소리 $1C = 명령 20. 적이 주인공을 붙잡은 순간($C53F 등)
snd_enemy_touch:
        ; BD6E LDA #$1C ; 명령 20
        lda #$1C
        ; BD70 JMP snd_request
        jmp snd_request

; ---- snd_headbutt: 소리 $1D = 명령 0D. 박치기 동작($9197)과 데모의 같은 장면($6F7C)
snd_headbutt:
        ; BD73 LDA #$1D ; 명령 0D
        lda #$1D
        ; BD75 JMP snd_request
        jmp snd_request

; ---- snd_letter: 소리 $1E = 명령 13. 편지 글자가 채워질 때($8E17)와 남은 보너스를 더할 때($8EF9, $90E1)
snd_letter:
        ; BD78 LDA #$1E ; 명령 13
        lda #$1E
        ; BD7A JMP snd_request
        jmp snd_request

; ---- snd_wide_door_close: 소리 $1F = 명령 02. 10번, 18번 문을 닫을 때($C323)
snd_wide_door_close:
        ; BD7D LDA #$1F ; 명령 02
        lda #$1F
        ; BD7F JMP snd_request
        jmp snd_request

; ---- snd_door_bonus: 소리 $21 = 명령 16. 복도의 문에서 나온 인물이 5000점을 줄 때($A455)
snd_door_bonus:
        ; BD87 LDA #$21 ; 명령 16
        lda #$21
        ; BD89 JMP snd_request
        jmp snd_request

; ---- snd_door_trap: 소리 $22 = 명령 17. 복도의 문 뒤에서 무언가 튀어나올 때($A4F2)
snd_door_trap:
        ; BD8C LDA #$22 ; 명령 17
        lda #$22
        ; BD8E JMP snd_request
        jmp snd_request

; ---- snd_hall_throw: 소리 $23 = 명령 18. 복도의 인물이 물건을 던질 때($B992)
snd_hall_throw:
        ; BD91 LDA #$23 ; 명령 18
        lda #$23
        ; BD93 JMP snd_request
        jmp snd_request

; ---- snd_name_done: 소리 $25 = 명령 3F. 이름 입력을 마쳤을 때 되풀이하던 음악(2A)을 끝내게 한다($6C05)
snd_name_done:
        ; BD9B LDA #$25 ; 명령 3F
        lda #$25
        ; BD9D JMP snd_request
        jmp snd_request

; ---- snd_secret_near: 소리 $26 = 명령 01. 방 4의 숨은 보너스 자리 앞에 섰을 때($942B)
snd_secret_near:
        ; BDA0 LDA #$26 ; 명령 01
        lda #$26
        ; BDA2 JMP snd_request
        jmp snd_request

; ---- snd_bgm_room6: 소리 $28 = 명령 00, 28. 방 6의 시작 곡
snd_bgm_room6:
        ; BDAA LDA #$28 ; 명령 00, 28
        lda #$28
        ; BDAC JMP snd_request
        jmp snd_request

; ---- snd_thrown_hit0: 소리 $29 = 명령 0A. 투척물이 맞을 때, 표 $F24D의 첫째 (방향 값 0)
snd_thrown_hit0:
        ; BDAF LDA #$29 ; 명령 0A
        lda #$29
        ; BDB1 JMP snd_request
        jmp snd_request

; ---- snd_room_ready: 소리 $2A = 명령 1D. 방이 다 그려지고 시작을 알리는 글자를 낼 때($905B)
snd_room_ready:
        ; BDB4 LDA #$2A ; 명령 1D
        lda #$2A
        ; BDB6 JMP snd_request
        jmp snd_request

; ---- snd_pickup: 소리 $2B = 명령 15. 복도의 물건을 주웠을 때($9F6E)와 넓은 문 뒤의 물건을 얻었을 때($A5F9)
snd_pickup:
        ; BDB9 LDA #$2B ; 명령 15
        lda #$2B
        ; BDBB JMP snd_request
        jmp snd_request

; ---- snd_garden_ambient: 소리 $2C = 명령 0B. 방 6에서 256프레임마다 되풀이($B217)
snd_garden_ambient:
        ; BDBE LDA #$2C ; 명령 0B
        lda #$2C
        ; BDC0 JMP snd_request
        jmp snd_request
