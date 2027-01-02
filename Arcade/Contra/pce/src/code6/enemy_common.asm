; CODE6: 아케이드 코드 D06D - D203 를 옮긴 것(원본: src/main/enemy_common.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 종류 $34 용 enemy_damage: 새 적 둘(종류 $3B, $3C)이 나온다.
enemy_damage_split:
        ; D06D LDY #death_split
        ldx #<(death_split)
        stx z:rY
        ldx #>(death_split)
        stx z:rY+1
        ; D071 BRA enemy_damage_y
        jmp far_s_enemy_damage_y

; 종류 $20 용 enemy_damage, 전용 소리.
enemy_damage_type20:
        ; D073 LDY #death_car
        ldx #<(death_car)
        stx z:rY
        ldx #>(death_car)
        stx z:rY+1
        ; D077 BRA enemy_damage_y
        jmp far_s_enemy_damage_y

; 죽음 소리, 죽음 기록의 첫 두 워드를 통해 불린다.
snd_die_28:
        ; D1E3 LDB #$28
        ldx #$28
        stx z:rB
        ; D1E5 JMP sound_request
        jmp far_s_sound_request

; 위와 같음.
snd_die_1f:
        ; D1F2 LDB #$1F
        ldx #$1F
        stx z:rB
        ; D1F4 JMP sound_request
        jmp far_s_sound_request

; 위와 같음.
snd_die_29b:
        ; D1F7 LDB #$29
        ldx #$29
        stx z:rB
        ; D1F9 JMP sound_request
        jmp far_s_sound_request

; 위와 같음, 보스의 부분들.
snd_die_22:
        ; D1FC LDB #$22
        ldx #$22
        stx z:rB
        ; D1FE JMP sound_request
        jmp far_s_sound_request

; 위와 같음, 보스의 부분들.
snd_die_23:
        ; D201 LDB #$23
        ldx #$23
        stx z:rB
        ; D203 JMP sound_request
        jmp far_s_sound_request
