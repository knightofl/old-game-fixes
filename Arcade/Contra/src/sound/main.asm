* 콘트라(Contra, Konami GX633, 1987, MAME 세트 contra) - 사운드 CPU (6809)
* tools/gen.py가 만든 파일이다. 고칠 때는 이 파일이 아니라 analysis/notes를 고친다

        SETDP  $60
        INCLUDE "ram.inc"

* sound: 고정 ROM
        ORG    $8000
        INCLUDE "driver.asm"
        INCLUDE "music_drums.asm"
        INCLUDE "music_voices.asm"
        INCLUDE "music_tunes_1.asm"
        INCLUDE "music_tunes_2.asm"
        INCLUDE "music_tunes_3.asm"
        INCLUDE "music_player.asm"
        INCLUDE "fx_01_to_3b_a.asm"
        INCLUDE "fx_01_to_3b_b.asm"
        INCLUDE "fx_triples_center.asm"
        INCLUDE "fx_triples_left.asm"
        INCLUDE "fx_triples_right.asm"
        INCLUDE "fx_07_to_0c.asm"
        INCLUDE "command_tables.asm"

        END
