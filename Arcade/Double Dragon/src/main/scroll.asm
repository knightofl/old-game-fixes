* scroll - starts at $E080

* Set up the scrolling at the start of a mission ($82FC). Mission 0: clear and draw everything; mission 3: new start position and
* redraw; missions 1 and 2: keep the picture, the view walks on from the mission before. In: mission. Changes A, B, X, Y, U.
stage_scroll_init
        LDX    #stage_scroll_init_tbl   ; E080 8ee089
        LDB    <mission                 ; E083 d636  mission 0-3 as index
        LSLB                            ; E085 58
        JSR    [B,X]                    ; E086 ad95  one routine per mission
        RTS                             ; E088 39
stage_scroll_init_tbl
        FDB    scroll_init_mission0     ; E089
        FDB    scroll_init_common       ; E08B  missions 1 and 2 continue on the same map
        FDB    scroll_init_common       ; E08D
        FDB    scroll_init_mission3     ; E08F

* mission 0: clear the background map and the scroll variables, then fall through
scroll_init_mission0
        JSR    far_clear_bg_vram        ; E091 bdfe9b  all tiles of the background map to 0
        JSR    view_clear               ; E094 bde0e8  also makes 0 the known palette set, view region and camera

* mission 3: the cave exit of mission 2 is not connected with the base on the map: jump to the start position, draw it, fall through
scroll_init_mission3
        JSR    view_set_start           ; E097 bde0a1
        JSR    view_draw_all            ; E09A bde0bc  20 columns of 17 tiles, tile by tile

* missions 1 and 2, and the common end: reset the scroll script in bank 0 (areas_init b0:4D9D)
scroll_init_common
        JSR    far_areas_init           ; E09D bdfee9
        RTS                             ; E0A0 39

* view position = start position of the mission, copied to cam_x / cam_y. In: mission. Called for missions 0 and 3 only.
view_set_start
        LDX    #view_start_tbl          ; E0A1 8eeaf2  two bytes per mission: high byte of X, high byte of Y
        LDB    <mission                 ; E0A4 d636
        LSLB                            ; E0A6 58  two bytes per entry
        LDD    B,X                      ; E0A7 ec85
        STA    view_x                   ; E0A9 b70a5f  high bytes only, all start positions are screen corners
        STB    view_y                   ; E0AC f70a62  the low byte of the word written here is cleared by $E0AF
        LDD    #$0000                   ; E0AF cc0000  low bytes and fractions 0
        STD    view_x_lo                ; E0B2 fd0a60  view_x_lo, view_x_frac
        STD    view_y_lo                ; E0B5 fd0a63  view_y_lo, view_y_frac
        JSR    cam_from_view            ; E0B8 bde28e  the objects are placed after this
        RTS                             ; E0BB 39

* Draw the whole view at view_x / view_y and set the scroll registers. The picture is $140 x $110 pixels: the screen plus a margin,
* so that tiles are complete before they become visible. Out: drawn_right, drawn_top.
view_draw_all
        LDD    view_y                   ; E0BC fc0a62
        STD    view_next_y              ; E0BF fd0a49  no vertical movement in this pass
        ADDD   #$0110                   ; E0C2 c30110  17 tile rows above the bottom edge
        STD    drawn_top                ; E0C5 fd0a68  end of the rows to draw, exclusive
        LDD    view_x                   ; E0C8 fc0a5f
        PSHS   B,A                      ; E0CB 3406  keep the real position
        STD    drawn_right              ; E0CD fd0a65  start at the left edge ...
        ADDD   #$0140                   ; E0D0 c30140  ... and pretend a move of $140 pixels: 20 new columns
        STD    view_next_x              ; E0D3 fd0a46
        JSR    draw_columns             ; E0D6 bde5bd  draws from drawn_right to drawn_right + (view_next_x - view_x)
        LDD    view_next_x              ; E0D9 fc0a46  right edge of what is drawn now, exclusive
        STD    drawn_right              ; E0DC fd0a65
        PULS   A,B                      ; E0DF 3506
        STD    view_x                   ; E0E1 fd0a5f  back to the real position
        JSR    scroll_regs_write        ; E0E4 bde91e  at once, the main loop does not run yet
        RTS                             ; E0E7 39

* Clear the scroll variables $0A41-$0A6A and cam_x / cam_y (start of mission 0)
view_clear
        LDX    #view_state              ; E0E8 8e0a41
loc_E0EB
        CLR    ,X+                      ; E0EB 6f80
        CMPX   #$0A6B                   ; E0ED 8c0a6b  one behind drawn_top_frac
        BNE    loc_E0EB                 ; E0F0 26f9
        JSR    cam_from_view            ; E0F2 bde28e  view 0 gives camera 0
        RTS                             ; E0F5 39

* not referenced: view and camera to 0, request the register update
view_home_unused
        LDD    #$0000                   ; E0F6 cc0000  no caller in any bank
        STD    view_x                   ; E0F9 fd0a5f  both coordinates 0
        STD    view_y                   ; E0FC fd0a62
        STD    <cam_x                   ; E0FF dd3c
        STD    <cam_y                   ; E101 dd3f
        JSR    scroll_regs_request      ; E103 bde946  registers with the next frame
        RTS                             ; E106 39

* Scrolling, once per pass of the main loop ($83AF, opening scenes $8513, exit walk $861B): collect the wish of the players, apply the
* restrictions in a fixed order, move, draw the tiles that come into view, update cam_x / cam_y and the background palette.
scroll_update
        LDA    ending_flags             ; E107 b60b03  set by the ending only
        ANDA   #$C0                     ; E10A 84c0  b7 scene over, b6 fade to black over
        CMPA   #$C0                     ; E10C 81c0
        BEQ    loc_E146                 ; E10E 2736  ending faded out: the staff roll moves the picture itself
        JSR    players_screen_pos       ; E110 bde167  screen position of both players
        JSR    scroll_wish_x            ; E113 bde2a3  view_vx: what the players want
        JSR    scroll_wish_y            ; E116 bde34c  view_vy: what the players want
        JSR    far_area_advance         ; E119 bdfeec  bank 0: next segment of the scroll script
        JSR    far_scroll_mode_apply    ; E11C bdfeef  bank 0: segment may forbid or force horizontal movement
        JSR    scroll_mission2_auto_y   ; E11F bde1f1
        JSR    scroll_mission2_no_up    ; E122 bde23e
        JSR    scroll_mission3_down     ; E125 bde25d
        JSR    scroll_restrict          ; E128 bdfcd2  distance of two players, boss of mission 1 gone
        JSR    view_move_x              ; E12B bde3f0  view_next_x inside the limits of the map screens
        JSR    view_move_y              ; E12E bde4d6  view_next_y inside the limits of the map screens
        JSR    far_scroll_limit         ; E131 bdfef2  bank 0: clamp the new X position to the segment
        JSR    view_commit_x            ; E134 bde147  new columns, view_x = view_next_x
        JSR    view_commit_y            ; E137 bde157  new rows, view_y = view_next_y
        JSR    cam_from_view            ; E13A bde28e  the objects use cam_x / cam_y from the next pass on
        JSR    scroll_regs_request      ; E13D bde946  the NMI writes the registers together with the sprites of this pass
        JSR    bg_palette_by_x          ; E140 bde982  other palette rows when a region of the map begins
        JSR    stage_pal_patch          ; E143 bdedde  mission 2 section 4 only
loc_E146
        RTS                             ; E146 39

* draw the new columns, then view_x = view_next_x
view_commit_x
        JSR    draw_columns             ; E147 bde5bd  also stores view_x itself when a column was drawn
        LDD    view_next_x              ; E14A fc0a46  needed when the view stayed inside a tile
        STD    view_x                   ; E14D fd0a5f
        LDA    view_next_x_frac         ; E150 b60a48  the fraction is moved even inside one pixel
        STA    view_x_frac              ; E153 b70a61
        RTS                             ; E156 39

* draw the new rows, then view_y = view_next_y
view_commit_y
        JSR    draw_rows                ; E157 bde6aa  also stores view_y itself when a row was drawn
        LDD    view_next_y              ; E15A fc0a49
        STD    view_y                   ; E15D fd0a62
        LDA    view_next_y_frac         ; E160 b60a4b  the fraction is moved even inside one pixel
        STA    view_y_frac              ; E163 b70a64
        RTS                             ; E166 39

* Screen positions of both players for the scroll decision, also of a player who does not take part (his votes are skipped later)
players_screen_pos
        LDX    #player1                 ; E167 8e03a2  X = player 1
        JSR    object_screen_pos        ; E16A bde174
        LDX    #player2                 ; E16D 8e0400  X = player 2
        JSR    object_screen_pos        ; E170 bde174
        RTS                             ; E173 39

* Out: +$38/39 = screen X, +$3A/3B = screen Y of depth + height, counted upwards, both 8.8 pixels. In: X = player, cam_x / cam_y.
* Only the low bytes are used, so the result is modulo 256: enough because player_update keeps the player inside the picture.
object_screen_pos
        LDD    <cam_x_lo                ; E174 dc3d  low byte and fraction = 8.8
        COMA                            ; E176 43  negate the camera position
        COMB                            ; E177 53
        ADDD   #$0001                   ; E178 c30001
        STD    <tmp1                    ; E17B dd01  -camera, 8.8
        LDA    <<5,X                    ; E17D a605  X low byte
        LDB    <<$0A,X                  ; E17F e60a  X fraction
        ADDD   <tmp1                    ; E181 d301  X - camera
        STD    <$38,X                   ; E183 ed8838
        LDD    <cam_y_lo                ; E186 dc40  same for Y
        COMA                            ; E188 43
        COMB                            ; E189 53
        ADDD   #$0001                   ; E18A c30001
        STD    <tmp1                    ; E18D dd01
        LDA    <<7,X                    ; E18F a607  depth, low byte
        LDB    <<$0B,X                  ; E191 e60b  depth fraction
        STD    <tmp3                    ; E193 dd03
        LDA    <<9,X                    ; E195 a609  height, low byte
        LDB    <<$0C,X                  ; E197 e60c  height fraction
        ADDD   <tmp3                    ; E199 d303  depth and height both move the picture of an object up
        ADDD   <tmp1                    ; E19B d301  - camera
        STD    <$3A,X                   ; E19D ed883a
        RTS                             ; E1A0 39

* Two players at the maximum distance: view speed 0. X limit 128, Y limit per mission. The compares are for EQUAL: from 129 pixels on
* scrolling is free again until both players are in opposite scroll bands (64 and 192), where their votes cancel out. $8CE9 keeps both
* between $30 and $C1, so nobody leaves the picture.
scroll_stop_if_apart
        LEAS   <<-4,S                   ; E1A1 327c  +0 not used, +2 Y limit
        LDA    <player_mask             ; E1A3 9629  b0 and b1 = players who joined
        ANDA   #$03                     ; E1A5 8403
        CMPA   #$03                     ; E1A7 8103  only when both joined
        BNE    loc_E1E6                 ; E1A9 263b
        PSHU   X                        ; E1AB 3610
        LDX    #player_max_dy           ; E1AD 8ee1e9  limit of this mission
        LDA    <mission                 ; E1B0 9636  word index
        LSLA                            ; E1B2 48
        LDD    A,X                      ; E1B3 ec86
        STD    <<2,S                    ; E1B5 ed62  keep it, D is needed
        PULU   X                        ; E1B7 3710
        LDD    p1_x                     ; E1B9 fc03a6  X distance: p1_x - p2_x
        SUBD   p2_x                     ; E1BC b30404  whole pixels
        BPL    loc_E1C4                 ; E1BF 2a03
        JSR    negate_d                 ; E1C1 bde94f  absolute value
loc_E1C4
        CMPD   #$0080                   ; E1C4 10830080  X distance exactly 128
        BNE    loc_E1D0                 ; E1C8 2606  closer, or further apart: scrolling allowed
        LDD    #$0000                   ; E1CA cc0000  nobody is pushed out at the other side
        STD    view_vx                  ; E1CD fd0a42
loc_E1D0
        LDD    player1+$06              ; E1D0 fc03a8  depth only, the height does not count
        SUBD   player2+$06              ; E1D3 b30406
        BPL    loc_E1DB                 ; E1D6 2a03
        JSR    negate_d                 ; E1D8 bde94f  absolute value
loc_E1DB
        CMPD   <<2,S                    ; E1DB 10a362  Y distance exactly at the limit of the mission
        BNE    loc_E1E6                 ; E1DE 2606  any other distance: scrolling allowed
        LDD    #$0000                   ; E1E0 cc0000  no vertical movement. Not seen in the runs: largest depth distance 84 in missions 0-2, 28 in mission 3
        STD    view_vy                  ; E1E3 fd0a44
loc_E1E6
        LEAS   <<4,S                    ; E1E6 3264
        RTS                             ; E1E8 39

* Maximum depth distance of two players per mission in pixels
player_max_dy
        FDB    $007F,$007F,$007F,$0020  ; E1E9  missions 0-2: 127, mission 3: 32 (its picture hardly moves up and down)

* Mission 2: vertical movement on the slopes in front of and behind the bridge is automatic: down to $128 at X $1000-$103F, up to $1E8 at
* X $12B0-$13FF. It replaces the wish of the players; the horizontal speed stays.
scroll_mission2_auto_y
        LDA    <mission                 ; E1F1 9636  mission number 2 = third mission
        CMPA   #$02                     ; E1F3 8102
        BNE    loc_E23D                 ; E1F5 2646  other missions: nothing
        LDD    <cam_x                   ; E1F7 dc3c
        CMPD   #$1000                   ; E1F9 10831000  in front of the first slope
        BCS    loc_E23D                 ; E1FD 253e
        CMPD   #$1040                   ; E1FF 10831040  X $1000-$103F: going down
        BCS    loc_E213                 ; E203 250e
        CMPD   #$12B0                   ; E205 108312b0  X $1040-$12AF: the players decide
        BCS    loc_E23D                 ; E209 2532
        CMPD   #$1400                   ; E20B 10831400  X $12B0-$13FF: going up
        BCS    loc_E229                 ; E20F 2518  $1400 and more: the players decide
        BRA    loc_E23D                 ; E211 202a  never taken in the runs: mission 2 ends before X $1400
loc_E213
        LDD    #$0000                   ; E213 cc0000  the players have no say here
        STD    view_vy                  ; E216 fd0a44
        LDD    <cam_y                   ; E219 dc3f
        CMPD   #$0128                   ; E21B 10830128  low enough
        BCS    loc_E23D                 ; E21F 251c
        LDD    #$FF00                   ; E221 ccff00  one pixel down
        STD    view_vy                  ; E224 fd0a44  no matter what the players want
        BRA    loc_E23D                 ; E227 2014
loc_E229
        LDD    #$0000                   ; E229 cc0000  the players have no say here
        STD    view_vy                  ; E22C fd0a44
        LDD    <cam_y                   ; E22F dc3f
        CMPD   #$01E8                   ; E231 108301e8  high enough
        BCC    loc_E23D                 ; E235 2406
        LDD    #$0100                   ; E237 cc0100  one pixel up
        STD    view_vy                  ; E23A fd0a44  no matter what the players want
loc_E23D
        RTS                             ; E23D 39

* Mission 2, section 4 (behind the first slope): no scrolling up while view_x < $1161; down is allowed
scroll_mission2_no_up
        LDA    <mission                 ; E23E 9636  D = mission, section number
        LDB    <area_no                 ; E240 d638
        CMPD   #$0204                   ; E242 10830204
        BNE    loc_E25C                 ; E246 2614  other places: no restriction
        LDD    view_x                   ; E248 fc0a5f  position before this pass
        CMPD   #$1161                   ; E24B 10831161  from here on the path goes up again
        BCC    loc_E25C                 ; E24F 240b
        LDD    view_vy                  ; E251 fc0a44
        BMI    loc_E25C                 ; E254 2b06  downwards: allowed
        LDD    #$0000                   ; E256 cc0000  up: stop
        STD    view_vy                  ; E259 fd0a44
loc_E25C
        RTS                             ; E25C 39

* Mission 3, two players: scroll down when one of them is less than 32 pixels above the bottom edge. Needed because the normal vote is
* skipped while somebody is in the air, and because opposite votes cancel out: the lower player must not leave the picture.
scroll_mission3_down
        LDA    <mission                 ; E25D 9636
        CMPA   #$03                     ; E25F 8103  mission number 3 = last mission
        BNE    loc_E28D                 ; E261 262a
        LDA    <player_mask             ; E263 9629
        ANDA   #$03                     ; E265 8403  b0 and b1 both set
        EORA   #$03                     ; E267 8803
        BNE    loc_E28D                 ; E269 2622  one player alone: his own vote is enough
        LDD    player1+$06              ; E26B fc03a8  Y+Z of player 1 relative to the camera
        ADDD   p1_z                     ; E26E f303aa
        SUBD   <cam_y                   ; E271 933f  depth + height - camera
        CMPD   #$0020                   ; E273 10830020  unsigned: also true for a player below the edge
        BCS    loc_E287                 ; E277 250e
        LDD    player2+$06              ; E279 fc0406  same for player 2
        ADDD   player2+$08              ; E27C f30408
        SUBD   <cam_y                   ; E27F 933f
        CMPD   #$0020                   ; E281 10830020  player 2 is high enough as well
        BCC    loc_E28D                 ; E285 2406
loc_E287
        LDD    #$FF00                   ; E287 ccff00  one pixel down, whatever the other player wants
        STD    view_vy                  ; E28A fd0a44
loc_E28D
        RTS                             ; E28D 39

* cam_x / cam_y = view_x / view_y, with fractions. The view is the scroll state, the camera the copy used by all other code.
cam_from_view
        LDD    view_x                   ; E28E fc0a5f
        STD    <cam_x                   ; E291 dd3c
        LDA    view_x_frac              ; E293 b60a61  fraction separately
        STA    <cam_x_frac              ; E296 973e
        LDD    view_y                   ; E298 fc0a62
        STD    <cam_y                   ; E29B dd3f
        LDA    view_y_frac              ; E29D b60a64  fraction separately
        STA    <cam_y_frac              ; E2A0 9741
        RTS                             ; E2A2 39

* view_vx from the screen positions of the players: +1, 0 or -1 pixel per pass. Out: view_vx, scroll_vote_p1/p2
scroll_wish_x
        LDD    #$0000                   ; E2A3 cc0000  no votes so far
        STD    scroll_vote_p1           ; E2A6 fd0a4c
        STD    scroll_vote_p2           ; E2A9 fd0a50  the vote of a player who does not take part stays 0
        LDX    #player1                 ; E2AC 8e03a2  player 1 first: his hold decides for both
        JSR    scroll_vote_hold         ; E2AF bde315  a player in the hold with the other player decides alone
        BCS    loc_E2E9                 ; E2B2 2535  carry: D is the decision
        LDX    #player2                 ; E2B4 8e0400  same for player 2
        JSR    scroll_vote_hold         ; E2B7 bde315
        BCS    loc_E2E9                 ; E2BA 252d
        LDX    #player1                 ; E2BC 8e03a2  normal case: every player votes
        LDY    #scroll_vote_p1          ; E2BF 108e0a4c
        JSR    scroll_vote_x            ; E2C3 bde2ed  vote into scroll_vote_p1
        LDX    #player2                 ; E2C6 8e0400
        LDY    #scroll_vote_p2          ; E2C9 108e0a50
        JSR    scroll_vote_x            ; E2CD bde2ed  vote into scroll_vote_p2
        LDD    scroll_vote_p1           ; E2D0 fc0a4c  opposite wishes cancel out
        ADDD   scroll_vote_p2           ; E2D3 f30a50  $0100, $FF00, 0, $0200 or $FE00
        BEQ    loc_E2E9                 ; E2D6 2711  sum 0: view stands still
        CMPD   #$0100                   ; E2D8 10830100  one wish only: use as it is; two equal ones are limited to one pixel
        BEQ    loc_E2E9                 ; E2DC 270b  one player to the right
        TSTA                            ; E2DE 4d  both the same way or one to the left
        BMI    loc_E2E6                 ; E2DF 2b05
        LDD    #$0100                   ; E2E1 cc0100  $200 becomes $100
        BRA    loc_E2E9                 ; E2E4 2003
loc_E2E6
        LDD    #$FF00                   ; E2E6 ccff00  $FE00 becomes $FF00
loc_E2E9
        STD    view_vx                  ; E2E9 fd0a42  used by the restrictions that follow
        RTS                             ; E2EC 39

* In: X = player, Y = his vote. Vote = right from screen X 192 on, left up to 64, 0 between. The position is kept at +2 (not read).
scroll_vote_x
        PSHS   Y,X,B,A                  ; E2ED 3436
        TST    ,X                       ; E2EF 6d84  not active: no vote
        BPL    loc_E313                 ; E2F1 2a20
        LDD    <$38,X                   ; E2F3 ec8838  screen X, 8.8
        STD    <<2,Y                    ; E2F6 ed22  a copy nobody reads
        CMPD   #$C000                   ; E2F8 1083c000  192 pixels
        BCC    loc_E309                 ; E2FC 240b
        CMPD   #$4000                   ; E2FE 10834000  64 pixels
        BLS    loc_E30E                 ; E302 230a
        LDD    #$0000                   ; E304 cc0000  in the middle: no wish
        BRA    loc_E311                 ; E307 2008
loc_E309
        LDD    #$0100                   ; E309 cc0100  one pixel per pass to the right
        BRA    loc_E311                 ; E30C 2003
loc_E30E
        LDD    #$FF00                   ; E30E ccff00  one pixel per pass to the left
loc_E311
        STD    ,Y                       ; E311 eda4  +0 = the vote
loc_E313
        PULS   A,B,X,Y,PC               ; E313 35b6

* The two players hold each other (states $0A and $0C, partner +$2D is a player): the pair must stay near the middle.
* Out: carry set, D = +1 pixel from screen X 136 on, -1 up to 120; otherwise carry clear and the players vote.
scroll_vote_hold
        LDA    <$1B,X                   ; E315 a6881b  state without b7 (initialised)
        ANDA   #$7F                     ; E318 847f
        CMPA   #$0C                     ; E31A 810c  state $0C: drawn as part of the partner
        BEQ    loc_E322                 ; E31C 2704  hidden partner of a hold
        CMPA   #$0A                     ; E31E 810a  state $0A: grappling, holds the partner
        BNE    loc_E33B                 ; E320 2619
loc_E322
        LDY    <$2D,X                   ; E322 10ae882d  the other one of the pair
        LDA    <<1,Y                    ; E326 a621  type of the partner
        ANDA   #$FE                     ; E328 84fe  types 0 and 1 are the players
        BNE    loc_E33B                 ; E32A 260f  an enemy holds or is held: normal votes
        LDD    <$38,X                   ; E32C ec8838  screen X, 8.8
        CMPD   #$8800                   ; E32F 10838800  136 pixels
        BCC    loc_E33F                 ; E333 240a  right of the middle
        CMPD   #$7800                   ; E335 10837800  120 pixels
        BLS    loc_E346                 ; E339 230b  left of the middle
loc_E33B
        ANDCC  #$FE                     ; E33B 1cfe  no decision
        BRA    loc_E34B                 ; E33D 200c
loc_E33F
        LDD    #$0100                   ; E33F cc0100  to the right
        ORCC   #$01                     ; E342 1a01  decided
        BRA    loc_E34B                 ; E344 2005
loc_E346
        LDD    #$FF00                   ; E346 ccff00  to the left
        ORCC   #$01                     ; E349 1a01  decided
loc_E34B
        RTS                             ; E34B 39

* view_vy from the heights of the players, same scheme as scroll_wish_x: +1 up, 0, -1 down. Out: view_vy
scroll_wish_y
        LDD    #$0000                   ; E34C cc0000  no votes so far
        STD    scroll_vote_p1           ; E34F fd0a4c
        STD    scroll_vote_p2           ; E352 fd0a50
        LDX    #player1                 ; E355 8e03a2
        LDY    #scroll_vote_p1          ; E358 108e0a4c
        JSR    scroll_vote_y            ; E35C bde386  vote into scroll_vote_p1
        LDX    #player2                 ; E35F 8e0400
        LDY    #scroll_vote_p2          ; E362 108e0a50
        JSR    scroll_vote_y            ; E366 bde386  vote into scroll_vote_p2
        LDD    scroll_vote_p1           ; E369 fc0a4c  opposite wishes cancel out
        ADDD   scroll_vote_p2           ; E36C f30a50  $0100, $FF00, 0, $0200 or $FE00
        BEQ    loc_E382                 ; E36F 2711
        CMPD   #$0100                   ; E371 10830100  one player up
        BEQ    loc_E382                 ; E375 270b
        TSTA                            ; E377 4d  sign of the sum
        BMI    loc_E37F                 ; E378 2b05
        LDD    #$0100                   ; E37A cc0100  both up: one pixel only
        BRA    loc_E382                 ; E37D 2003
loc_E37F
        LDD    #$FF00                   ; E37F ccff00  down
loc_E382
        STD    view_vy                  ; E382 fd0a44  used by the restrictions that follow
        RTS                             ; E385 39

* In: X = player, Y = his vote: up from scroll_y_upper on, down up to scroll_y_lower, 0 between. The position is kept at +2 (not read).
scroll_vote_y
        PSHS   Y,X,B,A                  ; E386 3436
        LEAS   <<-4,S                   ; E388 327c  +0 upper limit, +2 lower limit
        TST    ,X                       ; E38A 6d84  not active: no vote
        BPL    loc_E3DC                 ; E38C 2a4e
        LDA    <mission                 ; E38E 9636
        CMPA   #$03                     ; E390 8103  mission 3 always looks at jumps
        BEQ    loc_E39C                 ; E392 2708
        LDA    player1                  ; E394 b603a2  b7 of both records
        EORA   player2                  ; E397 b80400  b7 differs = one player only
        BMI    loc_E3A6                 ; E39A 2b0a  only one player: he may scroll while he is in the air
loc_E39C
        LDA    player1+$15              ; E39C b603b7  somebody is in the air (b6 of +$15): no vote, the picture must not jump with him
        ORA    player2+$15              ; E39F ba0415
        ANDA   #$40                     ; E3A2 8440
        BNE    loc_E3DC                 ; E3A4 2636
loc_E3A6
        PSHU   X                        ; E3A6 3610
        LDX    #scroll_y_upper          ; E3A8 8ee3e0  limits of the mission
        LDA    <mission                 ; E3AB 9636
        LSLA                            ; E3AD 48
        LDD    A,X                      ; E3AE ec86  upper limit of this mission
        STD    ,S                       ; E3B0 ede4  +0 = upper limit
        LDX    #scroll_y_lower          ; E3B2 8ee3e8
        LDA    <mission                 ; E3B5 9636
        LSLA                            ; E3B7 48
        LDD    A,X                      ; E3B8 ec86  lower limit of this mission
        STD    <<2,S                    ; E3BA ed62  +2 = lower limit
        PULU   X                        ; E3BC 3710
        LDD    <$3A,X                   ; E3BE ec883a  screen Y of depth + height, 8.8, counted upwards
        STD    <<2,Y                    ; E3C1 ed22  a copy nobody reads
        CMPD   ,S                       ; E3C3 10a3e4  above the band
        BCC    loc_E3D2                 ; E3C6 240a
        CMPD   <<2,S                    ; E3C8 10a362  below the band
        BLS    loc_E3D7                 ; E3CB 230a
        LDD    #$0000                   ; E3CD cc0000  inside the band
        BRA    loc_E3DA                 ; E3D0 2008
loc_E3D2
        LDD    #$0100                   ; E3D2 cc0100  one pixel up
        BRA    loc_E3DA                 ; E3D5 2003
loc_E3D7
        LDD    #$FF00                   ; E3D7 ccff00  one pixel down
loc_E3DA
        STD    ,Y                       ; E3DA eda4  +0 = the vote
loc_E3DC
        LEAS   <<4,S                    ; E3DC 3264
        PULS   A,B,X,Y,PC               ; E3DE 35b6

* screen Y (8.8) from which the view moves up, per mission
scroll_y_upper
        FDB    $A000,$A000,$A000,$5000  ; E3E0  missions 0-2: 160 pixels, mission 3: 80

* screen Y (8.8) up to which the view moves down, per mission
scroll_y_lower
        FDB    $3000,$3000,$3000,$3000  ; E3E8  48 pixels in all missions

* view_next_x = view_x + view_vx, limited by the screen the view is in and by the one it enters (scroll_limits_tbl). In: view_vx 8.8.
* Stack: +0 new X (24 bit), +3/+5 max/min Y and +7/+9 min/max X of the current screen, +$0B..+$11 the same for the new screen
view_move_x
        LEAS   <-$13,S                  ; E3F0 32e8ed
        LDD    view_vx                  ; E3F3 fc0a42
        LBEQ   loc_E4BC                 ; E3F6 102700c2  speed 0: position stays
        LDD    view_vx                  ; E3FA fc0a42
        ADDD   view_x_lo                ; E3FD f30a60  low byte and fraction
        STD    <<1,S                    ; E400 ed61  new low byte and fraction
        LDB    view_vx                  ; E402 f60a42
        SEX                             ; E405 1d  sign extension of the speed
        ADCA   #$00                     ; E406 8900  carry of the addition
        ADDA   view_x                   ; E408 bb0a5f  high byte
        STA    ,S                       ; E40B a7e4
        BPL    loc_E419                 ; E40D 2a0a  negative: left of the world
        LDD    #$0000                   ; E40F cc0000  never below 0
        STD    ,S                       ; E412 ede4
        STB    <<2,S                    ; E414 e762
        LBRA   loc_E4B0                 ; E416 160097
loc_E419
        LDA    view_x                   ; E419 b60a5f  limits of the screen the lower left corner is in
        LDB    view_y                   ; E41C f60a62
        JSR    scroll_limits_get        ; E41F bde79a
        LDA    view_y                   ; E422 b60a62  the record has low bytes only, the high byte is the one of the screen
        LDB    ,X+                      ; E425 e680  max Y
        STD    <<3,S                    ; E427 ed63  +3 = max Y of the current screen
        LDB    ,X+                      ; E429 e680  min Y
        STD    <<5,S                    ; E42B ed65  +5 = min Y
        LDA    view_x                   ; E42D b60a5f
        LDB    ,X+                      ; E430 e680  min X
        STD    <<7,S                    ; E432 ed67  +7 = min X
        LDB    ,X+                      ; E434 e680  max X
        STD    <<9,S                    ; E436 ed69  +9 = max X
        LDA    ,S                       ; E438 a6e4  same for the screen of the new position (often the same one)
        LDB    view_y                   ; E43A f60a62
        JSR    scroll_limits_get        ; E43D bde79a  X unchanged, only its high byte counts
        LDA    view_y                   ; E440 b60a62
        LDB    ,X+                      ; E443 e680  max Y
        STD    <<$0B,S                  ; E445 ed6b
        LDB    ,X+                      ; E447 e680  min Y
        STD    <<$0D,S                  ; E449 ed6d
        LDA    ,S                       ; E44B a6e4
        LDB    ,X+                      ; E44D e680  min X
        STD    <<$0F,S                  ; E44F ed6f
        LDB    ,X+                      ; E451 e680  max X
        STD    <$11,S                   ; E453 ede811
        TST    view_vx                  ; E456 7d0a42  direction
        BMI    loc_E485                 ; E459 2b2a
        LDA    view_x                   ; E45B b60a5f  high byte = number of the screen column
        CMPA   ,S                       ; E45E a1e4  still in the same screen column
        BNE    loc_E46B                 ; E460 2609
        LDD    <<9,S                    ; E462 ec69  yes: stop at its right limit
        CMPD   ,S                       ; E464 10a3e4
        BCS    loc_E4CA                 ; E467 2561  beyond: use the limit
        BRA    loc_E4B0                 ; E469 2045
loc_E46B
        LDD    ,S                       ; E46B ece4  no: enter the new screen only inside its limits
        CMPD   <<$0F,S                  ; E46D 10a36f  past its left limit: refused. Reversed test; harmless, all left limits are 0 and the view arrives exactly there
        BHI    loc_E481                 ; E470 220f
        LDD    view_y                   ; E472 fc0a62  the present height must be possible in the new screen as well
        CMPD   <<$0B,S                  ; E475 10a36b  above its upper limit
        BHI    loc_E481                 ; E478 2207
        CMPD   <<$0D,S                  ; E47A 10a36d  below its lower limit
        BCS    loc_E481                 ; E47D 2502
        BRA    loc_E4B0                 ; E47F 202f  entry allowed
loc_E481
        LDD    <<9,S                    ; E481 ec69  otherwise stop at the right limit of the current screen. Not seen in the runs: needs a height the next screen does not allow
        BRA    loc_E4CA                 ; E483 2045
loc_E485
        LDA    view_x                   ; E485 b60a5f  moving left
        CMPA   ,S                       ; E488 a1e4  still in the same screen column
        BNE    loc_E495                 ; E48A 2609
        LDD    <<7,S                    ; E48C ec67  moving left: stop at the left limit
        CMPD   ,S                       ; E48E 10a3e4  beyond: use the limit
        BHI    loc_E4CA                 ; E491 2237
        BRA    loc_E4B0                 ; E493 201b
loc_E495
        LDD    ,S                       ; E495 ece4  new screen: same test as above with its right limit
        CMPD   <$11,S                   ; E497 10a3e811
        BHI    loc_E4AC                 ; E49B 220f
        LDD    view_y                   ; E49D fc0a62  the present height must be possible in the new screen as well
        CMPD   <<$0B,S                  ; E4A0 10a36b  above its upper limit
        BHI    loc_E4AC                 ; E4A3 2207
        CMPD   <<$0D,S                  ; E4A5 10a36d  below its lower limit
        BCS    loc_E4AC                 ; E4A8 2502
        BRA    loc_E4B0                 ; E4AA 2004
loc_E4AC
        LDD    <<7,S                    ; E4AC ec67  entry refused: left limit of the current screen. Not seen in the runs: needs a way back to a screen with other height limits
        BRA    loc_E4CA                 ; E4AE 201a
loc_E4B0
        LDD    ,S                       ; E4B0 ece4  take the new position with fraction
        STD    view_next_x              ; E4B2 fd0a46
        LDA    <<2,S                    ; E4B5 a662
        STA    view_next_x_frac         ; E4B7 b70a48  fraction only on this way
        BRA    loc_E4D2                 ; E4BA 2016
loc_E4BC
        LDD    view_x                   ; E4BC fc0a5f  no movement: next = current
        STD    view_next_x              ; E4BF fd0a46
        LDA    view_x_frac              ; E4C2 b60a61
        STA    view_next_x_frac         ; E4C5 b70a48
        BRA    loc_E4D2                 ; E4C8 2008
loc_E4CA
        STD    view_next_x              ; E4CA fd0a46  D = the limit, fraction 0
        CLR    view_next_x_frac         ; E4CD 7f0a48
        BRA    loc_E4D2                 ; E4D0 2000
loc_E4D2
        LEAS   <$13,S                   ; E4D2 32e813
        RTS                             ; E4D5 39

* view_next_y = view_y + view_vy, same scheme and same stack layout as view_move_x. In: view_vy 8.8, positive = up. Uses the old view_x.
view_move_y
        LEAS   <-$13,S                  ; E4D6 32e8ed
        LDD    view_vy                  ; E4D9 fc0a44
        LBEQ   loc_E5A3                 ; E4DC 102700c3  speed 0: position stays
        LDD    view_vy                  ; E4E0 fc0a44
        ADDD   view_y_lo                ; E4E3 f30a63  low byte and fraction
        STD    <<1,S                    ; E4E6 ed61
        LDB    view_vy                  ; E4E8 f60a44
        SEX                             ; E4EB 1d  sign extension of the speed
        ADCA   #$00                     ; E4EC 8900
        ADDA   view_y                   ; E4EE bb0a62  high byte
        STA    ,S                       ; E4F1 a7e4
        BPL    loc_E4FF                 ; E4F3 2a0a
        LDD    #$0000                   ; E4F5 cc0000  never below 0
        STD    ,S                       ; E4F8 ede4
        STB    <<2,S                    ; E4FA e762
        LBRA   loc_E597                 ; E4FC 160098
loc_E4FF
        LDA    view_x                   ; E4FF b60a5f  limits of the current screen
        LDB    view_y                   ; E502 f60a62
        JSR    scroll_limits_get        ; E505 bde79a
        LDA    view_y                   ; E508 b60a62
        LDB    ,X+                      ; E50B e680  max Y
        STD    <<3,S                    ; E50D ed63  +3 = max Y of the current screen
        LDB    ,X+                      ; E50F e680  min Y
        STD    <<5,S                    ; E511 ed65  +5 = min Y
        LDA    view_x                   ; E513 b60a5f
        LDB    ,X+                      ; E516 e680  min X
        STD    <<7,S                    ; E518 ed67  +7 = min X
        LDB    ,X+                      ; E51A e680  max X
        STD    <<9,S                    ; E51C ed69  +9 = max X
        LDA    view_x                   ; E51E b60a5f  screen of the new position
        LDB    ,S                       ; E521 e6e4
        JSR    scroll_limits_get        ; E523 bde79a
        LDA    ,S                       ; E526 a6e4
        LDB    ,X+                      ; E528 e680  max Y
        STD    <<$0B,S                  ; E52A ed6b
        LDB    ,X+                      ; E52C e680  min Y
        STD    <<$0D,S                  ; E52E ed6d
        LDA    view_x                   ; E530 b60a5f
        LDB    ,X+                      ; E533 e680  min X
        STD    <<$0F,S                  ; E535 ed6f
        LDB    ,X+                      ; E537 e680  max X
        STD    <$11,S                   ; E539 ede811
        TST    view_vy                  ; E53C 7d0a44  direction
        BMI    loc_E56C                 ; E53F 2b2b  down
        LDA    view_y                   ; E541 b60a62  high byte = number of the screen row
        CMPA   ,S                       ; E544 a1e4  still in the same screen row
        BNE    loc_E551                 ; E546 2609
        LDD    <<3,S                    ; E548 ec63  moving up: stop at the upper limit
        CMPD   ,S                       ; E54A 10a3e4
        BCS    loc_E5B1                 ; E54D 2562  beyond: use the limit
        BRA    loc_E597                 ; E54F 2046
loc_E551
        LDD    ,S                       ; E551 ece4  up into the next screen, not seen in the runs: the view climbs at most to $1E8 / $265. Reversed test as at $E46D
        CMPD   <<$0D,S                  ; E553 10a36d
        BHI    loc_E568                 ; E556 2210
        LDD    view_x                   ; E558 fc0a5f  the present X must be possible in the new screen as well
        CMPD   <$11,S                   ; E55B 10a3e811
        BHI    loc_E568                 ; E55F 2207
        CMPD   <<$0F,S                  ; E561 10a36f  left of its left limit
        BCS    loc_E568                 ; E564 2502
        BRA    loc_E597                 ; E566 202f
loc_E568
        LDD    <<3,S                    ; E568 ec63  entry refused: upper limit of the current screen. Not seen in the runs, see $E551
        BRA    loc_E5B1                 ; E56A 2045
loc_E56C
        LDA    view_y                   ; E56C b60a62  moving down
        CMPA   ,S                       ; E56F a1e4  still in the same screen row
        BNE    loc_E57C                 ; E571 2609
        LDD    <<5,S                    ; E573 ec65  moving down: stop at the lower limit
        CMPD   ,S                       ; E575 10a3e4
        BHI    loc_E5B1                 ; E578 2237  beyond: use the limit
        BRA    loc_E597                 ; E57A 201b
loc_E57C
        LDD    ,S                       ; E57C ece4  moving down into the next screen: refused above its upper limit
        CMPD   <<$0B,S                  ; E57E 10a36b
        BHI    loc_E593                 ; E581 2210
        LDD    view_x                   ; E583 fc0a5f  the present X must be possible in the new screen as well
        CMPD   <$11,S                   ; E586 10a3e811
        BHI    loc_E593                 ; E58A 2207
        CMPD   <<$0F,S                  ; E58C 10a36f  left of its left limit
        BCS    loc_E593                 ; E58F 2502
        BRA    loc_E597                 ; E591 2004
loc_E593
        LDD    <<5,S                    ; E593 ec65  entry refused: lower limit of the current screen. The normal case on the ground: the empty screens below refuse everything
        BRA    loc_E5B1                 ; E595 201a
loc_E597
        LDD    ,S                       ; E597 ece4  take the new position with fraction
        STD    view_next_y              ; E599 fd0a49
        LDA    <<2,S                    ; E59C a662
        STA    view_next_y_frac         ; E59E b70a4b  fraction only on this way
        BRA    loc_E5B9                 ; E5A1 2016
loc_E5A3
        LDD    view_y                   ; E5A3 fc0a62  no movement: next = current
        STD    view_next_y              ; E5A6 fd0a49
        LDA    view_y_frac              ; E5A9 b60a64
        STA    view_next_y_frac         ; E5AC b70a4b
        BRA    loc_E5B9                 ; E5AF 2008
loc_E5B1
        STD    view_next_y              ; E5B1 fd0a49  D = the limit, fraction 0
        CLR    view_next_y_frac         ; E5B4 7f0a4b
        BRA    loc_E5B9                 ; E5B7 2000
loc_E5B9
        LEAS   <$13,S                   ; E5B9 32e813
        RTS                             ; E5BC 39

* Draw the tile columns that view_x -> view_next_x brings into the picture, all rows from view_y to drawn_top. Nothing to do inside one
* tile. Moves view_x and drawn_right. All drawn ranges are first..end, end exclusive, in steps of 16 pixels.
* Stack: +0/+2 first/end X, +4/+6 first/end Y, +8/+$0A current X/Y, +$0C video RAM address, +$0E map address, +$10 map bank
draw_columns
        LDA    <bank_shadow             ; E5BD 963a  the map switches the ROM bank: remember the one of the caller
        PSHS   A                        ; E5BF 3402
        LEAS   <-$12,S                  ; E5C1 32e8ee
        LDD    view_next_x              ; E5C4 fc0a46  tile column of the new left edge
        ANDB   #$F0                     ; E5C7 c4f0
        PSHS   B,A                      ; E5C9 3406
        LDD    view_x                   ; E5CB fc0a5f  tile column of the old left edge
        ANDB   #$F0                     ; E5CE c4f0  compare whole tiles only
        CMPD   ,S++                     ; E5D0 10a3e1
        LBEQ   loc_E6A1                 ; E5D3 102700ca  same column: nothing new
        LDD    view_x                   ; E5D7 fc0a5f
        CMPD   view_next_x              ; E5DA 10b30a46  direction
        BLS    loc_E5F0                 ; E5DE 2310  to the right or up to the tile border
        LDD    view_next_x              ; E5E0 fc0a46  moving left: columns from the new to the old left edge
        ANDB   #$F0                     ; E5E3 c4f0
        STD    ,S                       ; E5E5 ede4
        LDD    view_x                   ; E5E7 fc0a5f
        ANDB   #$F0                     ; E5EA c4f0
        STD    <<2,S                    ; E5EC ed62  end = old left edge
        BRA    loc_E607                 ; E5EE 2017
loc_E5F0
        LDD    drawn_right              ; E5F0 fc0a65  moving right: new columns start at the right edge drawn so far
        ANDB   #$F0                     ; E5F3 c4f0
        STD    ,S                       ; E5F5 ede4  first = right edge drawn so far
        LDD    drawn_right              ; E5F7 fc0a65
        ADDD   view_next_x              ; E5FA f30a46  end = right edge + movement, rounded up to a whole tile
        SUBD   view_x                   ; E5FD b30a5f
        ADDD   #$000F                   ; E600 c3000f  + 15 for the rounding
        ANDB   #$F0                     ; E603 c4f0
        STD    <<2,S                    ; E605 ed62
loc_E607
        LDD    view_y                   ; E607 fc0a62  bottom row
        ANDB   #$F0                     ; E60A c4f0
        STD    <<4,S                    ; E60C ed64
        LDD    drawn_top                ; E60E fc0a68  end = top edge drawn so far
        ANDB   #$F0                     ; E611 c4f0
        STD    <<6,S                    ; E613 ed66
        LDD    ,S                       ; E615 ece4  X loop
        STD    <<8,S                    ; E617 ed68
loc_E619
        LDD    <<4,S                    ; E619 ec64  Y loop: from the bottom up
        STD    <<$0A,S                  ; E61B ed6a
loc_E61D
        LDX    <<8,S                    ; E61D ae68  new screen: work out both addresses from the position
        LDY    <<$0A,S                  ; E61F 10ae6a
        JSR    bg_vram_address          ; E622 bde828  D = address in the background video RAM
        STD    <<$0C,S                  ; E625 ed6c
        JSR    map_address              ; E627 bde7ab  X = map word, A = its ROM bank
        STX    <<$0E,S                  ; E62A af6e
        STA    <$10,S                   ; E62C a7e810
loc_E62F
        LDA    <$10,S                   ; E62F a6e810  loop over the rows inside one screen
        JSR    bank_set_bits            ; E632 bde8fb  map data lies in bank 2 or 3
        LDX    <<$0E,S                  ; E635 ae6e  X = map word
        LDD    ,X                       ; E637 ec84  tile word of the map
        LDX    <<$0C,S                  ; E639 ae6c  D = tile word, X = video RAM
        JSR    map_attr_convert         ; E63B bde972  colour and flip bits to their hardware places
        STD    ,X                       ; E63E ed84  written during the picture; the tile is still outside of the screen
        LDD    <<$0A,S                  ; E640 ec6a
        ADDD   #$0010                   ; E642 c30010  next row
        STD    <<$0A,S                  ; E645 ed6a
        LDD    <<$0A,S                  ; E647 ec6a
        CMPD   <<6,S                    ; E649 10a366  top reached
        BEQ    loc_E66D                 ; E64C 271f
        LDB    <<$0B,S                  ; E64E e66b
        TSTB                            ; E650 5d  next tile up; a new screen starts when the low byte wraps
        BEQ    loc_E61D                 ; E651 27ca  $x00: other screen of the map, other quarter of the video RAM
        LDD    <<$0E,S                  ; E653 ec6e
        SUBD   #$0020                   ; E655 830020  one row up in the map = 16 words back
        STD    <<$0E,S                  ; E658 ed6e
        LDB    <<$0D,S                  ; E65A e66d
        SUBB   #$20                     ; E65C c020  one row up in the video RAM: 16 words back
        STB    <<$0D,S                  ; E65E e76d
        BCC    loc_E62F                 ; E660 24cd  no borrow: same page
        LDA    <<$0C,S                  ; E662 a66c
        DECA                            ; E664 4a  same step in the video RAM, across the 256 byte page
        ANDA   #$F7                     ; E665 84f7
        ORA    #$10                     ; E667 8a10  stay in $3000-$37FF; without effect here, every quarter of the video RAM is left through $E61D
        STA    <<$0C,S                  ; E669 a76c
        BRA    loc_E62F                 ; E66B 20c2
loc_E66D
        LDD    <<8,S                    ; E66D ec68
        ADDD   #$0010                   ; E66F c30010  next column
        STD    <<8,S                    ; E672 ed68
        CMPD   <<2,S                    ; E674 10a362  last column done
        BEQ    loc_E67B                 ; E677 2702
        BRA    loc_E619                 ; E679 209e
loc_E67B
        LDD    view_x                   ; E67B fc0a5f  the drawn edge moves along with the view
        ANDB   #$F0                     ; E67E c4f0  old tile column
        PSHS   B,A                      ; E680 3406
        LDD    view_next_x              ; E682 fc0a46
        ANDB   #$F0                     ; E685 c4f0  new tile column
        ADDD   drawn_right              ; E687 f30a65
        SUBD   ,S++                     ; E68A a3e1  right edge + (new - old)
        STD    drawn_right              ; E68C fd0a65
        LDA    view_next_x_frac         ; E68F b60a48
        STA    drawn_right_frac         ; E692 b70a67
        LDD    view_next_x              ; E695 fc0a46
        STD    view_x                   ; E698 fd0a5f  already here, view_commit_x does it again for the case without a new tile
        LDA    view_next_x_frac         ; E69B b60a48
        STA    view_x_frac              ; E69E b70a61
loc_E6A1
        LEAS   <$12,S                   ; E6A1 32e812
        PULS   A                        ; E6A4 3502
        JSR    bank_set_bits            ; E6A6 bde8fb  bank of the caller
        RTS                             ; E6A9 39

* Draw the tile rows that view_y -> view_next_y brings into the picture, all columns from view_x to drawn_right. Moves view_y and
* drawn_top. Runs after draw_columns, so view_x is the new one. Same stack layout as draw_columns.
draw_rows
        LDA    <bank_shadow             ; E6AA 963a  remember the bank of the caller
        PSHS   A                        ; E6AC 3402
        LEAS   <-$12,S                  ; E6AE 32e8ee
        LDD    view_next_y              ; E6B1 fc0a49  tile row of the new bottom edge
        ANDB   #$F0                     ; E6B4 c4f0
        PSHS   B,A                      ; E6B6 3406
        LDD    view_y                   ; E6B8 fc0a62  tile row of the old bottom edge
        ANDB   #$F0                     ; E6BB c4f0
        CMPD   ,S++                     ; E6BD 10a3e1
        LBEQ   loc_E791                 ; E6C0 102700cd  same row: nothing new
        LDD    view_y                   ; E6C4 fc0a62
        CMPD   view_next_y              ; E6C7 10b30a49  direction
        BLS    loc_E6DD                 ; E6CB 2310  up
        LDD    view_next_y              ; E6CD fc0a49  moving down: rows from the new to the old bottom edge
        ANDB   #$F0                     ; E6D0 c4f0
        STD    <<4,S                    ; E6D2 ed64
        LDD    view_y                   ; E6D4 fc0a62
        ANDB   #$F0                     ; E6D7 c4f0
        STD    <<6,S                    ; E6D9 ed66  end = old bottom edge
        BRA    loc_E6F4                 ; E6DB 2017
loc_E6DD
        LDD    drawn_top                ; E6DD fc0a68  moving up: new rows start at the top edge drawn so far
        ANDB   #$F0                     ; E6E0 c4f0
        STD    <<4,S                    ; E6E2 ed64  first = top edge drawn so far
        LDD    drawn_top                ; E6E4 fc0a68
        ADDD   view_next_y              ; E6E7 f30a49  end = top edge + movement, rounded up to a whole tile
        SUBD   view_y                   ; E6EA b30a62
        ADDD   #$000F                   ; E6ED c3000f  + 15 for the rounding
        ANDB   #$F0                     ; E6F0 c4f0
        STD    <<6,S                    ; E6F2 ed66
loc_E6F4
        LDD    view_x                   ; E6F4 fc0a5f  left column
        ANDB   #$F0                     ; E6F7 c4f0
        STD    ,S                       ; E6F9 ede4
        LDD    drawn_right              ; E6FB fc0a65  end = right edge drawn so far
        ANDB   #$F0                     ; E6FE c4f0
        STD    <<2,S                    ; E700 ed62
        LDD    <<4,S                    ; E702 ec64  Y loop
        STD    <<$0A,S                  ; E704 ed6a
loc_E706
        LDD    ,S                       ; E706 ece4  X loop: from left to right
        STD    <<8,S                    ; E708 ed68
loc_E70A
        LDX    <<8,S                    ; E70A ae68  new screen: work out both addresses from the position
        LDY    <<$0A,S                  ; E70C 10ae6a
        JSR    bg_vram_address          ; E70F bde828  D = address in the background video RAM
        STD    <<$0C,S                  ; E712 ed6c
        JSR    map_address              ; E714 bde7ab  X = map word, A = its ROM bank
        STX    <<$0E,S                  ; E717 af6e
        STA    <$10,S                   ; E719 a7e810
loc_E71C
        LDA    <$10,S                   ; E71C a6e810  loop over the columns inside one screen
        JSR    bank_set_bits            ; E71F bde8fb
        LDX    <<$0E,S                  ; E722 ae6e  X = map word
        LDD    ,X                       ; E724 ec84  tile word of the map
        LDX    <<$0C,S                  ; E726 ae6c  D = tile word, X = video RAM
        JSR    map_attr_convert         ; E728 bde972  colour and flip bits to their hardware places
        STD    ,X                       ; E72B ed84  outside of the visible part
        LDD    <<8,S                    ; E72D ec68
        ADDD   #$0010                   ; E72F c30010  next column
        STD    <<8,S                    ; E732 ed68
        LDD    <<8,S                    ; E734 ec68
        CMPD   <<2,S                    ; E736 10a362  right end reached
        BEQ    loc_E75D                 ; E739 2722  this row is done
        LDB    <<9,S                    ; E73B e669
        TSTB                            ; E73D 5d  next tile to the right; a new screen starts when the low byte wraps
        BEQ    loc_E70A                 ; E73E 27ca  other screen of the map, other quarter of the video RAM
        LDD    <<$0E,S                  ; E740 ec6e
        ADDD   #$0002                   ; E742 c30002  one word on in the map
        STD    <<$0E,S                  ; E745 ed6e
        LDB    <<$0D,S                  ; E747 e66d
        TFR    B,A                      ; E749 1f98  column in the video RAM before the step
        ADDB   #$02                     ; E74B cb02  one word on in the video RAM
        STB    <<$0D,S                  ; E74D e76d
        ANDA   #$1F                     ; E74F 841f
        CMPA   #$1E                     ; E751 811e  right end of the 16 columns: go to the other half of the video RAM
        BNE    loc_E71C                 ; E753 26c7
        LDA    <<$0C,S                  ; E755 a66c  never reached: behind column 15 of the video RAM the low byte of X is 0, so $E73E has already left for $E70A
        EORA   #$02                     ; E757 8802
        STA    <<$0C,S                  ; E759 a76c
        BRA    loc_E71C                 ; E75B 20bf
loc_E75D
        LDD    <<$0A,S                  ; E75D ec6a
        ADDD   #$0010                   ; E75F c30010  next row
        STD    <<$0A,S                  ; E762 ed6a
        CMPD   <<6,S                    ; E764 10a366  last row done
        BEQ    loc_E76B                 ; E767 2702
        BRA    loc_E706                 ; E769 209b
loc_E76B
        LDD    view_y                   ; E76B fc0a62  the drawn edge moves along with the view
        ANDB   #$F0                     ; E76E c4f0  old tile row
        PSHS   B,A                      ; E770 3406
        LDD    view_next_y              ; E772 fc0a49
        ANDB   #$F0                     ; E775 c4f0  new tile row
        ADDD   drawn_top                ; E777 f30a68
        SUBD   ,S++                     ; E77A a3e1  top edge + (new - old)
        STD    drawn_top                ; E77C fd0a68
        LDA    view_next_y_frac         ; E77F b60a4b
        STA    drawn_top_frac           ; E782 b70a6a
        LDD    view_next_y              ; E785 fc0a49
        STD    view_y                   ; E788 fd0a62  already here, view_commit_y does it again for the case without a new tile
        LDA    view_next_y_frac         ; E78B b60a4b
        STA    view_y_frac              ; E78E b70a64
loc_E791
        LEAS   <$12,S                   ; E791 32e812
        PULS   A                        ; E794 3502
        JSR    bank_set_bits            ; E796 bde8fb
        RTS                             ; E799 39

* In: A/B = high bytes of a world X/Y. Out: X = the four scroll limits of that screen (max Y, min Y, min X, max X), A = first byte
* of the record, always 0 and not used. Empty parts of the map give record 0, whose limits refuse every movement into them.
scroll_limits_get
        JSR    world_map_get            ; E79A bde872  A = mission the screen belongs to, B = its number there
        LDX    #scroll_limits_tbl       ; E79D 8eeafa
        LSLA                            ; E7A0 48
        LDX    A,X                      ; E7A1 ae86  table of that mission
        LDA    #$05                     ; E7A3 8605  5 bytes per screen
        MUL                             ; E7A5 3d
        LEAX   D,X                      ; E7A6 308b
        LDA    ,X+                      ; E7A8 a680  skip the unused byte
        RTS                             ; E7AA 39

* In: X/Y = world position. Out: X = address of the map word, A = its bank select bits. The bank is not switched.
map_address
        LEAS   <<-4,S                   ; E7AB 327c
        STX    ,S                       ; E7AD afe4
        STY    <<2,S                    ; E7AF 10af62
        LDA    ,S                       ; E7B2 a6e4  high bytes = screen
        LDB    <<2,S                    ; E7B4 e662
        JSR    world_map_get            ; E7B6 bde872
        JSR    screen_number            ; E7B9 bde898  number inside the mission to number in the map ROM
        LDX    ,S                       ; E7BC aee4  position again
        LDY    <<2,S                    ; E7BE 10ae62  position again, Y
        JSR    map_address_in_screen    ; E7C1 bde7c7
        LEAS   <<4,S                    ; E7C4 3264
        RTS                             ; E7C6 39

* In: X/Y = world position, B = global screen number. Out: X = address of the map word, A = bank select bits
map_address_in_screen
        LEAS   <<-7,S                   ; E7C7 3279
        STX    ,S                       ; E7C9 afe4
        STY    <<2,S                    ; E7CB 10af62
        JSR    screen_address           ; E7CE bde8a4  start of the screen in the ROM
        STY    <<4,S                    ; E7D1 10af64
        STA    <<6,S                    ; E7D4 a766
        LDA    <<1,S                    ; E7D6 a661  column 0-15 from the low byte of X
        LSRA                            ; E7D8 44
        LSRA                            ; E7D9 44
        LSRA                            ; E7DA 44
        LSRA                            ; E7DB 44
        LDB    <<3,S                    ; E7DC e663  row from the low byte of Y
        COMB                            ; E7DE 53  rows are stored from top to bottom, world Y counts upwards
        ANDB   #$F0                     ; E7DF c4f0  row * 16
        PSHS   A                        ; E7E1 3402
        ADDB   ,S+                      ; E7E3 ebe0  row * 16 + column
        CLRA                            ; E7E5 4f
        LSLB                            ; E7E6 58  2 bytes per tile
        ROLA                            ; E7E7 49
        ADDD   <<4,S                    ; E7E8 e364
        TFR    D,X                      ; E7EA 1f01
        LDA    <<6,S                    ; E7EC a666  bank select bits
        LEAS   <<7,S                    ; E7EE 3267
        RTS                             ; E7F0 39

* No caller: draw screen B as a whole into the video RAM quarter A (0-3). A test aid from before draw_columns / draw_rows.
draw_screen_unused
        PSHS   Y,X,B,A                  ; E7F1 3436  X keeps the two arguments
        TFR    D,X                      ; E7F3 1f01
        LDA    <bank_shadow             ; E7F5 963a
        PSHS   A                        ; E7F7 3402
        TFR    X,D                      ; E7F9 1f10
        LEAS   <<-3,S                   ; E7FB 327d
        STA    ,S                       ; E7FD a7e4
        STB    <<1,S                    ; E7FF e761
        JSR    screen_address           ; E801 bde8a4  Y = map words, A = bank bits
        JSR    bank_set_bits            ; E804 bde8fb
        LDA    ,S                       ; E807 a6e4
        LSLA                            ; E809 48  quarter * $200
        CLRB                            ; E80A 5f
        ADDD   #$3000                   ; E80B c33000  quarters in the order of the video RAM, not of the picture
        TFR    D,X                      ; E80E 1f01
        CLR    <<2,S                    ; E810 6f62  256 tiles
loc_E812
        LDD    ,Y++                     ; E812 eca1  next map word
        JSR    map_attr_convert         ; E814 bde972
        STD    ,X++                     ; E817 ed81
        INC    <<2,S                    ; E819 6c62
        BNE    loc_E812                 ; E81B 26f5
        LEAS   <<3,S                    ; E81D 3263
        PULS   A                        ; E81F 3502
        STA    <bank_shadow             ; E821 973a  redundant, bank_set_bits works out and stores the same value
        JSR    bank_set_bits            ; E823 bde8fb
        PULS   A,B,X,Y,PC               ; E826 35b6

* In: X/Y = world position. Out: D = address of the tile in the background video RAM. X and Y are kept. Also used for the tiles
* that the mission events change ($FE30).
bg_vram_address
        PSHS   Y,X                      ; E828 3430
        LEAS   <<-6,S                   ; E82A 327a
        STX    ,S                       ; E82C afe4
        STY    <<2,S                    ; E82E 10af62
        LDA    ,S                       ; E831 a6e4  high bytes = screen
        LDB    <<2,S                    ; E833 e662
        JSR    bg_vram_quarter          ; E835 bde855
        ADDD   #$3000                   ; E838 c33000  start of the quarter
        STD    <<4,S                    ; E83B ed64  +4 = start of the quarter
        CLRA                            ; E83D 4f  column * 2 = (X / 16) * 2
        LDB    <<1,S                    ; E83E e661
        LSRB                            ; E840 54
        LSRB                            ; E841 54
        LSRB                            ; E842 54
        ADDD   <<4,S                    ; E843 e364  the callers pass multiples of 16, so b0 stays clear
        STD    <<4,S                    ; E845 ed64
        CLRA                            ; E847 4f
        LDB    <<3,S                    ; E848 e663  row * 32, the top row comes first
        COMB                            ; E84A 53
        ANDB   #$F0                     ; E84B c4f0  row * 16
        LSLB                            ; E84D 58
        ROLA                            ; E84E 49
        ADDD   <<4,S                    ; E84F e364
        LEAS   <<6,S                    ; E851 3266
        PULS   X,Y,PC                   ; E853 35b0

* In: A/B = high bytes of a world X/Y. Out: D = offset of the 512 byte quarter of the video RAM that shows this screen
bg_vram_quarter
        PSHS   X                        ; E855 3410
        ANDA   #$01                     ; E857 8401  odd or even screen column
        LSLA                            ; E859 48
        PSHS   A                        ; E85A 3402
        ANDB   #$01                     ; E85C c401  odd or even screen row
        ORB    ,S+                      ; E85E eae0
        LDX    #bg_quarter_tbl          ; E860 8ee868
        LDA    B,X                      ; E863 a685
        CLRB                            ; E865 5f
        PULS   X,PC                     ; E866 3590

* High byte of the offset, index = X bit 8 * 2 + Y bit 8. The video RAM holds 2 x 2 screens: $3000 upper left, $3200 upper right,
* $3400 lower left, $3600 lower right
bg_quarter_tbl
        FCB    $04,$00,$06,$02          ; E868  even Y = lower half

* Not referenced; the bytes decode as PSHS X / LDD ,X / PULS X,PC: read the word at X
        FCB    $34,$10,$EC,$84,$35,$90  ; E86C

* In: A/B = high bytes of a world X/Y. Out: A = mission, B = screen number inside the mission (0 = empty). X is kept.
world_map_get
        PSHS   X                        ; E872 3410
        LEAS   <<-2,S                   ; E874 327e
        STA    ,S                       ; E876 a7e4
        STB    <<1,S                    ; E878 e761
        LDX    #world_map               ; E87A 8eea44
        LDD    ,X++                     ; E87D ec81  A = width 28, B = height 6
        DECB                            ; E87F 5a  the top row comes first
        SUBB   <<1,S                    ; E880 e061
        MUL                             ; E882 3d  row * width
        ADDB   ,S                       ; E883 ebe4  + column
        ADCA   #$00                     ; E885 8900
        LDD    D,X                      ; E887 ec8b  only A is used
        TFR    A,B                      ; E889 1f89  split mmmsssss
        ANDA   #$E0                     ; E88B 84e0
        LSRA                            ; E88D 44  mission bits down to b2-b0
        LSRA                            ; E88E 44
        LSRA                            ; E88F 44
        LSRA                            ; E890 44
        LSRA                            ; E891 44
        ANDB   #$1F                     ; E892 c41f  screen number
        LEAS   <<2,S                    ; E894 3262
        PULS   X,PC                     ; E896 3590

* In: A = mission, B = screen in the mission. Out: B = global screen number (index into screen_address_tbl)
screen_number
        PSHS   X                        ; E898 3410
        LDX    #screen_number_tbl       ; E89A 8eec24
        LSLA                            ; E89D 48  table of the mission
        LDX    A,X                      ; E89E ae86
        LDB    B,X                      ; E8A0 e685
        PULS   X,PC                     ; E8A2 3590

* In: B = global screen number. Out: A = bank select bits, Y = address of the 16 x 16 map words ($200 bytes)
screen_address
        PSHS   X                        ; E8A4 3410
        LDX    #screen_address_tbl      ; E8A6 8eec66
        CLRA                            ; E8A9 4f
        LSLB                            ; E8AA 58  word index
        ROLA                            ; E8AB 49
        LDD    D,X                      ; E8AC ec8b
        PSHS   A                        ; E8AE 3402  bank select bits
        TFR    B,A                      ; E8B0 1f98  page number * $200
        LSLA                            ; E8B2 48
        CLRB                            ; E8B3 5f
        ADDD   #$4000                   ; E8B4 c34000  $200 bytes per screen
        TFR    D,Y                      ; E8B7 1f02  Y = start of the block
        PULS   A                        ; E8B9 3502
        PULS   X,PC                     ; E8BB 3590

* No caller: D = word at the address returned by block_address, read after the bank has been put back
block_read_unused
        PSHS   Y,X                      ; E8BD 3430
        JSR    block_address            ; E8BF bde8c8
        TFR    D,X                      ; E8C2 1f01
        LDD    ,X                       ; E8C4 ec84
        PULS   X,Y,PC                   ; E8C6 35b0

* No caller but the routine above. Like map_address_in_screen, but for 16 bytes per tile: format of an older map
block_address
        PSHS   Y,X                      ; E8C8 3430
        LDA    <bank_shadow             ; E8CA 963a
        PSHS   A                        ; E8CC 3402
        LEAS   <<-6,S                   ; E8CE 327a
        STX    ,S                       ; E8D0 afe4
        STY    <<2,S                    ; E8D2 10af62
        JSR    screen_address           ; E8D5 bde8a4
        STY    <<4,S                    ; E8D8 10af64
        JSR    bank_set_bits            ; E8DB bde8fb
        LDA    <<1,S                    ; E8DE a661  column 0-15
        LSRA                            ; E8E0 44
        LSRA                            ; E8E1 44
        LSRA                            ; E8E2 44
        LSRA                            ; E8E3 44
        PSHS   A                        ; E8E4 3402
        LDB    <<3,S                    ; E8E6 e663  row, counted from the top
        COMB                            ; E8E8 53
        ANDB   #$F0                     ; E8E9 c4f0
        ADDB   ,S+                      ; E8EB ebe0  row * 16 + column
        LDA    #$10                     ; E8ED 8610  16 bytes per item
        MUL                             ; E8EF 3d
        ADDD   <<4,S                    ; E8F0 e364
        LEAS   <<6,S                    ; E8F2 3266
        PULS   A                        ; E8F4 3502
        JSR    bank_set_bits            ; E8F6 bde8fb  bank of the caller
        PULS   X,Y,PC                   ; E8F9 35b0

* In: A = bank select bits in b7-b5. Set the ROM bank, keep the other bits of the port (scroll high bits, flip, sprite CPU). A is lost.
bank_set_bits
        ANDA   #$E0                     ; E8FB 84e0
        PSHS   A                        ; E8FD 3402
        LDA    <bank_shadow             ; E8FF 963a
        ANDA   #$1F                     ; E901 841f  b7-b5 away
        ORA    ,S+                      ; E903 aae0
        STA    <bank_shadow             ; E905 973a  always change the shadow first
        STA    IO_BANKSWITCH            ; E907 b73808
        RTS                             ; E90A 39

* Called by the NMI: write the scroll registers when scroll_regs_request has asked for it
scroll_regs_nmi
        LDA    nmi_enable               ; E90B b60e71
        BITA   #$40                     ; E90E 8540  b6 = request
        BEQ    loc_E91D                 ; E910 270b  nothing to do
        JSR    scroll_regs_write        ; E912 bde91e  X, Y and the two high bits
        LDA    nmi_enable               ; E915 b60e71
        ANDA   #$BF                     ; E918 84bf  done
        STA    nmi_enable               ; E91A b70e71
loc_E91D
        RTS                             ; E91D 39

* view_x / view_y to the scroll registers; Y is written as $100 - view_y because the hardware counts Y downwards
scroll_regs_write
        LDD    view_x                   ; E91E fc0a5f
        STB    IO_SCROLLX_LO            ; E921 f73809  X low byte
        ANDA   #$01                     ; E924 8401  X bit 8
        PSHS   A                        ; E926 3402
        LDD    #$0100                   ; E928 cc0100  $100 - view_y
        SUBD   view_y                   ; E92B b30a62
        ANDA   #$01                     ; E92E 8401  Y bit 8
        STB    IO_SCROLLY_LO            ; E930 f7380a  Y low byte
        ANDA   #$01                     ; E933 8401  the same AND once more
        LSLA                            ; E935 48  b0 = X bit 8, b1 = Y bit 8
        ORA    ,S+                      ; E936 aae0
        PSHS   A                        ; E938 3402
        LDA    <bank_shadow             ; E93A 963a  keep the bank and the other bits
        ANDA   #$FC                     ; E93C 84fc
        ORA    ,S+                      ; E93E aae0
        STA    <bank_shadow             ; E940 973a
        STA    IO_BANKSWITCH            ; E942 b73808  high bits and bank in one write
        RTS                             ; E945 39

* Ask the NMI to write the scroll registers (nmi_enable b6). Called at the end of every scroll_update
scroll_regs_request
        LDA    nmi_enable               ; E946 b60e71
        ORA    #$40                     ; E949 8a40
        STA    nmi_enable               ; E94B b70e71
        RTS                             ; E94E 39

* D = -D
negate_d
        COMA                            ; E94F 43
        COMB                            ; E950 53
        ADDD   #$0001                   ; E951 c30001
        RTS                             ; E954 39

* No caller: add the signed word D to the 24 bit value at Y
add_24_unused
        PSHS   A                        ; E955 3402
        ADDD   <<1,Y                    ; E957 e321
        STD    <<1,Y                    ; E959 ed21  low 16 bits; the carry survives PULS and SEX
        PULS   B                        ; E95B 3504  carry of the low word goes into the high byte
        SEX                             ; E95D 1d  sign extension of the high byte of D
        ADCA   #$00                     ; E95E 8900
        ADDA   ,Y                       ; E960 aba4
        STA    ,Y                       ; E962 a7a4
        RTS                             ; E964 39

* No function: saves and restores the registers. Only the stub $FDFF leads here, and nobody calls it
dummy_e965
        PSHS   U,Y,X,B,A                ; E965 3476
        PULS   A,B,X,Y,U,PC             ; E967 35f6

* No caller: D = D * 16
shift_d_4_unused
        LSLB                            ; E969 58
        ROLA                            ; E96A 49
        LSLB                            ; E96B 58
        ROLA                            ; E96C 49
        LSLB                            ; E96D 58
        ROLA                            ; E96E 49
        LSLB                            ; E96F 58
        ROLA                            ; E970 49
        RTS                             ; E971 39

* In: A/B = map word. Out: A = attribute for the video RAM, B unchanged. b7 flip, b6-b4 colour row, b2-b0 tile bits 10-8
map_attr_convert
        PSHS   B                        ; E972 3404
        TFR    A,B                      ; E974 1f89  split the attribute
        ANDB   #$07                     ; E976 c407  b2-b0: upper bits of the tile number
        PSHS   B                        ; E978 3404
        ANDA   #$F0                     ; E97A 84f0  b7 flip, b6-b4 palette row
        LSRA                            ; E97C 44  hardware: b6 flip, b5-b3 palette row
        ORA    ,S+                      ; E97D aae0
        PULS   B                        ; E97F 3504
        RTS                             ; E981 39

* Choose the background palette set by view_x (bg_region_tbl) and load it when it changes. Each step changes rows that no visible
* tile uses at that moment, so the exchange is not seen.
bg_palette_by_x
        LEAS   <<-1,S                   ; E982 327f
        CLR    ,S                       ; E984 6fe4
loc_E986
        LDB    ,S                       ; E986 e6e4  count the records that start at or before view_x
        LSLB                            ; E988 58
        LSLB                            ; E989 58
        LDX    #bg_region_tbl           ; E98A 8eea14
        LEAX   B,X                      ; E98D 3085
        LDD    view_x                   ; E98F fc0a5f
        CMPD   >0,X                     ; E992 10a3890000  first X of the record
        BCS    loc_E99D                 ; E997 2504  this record starts further right
        INC    ,S                       ; E999 6ce4
        BRA    loc_E986                 ; E99B 20e9  next record; the last one starts at $FFFF
loc_E99D
        LDB    ,S                       ; E99D e6e4
        DECB                            ; E99F 5a  the last record that starts at or before view_x
        STB    view_region              ; E9A0 f70a5b
        CMPB   >3,X                     ; E9A3 e1890003  meant to skip when nothing changed, but X points to the record behind; the values never match, the next test does the job
        BEQ    loc_E9CB                 ; E9A7 2722
        LSLB                            ; E9A9 58  4 bytes per record
        LSLB                            ; E9AA 58
        LDX    #bg_region_tbl           ; E9AB 8eea14
        LEAX   B,X                      ; E9AE 3085
        LDB    >3,X                     ; E9B0 e6890003  palette set of the region
        CMPB   bg_pal_cur               ; E9B4 f10a5e
        BEQ    loc_E9CB                 ; E9B7 2712  already in use
        STB    bg_pal_new               ; E9B9 f70a5d
        JSR    bg_palette_change        ; E9BC bde9ce  queue the rows
        LDA    bg_pal_new               ; E9BF b60a5d
        STA    bg_pal_cur               ; E9C2 b70a5e
        LDB    view_region              ; E9C5 f60a5b
        STB    view_region_old          ; E9C8 f70a5c  written only
loc_E9CB
        LEAS   <<1,S                    ; E9CB 3261
        RTS                             ; E9CD 39

* Queue the background palette rows that differ between the sets bg_pal_cur and bg_pal_new; the NMI writes them. At most 8 of the 16
* places of the row queue are needed.
bg_palette_change
        LEAS   <<-1,S                   ; E9CE 327f
        LDA    #$81                     ; E9D0 8681  whole row of 16 colours, background plane ($1100)
        STA    <tmp2                    ; E9D2 9702
        LDX    #pal_sets_bg             ; E9D4 8ef215  X = row pointers of the new set (16 bytes per set)
        CLRA                            ; E9D7 4f
        LDB    bg_pal_new               ; E9D8 f60a5d  set number * 16
        LSLB                            ; E9DB 58
        ROLA                            ; E9DC 49  shift through A and B: 16 bit
        LSLB                            ; E9DD 58
        ROLA                            ; E9DE 49
        LSLB                            ; E9DF 58
        ROLA                            ; E9E0 49
        LSLB                            ; E9E1 58
        ROLA                            ; E9E2 49
        LEAX   D,X                      ; E9E3 308b
        LDY    #pal_sets_bg             ; E9E5 108ef215  Y = row pointers of the old set
        CLRA                            ; E9E9 4f  set number * 16
        LDB    bg_pal_cur               ; E9EA f60a5e
        LSLB                            ; E9ED 58
        ROLA                            ; E9EE 49  shift through A and B: 16 bit
        LSLB                            ; E9EF 58
        ROLA                            ; E9F0 49
        LSLB                            ; E9F1 58
        ROLA                            ; E9F2 49
        LSLB                            ; E9F3 58
        ROLA                            ; E9F4 49
        LEAY   D,Y                      ; E9F5 31ab
        CLR    ,S                       ; E9F7 6fe4  row 0-7
loc_E9F9
        LDD    ,X++                     ; E9F9 ec81  row pointers of both sets
        CMPD   ,Y++                     ; E9FB 10a3a1  same row in both sets: nothing to do
        BEQ    loc_EA09                 ; E9FE 2709
        STD    <tmp0                    ; EA00 dd00  tmp0 = the 16 colours
        LDA    ,S                       ; EA02 a6e4
        STA    <tmp3                    ; EA04 9703  row number
        JSR    far_palette_queue_add    ; EA06 bdfe89  bank 0 is always selected while the main loop scrolls
loc_EA09
        INC    ,S                       ; EA09 6ce4
        LDB    ,S                       ; EA0B e6e4
        CMPB   #$08                     ; EA0D c108  8 rows
        BNE    loc_E9F9                 ; EA0F 26e8
        LEAS   <<1,S                    ; EA11 3261
        RTS                             ; EA13 39

* Regions of the world: first X (word), number of the region (not read), background palette set. The first X lies 4 pixels or more in
* front of the screen that needs the new rows.
bg_region_tbl
        FCB    $00,$00,$00,$00          ; EA14  mission 0: shop, garage
        FCB    $01,$FC,$01,$01          ; EA18  brick house begins to leave the picture, yard ahead
        FCB    $03,$FC,$02,$02          ; EA1C  end of mission 0, gate of mission 1 ahead
        FCB    $04,$FC,$03,$03          ; EA20  mission 1
        FCB    $07,$9C,$04,$04          ; EA24  iron stairs are out of the picture
        FCB    $07,$FC,$05,$05          ; EA28  last screen of mission 1, first one of mission 2
        FCB    $08,$8C,$06,$06          ; EA2C  door of the brick house ahead
        FCB    $08,$FC,$07,$07          ; EA30  stone wall and trees ahead
        FCB    $09,$F4,$08,$08          ; EA34  night sky ahead, brick house gone
        FCB    $15,$00,$09,$09          ; EA38  mission 3
        FCB    $19,$6C,$0A,$0B          ; EA3C  last hall: grey gate instead of the fires; set 10 is the title page
        FCB    $FF,$FF,$00,$00          ; EA40  end mark

* World map of all four missions: width, height in screens of 256 x 256 pixels, then one byte per screen, top row first.
* b7-b5 = mission, b4-b0 = screen number in the mission, 0 = none (tile block 0, black)
world_map
        FCB    $1C,$06                  ; EA44  28 x 6 screens
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; EA46  Y 05xx
        FCB    $00,$00,$00,$00,$00,$00,$2B,$27,$2A,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; EA62  Y 04xx; mission 1 at X 06-08
        FCB    $00,$03,$05,$07,$09,$22,$24,$26,$29,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; EA7E  Y 03xx; mission 0 at X 01-04, mission 1 at X 05-08
        FCB    $01,$02,$04,$06,$08,$21,$23,$25,$28,$43,$45,$47,$49,$4B,$4D,$4F,$51,$53,$55,$57,$59,$00,$00,$00,$00,$00,$67,$69 ; EA9A  Y 02xx; mission 0, 1, 2 (X 09-14), 3 (X 1A, 1B)
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$41,$42,$44,$46,$48,$4A,$4C,$4E,$50,$52,$54,$56,$58,$61,$62,$63,$64,$65,$66,$68 ; EAB6  Y 01xx; mission 2 (X 08-14), mission 3 (X 15-1B)
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; EAD2  Y 00xx
        FCB    $00,$00,$00,$00          ; EAEE  behind the last row, not used

* Start position per mission, high bytes of X and Y (the lower left corner of the view). Used for missions 0 and 3
view_start_tbl
        FCB    $00,$02                  ; EAF2  mission 0: $0000, $0200
        FCB    $05,$02                  ; EAF4  mission 1: never read, the view comes from mission 0
        FCB    $08,$01                  ; EAF6  mission 2: never read, the view comes down with the lift
        FCB    $15,$01                  ; EAF8  mission 3: $1500, $0100

* Scroll limits per mission, 5 bytes per screen, index = number of the screen: unused, max Y, min Y, min X, max X of view_y / view_x.
* Only low bytes, the high byte is that of the screen. The scroll areas (b0:4FBA) limit X further.
scroll_limits_tbl
        FDB    scroll_limits_m0         ; EAFA  9 screens
        FDB    scroll_limits_m1         ; EAFC  11 screens
        FDB    scroll_limits_m2         ; EAFE  25 screens
        FDB    scroll_limits_m3         ; EB00  9 screens
scroll_limits_m0
        FCB    $00,$7F,$7F,$7F,$7F      ; EB02  empty part of the map: limit $7F refuses every movement into it
        FCB    $00,$00,$00,$00,$FF      ; EB07  screen 1 at 00xx,02xx: view_y up to $0200
        FCB    $00,$10,$00,$00,$FF      ; EB0C  screen 2 at 01xx,02xx: view_y up to $0210
        FCB    $00,$00,$00,$00,$FF      ; EB11  screen 3 at 01xx,03xx: view_y up to $0300
        FCB    $00,$10,$00,$00,$FF      ; EB16  screen 4 at 02xx,02xx: view_y up to $0210
        FCB    $00,$00,$00,$00,$FF      ; EB1B  screen 5 at 02xx,03xx: view_y up to $0300
        FCB    $00,$10,$00,$00,$FF      ; EB20  screen 6 at 03xx,02xx: view_y up to $0210
        FCB    $00,$00,$00,$00,$FF      ; EB25  screen 7 at 03xx,03xx: view_y up to $0300
        FCB    $00,$10,$00,$00,$FF      ; EB2A  screen 8 at 04xx,02xx: view_y up to $0210
        FCB    $00,$00,$00,$00,$FF      ; EB2F  screen 9 at 04xx,03xx: view_y up to $0300
scroll_limits_m1
        FCB    $00,$7F,$7F,$7F,$7F      ; EB34  empty part of the map: limit $7F refuses every movement into it
        FCB    $00,$34,$00,$00,$FF      ; EB39  screen 1 at 05xx,02xx: view_y up to $0234
        FCB    $00,$FF,$00,$00,$FF      ; EB3E  screen 2 at 05xx,03xx
        FCB    $00,$D0,$00,$00,$FF      ; EB43  screen 3 at 06xx,02xx: view_y up to $02D0
        FCB    $00,$FF,$00,$00,$FF      ; EB48  screen 4 at 06xx,03xx
        FCB    $00,$D0,$00,$00,$FF      ; EB4D  screen 5 at 07xx,02xx: view_y up to $02D0
        FCB    $00,$FF,$00,$00,$FF      ; EB52  screen 6 at 07xx,03xx
        FCB    $00,$FF,$00,$00,$FF      ; EB57  screen 7 at 07xx,04xx
        FCB    $00,$D0,$00,$00,$FF      ; EB5C  screen 8 at 08xx,02xx: view_y up to $02D0
        FCB    $00,$FF,$00,$00,$FF      ; EB61  screen 9 at 08xx,03xx
        FCB    $00,$FF,$00,$00,$FF      ; EB66  screen 10 at 08xx,04xx
        FCB    $00,$FF,$00,$00,$FF      ; EB6B  screen 11 at 06xx,04xx
scroll_limits_m2
        FCB    $00,$7F,$7F,$7F,$7F      ; EB70  empty part of the map: limit $7F refuses every movement into it
        FCB    $00,$FF,$80,$00,$FF      ; EB75  screen 1 at 08xx,01xx: from $0180
        FCB    $00,$80,$80,$00,$FF      ; EB7A  screen 2 at 09xx,01xx: view_y up to $0180, from $0180
        FCB    $00,$FF,$80,$00,$FF      ; EB7F  screen 3 at 09xx,02xx: from $0280
        FCB    $00,$80,$80,$00,$FF      ; EB84  screen 4 at 0Axx,01xx: view_y up to $0180, from $0180
        FCB    $00,$FF,$80,$00,$FF      ; EB89  screen 5 at 0Axx,02xx: from $0280
        FCB    $00,$80,$80,$00,$FF      ; EB8E  screen 6 at 0Bxx,01xx: view_y up to $0180, from $0180
        FCB    $00,$FF,$80,$00,$FF      ; EB93  screen 7 at 0Bxx,02xx: from $0280
        FCB    $00,$80,$80,$00,$FF      ; EB98  screen 8 at 0Cxx,01xx: view_y up to $0180, from $0180
        FCB    $00,$FF,$80,$00,$FF      ; EB9D  screen 9 at 0Cxx,02xx: from $0280
        FCB    $00,$80,$80,$00,$FF      ; EBA2  screen 10 at 0Dxx,01xx: view_y up to $0180, from $0180
        FCB    $00,$FF,$80,$00,$FF      ; EBA7  screen 11 at 0Dxx,02xx: from $0280
        FCB    $00,$80,$80,$00,$FF      ; EBAC  screen 12 at 0Exx,01xx: view_y up to $0180, from $0180
        FCB    $00,$FF,$80,$00,$FF      ; EBB1  screen 13 at 0Exx,02xx: from $0280
        FCB    $00,$80,$80,$00,$FF      ; EBB6  screen 14 at 0Fxx,01xx: view_y up to $0180, from $0180
        FCB    $00,$FF,$80,$00,$FF      ; EBBB  screen 15 at 0Fxx,02xx: from $0280
        FCB    $00,$80,$00,$00,$FF      ; EBC0  screen 16 at 10xx,01xx: view_y up to $0180
        FCB    $00,$FF,$80,$00,$FF      ; EBC5  screen 17 at 10xx,02xx: from $0280
        FCB    $00,$FF,$00,$00,$FF      ; EBCA  screen 18 at 11xx,01xx
        FCB    $00,$00,$00,$00,$FF      ; EBCF  screen 19 at 11xx,02xx: view_y up to $0200
        FCB    $00,$FF,$00,$00,$FF      ; EBD4  screen 20 at 12xx,01xx
        FCB    $00,$00,$00,$00,$88      ; EBD9  screen 21 at 12xx,02xx: view_y up to $0200, view_x up to $1288
        FCB    $00,$FF,$00,$00,$88      ; EBDE  screen 22 at 13xx,01xx: view_x up to $1388
        FCB    $00,$00,$00,$00,$FF      ; EBE3  screen 23 at 13xx,02xx: view_y up to $0200
        FCB    $00,$FF,$00,$00,$00      ; EBE8  screen 24 at 14xx,01xx: view_x up to $1400
        FCB    $00,$00,$00,$00,$00      ; EBED  screen 25 at 14xx,02xx: view_y up to $0200, view_x up to $1400
scroll_limits_m3
        FCB    $00,$7F,$7F,$7F,$7F      ; EBF2  empty part of the map: limit $7F refuses every movement into it
        FCB    $00,$00,$00,$00,$FF      ; EBF7  screen 1 at 15xx,01xx: view_y up to $0100
        FCB    $00,$00,$00,$00,$FF      ; EBFC  screen 2 at 16xx,01xx: view_y up to $0100
        FCB    $00,$00,$00,$00,$FF      ; EC01  screen 3 at 17xx,01xx: view_y up to $0100
        FCB    $00,$00,$00,$00,$FF      ; EC06  screen 4 at 18xx,01xx: view_y up to $0100
        FCB    $00,$00,$00,$00,$FF      ; EC0B  screen 5 at 19xx,01xx: view_y up to $0100
        FCB    $00,$57,$00,$00,$B0      ; EC10  screen 6 at 1Axx,01xx: view_y up to $0157, view_x up to $1AB0
        FCB    $00,$00,$00,$00,$B0      ; EC15  screen 7 at 1Axx,02xx: view_y up to $0200, view_x up to $1AB0
        FCB    $00,$FF,$00,$00,$00      ; EC1A  screen 8 at 1Bxx,01xx: view_x up to $1B00
        FCB    $00,$00,$00,$00,$00      ; EC1F  screen 9 at 1Bxx,02xx: view_y up to $0200, view_x up to $1B00

* Global screen number (index into screen_address_tbl) for the screens of each mission, index = number inside the mission
screen_number_tbl
        FDB    screen_numbers_m0        ; EC24
        FDB    screen_numbers_m1        ; EC26
        FDB    screen_numbers_m2        ; EC28
        FDB    screen_numbers_m3        ; EC2A
screen_numbers_m0
        FCB    $00,$01,$02,$03,$04,$05,$06,$07,$08,$09 ; EC2C
screen_numbers_m1
        FCB    $00,$0A,$0B,$0C,$0D,$0E,$0F,$10,$11,$12,$13,$00 ; EC36  10 blocks for 11 screens: entry 11 (sky above X 06xx) uses the empty block 0
screen_numbers_m2
        FCB    $00,$14,$15,$16,$17,$18,$19,$1A,$1B,$1C,$1E,$1D,$1F,$20,$21,$22 ; EC42  entries 10 and 11 are exchanged
        FCB    $23,$24,$25,$26,$27,$28,$29,$2A,$2B,$2C ; EC52  screens 16-25
screen_numbers_m3
        FCB    $2C,$2D,$2E,$2F,$30,$31,$32,$33,$34,$35 ; EC5C  entry 0 is wrong ($2C, the last block of mission 2) but never asked for: empty map bytes are 0 and count as mission 0

* per global screen: bank select bits ($40 = bank 2, $60 = bank 3), page of $200 bytes from $4000 on
screen_address_tbl
        FCB    $40,$00,$40,$01,$40,$02,$40,$03,$40,$04,$40,$05,$40,$06,$40,$07 ; EC66  blocks 0-7: empty, mission 0
        FCB    $40,$08,$40,$09,$40,$0A,$40,$0B,$40,$0C,$40,$0D,$40,$0E,$40,$0F ; EC76  blocks 8-F: mission 0, mission 1 from $0A on
        FCB    $40,$10,$40,$11,$40,$12,$40,$13,$40,$14,$40,$15,$40,$16,$40,$17 ; EC86  blocks 10-17: mission 1, mission 2 from $14 on
        FCB    $40,$18,$40,$19,$40,$1A,$40,$1B,$40,$1C,$40,$1D,$40,$1E,$40,$1F ; EC96  blocks 18-1F: mission 2; end of bank 2
        FCB    $60,$00,$60,$01,$60,$02,$60,$03,$60,$04,$60,$05,$60,$06,$60,$07 ; ECA6  blocks 20-27: mission 2
        FCB    $60,$08,$60,$09,$60,$0A,$60,$0B,$60,$0C,$60,$0D,$60,$0E,$60,$0F ; ECB6  blocks 28-2F: mission 2, mission 3 from $2D on
        FCB    $60,$10,$60,$11,$60,$12,$60,$13,$60,$14,$60,$15,$60,$16,$60,$17 ; ECC6  blocks 30-37: mission 3 up to $35; 36 and above have no map data
        FCB    $60,$18,$60,$19,$60,$1A,$60,$1B,$60,$1C,$60,$1D,$60,$1E,$60,$1F ; ECD6  blocks 38-3F: not used, the ROM holds code there
