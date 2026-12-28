; CODE2: translated from the arcade code b3:7275 - b3:7278

; Movement by angle and speed or fall (b0:4009)
end_npc_move:
        ; b3:7275 LBSR far_object_move
        jsr far_object_move
        ; b3:7278 RTS
        rts
