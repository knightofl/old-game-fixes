* 콘트라(Contra, Konami GX633, 1987, MAME 세트 contra) - 메인 CPU (HD6309E, 6809 명령만 사용)
* tools/gen.py가 만든 파일이다. 고칠 때는 이 파일이 아니라 analysis/notes를 고친다

        SETDP  $10
        INCLUDE "ram.inc"

* bank0: 뱅크 창 $6000-$7FFF
        ORG    $6000
        INCLUDE "bank0.asm"
        INCLUDE "bank0_power_on.asm"
        INCLUDE "bank0_text_commands.asm"
        INCLUDE "bank0_start_and_lives.asm"
        INCLUDE "bank0_game_steps.asm"
        INCLUDE "bank0_aim_collision.asm"
        INCLUDE "bank0_hiscore_entry.asm"

* bank1: 뱅크 창 $6000-$7FFF
        ORG    $6000
        INCLUDE "bank1.asm"

* bank2: 뱅크 창 $6000-$7FFF
        ORG    $6000
        INCLUDE "bank2.asm"
        INCLUDE "bank2_service_texts.asm"

* bank3: 뱅크 창 $6000-$7FFF
        ORG    $6000
        INCLUDE "bank3.asm"

* bank4: 뱅크 창 $6000-$7FFF
        ORG    $6000
        INCLUDE "bank4.asm"

* bank5: 뱅크 창 $6000-$7FFF
        ORG    $6000
        INCLUDE "bank5.asm"

* bank6: 뱅크 창 $6000-$7FFF
        ORG    $6000
        INCLUDE "bank6_input_player.asm"
        INCLUDE "bank6_boss_jumper.asm"
        INCLUDE "bank6_boss_dropper.asm"
        INCLUDE "bank6_title_demo.asm"

* bank7: 뱅크 창 $6000-$7FFF
        ORG    $6000
        INCLUDE "bank7.asm"

* bank8: 뱅크 창 $6000-$7FFF
        ORG    $6000
        INCLUDE "bank8.asm"

* bank9: 뱅크 창 $6000-$7FFF
        ORG    $6000
        INCLUDE "bank9.asm"

* bankA: 뱅크 창 $6000-$7FFF
        ORG    $6000
        INCLUDE "bankA_player1_sprites.asm"
        INCLUDE "bankA_player2_sprites.asm"
        INCLUDE "bankA_foe_sprites.asm"
        INCLUDE "bankA_sprite_engine.asm"

* bankB: 뱅크 창 $6000-$7FFF
        ORG    $6000
        INCLUDE "bankB_enemy_anims.asm"
        INCLUDE "bankB_enemy_anims2.asm"
        INCLUDE "bankB_enemy_helpers.asm"
        INCLUDE "bankB_colors_and_shots.asm"

* fixed: 고정 ROM
        ORG    $8000
        INCLUDE "boot_and_flow.asm"
        INCLUDE "play_frame.asm"
        INCLUDE "player_control.asm"
        INCLUDE "player_shots.asm"
        INCLUDE "player_corridor.asm"
        INCLUDE "player_stage_end.asm"
        INCLUDE "enemy_shots.asm"
        INCLUDE "foot_enemies.asm"
        INCLUDE "foot_enemies2.asm"
        INCLUDE "foes_corridor.asm"
        INCLUDE "spawn.asm"
        INCLUDE "obj_script.asm"
        INCLUDE "stage_flow.asm"
        INCLUDE "map_draw.asm"
        INCLUDE "color_anim.asm"
        INCLUDE "enemy_common.asm"
        INCLUDE "enemy_types_1.asm"
        INCLUDE "enemy_types_2.asm"
        INCLUDE "enemy_types_3.asm"
        INCLUDE "enemy_types_4.asm"
        INCLUDE "data_stage.asm"
        INCLUDE "data_enemies_1.asm"
        INCLUDE "data_enemies_2.asm"
        INCLUDE "data_types_and_lists.asm"

        END
