* task_anim - starts at $65F2

* ---- Append task D (A = task number, B = argument) to the circular task queue
post_task
        LDY    <task_wr                 ; 65F2 109e12
        STD    ,Y++                     ; 65F5 eda1
        CMPY   #$2B7F                   ; 65F7 108c2b7f
        BLS    loc_6601                 ; 65FB 2304
        LDY    #task_queue              ; 65FD 108e2b40
loc_6601
        STY    <task_wr                 ; 6601 109f12
loc_6604
        RTS                             ; 6604 39

* ---- Post every 2-byte task from the list at X, ending at a high byte of $FF
post_task_list
        LDD    ,X++                     ; 6605 ec81
        CMPA   #$FF                     ; 6607 81ff
        BEQ    loc_6604                 ; 6609 27f9
        BSR    post_task                ; 660B 8de5
        BRA    post_task_list           ; 660D 20f6

* ---- X = object + $10. B = animation number from object byte +$0D, then set_anim_from_type
set_anim_from_state
        LDB    <<-3,X                   ; 660F e61d

* ---- A = animation set from the byte at X+4, B = animation number
set_anim_from_type
        LDA    <<4,X                    ; 6611 a604

* ---- A = animation set, B = animation: store the script pointer and apply the first frame
set_anim
        LSLA                            ; 6613 48
        LDU    #anim_set_tbl            ; 6614 cebd89  per-set animation tables
        LDU    A,U                      ; 6617 eec6
        CMPA   #$10                     ; 6619 8110  sets 8 and 9 are single sprites, sets below are 2 sprites, sets above are 4 sprites
        BEQ    start_anim_1sprite       ; 661B 2770
        CMPA   #$12                     ; 661D 8112
        BEQ    start_anim_1sprite       ; 661F 276c
        BHI    start_anim_4sprite       ; 6621 222b

* ---- U = animation set table, B = animation number (2-sprite objects)
start_anim_2sprite
        LSLB                            ; 6623 58
        LDD    B,U                      ; 6624 ecc5
        STD    <<-6,X                   ; 6626 ed1a
        CLR    <<-4,X                   ; 6628 6f1c

* ---- Per frame. Record: code, attribute, second code, delay; delay bit 7 = a new script pointer follows
step_anim_2sprite
        LDB    <<-4,X                   ; 662A e61c
        BNE    loc_664B                 ; 662C 261d
        LDY    <<-6,X                   ; 662E 10ae1a
        LDD    ,Y++                     ; 6631 eca1
        STA    <<-8,X                   ; 6633 a718
        STB    <<-7,X                   ; 6635 e719
        LDA    ,Y+                      ; 6637 a6a0
        STD    <$18,X                   ; 6639 ed8818  second sprite is the next object slot ($20 bytes on)
        LDB    ,Y+                      ; 663C e6a0
        BPL    loc_6645                 ; 663E 2a05
        LDY    ,Y++                     ; 6640 10aea1
        ANDB   #$7F                     ; 6643 c47f
loc_6645
        STB    <<-4,X                   ; 6645 e71c
        STY    <<-6,X                   ; 6647 10af1a
        RTS                             ; 664A 39
loc_664B
        DEC    <<-4,X                   ; 664B 6a1c
        RTS                             ; 664D 39
start_anim_4sprite
        LSLB                            ; 664E 58
        LDD    B,U                      ; 664F ecc5
        STD    <<-6,X                   ; 6651 ed1a
        CLR    <<-4,X                   ; 6653 6f1c

* ---- Per frame. Record: code, attribute, 3 more codes, delay; keeps the low nibble of the old attribute
step_anim_4sprite
        LDB    <<-4,X                   ; 6655 e61c
        BNE    loc_668A                 ; 6657 2631
        LDY    <<-6,X                   ; 6659 10ae1a
        LDD    ,Y++                     ; 665C eca1
        STA    <<-8,X                   ; 665E a718
        LDA    <<-7,X                   ; 6660 a619
        ANDA   #$0F                     ; 6662 840f
        STA    <<-7,X                   ; 6664 a719
        ANDB   #$F0                     ; 6666 c4f0
        ORB    <<-7,X                   ; 6668 ea19
        STB    <<-7,X                   ; 666A e719
        LDA    ,Y+                      ; 666C a6a0
        STD    <$18,X                   ; 666E ed8818
        LDA    ,Y+                      ; 6671 a6a0
        STD    <$38,X                   ; 6673 ed8838
        LDA    ,Y+                      ; 6676 a6a0
        STD    <$58,X                   ; 6678 ed8858
        LDB    ,Y+                      ; 667B e6a0
        BPL    loc_6684                 ; 667D 2a05
        LDY    ,Y++                     ; 667F 10aea1
        ANDB   #$7F                     ; 6682 c47f
loc_6684
        STB    <<-4,X                   ; 6684 e71c
        STY    <<-6,X                   ; 6686 10af1a
        RTS                             ; 6689 39
loc_668A
        DEC    <<-4,X                   ; 668A 6a1c
        RTS                             ; 668C 39

start_anim_1sprite
        LSLB                            ; 668D 58
        LDD    B,U                      ; 668E ecc5
        STD    <<-6,X                   ; 6690 ed1a
        CLR    <<-4,X                   ; 6692 6f1c

* ---- Per frame. Record: code, attribute, delay
step_anim_1sprite
        LDB    <<-4,X                   ; 6694 e61c
        BNE    loc_66B0                 ; 6696 2618
        LDY    <<-6,X                   ; 6698 10ae1a
        LDD    ,Y++                     ; 669B eca1
        STA    <<-8,X                   ; 669D a718
        STB    <<-7,X                   ; 669F e719
        LDB    ,Y+                      ; 66A1 e6a0
        BPL    loc_66AA                 ; 66A3 2a05
        LDY    ,Y++                     ; 66A5 10aea1
        ANDB   #$7F                     ; 66A8 c47f
loc_66AA
        STB    <<-4,X                   ; 66AA e71c
        STY    <<-6,X                   ; 66AC 10af1a
        RTS                             ; 66AF 39
loc_66B0
        DEC    <<-4,X                   ; 66B0 6a1c
        RTS                             ; 66B2 39

* ---- U = record (video address, ASCII text ending in '?'): draw with colour $80, tile = ASCII - $30
print_hidden_message
        LDX    ,U++                     ; 66B3 aec1
        LDB    #$80                     ; 66B5 c680
loc_66B7
        LDA    ,U+                      ; 66B7 a6c0
        CMPA   #$3F                     ; 66B9 813f
        BEQ    loc_66CA                 ; 66BB 270d
        SUBA   #$30                     ; 66BD 8030
        STA    ,X                       ; 66BF a784
        STB    >-$400,X                 ; 66C1 e789fc00
        LEAX   <-$20,X                  ; 66C5 3088e0
        BRA    loc_66B7                 ; 66C8 20ed
loc_66CA
        RTS                             ; 66CA 39
msg_this_software
        FDB    $3F0A                    ; 66CB
        FCC    /THIS@SOFTWARE@IS?/      ; 66CD  '@' is a space, '?' ends the string
msg_original_product
        FDB    $3F2C                    ; 66DE
        FCC    /AN@ORIGINAL@PRODUCT?/   ; 66E0
msg_of_konami
        FDB    $3E8E                    ; 66F4
        FCC    /OF@KONAMI?/             ; 66F6
