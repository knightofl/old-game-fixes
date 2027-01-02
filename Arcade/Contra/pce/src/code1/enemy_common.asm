; CODE1: 아케이드 코드 CD01 - D523 를 옮긴 것(원본: src/main/enemy_common.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 매 프레임: 새 적을 배치한 뒤 적 슬롯 38 개를 모두 실행한다.
; 이 파일의 좌표: x = 바이트 -$0D b0 / -$0C = 칩 y = 모니터 가로, 오른쪽 끝이 0이고 왼쪽으로 커진다.
; y = 바이트 +3 b0 / -$0A = 칩 x = 모니터 세로, 아래로 커진다. x는 scroll_y, y는 scroll_x 를 따른다.
enemy_update:
        ; CD01 LDU #enemy_list_ptrs ; 스테이지의 적 목록. 항목 7개, 스테이지 7은 목록이 없고 그 종류는 아무것도 배치하지 않는다
        ldx #<(enemy_list_ptrs)
        stx z:rU
        ldx #>(enemy_list_ptrs)
        stx z:rU+1
        ; CD04 LDA <stage
        lda z:stage
        ; CD06 LSLA
        asl a
        ; CD07 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; CD09 STU <tmpac ; 배치 루틴의 루프용으로 보존
        ldx z:rU
        stx z:tmpac+1
        ldx z:rU+1
        stx z:tmpac
        ; CD0B LDY #enemy_place_table
        ldx #<(enemy_place_table)
        stx z:rY
        ldx #>(enemy_place_table)
        stx z:rY+1
        ; CD0F LDA <stage_type
        lda z:stage_type
        ; CD11 LSLA
        asl a
        ; CD12 JSR [A,Y] ; 스테이지 종류의 배치 루틴
        tax
        jsr JT_CD12
        ; CD14 CLR enemy_color_done ; 공용 색 순환을 다시 진행할 수 있다
        stz a:enemy_color_done
        ; CD17 LDX #enemies ; 첫 적 슬롯
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
loc_CD1A:
        ; CD1A LDA <<-$10,X ; 0 = 빈 슬롯
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; CD1C BEQ loc_CD36
        beq loc_CD36
        ; CD1E LDB <<-$0E,X ; 상태 0: 이번 프레임에 만들어져 이미 제자리에 있다
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; CD20 BEQ loc_CD25
        beq loc_CD25
        ; CD22 JSR enemy_scroll ; 배경과 함께 옮긴다
        jsr enemy_scroll
loc_CD25:
        ; CD25 LDU #enemy_handler_table
        ; CD28 CLRA
        ; CD29 LDB <<-$0F,X ; 유형
        ; CD2B LSLB
        ; CD2C LEAU D,U
        ; CD2E LDB <<-$0E,X ; 처리기 점프 표용 상태 * 2, 부호 있음
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; CD30 LSLB
        asl z:rB
        ; CD31 JSR [,U] ; 처리기, X를 유지해야 한다
        sec
        lda z:rX
        sbc #15
        sta z:rP
        lda z:rX+1
        sbc #0
        sta z:rP+1
        lda (rP)
        asl a
        tax
        jsr JT_CD31
        ; CD33 JSR enemy_finish ; 다른 부분들을 놓는다. 이후 X = 이 적의 마지막 슬롯
        jsr enemy_finish
loc_CD36:
        ; CD36 LEAX <$18,X
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L528_
        inc z:rX+1
L528_:
        tya
        ; CD39 CMPX #$1D50 ; 슬롯 38 개의 끝
        ldx z:rX+1
        cpx #$1D
        bne L529_
        ldx z:rX
        cpx #$50
L529_:
        ; CD3C BNE loc_CD1A
        bne loc_CD1A
        ; CD3E CLR player_died ; $9488 의 이벤트 플래그, 한 프레임 동안 유효
        stz a:player_died
        ; CD41 RTS
        rts

; 스테이지 종류 0(고정 화면): 화면이 시작될 때 목록(종류, x, y, 끝은 $FF)의 적을 모두 만든다.
place_screen:
        ; CD42 LDA still_stage_new ; 고정 화면 스테이지가 시작될 때 $C06D 에서 설정
        lda a:still_stage_new
        ; CD45 BNE loc_CD48
        bne loc_CD48
        ; CD47 RTS
        rts
loc_CD48:
        ; CD48 CLR still_stage_new
        stz a:still_stage_new
loc_CD4B:
        ; CD4B CLRA  ; 상위 바이트 0: 화면 안
        cla
        ; CD4C LDB <<1,U ; x
        tax
        ldy #1
        lda (rU),y
        sta z:rB
        sax
        ; CD4E STD spawn_x
        sta a:spawn_x
        ldx z:rB
        stx a:spawn_x+1
        ; CD51 LDB <<2,U ; y
        tax
        ldy #2
        lda (rU),y
        sta z:rB
        sax
        ; CD53 STD spawn_y
        sta a:spawn_y
        ldx z:rB
        stx a:spawn_y+1
        ; CD56 LDY #enemy_layouts ; 종류별 배치
        ldx #<(enemy_layouts)
        stx z:rY
        ldx #>(enemy_layouts)
        stx z:rY+1
        ; CD5A LDA ,U ; 유형
        lda (rU)
        ; CD5C LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; CD5E STD spawn_type ; spawn_type 과 spawn_layout
        sta a:spawn_type
        ldx z:rB
        stx a:spawn_type+1
        ; CD61 JSR enemy_spawn
        jsr far_s_enemy_spawn
        ; CD64 BCS loc_CD67 ; 캐리 = 만들어짐
        bcs loc_CD67
        ; CD66 RTS  ; 빈 슬롯 없음: 목록의 나머지를 잃는다. 그런 일은 없다: 목록에는 슬롯 26 개 중 18 개(스테이지 2)와 14 개(스테이지 5)가 필요하고 그때는 모두 비어 있다
        rts
loc_CD67:
        ; CD67 LEAU <<3,U ; 다음 항목
        tay
        clc
        lda z:rU
        adc #3
        sta z:rU
        bcc L530_
        inc z:rU+1
L530_:
        tya
        ; CD69 LDA ,U
        lda (rU)
        ; CD6B INCA  ; $FF 가 목록을 끝낸다
        inc a
        ; CD6C BNE loc_CD4B
        bne loc_CD4B
        ; CD6E RTS
        rts

; 스테이지 종류 1(모니터 세로로 스크롤): 거리에 도달한 적을 만든다. 항목: 거리 워드, x, 종류.
place_scroll_x:
        ; CD6F CLRA
        cla
        ; CD70 LDB spawn_list_pos ; 다음 항목의 번호
        ldx a:spawn_list_pos
        stx z:rB
        ; CD73 LSLB  ; * 4바이트
        asl z:rB
        ; CD74 ROLA
        rol a
        ; CD75 LSLB
        asl z:rB
        ; CD76 ROLA
        rol a
        ; CD77 LEAU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; CD79 LDD ,U
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; CD7B SUBD #$0058 ; 위치에 도달하기 $58 픽셀 전
        tax
        sec
        lda z:rB
        sbc #$58
        sta z:rB
        txa
        sbc #$00
        ; CD7E STD <tmpa4
        sta z:tmpa4
        ldx z:rB
        stx z:tmpa4+1
        ; CD80 LDD <scroll_x_dist
        ldx z:scroll_x_dist+1
        stx z:rB
        lda z:scroll_x_dist
        ; CD82 SUBD <tmpa4 ; 그 뒤로 지난 픽셀
        tax
        sec
        lda z:rB
        sbc z:tmpa4+1
        sta z:rB
        txa
        sbc z:tmpa4
        ; CD84 BCC loc_CD87 ; 도달함. 끝 표시 $FFFF 에는 결코 도달하지 않는다
        bcs loc_CD87
        ; CD86 RTS
        rts
loc_CD87:
        ; CD87 ADDD #$01A0 ; y = -$60 (화면 위) + 그 뒤로 지난 픽셀
        tax
        clc
        lda z:rB
        adc #$A0
        sta z:rB
        txa
        adc #$01
        ; CD8A ANDA #$01 ; 9비트
        and #$01
        ; CD8C STD spawn_y
        sta a:spawn_y
        ldx z:rB
        stx a:spawn_y+1
        ; CD8F CLRA
        cla
        ; CD90 LDB <<2,U ; x
        tax
        ldy #2
        lda (rU),y
        sta z:rB
        sax
        ; CD92 STD spawn_x
        sta a:spawn_x
        ldx z:rB
        stx a:spawn_x+1
        ; CD95 LDY #enemy_layouts ; 종류별 배치
        ldx #<(enemy_layouts)
        stx z:rY
        ldx #>(enemy_layouts)
        stx z:rY+1
        ; CD99 LDA <<3,U ; 유형
        ldy #3
        lda (rU),y
        ; CD9B LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; CD9D STD spawn_type
        sta a:spawn_type
        ldx z:rB
        stx a:spawn_type+1
        ; CDA0 JSR enemy_spawn
        jsr far_s_enemy_spawn
        ; CDA3 BCS loc_CDA6 ; 만들었음
        bcs loc_CDA6
        ; CDA5 RTS  ; 빈 슬롯 없음: 다음 프레임에 다시 시도. 관찰된 적 없음, 슬롯 26 개 중 최대 20 개가 쓰였다
        rts
loc_CDA6:
        ; CDA6 INC spawn_list_pos ; 항목 완료, 다음 항목을 본다
        inc a:spawn_list_pos
        ; CDA9 LDU <tmpac
        ldx z:tmpac+1
        stx z:rU
        ldx z:tmpac
        stx z:rU+1
        ; CDAB BRA place_scroll_x
        jmp place_scroll_x

; 스테이지 종류 3(모니터 가로로 스크롤): scroll_y 로 같은 일을 한다. 항목: 거리 워드, y, 종류.
place_scroll_y:
        ; CDAD CLRA
        cla
        ; CDAE LDB spawn_list_pos ; 다음 항목의 번호
        ldx a:spawn_list_pos
        stx z:rB
        ; CDB1 LSLB  ; * 4바이트
        asl z:rB
        ; CDB2 ROLA
        rol a
        ; CDB3 LSLB
        asl z:rB
        ; CDB4 ROLA
        rol a
        ; CDB5 LEAU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; CDB7 LDD ,U
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; CDB9 SUBD #$0058 ; $58 픽셀 일찍
        tax
        sec
        lda z:rB
        sbc #$58
        sta z:rB
        txa
        sbc #$00
        ; CDBC STD <tmpa4
        sta z:tmpa4
        ldx z:rB
        stx z:tmpa4+1
        ; CDBE LDD <scroll_y_dist
        ldx z:scroll_y_dist+1
        stx z:rB
        lda z:scroll_y_dist
        ; CDC0 SUBD <tmpa4
        tax
        sec
        lda z:rB
        sbc z:tmpa4+1
        sta z:rB
        txa
        sbc z:tmpa4
        ; CDC2 BCC loc_CDC5 ; 도달함
        bcs loc_CDC5
        ; CDC4 RTS
        rts
loc_CDC5:
        ; CDC5 ADDD #$01B0 ; x = -$50 (오른쪽 끝 너머) + 그 뒤로 지난 픽셀
        tax
        clc
        lda z:rB
        adc #$B0
        sta z:rB
        txa
        adc #$01
        ; CDC8 ANDA #$01
        and #$01
        ; CDCA STD spawn_x
        sta a:spawn_x
        ldx z:rB
        stx a:spawn_x+1
        ; CDCD CLRA
        cla
        ; CDCE LDB <<2,U ; y
        tax
        ldy #2
        lda (rU),y
        sta z:rB
        sax
        ; CDD0 STD spawn_y
        sta a:spawn_y
        ldx z:rB
        stx a:spawn_y+1
        ; CDD3 LDY #enemy_layouts ; 종류별 배치
        ldx #<(enemy_layouts)
        stx z:rY
        ldx #>(enemy_layouts)
        stx z:rY+1
        ; CDD7 LDA <<3,U ; 유형
        ldy #3
        lda (rU),y
        ; CDD9 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; CDDB STD spawn_type
        sta a:spawn_type
        ldx z:rB
        stx a:spawn_type+1
        ; CDDE JSR enemy_spawn
        jsr far_s_enemy_spawn
        ; CDE1 BCS loc_CDE4
        bcs loc_CDE4
        ; CDE3 RTS  ; 빈 슬롯 없음: 다음 프레임에 다시 시도
        rts
loc_CDE4:
        ; CDE4 INC spawn_list_pos ; 다음 항목
        inc a:spawn_list_pos
        ; CDE7 LDU <tmpac
        ldx z:tmpac+1
        stx z:rU
        ldx z:tmpac
        stx z:rU+1
        ; CDE9 BRA place_scroll_y
        jmp place_scroll_y

; 스테이지 종류 2와 4: 배치 없음.
place_none:
        ; CDEB RTS
        rts

; 스테이지 종류 5(기지): 방에 들어가면 그 배치의 적을 만든다. 스테이지의 목록이 각 방의 배치를 알려 준다.
place_room:
        ; CDEC LDA maze_boss_new ; 핵이 있는 방을 그릴 때 $C322 에서 설정. 다른 방은 여기서 적이 나오지 않는다
        lda a:maze_boss_new
        ; CDEF BNE loc_CDF2
        bne loc_CDF2
        ; CDF1 RTS
        rts
loc_CDF2:
        ; CDF2 CLR maze_boss_new
        stz a:maze_boss_new
        ; CDF5 LDB <scroll_y_dist ; 방 번호 = 거리 워드의 상위 바이트
        ldx z:scroll_y_dist
        stx z:rB
        ; CDF7 LDB B,U ; 방의 배치 번호
        ldy z:rB
        lda (rU),y
        sta z:rB
        ; CDF9 LDU #room_layout_ptrs ; 배치 10 개의 목록
        ldx #<(room_layout_ptrs)
        stx z:rU
        ldx #>(room_layout_ptrs)
        stx z:rU+1
        ; CDFC LSLB
        asl z:rB
        ; CDFD LDU B,U
        ldy z:rB
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
loc_CDFF:
        ; CDFF CLRA  ; 항목: 종류, x, y
        cla
        ; CE00 LDB <<1,U
        tax
        ldy #1
        lda (rU),y
        sta z:rB
        sax
        ; CE02 STD spawn_x
        sta a:spawn_x
        ldx z:rB
        stx a:spawn_x+1
        ; CE05 LDB <<2,U ; y
        tax
        ldy #2
        lda (rU),y
        sta z:rB
        sax
        ; CE07 STD spawn_y
        sta a:spawn_y
        ldx z:rB
        stx a:spawn_y+1
        ; CE0A LDY #enemy_layouts ; 종류별 배치
        ldx #<(enemy_layouts)
        stx z:rY
        ldx #>(enemy_layouts)
        stx z:rY+1
        ; CE0E LDA ,U ; 유형
        lda (rU)
        ; CE10 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; CE12 STD spawn_type
        sta a:spawn_type
        ldx z:rB
        stx a:spawn_type+1
        ; CE15 BSR enemy_spawn
        jsr far_s_enemy_spawn
        ; CE17 BCS loc_CE1A ; 만들었음
        bcs loc_CE1A
        ; CE19 RTS  ; 빈 슬롯 없음: 나머지를 잃는다. 그런 일은 없다: 칩 1은 슬롯 26 개 중 2 + 8개, 칩 2는 최대로 숫자 6 + 아이템 2 + 판 4 = 12 개 중 12 개가 필요하다
        rts
loc_CE1A:
        ; CE1A LEAU <<3,U ; 다음 항목
        tay
        clc
        lda z:rU
        adc #3
        sta z:rU
        bcc L531_
        inc z:rU+1
L531_:
        tya
        ; CE1C LDA ,U
        lda (rU)
        ; CE1E INCA  ; $FF 가 목록을 끝낸다
        inc a
        ; CE1F BNE loc_CDFF
        bne loc_CDFF
        ; CE21 RTS
        rts

; 매 프레임: 플레이어의 탄과 적, 이어서 적과 플레이어의 충돌을 검사한다.
; 상태 b7(화면 안)과 b6(맞을 수 있음)이 켜진 기록만 대상이다. 거리는 중심끼리 재며, 반폭 +$0F (탄) 또는 +$0D (플레이어)인 정사각형이다.
enemy_collisions:
        ; CEAD LDX #enemies ; 첫 적 슬롯
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
loc_CEB0:
        ; CEB0 LDA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; CEB2 CMPA #$C0 ; 화면 안이고 맞을 수 있음
        cmp #$C0
        ; CEB4 BCS loc_CF31
        bcs *+5
        jmp loc_CF31
        ; CEB6 LDY #p1_shots ; 첫 탄
        ldx #<(p1_shots)
        stx z:rY
        ldx #>(p1_shots)
        stx z:rY+1
loc_CEBA:
        ; CEBA LDA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; CEBC CMPA #$C0 ; 탄이 사용 중인가?
        cmp #$C0
        ; CEBE BCS loc_CF28
        bcs *+5
        jmp loc_CF28
        ; CEC0 LDD <<9,X ; 적의 중심 x와 y
        ldy #10
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; CEC2 SUBB <<6,Y ; 8비트뿐: 화면 위(y -$60 ~ -1)의 적이 아래쪽에 있는 것처럼 비교된다, D51C 참조
        tax
        lda z:rB
        sec
        ldy #6
        sbc (rY),y
        sta z:rB
        sax
        ; CEC4 BHI loc_CEC7
        beq L537_
        bcs loc_CEC7
L537_:
        ; CEC6 NEGB
        tax
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        sax
loc_CEC7:
        ; CEC7 CMPB <<$0F,X ; 피격 판정 반폭
        tax
        lda z:rB
        ldy #15
        cmp (rX),y
        sax
        ; CEC9 BHI loc_CF28
        beq L538_
        bcc *+5
        jmp loc_CF28
L538_:
        ; CECB SUBA <<5,Y ; x 거리
        sec
        ldy #5
        sbc (rY),y
        ; CECD BHI loc_CED0
        beq L539_
        bcs loc_CED0
L539_:
        ; CECF NEGA
        eor #$FF
        inc a
loc_CED0:
        ; CED0 CMPA <<$0F,X
        ldy #15
        cmp (rX),y
        ; CED2 BHI loc_CF28
        beq L540_
        bcc *+5
        jmp loc_CF28
L540_:
        ; CED4 LDA <<$0F,X ; 크기 0: 탄이 통과한다
        ldy #15
        lda (rX),y
        ; CED6 BEQ loc_CF28
        bne *+5
        jmp loc_CF28
        ; CED8 LDA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; CEDA ANDA #$BF ; 처리기가 실행되기 전에는 다시 맞지 않는다
        and #$BF
        ; CEDC ORA #$30 ; b5 명중, b4 탄에 의한 것
        ora #$30
        ; CEDE STA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; CEE0 LDA <<2,X
        ldy #2
        lda (rX),y
        ; CEE2 ANDA #$FD ; b1: 점수를 얻는 쪽
        and #$FD
        ; CEE4 CMPY #$1468 ; 탄 0-8은 플레이어 1, 9-17 은 플레이어 2의 것
        ldx z:rY+1
        cpx #$14
        bne L541_
        ldx z:rY
        cpx #$68
L541_:
        ; CEE8 BCS loc_CEEC
        bcc loc_CEEC
        ; CEEA ORA #$02 ; 플레이어 2
        ora #$02
loc_CEEC:
        ; CEEC STA <<2,X
        ldy #2
        sta (rX),y
        ; CEEE LDA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; CEF0 ANDA #$BF ; 탄이 소모된다
        and #$BF
        ; CEF2 STA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; CEF4 LDA <<2,X
        ldy #2
        lda (rX),y
        ; CEF6 BITA #$10 ; b4 = 장갑 있음: 탄은 그냥 사라진다
        bit #$10
        ; CEF8 BNE loc_CF24
        bne loc_CF24
        ; CEFA LDA <stage_type ; 탄의 착탄 그림은 시점에 따라 다르다
        lda z:stage_type
        ; CEFC BEQ loc_CF0D
        beq loc_CF0D
        ; CEFE CMPA #$05 ; 종류 5 = 기지
        cmp #$05
        ; CF00 BEQ loc_CF0D
        beq loc_CF0D
        ; CF02 LDA <<7,Y ; 무기의 종류
        ldy #7
        lda (rY),y
        ; CF04 CMPA #$02 ; 종류 2 = 레이저, 착탄 매개변수가 따로 있다
        cmp #$02
        ; CF06 BEQ loc_CF16
        beq loc_CF16
        ; CF08 LDD #$0008 ; 다른 무기
        ldx #$08
        stx z:rB
        lda #$00
        ; CF0B BRA loc_CF19
        bra loc_CF19
loc_CF0D:
        ; CF0D LDA #$01 ; 고정 화면과 기지: 탄은 상태 1로 간다
        lda #$01
        ; CF0F STA <<-$0E,Y
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        ; CF11 LDD #$FF08
        ldx #$08
        stx z:rB
        lda #$FF
        ; CF14 BRA loc_CF19
        bra loc_CF19
loc_CF16:
        ; CF16 LDD #$0408 ; 종류 2
        ldx #$08
        stx z:rB
        lda #$04
loc_CF19:
        ; CF19 STA <<-$0D,Y ; 탄의 처리기에 줄 착탄 매개변수
        tax
        clc
        lda z:rY
        adc #<(-13)
        sta z:rP
        lda z:rY+1
        adc #>(-13)
        sta z:rP+1
        txa
        sta (rP)
        ; CF1B STB <<7,Y
        lda z:rB
        ldy #7
        sta (rY),y
        ; CF1D LDA <$1A,X ; 이번 명중 전의 내구력
        ldy #26
        lda (rX),y
        ; CF20 CMPA #$01
        cmp #$01
        ; CF22 BHI loc_CF26 ; 적이 살아남는다: 착탄을 보인다
        beq L542_
        bcs loc_CF31
L542_:
loc_CF24:
        ; CF24 CLR <<-$10,Y ; 폭발할 것이다: 탄을 제거
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        cla
        sta (rP)
loc_CF26:
        ; CF26 BRA loc_CF31 ; 한 프레임에 적 하나당 탄은 최대 하나
        bra loc_CF31
loc_CF28:
        ; CF28 LEAY <$18,Y ; 다음 탄
        tay
        clc
        lda z:rY
        adc #24
        sta z:rY
        bcc L543_
        inc z:rY+1
L543_:
        tya
        ; CF2B CMPY #$1540
        ldx z:rY+1
        cpx #$15
        bne L544_
        ldx z:rY
        cpx #$40
L544_:
        ; CF2F BNE loc_CEBA
        beq *+5
        jmp loc_CEBA
loc_CF31:
        ; CF31 LEAX <$18,X ; 다음 적
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L545_
        inc z:rX+1
L545_:
        tya
        ; CF34 CMPX #$1D50
        ldx z:rX+1
        cpx #$1D
        bne L546_
        ldx z:rX
        cpx #$50
L546_:
        ; CF37 LBNE loc_CEB0
        beq *+5
        jmp loc_CEB0
        ; CF3B LDX #enemies ; 둘째 부분: 플레이어와의 접촉
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
loc_CF3E:
        ; CF3E LDA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; CF40 CMPA #$C0 ; 화면 안이고 위험함
        cmp #$C0
        ; CF42 BCS loc_CF87
        bcs *+5
        jmp loc_CF87
        ; CF44 LDY #p1_rec ; 플레이어 1 먼저
        ldx #<(p1_rec)
        stx z:rY
        ldx #>(p1_rec)
        stx z:rY+1
        ; CF48 LDB #$02
        ldx #$02
        stx z:rB
        ; CF4A STB <tmpa2
        ldx z:rB
        stx z:tmpa2
loc_CF4C:
        ; CF4C LDA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; CF4E CMPA #$C0 ; 플레이어가 화면 안이고 맞을 수 있음
        cmp #$C0
        ; CF50 BCS loc_CF7F
        bcs *+5
        jmp loc_CF7F
        ; CF52 LDD <<9,X ; 적의 중심
        ldy #10
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; CF54 SUBB <$2B,Y ; 플레이어 중심까지의 y 거리
        tax
        lda z:rB
        sec
        ldy #43
        sbc (rY),y
        sta z:rB
        sax
        ; CF57 BHI loc_CF5A
        beq L547_
        bcs loc_CF5A
L547_:
        ; CF59 NEGB
        tax
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        sax
loc_CF5A:
        ; CF5A CMPB <<$0D,X ; 접촉 판정 반폭
        tax
        lda z:rB
        ldy #13
        cmp (rX),y
        sax
        ; CF5C BHI loc_CF7F
        beq L548_
        bcs loc_CF7F
L548_:
        ; CF5E SUBA <$2A,Y ; x 거리
        sec
        ldy #42
        sbc (rY),y
        ; CF61 BHI loc_CF64
        beq L549_
        bcs loc_CF64
L549_:
        ; CF63 NEGA
        eor #$FF
        inc a
loc_CF64:
        ; CF64 CMPA <<$0D,X
        ldy #13
        cmp (rX),y
        ; CF66 BHI loc_CF7F
        beq L550_
        bcs loc_CF7F
L550_:
        ; CF68 LDA <<$0D,X ; 크기 0: 무해
        ldy #13
        lda (rX),y
        ; CF6A BEQ loc_CF7F
        beq loc_CF7F
        ; CF6C LDA <<5,Y ; 플레이어 +5 의 b7: 무적
        ldy #5
        lda (rY),y
        ; CF6E BMI loc_CF7F
        bmi loc_CF7F
        ; CF70 LDA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; CF72 ANDA #$BF ; 플레이어는 더는 맞지 않는다
        and #$BF
        ; CF74 STA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; CF76 LDA #$FF ; 플레이어 종류 $FF, 상태 0 = 죽는 중
        lda #$FF
        ; CF78 STA <<-$0F,Y
        tax
        clc
        lda z:rY
        adc #<(-15)
        sta z:rP
        lda z:rY+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
        ; CF7A CLRA
        cla
        ; CF7B STA <<-$0E,Y
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
        ; CF7D BRA loc_CF87 ; 적은 한 프레임에 플레이어 한 명만 맞힌다
        bra loc_CF87
loc_CF7F:
        ; CF7F LDY #p2_rec ; 플레이어 2
        ldx #<(p2_rec)
        stx z:rY
        ldx #>(p2_rec)
        stx z:rY+1
        ; CF83 DEC <tmpa2
        dec z:tmpa2
        ; CF85 BNE loc_CF4C
        beq *+5
        jmp loc_CF4C
loc_CF87:
        ; CF87 LEAX <$18,X ; 다음 적
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L551_
        inc z:rX+1
L551_:
        tya
        ; CF8A CMPX #$1D50
        ldx z:rX+1
        cpx #$1D
        bne L552_
        ldx z:rX
        cpx #$50
L552_:
        ; CF8D BNE loc_CF3E
        beq *+5
        jmp loc_CF3E
        ; CF8F RTS
        rts

; 위치에서 이번 프레임의 스크롤 양을 뺀다.
enemy_scroll:
        ; CFE1 STA <saved_a
        sta z:saved_a
        ; CFE3 LDA #$0B
        lda #$0B
        ; CFE5 STA IO_BANKSWITCH
        jsr setbank
        ; CFE8 LDA <saved_a
        lda z:saved_a
        ; CFEA JMP en_follow_scroll ; 코드는 뱅크 B에 있다
        jmp en_follow_scroll

; 처리기 다음: 충돌용 중심, 모든 부분의 위치, 상태 b7 = 화면 안. 출력: X = 적의 마지막 슬롯.
enemy_finish:
        ; CFED LDA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; CFEF BNE loc_CFF2 ; 적이 제거되었다
        bne loc_CFF2
        ; CFF1 RTS
        rts
loc_CFF2:
        ; CFF2 LDA <<3,X
        ldy #3
        lda (rX),y
        ; CFF4 ANDA #$01 ; y의 비트 8
        and #$01
        ; CFF6 LDB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; CFF8 STD <tmpa4 ; 첫 부분의 y
        sta z:tmpa4
        ldx z:rB
        stx z:tmpa4+1
        ; CFFA LDD <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; CFFC STD <tmpa6 ; 첫 부분의 x
        sta z:tmpa6
        ldx z:rB
        stx z:tmpa6+1
        ; CFFE LDU #enemy_centres ; 첫 부분에 대한 중심의 상대 위치, 종류별
        ldx #<(enemy_centres)
        stx z:rU
        ldx #>(enemy_centres)
        stx z:rU+1
        ; D001 CLRA
        cla
        ; D002 LDB <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; D004 LSLB
        asl z:rB
        ; D005 LDD D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rP
        txa
        adc z:rU+1
        sta z:rP+1
        txa
        lda (rP)
        tax
        ldy #1
        lda (rP),y
        sta z:rB
        txa
        ; D007 ADDA <<-$0C,X ; x 중심
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; D009 ADDB <<-$0A,X ; y 중심
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda z:rB
        clc
        adc (rP)
        sta z:rB
        sax
        ; D00B STD <<9,X
        ldy #9
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; D00D LDB <<5,X ; 슬롯 수
        ldy #5
        lda (rX),y
        sta z:rB
        ; D00F STB <tmpa2
        ldx z:rB
        stx z:tmpa2
        ; D011 CLR <tmpa3 ; 부분의 번호
        stz z:tmpa3
        ; D013 BRA loc_D042 ; 첫 부분은 이미 제자리에 있다
        jmp loc_D042
loc_D015:
        ; D015 LEAX <$18,X ; 다음 부분
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L559_
        inc z:rX+1
L559_:
        tya
        ; D018 LDU #layout_offset_ptrs ; 부분들의 오프셋, 배치별
        ldx #<(layout_offset_ptrs)
        stx z:rU
        ldx #>(layout_offset_ptrs)
        stx z:rU+1
        ; D01B LDB <<4,X
        ldy #4
        lda (rX),y
        sta z:rB
        ; D01D LSLB
        asl z:rB
        ; D01E LDU B,U
        ldy z:rB
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; D020 LDB <tmpa3
        ldx z:tmpa3
        stx z:rB
        ; D022 LSLB  ; 4바이트: x와 y 오프셋
        asl z:rB
        ; D023 LSLB
        asl z:rB
        ; D024 LEAU B,U
        lda z:rB
        clx
        tay
        bpl L560_
        dex
L560_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; D026 LDD <tmpa6 ; 첫 부분의 x
        ldx z:tmpa6+1
        stx z:rB
        lda z:tmpa6
        ; D028 ADDD ,U
        tax
        clc
        lda z:rB
        ldy #1
        adc (rU),y
        sta z:rB
        txa
        dey
        adc (rU),y
        ; D02A ANDA #$01 ; 9비트
        and #$01
        ; D02C STD <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; D02E LDA <<3,X
        ldy #3
        lda (rX),y
        ; D030 ANDA #$FE ; 크기와 뒤집기 비트는 유지
        and #$FE
        ; D032 STA <tmpa0
        sta z:tmpa0
        ; D034 LDD <tmpa4
        ldx z:tmpa4+1
        stx z:rB
        lda z:tmpa4
        ; D036 ADDD <<2,U ; y
        tax
        clc
        lda z:rB
        ldy #3
        adc (rU),y
        sta z:rB
        txa
        dey
        adc (rU),y
        ; D038 ANDA #$01 ; y의 비트 8은 스프라이트 속성의 b0으로 간다
        and #$01
        ; D03A ORA <tmpa0
        ora z:tmpa0
        ; D03C STA <<3,X
        ldy #3
        sta (rX),y
        ; D03E STB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; D040 INC <tmpa3
        inc z:tmpa3
loc_D042:
        ; D042 LDD <<-$0D,X
        tax
        clc
        lda z:rX
        adc #<(-13)
        sta z:rP
        lda z:rX+1
        adc #>(-13)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; D044 CMPD #$00F0 ; 보임: x 0-$F0 ..
        cmp #$00
        bne L561_
        ldx z:rB
        cpx #$F0
L561_:
        ; D048 BLS loc_D058
        bcc loc_D058
        beq loc_D058
        ; D04A CMPD #$01F0 ; .. 또는 -$10 ~ -1
        cmp #$01
        bne L562_
        ldx z:rB
        cpx #$F0
L562_:
        ; D04E BCC loc_D058
        bcs loc_D058
        ; D050 LDB <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; D052 ANDB #$7F ; 밖: 그리지 않고 맞지도 않는다
        lda z:rB
        and #$7F
        sta z:rB
        ; D054 STB <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; D056 BRA loc_D062
        bra loc_D062
loc_D058:
        ; D058 LDB <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; D05A BITB #$02 ; b1: 스프라이트 있음
        lda z:rB
        and #$02
        ; D05C BEQ loc_D062
        beq loc_D062
        ; D05E ORB #$80 ; 보임
        lda z:rB
        ora #$80
        sta z:rB
        ; D060 STB <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
loc_D062:
        ; D062 DEC <tmpa2 ; 다음 부분
        dec z:tmpa2
        ; D064 BNE loc_D015
        beq *+5
        jmp loc_D015
        ; D066 RTS
        rts

; 종류 $10 과 $11 용 enemy_damage: 폭발이 끝나면 다른 적도 모두 죽는다.
enemy_damage_boss:
        ; D07F LDY #death_core
        ldx #<(death_core)
        stx z:rY
        ldx #>(death_core)
        stx z:rY+1
        ; D083 BRA enemy_damage_y
        jmp far_s_enemy_damage_y

; 적 종류 1-6: 배경 속에서 열리고 닫히는 상자. 종류가 떨어뜨릴 무기 아이템을 정한다: 1 연사, 2 레이저, 3 기관총, 4 스프레드, 5 파이어, 6 배리어. 1과 6은 어느 목록에도 없다.
; 닫혀 있으면 장갑이 있고 내구력 255, 열려 있으면 한 번 맞고 파괴된다.
; 관찰: 팔각형 상자, 닫히면 파란 바탕에 붉은 매, 움직이는 동안 초록, 열리면 어두운 빨강. 스테이지 0, 3, 6.
enemy_01_weapon_box:
        ; D506 JSR enemy_damage_drop_item ; 파괴되면 아이템이 나온다
        jsr far_s_enemy_damage_drop_item
        ; D509 LDU #weapon_box_states
        ldx #<(weapon_box_states)
        stx z:rU
        ldx #>(weapon_box_states)
        stx z:rU+1
        ; D50C JMP [B,U]
        ldx z:rB
        jmp (T_D50C,x)

; 상태 0: 그림, 아이템의 종류, 크기.
weapon_box_init:
        ; D50E LDU #weapon_box_opening_anims
        ldx #<(weapon_box_opening_anims)
        stx z:rU
        ldx #>(weapon_box_opening_anims)
        stx z:rU+1
        ; D511 JSR enemy_anim_start
        jsr far_s_enemy_anim_start
        ; D514 LDA <<-$0F,X ; 종류 1-6이 ..
        php
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        plp
        ; D516 DECA
        dec a
        ; D517 STA <$16,X ; .. 아이템 0-5를 준다
        ldy #22
        sta (rX),y
        ; D51A LDA <<-$10,X
        php
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        plp
        ; D51C ORA #$40 ; 맞을 수 있다. 버그: 바로, 화면 위에서도. 스테이지 3에서 닫힌 상자가 자기 자리보다 약 256 픽셀 아래의 탄을 받는다(중심이 8비트)
        ora #$40
        ; D51E STA <<-$10,X
        php
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        plp
        ; D520 LDU #weapon_box_sizes ; 플레이어에게 무해, 피격 판정 반폭 12, 내구력 $FF
        ldx #<(weapon_box_sizes)
        stx z:rU
        ldx #>(weapon_box_sizes)
        stx z:rU+1
        ; D523 JMP set_sizes_hp ; 그 값을 설정하고 상태 1로 간다
        jmp far_s_set_sizes_hp
