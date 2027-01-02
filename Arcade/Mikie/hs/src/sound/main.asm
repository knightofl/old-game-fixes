; Mikie: High School Graffiti (mikiehs, Konami GX469, 1984) 사운드 CPU 프로그램 - Z80, $0000-$1FFF
; 빌드: python3 -I hs/tools/build.py   (이름과 주석은 정적 분석에 따른 해석)

        INCLUDE "ram.inc"

        ORG    $0000

        INCLUDE "sound_main.asm"
        INCLUDE "sequencer.asm"
        INCLUDE "sound_data.asm"
        INCLUDE "sound_fx.asm"
        INCLUDE "sound_tables.asm"

        END
