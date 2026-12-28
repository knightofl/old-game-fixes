; Sound data. Songs and effects are the note data of the arcade sound ROM; only the voice pointers have become numbers.
; An event is a note (01-7F) or rest (00) with its length in ticks, or a command 80-89 for the track. Note names are before transposing:
; the transpose value of the voice is added when the note is played.

        .segment "MUSIC0"             ; seen at $6000

; Command 01, track 0
T_01_0:
        .byte $86,$00           ; transpose by 0 more
        .byte $88,$FA           ; gate time, value 250
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $85,$C8           ; level 200
        .byte $33,$24           ; note D4, 36 ticks
        .byte $35,$3C           ; note E4, 60 ticks
        .byte $36,$24           ; note F4, 36 ticks
        .byte $38,$3C           ; note G4, 60 ticks
        .byte $33,$24           ; note D4, 36 ticks
        .byte $35,$3C           ; note E4, 60 ticks
        .byte $36,$24           ; note F4, 36 ticks
        .byte $38,$3C           ; note G4, 60 ticks
        .byte $33,$24           ; note D4, 36 ticks
        .byte $35,$3C           ; note E4, 60 ticks
        .byte $36,$24           ; note F4, 36 ticks
        .byte $38,$3C           ; note G4, 60 ticks
        .byte $85,$D2           ; level 210
        .byte $2F,$08           ; note A#3, 8 ticks
        .byte $33,$08           ; note D4, 8 ticks
        .byte $36,$08           ; note F4, 8 ticks
        .byte $3B,$08           ; note A#4, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3B,$08           ; note A#4, 8 ticks
        .byte $2F,$08           ; note A#3, 8 ticks
        .byte $31,$08           ; note C4, 8 ticks
        .byte $33,$08           ; note D4, 8 ticks
        .byte $36,$08           ; note F4, 8 ticks
        .byte $3B,$08           ; note A#4, 8 ticks
        .byte $32,$08           ; note C#4, 8 ticks
        .byte $35,$08           ; note E4, 8 ticks
        .byte $3A,$08           ; note A4, 8 ticks
        .byte $3E,$08           ; note C#5, 8 ticks
        .byte $41,$08           ; note E5, 8 ticks
        .byte $3F,$08           ; note D5, 8 ticks
        .byte $3A,$08           ; note A4, 8 ticks
        .byte $84,$00           ; voice 0
        .byte $85,$DC           ; level 220
        .byte $00,$18           ; rest, 24 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$30           ; note D5, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $41,$12           ; note E5, 18 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $41,$30           ; note E5, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $42,$12           ; note F5, 18 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $42,$30           ; note F5, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $44,$18           ; note G5, 24 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $44,$24           ; note G5, 36 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $47,$30           ; note A#5, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $47,$0C           ; note A#5, 12 ticks
        .byte $46,$30           ; note A5, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $44,$90           ; note G5, 144 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$30           ; note D5, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $41,$12           ; note E5, 18 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $41,$30           ; note E5, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $42,$12           ; note F5, 18 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $42,$30           ; note F5, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $44,$18           ; note G5, 24 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $44,$24           ; note G5, 36 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $47,$30           ; note A#5, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $47,$0C           ; note A#5, 12 ticks
        .byte $46,$30           ; note A5, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $44,$30           ; note G5, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $47,$0C           ; note A#5, 12 ticks
        .byte $49,$6C           ; note C6, 108 ticks
        .byte $3F,$24           ; note D5, 36 ticks
        .byte $41,$24           ; note E5, 36 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $42,$54           ; note F5, 84 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $3F,$24           ; note D5, 36 ticks
        .byte $41,$24           ; note E5, 36 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $42,$3C           ; note F5, 60 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $3F,$24           ; note D5, 36 ticks
        .byte $41,$24           ; note E5, 36 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $42,$3C           ; note F5, 60 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $44,$CC           ; note G5, 204 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 01, track 1
T_01_1:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$F0           ; level 240
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $26,$18           ; note C#3, 24 ticks
        .byte $26,$0C           ; note C#3, 12 ticks
        .byte $26,$0C           ; note C#3, 12 ticks
        .byte $26,$0C           ; note C#3, 12 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $28,$0C           ; note D#3, 12 ticks
        .byte $28,$0C           ; note D#3, 12 ticks
        .byte $28,$0C           ; note D#3, 12 ticks
        .byte $28,$0C           ; note D#3, 12 ticks
        .byte $28,$0C           ; note D#3, 12 ticks
        .byte $28,$0C           ; note D#3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $25,$18           ; note C3, 24 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $20,$24           ; note G2, 36 ticks
        .byte $22,$30           ; note A2, 48 ticks
        .byte $23,$18           ; note A#2, 24 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $20,$24           ; note G2, 36 ticks
        .byte $22,$30           ; note A2, 48 ticks
        .byte $27,$18           ; note D3, 24 ticks
        .byte $1E,$18           ; note F2, 24 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $20,$24           ; note G2, 36 ticks
        .byte $22,$30           ; note A2, 48 ticks
        .byte $23,$18           ; note A#2, 24 ticks
        .byte $2F,$0C           ; note A#3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $25,$18           ; note C3, 24 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 01, track 2
T_01_2:
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $00,$18           ; rest, 24 ticks
        .byte $84,$02           ; voice 2
        .byte $85,$D2           ; level 210
        .byte $86,$0C           ; transpose by 12 more
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $2C,$18           ; note G3, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $2C,$18           ; note G3, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $2C,$18           ; note G3, 24 ticks
        .byte $2A,$48           ; note F3, 72 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2E,$3C           ; note A3, 60 ticks
        .byte $86,$00           ; transpose by 0 more
        .byte $84,$03           ; voice 3
        .byte $85,$BE           ; level 190
        .byte $00,$30           ; rest, 48 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2F,$0C           ; note A#3, 12 ticks
        .byte $2F,$0C           ; note A#3, 12 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2F,$0C           ; note A#3, 12 ticks
        .byte $2F,$0C           ; note A#3, 12 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2F,$0C           ; note A#3, 12 ticks
        .byte $31,$6C           ; note C4, 108 ticks
        .byte $84,$04           ; voice 4
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$CD           ; level 205
        .byte $27,$24           ; note D3, 36 ticks
        .byte $29,$30           ; note E3, 48 ticks
        .byte $2A,$24           ; note F3, 36 ticks
        .byte $86,$0C           ; transpose by 12 more
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $86,$F4           ; transpose by -12 more
        .byte $27,$24           ; note D3, 36 ticks
        .byte $29,$30           ; note E3, 48 ticks
        .byte $2A,$24           ; note F3, 36 ticks
        .byte $86,$0C           ; transpose by 12 more
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $86,$F4           ; transpose by -12 more
        .byte $27,$24           ; note D3, 36 ticks
        .byte $29,$30           ; note E3, 48 ticks
        .byte $2A,$24           ; note F3, 36 ticks
        .byte $86,$0C           ; transpose by 12 more
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $84,$02           ; voice 2
        .byte $85,$C8           ; level 200
        .byte $86,$0C           ; transpose by 12 more
        .byte $2C,$CC           ; note G3, 204 ticks
        .byte $86,$F4           ; transpose by -12 more
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 01, track 3
T_01_3:
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $00,$0C           ; rest, 12 ticks
        .byte $86,$0C           ; transpose by 12 more
        .byte $84,$02           ; voice 2
        .byte $85,$D2           ; level 210
        .byte $23,$18           ; note A#2, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $25,$24           ; note C3, 36 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $27,$18           ; note D3, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $29,$24           ; note E3, 36 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $23,$18           ; note A#2, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $25,$24           ; note C3, 36 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $27,$18           ; note D3, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $29,$24           ; note E3, 36 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $23,$18           ; note A#2, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $25,$24           ; note C3, 36 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $27,$18           ; note D3, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $29,$24           ; note E3, 36 ticks
        .byte $27,$54           ; note D3, 84 ticks
        .byte $29,$3C           ; note E3, 60 ticks
        .byte $84,$03           ; voice 3
        .byte $85,$BE           ; level 190
        .byte $86,$00           ; transpose by 0 more
        .byte $00,$30           ; rest, 48 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2C,$6C           ; note G3, 108 ticks
        .byte $84,$04           ; voice 4
        .byte $85,$CD           ; level 205
        .byte $86,$00           ; transpose by 0 more
        .byte $2F,$24           ; note A#3, 36 ticks
        .byte $25,$30           ; note C3, 48 ticks
        .byte $27,$24           ; note D3, 36 ticks
        .byte $86,$0C           ; transpose by 12 more
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $86,$F4           ; transpose by -12 more
        .byte $2F,$24           ; note A#3, 36 ticks
        .byte $25,$30           ; note C3, 48 ticks
        .byte $27,$24           ; note D3, 36 ticks
        .byte $86,$0C           ; transpose by 12 more
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $86,$F4           ; transpose by -12 more
        .byte $2F,$24           ; note A#3, 36 ticks
        .byte $25,$30           ; note C3, 48 ticks
        .byte $27,$24           ; note D3, 36 ticks
        .byte $86,$0C           ; transpose by 12 more
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $2F,$0C           ; note A#3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $84,$02           ; voice 2
        .byte $85,$C8           ; level 200
        .byte $86,$0C           ; transpose by 12 more
        .byte $27,$CC           ; note D3, 204 ticks
        .byte $86,$F4           ; transpose by -12 more
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 01, track 4
T_01_4:
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $84,$02           ; voice 2
        .byte $85,$D2           ; level 210
        .byte $86,$0C           ; transpose by 12 more
        .byte $1E,$24           ; note F2, 36 ticks
        .byte $20,$3C           ; note G2, 60 ticks
        .byte $23,$24           ; note A#2, 36 ticks
        .byte $25,$3C           ; note C3, 60 ticks
        .byte $1E,$24           ; note F2, 36 ticks
        .byte $20,$3C           ; note G2, 60 ticks
        .byte $23,$24           ; note A#2, 36 ticks
        .byte $25,$30           ; note C3, 48 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $1E,$24           ; note F2, 36 ticks
        .byte $20,$3C           ; note G2, 60 ticks
        .byte $23,$24           ; note A#2, 36 ticks
        .byte $25,$3C           ; note C3, 60 ticks
        .byte $23,$54           ; note A#2, 84 ticks
        .byte $26,$3C           ; note C#3, 60 ticks
        .byte $84,$00           ; voice 0
        .byte $86,$F4           ; transpose by -12 more
        .byte $85,$D2           ; level 210
        .byte $88,$FA           ; gate time, value 250
        .byte $00,$30           ; rest, 48 ticks
        .byte $33,$60           ; note D4, 96 ticks
        .byte $35,$60           ; note E4, 96 ticks
        .byte $36,$60           ; note F4, 96 ticks
        .byte $38,$60           ; note G4, 96 ticks
        .byte $3B,$60           ; note A#4, 96 ticks
        .byte $3D,$60           ; note C5, 96 ticks
        .byte $3F,$60           ; note D5, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $33,$60           ; note D4, 96 ticks
        .byte $35,$60           ; note E4, 96 ticks
        .byte $36,$60           ; note F4, 96 ticks
        .byte $38,$60           ; note G4, 96 ticks
        .byte $3B,$60           ; note A#4, 96 ticks
        .byte $3D,$60           ; note C5, 96 ticks
        .byte $3F,$54           ; note D5, 84 ticks
        .byte $42,$6C           ; note F5, 108 ticks
        .byte $84,$04           ; voice 4
        .byte $85,$D2           ; level 210
        .byte $88,$C8           ; gate time, value 200
        .byte $86,$00           ; transpose by 0 more
        .byte $1E,$24           ; note F2, 36 ticks
        .byte $20,$30           ; note G2, 48 ticks
        .byte $22,$24           ; note A2, 36 ticks
        .byte $86,$0C           ; transpose by 12 more
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $86,$00           ; transpose by 0 more
        .byte $1E,$24           ; note F2, 36 ticks
        .byte $20,$30           ; note G2, 48 ticks
        .byte $22,$24           ; note A2, 36 ticks
        .byte $86,$0C           ; transpose by 12 more
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $86,$00           ; transpose by 0 more
        .byte $1E,$24           ; note F2, 36 ticks
        .byte $20,$30           ; note G2, 48 ticks
        .byte $22,$24           ; note A2, 36 ticks
        .byte $86,$0C           ; transpose by 12 more
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$02           ; voice 2
        .byte $85,$C8           ; level 200
        .byte $86,$0C           ; transpose by 12 more
        .byte $25,$CC           ; note C3, 204 ticks
        .byte $86,$00           ; transpose by 0 more
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 01, track 5
T_01_5:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$E6           ; level 230
        .byte $00,$30           ; rest, 48 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $81               ; mark B: loop B starts here
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $83,$03           ; back to mark B, 3 passes in all
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $81               ; mark B: loop B starts here
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $83,$03           ; back to mark B, 3 passes in all
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $81               ; mark B: loop B starts here
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $83,$03           ; back to mark B, 3 passes in all
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $81               ; mark B: loop B starts here
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $83,$03           ; back to mark B, 3 passes in all
        .byte $84,$05           ; voice 5
        .byte $85,$E6           ; level 230
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $00,$18           ; rest, 24 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $81               ; mark B: loop B starts here
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $83,$03           ; back to mark B, 3 passes in all
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $83,$03           ; back to mark B, 3 passes in all
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$D2           ; level 210
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$E6           ; level 230
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 01, track 6
T_01_6:
        .byte $85,$E6           ; level 230
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$24           ; rest, 36 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$24           ; rest, 36 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 09, track 0
T_09_0:
        .byte $00,$60           ; rest, 96 ticks
        .byte $86,$00           ; transpose by 0 more
        .byte $80               ; mark A: loop A starts here
        .byte $84,$11           ; voice 17
        .byte $85,$BE           ; level 190
        .byte $89,$FA           ; velocity 250
        .byte $81               ; mark B: loop B starts here
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $31,$24           ; note C4, 36 ticks
        .byte $30,$18           ; note B3, 24 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $33,$24           ; note D4, 36 ticks
        .byte $35,$18           ; note E4, 24 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $31,$24           ; note C4, 36 ticks
        .byte $30,$18           ; note B3, 24 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $32,$0C           ; note C#4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $34,$0C           ; note D#4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $31,$24           ; note C4, 36 ticks
        .byte $30,$18           ; note B3, 24 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $33,$24           ; note D4, 36 ticks
        .byte $35,$18           ; note E4, 24 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $31,$24           ; note C4, 36 ticks
        .byte $30,$18           ; note B3, 24 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2F,$0C           ; note A#3, 12 ticks
        .byte $2F,$0C           ; note A#3, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $89,$78           ; velocity 120
        .byte $84,$00           ; voice 0
        .byte $85,$C8           ; level 200
        .byte $88,$FF           ; gate time, value 255
        .byte $38,$C0           ; note G4, 192 ticks
        .byte $3B,$C0           ; note A#4, 192 ticks
        .byte $39,$C0           ; note G#4, 192 ticks
        .byte $38,$60           ; note G4, 96 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $38,$30           ; note G4, 48 ticks
        .byte $3A,$C0           ; note A4, 192 ticks
        .byte $3C,$C0           ; note B4, 192 ticks
        .byte $3A,$C0           ; note A4, 192 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $3C,$30           ; note B4, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3F,$3C           ; note D5, 60 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 09, track 1
T_09_1:
        .byte $86,$00           ; transpose by 0 more
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $84,$0A           ; voice 10
        .byte $85,$C8           ; level 200
        .byte $88,$E6           ; gate time, value 230
        .byte $81               ; mark B: loop B starts here
        .byte $00,$60           ; rest, 96 ticks
        .byte $83,$08           ; back to mark B, 8 passes in all
        .byte $38,$06           ; note G4, 6 ticks
        .byte $39,$06           ; note G#4, 6 ticks
        .byte $38,$B4           ; note G4, 180 ticks
        .byte $38,$C0           ; note G4, 192 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $39,$06           ; note G#4, 6 ticks
        .byte $38,$B4           ; note G4, 180 ticks
        .byte $38,$84           ; note G4, 132 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $84,$04           ; voice 4
        .byte $89,$B4           ; velocity 180
        .byte $85,$C8           ; level 200
        .byte $88,$C8           ; gate time, value 200
        .byte $00,$30           ; rest, 48 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $84,$0A           ; voice 10
        .byte $85,$CD           ; level 205
        .byte $88,$E6           ; gate time, value 230
        .byte $00,$60           ; rest, 96 ticks
        .byte $3A,$C0           ; note A4, 192 ticks
        .byte $3A,$C0           ; note A4, 192 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $39,$06           ; note G#4, 6 ticks
        .byte $3A,$B4           ; note A4, 180 ticks
        .byte $3A,$84           ; note A4, 132 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $84,$04           ; voice 4
        .byte $85,$C8           ; level 200
        .byte $88,$C8           ; gate time, value 200
        .byte $89,$B4           ; velocity 180
        .byte $00,$30           ; rest, 48 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $84,$00           ; voice 0
        .byte $89,$78           ; velocity 120
        .byte $85,$D2           ; level 210
        .byte $88,$FF           ; gate time, value 255
        .byte $34,$C0           ; note D#4, 192 ticks
        .byte $36,$C0           ; note F4, 192 ticks
        .byte $34,$C0           ; note D#4, 192 ticks
        .byte $33,$60           ; note D4, 96 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $33,$30           ; note D4, 48 ticks
        .byte $35,$C0           ; note E4, 192 ticks
        .byte $38,$C0           ; note G4, 192 ticks
        .byte $36,$C0           ; note F4, 192 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $39,$30           ; note G#4, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3C,$3C           ; note B4, 60 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 09, track 2
T_09_2:
        .byte $85,$C3           ; level 195
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $84,$10           ; voice 16
        .byte $85,$CD           ; level 205
        .byte $89,$C8           ; velocity 200
        .byte $81               ; mark B: loop B starts here
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $33,$24           ; note D4, 36 ticks
        .byte $33,$18           ; note D4, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $33,$24           ; note D4, 36 ticks
        .byte $33,$18           ; note D4, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $33,$24           ; note D4, 36 ticks
        .byte $33,$18           ; note D4, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $84,$15           ; voice 21
        .byte $88,$FF           ; gate time, value 255
        .byte $85,$BE           ; level 190
        .byte $2A,$60           ; note F3, 96 ticks
        .byte $2C,$60           ; note G3, 96 ticks
        .byte $2E,$60           ; note A3, 96 ticks
        .byte $30,$60           ; note B3, 96 ticks
        .byte $31,$60           ; note C4, 96 ticks
        .byte $33,$60           ; note D4, 96 ticks
        .byte $35,$60           ; note E4, 96 ticks
        .byte $84,$10           ; voice 16
        .byte $85,$CD           ; level 205
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3E,$0C           ; note C#5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $40,$0C           ; note D#5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $33,$24           ; note D4, 36 ticks
        .byte $33,$18           ; note D4, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $33,$24           ; note D4, 36 ticks
        .byte $33,$18           ; note D4, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $33,$24           ; note D4, 36 ticks
        .byte $33,$18           ; note D4, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $84,$15           ; voice 21
        .byte $88,$FF           ; gate time, value 255
        .byte $85,$BE           ; level 190
        .byte $2A,$60           ; note F3, 96 ticks
        .byte $2C,$60           ; note G3, 96 ticks
        .byte $2E,$60           ; note A3, 96 ticks
        .byte $30,$60           ; note B3, 96 ticks
        .byte $31,$60           ; note C4, 96 ticks
        .byte $33,$60           ; note D4, 96 ticks
        .byte $35,$60           ; note E4, 96 ticks
        .byte $84,$10           ; voice 16
        .byte $85,$00           ; level 0
        .byte $00,$48           ; rest, 72 ticks
        .byte $84,$11           ; voice 17
        .byte $89,$BE           ; velocity 190
        .byte $85,$DC           ; level 220
        .byte $86,$00           ; transpose by 0 more
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $36,$03           ; note F4, 3 ticks
        .byte $38,$5D           ; note G4, 93 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $34,$03           ; note D#4, 3 ticks
        .byte $35,$03           ; note E4, 3 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3B,$0C           ; note A#4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $40,$03           ; note D#5, 3 ticks
        .byte $41,$03           ; note E5, 3 ticks
        .byte $42,$12           ; note F5, 18 ticks
        .byte $40,$18           ; note D#5, 24 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $40,$06           ; note D#5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $34,$0C           ; note D#4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $36,$03           ; note F4, 3 ticks
        .byte $37,$03           ; note F#4, 3 ticks
        .byte $38,$2A           ; note G4, 42 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $34,$0C           ; note D#4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $39,$06           ; note G#4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $39,$06           ; note G#4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $40,$06           ; note D#5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $45,$04           ; note G#5, 4 ticks
        .byte $40,$04           ; note D#5, 4 ticks
        .byte $3D,$04           ; note C5, 4 ticks
        .byte $44,$04           ; note G5, 4 ticks
        .byte $40,$04           ; note D#5, 4 ticks
        .byte $3D,$04           ; note C5, 4 ticks
        .byte $45,$04           ; note G#5, 4 ticks
        .byte $40,$04           ; note D#5, 4 ticks
        .byte $3D,$04           ; note C5, 4 ticks
        .byte $44,$04           ; note G5, 4 ticks
        .byte $40,$04           ; note D#5, 4 ticks
        .byte $3D,$04           ; note C5, 4 ticks
        .byte $45,$04           ; note G#5, 4 ticks
        .byte $40,$04           ; note D#5, 4 ticks
        .byte $3D,$04           ; note C5, 4 ticks
        .byte $44,$04           ; note G5, 4 ticks
        .byte $40,$04           ; note D#5, 4 ticks
        .byte $3D,$04           ; note C5, 4 ticks
        .byte $45,$04           ; note G#5, 4 ticks
        .byte $40,$04           ; note D#5, 4 ticks
        .byte $3D,$04           ; note C5, 4 ticks
        .byte $44,$04           ; note G5, 4 ticks
        .byte $40,$04           ; note D#5, 4 ticks
        .byte $3D,$04           ; note C5, 4 ticks
        .byte $44,$04           ; note G5, 4 ticks
        .byte $42,$04           ; note F5, 4 ticks
        .byte $3F,$04           ; note D5, 4 ticks
        .byte $44,$04           ; note G5, 4 ticks
        .byte $42,$04           ; note F5, 4 ticks
        .byte $3F,$04           ; note D5, 4 ticks
        .byte $44,$04           ; note G5, 4 ticks
        .byte $42,$04           ; note F5, 4 ticks
        .byte $3F,$04           ; note D5, 4 ticks
        .byte $44,$04           ; note G5, 4 ticks
        .byte $42,$04           ; note F5, 4 ticks
        .byte $3F,$04           ; note D5, 4 ticks
        .byte $44,$04           ; note G5, 4 ticks
        .byte $42,$04           ; note F5, 4 ticks
        .byte $3F,$04           ; note D5, 4 ticks
        .byte $44,$04           ; note G5, 4 ticks
        .byte $42,$04           ; note F5, 4 ticks
        .byte $3F,$04           ; note D5, 4 ticks
        .byte $44,$04           ; note G5, 4 ticks
        .byte $42,$04           ; note F5, 4 ticks
        .byte $3F,$04           ; note D5, 4 ticks
        .byte $44,$04           ; note G5, 4 ticks
        .byte $42,$04           ; note F5, 4 ticks
        .byte $3F,$04           ; note D5, 4 ticks
        .byte $46,$03           ; note A5, 3 ticks
        .byte $47,$03           ; note A#5, 3 ticks
        .byte $48,$03           ; note B5, 3 ticks
        .byte $49,$3F           ; note C6, 63 ticks
        .byte $49,$0C           ; note C6, 12 ticks
        .byte $47,$0C           ; note A#5, 12 ticks
        .byte $46,$18           ; note A5, 24 ticks
        .byte $86,$0C           ; transpose by 12 more
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3C,$06           ; note B4, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3C,$48           ; note B4, 72 ticks
        .byte $38,$04           ; note G4, 4 ticks
        .byte $39,$04           ; note G#4, 4 ticks
        .byte $3A,$04           ; note A4, 4 ticks
        .byte $38,$60           ; note G4, 96 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $41,$18           ; note E5, 24 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $41,$18           ; note E5, 24 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $41,$18           ; note E5, 24 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $46,$06           ; note A5, 6 ticks
        .byte $44,$06           ; note G5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $44,$06           ; note G5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3C,$06           ; note B4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $39,$06           ; note G#4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $25,$06           ; note C3, 6 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 09, track 3
T_09_3:
        .byte $85,$C3           ; level 195
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $84,$10           ; voice 16
        .byte $85,$C3           ; level 195
        .byte $89,$C8           ; velocity 200
        .byte $81               ; mark B: loop B starts here
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $38,$24           ; note G4, 36 ticks
        .byte $36,$18           ; note F4, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $36,$24           ; note F4, 36 ticks
        .byte $38,$18           ; note G4, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $38,$24           ; note G4, 36 ticks
        .byte $36,$18           ; note F4, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $84,$15           ; voice 21
        .byte $88,$FF           ; gate time, value 255
        .byte $85,$BE           ; level 190
        .byte $2E,$60           ; note A3, 96 ticks
        .byte $30,$60           ; note B3, 96 ticks
        .byte $31,$60           ; note C4, 96 ticks
        .byte $33,$60           ; note D4, 96 ticks
        .byte $35,$60           ; note E4, 96 ticks
        .byte $36,$60           ; note F4, 96 ticks
        .byte $38,$60           ; note G4, 96 ticks
        .byte $84,$10           ; voice 16
        .byte $85,$C3           ; level 195
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $38,$24           ; note G4, 36 ticks
        .byte $36,$18           ; note F4, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $36,$24           ; note F4, 36 ticks
        .byte $38,$18           ; note G4, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $38,$24           ; note G4, 36 ticks
        .byte $36,$18           ; note F4, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $84,$15           ; voice 21
        .byte $88,$FF           ; gate time, value 255
        .byte $85,$BE           ; level 190
        .byte $2E,$60           ; note A3, 96 ticks
        .byte $30,$60           ; note B3, 96 ticks
        .byte $31,$60           ; note C4, 96 ticks
        .byte $33,$60           ; note D4, 96 ticks
        .byte $35,$60           ; note E4, 96 ticks
        .byte $36,$60           ; note F4, 96 ticks
        .byte $38,$60           ; note G4, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 09, track 4
T_09_4:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$E6           ; level 230
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $81               ; mark B: loop B starts here
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $26,$0C           ; note C#3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $28,$0C           ; note D#3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $26,$0C           ; note C#3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $28,$0C           ; note D#3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $85,$DC           ; level 220
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $1D,$30           ; note E2, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 09, track 5
T_09_5:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 09, track 6
T_09_6:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$E6           ; level 230
        .byte $00,$30           ; rest, 48 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $85,$D2           ; level 210
        .byte $80               ; mark A: loop A starts here
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$18           ; note A2, 24 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$D2           ; level 210
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$18           ; note A2, 24 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$D2           ; level 210
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$18           ; note A2, 24 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$D2           ; level 210
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$D2           ; level 210
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0D, track 0
T_0D_0:
        .byte $86,$0C           ; transpose by 12 more
        .byte $85,$C8           ; level 200
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $34,$0C           ; note D#4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $28,$0C           ; note D#3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $34,$0C           ; note D#4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $34,$0C           ; note D#4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $28,$0C           ; note D#3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $34,$0C           ; note D#4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$18           ; note D5, 24 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$3C           ; note B4, 60 ticks
        .byte $84,$11           ; voice 17
        .byte $85,$B4           ; level 180
        .byte $86,$00           ; transpose by 0 more
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $34,$0C           ; note D#4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $34,$0C           ; note D#4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $84,$1A           ; voice 26
        .byte $85,$C8           ; level 200
        .byte $86,$0C           ; transpose by 12 more
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0D, track 1
T_0D_1:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$BE           ; level 190
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $85,$C8           ; level 200
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $34,$0C           ; note D#4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $34,$0C           ; note D#4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $84,$1B           ; voice 27
        .byte $85,$D2           ; level 210
        .byte $86,$00           ; transpose by 0 more
        .byte $36,$18           ; note F4, 24 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $3A,$18           ; note A4, 24 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $36,$18           ; note F4, 24 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $3A,$18           ; note A4, 24 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3A,$24           ; note A4, 36 ticks
        .byte $41,$18           ; note E5, 24 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3A,$24           ; note A4, 36 ticks
        .byte $35,$18           ; note E4, 24 ticks
        .byte $36,$18           ; note F4, 24 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $3A,$18           ; note A4, 24 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $36,$18           ; note F4, 24 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $3A,$18           ; note A4, 24 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$1C           ; voice 28
        .byte $85,$D2           ; level 210
        .byte $86,$00           ; transpose by 0 more
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $34,$0C           ; note D#4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $34,$0C           ; note D#4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $84,$03           ; voice 3
        .byte $85,$BE           ; level 190
        .byte $00,$30           ; rest, 48 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0D, track 2
T_0D_2:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$C8           ; level 200
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $3A,$24           ; note A4, 36 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $3A,$24           ; note A4, 36 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3A,$60           ; note A4, 96 ticks
        .byte $35,$60           ; note E4, 96 ticks
        .byte $3A,$24           ; note A4, 36 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $3A,$24           ; note A4, 36 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3A,$60           ; note A4, 96 ticks
        .byte $41,$60           ; note E5, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $84,$00           ; voice 0
        .byte $85,$BE           ; level 190
        .byte $86,$00           ; transpose by 0 more
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $85,$D2           ; level 210
        .byte $3A,$60           ; note A4, 96 ticks
        .byte $39,$24           ; note G#4, 36 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $35,$60           ; note E4, 96 ticks
        .byte $3A,$24           ; note A4, 36 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $35,$60           ; note E4, 96 ticks
        .byte $3A,$24           ; note A4, 36 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $84,$1D           ; voice 29
        .byte $85,$C8           ; level 200
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $40,$0C           ; note D#5, 12 ticks
        .byte $41,$54           ; note E5, 84 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0D, track 3
T_0D_3:
        .byte $85,$C8           ; level 200
        .byte $86,$00           ; transpose by 0 more
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $35,$24           ; note E4, 36 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $35,$24           ; note E4, 36 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $35,$60           ; note E4, 96 ticks
        .byte $2E,$60           ; note A3, 96 ticks
        .byte $35,$24           ; note E4, 36 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $35,$24           ; note E4, 36 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $35,$60           ; note E4, 96 ticks
        .byte $2E,$60           ; note A3, 96 ticks
        .byte $84,$1B           ; voice 27
        .byte $85,$C8           ; level 200
        .byte $86,$00           ; transpose by 0 more
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $84,$00           ; voice 0
        .byte $85,$C8           ; level 200
        .byte $86,$00           ; transpose by 0 more
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $85,$C8           ; level 200
        .byte $34,$60           ; note D#4, 96 ticks
        .byte $33,$24           ; note D4, 36 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $2E,$60           ; note A3, 96 ticks
        .byte $34,$24           ; note D#4, 36 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $2E,$60           ; note A3, 96 ticks
        .byte $34,$24           ; note D#4, 36 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $84,$1D           ; voice 29
        .byte $85,$C8           ; level 200
        .byte $86,$00           ; transpose by 0 more
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0D, track 4
T_0D_4:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$DC           ; level 220
        .byte $00,$0C           ; rest, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $28,$0C           ; note D#3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $2A,$0C           ; note F3, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $34,$0C           ; note D#4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $39,$0C           ; note G#4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0D, track 5
T_0D_5:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0D, track 6
T_0D_6:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$E6           ; level 230
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $81               ; mark B: loop B starts here
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$18           ; note A2, 24 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $31,$18           ; note C4, 24 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$18           ; note A2, 24 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $31,$18           ; note C4, 24 ticks
        .byte $83,$07           ; back to mark B, 7 passes in all
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$18           ; note A2, 24 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $31,$18           ; note C4, 24 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$18           ; note A2, 24 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $00,$18           ; rest, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $00,$18           ; rest, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$18           ; note A2, 24 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $00,$18           ; rest, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$18           ; note A2, 24 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $00,$18           ; rest, 24 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $00,$0C           ; rest, 12 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $31,$18           ; note C4, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$C8           ; level 200
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $85,$E6           ; level 230
        .byte $00,$18           ; rest, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

        .segment "MUSIC1"             ; seen at $6000

; Command 07, track 0
T_07_0:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$F0           ; level 240
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$12           ; rest, 18 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $81               ; mark B: loop B starts here
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$12           ; rest, 18 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$12           ; rest, 18 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$12           ; rest, 18 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$12           ; rest, 18 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$12           ; rest, 18 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$12           ; rest, 18 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $23,$18           ; note A#2, 24 ticks
        .byte $25,$12           ; note C3, 18 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $25,$06           ; note C3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$12           ; note D3, 18 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $23,$18           ; note A#2, 24 ticks
        .byte $25,$12           ; note C3, 18 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $25,$06           ; note C3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$12           ; note D3, 18 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $23,$18           ; note A#2, 24 ticks
        .byte $25,$12           ; note C3, 18 ticks
        .byte $27,$66           ; note D3, 102 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $26,$06           ; note C#3, 6 ticks
        .byte $25,$06           ; note C3, 6 ticks
        .byte $23,$06           ; note A#2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $1F,$12           ; note F#2, 18 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 07, track 1
T_07_1:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $39,$08           ; note G#4, 8 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $84,$0F           ; voice 15
        .byte $85,$BE           ; level 190
        .byte $81               ; mark B: loop B starts here
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $39,$06           ; note G#4, 6 ticks
        .byte $39,$06           ; note G#4, 6 ticks
        .byte $39,$06           ; note G#4, 6 ticks
        .byte $39,$06           ; note G#4, 6 ticks
        .byte $39,$06           ; note G#4, 6 ticks
        .byte $39,$06           ; note G#4, 6 ticks
        .byte $39,$06           ; note G#4, 6 ticks
        .byte $39,$06           ; note G#4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2C,$04           ; note G3, 4 ticks
        .byte $2D,$04           ; note G#3, 4 ticks
        .byte $2E,$04           ; note A3, 4 ticks
        .byte $2F,$04           ; note A#3, 4 ticks
        .byte $30,$04           ; note B3, 4 ticks
        .byte $31,$04           ; note C4, 4 ticks
        .byte $32,$04           ; note C#4, 4 ticks
        .byte $33,$04           ; note D4, 4 ticks
        .byte $34,$04           ; note D#4, 4 ticks
        .byte $35,$04           ; note E4, 4 ticks
        .byte $36,$04           ; note F4, 4 ticks
        .byte $37,$04           ; note F#4, 4 ticks
        .byte $84,$10           ; voice 16
        .byte $85,$D2           ; level 210
        .byte $33,$18           ; note D4, 24 ticks
        .byte $35,$18           ; note E4, 24 ticks
        .byte $36,$18           ; note F4, 24 ticks
        .byte $38,$12           ; note G4, 18 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $3A,$12           ; note A4, 18 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $33,$18           ; note D4, 24 ticks
        .byte $35,$18           ; note E4, 24 ticks
        .byte $36,$18           ; note F4, 24 ticks
        .byte $38,$12           ; note G4, 18 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $3A,$12           ; note A4, 18 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $33,$18           ; note D4, 24 ticks
        .byte $35,$18           ; note E4, 24 ticks
        .byte $36,$18           ; note F4, 24 ticks
        .byte $38,$12           ; note G4, 18 ticks
        .byte $3A,$66           ; note A4, 102 ticks
        .byte $86,$0C           ; transpose by 12 more
        .byte $00,$06           ; rest, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $26,$06           ; note C#3, 6 ticks
        .byte $25,$06           ; note C3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $1F,$12           ; note F#2, 18 ticks
        .byte $86,$00           ; transpose by 0 more
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 07, track 2
T_07_2:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$C8           ; level 200
        .byte $88,$C8           ; gate time, value 200
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $84,$10           ; voice 16
        .byte $85,$C8           ; level 200
        .byte $86,$00           ; transpose by 0 more
        .byte $00,$48           ; rest, 72 ticks
        .byte $38,$01           ; note G4, 1 ticks
        .byte $37,$01           ; note F#4, 1 ticks
        .byte $36,$01           ; note F4, 1 ticks
        .byte $35,$01           ; note E4, 1 ticks
        .byte $34,$01           ; note D#4, 1 ticks
        .byte $33,$01           ; note D4, 1 ticks
        .byte $32,$01           ; note C#4, 1 ticks
        .byte $31,$01           ; note C4, 1 ticks
        .byte $30,$01           ; note B3, 1 ticks
        .byte $2F,$01           ; note A#3, 1 ticks
        .byte $2E,$01           ; note A3, 1 ticks
        .byte $2D,$01           ; note G#3, 1 ticks
        .byte $2C,$01           ; note G3, 1 ticks
        .byte $2B,$01           ; note F#3, 1 ticks
        .byte $2A,$01           ; note F3, 1 ticks
        .byte $29,$01           ; note E3, 1 ticks
        .byte $28,$01           ; note D#3, 1 ticks
        .byte $27,$01           ; note D3, 1 ticks
        .byte $26,$01           ; note C#3, 1 ticks
        .byte $25,$01           ; note C3, 1 ticks
        .byte $24,$01           ; note B2, 1 ticks
        .byte $23,$01           ; note A#2, 1 ticks
        .byte $22,$01           ; note A2, 1 ticks
        .byte $21,$01           ; note G#2, 1 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $84,$10           ; voice 16
        .byte $85,$C8           ; level 200
        .byte $81               ; mark B: loop B starts here
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $3B,$18           ; note A#4, 24 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $3B,$18           ; note A#4, 24 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $84,$11           ; voice 17
        .byte $85,$C8           ; level 200
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $37,$06           ; note F#4, 6 ticks
        .byte $37,$06           ; note F#4, 6 ticks
        .byte $37,$06           ; note F#4, 6 ticks
        .byte $37,$06           ; note F#4, 6 ticks
        .byte $37,$06           ; note F#4, 6 ticks
        .byte $37,$06           ; note F#4, 6 ticks
        .byte $37,$06           ; note F#4, 6 ticks
        .byte $37,$06           ; note F#4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $34,$06           ; note D#4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $2C,$04           ; note G3, 4 ticks
        .byte $2D,$04           ; note G#3, 4 ticks
        .byte $2E,$04           ; note A3, 4 ticks
        .byte $2F,$04           ; note A#3, 4 ticks
        .byte $30,$04           ; note B3, 4 ticks
        .byte $31,$04           ; note C4, 4 ticks
        .byte $32,$04           ; note C#4, 4 ticks
        .byte $33,$04           ; note D4, 4 ticks
        .byte $34,$04           ; note D#4, 4 ticks
        .byte $35,$04           ; note E4, 4 ticks
        .byte $36,$04           ; note F4, 4 ticks
        .byte $37,$04           ; note F#4, 4 ticks
        .byte $84,$10           ; voice 16
        .byte $85,$D2           ; level 210
        .byte $2F,$18           ; note A#3, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $33,$18           ; note D4, 24 ticks
        .byte $35,$12           ; note E4, 18 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$12           ; note F4, 18 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $2F,$18           ; note A#3, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $33,$18           ; note D4, 24 ticks
        .byte $35,$12           ; note E4, 18 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$12           ; note F4, 18 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $2F,$18           ; note A#3, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $33,$18           ; note D4, 24 ticks
        .byte $35,$12           ; note E4, 18 ticks
        .byte $36,$66           ; note F4, 102 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $26,$06           ; note C#3, 6 ticks
        .byte $25,$06           ; note C3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $1F,$12           ; note F#2, 18 ticks
        .byte $86,$00           ; transpose by 0 more
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 07, track 3
T_07_3:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$C8           ; level 200
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $81               ; mark B: loop B starts here
        .byte $00,$30           ; rest, 48 ticks
        .byte $84,$0E           ; voice 14
        .byte $85,$C8           ; level 200
        .byte $00,$18           ; rest, 24 ticks
        .byte $3F,$12           ; note D5, 18 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $36,$12           ; note F4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $3F,$12           ; note D5, 18 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $36,$12           ; note F4, 18 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $84,$12           ; voice 18
        .byte $85,$AA           ; level 170
        .byte $36,$30           ; note F4, 48 ticks
        .byte $35,$30           ; note E4, 48 ticks
        .byte $34,$30           ; note D#4, 48 ticks
        .byte $33,$30           ; note D4, 48 ticks
        .byte $38,$30           ; note G4, 48 ticks
        .byte $37,$30           ; note F#4, 48 ticks
        .byte $36,$30           ; note F4, 48 ticks
        .byte $37,$30           ; note F#4, 48 ticks
        .byte $38,$30           ; note G4, 48 ticks
        .byte $39,$30           ; note G#4, 48 ticks
        .byte $3A,$30           ; note A4, 48 ticks
        .byte $3B,$30           ; note A#4, 48 ticks
        .byte $3C,$30           ; note B4, 48 ticks
        .byte $3D,$30           ; note C5, 48 ticks
        .byte $32,$30           ; note C#4, 48 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $84,$10           ; voice 16
        .byte $85,$D2           ; level 210
        .byte $2A,$18           ; note F3, 24 ticks
        .byte $2C,$18           ; note G3, 24 ticks
        .byte $2E,$18           ; note A3, 24 ticks
        .byte $31,$12           ; note C4, 18 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $33,$12           ; note D4, 18 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $2A,$18           ; note F3, 24 ticks
        .byte $2C,$18           ; note G3, 24 ticks
        .byte $2E,$18           ; note A3, 24 ticks
        .byte $31,$12           ; note C4, 18 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $33,$12           ; note D4, 18 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $2A,$18           ; note F3, 24 ticks
        .byte $2C,$18           ; note G3, 24 ticks
        .byte $2E,$18           ; note A3, 24 ticks
        .byte $31,$12           ; note C4, 18 ticks
        .byte $33,$66           ; note D4, 102 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2A,$06           ; note F3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $26,$06           ; note C#3, 6 ticks
        .byte $25,$06           ; note C3, 6 ticks
        .byte $2F,$06           ; note A#3, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $1F,$12           ; note F#2, 18 ticks
        .byte $86,$00           ; transpose by 0 more
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 07, track 4
T_07_4:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $42,$08           ; note F5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $3D,$08           ; note C5, 8 ticks
        .byte $37,$08           ; note F#4, 8 ticks
        .byte $37,$08           ; note F#4, 8 ticks
        .byte $37,$08           ; note F#4, 8 ticks
        .byte $36,$08           ; note F4, 8 ticks
        .byte $36,$08           ; note F4, 8 ticks
        .byte $36,$08           ; note F4, 8 ticks
        .byte $31,$08           ; note C4, 8 ticks
        .byte $31,$08           ; note C4, 8 ticks
        .byte $31,$08           ; note C4, 8 ticks
        .byte $2B,$08           ; note F#3, 8 ticks
        .byte $2B,$08           ; note F#3, 8 ticks
        .byte $27,$08           ; note D3, 8 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $81               ; mark B: loop B starts here
        .byte $00,$30           ; rest, 48 ticks
        .byte $84,$02           ; voice 2
        .byte $85,$BE           ; level 190
        .byte $00,$18           ; rest, 24 ticks
        .byte $44,$12           ; note G5, 18 ticks
        .byte $44,$06           ; note G5, 6 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $36,$12           ; note F4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $44,$12           ; note G5, 18 ticks
        .byte $44,$06           ; note G5, 6 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $36,$12           ; note F4, 18 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $84,$12           ; voice 18
        .byte $85,$AA           ; level 170
        .byte $31,$30           ; note C4, 48 ticks
        .byte $30,$30           ; note B3, 48 ticks
        .byte $2F,$30           ; note A#3, 48 ticks
        .byte $2E,$30           ; note A3, 48 ticks
        .byte $33,$30           ; note D4, 48 ticks
        .byte $32,$30           ; note C#4, 48 ticks
        .byte $31,$30           ; note C4, 48 ticks
        .byte $30,$30           ; note B3, 48 ticks
        .byte $31,$30           ; note C4, 48 ticks
        .byte $32,$30           ; note C#4, 48 ticks
        .byte $33,$30           ; note D4, 48 ticks
        .byte $34,$30           ; note D#4, 48 ticks
        .byte $35,$30           ; note E4, 48 ticks
        .byte $36,$30           ; note F4, 48 ticks
        .byte $37,$30           ; note F#4, 48 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $84,$00           ; voice 0
        .byte $85,$AA           ; level 170
        .byte $3A,$C0           ; note A4, 192 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 07, track 5
T_07_5:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$DC           ; level 220
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3C,$06           ; note B4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $81               ; mark B: loop B starts here
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $83,$0F           ; back to mark B, 15 passes in all
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $84,$13           ; voice 19
        .byte $85,$E6           ; level 230
        .byte $38,$18           ; note G4, 24 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $35,$06           ; note E4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $35,$06           ; note E4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $84,$06           ; voice 6
        .byte $85,$C8           ; level 200
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $84,$07           ; voice 7
        .byte $85,$DC           ; level 220
        .byte $35,$06           ; note E4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 07, track 6
T_07_6:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$E6           ; level 230
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$12           ; rest, 18 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $84,$14           ; voice 20
        .byte $85,$C8           ; level 200
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $00,$0C           ; rest, 12 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$12           ; rest, 18 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $84,$14           ; voice 20
        .byte $85,$C8           ; level 200
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $84,$08           ; voice 8
        .byte $85,$E6           ; level 230
        .byte $80               ; mark A: loop A starts here
        .byte $81               ; mark B: loop B starts here
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$12           ; rest, 18 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$12           ; rest, 18 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$12           ; rest, 18 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$12           ; rest, 18 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$12           ; rest, 18 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$12           ; rest, 18 ticks
        .byte $1E,$06           ; note F2, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$12           ; note G2, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0A, track 0
T_0A_0:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $88,$E6           ; gate time, value 230
        .byte $1D,$C0           ; note E2, 192 ticks
        .byte $00,$C0           ; rest, 192 ticks
        .byte $85,$DC           ; level 220
        .byte $80               ; mark A: loop A starts here
        .byte $2E,$48           ; note A3, 72 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $29,$60           ; note E3, 96 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $29,$0C           ; note E3, 12 ticks
        .byte $27,$3C           ; note D3, 60 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $22,$6C           ; note A2, 108 ticks
        .byte $2E,$48           ; note A3, 72 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $2E,$60           ; note A3, 96 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $32,$0C           ; note C#4, 12 ticks
        .byte $33,$30           ; note D4, 48 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $2E,$6C           ; note A3, 108 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $46,$18           ; note A5, 24 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $46,$18           ; note A5, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $49,$0C           ; note C6, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $46,$18           ; note A5, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $49,$0C           ; note C6, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $84,$11           ; voice 17
        .byte $85,$D2           ; level 210
        .byte $86,$F4           ; transpose by -12 more
        .byte $00,$30           ; rest, 48 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3D,$18           ; note C5, 24 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3D,$12           ; note C5, 18 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $84,$17           ; voice 23
        .byte $85,$D2           ; level 210
        .byte $86,$F4           ; transpose by -12 more
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $33,$06           ; note D4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $3C,$06           ; note B4, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $3C,$06           ; note B4, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $3C,$06           ; note B4, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $3C,$06           ; note B4, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $3C,$06           ; note B4, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $84,$16           ; voice 22
        .byte $85,$DC           ; level 220
        .byte $86,$00           ; transpose by 0 more
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0A, track 1
T_0A_1:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $88,$E6           ; gate time, value 230
        .byte $00,$30           ; rest, 48 ticks
        .byte $21,$C0           ; note G#2, 192 ticks
        .byte $30,$90           ; note B3, 144 ticks
        .byte $85,$DC           ; level 220
        .byte $80               ; mark A: loop A starts here
        .byte $3A,$48           ; note A4, 72 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $35,$60           ; note E4, 96 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $33,$3C           ; note D4, 60 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $3A,$6C           ; note A4, 108 ticks
        .byte $3A,$48           ; note A4, 72 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3A,$60           ; note A4, 96 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3E,$0C           ; note C#5, 12 ticks
        .byte $3F,$30           ; note D5, 48 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3A,$6C           ; note A4, 108 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $41,$18           ; note E5, 24 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $41,$18           ; note E5, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $50,$0C           ; note G6, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $41,$18           ; note E5, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $50,$0C           ; note G6, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $85,$BE           ; level 190
        .byte $00,$30           ; rest, 48 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $41,$48           ; note E5, 72 ticks
        .byte $44,$18           ; note G5, 24 ticks
        .byte $41,$48           ; note E5, 72 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $41,$48           ; note E5, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $44,$12           ; note G5, 18 ticks
        .byte $41,$18           ; note E5, 24 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $48,$06           ; note B5, 6 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $46,$06           ; note A5, 6 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $44,$06           ; note G5, 6 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $00,$60           ; rest, 96 ticks
        .byte $84,$17           ; voice 23
        .byte $85,$D2           ; level 210
        .byte $86,$00           ; transpose by 0 more
        .byte $00,$60           ; rest, 96 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $33,$06           ; note D4, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $2C,$06           ; note G3, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $30,$06           ; note B3, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $33,$06           ; note D4, 6 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $00,$60           ; rest, 96 ticks
        .byte $84,$16           ; voice 22
        .byte $85,$DC           ; level 220
        .byte $86,$00           ; transpose by 0 more
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0A, track 2
T_0A_2:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $88,$E6           ; gate time, value 230
        .byte $00,$60           ; rest, 96 ticks
        .byte $27,$C0           ; note D3, 192 ticks
        .byte $33,$60           ; note D4, 96 ticks
        .byte $85,$DC           ; level 220
        .byte $80               ; mark A: loop A starts here
        .byte $35,$48           ; note E4, 72 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $30,$60           ; note B3, 96 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $2E,$3C           ; note A3, 60 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $29,$6C           ; note E3, 108 ticks
        .byte $35,$48           ; note E4, 72 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $35,$60           ; note E4, 96 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $37,$0C           ; note F#4, 12 ticks
        .byte $36,$30           ; note F4, 48 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $35,$6C           ; note E4, 108 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $3A,$18           ; note A4, 24 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $3A,$18           ; note A4, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $3A,$18           ; note A4, 24 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $85,$BE           ; level 190
        .byte $00,$30           ; rest, 48 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $3A,$48           ; note A4, 72 ticks
        .byte $3D,$18           ; note C5, 24 ticks
        .byte $3A,$48           ; note A4, 72 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3A,$48           ; note A4, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $3D,$12           ; note C5, 18 ticks
        .byte $3A,$18           ; note A4, 24 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $84,$17           ; voice 23
        .byte $85,$C8           ; level 200
        .byte $86,$00           ; transpose by 0 more
        .byte $81               ; mark B: loop B starts here
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $44,$06           ; note G5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $44,$06           ; note G5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $44,$06           ; note G5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $46,$06           ; note A5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $46,$06           ; note A5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $46,$06           ; note A5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $48,$06           ; note B5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $48,$06           ; note B5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $48,$06           ; note B5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $46,$06           ; note A5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $46,$06           ; note A5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $46,$06           ; note A5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $84,$16           ; voice 22
        .byte $85,$DC           ; level 220
        .byte $86,$00           ; transpose by 0 more
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0A, track 3
T_0A_3:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $88,$E6           ; gate time, value 230
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $2A,$E4           ; note F3, 228 ticks
        .byte $84,$04           ; voice 4
        .byte $85,$D2           ; level 210
        .byte $00,$0C           ; rest, 12 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $46,$54           ; note A5, 84 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $41,$60           ; note E5, 96 ticks
        .byte $46,$54           ; note A5, 84 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $41,$60           ; note E5, 96 ticks
        .byte $46,$54           ; note A5, 84 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $41,$24           ; note E5, 36 ticks
        .byte $42,$30           ; note F5, 48 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $46,$6C           ; note A5, 108 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $00,$60           ; rest, 96 ticks
        .byte $83,$04           ; back to mark B, 4 passes in all
        .byte $46,$C0           ; note A5, 192 ticks
        .byte $46,$C0           ; note A5, 192 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $00,$60           ; rest, 96 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $81               ; mark B: loop B starts here
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $84,$18           ; voice 24
        .byte $85,$E6           ; level 230
        .byte $86,$F4           ; transpose by -12 more
        .byte $36,$90           ; note F4, 144 ticks
        .byte $3D,$90           ; note C5, 144 ticks
        .byte $41,$60           ; note E5, 96 ticks
        .byte $84,$04           ; voice 4
        .byte $85,$D2           ; level 210
        .byte $86,$00           ; transpose by 0 more
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0A, track 4
T_0A_4:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $2D,$C0           ; note G#3, 192 ticks
        .byte $84,$0D           ; voice 13
        .byte $85,$F0           ; level 240
        .byte $86,$00           ; transpose by 0 more
        .byte $80               ; mark A: loop A starts here
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $00,$0C           ; rest, 12 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $20,$06           ; note G2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $25,$18           ; note C3, 24 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $25,$12           ; note C3, 18 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $25,$06           ; note C3, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $25,$06           ; note C3, 6 ticks
        .byte $24,$06           ; note B2, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $22,$12           ; note A2, 18 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $24,$06           ; note B2, 6 ticks
        .byte $24,$06           ; note B2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $24,$06           ; note B2, 6 ticks
        .byte $24,$06           ; note B2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $24,$06           ; note B2, 6 ticks
        .byte $24,$06           ; note B2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $24,$06           ; note B2, 6 ticks
        .byte $24,$06           ; note B2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $24,$06           ; note B2, 6 ticks
        .byte $24,$06           ; note B2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $24,$06           ; note B2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0A, track 5
T_0A_5:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$C8           ; level 200
        .byte $80               ; mark A: loop A starts here
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0A, track 6
T_0A_6:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$96           ; level 150
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $81               ; mark B: loop B starts here
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $83,$0F           ; back to mark B, 15 passes in all
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $85,$DC           ; level 220
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $83,$08           ; back to mark B, 8 passes in all
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $84,$19           ; voice 25
        .byte $85,$E6           ; level 230
        .byte $81               ; mark B: loop B starts here
        .byte $3D,$18           ; note C5, 24 ticks
        .byte $3D,$18           ; note C5, 24 ticks
        .byte $3D,$18           ; note C5, 24 ticks
        .byte $3D,$18           ; note C5, 24 ticks
        .byte $83,$08           ; back to mark B, 8 passes in all
        .byte $84,$07           ; voice 7
        .byte $85,$A0           ; level 160
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $85,$C8           ; level 200
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $31,$06           ; note C4, 6 ticks
        .byte $85,$96           ; level 150
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 03, track 0
T_03_0:
        .byte $86,$00           ; transpose by 0 more
        .byte $80               ; mark A: loop A starts here
        .byte $85,$DC           ; level 220
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $27,$01           ; note D3, 1 ticks
        .byte $28,$01           ; note D#3, 1 ticks
        .byte $29,$01           ; note E3, 1 ticks
        .byte $2A,$01           ; note F3, 1 ticks
        .byte $2B,$01           ; note F#3, 1 ticks
        .byte $2C,$01           ; note G3, 1 ticks
        .byte $2D,$01           ; note G#3, 1 ticks
        .byte $2E,$01           ; note A3, 1 ticks
        .byte $2F,$01           ; note A#3, 1 ticks
        .byte $30,$01           ; note B3, 1 ticks
        .byte $31,$01           ; note C4, 1 ticks
        .byte $32,$01           ; note C#4, 1 ticks
        .byte $33,$01           ; note D4, 1 ticks
        .byte $34,$01           ; note D#4, 1 ticks
        .byte $35,$01           ; note E4, 1 ticks
        .byte $36,$01           ; note F4, 1 ticks
        .byte $37,$01           ; note F#4, 1 ticks
        .byte $38,$01           ; note G4, 1 ticks
        .byte $39,$01           ; note G#4, 1 ticks
        .byte $3A,$01           ; note A4, 1 ticks
        .byte $3B,$01           ; note A#4, 1 ticks
        .byte $3C,$01           ; note B4, 1 ticks
        .byte $3D,$01           ; note C5, 1 ticks
        .byte $3E,$01           ; note C#5, 1 ticks
        .byte $3F,$01           ; note D5, 1 ticks
        .byte $40,$01           ; note D#5, 1 ticks
        .byte $41,$01           ; note E5, 1 ticks
        .byte $40,$01           ; note D#5, 1 ticks
        .byte $3F,$01           ; note D5, 1 ticks
        .byte $3E,$01           ; note C#5, 1 ticks
        .byte $3D,$01           ; note C5, 1 ticks
        .byte $3C,$01           ; note B4, 1 ticks
        .byte $3B,$01           ; note A#4, 1 ticks
        .byte $3A,$01           ; note A4, 1 ticks
        .byte $39,$01           ; note G#4, 1 ticks
        .byte $38,$01           ; note G4, 1 ticks
        .byte $37,$01           ; note F#4, 1 ticks
        .byte $36,$01           ; note F4, 1 ticks
        .byte $35,$01           ; note E4, 1 ticks
        .byte $34,$01           ; note D#4, 1 ticks
        .byte $33,$01           ; note D4, 1 ticks
        .byte $32,$01           ; note C#4, 1 ticks
        .byte $33,$01           ; note D4, 1 ticks
        .byte $34,$01           ; note D#4, 1 ticks
        .byte $35,$01           ; note E4, 1 ticks
        .byte $36,$01           ; note F4, 1 ticks
        .byte $37,$01           ; note F#4, 1 ticks
        .byte $38,$01           ; note G4, 1 ticks
        .byte $39,$01           ; note G#4, 1 ticks
        .byte $3A,$01           ; note A4, 1 ticks
        .byte $3B,$01           ; note A#4, 1 ticks
        .byte $3C,$01           ; note B4, 1 ticks
        .byte $3D,$01           ; note C5, 1 ticks
        .byte $3E,$01           ; note C#5, 1 ticks
        .byte $3F,$01           ; note D5, 1 ticks
        .byte $40,$01           ; note D#5, 1 ticks
        .byte $41,$01           ; note E5, 1 ticks
        .byte $42,$01           ; note F5, 1 ticks
        .byte $43,$01           ; note F#5, 1 ticks
        .byte $44,$01           ; note G5, 1 ticks
        .byte $45,$01           ; note G#5, 1 ticks
        .byte $46,$01           ; note A5, 1 ticks
        .byte $45,$01           ; note G#5, 1 ticks
        .byte $44,$01           ; note G5, 1 ticks
        .byte $43,$01           ; note F#5, 1 ticks
        .byte $42,$01           ; note F5, 1 ticks
        .byte $41,$01           ; note E5, 1 ticks
        .byte $40,$01           ; note D#5, 1 ticks
        .byte $3F,$01           ; note D5, 1 ticks
        .byte $3E,$01           ; note C#5, 1 ticks
        .byte $3D,$01           ; note C5, 1 ticks
        .byte $3C,$01           ; note B4, 1 ticks
        .byte $3B,$01           ; note A#4, 1 ticks
        .byte $3A,$01           ; note A4, 1 ticks
        .byte $39,$01           ; note G#4, 1 ticks
        .byte $38,$01           ; note G4, 1 ticks
        .byte $37,$01           ; note F#4, 1 ticks
        .byte $36,$01           ; note F4, 1 ticks
        .byte $35,$01           ; note E4, 1 ticks
        .byte $34,$01           ; note D#4, 1 ticks
        .byte $33,$01           ; note D4, 1 ticks
        .byte $32,$01           ; note C#4, 1 ticks
        .byte $31,$01           ; note C4, 1 ticks
        .byte $30,$01           ; note B3, 1 ticks
        .byte $2F,$01           ; note A#3, 1 ticks
        .byte $2E,$01           ; note A3, 1 ticks
        .byte $2D,$01           ; note G#3, 1 ticks
        .byte $2C,$01           ; note G3, 1 ticks
        .byte $2B,$01           ; note F#3, 1 ticks
        .byte $2A,$01           ; note F3, 1 ticks
        .byte $29,$01           ; note E3, 1 ticks
        .byte $28,$01           ; note D#3, 1 ticks
        .byte $27,$01           ; note D3, 1 ticks
        .byte $26,$01           ; note C#3, 1 ticks
        .byte $25,$01           ; note C3, 1 ticks
        .byte $24,$01           ; note B2, 1 ticks
        .byte $23,$01           ; note A#2, 1 ticks
        .byte $22,$01           ; note A2, 1 ticks
        .byte $21,$01           ; note G#2, 1 ticks
        .byte $20,$01           ; note G2, 1 ticks
        .byte $1F,$01           ; note F#2, 1 ticks
        .byte $1E,$01           ; note F2, 1 ticks
        .byte $1D,$01           ; note E2, 1 ticks
        .byte $1C,$01           ; note D#2, 1 ticks
        .byte $1B,$01           ; note D2, 1 ticks
        .byte $1C,$01           ; note D#2, 1 ticks
        .byte $1D,$01           ; note E2, 1 ticks
        .byte $1E,$01           ; note F2, 1 ticks
        .byte $1F,$01           ; note F#2, 1 ticks
        .byte $20,$01           ; note G2, 1 ticks
        .byte $21,$01           ; note G#2, 1 ticks
        .byte $22,$01           ; note A2, 1 ticks
        .byte $23,$01           ; note A#2, 1 ticks
        .byte $24,$01           ; note B2, 1 ticks
        .byte $25,$01           ; note C3, 1 ticks
        .byte $26,$01           ; note C#3, 1 ticks
        .byte $27,$01           ; note D3, 1 ticks
        .byte $26,$01           ; note C#3, 1 ticks
        .byte $25,$01           ; note C3, 1 ticks
        .byte $24,$01           ; note B2, 1 ticks
        .byte $23,$01           ; note A#2, 1 ticks
        .byte $22,$01           ; note A2, 1 ticks
        .byte $21,$01           ; note G#2, 1 ticks
        .byte $20,$01           ; note G2, 1 ticks
        .byte $21,$01           ; note G#2, 1 ticks
        .byte $22,$01           ; note A2, 1 ticks
        .byte $23,$01           ; note A#2, 1 ticks
        .byte $24,$01           ; note B2, 1 ticks
        .byte $25,$01           ; note C3, 1 ticks
        .byte $26,$01           ; note C#3, 1 ticks
        .byte $27,$01           ; note D3, 1 ticks
        .byte $28,$01           ; note D#3, 1 ticks
        .byte $29,$01           ; note E3, 1 ticks
        .byte $2A,$01           ; note F3, 1 ticks
        .byte $2B,$01           ; note F#3, 1 ticks
        .byte $2C,$01           ; note G3, 1 ticks
        .byte $2D,$01           ; note G#3, 1 ticks
        .byte $2E,$01           ; note A3, 1 ticks
        .byte $2F,$01           ; note A#3, 1 ticks
        .byte $30,$01           ; note B3, 1 ticks
        .byte $31,$01           ; note C4, 1 ticks
        .byte $32,$01           ; note C#4, 1 ticks
        .byte $33,$01           ; note D4, 1 ticks
        .byte $34,$01           ; note D#4, 1 ticks
        .byte $35,$01           ; note E4, 1 ticks
        .byte $36,$01           ; note F4, 1 ticks
        .byte $37,$01           ; note F#4, 1 ticks
        .byte $38,$01           ; note G4, 1 ticks
        .byte $39,$01           ; note G#4, 1 ticks
        .byte $3A,$01           ; note A4, 1 ticks
        .byte $3B,$01           ; note A#4, 1 ticks
        .byte $3C,$01           ; note B4, 1 ticks
        .byte $3D,$01           ; note C5, 1 ticks
        .byte $3E,$01           ; note C#5, 1 ticks
        .byte $3F,$01           ; note D5, 1 ticks
        .byte $40,$01           ; note D#5, 1 ticks
        .byte $41,$01           ; note E5, 1 ticks
        .byte $42,$01           ; note F5, 1 ticks
        .byte $43,$01           ; note F#5, 1 ticks
        .byte $44,$01           ; note G5, 1 ticks
        .byte $45,$01           ; note G#5, 1 ticks
        .byte $46,$01           ; note A5, 1 ticks
        .byte $47,$01           ; note A#5, 1 ticks
        .byte $48,$01           ; note B5, 1 ticks
        .byte $49,$01           ; note C6, 1 ticks
        .byte $48,$01           ; note B5, 1 ticks
        .byte $47,$01           ; note A#5, 1 ticks
        .byte $46,$01           ; note A5, 1 ticks
        .byte $45,$01           ; note G#5, 1 ticks
        .byte $44,$01           ; note G5, 1 ticks
        .byte $43,$01           ; note F#5, 1 ticks
        .byte $42,$01           ; note F5, 1 ticks
        .byte $41,$01           ; note E5, 1 ticks
        .byte $40,$01           ; note D#5, 1 ticks
        .byte $3F,$01           ; note D5, 1 ticks
        .byte $3E,$01           ; note C#5, 1 ticks
        .byte $3D,$01           ; note C5, 1 ticks
        .byte $3E,$01           ; note C#5, 1 ticks
        .byte $3F,$01           ; note D5, 1 ticks
        .byte $40,$01           ; note D#5, 1 ticks
        .byte $41,$01           ; note E5, 1 ticks
        .byte $41,$01           ; note E5, 1 ticks
        .byte $43,$01           ; note F#5, 1 ticks
        .byte $44,$01           ; note G5, 1 ticks
        .byte $45,$01           ; note G#5, 1 ticks
        .byte $46,$01           ; note A5, 1 ticks
        .byte $47,$01           ; note A#5, 1 ticks
        .byte $48,$01           ; note B5, 1 ticks
        .byte $49,$01           ; note C6, 1 ticks
        .byte $47,$01           ; note A#5, 1 ticks
        .byte $48,$01           ; note B5, 1 ticks
        .byte $49,$01           ; note C6, 1 ticks
        .byte $85,$C8           ; level 200
        .byte $81               ; mark B: loop B starts here
        .byte $20,$18           ; note G2, 24 ticks
        .byte $26,$18           ; note C#3, 24 ticks
        .byte $23,$18           ; note A#2, 24 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $26,$18           ; note C#3, 24 ticks
        .byte $23,$18           ; note A#2, 24 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $26,$18           ; note C#3, 24 ticks
        .byte $23,$18           ; note A#2, 24 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $2C,$18           ; note G3, 24 ticks
        .byte $2B,$18           ; note F#3, 24 ticks
        .byte $2A,$18           ; note F3, 24 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 03, track 1
T_03_1:
        .byte $85,$D2           ; level 210
        .byte $80               ; mark A: loop A starts here
        .byte $86,$0C           ; transpose by 12 more
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $86,$F4           ; transpose by -12 more
        .byte $81               ; mark B: loop B starts here
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 03, track 2
T_03_2:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $80               ; mark A: loop A starts here
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $44,$06           ; note G5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $44,$06           ; note G5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $44,$06           ; note G5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $44,$06           ; note G5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 03, track 3
T_03_3:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $80               ; mark A: loop A starts here
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $20,$18           ; note G2, 24 ticks
        .byte $26,$18           ; note C#3, 24 ticks
        .byte $23,$18           ; note A#2, 24 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $26,$18           ; note C#3, 24 ticks
        .byte $23,$18           ; note A#2, 24 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $26,$18           ; note C#3, 24 ticks
        .byte $23,$18           ; note A#2, 24 ticks
        .byte $29,$18           ; note E3, 24 ticks
        .byte $2F,$18           ; note A#3, 24 ticks
        .byte $2E,$18           ; note A3, 24 ticks
        .byte $2D,$18           ; note G#3, 24 ticks
        .byte $2C,$18           ; note G3, 24 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 03, track 4
T_03_4:
        .byte $86,$0C           ; transpose by 12 more
        .byte $85,$DC           ; level 220
        .byte $80               ; mark A: loop A starts here
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $1B,$06           ; note D2, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 03, track 5
T_03_5:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $80               ; mark A: loop A starts here
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $29,$06           ; note E3, 6 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $83,$02           ; back to mark B, 2 passes in all
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0E, track 0
T_0E_0:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $89,$B4           ; velocity 180
        .byte $88,$FF           ; gate time, value 255
        .byte $80               ; mark A: loop A starts here
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$12           ; note F4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$12           ; note G4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$12           ; note F4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$12           ; note G4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$12           ; note F4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$12           ; note G4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $36,$12           ; note F4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$12           ; note G4, 18 ticks
        .byte $36,$48           ; note F4, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $38,$12           ; note G4, 18 ticks
        .byte $3A,$60           ; note A4, 96 ticks
        .byte $38,$48           ; note G4, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $35,$12           ; note E4, 18 ticks
        .byte $36,$48           ; note F4, 72 ticks
        .byte $36,$18           ; note F4, 24 ticks
        .byte $36,$48           ; note F4, 72 ticks
        .byte $38,$18           ; note G4, 24 ticks
        .byte $3A,$48           ; note A4, 72 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3A,$60           ; note A4, 96 ticks
        .byte $3A,$30           ; note A4, 48 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $3E,$06           ; note C#5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $40,$06           ; note D#5, 6 ticks
        .byte $41,$06           ; note E5, 6 ticks
        .byte $42,$06           ; note F5, 6 ticks
        .byte $43,$06           ; note F#5, 6 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0E, track 1
T_0E_1:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $89,$B4           ; velocity 180
        .byte $88,$FF           ; gate time, value 255
        .byte $80               ; mark A: loop A starts here
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $33,$12           ; note D4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $35,$12           ; note E4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $33,$12           ; note D4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $35,$12           ; note E4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $33,$12           ; note D4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $35,$12           ; note E4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $33,$12           ; note D4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $35,$12           ; note E4, 18 ticks
        .byte $33,$48           ; note D4, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $35,$12           ; note E4, 18 ticks
        .byte $36,$60           ; note F4, 96 ticks
        .byte $35,$48           ; note E4, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $31,$12           ; note C4, 18 ticks
        .byte $33,$48           ; note D4, 72 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $33,$48           ; note D4, 72 ticks
        .byte $35,$18           ; note E4, 24 ticks
        .byte $36,$60           ; note F4, 96 ticks
        .byte $38,$60           ; note G4, 96 ticks
        .byte $37,$60           ; note F#4, 96 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0E, track 2
T_0E_2:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $89,$B4           ; velocity 180
        .byte $88,$FF           ; gate time, value 255
        .byte $80               ; mark A: loop A starts here
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2F,$12           ; note A#3, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $31,$12           ; note C4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2F,$12           ; note A#3, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $31,$12           ; note C4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2F,$12           ; note A#3, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $31,$12           ; note C4, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2F,$12           ; note A#3, 18 ticks
        .byte $00,$48           ; rest, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $31,$12           ; note C4, 18 ticks
        .byte $2F,$48           ; note A#3, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $31,$12           ; note C4, 18 ticks
        .byte $33,$60           ; note D4, 96 ticks
        .byte $31,$48           ; note C4, 72 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2C,$12           ; note G3, 18 ticks
        .byte $2E,$48           ; note A3, 72 ticks
        .byte $2E,$18           ; note A3, 24 ticks
        .byte $3B,$48           ; note A#4, 72 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $33,$60           ; note D4, 96 ticks
        .byte $33,$60           ; note D4, 96 ticks
        .byte $33,$60           ; note D4, 96 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0E, track 3
T_0E_3:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$C8           ; level 200
        .byte $80               ; mark A: loop A starts here
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $81               ; mark B: loop B starts here
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3C,$06           ; note B4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $3D,$06           ; note C5, 6 ticks
        .byte $3B,$06           ; note A#4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $83,$0C           ; back to mark B, 12 passes in all
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0E, track 4
T_0E_4:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$F0           ; level 240
        .byte $80               ; mark A: loop A starts here
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $23,$06           ; note A#2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $23,$06           ; note A#2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $23,$06           ; note A#2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $24,$06           ; note B2, 6 ticks
        .byte $23,$06           ; note A#2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$06           ; note A#2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$06           ; note A#2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$06           ; note A#2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$06           ; note A#2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$06           ; note A#2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$06           ; note A#2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$06           ; note A#2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $25,$06           ; note C3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$06           ; note C3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$06           ; note C3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$06           ; note C3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $25,$06           ; note C3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $23,$06           ; note A#2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$06           ; note A#2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $23,$06           ; note A#2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $23,$0C           ; note A#2, 12 ticks
        .byte $22,$06           ; note A2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$06           ; note G2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$06           ; note D3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $2E,$06           ; note A3, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $21,$06           ; note G#2, 6 ticks
        .byte $00,$06           ; rest, 6 ticks
        .byte $21,$0C           ; note G#2, 12 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 0E, track 5
T_0E_5:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$DC           ; level 220
        .byte $80               ; mark A: loop A starts here
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $82,$00           ; back to mark A, 0 passes in all
        .byte $87               ; end of the track

; Command 06, track 0
T_06_0:
        .byte $86,$F4           ; transpose by -12 more
        .byte $85,$D2           ; level 210
        .byte $31,$60           ; note C4, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$18           ; note A4, 24 ticks
        .byte $41,$18           ; note E5, 24 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $44,$18           ; note G5, 24 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3A,$18           ; note A4, 24 ticks
        .byte $41,$18           ; note E5, 24 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $48,$0C           ; note B5, 12 ticks
        .byte $82,$02           ; back to mark A, 2 passes in all
        .byte $49,$60           ; note C6, 96 ticks
        .byte $87               ; end of the track

; Command 06, track 1
T_06_1:
        .byte $86,$F4           ; transpose by -12 more
        .byte $85,$BE           ; level 190
        .byte $2E,$60           ; note A3, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $38,$60           ; note G4, 96 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $38,$60           ; note G4, 96 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $36,$18           ; note F4, 24 ticks
        .byte $3D,$18           ; note C5, 24 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $41,$18           ; note E5, 24 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $36,$18           ; note F4, 24 ticks
        .byte $3D,$18           ; note C5, 24 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $82,$02           ; back to mark A, 2 passes in all
        .byte $3A,$60           ; note A4, 96 ticks
        .byte $87               ; end of the track

; Command 06, track 2
T_06_2:
        .byte $86,$F4           ; transpose by -12 more
        .byte $85,$D2           ; level 210
        .byte $2A,$48           ; note F3, 72 ticks
        .byte $30,$18           ; note B3, 24 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $00,$60           ; rest, 96 ticks
        .byte $86,$0C           ; transpose by 12 more
        .byte $85,$BE           ; level 190
        .byte $00,$30           ; rest, 48 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $36,$06           ; note F4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $3C,$06           ; note B4, 6 ticks
        .byte $3D,$54           ; note C5, 84 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $3C,$24           ; note B4, 36 ticks
        .byte $3A,$24           ; note A4, 36 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $41,$30           ; note E5, 48 ticks
        .byte $42,$30           ; note F5, 48 ticks
        .byte $46,$24           ; note A5, 36 ticks
        .byte $44,$3C           ; note G5, 60 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3F,$0C           ; note D5, 12 ticks
        .byte $41,$0C           ; note E5, 12 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $3A,$18           ; note A4, 24 ticks
        .byte $41,$18           ; note E5, 24 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $44,$18           ; note G5, 24 ticks
        .byte $3D,$0C           ; note C5, 12 ticks
        .byte $3A,$18           ; note A4, 24 ticks
        .byte $41,$18           ; note E5, 24 ticks
        .byte $42,$0C           ; note F5, 12 ticks
        .byte $44,$0C           ; note G5, 12 ticks
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $48,$0C           ; note B5, 12 ticks
        .byte $86,$F4           ; transpose by -12 more
        .byte $82,$02           ; back to mark A, 2 passes in all
        .byte $86,$0C           ; transpose by 12 more
        .byte $41,$60           ; note E5, 96 ticks
        .byte $87               ; end of the track

; Command 06, track 3
T_06_3:
        .byte $86,$F4           ; transpose by -12 more
        .byte $85,$D2           ; level 210
        .byte $35,$18           ; note E4, 24 ticks
        .byte $38,$18           ; note G4, 24 ticks
        .byte $36,$18           ; note F4, 24 ticks
        .byte $33,$18           ; note D4, 24 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $00,$18           ; rest, 24 ticks
        .byte $2C,$18           ; note G3, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$18           ; note A3, 24 ticks
        .byte $30,$18           ; note B3, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $35,$18           ; note E4, 24 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $31,$24           ; note C4, 36 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2C,$54           ; note G3, 84 ticks
        .byte $00,$18           ; rest, 24 ticks
        .byte $2C,$18           ; note G3, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $2D,$0C           ; note G#3, 12 ticks
        .byte $2E,$18           ; note A3, 24 ticks
        .byte $30,$18           ; note B3, 24 ticks
        .byte $31,$18           ; note C4, 24 ticks
        .byte $35,$18           ; note E4, 24 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $31,$24           ; note C4, 36 ticks
        .byte $30,$0C           ; note B3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $2C,$54           ; note G3, 84 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $2E,$0C           ; note A3, 12 ticks
        .byte $31,$0C           ; note C4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $2C,$0C           ; note G3, 12 ticks
        .byte $3C,$0C           ; note B4, 12 ticks
        .byte $33,$18           ; note D4, 24 ticks
        .byte $3A,$18           ; note A4, 24 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $3D,$18           ; note C5, 24 ticks
        .byte $3A,$0C           ; note A4, 12 ticks
        .byte $33,$18           ; note D4, 24 ticks
        .byte $3A,$18           ; note A4, 24 ticks
        .byte $33,$0C           ; note D4, 12 ticks
        .byte $35,$0C           ; note E4, 12 ticks
        .byte $36,$0C           ; note F4, 12 ticks
        .byte $38,$0C           ; note G4, 12 ticks
        .byte $82,$02           ; back to mark A, 2 passes in all
        .byte $31,$60           ; note C4, 96 ticks
        .byte $87               ; end of the track

; Command 06, track 4
T_06_4:
        .byte $86,$F4           ; transpose by -12 more
        .byte $85,$D2           ; level 210
        .byte $20,$60           ; note G2, 96 ticks
        .byte $80               ; mark A: loop A starts here
        .byte $25,$48           ; note C3, 72 ticks
        .byte $19,$0C           ; note C2, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $22,$48           ; note A2, 72 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $1E,$48           ; note F2, 72 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $24,$18           ; note B2, 24 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $25,$48           ; note C3, 72 ticks
        .byte $19,$0C           ; note C2, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $22,$48           ; note A2, 72 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $1E,$48           ; note F2, 72 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $22,$18           ; note A2, 24 ticks
        .byte $24,$18           ; note B2, 24 ticks
        .byte $25,$18           ; note C3, 24 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$18           ; note F2, 24 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $1D,$0C           ; note E2, 12 ticks
        .byte $1D,$18           ; note E2, 24 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $27,$0C           ; note D3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $25,$0C           ; note C3, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $20,$18           ; note G2, 24 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $1E,$0C           ; note F2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $22,$0C           ; note A2, 12 ticks
        .byte $24,$0C           ; note B2, 12 ticks
        .byte $20,$0C           ; note G2, 12 ticks
        .byte $82,$02           ; back to mark A, 2 passes in all
        .byte $25,$60           ; note C3, 96 ticks
        .byte $87               ; end of the track

        .segment "SOUND"              ; seen at $4000

; Header of each song or effect, by command number; 0 = not in the HuCard
S_SONGS:
        .word 0                 ; 00
        .word H_01              ; 01
        .word H_02              ; 02
        .word H_03              ; 03
        .word H_04              ; 04
        .word 0                 ; 05
        .word H_06              ; 06
        .word H_07              ; 07
        .word 0                 ; 08
        .word H_09              ; 09
        .word H_0A              ; 0A
        .word 0                 ; 0B
        .word H_0C              ; 0C
        .word H_0D              ; 0D
        .word H_0E              ; 0E
        .word H_0F              ; 0F
        .word H_10              ; 10
        .word H_11              ; 11
        .word H_12              ; 12
        .word 0                 ; 13

; Period of the PSG for the notes -36 to 159: 3579545 / (32 x frequency). Low bytes
S_PERLO:
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$E4,$FF
        .byte $28,$5C,$9D,$E7,$3C,$9B,$02,$73,$EB,$6B,$F2,$80,$14,$AE,$4E,$F4
        .byte $9E,$4D,$01,$B9,$75,$35,$F9,$C0,$8A,$57,$27,$FA,$CF,$A7,$81,$5D
        .byte $3B,$1B,$FC,$E0,$C5,$AC,$94,$7D,$68,$53,$40,$2E,$1D,$0D,$FE,$F0
        .byte $E2,$D6,$CA,$BE,$B4,$AA,$A0,$97,$8F,$87,$7F,$78,$71,$6B,$65,$5F
        .byte $5A,$55,$50,$4C,$47,$43,$40,$3C,$39,$35,$32,$30,$2D,$2A,$28,$26
        .byte $24,$22,$20,$1E,$1C,$1B,$19,$18,$16,$15,$14,$13,$12,$11,$10,$0F
        .byte $0E,$0D,$0D,$0C,$0B,$0B,$0A,$09,$09,$08,$08,$07,$07,$07,$06,$06
        .byte $06,$05,$05,$05,$04,$04,$04,$04,$04,$03,$03,$03,$03,$03,$03,$02
        .byte $02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01,$01
        .byte $01,$01,$01,$01

; High bytes
S_PERHI:
        .byte $0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F
        .byte $0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F
        .byte $0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0E
        .byte $0E,$0D,$0C,$0B,$0B,$0A,$0A,$09,$08,$08,$07,$07,$07,$06,$06,$05
        .byte $05,$05,$05,$04,$04,$04,$03,$03,$03,$03,$03,$02,$02,$02,$02,$02
        .byte $02,$02,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$00,$00
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $00,$00,$00,$00

; Velocity curves 1-7 of the arcade sound program, 32 steps each: part of the level
S_CURVE:
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$01,$01,$01,$01,$01,$01,$01,$02,$02,$02,$02,$02,$02,$02,$02,$03,$03,$03,$03  ; curve 1
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$01,$01,$01,$01,$01,$01,$01,$01,$02,$02,$02,$02,$02,$02,$02,$02,$03,$03,$03,$03,$04,$04,$04,$04  ; curve 2
        .byte $00,$00,$00,$00,$01,$01,$01,$01,$02,$02,$02,$02,$03,$03,$03,$03,$04,$04,$04,$04,$05,$05,$05,$05,$06,$06,$06,$06,$07,$07,$07,$07  ; curve 3
        .byte $00,$00,$00,$00,$01,$01,$01,$02,$02,$02,$03,$03,$03,$04,$04,$04,$05,$05,$05,$06,$06,$06,$06,$07,$07,$07,$07,$07,$08,$08,$08,$08  ; curve 4
        .byte $00,$00,$01,$01,$02,$02,$03,$03,$04,$04,$05,$05,$06,$06,$07,$07,$08,$08,$09,$09,$0A,$0A,$0A,$0A,$0B,$0B,$0B,$0B,$0C,$0C,$0C,$0C  ; curve 5
        .byte $00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$0B,$0C,$0D,$0E,$0F,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$1A,$1B,$1C,$1D,$1E,$1F  ; curve 6
        .byte $00,$02,$04,$06,$08,$0A,$0C,$0E,$10,$12,$14,$16,$18,$1A,$1C,$1E,$20,$22,$24,$26,$28,$2A,$2C,$2E,$30,$32,$34,$36,$38,$3A,$3C,$3E  ; curve 7

; The 35 voices, one table per property, made from the FM voices of the arcade. Transposing in half tones
I_TR:
        .byte $00,$00,$00,$00,$00,$F0,$78,$EA,$00,$00,$F4,$00,$00,$00,$00,$00
        .byte $00,$F4,$0C,$18,$00,$00,$00,$24,$00,$00,$00,$00,$00,$00,$40,$00
        .byte $00,$00,$00

; Level of the arcade voice
I_LVL:
        .byte $FC,$FC,$FC,$FB,$FB,$FE,$FE,$EE,$FE,$FE,$FC,$FE,$FA,$FC,$FC,$FC
        .byte $FC,$FC,$E0,$E0,$E0,$FA,$FC,$E0,$D2,$E0,$E0,$D2,$E0,$E0,$FC,$FE
        .byte $FE,$FE,$FE

; Velocity curve, 0 = none
I_CUR:
        .byte $02,$02,$02,$04,$04,$00,$00,$00,$00,$00,$02,$00,$05,$01,$01,$02
        .byte $01,$02,$07,$07,$07,$05,$01,$07,$07,$07,$07,$07,$07,$07,$01,$00
        .byte $00,$00,$00

; Loudness
I_K:
        .byte $25,$22,$23,$27,$22,$26,$24,$26,$28,$2C,$26,$29,$24,$22,$24,$25
        .byte $22,$24,$25,$25,$27,$24,$22,$24,$27,$2A,$23,$28,$22,$25,$24,$2A
        .byte $28,$27,$29

; Number of the wave
I_WAVE:
        .byte $00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$0B,$0C,$0D,$0E,$0F
        .byte $10,$11,$08,$12,$13,$14,$15,$16,$17,$08,$18,$08,$19,$1A,$08,$1B
        .byte $1C,$1D,$1E

; Release: attenuation per frame, 1/256 of 1.5 dB. Low bytes
I_RELL:
        .byte $38,$43,$FF,$11,$A7,$38,$2D,$59,$FF,$4E,$86,$4E,$88,$11,$9C,$F5
        .byte $A7,$2D,$11,$0C,$27,$11,$BD,$03,$03,$BD,$13,$6F,$11,$9C,$0B,$59
        .byte $DF,$EA,$6F

; High bytes
I_RELH:
        .byte $01,$04,$FF,$00,$03,$1D,$0C,$88,$FF,$00,$01,$00,$00,$01,$00,$26
        .byte $03,$0C,$01,$00,$00,$01,$09,$00,$00,$09,$00,$02,$00,$0E,$03,$88
        .byte $04,$00,$02

; 0 = tone, else b7 and the noise frequency
I_NOISE:
        .byte $00,$00,$00,$00,$00,$9C,$9F,$98,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$9B,$00,$00,$00,$00,$9F,$00
        .byte $00,$00,$00

; Added to the note: octave of the wave, and 36 for the period table
I_SEMI:
        .byte $24,$18,$24,$24,$24,$18,$18,$18,$18,$19,$3C,$25,$30,$18,$18,$18
        .byte $24,$24,$30,$24,$24,$24,$24,$18,$24,$18,$24,$24,$24,$24,$18,$18
        .byte $18,$18,$24

; Envelopes: pairs of attenuation (1.5 dB steps) and frames; 0 frames = hold
S_ENV:
; voice 0
        .byte 2,1, 0,1, 1,4, 2,7, 3,255, 3,0
; voice 1
        .byte 0,7, 1,16, 2,15, 3,15, 4,15, 5,15, 6,15, 7,15, 8,15, 9,15, 10,15, 11,15
        .byte 12,15, 13,15, 14,15, 15,15, 16,15, 17,15, 18,15, 19,15, 20,15, 21,15, 22,15, 23,15
        .byte 24,15, 25,15, 26,15, 27,0
; voice 2
        .byte 0,53, 1,105, 2,105, 3,105, 4,0
; voice 3
        .byte 9,1, 0,2, 1,4, 2,9, 3,255, 3,0
; voice 4, 16
        .byte 11,1, 0,18, 1,35, 2,35, 3,35, 4,255, 4,0
; voice 5
        .byte 0,1, 1,1, 2,2, 3,2, 4,1, 5,2, 6,2, 7,1, 8,2, 9,2, 10,1, 11,2
        .byte 12,2, 13,1, 14,2, 15,1, 16,2, 17,2, 18,1, 19,2, 20,1, 23,1, 28,1, 31,255
        .byte 31,0
; voice 6
        .byte 2,1, 6,1, 11,1, 15,1, 19,1, 23,1, 28,1, 31,255, 31,0
; voice 7
        .byte 0,1, 1,2, 2,2, 3,2, 4,1, 5,2, 6,2, 7,2, 8,2, 9,2, 10,2, 11,2
        .byte 12,1, 13,2, 14,2, 15,2, 16,2, 17,2, 18,2, 19,2, 20,1, 21,2, 22,2, 23,2
        .byte 24,2, 25,2, 26,2, 27,2, 28,1, 29,2, 30,2, 31,255, 31,0
; voice 8
        .byte 0,1, 1,1, 2,1, 3,2, 4,1, 5,1, 6,2, 7,1, 8,1, 9,1, 10,2, 11,1
        .byte 12,1, 13,2, 14,1, 15,1, 16,2, 17,1, 18,1, 19,2, 20,1, 21,1, 22,2, 23,1
        .byte 24,1, 25,2, 26,1, 27,1, 28,1, 29,2, 30,1, 31,255, 31,0
; voice 9, 11, 31, 32
        .byte 0,255, 0,0
; voice 10
        .byte 31,3, 25,1, 19,1, 15,1, 11,1, 9,1, 7,1, 5,1, 4,1, 3,1, 2,2, 1,4
        .byte 0,12, 1,12, 2,14, 3,28, 4,41, 5,84, 6,84, 7,84, 8,0
; voice 12
        .byte 31,1, 14,1, 5,1, 2,1, 1,1, 0,6, 1,8, 2,255, 2,0
; voice 13
        .byte 0,15, 1,30, 2,30, 3,30, 4,30, 5,30, 6,30, 7,30, 8,30, 9,30, 10,30, 11,30
        .byte 12,31, 13,0
; voice 14
        .byte 0,15, 1,255, 1,0
; voice 15
        .byte 0,26, 1,53, 2,52, 3,53, 4,53, 5,52, 6,53, 7,52, 8,0
; voice 17
        .byte 0,42, 1,84, 2,84, 3,84, 4,85, 5,0
; voice 18
        .byte 31,1, 21,1, 10,1, 5,1, 2,1, 1,2, 0,5, 1,5, 2,36, 3,78, 4,88, 5,109
        .byte 6,0
; voice 19, 29
        .byte 0,5, 1,255, 1,0
; voice 20
        .byte 0,3, 1,6, 2,7, 3,7, 4,7, 5,7, 6,7, 7,7, 8,8, 9,8, 10,7, 11,8
        .byte 12,8, 13,8, 14,8, 15,9, 16,8, 17,8, 18,9, 19,8, 20,8, 21,9, 22,8, 23,9
        .byte 24,8, 25,9, 26,9, 27,8, 28,9, 29,8, 30,9, 31,0
; voice 21
        .byte 31,1, 29,1, 17,1, 10,1, 6,1, 3,1, 2,1, 1,2, 0,255, 0,0
; voice 22
        .byte 5,1, 0,8, 1,18, 2,17, 3,18, 4,17, 5,18, 6,17, 7,18, 8,18, 9,17, 10,18
        .byte 11,17, 12,18, 13,17, 14,18, 15,17, 16,18, 17,17, 18,18, 19,17, 20,18, 21,17, 22,18
        .byte 23,0
; voice 23
        .byte 0,4, 1,255, 1,0
; voice 24
        .byte 31,31, 30,2, 29,1, 28,2, 27,1, 26,2, 25,2, 24,1, 23,2, 22,2, 21,2, 20,2
        .byte 19,3, 18,2, 17,2, 16,3, 15,3, 14,3, 13,3, 12,4, 11,4, 10,4, 9,5, 8,5
        .byte 7,6, 6,7, 5,9, 4,11, 3,15, 2,24, 1,57, 0,80, 1,85, 2,0
; voice 25
        .byte 1,1, 3,1, 5,1, 7,1, 9,1, 10,1, 12,1, 14,1, 16,1, 18,1, 20,1, 22,1
        .byte 23,1, 25,1, 27,1, 29,1, 31,255, 31,0
; voice 26
        .byte 9,1, 2,2, 1,6, 2,11, 3,255, 3,0
; voice 27
        .byte 5,1, 0,3, 1,27, 2,255, 2,0
; voice 28
        .byte 0,5, 1,11, 2,255, 2,0
; voice 30
        .byte 8,1, 12,1, 13,11, 14,10, 15,11, 16,10, 17,11, 18,10, 19,11, 20,10, 21,11, 22,10
        .byte 23,11, 24,10, 25,11, 26,10, 27,11, 28,10, 29,11, 30,10, 31,0
; voice 33
        .byte 0,2, 1,5, 2,4, 3,4, 4,5, 5,4, 6,4, 7,5, 8,4, 9,5, 10,4, 11,4
        .byte 12,5, 13,4, 14,5, 15,4, 16,4, 17,5, 18,4, 19,4, 20,5, 21,4, 22,5, 23,4
        .byte 24,4, 25,5, 26,4, 27,4, 28,5, 29,4, 30,5, 31,255, 31,0
; voice 34
        .byte 0,9, 1,17, 2,18, 3,17, 4,18, 5,17, 6,18, 7,17, 8,18, 9,17, 10,18, 11,18
        .byte 12,17, 13,18, 14,17, 15,18, 16,17, 17,18, 18,17, 19,18, 20,17, 21,18, 22,17, 23,0

; First envelope pair of each voice: low bytes
I_ENVL:
        .byte $CB,$D7,$0F,$19,$25,$33,$65,$77,$B9,$FB,$FF,$FB,$29,$3B,$57,$5D
        .byte $25,$6F,$7B,$95,$9B,$DB,$EF,$21,$27,$6B,$8F,$9B,$A5,$95,$AD,$FB
        .byte $FB,$D7,$19

; High bytes
I_ENVH:
        .byte $43,$43,$44,$44,$44,$44,$44,$44,$44,$44,$44,$44,$45,$45,$45,$45
        .byte $44,$45,$45,$45,$45,$45,$45,$46,$46,$46,$46,$46,$46,$45,$46,$44
        .byte $44,$46,$47

; Waves of 32 values, 0-31
S_WAVE:
        .byte 16,20,24,22,28,23,22,22,13,13, 5, 1, 4, 0, 8,11,16,20,24,31,27,30,26,17,18, 8, 9, 7, 3, 9, 6,11  ; wave 0
        .byte 16,22,25,31,29,31,27,17,19,12, 1, 0, 0, 0, 2, 7,16,24,29,31,31,31,29,19,12,14, 4, 0, 2, 0, 6, 9  ; wave 1
        .byte 16,19, 0,13,27,16, 5, 6,10,16,22,25,28,29,21, 3,17,28,10, 3, 4, 7,10,16,22,26,26,14, 4,20,31,11  ; wave 2
        .byte 15,17,18,18,23,16,21,31,27,30,27,16,19,22,16,18,15,13,15, 9,12,14, 3, 1, 4, 0,11,14, 8,13,12,15  ; wave 3
        .byte 16,22,27,30,31,30,26,21,15, 9, 4, 1, 0, 1, 5,10,16,22,27,30,31,30,26,21,15, 9, 4, 1, 0, 1, 5,10  ; wave 4
        .byte 16,14,21, 9, 5, 8, 4,24,12,15,23, 0,11, 5, 6,24,15, 8,27,26,21,31, 7,18,18, 8,28,23,27,21,10,18  ; wave 5
        .byte 15, 9, 4, 1, 0, 1, 5,11,16,21,26,30,31,29,27,22,15, 8, 4, 2, 0, 1, 6,11,16,20,26,30,31,30,27,22  ; wave 6
        .byte 16,14,12,12, 9,11, 5, 5, 0, 2, 3, 7,15, 6,16,12,16,18,16,25,16,25,28,30,31,27,26,20,23,19,20,17  ; wave 7
        .byte 16,19,22,24,27,28,30,31,31,31,30,28,26,24,21,18,15,12, 9, 7, 4, 3, 1, 0, 0, 0, 1, 3, 5, 7,10,13  ; wave 8
        .byte 17,23,18,31,13,25, 6,13, 7, 7,18,10,30,16,30,16,16,14, 3,15, 2,22,13,26,23,20,24, 7,18, 0,15, 8  ; wave 9
        .byte 16,19,23,25,28,30,31,31,31,30,29,27,25,23,20,18,15,13,10, 8, 6, 4, 2, 1, 0, 0, 0, 2, 3, 6, 9,12  ; wave 10
        .byte 16,27,12,17,17, 0, 8,17,24,27,21,23, 6, 7,20, 6,16,25,11,26,24, 8,10, 4, 8,15,24,31,13,15,19, 4  ; wave 11
        .byte 16,25,28,24,17,12,11,15,21,26,30,31,30,27,24,20,15,11, 7, 3, 1, 0, 1, 5,11,17,20,19,13, 6, 3, 6  ; wave 12
        .byte 16,31,27,22,30,26,15,12,11, 9, 4, 0, 1, 8,16,18,15,13,15,23,30,31,27,22,20,19,16, 4, 1, 9, 4, 0  ; wave 13
        .byte 16,13, 0, 5,16,27,31,17,16,13, 0, 5,16,27,31,17,16,13, 0, 5,16,27,31,17,16,13, 0, 5,16,27,31,17  ; wave 14
        .byte 16,23,17, 9,18,21, 8,12,17,16, 6,21,16, 4,31, 3,17,25, 0,28,12,11,24,14,14,19,22, 9,13,21,13, 7  ; wave 15
        .byte 16,31,29,16, 3,15,29,22,14,14,18,21,23,23,21,19,15,12, 9, 8, 7, 9,13,16,17, 8, 1,17,28,14, 1, 0  ; wave 16
        .byte 16,18,14,24, 2,16,25,16,22,17,26,10, 0,21,19,14,15,16,11,11,31,18, 4,13, 8,14, 4,16,27, 6,17,12  ; wave 17
        .byte 16,28,28,18, 8, 4, 6,12,20,26,28,24,14, 4, 0, 5,16,27,31,26,16, 7, 3, 5,12,20,25,27,22,12, 2, 3  ; wave 18
        .byte 16,26,23,19,24,28,19,11,16,23,19,16,25,31,23,14,16,17, 7, 0, 7,15,12, 8,15,20,11, 3, 7,12, 7, 5  ; wave 19
        .byte 15, 9,11,13,30,25, 8,26,23, 9,19,21,11,17,31,22,15, 8, 0,15,19,10,12,22, 7, 6,23, 5, 2,18,20,21  ; wave 20
        .byte 16,28, 7,25,29,17,27,28,26,26,20,29,29,11,16,31,15, 0,16,19, 1, 3,11, 5, 5, 3, 5,14, 1, 8,23, 2  ; wave 21
        .byte 17,21, 2,25, 3,16,17, 4,28, 6,24,20,11,31, 6,25,15, 8,25, 0,22, 9, 9,25, 3,28,12,17,27, 6,30, 9  ; wave 22
        .byte 16,21,26,30,31,30,27,23,18,13, 8, 5, 4, 4, 7,11,16,20,24,27,27,26,23,18,13, 8, 3, 1, 0, 1, 5,10  ; wave 23
        .byte 16,28,31,25,18,16,18,22,25,25,24,21,16,12,10,11,16,20,21,19,15,10, 7, 6, 7,10,14,16,13, 6, 0, 3  ; wave 24
        .byte 16,24,30,31,27,19,10, 4, 1, 4,11,20,27,31,30,24,15, 7, 1, 0, 4,12,21,27,30,27,20,11, 4, 0, 1, 7  ; wave 25
        .byte 16,22,12,20,26,27,22,17,25,31,24,18,18,22,26,12,16,18, 5,10,13,12, 6, 0, 7,14, 8, 4, 5,12,19, 9  ; wave 26
        .byte 16,14,12,15,19,14, 3,13,21,17,27,31,18,22,24, 7,16,24, 6,10,13, 0, 6,15,10,20,28,17,12,17,20,17  ; wave 27
        .byte 17,29,23,14,10,13, 0, 7,22,19,31,25,11,20,17, 3,17,28,14,13,21, 6, 1,12, 9,26,31,19,22,17, 9, 2  ; wave 28
        .byte 15,13,10, 7, 6, 3, 2, 2, 0, 3, 2, 1, 9, 7, 6,18,15,13,26,24,22,30,28,28,31,29,29,28,25,24,21,18  ; wave 29
        .byte 15,12,25,27,14,27,22,23,25,24,31,24,19,20,25, 7,16,23, 6,12,12, 7, 0, 7, 6, 9, 8, 5,17, 3, 7,19  ; wave 30

; Command 01: header
H_01:
        .byte $07,16            ; 7 tracks, 16 timer periods per tick
        .word T_01_0            ; track 0
        .byte 0                 ; its voice
        .word T_01_1            ; track 1
        .byte 1                 ; its voice
        .word T_01_2            ; track 2
        .byte 2                 ; its voice
        .word T_01_3            ; track 3
        .byte 2                 ; its voice
        .word T_01_4            ; track 4
        .byte 2                 ; its voice
        .word T_01_5            ; track 5
        .byte 5                 ; its voice
        .word T_01_6            ; track 6
        .byte 8                 ; its voice

; Command 09: header
H_09:
        .byte $07,16            ; 7 tracks, 16 timer periods per tick
        .word T_09_0            ; track 0
        .byte 17                ; its voice
        .word T_09_1            ; track 1
        .byte 10                ; its voice
        .word T_09_2            ; track 2
        .byte 16                ; its voice
        .word T_09_3            ; track 3
        .byte 16                ; its voice
        .word T_09_4            ; track 4
        .byte 1                 ; its voice
        .word T_09_5            ; track 5
        .byte 6                 ; its voice
        .word T_09_6            ; track 6
        .byte 7                 ; its voice

; Command 07: header
H_07:
        .byte $07,20            ; 7 tracks, 20 timer periods per tick
        .word T_07_0            ; track 0
        .byte 13                ; its voice
        .word T_07_1            ; track 1
        .byte 14                ; its voice
        .word T_07_2            ; track 2
        .byte 14                ; its voice
        .word T_07_3            ; track 3
        .byte 14                ; its voice
        .word T_07_4            ; track 4
        .byte 14                ; its voice
        .word T_07_5            ; track 5
        .byte 7                 ; its voice
        .word T_07_6            ; track 6
        .byte 8                 ; its voice

; Command 0D: header
H_0D:
        .byte $07,16            ; 7 tracks, 16 timer periods per tick
        .word T_0D_0            ; track 0
        .byte 26                ; its voice
        .word T_0D_1            ; track 1
        .byte 3                 ; its voice
        .word T_0D_2            ; track 2
        .byte 29                ; its voice
        .word T_0D_3            ; track 3
        .byte 29                ; its voice
        .word T_0D_4            ; track 4
        .byte 13                ; its voice
        .word T_0D_5            ; track 5
        .byte 6                 ; its voice
        .word T_0D_6            ; track 6
        .byte 7                 ; its voice

; Command 0A: header
H_0A:
        .byte $07,22            ; 7 tracks, 22 timer periods per tick
        .word T_0A_0            ; track 0
        .byte 22                ; its voice
        .word T_0A_1            ; track 1
        .byte 22                ; its voice
        .word T_0A_2            ; track 2
        .byte 22                ; its voice
        .word T_0A_3            ; track 3
        .byte 22                ; its voice
        .word T_0A_4            ; track 4
        .byte 22                ; its voice
        .word T_0A_5            ; track 5
        .byte 6                 ; its voice
        .word T_0A_6            ; track 6
        .byte 7                 ; its voice

; Command 03: header
H_03:
        .byte $06,22            ; 6 tracks, 22 timer periods per tick
        .word T_03_0            ; track 0
        .byte 10                ; its voice
        .word T_03_1            ; track 1
        .byte 0                 ; its voice
        .word T_03_2            ; track 2
        .byte 0                 ; its voice
        .word T_03_3            ; track 3
        .byte 10                ; its voice
        .word T_03_4            ; track 4
        .byte 1                 ; its voice
        .word T_03_5            ; track 5
        .byte 5                 ; its voice

; Command 0E: header
H_0E:
        .byte $06,28            ; 6 tracks, 28 timer periods per tick
        .word T_0E_0            ; track 0
        .byte 14                ; its voice
        .word T_0E_1            ; track 1
        .byte 14                ; its voice
        .word T_0E_2            ; track 2
        .byte 14                ; its voice
        .word T_0E_3            ; track 3
        .byte 30                ; its voice
        .word T_0E_4            ; track 4
        .byte 1                 ; its voice
        .word T_0E_5            ; track 5
        .byte 8                 ; its voice

; Command 06: header
H_06:
        .byte $05,26            ; 5 tracks, 26 timer periods per tick
        .word T_06_0            ; track 0
        .byte 12                ; its voice
        .word T_06_1            ; track 1
        .byte 12                ; its voice
        .word T_06_2            ; track 2
        .byte 12                ; its voice
        .word T_06_3            ; track 3
        .byte 12                ; its voice
        .word T_06_4            ; track 4
        .byte 12                ; its voice

; Command 0C, track 0
T_0C_0:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $31,$08           ; note C4, 8 ticks
        .byte $31,$08           ; note C4, 8 ticks
        .byte $31,$08           ; note C4, 8 ticks
        .byte $31,$08           ; note C4, 8 ticks
        .byte $31,$08           ; note C4, 8 ticks
        .byte $31,$08           ; note C4, 8 ticks
        .byte $31,$08           ; note C4, 8 ticks
        .byte $31,$08           ; note C4, 8 ticks
        .byte $31,$08           ; note C4, 8 ticks
        .byte $31,$08           ; note C4, 8 ticks
        .byte $31,$08           ; note C4, 8 ticks
        .byte $31,$08           ; note C4, 8 ticks
        .byte $31,$60           ; note C4, 96 ticks
        .byte $87               ; end of the track

; Command 0C, track 1
T_0C_1:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $00,$18           ; rest, 24 ticks
        .byte $36,$08           ; note F4, 8 ticks
        .byte $36,$08           ; note F4, 8 ticks
        .byte $36,$08           ; note F4, 8 ticks
        .byte $36,$08           ; note F4, 8 ticks
        .byte $36,$08           ; note F4, 8 ticks
        .byte $36,$08           ; note F4, 8 ticks
        .byte $36,$08           ; note F4, 8 ticks
        .byte $36,$08           ; note F4, 8 ticks
        .byte $36,$08           ; note F4, 8 ticks
        .byte $36,$60           ; note F4, 96 ticks
        .byte $87               ; end of the track

; Command 0C, track 2
T_0C_2:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$D2           ; level 210
        .byte $00,$30           ; rest, 48 ticks
        .byte $3B,$08           ; note A#4, 8 ticks
        .byte $3B,$08           ; note A#4, 8 ticks
        .byte $3B,$08           ; note A#4, 8 ticks
        .byte $3A,$08           ; note A4, 8 ticks
        .byte $3A,$08           ; note A4, 8 ticks
        .byte $3A,$08           ; note A4, 8 ticks
        .byte $3A,$60           ; note A4, 96 ticks
        .byte $87               ; end of the track

; Command 0C, track 3
T_0C_3:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$DC           ; level 220
        .byte $00,$60           ; rest, 96 ticks
        .byte $3D,$60           ; note C5, 96 ticks
        .byte $87               ; end of the track

; Command 0C, track 4
T_0C_4:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$B4           ; level 180
        .byte $88,$FF           ; gate time, value 255
        .byte $25,$60           ; note C3, 96 ticks
        .byte $88,$C8           ; gate time, value 200
        .byte $1E,$60           ; note F2, 96 ticks
        .byte $87               ; end of the track

; Command 0C: header
H_0C:
        .byte $05,19            ; 5 tracks, 19 timer periods per tick
        .word T_0C_0            ; track 0
        .byte 22                ; its voice
        .word T_0C_1            ; track 1
        .byte 22                ; its voice
        .word T_0C_2            ; track 2
        .byte 22                ; its voice
        .word T_0C_3            ; track 3
        .byte 22                ; its voice
        .word T_0C_4            ; track 4
        .byte 22                ; its voice

; Command 02, track 0
T_02_0:
        .byte $86,$FA           ; transpose by -6 more
        .byte $85,$F0           ; level 240
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $46,$06           ; note A5, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $46,$06           ; note A5, 6 ticks
        .byte $3A,$06           ; note A4, 6 ticks
        .byte $46,$06           ; note A5, 6 ticks
        .byte $87               ; end of the track

; Command 02: header
H_02:
        .byte $81,6             ; 1 track, effect, 6 timer periods per tick
        .word T_02_0            ; track 0
        .byte 9                 ; its voice

; Command 04, track 0
T_04_0:
        .byte $86,$01           ; transpose by 1 more
        .byte $85,$FF           ; level 255
        .byte $31,$06           ; note C4, 6 ticks
        .byte $35,$06           ; note E4, 6 ticks
        .byte $38,$06           ; note G4, 6 ticks
        .byte $3C,$06           ; note B4, 6 ticks
        .byte $3F,$06           ; note D5, 6 ticks
        .byte $87               ; end of the track

; Command 04: header
H_04:
        .byte $81,12            ; 1 track, effect, 12 timer periods per tick
        .word T_04_0            ; track 0
        .byte 11                ; its voice

; Command 0F, track 0
T_0F_0:
        .byte $86,$DA           ; transpose by -38 more
        .byte $85,$FA           ; level 250
        .byte $46,$00           ; note A5, 8 ticks
        .byte $87               ; end of the track

; Command 0F: header
H_0F:
        .byte $81,23            ; 1 track, effect, 23 timer periods per tick
        .word T_0F_0            ; track 0
        .byte 31                ; its voice

; Command 10, track 0
T_10_0:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$FA           ; level 250
        .byte $46,$00           ; note A5, 8 ticks
        .byte $87               ; end of the track

; Command 10: header
H_10:
        .byte $81,23            ; 1 track, effect, 23 timer periods per tick
        .word T_10_0            ; track 0
        .byte 32                ; its voice

; Command 11, track 0
T_11_0:
        .byte $86,$D0           ; transpose by -48 more
        .byte $85,$FA           ; level 250
        .byte $46,$30           ; note A5, 48 ticks
        .byte $87               ; end of the track

; Command 11: header
H_11:
        .byte $81,22            ; 1 track, effect, 22 timer periods per tick
        .word T_11_0            ; track 0
        .byte 33                ; its voice

; Command 12, track 0
T_12_0:
        .byte $86,$00           ; transpose by 0 more
        .byte $85,$FA           ; level 250
        .byte $46,$0C           ; note A5, 12 ticks
        .byte $87               ; end of the track

; Command 12: header
H_12:
        .byte $81,22            ; 1 track, effect, 22 timer periods per tick
        .word T_12_0            ; track 0
        .byte 34                ; its voice

; Music bank (0, 1) of each song
S_SBANK:
        .byte $00,$00,$00,$01,$00,$00,$01,$01,$00,$00,$01,$00,$00,$00,$01,$00
        .byte $00,$00,$00,$00

; Samples 80-9A: bank, counted from SNDBANK
S_SMPB:
        .byte $02,$02,$02,$02,$02,$03,$03,$03,$03,$04,$04,$04,$04,$04,$05,$05
        .byte $05,$05,$05,$05,$05,$06,$07,$07,$07,$08,$08

; Address in the window at $6000, low bytes
S_SMPL:
        .byte $50,$B9,$39,$3B,$03,$A6,$14,$19,$F2,$F4,$F6,$05,$4A,$74,$12,$CA
        .byte $50,$8A,$74,$AB,$37,$E8,$2D,$06,$45,$39,$63

; High bytes
S_SMPH:
        .byte $6D,$6F,$73,$77,$7F,$6A,$73,$75,$7E,$62,$66,$6F,$75,$7C,$60,$62
        .byte $65,$68,$6B,$6D,$78,$6B,$63,$6D,$78,$61,$68

; 27 samples, 3496 values per second, two per byte (low digit first), a byte 0 ends each. They go on through the next banks
        .incbin "snd/samples.bin"
