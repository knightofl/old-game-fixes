* doors_hud - starts at $A3F7

* ---- update_spawning: start a door if enemies are queued, then run both doors
update_spawning
        BSR    schedule_door            ; A3F7 8d03
        JMP    update_doors             ; A3F9 7ea444

* ---- schedule_door: prefer the door farther from the player; consume one spawn_pending
schedule_door
        LDA    spawn_pending            ; A3FC b63066
        BEQ    loc_A443                 ; A3FF 2742
        LDU    #door1                   ; A401 ce305b
        CLRA                            ; A404 4f
        LDB    pl_x                     ; A405 f63104
        ADDD   <camera_x                ; A408 d3d0  player's world x
        SUBD   #$0010                   ; A40A 830010
        STD    <tmp_52                  ; A40D dd52
        SUBD   <<-6,U                   ; A40F a35a
        BCC    loc_A418                 ; A411 2405
        COMA                            ; A413 43
        COMB                            ; A414 53
        ADDD   #$0001                   ; A415 c30001
loc_A418
        STD    <tmp_54                  ; A418 dd54
        LDD    <tmp_52                  ; A41A dc52
        SUBD   <<5,U                    ; A41C a345
        BCC    loc_A425                 ; A41E 2405
        COMA                            ; A420 43
        COMB                            ; A421 53
        ADDD   #$0001                   ; A422 c30001
loc_A425
        CMPD   <tmp_54                  ; A425 109354
        BLS    loc_A432                 ; A428 2308
        LDA    ,U                       ; A42A a6c4
        BEQ    open_door                ; A42C 2710
        LEAU   <<-$0B,U                 ; A42E 3355
        BRA    loc_A43A                 ; A430 2008
loc_A432
        LEAU   <<-$0B,U                 ; A432 3355
        LDA    ,U                       ; A434 a6c4
        BEQ    open_door                ; A436 2706
        LEAU   <<$0B,U                  ; A438 334b
loc_A43A
        LDA    ,U                       ; A43A a6c4
        BNE    loc_A443                 ; A43C 2605
open_door
        INC    ,U                       ; A43E 6cc4
        DEC    spawn_pending            ; A440 7a3066
loc_A443
        RTS                             ; A443 39

* ---- update_doors: state machine per door record (byte 0)
update_doors
        LDU    #spawner_records         ; A444 ce3050
        LDA    #$02                     ; A447 8602
        STA    <tmp_53                  ; A449 9753
loc_A44B
        LDY    #door_state_tbl          ; A44B 108ee465
        LDA    ,U                       ; A44F a6c4
        LSLA                            ; A451 48
        JSR    [A,Y]                    ; A452 adb6
        LEAU   <<$0B,U                  ; A454 334b
        DEC    <tmp_53                  ; A456 0a53
        BNE    loc_A44B                 ; A458 26f1
        RTS                             ; A45A 39

door_open
        LDY    #door_gfx_a_ptr_tbl      ; A45B 108ee4bc
        LDA    <stage_x2                ; A45F 96b9
        LDY    A,Y                      ; A461 10aea6
        JSR    draw_tile_rect           ; A464 bda560  draw the open-door tiles for this stage
        LDA    #$20                     ; A467 8620
        STA    <<2,U                    ; A469 a742
        INC    ,U                       ; A46B 6cc4

door_idle
        RTS                             ; A46D 39

door_wait_slot
        DEC    <<2,U                    ; A46E 6a42
        BNE    loc_A48E                 ; A470 261c
        JSR    find_free_enemy_slot     ; A472 bda545  no free enemy slot: retry next frame
        BCC    loc_A47A                 ; A475 2403
        INC    <<2,U                    ; A477 6c42
        RTS                             ; A479 39
loc_A47A
        STX    <<9,U                    ; A47A af49
        LDD    #$2080                   ; A47C cc2080
        STD    <<-8,X                   ; A47F ed18
        LDD    #$0107                   ; A481 cc0107
        STD    <<-$10,X                 ; A484 ed10
        BSR    place_at_door            ; A486 8d71
        LDA    #$40                     ; A488 8640
        STA    <<2,U                    ; A48A a742
        INC    ,U                       ; A48C 6cc4
loc_A48E
        RTS                             ; A48E 39

door_blink
        LDX    <<9,U                    ; A48F ae49
        DEC    <<2,U                    ; A491 6a42
        BEQ    door_release             ; A493 270d
        LDA    #$05                     ; A495 8605
        LDB    <frame_count_lo          ; A497 d620
        ANDB   #$08                     ; A499 c408
        BEQ    loc_A49F                 ; A49B 2702
        LDA    #$20                     ; A49D 8620
loc_A49F
        STA    <<-8,X                   ; A49F a718
        RTS                             ; A4A1 39
door_release
        PSHS   U,X                      ; A4A2 3450
        JSR    enemy_slot_reset         ; A4A4 bd75b6
        PULS   X,U                      ; A4A7 3550
        LDA    #$07                     ; A4A9 8607
        STA    <<-$0F,X                 ; A4AB a711  state 7: emerging
        BSR    place_at_door            ; A4AD 8d4a
        LDA    <difficulty              ; A4AF 967c  delay threshold shrinks with difficulty
        COMA                            ; A4B1 43
        ANDA   #$1F                     ; A4B2 841f
        LSRA                            ; A4B4 44
        LSRA                            ; A4B5 44
        LDB    #$FF                     ; A4B6 c6ff
        MUL                             ; A4B8 3d
        ADDD   #$000A                   ; A4B9 c3000a
        STD    <door_open_delay         ; A4BC dd58
        LDD    <stage_time_initial      ; A4BE dcc6  time elapsed in the round
        SUBD   <stage_timer             ; A4C0 9385
        CMPD   <door_open_delay         ; A4C2 109358
        BCS    door_emerge              ; A4C5 251b
        CLRA                            ; A4C7 4f
        LDB    pl_x                     ; A4C8 f63104
        ADDD   <camera_x                ; A4CB d3d0
        SUBD   #$0010                   ; A4CD 830010
        CMPD   <<5,U                    ; A4D0 10a345
        BHI    loc_A4D9                 ; A4D3 2204
        LDA    #$02                     ; A4D5 8602
        BRA    loc_A4DA                 ; A4D7 2001
loc_A4D9
        CLRA                            ; A4D9 4f
loc_A4DA
        STA    <<-3,X                   ; A4DA a71d  late in the round: jump out (direction 1 or 3) according to the player's side
        PSHS   U                        ; A4DC 3440
        INC    <<-3,X                   ; A4DE 6c1d
        PULS   U                        ; A4E0 3540
door_emerge
        LDA    <<-$0A,X                 ; A4E2 a616
        ADDA   #$0C                     ; A4E4 8b0c
        STA    <<-$0A,X                 ; A4E6 a716
        ADDA   #$10                     ; A4E8 8b10
        STA    <$16,X                   ; A4EA a78816
        LDA    <<-$0C,X                 ; A4ED a614
        STA    <$14,X                   ; A4EF a78814
        LDA    #$0A                     ; A4F2 860a
        STA    <<2,U                    ; A4F4 a742
        INC    ,U                       ; A4F6 6cc4
        RTS                             ; A4F8 39

* ---- place_at_door: actor position from the door record
place_at_door
        LDD    <<5,U                    ; A4F9 ec45
        SUBD   <camera_x                ; A4FB 93d0
        ADDD   #$0010                   ; A4FD c30010
        STB    <<-$0C,X                 ; A500 e714
        LDA    <<7,U                    ; A502 a647
        STA    <<-$0A,X                 ; A504 a716
        RTS                             ; A506 39

* ---- unreferenced copy of the facing code above; dead code
unused_face_player
        CLRA                            ; A507 4f
        LDB    pl_x                     ; A508 f63104
        ADDD   <camera_x                ; A50B d3d0
        SUBD   #$0010                   ; A50D 830010
        CMPD   <<5,U                    ; A510 10a345
        BHI    loc_A519                 ; A513 2204
        LDA    #$02                     ; A515 8602
        BRA    loc_A51A                 ; A517 2001
loc_A519
        CLRA                            ; A519 4f
loc_A51A
        STA    <<-3,X                   ; A51A a71d
        PSHS   U                        ; A51C 3440
        INC    <<-3,X                   ; A51E 6c1d
        PULS   U                        ; A520 3540
        RTS                             ; A522 39

door_close
        DEC    <<2,U                    ; A523 6a42
        BNE    loc_A53D                 ; A525 2616
        LDX    <<9,U                    ; A527 ae49
        CLR    <<-$0F,X                 ; A529 6f11  the enemy becomes active
        LDY    #door_gfx_b_ptr_tbl      ; A52B 108ee471
        LDA    <stage_x2                ; A52F 96b9
        LDY    A,Y                      ; A531 10aea6
        JSR    draw_tile_rect           ; A534 bda560  draw the closed-door tiles
        LDA    #$18                     ; A537 8618
        STA    <<2,U                    ; A539 a742
        INC    ,U                       ; A53B 6cc4
loc_A53D
        RTS                             ; A53D 39

door_cooldown
        DEC    <<2,U                    ; A53E 6a42
        BNE    loc_A544                 ; A540 2602
        CLR    ,U                       ; A542 6fc4
loc_A544
        RTS                             ; A544 39

* ---- find_free_enemy_slot: X = free slot, carry set if none
find_free_enemy_slot
        LDB    #$03                     ; A545 c603
        LDA    <boss_round              ; A547 9698
        CMPA   #$01                     ; A549 8101
        BEQ    loc_A54F                 ; A54B 2702
        LDB    #$05                     ; A54D c605
loc_A54F
        LDX    #enemy_ix                ; A54F 8e31b0
loc_A552
        LDA    <<-$10,X                 ; A552 a610
        BEQ    loc_A55E                 ; A554 2708
        LEAX   <$40,X                   ; A556 308840
        DECB                            ; A559 5a
        BNE    loc_A552                 ; A55A 26f6
        COMA                            ; A55C 43
        RTS                             ; A55D 39
loc_A55E
        CLRA                            ; A55E 4f
        RTS                             ; A55F 39

* ---- draw_tile_rect: copy rows of width +8 from Y to the address at +3 (U), going up one
* row each time, until a 0 byte
draw_tile_rect
        LDX    <<3,U                    ; A560 ae43
loc_A562
        LDA    <<8,U                    ; A562 a648
loc_A564
        LDB    ,Y+                      ; A564 e6a0
        STB    ,X+                      ; A566 e780
        DECA                            ; A568 4a
        BNE    loc_A564                 ; A569 26f9
        LDB    ,Y                       ; A56B e6a4
        BEQ    loc_A578                 ; A56D 2709
        LDA    <<8,U                    ; A56F a648
        ADDA   #$20                     ; A571 8b20
        NEGA                            ; A573 40
        LEAX   A,X                      ; A574 3086
        BRA    loc_A562                 ; A576 20ea
loc_A578
        RTS                             ; A578 39

* ---- update_time_warning: time warning banner of two sprites crossing the screen
update_time_warning
        LDA    hurry_active             ; A579 b63068
        BEQ    loc_A5B7                 ; A57C 2739
        LDX    #spr33C0_ix              ; A57E 8e33d0
        LDU    #time_warning_state_tbl  ; A581 cee507
        LDA    time_warning_step        ; A584 b63069
        LSLA                            ; A587 48
        JMP    [A,U]                    ; A588 6ed6

warning_init
        LDU    #time_warning_init_tbl   ; A58A cee50d
        LDA    #$02                     ; A58D 8602
        STA    <tmp_50                  ; A58F 9750
loc_A591
        LDD    ,U++                     ; A591 ecc1
        STA    <<-$10,X                 ; A593 a710
        STA    <<-$0C,X                 ; A595 a714
        STA    <<4,X                    ; A597 a704
        STB    <<-8,X                   ; A599 e718
        LDD    #$9080                   ; A59B cc9080
        STA    <<-$0A,X                 ; A59E a716
        STB    <<-7,X                   ; A5A0 e719
        LEAX   <$20,X                   ; A5A2 308820
        DEC    <tmp_50                  ; A5A5 0a50
        BNE    loc_A591                 ; A5A7 26e8
        LDA    <game_active             ; A5A9 961e
        BEQ    loc_A5B4                 ; A5AB 2707
        LDU    #time_warning_tune_tbl   ; A5AD cee511
        LDA    <stage_x2                ; A5B0 96b9
        JSR    [A,U]                    ; A5B2 add6  stage-dependent sound
loc_A5B4
        INC    time_warning_step        ; A5B4 7c3069
loc_A5B7
        RTS                             ; A5B7 39

warning_enter
        BSR    warning_scroll           ; A5B8 8d0c
        SUBA   #$A0                     ; A5BA 80a0  wait until it reaches the middle (x about $A0)
        ADDA   #$04                     ; A5BC 8b04
        CMPA   #$08                     ; A5BE 8108
        BHI    loc_A5C5                 ; A5C0 2203
        INC    time_warning_step        ; A5C2 7c3069
loc_A5C5
        RTS                             ; A5C5 39

* ---- warning_scroll: move the banner left by 1.5
warning_scroll
        LDD    <<4,X                    ; A5C6 ec04
        SUBD   #$0180                   ; A5C8 830180
        STD    <<4,X                    ; A5CB ed04
        STA    <<-$0C,X                 ; A5CD a714
        ADDA   #$10                     ; A5CF 8b10
        STA    <$14,X                   ; A5D1 a78814
        RTS                             ; A5D4 39

warning_leave
        BSR    warning_scroll           ; A5D5 8def
        CMPA   #$08                     ; A5D7 8108
        BHI    loc_A5E7                 ; A5D9 220c
        CLRA                            ; A5DB 4f
        STA    <<-$10,X                 ; A5DC a710
        STA    <$10,X                   ; A5DE a78810
        STA    hurry_active             ; A5E1 b73068
        STA    time_warning_step        ; A5E4 b73069
loc_A5E7
        RTS                             ; A5E7 39

* ---- draw_enemies_left: one icon ($4F) per 3 enemies plus a tile for the remainder
draw_enemies_left
        LDX    #vram_3E62               ; A5E8 8e3e62
        BSR    enemies_left_div3        ; A5EB 8d22
        STA    <tmp_50                  ; A5ED 9750
        LDB    <tmp_51                  ; A5EF d651
        BEQ    loc_A5FD                 ; A5F1 270a
        LDA    #$4F                     ; A5F3 864f
loc_A5F5
        STA    ,X                       ; A5F5 a784
        LEAX   <-$20,X                  ; A5F7 3088e0
        DECB                            ; A5FA 5a
        BNE    loc_A5F5                 ; A5FB 26f8
loc_A5FD
        LDU    #enemy_count_tile_tbl    ; A5FD cee51b
        LDA    <tmp_50                  ; A600 9650
        LDA    A,U                      ; A602 a6c6
        STA    ,X                       ; A604 a784
        LDA    #$10                     ; A606 8610
        STA    <-$20,X                  ; A608 a788e0
        STA    <-$40,X                  ; A60B a788c0
loc_A60E
        RTS                             ; A60E 39

enemies_left_div3
        CLR    <tmp_51                  ; A60F 0f51
        LDA    <enemies_left            ; A611 9687
loc_A613
        TSTA                            ; A613 4d
        BEQ    loc_A60E                 ; A614 27f8
        CMPA   #$03                     ; A616 8103
        BCS    loc_A60E                 ; A618 25f4
        INC    <tmp_51                  ; A61A 0c51
        SUBA   #$03                     ; A61C 8003
        BRA    loc_A613                 ; A61E 20f3
