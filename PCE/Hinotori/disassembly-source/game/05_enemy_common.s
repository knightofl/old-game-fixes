; =============================================================================================
; 적(객체 A) 공용: 배열 갱신, 이동, 피해, 색, 스프라이트 속성 만들기
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "ZCODE"

; ---- enemyA_update_all   원본 1:6819  (원본 파일 2819h)
; 객체 A(적·보스·폭발 등)의 한 틱 처리: 먼저 새 객체를 만들고, 아래로 이어져 10칸을 갱신한다.
; 호출: 뱅크 0 5C7Eh(play_update의 평소 경로). 타입 처리 루틴 때문에 A000h 창은 뱅크 3이어야 한다.
z_enemyA_update_all:
    jsr z_object_a_spawners         ; 1:6819 call object_a_spawners             예약 생성, 자동 출현, 편대 목록, 편대 슬롯 처리

; ---- enemyA_update_slots   원본 1:681C  (원본 파일 281Ch)
; 객체 A 10칸을 차례로 갱신한다. 새로 만들지는 않는다.
; 칸마다: 일괄 파괴 변환 → 타입별 처리 → 가속 → 이동 → 색 → 짝 객체 위치 → 피격 → 화면 밖 해제.
; 파괴: AF, BC, DE, HL, IX. 호출: 6819h에서 이어짐, 뱅크 0 5CC0h(플레이어 사망 중), 뱅크 6 AF83h(엔딩).
; 타입 31h~33h의 처리 루틴은 뱅크 6에 있으므로 엔딩에서는 A000h 창이 뱅크 6이다.
z_enemyA_update_slots:
    ldx #<g_enemyA                  ; 1:681C ld ix,g_enemyA                     객체 A 배열의 첫 칸
    stx zIX
    ldx #>g_enemyA
    stx zIX+1
    ldx #$0A                        ; 1:6820 ld b,00ah                          10칸
    stx zB0
z_L_6822:
    lda (zIX)                       ; 1:6822 ld a,(ix+000h)                     +00h: 객체 타입
                                    ; 1:6825 and a                              0 = 빈 칸이면 건너뜀
    beq z_L_685A                    ; 1:6826 jr z,L_685A
    ldx zB0                         ; 1:6828 push bc                            남은 칸 수 보관
    phx
    ldx zC0
    phx
    lda g_screen_clear_now          ; 1:6829 ld a,(g_screen_clear_now)          이번 틱이 적 일괄 파괴 중인가
                                    ; 1:682C and a
    beq r1_682D                     ; 1:682D call nz,obj_screen_clear_convert   맞으면 흩어지는 객체(3Ah)로 바꿔 본다
    jsr z_obj_screen_clear_convert
r1_682D:
    ldx zIX+1                       ; 1:6830 push ix                            처리 루틴이 IX를 바꿔도 되도록 보관
    phx
    ldx zIX
    phx
    jsr z_enemyA_dispatch           ; 1:6832 call enemyA_dispatch               타입별 갱신 루틴
    plx                             ; 1:6835 pop ix
    stx zIX
    plx
    stx zIX+1
    ldy #$0B                        ; 1:6837 bit 0,(ix+00bh)                    +0Bh bit0: 가속 사용
    lda (zIX),y
    and #$01
    beq r1_683B                     ; 1:683B call nz,obj_apply_accel            속도 += 가속도
    jsr z_obj_apply_accel
r1_683B:
    ldy #$06                        ; 1:683E bit 0,(ix+006h)                    +06h bit0: 속도 사용
    lda (zIX),y
    and #$01
    beq r1_6842                     ; 1:6842 call nz,obj_apply_velocity         좌표 += 속도
    jsr z_obj_apply_velocity
r1_6842:
    jsr z_obj_update_colors         ; 1:6845 call obj_update_colors             점멸 중이면 색을 지우고, 끝나면 되돌린다
    ldy #$68                        ; 1:6848 bit 0,(ix+068h)                    +68h bit0: 바로 앞 칸의 짝 객체를 데리고 다님
    lda (zIX),y
    and #$01
    beq r1_684C                     ; 1:684C call nz,obj_copy_pos_to_prev_slot  내 좌표를 앞 칸에 복사
    jsr z_obj_copy_pos_to_prev_slot
r1_684C:
    ldy #$13                        ; 1:684F ld a,(ix+013h)                     +13h: 충돌 검사가 적어 둔 피격 플래그
    lda (zIX),y
                                    ; 1:6852 and a
    beq r1_6853                     ; 1:6853 call nz,enemyA_on_hit              피해 계산과 격파 처리
    jsr z_enemyA_on_hit
r1_6853:
    jsr z_obj_free_if_offscreen     ; 1:6856 call obj_free_if_offscreen         타입 처리에서 이미 해제된 칸도 이 검사를 거친다
    plx                             ; 1:6859 pop bc
    stx zC0
    plx
    stx zB0
z_L_685A:
    ldx #<$0080                     ; 1:685A ld de,00080h                       칸 간격 80h바이트
    stx zE0
    stz zD0
    clc                             ; 1:685D add ix,de
    lda zIX
    adc zE0
    sta zIX
    lda zIX+1
    adc zD0
    sta zIX+1
    dec zB0                         ; 1:685F djnz L_6822                        다음 칸
    bne z_L_6822
    rts                             ; 1:6861 ret

; ---- obj_copy_pos_to_prev_slot   원본 1:6862  (원본 파일 2862h)
; 객체의 Y와 X 정수부를 바로 앞 칸(IX-80h)의 객체에 복사한다. +68h bit0이 켜진 객체가 매 틱 쓴다.
; 입력: IX. 파괴: A. 쓰는 곳은 IX-7Dh, IX-7Bh = 앞 칸의 +03h, +05h이며 뒤 칸(+83h/+85h)이 아니다.
; 보스는 부속 판정 객체(34h~39h)를 먼저 만들고 본체를 다음에 만들어 이 배치를 이용한다.
; [이식] HuC6280의 (주소),Y에는 음수 거리가 없어 ld (ix-7Dh),a를 그대로 옮길 수 없다. 앞 칸의 주소를 계산해 X와 Y를 복사한다.
;        원본 1:6862~686E: ld a,(ix+003h) / ld (ix-07dh),a / ld a,(ix+005h) / ld (ix-07bh),a / ret
z_obj_copy_pos_to_prev_slot:
    ldx zH0                         ; 1:6862 push hl
    phx
    ldx zL0
    phx
    ldx zD0                         ; 1:6862 push de
    phx
    ldx zE0
    phx
    ldx zIX+1                       ; 1:6862 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:6862 pop hl
    stx zL0
    plx
    stx zH0
    ldx #<$FF83                     ; 1:6862 ld de,0ff83h
    stx zE0
    ldx #>$FF83
    stx zD0
    clc                             ; 1:6862 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldy #$03                        ; 1:6862 ld a,(ix+003h)
    lda (zIX),y
    sta (zHL0)                      ; 1:6862 ld (hl),a
    inc zL0                         ; 1:6862 inc l
    inc zL0                         ; 1:6862 inc l
    ldy #$05                        ; 1:6862 ld a,(ix+005h)
    lda (zIX),y
    sta (zHL0)                      ; 1:6862 ld (hl),a
    plx                             ; 1:6862 pop de
    plx
    plx                             ; 1:6862 pop hl
    plx
    rts                             ; 1:6862 ret

; ---- enemyA_dispatch   원본 1:686F  (원본 파일 286Fh)
; 타입별 갱신 루틴으로 분기한다. 입력: IX. 처리 루틴의 ret은 enemyA_update_slots로 돌아간다.
z_enemyA_dispatch:
    lda (zIX)                       ; 1:686F ld a,(ix+000h)                     +00h: 타입 (1~3Ah)
    dec a                           ; 1:6872 dec a                              표는 타입 1부터 시작한다
    tax                             ; 1:6873 call jump_inline_table             바로 뒤의 주소표에서 A번째로 점프
    lda t_1_6873_b,x
    sax
    asl a
    tay
    lda t_1_6873,y
    sta zFar
    lda t_1_6873+1,y
    sta zFar+1
    sax
    jmp far_call

; ---- obj_apply_accel   원본 1:68F7  (원본 파일 28F7h)
; 속도에 가속도를 더한다(16비트, 8.8 고정소수점). 입력: IX. 파괴: DE, HL, F
; 호출: 683Bh(+0Bh bit0이 켜진 객체). 뱅크 3과 뱅크 6의 코드도 직접 부른다.
z_obj_apply_accel:
    ldy #$0C                        ; 1:68F7 ld e,(ix+00ch)                     +0Ch/0Dh: Y 가속도
    lda (zIX),y
    sta zE0
    ldy #$0D                        ; 1:68FA ld d,(ix+00dh)
    lda (zIX),y
    sta zD0
    ldy #$07                        ; 1:68FD ld l,(ix+007h)                     +07h/08h: Y 속도
    lda (zIX),y
    sta zL0
    ldy #$08                        ; 1:6900 ld h,(ix+008h)
    lda (zIX),y
    sta zH0
    clc                             ; 1:6903 add hl,de                          vy += ay (속도에 가속도)
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldy #$07                        ; 1:6904 ld (ix+007h),l                     새 Y 속도 저장
    lda zL0
    sta (zIX),y
    ldy #$08                        ; 1:6907 ld (ix+008h),h
    lda zH0
    sta (zIX),y
    ldy #$0E                        ; 1:690A ld e,(ix+00eh)                     +0Eh/0Fh: X 가속도
    lda (zIX),y
    sta zE0
    ldy #$0F                        ; 1:690D ld d,(ix+00fh)
    lda (zIX),y
    sta zD0
    ldy #$09                        ; 1:6910 ld l,(ix+009h)                     +09h/0Ah: X 속도
    lda (zIX),y
    sta zL0
    ldy #$0A                        ; 1:6913 ld h,(ix+00ah)
    lda (zIX),y
    sta zH0
    clc                             ; 1:6916 add hl,de                          vx += ax (속도에 가속도)
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldy #$09                        ; 1:6917 ld (ix+009h),l                     새 X 속도 저장
    lda zL0
    sta (zIX),y
    ldy #$0A                        ; 1:691A ld (ix+00ah),h
    lda zH0
    sta (zIX),y
    rts                             ; 1:691D ret

; ---- obj_apply_velocity   원본 1:691E  (원본 파일 291Eh)
; 좌표에 속도를 더한다. Y를 갱신한 뒤 DE = X 속도로 아래 obj_add_de_to_x에 이어진다.
; 입력: IX. 파괴: DE, HL, F
z_obj_apply_velocity:
    ldy #$07                        ; 1:691E ld e,(ix+007h)                     +07h/08h: Y 속도 (8.8)
    lda (zIX),y
    sta zE0
    ldy #$08                        ; 1:6921 ld d,(ix+008h)
    lda (zIX),y
    sta zD0
    ldy #$02                        ; 1:6924 ld l,(ix+002h)                     +02h/03h: Y 좌표 (소수부/정수부)
    lda (zIX),y
    sta zL0
    ldy #$03                        ; 1:6927 ld h,(ix+003h)
    lda (zIX),y
    sta zH0
    clc                             ; 1:692A add hl,de                          Y 좌표 += vy
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldy #$02                        ; 1:692B ld (ix+002h),l                     새 Y 좌표 저장
    lda zL0
    sta (zIX),y
    ldy #$03                        ; 1:692E ld (ix+003h),h
    lda zH0
    sta (zIX),y
    ldy #$09                        ; 1:6931 ld e,(ix+009h)                     +09h/0Ah: X 속도
    lda (zIX),y
    sta zE0
    ldy #$0A                        ; 1:6934 ld d,(ix+00ah)                     DE = X 속도
    lda (zIX),y
    sta zD0

; ---- obj_add_de_to_x   원본 1:6937  (원본 파일 2937h)
; X 좌표(+04h/05h, 8.8)에 DE를 더한다. 입력: IX, DE. 파괴: HL, F
; 호출: 위에서 이어짐, 뱅크 3 A251h·A25Eh(고정된 왼쪽 이동량).
z_obj_add_de_to_x:
    ldy #$04                        ; 1:6937 ld l,(ix+004h)                     +04h: X 소수부
    lda (zIX),y
    sta zL0
    ldy #$05                        ; 1:693A ld h,(ix+005h)                     +05h: X 정수부
    lda (zIX),y
    sta zH0
    clc                             ; 1:693D add hl,de                          X 좌표 += DE
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldy #$04                        ; 1:693E ld (ix+004h),l                     새 X 좌표 저장
    lda zL0
    sta (zIX),y
    ldy #$05                        ; 1:6941 ld (ix+005h),h
    lda zH0
    sta (zIX),y
    rts                             ; 1:6944 ret

; ---- enemyA_on_hit   원본 1:6945  (원본 파일 2945h)
; 피격 플래그가 있는 객체 A의 피해를 계산하고, 격파됐으면 점수·아이템·폭발을 처리한다.
; 입력: IX. 격파되지 않았으면 바로 돌아간다. 호출: 6853h, 뱅크 2 9FBDh·9FC9h.
; 아이템 번호는 +15h의 하위 4비트이다. 예외는 타입 01h, 0Eh, 1Ah이다.
z_enemyA_on_hit:
    jsr z_obj_apply_damage          ; 1:6945 call obj_apply_damage              carry = 격파됨
    bcs r1_6948                     ; 1:6948 ret nc                             아직 체력이 남음
    rts
r1_6948:
    lda (zIX)                       ; 1:6949 ld a,(ix+000h)
    cmp #$1B                        ; 1:694C cp 01bh                            타입 1Bh 이상(보스 등)은 여기서 점수를 주지 않는다
    bcs z_L_695E                    ; 1:694E jr nc,L_695E
    asl a                           ; 1:6950 add a,a                            점수표는 워드 단위
    ldx #<(d_tbl_score_by_type)     ; 1:6951 ld hl,tbl_score_by_type
    stx zL0
    ldx #>(d_tbl_score_by_type)
    stx zH0
    jsr z_add_hl_a                  ; 1:6954 call add_hl_a                      HL = 표 + 타입*2
    sax                             ; 1:6957 ld e,(hl)                          DE = 점수 워드
    lda (zHL0)
    sta zE0
    sax
    inc zL0                         ; 1:6958 inc hl
    bne m1_6958
    inc zH0
m1_6958:
    sax                             ; 1:6959 ld d,(hl)
    lda (zHL0)
    sta zD0
    sax
    ldx zE0                         ; 1:695A ex de,hl                           점수를 HL로
    stx zL0
    ldx zD0
    stx zH0
    jsr z_add_score                 ; 1:695B call add_score                     HL만큼 점수를 더한다 (이진값)

; 타입별로 떨어뜨릴 아이템을 정한다. 아이템 번호는 A, 그 전까지는 B에 후보를 둔다.
z_L_695E:
    lda (zIX)                       ; 1:695E ld a,(ix+000h)                     플래그 외에 B도 아래 분기에서 쓴다
    cmp #$01                        ; 1:6961 cp 001h                            타입 01h: 무리를 전멸시키면 아이템 1
    php                             ; 1:6963 ld b,001h                          아이템 1 = 이동 속도
    ldx #$01
    stx zB0
    plp
    beq z_L_697E                    ; 1:6965 jr z,L_697E                        0번 무리 검사로
    cmp #$0E                        ; 1:6967 cp 00eh                            타입 0Eh: 무리를 전멸시키면 아이템 4
    php                             ; 1:6969 ld b,004h                          아이템 4 = 사격 단계
    ldx #$04
    stx zB0
    plp
    beq z_L_697E                    ; 1:696B jr z,L_697E                        타입 01h와 같은 처리
    cmp #$1A                        ; 1:696D cp 01ah                            타입 1Ah: 4마리마다 아이템 1
    bne z_L_698D                    ; 1:696F jr nz,L_698D                       그 밖의 타입은 +15h로 정한다
    ldx #<g_type1a_kill_count       ; 1:6971 ld hl,g_type1a_kill_count          타입 1Ah의 격파 수
    stx zL0
    ldx #>g_type1a_kill_count
    stx zH0
    lda (zHL0)                      ; 1:6974 inc (hl)                           격파 수 증가
    inc a
    sta (zHL0)
    lda (zHL0)                      ; 1:6975 ld a,(hl)
    and #$03                        ; 1:6976 and 003h                           4의 배수가 아니면 아이템 없음
    beq *+5                         ; 1:6978 jr nz,obj_turn_into_explosion
    jmp z_obj_turn_into_explosion
    lda #$01                        ; 1:697A ld a,001h                          아이템 1
    bra z_L_6994                    ; 1:697C jr L_6994                          아이템 생성으로

; 무리(타입 01h, 0Eh) 처리. +15h는 무리 번호(0~3)인데 0번 무리만 센다.
; 자동 출현 코드는 g_group_left의 4칸에 수를 나누어 적지만, 1~3번 칸을 읽는 코드는 찾지 못했다.
; 그래서 전멸 보상은 네 무리에 한 번꼴로만 가능하다. 화면 밖으로 나간 적은 수에서 빠지지 않는다.
z_L_697E:
    ldx #<g_group_left              ; 1:697E ld hl,g_group_left                 0번 무리의 남은 수
    stx zL0
    ldx #>g_group_left
    stx zH0
    ldy #$15                        ; 1:6981 ld a,(ix+015h)                     +15h: 무리 번호
    lda (zIX),y
                                    ; 1:6984 and a                              0번 무리인가
    beq *+5                         ; 1:6985 jr nz,obj_turn_into_explosion      1~3번 무리면 아이템 없이 폭발
    jmp z_obj_turn_into_explosion
    lda (zHL0)                      ; 1:6987 dec (hl)                           남은 수 감소
    dec a
    sta (zHL0)
    beq *+5                         ; 1:6988 jr nz,obj_turn_into_explosion      아직 남은 적이 있으면 폭발만
    jmp z_obj_turn_into_explosion
    lda zB0                         ; 1:698A ld a,b                             전멸: 위에서 정한 아이템 번호
    bra z_L_6994                    ; 1:698B jr L_6994                          아이템 생성으로

; 보통 타입: +15h의 하위 4비트가 아이템 번호이고 0이면 아이템이 없다.
z_L_698D:
    ldy #$15                        ; 1:698D ld a,(ix+015h)                     +15h: 생성할 때 받은 인자
    lda (zIX),y
    and #$0F                        ; 1:6990 and 00fh                           하위 4비트 = 아이템 번호
    bne *+5                         ; 1:6992 jr z,obj_turn_into_explosion       0이면 폭발만
    jmp z_obj_turn_into_explosion
z_L_6994:
    ldy #$05                        ; 1:6994 ld d,(ix+005h)                     아이템을 놓을 X는 D에, Y는 E에
    sax
    lda (zIX),y
    sta zD0
    sax
    ldy #$03                        ; 1:6997 ld e,(ix+003h)
    sax
    lda (zIX),y
    sta zE0
    sax
    jsr z_item_spawn                ; 1:699A call item_spawn                    아이템 A를 그 자리에 만든다(한도에 걸리면 점수 표시). 이어서 폭발로
    jmp z_obj_turn_into_explosion

; z_enemyA_on_hit_x = 원본 1:6945 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_enemyA_on_hit_x:
    jsr z_obj_apply_damage_x        ; 1:6945 call obj_apply_damage              carry = 격파됨
    bcs r1_6948_2                   ; 1:6948 ret nc                             아직 체력이 남음
    rts
r1_6948_2:
    lda (zIX)                       ; 1:6949 ld a,(ix+000h)
    cmp #$1B                        ; 1:694C cp 01bh                            타입 1Bh 이상(보스 등)은 여기서 점수를 주지 않는다
    bcs z_L_695E_x                  ; 1:694E jr nc,L_695E
    asl a                           ; 1:6950 add a,a                            점수표는 워드 단위
    ldx #<(d_tbl_score_by_type)     ; 1:6951 ld hl,tbl_score_by_type
    stx zL1
    ldx #>(d_tbl_score_by_type)
    stx zH1
    jsr z_add_hl_a_x                ; 1:6954 call add_hl_a                      HL = 표 + 타입*2
    sax                             ; 1:6957 ld e,(hl)                          DE = 점수 워드
    lda (zHL1)
    sta zE1
    sax
    inc zL1                         ; 1:6958 inc hl
    bne m1_6958_2
    inc zH1
m1_6958_2:
    sax                             ; 1:6959 ld d,(hl)
    lda (zHL1)
    sta zD1
    sax
    ldx zE1                         ; 1:695A ex de,hl                           점수를 HL로
    stx zL1
    ldx zD1
    stx zH1
    jsr z_add_score_x               ; 1:695B call add_score                     HL만큼 점수를 더한다 (이진값)

; z_L_695E_x = 원본 1:695E (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_695E_x:
    lda (zIX)                       ; 1:695E ld a,(ix+000h)                     플래그 외에 B도 아래 분기에서 쓴다
    cmp #$01                        ; 1:6961 cp 001h                            타입 01h: 무리를 전멸시키면 아이템 1
    php                             ; 1:6963 ld b,001h                          아이템 1 = 이동 속도
    ldx #$01
    stx zB1
    plp
    beq z_L_697E_x                  ; 1:6965 jr z,L_697E                        0번 무리 검사로
    cmp #$0E                        ; 1:6967 cp 00eh                            타입 0Eh: 무리를 전멸시키면 아이템 4
    php                             ; 1:6969 ld b,004h                          아이템 4 = 사격 단계
    ldx #$04
    stx zB1
    plp
    beq z_L_697E_x                  ; 1:696B jr z,L_697E                        타입 01h와 같은 처리
    cmp #$1A                        ; 1:696D cp 01ah                            타입 1Ah: 4마리마다 아이템 1
    bne z_L_698D_x                  ; 1:696F jr nz,L_698D                       그 밖의 타입은 +15h로 정한다
    ldx #<g_type1a_kill_count       ; 1:6971 ld hl,g_type1a_kill_count          타입 1Ah의 격파 수
    stx zL1
    ldx #>g_type1a_kill_count
    stx zH1
    lda (zHL1)                      ; 1:6974 inc (hl)                           격파 수 증가
    inc a
    sta (zHL1)
    lda (zHL1)                      ; 1:6975 ld a,(hl)
    and #$03                        ; 1:6976 and 003h                           4의 배수가 아니면 아이템 없음
    bne z_obj_turn_into_explosion_x ; 1:6978 jr nz,obj_turn_into_explosion
    lda #$01                        ; 1:697A ld a,001h                          아이템 1
    bra z_L_6994_x                  ; 1:697C jr L_6994                          아이템 생성으로

; z_L_697E_x = 원본 1:697E (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_697E_x:
    ldx #<g_group_left              ; 1:697E ld hl,g_group_left                 0번 무리의 남은 수
    stx zL1
    ldx #>g_group_left
    stx zH1
    ldy #$15                        ; 1:6981 ld a,(ix+015h)                     +15h: 무리 번호
    lda (zIX),y
                                    ; 1:6984 and a                              0번 무리인가
    bne z_obj_turn_into_explosion_x ; 1:6985 jr nz,obj_turn_into_explosion      1~3번 무리면 아이템 없이 폭발
    lda (zHL1)                      ; 1:6987 dec (hl)                           남은 수 감소
    dec a
    sta (zHL1)
    bne z_obj_turn_into_explosion_x ; 1:6988 jr nz,obj_turn_into_explosion      아직 남은 적이 있으면 폭발만
    lda zB1                         ; 1:698A ld a,b                             전멸: 위에서 정한 아이템 번호
    bra z_L_6994_x                  ; 1:698B jr L_6994                          아이템 생성으로

; z_L_698D_x = 원본 1:698D (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_698D_x:
    ldy #$15                        ; 1:698D ld a,(ix+015h)                     +15h: 생성할 때 받은 인자
    lda (zIX),y
    and #$0F                        ; 1:6990 and 00fh                           하위 4비트 = 아이템 번호
    beq z_obj_turn_into_explosion_x ; 1:6992 jr z,obj_turn_into_explosion       0이면 폭발만

; z_L_6994_x = 원본 1:6994 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6994_x:
    ldy #$05                        ; 1:6994 ld d,(ix+005h)                     아이템을 놓을 X는 D에, Y는 E에
    sax
    lda (zIX),y
    sta zD1
    sax
    ldy #$03                        ; 1:6997 ld e,(ix+003h)
    sax
    lda (zIX),y
    sta zE1
    sax
    jsr z_item_spawn_x              ; 1:699A call item_spawn                    아이템 A를 그 자리에 만든다(한도에 걸리면 점수 표시). 이어서 폭발로

; z_obj_turn_into_explosion_x = 원본 1:699D (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_turn_into_explosion_x:
    jsr z_obj_free_x                ; 1:699D call obj_free                      칸을 비우고 스프라이트 항목 반납
    lda #$2C                        ; 1:69A0 ld (ix+000h),02ch                  타입 2Ch = 폭발
    sta (zIX)
    ldy #$01                        ; 1:69A4 ld (ix+001h),000h                  +01h: 단계 0
    cla
    sta (zIX),y
    ldy #$20                        ; 1:69A8 ld (ix+020h),002h                  +20h: 스프라이트 2장
    lda #$02
    sta (zIX),y
    ldy #$25                        ; 1:69AC ld (ix+025h),00ah                  +25h: 첫째 스프라이트의 색
    lda #$0A
    sta (zIX),y
    ldy #$2A                        ; 1:69B0 ld (ix+02ah),04ch                  +2Ah: 둘째 스프라이트의 색 (bit6 = CC, 앞 스프라이트와 색을 섞음)
    lda #$4C
    sta (zIX),y
    ldx zIX+1                       ; 1:69B4 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:69B6 pop hl
    stx zL1
    plx
    stx zH1
    lda zL1                         ; 1:69B7 ld a,l
    clc                             ; 1:69B8 add a,021h                         +21h: 첫 항목의 속성표 위치
    adc #$21
    sta zL1                         ; 1:69BA ld l,a
    ldx #$02                        ; 1:69BB ld b,002h                          스프라이트 2장
    stx zB1

; z_L_69BD_x = 원본 1:69BD (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_69BD_x:
    lda (zHL1)                      ; 1:69BD ld a,(hl)                          속성표 안의 위치 (g_sprite_attrs_enemyA 기준)
    ldx #<g_sprite_attrs_enemyA     ; 1:69BE ld de,g_sprite_attrs_enemyA        객체 A 몫의 속성 버퍼
    stx zE1
    ldx #>g_sprite_attrs_enemyA
    stx zD1
    clc                             ; 1:69C1 add a,e
    adc zE1
    sta zE1                         ; 1:69C2 ld e,a
    lda #$E1                        ; 1:69C3 ld a,0e1h                          Y = E1h: 사용 중이지만 화면 밖
    sta (zDE1)                      ; 1:69C5 ld (de),a                          방금 반납한 항목을 다시 예약
    lda zL1                         ; 1:69C6 ld a,l
    clc                             ; 1:69C7 add a,005h                         스프라이트 항목 간격 5바이트
    adc #$05
    sta zL1                         ; 1:69C9 ld l,a
    dec zB1                         ; 1:69CA djnz L_69BD                        두 항목 모두 예약할 때까지
    bne z_L_69BD_x
    jmp z_objA_init_2C_x

; ---- obj_apply_damage   원본 1:69F3  (원본 파일 29F3h)
; 피격 플래그를 읽어 지우고 체력에서 피해를 뺀다. 출력: carry = 1이면 격파. 파괴: AF, B
; 피해: bit0 = 1, bit1 = 2, bit3 = 3. bit2(플레이어와 접촉)는 피해가 없다.
; 격파 판정은 남은 체력이 0, -1, -2일 때다. 무기 하나는 플래그 하나만 쓰므로 평소 피해는 3 이하이다.
; 호출: enemyA_on_hit, 뱅크 3 AE2Ch·AE5Ah(보스와 보스 쪽 객체).
z_obj_apply_damage:
    ldy #$13                        ; 1:69F3 ld a,(ix+013h)                     +13h: 피격 플래그
    lda (zIX),y
    sax                             ; 1:69F6 ld (ix+013h),000h                  읽었으니 지운다
    cla
    sta (zIX),y
    sax
    ldy #$12                        ; 1:69FA ld b,(ix+012h)                     +12h: 체력
    sax
    lda (zIX),y
    sta zB0
    sax
    bit #$01                        ; 1:69FD bit 0,a                            bit0: 피해 1
    beq z_L_6A02                    ; 1:69FF jr z,L_6A02
    dec zB0                         ; 1:6A01 dec b
z_L_6A02:
    bit #$02                        ; 1:6A02 bit 1,a                            bit1: 피해 2
    beq z_L_6A08                    ; 1:6A04 jr z,L_6A08
    dec zB0                         ; 1:6A06 dec b                              2 감소
    dec zB0                         ; 1:6A07 dec b
z_L_6A08:
    bit #$08                        ; 1:6A08 bit 3,a                            bit3: 피해 3
    beq z_L_6A0F                    ; 1:6A0A jr z,L_6A0F
    dec zB0                         ; 1:6A0C dec b                              3 감소
    dec zB0                         ; 1:6A0D dec b
    dec zB0                         ; 1:6A0E dec b
z_L_6A0F:
    ldy #$12                        ; 1:6A0F ld (ix+012h),b                     남은 체력 저장
    lda zB0
    sta (zIX),y
    lda zB0                         ; 1:6A12 ld a,b                             A = 남은 체력
    inc a                           ; 1:6A13 inc a                              +2를 해서 -2~0을 0~2로 옮긴다
    inc a                           ; 1:6A14 inc a
    cmp #$03                        ; 1:6A15 cp 003h                            carry = 남은 체력이 -2~0 (격파)
    bcs n1_6A17a                    ; 1:6A17 ret
    sec
    bra n1_6A17b
n1_6A17a: clc
n1_6A17b:
    rts

; z_obj_apply_damage_x = 원본 1:69F3 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_apply_damage_x:
    ldy #$13                        ; 1:69F3 ld a,(ix+013h)                     +13h: 피격 플래그
    lda (zIX),y
    sax                             ; 1:69F6 ld (ix+013h),000h                  읽었으니 지운다
    cla
    sta (zIX),y
    sax
    ldy #$12                        ; 1:69FA ld b,(ix+012h)                     +12h: 체력
    sax
    lda (zIX),y
    sta zB1
    sax
    bit #$01                        ; 1:69FD bit 0,a                            bit0: 피해 1
    beq z_L_6A02_x                  ; 1:69FF jr z,L_6A02
    dec zB1                         ; 1:6A01 dec b

; z_L_6A02_x = 원본 1:6A02 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6A02_x:
    bit #$02                        ; 1:6A02 bit 1,a                            bit1: 피해 2
    beq z_L_6A08_x                  ; 1:6A04 jr z,L_6A08
    dec zB1                         ; 1:6A06 dec b                              2 감소
    dec zB1                         ; 1:6A07 dec b

; z_L_6A08_x = 원본 1:6A08 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6A08_x:
    bit #$08                        ; 1:6A08 bit 3,a                            bit3: 피해 3
    beq z_L_6A0F_x                  ; 1:6A0A jr z,L_6A0F
    dec zB1                         ; 1:6A0C dec b                              3 감소
    dec zB1                         ; 1:6A0D dec b
    dec zB1                         ; 1:6A0E dec b

; z_L_6A0F_x = 원본 1:6A0F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6A0F_x:
    ldy #$12                        ; 1:6A0F ld (ix+012h),b                     남은 체력 저장
    lda zB1
    sta (zIX),y
    lda zB1                         ; 1:6A12 ld a,b                             A = 남은 체력
    inc a                           ; 1:6A13 inc a                              +2를 해서 -2~0을 0~2로 옮긴다
    inc a                           ; 1:6A14 inc a
    cmp #$03                        ; 1:6A15 cp 003h                            carry = 남은 체력이 -2~0 (격파)
    bcs n1_6A17a_2                  ; 1:6A17 ret
    sec
    bra n1_6A17b_2
n1_6A17a_2: clc
n1_6A17b_2:
    rts

; ---- obj_free_if_offscreen   원본 1:6A72  (원본 파일 2A72h)
; 화면 밖으로 나간 객체를 해제한다. 조건: Y >= E3h, X >= F8h, X < 07h 가운데 하나.
; 입력: IX. 조건에 맞으면 아래 obj_free로 이어진다.
z_obj_free_if_offscreen:
    ldy #$03                        ; 1:6A72 ld a,(ix+003h)                     +03h: 객체 Y
    lda (zIX),y
    cmp #$E3                        ; 1:6A75 cp 0e3h                            아래쪽 경계
    bcc *+5                         ; 1:6A77 jr nc,obj_free                     아래로 나감 (위로 나가 값이 돌아간 경우 포함)
    jmp z_obj_free
    ldy #$05                        ; 1:6A79 ld a,(ix+005h)                     +05h: 객체 X
    lda (zIX),y
    cmp #$F8                        ; 1:6A7C cp 0f8h                            오른쪽 경계
    bcc *+5                         ; 1:6A7E jr nc,obj_free                     오른쪽 끝
    jmp z_obj_free
    cmp #$07                        ; 1:6A80 cp 007h                            왼쪽 경계
    bcc r1_6A82                     ; 1:6A82 ret nc                             7 이상이면 화면 안. 미만이면 해제로 이어짐
    rts
r1_6A82:
    jmp z_obj_free

; ---- obj_update_colors   원본 1:6A9F  (원본 파일 2A9Fh)
; 점멸 표시에 맞춰 스프라이트 색을 지우거나 타입의 원래 색으로 되돌린다. 입력: IX. 파괴: AF, B, DE, HL
; +14h = 0이면 색을 모두 0으로 써서 숨긴다. +14h가 0이 아니고 첫 색이 0이면 원래 색을 다시 쓴다.
z_obj_update_colors:
    ldy #$14                        ; 1:6A9F ld a,(ix+014h)                     +14h: 0 = 이번 틱에는 숨김
    lda (zIX),y
                                    ; 1:6AA2 and a
    php                             ; 1:6AA3 ld de,tbl_colors_blink             0이 12개인 색 목록
    ldx #<(d_tbl_colors_blink)
    stx zE0
    ldx #>(d_tbl_colors_blink)
    stx zD0
    plp
    beq z_obj_write_sprite_colors   ; 1:6AA6 jp z,obj_write_sprite_colors       숨길 때: 색 0을 쓰고 끝
    ldy #$25                        ; 1:6AA9 ld a,(ix+025h)                     +25h: 첫 스프라이트의 색
    lda (zIX),y
    and #$7F                        ; 1:6AAC and 07fh                           bit7(색표 반영 완료)은 빼고 본다
    beq r1_6AAE                     ; 1:6AAE ret nz                             색이 남아 있으면 그대로
    rts
r1_6AAE:
    ldx #<(d_tbl_obj_a_colors)      ; 1:6AAF ld de,tbl_obj_a_colors             타입별 색 목록 포인터 표
    stx zE0
    ldx #>(d_tbl_obj_a_colors)
    stx zD0
    bra z_obj_set_colors            ; 1:6AB2 jp obj_set_colors                  타입의 원래 색으로 되돌린다

; ---- obj_set_colors   원본 1:6EF3  (원본 파일 2EF3h)
; 객체 타입의 색 목록을 찾아 아래 obj_write_sprite_colors로 이어진다.
; 입력: IX, DE = 타입별 색 목록 포인터 표(tbl_obj_a_colors). 파괴: AF, B, DE, HL
z_obj_set_colors:
    lda (zIX)                       ; 1:6EF3 ld a,(ix+000h)                     +00h: 타입
    jsr z_read_word_table_de        ; 1:6EF6 call read_word_table_de            DE = 표[타입]: 색 목록 주소

; ---- obj_write_sprite_colors   원본 1:6EF9  (원본 파일 2EF9h)
; 색 목록(DE)을 스프라이트마다 한 바이트씩 항목의 색 칸(+25h부터 5바이트 간격)에 쓴다.
; 입력: IX, DE. 파괴: AF, B, DE, HL. 색의 bit7이 0이므로 다음 그리기 때 색 버퍼가 다시 채워진다.
z_obj_write_sprite_colors:
    ldy #$20                        ; 1:6EF9 ld b,(ix+020h)                     +20h: 스프라이트 수
    lda (zIX),y
    sta zB0
    lda zB0                         ; 1:6EFC ld a,b
                                    ; 1:6EFD and a
    bne r1_6EFE                     ; 1:6EFE ret z                              스프라이트가 없는 타입
    rts
r1_6EFE:
    ldx zIX+1                       ; 1:6EFF push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:6F01 pop hl
    stx zL0
    plx
    stx zH0
    lda zL0                         ; 1:6F02 ld a,l
    clc                             ; 1:6F03 add a,025h                         +25h: 첫 스프라이트의 색
    adc #$25
    sta zL0                         ; 1:6F05 ld l,a
z_L_6F06:
    lda (zDE0)                      ; 1:6F06 ld a,(de)
    sta (zHL0)                      ; 1:6F07 ld (hl),a                          bit0~3 = 색, bit6 = CC
    inc zE0                         ; 1:6F08 inc de
    bne m1_6F08
    inc zD0
m1_6F08:
    lda zL0                         ; 1:6F09 ld a,l
    clc                             ; 1:6F0A add a,005h                         다음 항목의 색 칸
    adc #$05
    sta zL0                         ; 1:6F0C ld l,a
    dec zB0                         ; 1:6F0D djnz L_6F06                        스프라이트 수만큼
    bne z_L_6F06
    rts                             ; 1:6F0F ret

; ---- obj_screen_clear_convert   원본 1:6AC1  (원본 파일 2AC1h)
; 적 일괄 파괴: 보이는 일반 적을 플레이어 반대쪽으로 흩어지는 객체(타입 3Ah)로 바꾼다.
; 입력: IX. 파괴: AF, B, DE, HL. 호출: 682Dh(g_screen_clear_now가 0이 아닌 틱).
; 보스전 중이거나, 타입 1Bh 이상이거나, 점멸로 숨은 객체는 바꾸지 않는다.
; 스프라이트 수가 0인 타입(08h)이면 아래 루프가 256번 돌게 되지만, 08h를 만드는 코드는 찾지 못했다.
z_obj_screen_clear_convert:
    lda g_D400                      ; 1:6AC1 ld a,(g_D400)                      진행 중인 보스 번호
                                    ; 1:6AC4 and a
    beq r1_6AC5                     ; 1:6AC5 ret nz                             보스전이면 하지 않음
    rts
r1_6AC5:
    lda (zIX)                       ; 1:6AC6 ld a,(ix+000h)
    cmp #$1B                        ; 1:6AC9 cp 01bh                            일반 적은 타입 1Bh 미만
    bcc r1_6ACB                     ; 1:6ACB ret nc                             보스·폭발·점수 표시 등은 제외
    rts
r1_6ACB:
    ldy #$14                        ; 1:6ACC ld a,(ix+014h)                     +14h: 0 = 지금 숨어 있음
    lda (zIX),y
                                    ; 1:6ACF and a
    bne r1_6AD0                     ; 1:6AD0 ret z
    rts
r1_6AD0:
    ldx zIX+1                       ; 1:6AD1 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:6AD3 pop hl
    stx zL0
    plx
    stx zH0
    lda zL0                         ; 1:6AD4 ld a,l
    clc                             ; 1:6AD5 add a,024h                         +24h: 첫 스프라이트의 패턴 번호
    adc #$24
    sta zL0                         ; 1:6AD7 ld l,a
; [이식] 객체 타입별 패턴 번호 표(원본 CF00h)가 페이지 가운데(B0h)에서 시작하므로 하위 바이트에 B0h를 더한다.
;        원본 1:6AD8~6ADC: ld e,(ix+000h) / ld d,0cfh
    lda (zIX)                       ; 1:6AD8 ld a,(ix+000h)
    clc                             ; 1:6AD8 add a,0b0h
    adc #$B0
    sta zE0                         ; 1:6AD8 ld e,a
    ldx #>g_type_sprite_base        ; 1:6AD8 ld d,hi(0CF00h)
    stx zD0
    lda (zDE0)                      ; 1:6ADD ld a,(de)                          A = 이 타입의 패턴 시작 번호
    ldy #$20                        ; 1:6ADE ld b,(ix+020h)                     +20h: 스프라이트 수
    sax
    lda (zIX),y
    sta zB0
    sax
z_L_6AE1:
    pha                             ; 1:6AE1 push af
    php
    clc                             ; 1:6AE2 add a,(hl)                         상대 번호에 시작 번호를 더해 둔다 (타입이 바뀌므로)
    adc (zHL0)
    sta (zHL0)                      ; 1:6AE3 ld (hl),a
    ply                             ; 1:6AE4 pop af
    pla
    ldx #<$0005                     ; 1:6AE5 ld de,00005h                       다음 스프라이트 항목
    stx zE0
    stz zD0
    clc                             ; 1:6AE8 add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    dec zB0                         ; 1:6AE9 djnz L_6AE1                        모든 스프라이트를 바꿀 때까지
    bne z_L_6AE1
    lda #$3A                        ; 1:6AEB ld (ix+000h),03ah                  타입 3Ah = 흩어지는 중
    sta (zIX)
    ldy #$06                        ; 1:6AEF ld (ix+006h),001h                  +06h: 속도 사용
    lda #$01
    sta (zIX),y
    ldy #$0B                        ; 1:6AF3 ld (ix+00bh),000h                  +0Bh: 가속 없음
    cla
    sta (zIX),y
    ldy #$11                        ; 1:6AF7 ld (ix+011h),00ah                  +11h: 10틱 뒤 폭발
    lda #$0A
    sta (zIX),y
    lda #$F0                        ; 1:6AFB ld a,0f0h                          속력 F0h (F0h 이상이면 g_rank를 더하지 않는다)
    jsr z_calc_aimed_velocity_with_speed ; 1:6AFD call calc_aimed_velocity_with_speed 플레이어를 향한 속도: DE = X, HL = Y
    jsr z_neg_de                    ; 1:6B00 call neg_de                        X 방향을 뒤집는다
    jsr z_set_vx                    ; 1:6B03 call set_vx                        +09h/0Ah: X 속도 저장
    ldx zL0                         ; 1:6B06 ex de,hl                           DE = Y 속도
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    jsr z_neg_de                    ; 1:6B07 call neg_de                        Y 방향도 뒤집는다
    jmp z_set_vy                    ; 1:6B0A jp set_vy                          +07h/08h: Y 속도 저장

; ---- enemy_shot_apply_shapes   원본 1:6B18  (원본 파일 2B18h)
; 적 탄 8칸의 모양을 반영한다. 아래 enemyA_apply_shapes와 루프를 같이 쓴다. 호출: 뱅크 0 5C8Ah, 5CCFh.
z_enemy_shot_apply_shapes:
    ldx #<g_enemy_shots             ; 1:6B18 ld hl,g_enemy_shots
    stx zL0
    ldx #>g_enemy_shots
    stx zH0
    ldx #$08                        ; 1:6B1B ld b,008h                          적 탄 8칸
    stx zB0
    bra z_L_6B24                    ; 1:6B1D jr L_6B24                          공용 루프로
z_L_6B24:
    ldx zB0                         ; 1:6B24 push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 1:6B25 push hl
    phx
    ldx zL0
    phx
    lda (zHL0)                      ; 1:6B26 ld a,(hl)                          타입 0 = 빈 칸
                                    ; 1:6B27 and a
    beq r1_6B28                     ; 1:6B28 call nz,sprite_shape_apply         모양이 바뀐 객체의 스프라이트 배치를 채운다
    jsr z_sprite_shape_apply
r1_6B28:
    plx                             ; 1:6B2B pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 1:6B2C pop bc
    stx zC0
    plx
    stx zB0
    ldx #<$0080                     ; 1:6B2D ld de,00080h                       적 탄도 객체 A도 칸 간격은 80h
    stx zE0
    stz zD0
    clc                             ; 1:6B30 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 1:6B31 djnz L_6B24                        다음 칸
    bne z_L_6B24
    rts                             ; 1:6B33 ret

; ---- enemyA_apply_shapes   원본 1:6B1F  (원본 파일 2B1Fh)
; 객체 A 10칸 가운데 살아 있는 칸마다 sprite_shape_apply를 부른다. 파괴: AF, BC, DE, HL
; 호출: 뱅크 0 5C90h·5CC6h, 뱅크 6 AF86h(엔딩).
z_enemyA_apply_shapes:
    ldx #<g_enemyA                  ; 1:6B1F ld hl,g_enemyA
    stx zL0
    ldx #>g_enemyA
    stx zH0
    ldx #$0A                        ; 1:6B22 ld b,00ah                          객체 A 10칸
    stx zB0
    bra z_L_6B24

; ---- sprite_shape_apply   원본 1:6B34  (원본 파일 2B34h)
; 객체의 모양 번호(+10h)에 맞춰 스프라이트마다 {Y 차이, X 차이, 패턴 번호}를 채운다.
; 입력: HL = 칸의 시작. 파괴: AF, BC, DE, HL과 HL'. 8000h 창은 뱅크 2여야 한다(모양 표가 뱅크 2에 있다).
; +10h의 bit7은 반영 완료 표시라서, 새 모양 번호를 쓰면 bit7이 꺼져 다음에 다시 반영된다.
; 스프라이트 항목 5바이트: +0 속성표 위치, +1 dy, +2 dx, +3 패턴, +4 색. 첫 항목은 객체 +21h.
; 모양 자료의 첫 바이트가 80h~83h면 정해진 배치에 패턴 번호만, 그 밖의 값이면 3바이트씩 직접 적혀 있다.
z_sprite_shape_apply:
    lda zL0                         ; 1:6B34 ld a,l                             +10h = 모양 번호, bit7 = 이미 반영함
    clc                             ; 1:6B35 add a,010h
    adc #$10
    sta zL0                         ; 1:6B37 ld l,a
    lda (zHL0)                      ; 1:6B38 ld a,(hl)
    bit #$80                        ; 1:6B39 bit 7,a
    beq r1_6B3B                     ; 1:6B3B ret nz                             이미 반영했으면 할 일이 없다
    rts
r1_6B3B:
    sax                             ; 1:6B3C set 7,(hl)                         반영 완료 표시
    lda (zHL0)
    ora #$80
    sta (zHL0)
    sax
    ldx #<(d_tbl_sprite_shape_1-2)  ; 1:6B3E ld de,b02_data_9407                뱅크 2의 모양 포인터 표 (모양 번호는 1부터)
    stx zE0
    ldx #>(d_tbl_sprite_shape_1-2)
    stx zD0
    ldx zH0                         ; 1:6B41 push hl
    phx
    ldx zL0
    phx
    jsr z_read_word_table_de        ; 1:6B42 call read_word_table_de            DE = 모양 자료 주소
    plx                             ; 1:6B45 pop hl
    stx zL0
    plx
    stx zH0
    lda zL0                         ; 1:6B46 ld a,l
    clc                             ; 1:6B47 add a,010h                         +20h: 스프라이트 수
    adc #$10
    sta zL0                         ; 1:6B49 ld l,a
    lda (zHL0)                      ; 1:6B4A ld b,(hl)
    sta zB0
    lda zB0                         ; 1:6B4B ld a,b
                                    ; 1:6B4C and a
    bne r1_6B4D                     ; 1:6B4D ret z                              스프라이트가 없으면 끝
    rts
r1_6B4D:
    inc zL0                         ; 1:6B4E inc l                              +22h: 첫 항목의 dy
    inc zL0                         ; 1:6B4F inc l
    lda (zDE0)                      ; 1:6B50 ld a,(de)                          첫 바이트 = 배치 형식
    cmp #$80                        ; 1:6B51 cp 080h                            80h: 16x32 배치
    bne *+5                         ; 1:6B53 jr z,L_6B83
    jmp z_L_6B83
    cmp #$81                        ; 1:6B55 cp 081h                            81h: 16x16 배치
    bne *+5                         ; 1:6B57 jr z,L_6B7D
    jmp z_L_6B7D
    cmp #$82                        ; 1:6B59 cp 082h                            82h: 32x32 배치
    bne *+5                         ; 1:6B5B jr z,L_6B77
    jmp z_L_6B77
    cmp #$83                        ; 1:6B5D cp 083h                            83h: 32x48 배치
    beq z_L_6B71                    ; 1:6B5F jr z,L_6B71
    ldx #$FF                        ; 1:6B61 ld c,0ffh                          ldi가 BC를 줄여도 B가 바뀌지 않게 C를 크게 둔다
    stx zC0
    inc zE0                         ; 1:6B63 inc de                             형식 바이트를 건너뛴다
    bne m1_6B63
    inc zD0
m1_6B63:

; 직접 지정 형식: 스프라이트마다 dy, dx, 패턴 3바이트를 그대로 복사한다.
z_L_6B64:
    ldx zL0                         ; 1:6B64 ex de,hl                           HL = 모양 자료, DE = 객체 항목
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    lda (zHL0)                      ; 1:6B65 ldi                                dy (Y 차이)
    sta (zDE0)
    inc zL0
    bne m1_6B65l
    inc zH0
m1_6B65l:
    inc zE0
    bne m1_6B65e
    inc zD0
m1_6B65e:
    ldx zC0
    bne m1_6B65c
    dec zB0
m1_6B65c:
    dec zC0
    lda (zHL0)                      ; 1:6B67 ldi                                dx (X 차이)
    sta (zDE0)
    inc zL0
    bne m1_6B67l
    inc zH0
m1_6B67l:
    inc zE0
    bne m1_6B67e
    inc zD0
m1_6B67e:
    ldx zC0
    bne m1_6B67c
    dec zB0
m1_6B67c:
    dec zC0
    lda (zHL0)                      ; 1:6B69 ldi                                패턴 번호
    sta (zDE0)
    inc zL0
    bne m1_6B69l
    inc zH0
m1_6B69l:
    inc zE0
    bne m1_6B69e
    inc zD0
m1_6B69e:
    ldx zC0
    bne m1_6B69c
    dec zB0
m1_6B69c:
    dec zC0
    ldx zL0                         ; 1:6B6B ex de,hl
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    inc zL0                         ; 1:6B6C inc l                              색과 다음 항목의 속성표 위치는 건너뛴다
    inc zL0                         ; 1:6B6D inc l
    dec zB0                         ; 1:6B6E djnz L_6B64                        스프라이트 수만큼
    bne z_L_6B64
    rts                             ; 1:6B70 ret

; 정해진 배치의 {dy, dx} 표를 HL'에 고른다.
z_L_6B71:
                                    ; 1:6B71 exx
    ldx #<(d_spr_preset_83_32x48)   ; 1:6B72 ld hl,spr_preset_83_32x48          형식 83h: 12장
    stx zL1
    ldx #>(d_spr_preset_83_32x48)
    stx zH1
    bra z_L_6B87_x                  ; 1:6B75 jr L_6B87                          배치 채우기로
z_L_6B77:
                                    ; 1:6B77 exx
    ldx #<(d_spr_preset_82_32x32)   ; 1:6B78 ld hl,spr_preset_82_32x32          형식 82h: 8장
    stx zL1
    ldx #>(d_spr_preset_82_32x32)
    stx zH1
    bra z_L_6B87_x                  ; 1:6B7B jr L_6B87                          배치 채우기로
z_L_6B7D:
                                    ; 1:6B7D exx
    ldx #<(d_spr_preset_81_16x16)   ; 1:6B7E ld hl,spr_preset_81_16x16          형식 81h: 2장
    stx zL1
    ldx #>(d_spr_preset_81_16x16)
    stx zH1
    bra z_L_6B87_x                  ; 1:6B81 jr L_6B87                          배치 채우기로
z_L_6B83:
                                    ; 1:6B83 exx
    ldx #<(d_spr_preset_80_16x32)   ; 1:6B84 ld hl,spr_preset_80_16x32          형식 80h: 4장
    stx zL1
    ldx #>(d_spr_preset_80_16x32)
    stx zH1

; 배치 표(HL')의 dy, dx와 모양 자료(DE)의 패턴 번호를 합쳐 항목을 채운다. 반복 수는 객체의 +20h이다.
z_L_6B87_x:
                                    ; 1:6B87 exx                                원래 레지스터로 돌아온다
z_L_6B88:
                                    ; 1:6B88 exx
    lda (zHL1)                      ; 1:6B89 ld a,(hl)                          표에서 dy
    inc zL1                         ; 1:6B8A inc hl
    bne m1_6B8A
    inc zH1
m1_6B8A:
                                    ; 1:6B8B exx
    sta (zHL0)                      ; 1:6B8C ld (hl),a                          항목 +1: dy
    inc zL0                         ; 1:6B8D inc l
                                    ; 1:6B8E exx
    lda (zHL1)                      ; 1:6B8F ld a,(hl)                          표에서 dx
    inc zL1                         ; 1:6B90 inc hl
    bne m1_6B90
    inc zH1
m1_6B90:
                                    ; 1:6B91 exx
    sta (zHL0)                      ; 1:6B92 ld (hl),a                          항목 +2: dx
    inc zL0                         ; 1:6B93 inc l
    inc zE0                         ; 1:6B94 inc de                             첫 바이트(형식) 다음부터 패턴 번호
    bne m1_6B94
    inc zD0
m1_6B94:
    lda (zDE0)                      ; 1:6B95 ld a,(de)
    sta (zHL0)                      ; 1:6B96 ld (hl),a                          항목 +3: 패턴 번호
    inc zL0                         ; 1:6B97 inc l                              색과 속성표 위치를 지나 다음 dy로
    inc zL0                         ; 1:6B98 inc l
    inc zL0                         ; 1:6B99 inc l
    dec zB0                         ; 1:6B9A djnz L_6B88                        스프라이트 수만큼
    bne z_L_6B88
    rts                             ; 1:6B9C ret

; ---- enemy_shot_sprites_to_sat   원본 1:6BD1  (원본 파일 2BD1h)
; 적 탄 8칸을 스프라이트 속성·색 버퍼에 쓴다. 패턴 번호를 그대로 쓰도록 C = 0으로 둔다.
; 아래 enemyA_sprites_to_sat와 루프를 같이 쓴다. 호출: 뱅크 0 5C8Dh, 5CD2h.
z_enemy_shot_sprites_to_sat:
    ldx #<g_enemy_shots             ; 1:6BD1 ld hl,g_enemy_shots
    stx zL0
    ldx #>g_enemy_shots
    stx zH0
    ldx #$08                        ; 1:6BD4 ld b,008h                          적 탄 8칸
    stx zB0
    stz zC0                         ; 1:6BD6 ld c,000h                          0 = 타입별 패턴 시작 번호를 더하지 않음
    bra z_L_6BE1                    ; 1:6BD8 jr L_6BE1                          공용 루프로
z_L_6BE1:
    ldx zB0                         ; 1:6BE1 push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 1:6BE2 push hl
    phx
    ldx zL0
    phx
    lda (zHL0)                      ; 1:6BE3 ld a,(hl)                          타입 0 = 빈 칸
                                    ; 1:6BE4 and a
    beq r1_6BE5                     ; 1:6BE5 call nz,obj_sprites_to_sat         C를 그대로 넘긴다
    jsr z_obj_sprites_to_sat
r1_6BE5:
    plx                             ; 1:6BE8 pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 1:6BE9 pop bc
    stx zC0
    plx
    stx zB0
    ldx #<$0080                     ; 1:6BEA ld de,00080h                       다음 칸
    stx zE0
    stz zD0
    clc                             ; 1:6BED add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 1:6BEE djnz L_6BE1                        다음 칸
    bne z_L_6BE1
    rts                             ; 1:6BF0 ret

; ---- enemyA_sprites_to_sat   원본 1:6BDA  (원본 파일 2BDAh)
; 객체 A 10칸을 스프라이트 속성·색 버퍼에 쓴다. 파괴: AF, BC, DE, HL과 HL'
; 호출: 뱅크 0 5C93h·5CCCh, 뱅크 6 AF89h(엔딩).
z_enemyA_sprites_to_sat:
    ldx #<g_enemyA                  ; 1:6BDA ld hl,g_enemyA
    stx zL0
    ldx #>g_enemyA
    stx zH0
    ldx #$0A                        ; 1:6BDD ld b,00ah                          객체 A 10칸
    stx zB0
    ldx #$01                        ; 1:6BDF ld c,001h                          1 = 타입별 패턴 시작 번호를 더함
    stx zC0
    bra z_L_6BE1

; ---- obj_sprites_to_sat   원본 1:6BF1  (원본 파일 2BF1h)
; 객체 하나의 스프라이트를 속성 버퍼(Y, X, 패턴)와 색 버퍼(16줄)에 쓴다.
; 입력: HL = 칸의 시작, C = 0이면 패턴 시작 번호 없음. g_scratch에 패턴 시작 번호를 둔다.
; 색이 0인 스프라이트는 Y = E1h로 숨긴다. 색 버퍼는 색이 바뀌었을 때만(색 바이트의 bit7 = 0) 다시 쓴다.
z_obj_sprites_to_sat:
    lda zC0                         ; 1:6BF1 ld a,c                             항목은 +21h부터 5바이트씩: 속성표 위치, dy, dx, 패턴, 색
                                    ; 1:6BF2 and a
    beq z_L_6BFD                    ; 1:6BF3 jr z,L_6BFD                        적 탄이면 시작 번호 0
    lda (zHL0)                      ; 1:6BF5 ld a,(hl)                          객체 타입
    ldx #<g_type_sprite_base        ; 1:6BF6 ld de,g_type_sprite_base
    stx zE0
    ldx #>g_type_sprite_base
    stx zD0
    jsr z_add_de_a                  ; 1:6BF9 call add_de_a                      타입별 패턴 시작 번호 표의 항목
    lda (zDE0)                      ; 1:6BFC ld a,(de)
z_L_6BFD:
    sta g_scratch                   ; 1:6BFD ld (g_scratch),a                   패턴 시작 번호 보관
    ldx zH0                         ; 1:6C00 push hl
    phx
    ldx zL0
    phx
                                    ; 1:6C01 exx                                HL'에 객체 주소를 둔다
    plx                             ; 1:6C02 pop hl
    stx zL1
    plx
    stx zH1
    inc zL1                         ; 1:6C03 inc l                              +03h: Y 좌표
    inc zL1                         ; 1:6C04 inc l
    inc zL1                         ; 1:6C05 inc l
                                    ; 1:6C06 exx
    smb5 zL0                        ; 1:6C07 set 5,l                            +20h: 스프라이트 수
    lda (zHL0)                      ; 1:6C09 ld b,(hl)
    sta zB0
    lda zB0                         ; 1:6C0A ld a,b
                                    ; 1:6C0B and a
    bne r1_6C0C                     ; 1:6C0C ret z                              그릴 스프라이트가 없음
    rts
r1_6C0C:
    inc zL0                         ; 1:6C0D inc l                              +21h: 첫 항목

; 스프라이트 한 장씩 처리하는 루프. HL = 항목, HL' = 객체의 Y, DE = 속성 버퍼.
z_L_6C0E:
    ldx zB0                         ; 1:6C0E push bc
    phx
    ldx zC0
    phx
    lda (zHL0)                      ; 1:6C0F ld a,(hl)                          속성표 안의 위치 (4의 배수)
    sta zB0                         ; 1:6C10 ld b,a                             색 버퍼 주소 계산용으로 보관
    inc zL0                         ; 1:6C11 inc l
    ldx #<g_sprite_attrs_enemyA     ; 1:6C12 ld de,g_sprite_attrs_enemyA        객체 A와 적 탄 모두 이 주소가 기준
    stx zE0
    ldx #>g_sprite_attrs_enemyA
    stx zD0
    clc                             ; 1:6C15 add a,e                            DE = 속성 버퍼의 항목
    adc zE0
    sta zE0                         ; 1:6C16 ld e,a
                                    ; 1:6C17 ld c,0ffh
                                    ; 1:6C19 exx
    lda (zHL1)                      ; 1:6C1A ld a,(hl)                          객체의 Y
                                    ; 1:6C1B exx
    clc                             ; 1:6C1C add a,(hl)                         dy를 더한다
    adc (zHL0)
    sta (zDE0)                      ; 1:6C1D ld (de),a                          속성 Y
    inc zL0                         ; 1:6C1E inc l
    inc zE0                         ; 1:6C1F inc de
    bne m1_6C1F
    inc zD0
m1_6C1F:
                                    ; 1:6C20 exx
    inc zL1                         ; 1:6C21 inc l                              +05h(X)를 읽고 다시 +03h로
    inc zL1                         ; 1:6C22 inc l
    lda (zHL1)                      ; 1:6C23 ld a,(hl)                          객체의 X
    dec zL1                         ; 1:6C24 dec l
    dec zL1                         ; 1:6C25 dec l
                                    ; 1:6C26 exx
    clc                             ; 1:6C27 add a,(hl)                         dx를 더한다
    adc (zHL0)
    sta (zDE0)                      ; 1:6C28 ld (de),a                          속성 X
    inc zL0                         ; 1:6C29 inc l
    inc zE0                         ; 1:6C2A inc de
    bne m1_6C2A
    inc zD0
m1_6C2A:
    lda g_scratch                   ; 1:6C2B ld a,(g_scratch)                   패턴 시작 번호
    clc                             ; 1:6C2E add a,(hl)                         + 상대 패턴 번호
    adc (zHL0)
    sta (zDE0)                      ; 1:6C2F ld (de),a                          속성 패턴
    inc zL0                         ; 1:6C30 inc l
    inc zE0                         ; 1:6C31 inc de
    bne m1_6C31
    inc zD0
m1_6C31:
    lda (zHL0)                      ; 1:6C32 ld a,(hl)                          색 바이트
                                    ; 1:6C33 and a
    bne z_L_6C3F                    ; 1:6C34 jr nz,L_6C3F                       색이 있으면 보인다
    dec zE0                         ; 1:6C36 dec e                              속성 Y로 되돌아간다
    dec zE0                         ; 1:6C37 dec e
    dec zE0                         ; 1:6C38 dec e
    lda #$E1                        ; 1:6C39 ld a,0e1h                          색 0: 화면 밖 Y로 숨긴다 (E0h는 빈 항목이라 쓰지 않음)
    sta (zDE0)                      ; 1:6C3B ld (de),a                          속성 Y를 덮어쓴다
    inc zE0                         ; 1:6C3C inc e                              포인터를 제자리로
    inc zE0                         ; 1:6C3D inc e
    inc zE0                         ; 1:6C3E inc e

; 색 버퍼 갱신. 가림 처리로 색 버퍼가 바뀐 뒤 2틱 동안은 색을 강제로 다시 쓴다.
z_L_6C3F:
    lda g_sprite_mask_timer         ; 1:6C3F ld a,(g_sprite_mask_timer)         가림 처리 직후인가
                                    ; 1:6C42 and a
    beq z_L_6C47                    ; 1:6C43 jr z,L_6C47
    lda (zHL0)                      ; 1:6C45 res 7,(hl)                         반영 완료 표시를 꺼서 다시 쓰게 한다
    and #$7F
    sta (zHL0)
z_L_6C47:
    lda (zHL0)                      ; 1:6C47 bit 7,(hl)                         bit7 = 색 버퍼에 이미 반영함
    and #$80
    bne z_L_6C5C                    ; 1:6C49 jr nz,L_6C60                       색이 그대로면 색 버퍼는 건드리지 않는다
    ldx zL0                         ; 1:6C4B ex de,hl
    stx zE0
    ldx zH0
    stx zD0
; [이식] 스프라이트의 색: 원본은 16줄에 한 바이트씩, 여기서는 한 장에 한 바이트만 둔다. 적과 적 탄은 10번째 바이트부터다.
;        원본 1:6C4C~6C55: ld hl,07250h / ld a,b / add a,a / ld c,a / ld b,000h / add hl,bc … 모두 7개
    lda zB0                         ; 1:6C4C ld a,b
    lsr a                           ; 1:6C4C rrca
    lsr a                           ; 1:6C4C rrca
    and #$3F                        ; 1:6C4C and 03fh
    clc                             ; 1:6C4C add a,08ah
    adc #$8A
    sta zL0                         ; 1:6C4C ld l,a
    ldx #>g_sprite_attrs            ; 1:6C4C ld h,hi(0E600h)
    stx zH0
    ldx zL0                         ; 1:6C56 ex de,hl                           DE = 색 버퍼, HL = 색 바이트
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    lda (zHL0)                      ; 1:6C57 ld a,(hl)                          bit7이 꺼진 색 값
    sax                             ; 1:6C58 set 7,(hl)                         반영 완료 표시
    lda (zHL0)
    ora #$80
    sta (zHL0)
    sax
; [이식] 위와 같은 까닭으로 16줄을 채우는 반복이 한 번 쓰기가 됐다.
;        원본 1:6C5A~6C5F: ld b,010h / ld (de),a / inc e / djnz L_6C5C
    sta (zDE0)                      ; 1:6C5A ld (de),a
z_L_6C5C:
    plx                             ; 1:6C60 pop bc
    stx zC0
    plx
    stx zB0
    inc zL0                         ; 1:6C61 inc l                              다음 스프라이트 항목
    dec zB0                         ; 1:6C62 djnz L_6C0E                        다음 스프라이트
    beq *+5
    jmp z_L_6C0E
    rts                             ; 1:6C64 ret

; ---- object_a_alloc_deferred   원본 1:6C65  (원본 파일 2C65h)
; 예약된 객체 A 생성 요청이 있으면 처리한다. 요청 = 타입(C4C2h), Y·X(C4C3h), 인자(C4C5h).
; g_objA_request_type에 0이 아닌 값을 쓰는 코드를 찾지 못해, 이 ROM에서는 늘 바로 돌아가는 것으로 보인다.
z_object_a_alloc_deferred:
    lda g_objA_request_type         ; 1:6C65 ld a,(g_objA_request_type)         요청한 타입
                                    ; 1:6C68 or a
    bne r1_6C69                     ; 1:6C69 ret z                              요청 없음
    rts
r1_6C69:
    sta zC0                         ; 1:6C6A ld c,a                             C = 타입
    ldx g_objA_request_yx           ; 1:6C6B ld de,(g_objA_request_yx)          E = 요청한 Y, D = 요청한 X
    stx zE0
    ldx g_objA_request_yx+1
    stx zD0
    lda g_objA_request_param        ; 1:6C6F ld a,(g_objA_request_param)
    sta zB0                         ; 1:6C72 ld b,a                             B = 생성 인자
    stz zL0                         ; 1:6C73 ld hl,00000h
    stz zH0
    ldx zL0                         ; 1:6C76 ld (g_objA_request_type),hl        타입과 Y를 지운다
    stx g_objA_request_type
    ldx zH0
    stx g_objA_request_type+1
    ldx zL0                         ; 1:6C79 ld (g_objA_request_x),hl           X와 인자를 지운다
    stx g_objA_request_x
    ldx zH0
    stx g_objA_request_x+1
    jmp z_object_a_alloc_with_param ; 1:6C7C jp object_a_alloc_with_param       요청한 객체를 만든다

; ---- object_a_spawners   원본 1:6C7F  (원본 파일 2C7Fh)
; 한 틱의 객체 A 생성 처리: 예약 요청 → 자동 출현 → 편대 목록 → 편대 슬롯 10개.
; 호출: enemyA_update_all. 파괴: AF, BC, DE, HL, IX
z_object_a_spawners:
    jsr z_object_a_alloc_deferred   ; 1:6C7F call object_a_alloc_deferred       예약 요청 (이 ROM에서는 쓰이지 않는 듯함)
    jsr z_autospawn_update          ; 1:6C82 call autospawn_update              시간에 따라 나오는 적을 편대 슬롯에 넣는다
    jsr z_formation_list_step       ; 1:6C85 call formation_list_step           스크롤 위치에 따라 나오는 편대를 슬롯에 넣는다
    lda g_formation_off             ; 1:6C88 ld a,(g_formation_off)             0이 아닌 값을 쓰는 코드를 찾지 못함
                                    ; 1:6C8B and a
    beq r1_6C8C                     ; 1:6C8C ret nz
    rts
r1_6C8C:
    ldx #<g_formation_slots         ; 1:6C8D ld hl,g_formation_slots            편대 슬롯 배열
    stx zL0
    ldx #>g_formation_slots
    stx zH0
    ldx #$0A                        ; 1:6C90 ld b,00ah                          슬롯 10개
    stx zB0
z_L_6C92:
    ldx zB0                         ; 1:6C92 push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 1:6C93 push hl
    phx
    ldx zL0
    phx
    jsr z_formation_slot_tick       ; 1:6C94 call formation_slot_tick           타이머가 다 된 슬롯이 적 하나를 만든다
    plx                             ; 1:6C97 pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 1:6C98 pop bc
    stx zC0
    plx
    stx zB0
    ldx #<$0010                     ; 1:6C99 ld de,00010h                       슬롯 간격 10h바이트
    stx zE0
    stz zD0
    clc                             ; 1:6C9C add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 1:6C9D djnz L_6C92                        다음 슬롯
    bne z_L_6C92
    rts                             ; 1:6C9F ret

; ---- formation_list_step   원본 1:6CA0  (원본 파일 2CA0h)
; 새 타일 행이 나온 틱에 지역의 편대 목록(뱅크 9)을 읽어, 스크롤 위치가 맞는 편대를 시작한다.
; 목록은 위치 순서이며 g_formation_index가 다음 항목을 가리킨다. 보스 구역(지역 18 이상)에서는 하지 않는다.
; 빈 슬롯이 없으면 색인을 그대로 두고 끝낸다. 다음 행에서는 위치가 지났으므로 그 편대는 건너뛴다.
; 파괴: AF, BC, DE, HL, IX, AF', DE', HL', BC'. A000h 창은 뱅크 9로 바꾸었다가 뱅크 3으로 되돌린다.
z_formation_list_step:
    lda g_new_row_flag              ; 1:6CA0 ld a,(g_new_row_flag)              스크롤이 새 타일 행으로 넘어간 틱에만 1
    dec a                           ; 1:6CA3 dec a                              1이면 Z
    beq r1_6CA4                     ; 1:6CA4 ret nz
    rts
r1_6CA4:
    lda g_area                      ; 1:6CA5 ld a,(g_area)                      지역 번호
    cmp #$12                        ; 1:6CA8 cp 012h                            18 이상 = 보스 구역
    bcc r1_6CAA                     ; 1:6CAA ret nc
    rts
r1_6CAA:
    sta zA2                         ; 1:6CAB ex af,af'                          지역 번호를 AF'에 보관
    lda #$09                        ; 1:6CAC ld a,009h                          편대 목록은 뱅크 9에 있다
                                    ; 1:6CAE call set_bank_A000                 A000h 창을 뱅크 9로
    ldx zA2                         ; 1:6CB1 ex af,af'
    sta zA2
    txa
    ldx #<(d_tbl_formation_object_a) ; 1:6CB2 ld de,tbl_formation_object_a       지역별 목록 주소표 (뱅크 9, A000h 창)
    stx zE0
    ldx #>(d_tbl_formation_object_a)
    stx zD0
    jsr z_read_word_table_de        ; 1:6CB5 call read_word_table_de            DE = 이 지역의 목록
                                    ; 1:6CB8 ld a,003h                          평소의 뱅크 3으로 되돌린다
                                    ; 1:6CBA call set_bank_A000
    lda g_formation_index           ; 1:6CBD ld a,(g_formation_index)           다음에 볼 항목 번호
    sta zC0                         ; 1:6CC0 ld c,a
    asl a                           ; 1:6CC1 add a,a                            항목은 3바이트: 색인*3
    clc                             ; 1:6CC2 add a,c
    adc zC0
    jsr z_add_de_a                  ; 1:6CC3 call add_de_a                      DE = 목록의 현재 항목

; 항목 하나를 읽어 현재 스크롤 위치와 비교하는 루프.
z_L_6CC6:
                                    ; 1:6CC6 ld a,009h                          항목은 뱅크 9에 있다
                                    ; 1:6CC8 call set_bank_A000
    jsr z_formation_read_entry      ; 1:6CCB call formation_read_entry          HL = 위치, g_scratch = 편대 종류, carry = 1
                                    ; 1:6CCE exx                                뱅크를 바꾸는 동안 읽은 값을 보호
                                    ; 1:6CCF ld a,003h                          초기화 루틴이 있는 뱅크 3으로 되돌린다
                                    ; 1:6CD1 call set_bank_A000
                                    ; 1:6CD4 exx
    bne r1_6CD5                     ; 1:6CD5 ret z                              종류 0 = 목록의 끝 (뱅크 전환은 플래그를 바꾸지 않는다)
    rts
r1_6CD5:
    ldx g_scroll_pos                ; 1:6CD6 ld bc,(g_scroll_pos)               현재 스크롤 위치 (타일 행)
    stx zC0
    ldx g_scroll_pos+1
    stx zB0
    bcs n1_6CDAa                    ; 1:6CDA sbc hl,bc                          carry가 1이므로 HL = 위치 - 스크롤 - 1
    sec
    bra n1_6CDAb
n1_6CDAa: clc
n1_6CDAb:
    lda zL0
    sbc zC0
    sta zL0
    lda zH0
    sbc zB0
    ora zL0
    bcc z_L_6CF3                    ; 1:6CDC jr c,L_6CF3                        이미 지난 항목: 건너뛰고 다음 항목
    beq r1_6CDE                     ; 1:6CDE ret nz                             아직 멀었음. 위치 = 스크롤+1일 때만 시작한다
    rts
r1_6CDE:
    ldx zD0                         ; 1:6CDF push de
    phx
    ldx zE0
    phx
    jsr z_formation_find_free_slot  ; 1:6CE0 call formation_find_free_slot      HL = 빈 편대 슬롯
    php                             ; 1:6CE3 pop de
    ply
    plx
    stx zE0
    plx
    stx zD0
    phy
    plp
    beq r1_6CE4                     ; 1:6CE4 ret nz                             빈 슬롯이 없음: 색인을 올리지 않고 끝
    rts
r1_6CE4:
    ldx zH0                         ; 1:6CE5 push hl                            IX = 편대 슬롯
    phx
    ldx zL0
    phx
    plx                             ; 1:6CE6 pop ix
    stx zIX
    plx
    stx zIX+1
    lda g_scratch+1                 ; 1:6CE8 ld a,(0e801h)                      항목의 셋째 바이트 (인자)
    ldy #$06                        ; 1:6CEB ld (ix+006h),a                     슬롯 +06h: 인자
    sta (zIX),y
    ldx zD0                         ; 1:6CEE push de
    phx
    ldx zE0
    phx
    jsr z_formation_init_dispatch   ; 1:6CEF call formation_init_dispatch       편대 종류별로 슬롯을 채운다
    plx                             ; 1:6CF2 pop de
    stx zE0
    plx
    stx zD0
z_L_6CF3:
    ldx #<g_formation_index         ; 1:6CF3 ld hl,g_formation_index            다음 항목 번호
    stx zL0
    ldx #>g_formation_index
    stx zH0
    lda (zHL0)                      ; 1:6CF6 inc (hl)
    inc a
    sta (zHL0)
    inc zE0                         ; 1:6CF7 inc de                             DE는 셋째 바이트에 있었으므로 다음 항목의 처음으로
    bne m1_6CF7
    inc zD0
m1_6CF7:
    bra z_L_6CC6                    ; 1:6CF8 jr L_6CC6                          같은 위치의 다음 편대도 이어서 확인
