* Kicker / Shao-lin's Road (Konami GX477) - program ROM, 6809 @ $6000-$FFFF
* Build: lwasm --raw -o kicker.bin main.asm   (or tools/build.py)

        SETDP  $2A
        INCLUDE "ram.inc"

        ORG    $6000

        INCLUDE "boot_main.asm"
        INCLUDE "irq_coins.asm"
        INCLUDE "attract.asm"
        INCLUDE "task_anim.asm"
        INCLUDE "game_flow.asm"
        INCLUDE "screen_tasks.asm"
        INCLUDE "player.asm"
        INCLUDE "sprites_timers.asm"
        INCLUDE "enemies.asm"
        INCLUDE "boss.asm"
        INCLUDE "doors_hud.asm"
        INCLUDE "boss_intro.asm"
        INCLUDE "sound_command.asm"
        INCLUDE "sound.asm"
        INCLUDE "stage_hazards.asm"
        INCLUDE "test_mode.asm"
        INCLUDE "selftest.asm"
        INCLUDE "data_tables.asm"
        INCLUDE "data_stage_maps.asm"
        INCLUDE "data_actors.asm"
        INCLUDE "data_sound.asm"
        INCLUDE "data_misc.asm"

        END
