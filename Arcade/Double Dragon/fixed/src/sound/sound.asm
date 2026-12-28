* sound - starts at $8000

* Sound CPU. One 6809 plays up to 7 FM tracks of a song, one FM effect on channel 7 and two ADPCM samples.
* Commands arrive in the sound latch: 01-12 song or FM effect (table snd_songs), 80-9A ADPCM sample (table snd_samples),
* F0-F7 stop one channel, FD stop everything, FE stop the effect channel, FF stop the music. Commands 13-7E are not range checked.
* The YM2151 timer A gives a FIRQ every millisecond; it only counts, the main loop does the sequencing.
* Reset, also the target of the unused interrupt vectors.
snd_reset
        ORCC   #$50                     ; 8000 1a50  no interrupts until snd_init has cleared the RAM
        LDS    #$0700                   ; 8002 10ce0700  stack below $0700, the variables end at $010D
        LBSR   snd_init                 ; 8006 17081d  clear RAM, start timer A
        CLR    <timer_hold              ; 8009 0f74  let the timer interrupt advance the tracks

* Endless loop: one command, then one round over the tracks. About 1900 rounds a second in play.
snd_main_loop
        BSR    snd_dispatch             ; 800B 8d05  execute the command the IRQ has left
        LBSR   snd_tracks_run           ; 800D 170386  run every track that has an event due
        BRA    snd_main_loop            ; 8010 20f9

* Take the pending command and execute it. In: cmd_pending. Out: cmd_cur = 0. While it runs cmd_cur is not 0, which tells the IRQ
* that the driver is busy.
snd_dispatch
        ORCC   #$10                     ; 8012 1a10  IRQ off while the pending command is taken
        LDA    <cmd_pending             ; 8014 960a
        STA    <cmd_cur                 ; 8016 9700  not 0 = busy, seen by the IRQ
        CLR    <cmd_pending             ; 8018 0f0a  the latch IRQ may leave the next one
        ANDCC  #$EF                     ; 801A 1cef
        LDB    <cmd_cur                 ; 801C d600  command 0: nothing has arrived
        BEQ    snd_dispatch_end         ; 801E 2765
        CMPB   #$FF                     ; 8020 c1ff  the stop commands first, highest number first
        LBEQ   snd_stop_music           ; 8022 102702f3  $FF: stop the music
        CMPB   #$FE                     ; 8026 c1fe
        LBEQ   snd_stop_fx              ; 8028 10270321  $FE: stop the effect channel
        CMPB   #$FD                     ; 802C c1fd
        LBEQ   snd_stop_all             ; 802E 102702e2  $FD: stop both
        ANDB   #$F0                     ; 8032 c4f0  F0-FC: the low digit is a channel
        CMPB   #$F0                     ; 8034 c1f0
        LBEQ   snd_stop_one             ; 8036 102702fe  $F0-$FC: stop the channel in the low digit
        LDB    <cmd_cur                 ; 803A d600  b7 set: a sample
        ANDB   #$80                     ; 803C c480
        LBNE   snd_play_sample          ; 803E 102608a3  $80-$EF: ADPCM sample
        LDB    <cmd_cur                 ; 8042 d600  01-7E is a song or effect, 7F does nothing
        CMPB   #$7F                     ; 8044 c17f  b7 is clear from here on
        BCS    snd_start_song           ; 8046 250a  always taken except for 7F
        ANDB   #$80                     ; 8048 c480
        BEQ    snd_dispatch_end         ; 804A 2739  always taken, B is $7F here
        LDB    <cmd_cur                 ; 804C d600  leftover of a build with effects from $80 to $BC; reached by no command because b7 has been sorted out at 803E
        CMPB   #$BD                     ; 804E c1bd  not reached
        BCC    snd_dispatch_end         ; 8050 2433

* Start song or effect cmd_cur: set up all its tracks while the timers stand still.
snd_start_song
        BITB   #$80                     ; 8052 c580  b7: effect of the extended kind
        BNE    snd_fx_ext               ; 8054 2641  never taken, commands with b7 set have left at 803E
        LDA    #$FF                     ; 8056 86ff
        STA    <timer_hold              ; 8058 9774  stop the timers while the tracks are set up
        LBSR   snd_stop_for_new         ; 805A 17029a  stops what is playing; clears cmd_cur if the same song is already on
        LDB    <cmd_cur                 ; 805D d600  0 = this song is playing already
        BEQ    snd_dispatch_end         ; 805F 2724
        CLR    <cur_chan                ; 8061 0f4b  songs use the channels 0, 1, 2 ... in the order of the header
        LSLB                            ; 8063 58  word index
        LDX    #snd_songs               ; 8064 8e9000  word table of song headers, index = command number
        LDY    B,X                      ; 8067 10ae85  Y = header
        LDA    ,Y+                      ; 806A a6a0
        STA    <track_count             ; 806C 9761  header byte 0: number of tracks, b7 set = effect
        ANDA   #$80                     ; 806E 8480  b7 = effect
        BNE    snd_start_fx             ; 8070 2618  effects play one track on channel 7
        LDX    #seq_base                ; 8072 8e000b  X walks over the 8 sequence pointers
loc_8075
        LDA    ,Y+                      ; 8075 a6a0  header byte 1: tempo
        STA    <cur_tempo               ; 8077 9767  same tempo for all tracks of the song

* One track per pass. Y = its entry in the header, X = its seq_base entry.
snd_start_track
        LBSR   snd_track_reset          ; 8079 170238  position 0, first event at the next timer interrupt
        LBSR   snd_track_setup          ; 807C 170070  sequence pointer and first voice
        INC    <cur_chan                ; 807F 0c4b  next channel
        DEC    <track_count             ; 8081 0a61  tracks left
        BNE    snd_start_track          ; 8083 26f4
snd_dispatch_end
        CLR    <timer_hold              ; 8085 0f74  the tracks run again, all in step
        CLR    <cmd_cur                 ; 8087 0f00  idle: the IRQ accepts commands again
        RTS                             ; 8089 39

* An effect is a song with one track that always goes to channel 7. Y = header + 1.
snd_start_fx
        LDA    #$01                     ; 808A 8601  one track
        STA    <track_count             ; 808C 9761
        LDA    #$07                     ; 808E 8607  on channel 7
        STA    <cur_chan                ; 8090 974b
        LDX    #seq_base_7              ; 8092 8e0019  its sequence pointer
        BRA    loc_8075                 ; 8095 20de  on with the tempo byte

* Leftover: start of an effect with a number above $7F. Not reachable, 803E sends those numbers to the ADPCM player.
* It would use a table of 3 byte entries (pointer, priority) at address 0, a place holder in this build.
snd_fx_ext
        ANDB   #$7F                     ; 8097 c47f  no caller path: only from 8054, which is never taken
        LDX    #$0000                   ; 8099 8e0000  the table would be here
        ABX                             ; 809C 3a  3 bytes per entry
        ABX                             ; 809D 3a
        ABX                             ; 809E 3a
        LDY    ,X++                     ; 809F 10ae81  pointer to the header
        LDA    ,X                       ; 80A2 a684  priority
        STA    <fx_prio                 ; 80A4 974d
        LDA    ,Y+                      ; 80A6 a6a0  number of tracks
        STA    <track_count             ; 80A8 9761
        LBSR   snd_fx_ext_prio          ; 80AA 1702ab  priority check
        LDA    <cmd_cur                 ; 80AD 9600  cleared by the priority check when the effect loses
        BEQ    loc_80B8                 ; 80AF 2707
loc_80B1
        LBSR   snd_fx_ext_track         ; 80B1 170007  one track per pass
        DEC    <track_count             ; 80B4 0a61
        BNE    loc_80B1                 ; 80B6 26f9
loc_80B8
        CLR    <cmd_cur                 ; 80B8 0f00  idle again
        RTS                             ; 80BA 39

* Leftover, only called from 80B1: track with its own channel number and raw note flag.
snd_fx_ext_track
        LDD    ,Y++                     ; 80BB eca1  pointer to the track record
        PSHS   Y                        ; 80BD 3420
        TFR    D,Y                      ; 80BF 1f02
        LDB    ,Y                       ; 80C1 e6a4  first byte: b7 = raw notes, b3-b0 channel
        ANDB   #$80                     ; 80C3 c480
        TFR    B,A                      ; 80C5 1f98
        LDB    ,Y+                      ; 80C7 e6a0  the same byte once more for the channel
        ANDB   #$0F                     ; 80C9 c40f
        STB    <cur_chan                ; 80CB d74b
        LDX    #chan_raw                ; 80CD 8e006c
        STA    B,X                      ; 80D0 a785  b7 set: notes are key codes already
        LDA    ,Y+                      ; 80D2 a6a0  tempo of its own for each track
        STA    <cur_tempo               ; 80D4 9767
        LDD    ,Y++                     ; 80D6 eca1  voice
        PSHS   Y                        ; 80D8 3420
        LBSR   snd_voice_load           ; 80DA 170018
        PULS   Y                        ; 80DD 3520
        LDB    <cur_chan                ; 80DF d64b  sequence pointer of the channel
        LSLB                            ; 80E1 58
        LDX    #seq_base                ; 80E2 8e000b
        ABX                             ; 80E5 3a
        LDD    ,Y                       ; 80E6 eca4  the sequence follows in the record
        STD    ,X                       ; 80E8 ed84
        LBSR   snd_track_reset          ; 80EA 1701c7  position 0, timers
        PULS   Y,PC                     ; 80ED 35a0

* Y = track entry of a song header: sequence pointer, voice pointer. X = seq_base entry. Both advance. Falls into snd_voice_load.
snd_track_setup
        LDD    ,Y++                     ; 80EF eca1  start of the sequence
        STD    ,X++                     ; 80F1 ed81
        LDD    ,Y++                     ; 80F3 eca1  first voice in D

* Load the voice (instrument) at D into the YM2151 channel cur_chan. Layout of the $25 bytes: see snd_voice_00.
* Out: chan_con, chan_transpose, op_level, op_vel_curve of the channel; X and Y are kept. The channel is silent until the next level command.
snd_voice_load
        PSHS   Y,X                      ; 80F5 3430
        TFR    D,Y                      ; 80F7 1f02  Y = read pointer in the voice
        LDA    ,Y+                      ; 80F9 a6a0  +0: not 0 = the voice brings LFO values
        BEQ    loc_8102                 ; 80FB 2705  byte 0 is 0: leave the LFO alone, it is shared by all channels
        LBSR   snd_lfo_load             ; 80FD 170084  +1 to +4
        BRA    loc_8106                 ; 8100 2004
loc_8102
        LDA    ,Y++                     ; 8102 a6a1  skip +1 to +4
        LDA    ,Y++                     ; 8104 a6a1
loc_8106
        LDX    #chan_transpose          ; 8106 8e0059
        LDB    <cur_chan                ; 8109 d64b
        LDA    ,Y+                      ; 810B a6a0  voice +5: transpose
        STA    B,X                      ; 810D a785  overwrites what command 86 has added up
        LDA    ,Y                       ; 810F a6a4  +6: feedback and algorithm
        ANDA   #$07                     ; 8111 8407  algorithm 0-7
        LDX    #chan_con                ; 8113 8e0050
        LDB    <cur_chan                ; 8116 d64b
        STA    B,X                      ; 8118 a785  voice +6: algorithm
        ADDB   #$20                     ; 811A cb20  channel register = $20 + channel
        TFR    B,A                      ; 811C 1f98
        LBSR   snd_ym_write_outputs     ; 811E 170087  register $20+channel: outputs, feedback, algorithm
        ADDB   #$10                     ; 8121 cb10  B = $30 + channel
        TFR    B,A                      ; 8123 1f98
        BSR    snd_ym_write_y           ; 8125 8d6b  register $30+channel: key fraction
        ADDB   #$08                     ; 8127 cb08  B = $38 + channel
        TFR    B,A                      ; 8129 1f98
        BSR    snd_ym_write_y           ; 812B 8d65  register $38+channel: LFO sensitivity
        TFR    Y,X                      ; 812D 1f21  the operator routines read through X
        LDA    #$40                     ; 812F 8640  registers $40: detune 1, multiple, 4 operators
        LBSR   snd_ym_write_ops         ; 8131 1700d0
        LDY    #op_vel_curve            ; 8134 108e00ee  X = voice +$0D
        LBSR   snd_vel_curves_copy      ; 8138 1700af  voice +$0D: velocity curves
        LDY    #op_level                ; 813B 108e00ce  X = voice +$11, stays there for 8166
        LBSR   snd_levels_copy          ; 813F 170089  voice +$11: levels
        PSHS   Y,X                      ; 8142 3430  X = levels in the voice, wanted again below
        LDX    #op_level                ; 8144 8e00ce  X = level record of the channel
        LDB    <cur_chan                ; 8147 d64b
        LSLB                            ; 8149 58  4 bytes per channel
        LSLB                            ; 814A 58
        ABX                             ; 814B 3a
        PSHS   X                        ; 814C 3410  for the second call
        LBSR   snd_sub_velocity_max     ; 814E 17063c  take the velocity 31 part off, so the voice data gives the loudest level
        PULS   X                        ; 8151 3510
        LDA    #$82                     ; 8153 8682  velocity 16 is the starting value
        LBSR   snd_add_velocity         ; 8155 1705db
        PULS   X,Y                      ; 8158 3530  back to voice +$11
        LDA    #$60                     ; 815A 8660  total level registers: silent until a level or velocity command sends the real ones
        PSHS   X                        ; 815C 3410  X = +$11
        LDX    #snd_tl_silent           ; 815E 8e8180
        LBSR   snd_ym_write_ops         ; 8161 1700a0
        PULS   X                        ; 8164 3510
        LDA    ,X++                     ; 8166 a681  skip the 4 levels
        LDA    ,X++                     ; 8168 a681  X = voice +$15: attack rates
        LDA    #$80                     ; 816A 8680  registers $80: key scale, attack rate
        LBSR   snd_ym_write_ops         ; 816C 170095
        LDA    #$A0                     ; 816F 86a0  registers $A0: LFO AM enable, decay rate
        LBSR   snd_ym_write_ops         ; 8171 170090
        LDA    #$C0                     ; 8174 86c0  registers $C0: detune 2, sustain rate
        LBSR   snd_ym_write_ops         ; 8176 17008b
        LDA    #$E0                     ; 8179 86e0  registers $E0: sustain level (stored inverted), release rate
        LBSR   snd_ym_write_ops_sl      ; 817B 1700b3
        PULS   X,Y,PC                   ; 817E 35b0  the caller goes on with the header

* Total level $7F for the four operators.
snd_tl_silent
        FCB    $7F,$7F,$7F,$7F          ; 8180

* Four voice bytes to the LFO registers: $18 frequency, $19 amplitude depth, $19 pitch depth (b7 set), $1B waveform.
* There is one LFO for the whole chip: the voice loaded last decides. Falls into snd_ym_write_y for the fourth.
snd_lfo_load
        LDA    #$18                     ; 8184 8618  LFO frequency
        BSR    snd_ym_write_y           ; 8186 8d0a
        LDA    #$19                     ; 8188 8619  amplitude depth, b7 clear
        BSR    snd_ym_write_y           ; 818A 8d06
        LDA    #$19                     ; 818C 8619  pitch depth, same register with b7 set
        BSR    snd_ym_write_y           ; 818E 8d02
        LDA    #$1B                     ; 8190 861b  waveform

* Write the next voice byte (Y, advances) to YM2151 register A, wait until it is taken. FIRQ is held off between address and data,
* because the timer interrupt writes to the chip as well.
snd_ym_write_y
        ORCC   #$40                     ; 8192 1a40  FIRQ off
        STA    IO_YM_ADDR               ; 8194 b72800  register number
        BSR    snd_ym_wait              ; 8197 8d07
        LDA    ,Y+                      ; 8199 a6a0  the voice byte
        STA    IO_YM_DATA               ; 819B b72801
        ANDCC  #$BF                     ; 819E 1cbf  FIRQ on

* Wait until the YM2151 is not busy (b7 of the status). Changes A.
snd_ym_wait
        LDA    IO_YM_DATA               ; 81A0 b62801
        ANDA   #$80                     ; 81A3 8480  b7 = busy
        BNE    snd_ym_wait              ; 81A5 26f9
        RTS                             ; 81A7 39

* As snd_ym_write_y, with b7 and b6 set: both output channels on.
snd_ym_write_outputs
        ORCC   #$40                     ; 81A8 1a40  FIRQ off
        STA    IO_YM_ADDR               ; 81AA b72800  register $20 + channel
        BSR    snd_ym_wait              ; 81AD 8df1
        LDA    ,Y+                      ; 81AF a6a0
        ORA    #$C0                     ; 81B1 8ac0  b7 = right, b6 = left: every voice plays in the middle
        STA    IO_YM_DATA               ; 81B3 b72801
        ANDCC  #$BF                     ; 81B6 1cbf  FIRQ on
        BRA    snd_ym_wait              ; 81B8 20e6

* Leftover code, not reached: ORCC #$40 / STA $2800 / BSR $81A0 / LDA ,Y+ / LSRA / STA $2801 / ANDCC #$BF / BRA $81A0
* (the same write with the data byte halved).
        FCB    $1A,$40,$B7,$28,$00,$8D,$DF,$A6,$A0,$44,$B7,$28,$01,$1C,$BF,$20 ; 81BA
        FCB    $D5                      ; 81CA

* Copy the 4 voice levels at X (0-127), doubled to 0-254, to op_level of the channel (table in Y). X is kept.
snd_levels_copy
        PSHS   X                        ; 81CB 3410
        LDB    <cur_chan                ; 81CD d64b
        EXG    X,Y                      ; 81CF 1e12  X = table, Y = voice
        LSLB                            ; 81D1 58  4 bytes per channel
        LSLB                            ; 81D2 58
        ABX                             ; 81D3 3a
        LDA    ,Y+                      ; 81D4 a6a0  M1
        LSLA                            ; 81D6 48
        STA    ,X+                      ; 81D7 a780
        LDA    ,Y+                      ; 81D9 a6a0  M2
        LSLA                            ; 81DB 48
        STA    ,X+                      ; 81DC a780
        LDA    ,Y+                      ; 81DE a6a0  C1
        LSLA                            ; 81E0 48
        STA    ,X+                      ; 81E1 a780
        LDA    ,Y                       ; 81E3 a6a4  C2
        LSLA                            ; 81E5 48
        STA    ,X                       ; 81E6 a784
        PULS   X,PC                     ; 81E8 3590  X = first level again

* Copy the 4 velocity curve numbers at X (advances) to op_vel_curve of the channel (table in Y).
snd_vel_curves_copy
        LDB    <cur_chan                ; 81EA d64b
        LSLB                            ; 81EC 58  4 bytes per channel
        LSLB                            ; 81ED 58
        EXG    X,Y                      ; 81EE 1e12  X = table, Y = voice
        ABX                             ; 81F0 3a
        LDA    ,Y+                      ; 81F1 a6a0  M1
        STA    ,X+                      ; 81F3 a780
        LDA    ,Y+                      ; 81F5 a6a0  M2
        STA    ,X+                      ; 81F7 a780
        LDA    ,Y+                      ; 81F9 a6a0  C1
        STA    ,X+                      ; 81FB a780
        LDA    ,Y+                      ; 81FD a6a0  C2
        STA    ,X+                      ; 81FF a780
        EXG    X,Y                      ; 8201 1e12  X = behind the curves, at the levels
        RTS                             ; 8203 39

* Write 4 bytes from X (advances) to registers A+channel+0/8/16/24: operators M1, M2, C1, C2. A, B and Y are kept.
snd_ym_write_ops
        LDY    #snd_op_offsets          ; 8204 108e829a  Y = offsets, advanced by each call
        PSHS   Y,B,A                    ; 8208 3426
        BSR    snd_ym_write_op          ; 820A 8d08  M1
        BSR    snd_ym_write_op          ; 820C 8d06  M2
        BSR    snd_ym_write_op          ; 820E 8d04  C1
        BSR    snd_ym_write_op          ; 8210 8d02  C2
        PULS   A,B,Y,PC                 ; 8212 35a6

* One operator: register = A + table (Y) + channel, data from X.
snd_ym_write_op
        PSHS   A                        ; 8214 3402
        ADDA   ,Y+                      ; 8216 aba0  + operator
        ADDA   <cur_chan                ; 8218 9b4b  + channel
        ORCC   #$40                     ; 821A 1a40  FIRQ off
        STA    IO_YM_ADDR               ; 821C b72800
        LBSR   snd_ym_wait              ; 821F 17ff7e
        LDB    ,X+                      ; 8222 e680  data
        STB    IO_YM_DATA               ; 8224 f72801
        ANDCC  #$BF                     ; 8227 1cbf  FIRQ on
        LBSR   snd_ym_wait              ; 8229 17ff74
        NOP                             ; 822C 12  a little more time for the chip
        NOP                             ; 822D 12
        PULS   A                        ; 822E 3502
        RTS                             ; 8230 39

* As snd_ym_write_ops, for the $E0 registers: the high digit (sustain level) is stored inverted in the voice.
snd_ym_write_ops_sl
        LDY    #snd_op_offsets          ; 8231 108e829a  Y = offsets, advanced by each call
        PSHS   Y,B,A                    ; 8235 3426
        BSR    snd_ym_write_op_sl       ; 8237 8d08  M1, M2, C1, C2
        BSR    snd_ym_write_op_sl       ; 8239 8d06
        BSR    snd_ym_write_op_sl       ; 823B 8d04
        BSR    snd_ym_write_op_sl       ; 823D 8d02
        PULS   A,B,Y,PC                 ; 823F 35a6

* One operator of snd_ym_write_ops_sl.
snd_ym_write_op_sl
        PSHS   A                        ; 8241 3402
        ADDA   ,Y+                      ; 8243 aba0  + operator
        ADDA   <cur_chan                ; 8245 9b4b  + channel
        ORCC   #$40                     ; 8247 1a40  FIRQ off
        STA    IO_YM_ADDR               ; 8249 b72800
        LBSR   snd_ym_wait              ; 824C 17ff51
        LDB    ,X+                      ; 824F e680
        COMB                            ; 8251 53  the voice has loud = F, the chip wants loud = 0
        ANDB   #$F0                     ; 8252 c4f0  sustain level
        STB    <inv_tmp                 ; 8254 d763
        LDB    <<-1,X                   ; 8256 e61f  the same byte
        ANDB   #$0F                     ; 8258 c40f  release rate as it is
        ORB    <inv_tmp                 ; 825A da63
        STB    IO_YM_DATA               ; 825C f72801
        ANDCC  #$BF                     ; 825F 1cbf  FIRQ on
        LBSR   snd_ym_wait              ; 8261 17ff3c
        NOP                             ; 8264 12  a little more time for the chip
        NOP                             ; 8265 12
        PULS   A                        ; 8266 3502
        RTS                             ; 8268 39

* Write the 4 levels at X as total level: register value = (255 - level) / 2.
snd_ym_write_tl
        LDY    #snd_op_offsets          ; 8269 108e829a  Y = offsets, advanced by each call
        PSHS   Y,B,A                    ; 826D 3426
        BSR    snd_ym_write_op_tl       ; 826F 8d08  M1, M2, C1, C2
        BSR    snd_ym_write_op_tl       ; 8271 8d06
        BSR    snd_ym_write_op_tl       ; 8273 8d04
        BSR    snd_ym_write_op_tl       ; 8275 8d02
        PULS   A,B,Y,PC                 ; 8277 35a6

* One operator of snd_ym_write_tl.
snd_ym_write_op_tl
        PSHS   A                        ; 8279 3402
        ADDA   ,Y+                      ; 827B aba0  + operator
        ADDA   <cur_chan                ; 827D 9b4b  + channel
        ORCC   #$40                     ; 827F 1a40  FIRQ off
        STA    IO_YM_ADDR               ; 8281 b72800
        LBSR   snd_ym_wait              ; 8284 17ff19
        LDB    ,X+                      ; 8287 e680  level, 255 = loudest
        COMB                            ; 8289 53  the chip wants an attenuation: 0 = loudest
        LSRB                            ; 828A 54  7 bits
        ANDB   #$7F                     ; 828B c47f
        STB    IO_YM_DATA               ; 828D f72801
        ANDCC  #$BF                     ; 8290 1cbf  FIRQ on
        LBSR   snd_ym_wait              ; 8292 17ff0b
        NOP                             ; 8295 12  a little more time for the chip
        NOP                             ; 8296 12
        PULS   A                        ; 8297 3502
        RTS                             ; 8299 39

* Register offsets of the operators M1, M2, C1, C2.
snd_op_offsets
        FCB    $00,$08,$10,$18          ; 829A

* Write the key code at X to register $28+channel.
snd_ym_write_key_code
        LDA    <cur_chan                ; 829E 964b  $28 + channel
        ADDA   #$28                     ; 82A0 8b28
        ORCC   #$40                     ; 82A2 1a40  FIRQ off
        STA    IO_YM_ADDR               ; 82A4 b72800
        LBSR   snd_ym_wait              ; 82A7 17fef6
        LDB    ,X+                      ; 82AA e680
        STB    IO_YM_DATA               ; 82AC f72801
        ANDCC  #$BF                     ; 82AF 1cbf  FIRQ on
        LBRA   snd_ym_wait              ; 82B1 16feec

* Reset loops, position and timers of channel cur_chan and make cmd_cur its owner. cur_tempo = prescaler reload.
snd_track_reset
        PSHS   Y,X                      ; 82B4 3430
        LDX    #loop_a_n                ; 82B6 8e00ae  no loop is running
        LDB    <cur_chan                ; 82B9 d64b
        CLR    B,X                      ; 82BB 6f85
        LDX    #loop_b_n                ; 82BD 8e00be  the same for loop B
        CLR    B,X                      ; 82C0 6f85
        LDX    #seq_pos                 ; 82C2 8e001b
        LSLB                            ; 82C5 58  word index
        ABX                             ; 82C6 3a
        CLR    ,X+                      ; 82C7 6f80  position 0
        CLR    ,X                       ; 82C9 6f84
        LDX    #trk_timer               ; 82CB 8e002b
        LSLB                            ; 82CE 58  4 bytes per channel
        ABX                             ; 82CF 3a
        LDA    #$FF                     ; 82D0 86ff  the prescaler overflows at the next FIRQ
        STA    ,X+                      ; 82D2 a780
        LDA    <cur_tempo               ; 82D4 9667  256 - tempo = FIRQ periods per tick
        STA    ,X+                      ; 82D6 a780
        LDA    #$01                     ; 82D8 8601  one tick to the first event
        STA    ,X+                      ; 82DA a780
        CLR    ,X                       ; 82DC 6f84  nothing due yet
        LDA    <cmd_cur                 ; 82DE 9600  from here on the main loop runs the channel
        LDX    #chan_cmd                ; 82E0 8e0002
        LDB    <cur_chan                ; 82E3 d64b
        STA    B,X                      ; 82E5 a785
        LDX    #gate_timer              ; 82E7 8e0076
        LSLB                            ; 82EA 58
        ADDB   <cur_chan                ; 82EB db4b  3 bytes per channel
        ABX                             ; 82ED 3a
        LDA    <cur_tempo               ; 82EE 9667
        INCA                            ; 82F0 4c  the gate clock is one FIRQ period faster than the tick, so notes end just before the next one
        STA    ,X+                      ; 82F1 a780  prescaler: starts at once, the note sets the ticks
        STA    ,X+                      ; 82F3 a780  prescaler reload
        PULS   X,Y,PC                   ; 82F5 35b0

* Make room for the song or effect cmd_cur. An effect stops channel 7. A song stops the music,
* or sets cmd_cur to 0 when that song is already playing (channel 0 tells: every song owns it until its end).
snd_stop_for_new
        LDB    <cmd_cur                 ; 82F7 d600  header of the new song
        LSLB                            ; 82F9 58
        LDX    #snd_songs               ; 82FA 8e9000
        LDY    B,X                      ; 82FD 10ae85
        LDA    ,Y                       ; 8300 a6a4
        ANDA   #$80                     ; 8302 8480  b7 set = effect, clear = song
        BNE    snd_stop_fx_channel      ; 8304 2649  b7 of the header = effect
        LDA    <chan_cmd                ; 8306 9602  what plays on channel 0
        BEQ    loc_8310                 ; 8308 2706  no music: nothing to stop
        CMPA   <cmd_cur                 ; 830A 9100
        BEQ    loc_8311                 ; 830C 2703  already playing: ignore the command
        BSR    snd_stop_music_keep      ; 830E 8d0b
loc_8310
        RTS                             ; 8310 39
loc_8311
        CLR    <cmd_cur                 ; 8311 0f00  never seen: the IRQ drops the command already unless the song starts between the two tests; tells the caller to do nothing
        RTS                             ; 8313 39

* Command $FD: music and effect channel. Samples play to their end. Because of the error at 834F an effect goes on as well.
snd_stop_all
        BSR    snd_stop_music           ; 8314 8d03  channels 0-6
        BSR    snd_stop_fx              ; 8316 8d35  meant for channel 7
        RTS                             ; 8318 39  back to the main loop

* Command $FF: stop the music, an effect goes on.
snd_stop_music
        CLR    <cmd_cur                 ; 8319 0f00  idle, the IRQ may leave a command

* Stop channels 0-6, cmd_cur is kept.
snd_stop_music_keep
        PSHS   Y,X                      ; 831B 3430
        CLR    <cur_chan                ; 831D 0f4b
        LDX    #chan_cmd                ; 831F 8e0002  X = owner of channel 0
loc_8322
        BSR    snd_stop_if_used         ; 8322 8d0a  advances X
        INC    <cur_chan                ; 8324 0c4b
        LDA    <cur_chan                ; 8326 964b
        CMPA   #$07                     ; 8328 8107  channel 7 belongs to the effects
        BNE    loc_8322                 ; 832A 26f6
        PULS   X,Y,PC                   ; 832C 35b0

* X = chan_cmd entry (advances), cur_chan = its number; release the channel and key it off if it has an owner.
snd_stop_if_used
        LDA    ,X+                      ; 832E a680
        BEQ    loc_8337                 ; 8330 2705  free already
snd_stop_channel
        CLR    <<-1,X                   ; 8332 6f1f  X is one entry too far here: the owner in front of it
        LBSR   snd_key_off              ; 8334 1704c1  key off for cur_chan, the voice fades with its release rate
loc_8337
        RTS                             ; 8337 39

* Commands $F0-$FC: stop channel (command & 15). Above 7 they write past chan_cmd (F8: cmd_pending, F9-FC: the first two sequence
* pointers) and the key off becomes a key on for M1 of channel 0-4. The main CPU sends none of F0-FC: not executed in play.
snd_stop_one
        PSHS   Y,X                      ; 8338 3430
        LDA    <cmd_cur                 ; 833A 9600
        CLR    <cmd_cur                 ; 833C 0f00  idle
        ANDA   #$0F                     ; 833E 840f  channel
        STA    <cur_chan                ; 8340 974b
        LDX    #chan_cmd                ; 8342 8e0002
        CLR    A,X                      ; 8345 6f86  no owner: the sequence stops
        LBSR   snd_key_off              ; 8347 1704ae  and the note ends
        PULS   X,Y                      ; 834A 3530
        RTS                             ; 834C 39

* Command $FE: stop the effect channel.
* The code at 8332 clears X-1, and X is chan_cmd+7 here, not chan_cmd+8: the owner of channel 6 is cleared instead of
* channel 7. Channel 7 is keyed off but its sequence goes on, and music track 6 stops. Also done by every new effect.
snd_stop_fx
        CLR    <cmd_cur                 ; 834D 0f00  idle
snd_stop_fx_channel
        LDX    #cmd_pending             ; 834F 8e000a  FIX drum_track: chan_cmd+8, one past the entry: the owner of channel 7 is cleared
        LDA    #$07                     ; 8352 8607
        STA    <cur_chan                ; 8354 974b  the channel of the key off is right
        BRA    snd_stop_channel         ; 8356 20da

* Leftover, only called from 80AA: compare the priority (fx_prio) of a new effect with the owner of its channel.
snd_fx_ext_prio
        PSHS   Y,X                      ; 8358 3430
        LDA    [,Y]                     ; 835A a6b4  first track record: channel number
        ANDA   #$0F                     ; 835C 840f
        STA    <cur_chan                ; 835E 974b
        LDA    <cur_chan                ; 8360 964b
        LDX    #chan_cmd                ; 8362 8e0002  present owner of the channel
        LDB    A,X                      ; 8365 e686
        BEQ    loc_8387                 ; 8367 271e  nobody: take it
        CMPB   <cmd_cur                 ; 8369 d100  the same effect is playing: may be restarted, see 838C
        BEQ    loc_838C                 ; 836B 271f
        ANDB   #$7F                     ; 836D c47f  entry of the running effect in the table at 0
        LDX    #chan_cmd                ; 836F 8e0002
        ABX                             ; 8372 3a
        ABX                             ; 8373 3a
        ABX                             ; 8374 3a
        LDA    ,X                       ; 8375 a684  its priority
        ANDA   #$7F                     ; 8377 847f
        LDB    <fx_prio                 ; 8379 d64d  priority of the new one
        ANDB   #$7F                     ; 837B c47f
        STB    <fx_prio                 ; 837D d74d
        CMPA   <fx_prio                 ; 837F 914d  lower number = more important
        BCC    loc_8387                 ; 8381 2404
        CLR    <cmd_cur                 ; 8383 0f00  the running one stays: drop the command
        PULS   X,Y,PC                   ; 8385 35b0
loc_8387
        LBSR   snd_key_off              ; 8387 17046e  stop the old note, the caller starts the new effect
        PULS   X,Y,PC                   ; 838A 35b0
loc_838C
        LDA    <fx_prio                 ; 838C 964d  b7 of the priority: may not be started again while it plays
        ANDA   #$80                     ; 838E 8480
        BEQ    loc_8387                 ; 8390 27f5
        CLR    <cmd_cur                 ; 8392 0f00  drop the command
        PULS   X,Y,PC                   ; 8394 35b0

* For each of the 8 channels: execute the event that is due. Also calls the handlers for the effect on channel 7.
snd_tracks_run
        CLR    <cur_chan                ; 8396 0f4b
        LDX    #chan_cmd                ; 8398 8e0002
        LDY    #trk_due                 ; 839B 108e002e  Y = event flag of channel 0
loc_839F
        LDB    ,X+                      ; 839F e680  owner
        BEQ    loc_83A9                 ; 83A1 2706  channel not in use
        LDA    ,Y                       ; 83A3 a6a4  set by the timer interrupt
        BEQ    loc_83A9                 ; 83A5 2702  nothing due
        BSR    snd_track_event          ; 83A7 8d0d  A = flags, B = owner
loc_83A9
        LDA    ,Y++                     ; 83A9 a6a1  next timer record, 4 bytes
        LDA    ,Y++                     ; 83AB a6a1
        INC    <cur_chan                ; 83AD 0c4b
        LDA    <cur_chan                ; 83AF 964b
        CMPA   #$08                     ; 83B1 8108  all channels
        BNE    loc_839F                 ; 83B3 26ea
        RTS                             ; 83B5 39

* B = owner, A = due flags, Y = trk_due entry. b7: gate time over, key off. Any other bit: read the sequence.
* Sequence data: first byte 00-7F = note, second byte = duration in ticks (0 = 8 ticks). Note 0 is a rest.
* First byte 80-89 = command, executed at once, until a note is found:
* 80 mark loop A                  81 mark loop B
* 82 n end of loop A, n passes    83 n end of loop B, n passes   (n = 0: 256 passes)
* 84 pp pp load voice             85 v set the level of the carriers to v
* 86 t add t to the transpose     87 end of the track
* 88 g gate time                  89 v add velocity
snd_track_event
        BITB   #$80                     ; 83B6 c580
        LBNE   snd_ext_track_next       ; 83B8 10260204  never taken in this build, owners are 01-12
        BITA   #$80                     ; 83BC 8580  b7 alone or together with an event
        BEQ    snd_track_next           ; 83BE 270e
        PSHS   A                        ; 83C0 3402  the flags as they were before the key off
        LBSR   snd_key_off              ; 83C2 170433
        PULS   A                        ; 83C5 3502
        ANDA   #$7F                     ; 83C7 847f  rest not 0: an event is due as well
        BNE    snd_track_next           ; 83C9 2603
        STA    ,Y                       ; 83CB a7a4  only the key off was due. An event that has become due since 83A3 is lost here
        RTS                             ; 83CD 39  to the next channel

* Read the sequence of channel cur_chan up to the next note. The handlers of the commands jump back here.
* On the stack: address of the seq_pos entry, Y and X of the caller; the handlers take them off.
snd_track_next
        PSHS   Y,X                      ; 83CE 3430  for the handlers
        LDX    #chan_con                ; 83D0 8e0050
        LDB    <cur_chan                ; 83D3 d64b
        ABX                             ; 83D5 3a
        LDA    ,X                       ; 83D6 a684  the level command must know which operators are carriers
        ANDA   #$07                     ; 83D8 8407
        STA    <cur_con                 ; 83DA 9758
        LDX    #seq_base                ; 83DC 8e000b
        LSLB                            ; 83DF 58  word index
        ABX                             ; 83E0 3a
        TFR    X,Y                      ; 83E1 1f12  Y = seq_base entry
        LDX    #seq_pos                 ; 83E3 8e001b
        ABX                             ; 83E6 3a
        PSHS   X                        ; 83E7 3410  the handlers advance the position through this
        LDD    ,Y                       ; 83E9 eca4
        ADDD   ,X                       ; 83EB e384  sequence address = seq_base + seq_pos
        TFR    D,X                      ; 83ED 1f01
        LDA    ,X                       ; 83EF a684
        BITA   #$80                     ; 83F1 8580  b7 = command
        BEQ    snd_track_note           ; 83F3 2728
        ANDA   #$0F                     ; 83F5 840f  only the low digit is used, not range checked
        LSLA                            ; 83F7 48  word index
        LDY    #snd_track_cmds          ; 83F8 108e8409
        LDB    A,Y                      ; 83FC e6a6  address of the handler
        STB    <jump_ptr                ; 83FE d74e
        INCA                            ; 8400 4c
        LDB    A,Y                      ; 8401 e6a6
        STB    <jump_ptr_lo             ; 8403 d74f
        JMP    [jump_ptr]               ; 8405 6e9f004e  to the handler

* Handlers of the sequence commands $80-$89. On entry X = address of the command, on the stack: seq_pos entry, Y, X.
snd_track_cmds
        FDB    snd_h_mark_a             ; 8409
        FDB    snd_h_mark_b             ; 840B
        FDB    snd_h_loop_a             ; 840D
        FDB    snd_h_loop_b             ; 840F
        FDB    snd_h_voice              ; 8411
        FDB    snd_h_level              ; 8413
        FDB    snd_h_transpose          ; 8415
        FDB    snd_h_end                ; 8417
        FDB    snd_h_gate               ; 8419
        FDB    snd_h_velocity           ; 841B

* Note event.
snd_track_note
        LDA    ,X                       ; 841D a684  note number
        PSHS   A                        ; 841F 3402  kept until the timers are set
        LDA    <<1,X                    ; 8421 a601  duration
        LDX    #gate_timer              ; 8423 8e0076
        LDB    <cur_chan                ; 8426 d64b
        ABX                             ; 8428 3a  3 bytes per channel
        ABX                             ; 8429 3a
        ABX                             ; 842A 3a
        STA    <<2,X                    ; 842B a702  ticks until key off
        BNE    loc_8435                 ; 842D 2606
        LDA    #$20                     ; 842F 8620  duration 0: next event after 8 ticks, key off after 32. Only effects 0F and 10 use it: they end before that and sound until FE
        STA    <<2,X                    ; 8431 a702
        LDA    #$08                     ; 8433 8608
loc_8435
        LDB    <<1,X                    ; 8435 e601  restart the gate prescaler
        STB    ,X                       ; 8437 e784
        LDX    #trk_ticks               ; 8439 8e002d  X = ticks to the next event
        LDB    <cur_chan                ; 843C d64b
        LSLB                            ; 843E 58
        LSLB                            ; 843F 58  4 bytes per channel
        ABX                             ; 8440 3a
        TST    ,X                       ; 8441 6d84  0: the event is executed in time
        BEQ    loc_844F                 ; 8443 270a
        ADDA   ,X                       ; 8445 ab84  ticks that have passed since the event became due are negative here and shorten the note
        BEQ    loc_844B                 ; 8447 2702  exactly as late as the note is long
        BCS    loc_844F                 ; 8449 2504  carry: something is left of the note
loc_844B
        STA    ,X                       ; 844B a784  the delay is as long as the note: leave the event due
        BRA    loc_8453                 ; 844D 2004  due stays set: the next event follows in the next round
loc_844F
        STA    ,X                       ; 844F a784
        CLR    <<1,X                    ; 8451 6f01  nothing due until ticks reaches 0
loc_8453
        PULS   A                        ; 8453 3502  the note
        TSTA                            ; 8455 4d
        BEQ    snd_track_note_end       ; 8456 2723  rest: no key on
        LDB    <cur_chan                ; 8458 d64b
        LDX    #chan_transpose          ; 845A 8e0059
        ADDA   B,X                      ; 845D ab85  signed add in 8 bits
        BCC    loc_8469                 ; 845F 2408  no carry: positive transpose, or a negative one that went below 0
        CMPA   #$5F                     ; 8461 815f  borrow: the sum with a negative transpose is right as it is
        BCS    loc_846F                 ; 8463 250a  inside the table
        LDA    #$01                     ; 8465 8601  not reached: no song has such a high note with a negative transpose
        BRA    loc_846F                 ; 8467 2006
loc_8469
        CMPA   #$5F                     ; 8469 815f  a sum below 0 ends here too, as a large number
        BCS    loc_846F                 ; 846B 2502
        LDA    #$5F                     ; 846D 865f  highest note
loc_846F
        LDX    #snd_key_codes           ; 846F 8e89b7
        TFR    A,B                      ; 8472 1f89  key code from the table
        ABX                             ; 8474 3a
        LBSR   snd_ym_write_key_code    ; 8475 17fe26  YM2151 key code
        LBSR   snd_key_on               ; 8478 170369  does not restart the envelope when the channel is still on
snd_track_note_end
        PULS   Y                        ; 847B 3520  Y = seq_pos entry
        LDD    ,Y                       ; 847D eca4
        ADDD   #$0002                   ; 847F c30002  note and duration
        STD    ,Y                       ; 8482 eda4  next event
        PULS   X,Y,PC                   ; 8484 35b0  back to snd_tracks_run

* Command $81: remember the position behind this byte for loop B.
snd_h_mark_b
        LDX    #loop_b_mark             ; 8486 8e009e
        BRA    loc_848E                 ; 8489 2003

* Command $80: remember the position behind this byte for loop A.
snd_h_mark_a
        LDX    #loop_a_mark             ; 848B 8e008e
loc_848E
        LDB    <cur_chan                ; 848E d64b  word index
        LSLB                            ; 8490 58
        ABX                             ; 8491 3a
        PULS   Y                        ; 8492 3520  Y = seq_pos entry
        LDD    ,Y                       ; 8494 eca4
        ADDD   #$0001                   ; 8496 c30001  behind the command byte
        STD    ,X                       ; 8499 ed84  the mark
        STD    ,Y                       ; 849B eda4  and the new position
        PULS   X,Y                      ; 849D 3530
        LBRA   snd_track_next           ; 849F 16ff2c  next command or note

* Command $83 n: end of loop B.
snd_h_loop_b
        LDB    <<1,X                    ; 84A2 e601  n
        LDY    #loop_b_mark             ; 84A4 108e009e
        LDX    #loop_b_n                ; 84A8 8e00be
        BRA    loc_84B6                 ; 84AB 2009

* Command $82 n: end of loop A. The songs use n = 0 (256 passes) at the end to repeat.
snd_h_loop_a
        LDB    <<1,X                    ; 84AD e601  n
        LDY    #loop_a_mark             ; 84AF 108e008e
        LDX    #loop_a_n                ; 84B3 8e00ae
loc_84B6
        PSHS   B                        ; 84B6 3404  n, B is needed for the channel
        LDB    <cur_chan                ; 84B8 d64b
        ABX                             ; 84BA 3a
        PULS   B                        ; 84BB 3504
        LDA    ,X                       ; 84BD a684  passes left
        BEQ    loc_84D4                 ; 84BF 2713  first arrival: start the counter
        DECA                            ; 84C1 4a  one pass less
        BNE    snd_loop_back            ; 84C2 2615  not the last one: jump back
snd_loop_done
        CLR    ,X                       ; 84C4 6f84  0 = not started, ready for the next time
        PULS   Y                        ; 84C6 3520
        LDD    ,Y                       ; 84C8 eca4
        ADDD   #$0002                   ; 84CA c30002  behind the command
        STD    ,Y                       ; 84CD eda4
        PULS   X,Y                      ; 84CF 3530
        LBRA   snd_track_next           ; 84D1 16fefa
loc_84D4
        DECB                            ; 84D4 5a  n - 1 passes are left (0 becomes 255)
        BEQ    snd_loop_done            ; 84D5 27ed  one pass only: go on
        TFR    B,A                      ; 84D7 1f98
snd_loop_back
        STA    ,X                       ; 84D9 a784  passes left
        LDB    <cur_chan                ; 84DB d64b
        LSLB                            ; 84DD 58
        TFR    Y,X                      ; 84DE 1f21  X = marks
        ABX                             ; 84E0 3a
        LDD    ,X                       ; 84E1 ec84  position of the mark
        PULS   Y                        ; 84E3 3520
        STD    ,Y                       ; 84E5 eda4  go on there
        PULS   X,Y                      ; 84E7 3530
        LBRA   snd_track_next           ; 84E9 16fee2

* Command $84 pp pp: load the voice at pppp. Transpose and algorithm are taken from the voice.
snd_h_voice
        LDA    ,X+                      ; 84EC a680
        LDD    ,X                       ; 84EE ec84  address of the voice
        LBSR   snd_voice_load           ; 84F0 17fc02
        PULS   Y                        ; 84F3 3520
        LDD    ,Y                       ; 84F5 eca4
        ADDD   #$0003                   ; 84F7 c30003  behind the command
        STD    ,Y                       ; 84FA eda4
        PULS   X,Y                      ; 84FC 3530
        LBRA   snd_track_next           ; 84FE 16fecd

* Command $89 v: add the velocity curves at v/8 to the current levels. The levels are not reset first, so repeated commands add up.
snd_h_velocity
        LDA    ,X+                      ; 8501 a680  X at v
        LDA    ,X                       ; 8503 a684  v
        LDX    #op_level                ; 8505 8e00ce
        LDB    <cur_chan                ; 8508 d64b  level record, 4 bytes per channel
        LSLB                            ; 850A 58
        LSLB                            ; 850B 58
        ABX                             ; 850C 3a
        PSHS   X                        ; 850D 3410  for snd_levels_send
        LBSR   snd_add_velocity         ; 850F 170221  levels and curves of the channel
        BRA    snd_levels_send          ; 8512 2011

* Command $85 v: level v (0-255) for the carriers of the algorithm.
snd_h_level
        LDA    ,X+                      ; 8514 a680  X at v
        LDA    ,X                       ; 8516 a684  v
        LDX    #op_level                ; 8518 8e00ce
        LDB    <cur_chan                ; 851B d64b  level record, 4 bytes per channel
        LSLB                            ; 851D 58
        LSLB                            ; 851E 58
        ABX                             ; 851F 3a
        PSHS   X                        ; 8520 3410  for snd_levels_send
        LBSR   snd_set_carrier_level    ; 8522 1701e7

* Send the 4 levels of the record on the stack to the chip and step over the 2 byte command.
snd_levels_send
        PULS   X                        ; 8525 3510
        LDA    #$60                     ; 8527 8660  total level registers
        LBSR   snd_ym_write_tl          ; 8529 17fd3d
        PULS   Y                        ; 852C 3520
        LDD    ,Y                       ; 852E eca4
        ADDD   #$0002                   ; 8530 c30002  behind the command
        STD    ,Y                       ; 8533 eda4
        PULS   X,Y                      ; 8535 3530
        LBRA   snd_track_next           ; 8537 16fe94

* Command $86 t: add t to the transpose of the channel. The songs start with 86 00, voices bring their own value.
snd_h_transpose
        LDA    ,X+                      ; 853A a680
        LDA    ,X                       ; 853C a684  t, signed
        LDX    #chan_transpose          ; 853E 8e0059
        LDB    <cur_chan                ; 8541 d64b
        ADDA   B,X                      ; 8543 ab85  relative, unlike the leftover at 86F3
        STA    B,X                      ; 8545 a785
        PULS   Y                        ; 8547 3520
        LDD    ,Y                       ; 8549 eca4
        ADDD   #$0002                   ; 854B c30002  behind the command
        STD    ,Y                       ; 854E eda4
        PULS   X,Y                      ; 8550 3530
        LBRA   snd_track_next           ; 8552 16fe79

* Command $88 g: gate time. b7-b6 select how much shorter than the tick the gate clock is. With p = FIRQ periods per tick:
* 0 = p/2, 1 = p/4, 2 = p/8, 3 = 5 periods shorter. b5-b0 are not used.
snd_h_gate
        LDA    ,X+                      ; 8555 a680
        LDA    ,X                       ; 8557 a684  g
        ROLA                            ; 8559 49  b7-b6 to b1-b0
        ROLA                            ; 855A 49
        ROLA                            ; 855B 49
        ANDA   #$03                     ; 855C 8403
        LDX    #trk_timer               ; 855E 8e002b
        LDB    <cur_chan                ; 8561 d64b
        LSLB                            ; 8563 58
        LSLB                            ; 8564 58
        ABX                             ; 8565 3a
        LDB    <<1,X                    ; 8566 e601  tempo = 256 - periods per tick
        STB    <cur_tempo               ; 8568 d767
        TSTA                            ; 856A 4d  0: half
        BEQ    loc_857D                 ; 856B 2710
        DECA                            ; 856D 4a  1: a quarter
        BEQ    loc_8583                 ; 856E 2713
        DECA                            ; 8570 4a  2: an eighth
        BEQ    loc_858A                 ; 8571 2717
loc_8573
        LDB    <cur_tempo               ; 8573 d667  case 3, or the fraction would be 0
        ADDB   #$05                     ; 8575 cb05  5 periods, at most down to 1 period per tick
        BCC    loc_8592                 ; 8577 2419
        LDB    #$FF                     ; 8579 c6ff  tempo above $FA: not in the songs
        BRA    loc_8592                 ; 857B 2015
loc_857D
        COMB                            ; 857D 53  periods per tick - 1. Not used: every gate command of the songs has b7 and b6 set
        LSRB                            ; 857E 54
        BEQ    loc_8573                 ; 857F 27f2  too small a fraction
        BRA    loc_8590                 ; 8581 200d
loc_8583
        COMB                            ; 8583 53  periods - 1
        LSRB                            ; 8584 54
        LSRB                            ; 8585 54
        BEQ    loc_8573                 ; 8586 27eb  too small a fraction
        BRA    loc_8590                 ; 8588 2006
loc_858A
        COMB                            ; 858A 53  periods - 1
        LSRB                            ; 858B 54
        LSRB                            ; 858C 54
        LSRB                            ; 858D 54
        BEQ    loc_8573                 ; 858E 27e3  too small a fraction
loc_8590
        ADDB   <cur_tempo               ; 8590 db67  the gate clock gets shorter by this
loc_8592
        TFR    B,A                      ; 8592 1f98
        LDX    #gate_timer              ; 8594 8e0076
        LDB    <cur_chan                ; 8597 d64b  3 bytes per channel
        ABX                             ; 8599 3a
        ABX                             ; 859A 3a
        ABX                             ; 859B 3a
        STA    <<1,X                    ; 859C a701  new prescaler reload of the gate timer
        PULS   Y                        ; 859E 3520
        LDD    ,Y                       ; 85A0 eca4
        ADDD   #$0002                   ; 85A2 c30002  behind the command
        STD    ,Y                       ; 85A5 eda4
        PULS   X,Y                      ; 85A7 3530
        LBRA   snd_track_next           ; 85A9 16fe22

* Command $87: free the channel.
* The two bytes cleared in gate_timer are at 2 x channel, but the records are 3 bytes long: right for channel 0 only.
snd_h_end
        LDB    <cur_chan                ; 85AC d64b
        LDX    #chan_cmd                ; 85AE 8e0002
        CLR    B,X                      ; 85B1 6f85  no owner: the channel is free
        LDX    #gate_timer              ; 85B3 8e0076

* FIX effect_end: 3 bytes per record, so the timer of the own channel is stopped.
        ABX                             ; 85B6 3a
        ABX                             ; 85B7 3a
        ABX                             ; 85B8 3a
        CLR    ,X                       ; 85B9 6f84  no key off any more
        NOP                             ; 85BB 12
        PULS   Y                        ; 85BC 3520  the position is not needed any more
        PULS   X,Y,PC                   ; 85BE 35b0

* Leftover, not reachable: sequence reader for owners with b7 set. Notes are 3 bytes (note, level, duration);
* commands are 80, 81, 82, 83 (loops), 86 (set transpose) and 8A (end).
snd_ext_track_next
        PSHS   Y,X                      ; 85C0 3430  no caller path: only from 83B8, owners never have b7 set
        LDX    #chan_con                ; 85C2 8e0050
        LDB    <cur_chan                ; 85C5 d64b
        ABX                             ; 85C7 3a
        LDA    ,X                       ; 85C8 a684  algorithm for the level of the note
        ANDA   #$07                     ; 85CA 8407
        STA    <cur_con                 ; 85CC 9758
        LDX    #seq_base                ; 85CE 8e000b
        LSLB                            ; 85D1 58
        ABX                             ; 85D2 3a
        TFR    X,Y                      ; 85D3 1f12  Y = seq_base entry
        LDX    #seq_pos                 ; 85D5 8e001b
        ABX                             ; 85D8 3a
        PSHS   X                        ; 85D9 3410  the handlers advance the position through this
        LDD    ,Y                       ; 85DB eca4  sequence address
        ADDD   ,X                       ; 85DD e384
        TFR    D,X                      ; 85DF 1f01
        LDA    ,X                       ; 85E1 a684
        BITA   #$80                     ; 85E3 8580  b7 = command
        BEQ    snd_ext_note             ; 85E5 2728
        CMPA   #$80                     ; 85E7 8180  80: mark loop A
        LBEQ   snd_ext_mark_a           ; 85E9 102700a5
        CMPA   #$81                     ; 85ED 8181  81: mark loop B
        LBEQ   snd_ext_mark_b           ; 85EF 1027009a
        CMPA   #$82                     ; 85F3 8182  82: end of loop A
        LBEQ   snd_ext_loop_a           ; 85F5 102700bb
        CMPA   #$83                     ; 85F9 8183  83: end of loop B
        LBEQ   snd_ext_loop_b           ; 85FB 102700aa
        CMPA   #$86                     ; 85FF 8186  86: transpose
        LBEQ   snd_ext_transpose        ; 8601 102700ee
        CMPA   #$8A                     ; 8605 818a  8A: end
        BEQ    snd_h_end                ; 8607 27a3
        LBSR   snd_key_off              ; 8609 1701ec  any other command: stop the channel
        LBRA   snd_h_end                ; 860C 16ff9d
snd_ext_note
        LBSR   snd_key_off              ; 860F 1701e6  each note is cut, there is no gate time
        LDY    #chan_raw                ; 8612 108e006c  b7 = the track has raw key codes
        LDA    <cur_chan                ; 8616 964b
        LDB    A,Y                      ; 8618 e6a6
        STB    <raw_note                ; 861A d76b
        LDB    <<2,X                    ; 861C e602  third byte: duration
        LDY    #trk_ticks               ; 861E 108e002d  ticks to the next event
        LSLA                            ; 8622 48
        LSLA                            ; 8623 48
        TST    A,Y                      ; 8624 6da6  not 0: the event is executed late
        BEQ    loc_8632                 ; 8626 270a
        ADDB   A,Y                      ; 8628 eba6  as 8445
        BEQ    loc_862E                 ; 862A 2702
        BCS    loc_8632                 ; 862C 2504
loc_862E
        STB    A,Y                      ; 862E e7a6  late by the whole note: leave the event due
        BRA    loc_8637                 ; 8630 2005
loc_8632
        STB    A,Y                      ; 8632 e7a6  ticks
        INCA                            ; 8634 4c
        CLR    A,Y                      ; 8635 6fa6  nothing due
loc_8637
        LDA    <raw_note                ; 8637 966b
        BEQ    loc_8650                 ; 8639 2715  raw note: the byte is written without the key code table
        LDA    ,X+                      ; 863B a680  note
        PSHS   X                        ; 863D 3410
        LDB    <cur_chan                ; 863F d64b
        LDX    #chan_transpose          ; 8641 8e0059
        ADDA   B,X                      ; 8644 ab85  no range check here
        LDX    #snd_key_codes           ; 8646 8e89b7
        TFR    A,B                      ; 8649 1f89
        ABX                             ; 864B 3a
        LDA    ,X                       ; 864C a684  key code
        BRA    loc_865C                 ; 864E 200c
loc_8650
        LDA    ,X+                      ; 8650 a680  key code as it is
        PSHS   X                        ; 8652 3410
        LDY    #chan_transpose          ; 8654 108e0059
        LDB    <cur_chan                ; 8658 d64b
        ADDA   B,Y                      ; 865A aba5  half tone steps do not fit a key code
loc_865C
        LDX    #cur_tempo               ; 865C 8e0067  overwrites cur_tempo and the 7 bytes behind it as scratch
        LDB    <cur_chan                ; 865F d64b
        ABX                             ; 8661 3a
        STA    ,X                       ; 8662 a784
        LBSR   snd_ym_write_key_code    ; 8664 17fc37  X points at the key code
        PULS   X                        ; 8667 3510  second byte: level
        LDA    ,X                       ; 8669 a684  level
        LDB    <cur_chan                ; 866B d64b
        LSLB                            ; 866D 58
        LSLB                            ; 866E 58
        LDX    #op_level                ; 866F 8e00ce  4 bytes per channel
        ABX                             ; 8672 3a
        PSHS   X                        ; 8673 3410
        LBSR   snd_set_carrier_level    ; 8675 170094  carriers only
        PULS   X                        ; 8678 3510
        LDA    #$60                     ; 867A 8660  sent without the conversion of snd_ym_write_tl: here the byte is the attenuation itself
        LBSR   snd_ym_write_ops         ; 867C 17fb85
        LBSR   snd_key_on               ; 867F 170162
        PULS   Y                        ; 8682 3520
        LDD    ,Y                       ; 8684 eca4
        ADDD   #$0003                   ; 8686 c30003  note, level, duration
        STD    ,Y                       ; 8689 eda4
        PULS   X,Y,PC                   ; 868B 35b0
snd_ext_mark_b
        LDX    #loop_b_mark             ; 868D 8e009e  same as 8486
        BRA    loc_8695                 ; 8690 2003
snd_ext_mark_a
        LDX    #loop_a_mark             ; 8692 8e008e  same as 848B
loc_8695
        LDB    <cur_chan                ; 8695 d64b
        LSLB                            ; 8697 58
        ABX                             ; 8698 3a
        PULS   Y                        ; 8699 3520
        LDD    ,Y                       ; 869B eca4
        ADDD   #$0001                   ; 869D c30001  behind the command
        STD    ,Y                       ; 86A0 eda4
        STD    ,X                       ; 86A2 ed84
        PULS   X,Y                      ; 86A4 3530
        LBRA   snd_ext_track_next       ; 86A6 16ff17
snd_ext_loop_b
        LDB    <<1,X                    ; 86A9 e601  n
        LDY    #loop_b_mark             ; 86AB 108e009e
        LDX    #loop_b_n                ; 86AF 8e00be
        BRA    loc_86BD                 ; 86B2 2009
snd_ext_loop_a
        LDB    <<1,X                    ; 86B4 e601  n
        LDY    #loop_a_mark             ; 86B6 108e008e
        LDX    #loop_a_n                ; 86BA 8e00ae
loc_86BD
        PSHS   B                        ; 86BD 3404
        LDB    <cur_chan                ; 86BF d64b
        ABX                             ; 86C1 3a
        PULS   B                        ; 86C2 3504
        LDA    ,X                       ; 86C4 a684  passes left
        BEQ    loc_86DB                 ; 86C6 2713
        DECA                            ; 86C8 4a  one pass less
        BNE    loc_86E0                 ; 86C9 2615
loc_86CB
        CLR    ,X                       ; 86CB 6f84  loop finished
        PULS   Y                        ; 86CD 3520
        LDD    ,Y                       ; 86CF eca4
        ADDD   #$0002                   ; 86D1 c30002  behind the command
        STD    ,Y                       ; 86D4 eda4
        PULS   X,Y                      ; 86D6 3530
        LBRA   snd_ext_track_next       ; 86D8 16fee5
loc_86DB
        DECB                            ; 86DB 5a  first arrival: n - 1 passes left
        BEQ    loc_86CB                 ; 86DC 27ed
        TFR    B,A                      ; 86DE 1f98
loc_86E0
        STA    ,X                       ; 86E0 a784  passes left
        LDB    <cur_chan                ; 86E2 d64b
        LSLB                            ; 86E4 58
        TFR    Y,X                      ; 86E5 1f21
        ABX                             ; 86E7 3a
        LDD    ,X                       ; 86E8 ec84  position of the mark
        PULS   Y                        ; 86EA 3520
        STD    ,Y                       ; 86EC eda4  go on there
        PULS   X,Y                      ; 86EE 3530
        LBRA   snd_ext_track_next       ; 86F0 16fecd
snd_ext_transpose
        LDA    ,X+                      ; 86F3 a680
        LDA    ,X                       ; 86F5 a684  t
        LDX    #chan_transpose          ; 86F7 8e0059
        LDB    <cur_chan                ; 86FA d64b
        STA    B,X                      ; 86FC a785  sets the transpose, 853A adds
        PULS   Y                        ; 86FE 3520
        LDD    ,Y                       ; 8700 eca4
        ADDD   #$0002                   ; 8702 c30002  behind the command
        STD    ,Y                       ; 8705 eda4
        PULS   X,Y                      ; 8707 3530
        LBRA   snd_ext_track_next       ; 8709 16feb4

* Store A as level of the carriers, the operators that are heard; modulators keep the level of the voice, it makes the timbre.
* X = op_level record (M1, M2, C1, C2). The algorithm (cur_con) decides which operators are carriers.
snd_set_carrier_level
        LDB    <cur_con                 ; 870C d658
        CMPB   #$07                     ; 870E c107
        BEQ    loc_872A                 ; 8710 2718  algorithm 7: all four operators
        CMPB   #$04                     ; 8712 c104
        BEQ    loc_8724                 ; 8714 270e  algorithm 4: C1 and C2
        BCC    loc_8720                 ; 8716 2408  algorithms 5 and 6: M2, C1 and C2
        LDB    ,X+                      ; 8718 e680  algorithms 0-3: C2 only
        LDB    ,X+                      ; 871A e680  over M2
        LDB    ,X+                      ; 871C e680  over C1
        BRA    loc_8730                 ; 871E 2010
loc_8720
        LDB    ,X+                      ; 8720 e680  over M1
        BRA    loc_872C                 ; 8722 2008
loc_8724
        LDB    ,X+                      ; 8724 e680  over M1
        LDB    ,X+                      ; 8726 e680  over M2
        BRA    loc_872E                 ; 8728 2004
loc_872A
        STA    ,X+                      ; 872A a780  M1. No voice has algorithm 7: never executed
loc_872C
        STA    ,X+                      ; 872C a780  M2
loc_872E
        STA    ,X+                      ; 872E a780  C1
loc_8730
        STA    ,X                       ; 8730 a784  C2
        RTS                             ; 8732 39

* Add the velocity A/8 to the 4 levels at X, each operator through its own curve.
snd_add_velocity
        LSRA                            ; 8733 44  0-255 to 0-31
        LSRA                            ; 8734 44
        LSRA                            ; 8735 44
        ANDA   #$1F                     ; 8736 841f
        TFR    X,Y                      ; 8738 1f12  Y = levels
        LDX    #op_vel_curve            ; 873A 8e00ee  X = curve numbers, 4 per channel
        LDB    <cur_chan                ; 873D d64b
        LSLB                            ; 873F 58
        LSLB                            ; 8740 58
        ABX                             ; 8741 3a
        LDB    ,X+                      ; 8742 e680  M1
        BSR    snd_add_velocity_op      ; 8744 8d0a
        LDB    ,X+                      ; 8746 e680  M2
        BSR    snd_add_velocity_op      ; 8748 8d06
        LDB    ,X+                      ; 874A e680  C1
        BSR    snd_add_velocity_op      ; 874C 8d02
        LDB    ,X+                      ; 874E e680  C2, falls through

* One operator: Y = level (advances), B = curve number, A = velocity 0-31. Curve 0 = no velocity. The sum is limited to 255.
snd_add_velocity_op
        PSHS   X                        ; 8750 3410
        ANDB   #$07                     ; 8752 c407  curve number
        BEQ    loc_8789                 ; 8754 2733  curve 0: level stays
        LDX    #snd_vel_curve_1         ; 8756 8e8a18
        DECB                            ; 8759 5a  find the table by counting down
        BEQ    loc_877D                 ; 875A 2721
        LDX    #snd_vel_curve_2         ; 875C 8e8a38
        DECB                            ; 875F 5a  2
        BEQ    loc_877D                 ; 8760 271b
        LDX    #snd_vel_curve_3         ; 8762 8e8a58
        DECB                            ; 8765 5a  3
        BEQ    loc_877D                 ; 8766 2715
        LDX    #snd_vel_curve_4         ; 8768 8e8a78
        DECB                            ; 876B 5a  4
        BEQ    loc_877D                 ; 876C 270f
        LDX    #snd_vel_curve_5         ; 876E 8e8a98
        DECB                            ; 8771 5a  5
        BEQ    loc_877D                 ; 8772 2709
        LDX    #snd_vel_curve_6         ; 8774 8e8ab8
        DECB                            ; 8777 5a  6
        BEQ    loc_877D                 ; 8778 2703
        LDX    #snd_vel_curve_7         ; 877A 8e8ad8
loc_877D
        LDB    A,X                      ; 877D e686  what this velocity adds
        ADDB   ,Y                       ; 877F eba4
        BCC    loc_8785                 ; 8781 2402
        LDB    #$FF                     ; 8783 c6ff  limit
loc_8785
        STB    ,Y+                      ; 8785 e7a0
        PULS   X,PC                     ; 8787 3590
loc_8789
        LDB    ,Y+                      ; 8789 e6a0  next operator
        PULS   X,PC                     ; 878B 3590

* Subtract the curve value at velocity 31 from the 4 levels at X: turns the loudest level of the voice into the one at velocity 0.
snd_sub_velocity_max
        LDA    #$1F                     ; 878D 861f  velocity 31
        TFR    X,Y                      ; 878F 1f12  Y = levels
        LDX    #op_vel_curve            ; 8791 8e00ee  X = curve numbers, 4 per channel
        LDB    <cur_chan                ; 8794 d64b
        LSLB                            ; 8796 58
        LSLB                            ; 8797 58
        ABX                             ; 8798 3a
        LDB    ,X+                      ; 8799 e680  M1
        BSR    snd_sub_velocity_op      ; 879B 8d0a
        LDB    ,X+                      ; 879D e680  M2
        BSR    snd_sub_velocity_op      ; 879F 8d06
        LDB    ,X+                      ; 87A1 e680  C1
        BSR    snd_sub_velocity_op      ; 87A3 8d02
        LDB    ,X+                      ; 87A5 e680  C2, falls through

* One operator, counterpart of snd_add_velocity_op. The result is limited to 0.
snd_sub_velocity_op
        PSHS   X                        ; 87A7 3410
        ANDB   #$07                     ; 87A9 c407  curve number
        BEQ    loc_87E0                 ; 87AB 2733  curve 0: level stays
        LDX    #snd_vel_curve_1         ; 87AD 8e8a18
        DECB                            ; 87B0 5a  find the table by counting down
        BEQ    loc_87D4                 ; 87B1 2721
        LDX    #snd_vel_curve_2         ; 87B3 8e8a38
        DECB                            ; 87B6 5a  2
        BEQ    loc_87D4                 ; 87B7 271b
        LDX    #snd_vel_curve_3         ; 87B9 8e8a58
        DECB                            ; 87BC 5a  3
        BEQ    loc_87D4                 ; 87BD 2715
        LDX    #snd_vel_curve_4         ; 87BF 8e8a78
        DECB                            ; 87C2 5a  4
        BEQ    loc_87D4                 ; 87C3 270f
        LDX    #snd_vel_curve_5         ; 87C5 8e8a98
        DECB                            ; 87C8 5a  5
        BEQ    loc_87D4                 ; 87C9 2709
        LDX    #snd_vel_curve_6         ; 87CB 8e8ab8
        DECB                            ; 87CE 5a  6
        BEQ    loc_87D4                 ; 87CF 2703
        LDX    #snd_vel_curve_7         ; 87D1 8e8ad8
loc_87D4
        LDB    ,Y                       ; 87D4 e6a4  loudest level
        SUBB   A,X                      ; 87D6 e086  less the most the velocity can add
        BCC    loc_87DC                 ; 87D8 2402
        LDB    #$00                     ; 87DA c600  the voices are loud enough: never executed
loc_87DC
        STB    ,Y+                      ; 87DC e7a0
        PULS   X,PC                     ; 87DE 3590
loc_87E0
        LDB    ,Y+                      ; 87E0 e6a0  next operator
        PULS   X,PC                     ; 87E2 3590

* Key on for channel cur_chan. Register 8: b3 M1, b4 C1, b5 M2, b6 C2, b2-b0 channel. The value $F0 leaves b3 at 0,
* so M1 is never keyed on and its modulation and feedback are missing in every voice; $78 would start all four.
* Register layout: https://github.com/aaronsgiles/ymfm/blob/main/src/ymfm_opm.h
snd_key_on
        LDB    #$08                     ; 87E4 c608  key register
        ORCC   #$40                     ; 87E6 1a40  FIRQ off
        STB    IO_YM_ADDR               ; 87E8 f72800
        LBSR   snd_ym_wait              ; 87EB 17f9b2
        LDA    <cur_chan                ; 87EE 964b
        ORA    #$F0                     ; 87F0 8af0  C2, M2, C1 on; b7 has no function
        STA    IO_YM_DATA               ; 87F2 b72801
        ANDCC  #$BF                     ; 87F5 1cbf  FIRQ on; does not wait, the next write does
        RTS                             ; 87F7 39

* Key off for channel cur_chan.
snd_key_off
        LDB    #$08                     ; 87F8 c608  key register
        ORCC   #$40                     ; 87FA 1a40  FIRQ off
        STB    IO_YM_ADDR               ; 87FC f72800
        LBSR   snd_ym_wait              ; 87FF 17f99e
        LDA    <cur_chan                ; 8802 964b
        STA    IO_YM_DATA               ; 8804 b72801  all four operators off
        ANDCC  #$BF                     ; 8807 1cbf  FIRQ on
        LBSR   snd_ym_wait              ; 8809 17f994
        RTS                             ; 880C 39

* IRQ: the main CPU has written the sound latch. Pass the command on in cmd_pending. There is room for one: a second command
* before the main loop comes round replaces the first.
snd_irq_latch
        LDA    IO_SOUNDLATCH            ; 880D b61000  reading clears the IRQ
        CMPA   <chan_cmd                ; 8810 9102  this song is already playing on channel 0
        BEQ    loc_881A                 ; 8812 2706
        LDB    <cmd_cur                 ; 8814 d600  0 while the main loop waits or plays tracks
        BNE    snd_irq_busy             ; 8816 2603
snd_irq_store
        STA    <cmd_pending             ; 8818 970a  the main loop takes it
loc_881A
        RTI                             ; 881A 3b

* A command is still being executed (up to 24 ms for a song of 7 tracks). The new value in A is overwritten here by the old
* pending command, normally 0, so a command that arrives now is lost. LDB instead of LDA would keep it.
snd_irq_busy
        LDB    <cmd_pending             ; 881B d60a  FIX lost_command: the latch goes to B, so the command that is worked on in A is kept
        BEQ    snd_irq_store            ; 881D 27f9
        TFR    A,B                      ; 881F 1f89  only when a command was waiting already. Tests the old one; meant for the new one
        ANDB   #$80                     ; 8821 c480
        BEQ    snd_irq_store            ; 8823 27f3  the old one is a song: stored again unchanged
        RTI                             ; 8825 3b  the old one has b7 set: left as it is

* Clear the RAM, start timer A, key off all channels, enable IRQ and FIRQ.
snd_init
        BSR    snd_clear_ram            ; 8826 8d2e
        LDX    #snd_ym_init_tbl         ; 8828 8e8837  X = list
        LDA    ,X+                      ; 882B a680  number of pairs
        STA    <track_count             ; 882D 9761
        JSR    snd_ym_write_list        ; 882F bd883e
        BSR    snd_key_off_all          ; 8832 8d32  the chip may still play after a reset
        ANDCC  #$AF                     ; 8834 1caf  IRQ and FIRQ on
        RTS                             ; 8836 39

* Number of pairs, then register, value. Timer A = $3C8: 64 x (1024 - 968) clocks of 3.58 MHz = 1.0 ms.
* Register $14 = $15: load timer A, enable its interrupt, clear its flag.
snd_ym_init_tbl
        FCB    $03                      ; 8837
        FCB    $10,$F2                  ; 8838
        FCB    $11,$10                  ; 883A
        FCB    $14,$15                  ; 883C

* Write track_count pairs of register, value from X.
snd_ym_write_list
        JSR    snd_ym_wait              ; 883E bd81a0
        LDA    ,X+                      ; 8841 a680  register
        STA    IO_YM_ADDR               ; 8843 b72800
        JSR    snd_ym_wait              ; 8846 bd81a0
        LDA    ,X+                      ; 8849 a680  value
        STA    IO_YM_DATA               ; 884B b72801
        JSR    snd_ym_wait              ; 884E bd81a0
        DEC    <track_count             ; 8851 0a61
        BNE    snd_ym_write_list        ; 8853 26e9
        RTS                             ; 8855 39

* Clear $0000-$010D, direct page = 0.
snd_clear_ram
        ORCC   #$50                     ; 8856 1a50
        CLRA                            ; 8858 4f
        TFR    A,DP                     ; 8859 1f8b
        LDX    #$0000                   ; 885B 8e0000
loc_885E
        CLR    ,X+                      ; 885E 6f80  up to $010D
        CMPX   #$010E                   ; 8860 8c010e
        BCS    loc_885E                 ; 8863 25f9
        RTS                             ; 8865 39

* Key off for all 8 channels.
snd_key_off_all
        CLR    <cur_chan                ; 8866 0f4b
loc_8868
        BSR    snd_key_off_init         ; 8868 8d09
        INC    <cur_chan                ; 886A 0c4b  next channel
        LDA    <cur_chan                ; 886C 964b
        CMPA   #$08                     ; 886E 8108
        BNE    loc_8868                 ; 8870 26f6
        RTS                             ; 8872 39

* Key off for channel cur_chan, without the interrupt lock of snd_key_off.
snd_key_off_init
        LDA    #$08                     ; 8873 8608  key register
        STA    IO_YM_ADDR               ; 8875 b72800
        LBSR   snd_ym_wait              ; 8878 17f925
        LDA    >cur_chan                ; 887B b6004b
        STA    IO_YM_DATA               ; 887E b72801  all four operators off
        LBSR   snd_ym_wait              ; 8881 17f91c
        RTS                             ; 8884 39

* FIRQ, YM2151 timer A, every 1.0 ms. Restart the timer and advance the tick and gate timers of all channels, used or not.
* A FIRQ stacks only PC and CC, so the registers are saved here. Out: trk_due.
snd_firq_timer
        PSHS   Y,X,B,A                  ; 8885 3436
        LBSR   snd_ym_wait              ; 8887 17f916
        LDA    #$14                     ; 888A 8614  timer control register
        STA    IO_YM_ADDR               ; 888C b72800
        LBSR   snd_ym_wait              ; 888F 17f90e
        LDA    #$15                     ; 8892 8615  load A, enable its interrupt, clear the flag: ends this FIRQ
        STA    IO_YM_DATA               ; 8894 b72801
        LDA    <timer_hold              ; 8897 9674  a command is being set up
        BNE    loc_88E2                 ; 8899 2647
        LDX    #trk_timer               ; 889B 8e002b  4 bytes per channel
        LDB    #$08                     ; 889E c608
loc_88A0
        INC    ,X+                      ; 88A0 6c80  prescaler
        BNE    loc_88B0                 ; 88A2 260c
        LDA    ,X+                      ; 88A4 a680  one tick is over
        STA    <<-2,X                   ; 88A6 a71e
        DEC    ,X+                      ; 88A8 6a80  one tick
        BNE    loc_88B2                 ; 88AA 2606
        INC    ,X                       ; 88AC 6c84  any value from 1 to 7F = event
        BRA    loc_88B2                 ; 88AE 2002
loc_88B0
        LDA    ,X++                     ; 88B0 a681  skip reload and ticks
loc_88B2
        LDA    ,X+                      ; 88B2 a680  skip the event flag
        DECB                            ; 88B4 5a  all 8 channels
        BNE    loc_88A0                 ; 88B5 26e9
        LDA    #$08                     ; 88B7 8608
        LDX    #trk_due                 ; 88B9 8e002e
        LDY    #gate_timer              ; 88BC 108e0076  3 bytes per channel

* X = trk_due entry, Y = gate_timer record, A = channels left.
snd_gate_loop
        TST    ,Y                       ; 88C0 6da4
        BEQ    loc_88D8                 ; 88C2 2714  gate timer off
        INC    ,Y                       ; 88C4 6ca4  prescaler
        BNE    loc_88D8                 ; 88C6 2610
        DEC    <<2,Y                    ; 88C8 6a22  ticks until key off
        BEQ    snd_gate_over            ; 88CA 2706
        LDB    <<1,Y                    ; 88CC e621  reload
        STB    ,Y                       ; 88CE e7a4
        BRA    loc_88D8                 ; 88D0 2006
snd_gate_over
        LDB    ,X                       ; 88D2 e684  the prescaler stays 0 = stopped until the next note
        ORB    #$80                     ; 88D4 ca80  ask the main loop for a key off
        STB    ,X                       ; 88D6 e784
loc_88D8
        LDB    ,Y++                     ; 88D8 e6a1  next gate record
        LDB    ,Y+                      ; 88DA e6a0
        LDB    #$04                     ; 88DC c604  next timer record
        ABX                             ; 88DE 3a
        DECA                            ; 88DF 4a
        BNE    snd_gate_loop            ; 88E0 26de
loc_88E2
        PULS   A,B,X,Y                  ; 88E2 3536
        RTI                             ; 88E4 3b  back to the main loop

* Commands $80-$EF: play ADPCM sample (command & $7F). Only $80-$9A have a table entry, there is no range check.
* A sample on a busy chip cuts the running one off, because all priorities are 0.
snd_play_sample
        LDA    #$FF                     ; 88E5 86ff  stops the track timers for less than a millisecond
        STA    <timer_hold              ; 88E7 9774
        LDB    <cmd_cur                 ; 88E9 d600
        ANDB   #$7F                     ; 88EB c47f
        STB    <cmd_cur                 ; 88ED d700  0 for command $80: the IRQ takes the driver for idle
        LSLB                            ; 88EF 58  3 bytes per entry
        ADDB   <cmd_cur                 ; 88F0 db00
        LDX    #snd_samples             ; 88F2 8e8966
        ABX                             ; 88F5 3a
        LDA    ,X                       ; 88F6 a684  b0 = chip 0, b1 = chip 1
        ANDA   IO_ADPCM_STATUS          ; 88F8 b41800  status b0/b1 = chip 0/1 idle
        ANDA   #$03                     ; 88FB 8403  only the bit of this chip is left
        BNE    snd_sample_start         ; 88FD 262a  the chip is idle
        LDB    <adpcm0_prio             ; 88FF d664  priority of the sample that plays
        ANDA   #$01                     ; 8901 8401  A is 0 here, so the priority of chip 1 is always used
        BNE    loc_8907                 ; 8903 2602
        LDB    <adpcm1_prio             ; 8905 d665  also for chip 0; without effect as long as all are 0
loc_8907
        LDA    ,X                       ; 8907 a684
        ANDA   #$F0                     ; 8909 84f0  priority of the new one
        STA    <new_prio                ; 890B 9766
        CMPB   <new_prio                ; 890D d166
        BCS    snd_sample_end           ; 890F 254e  the running sample has the lower number: keep it. Never happens with this table, all are 0
        LDA    ,X                       ; 8911 a684
        ANDA   #$01                     ; 8913 8401  b0 set = chip 0
        BEQ    loc_8921                 ; 8915 270a
        STA    IO_ADPCM0_STOP           ; 8917 b73806  stop chip 0
        LDA    #$46                     ; 891A 8646  about 0.2 ms for the chip to stop
loc_891C
        DECA                            ; 891C 4a
        BNE    loc_891C                 ; 891D 26fd
        BRA    snd_sample_start         ; 891F 2008
loc_8921
        STA    IO_ADPCM1_STOP           ; 8921 b73807
        LDA    #$46                     ; 8924 8646  about 0.2 ms for the chip to stop
loc_8926
        DECA                            ; 8926 4a
        BNE    loc_8926                 ; 8927 26fd
snd_sample_start
        LDA    ,X                       ; 8929 a684
        ANDA   #$01                     ; 892B 8401  b0 set = chip 0
        BEQ    snd_sample_start_1       ; 892D 2719
        LDA    ,X                       ; 892F a684  remember the priority
        ANDA   #$F0                     ; 8931 84f0
        STA    <adpcm0_prio             ; 8933 9764
        LDA    <<1,X                    ; 8935 a601
        LSRA                            ; 8937 44
        STA    IO_ADPCM0_POS            ; 8938 b73804  start address, unit $200 bytes
        LDA    <<2,X                    ; 893B a602
        LSRA                            ; 893D 44
        STA    IO_ADPCM0_END            ; 893E b73802  end address
        LDA    #$01                     ; 8941 8601  any value starts it
        STA    IO_ADPCM0_START          ; 8943 b73800
        BRA    snd_sample_end           ; 8946 2017
snd_sample_start_1
        LDA    ,X                       ; 8948 a684  remember the priority
        ANDA   #$F0                     ; 894A 84f0
        STA    <adpcm1_prio             ; 894C 9765
        LDA    <<1,X                    ; 894E a601  start address, unit $200 bytes
        LSRA                            ; 8950 44
        STA    IO_ADPCM1_POS            ; 8951 b73805
        LDA    <<2,X                    ; 8954 a602  end address
        LSRA                            ; 8956 44
        STA    IO_ADPCM1_END            ; 8957 b73803
        LDA    #$01                     ; 895A 8601  any value starts it
        STA    IO_ADPCM1_START          ; 895C b73801
snd_sample_end
        CLR    <timer_hold              ; 895F 0f74  also restarts the track timers
        LDA    #$00                     ; 8961 8600  idle, the IRQ accepts commands
        STA    <cmd_cur                 ; 8963 9700
        RTS                             ; 8965 39

* ADPCM samples, index = command - $80, 27 entries of 3 bytes: b7-b4 priority, b1/b0 = chip 1/0; start; end.
* Start and end are in units of $100 bytes, halved by the player because the hardware counts in $200 bytes,
* so odd values are rounded down. 2 samples of 4 bits per byte, about 7.8 kHz (MAME: 12 MHz / 32 / 48).
snd_samples
        FCB    $01,$00,$08              ; 8966  80: adpcm1.bin 0000-07FF, 0.5 s; main b0:6DF1 $B656
        FCB    $01,$08,$13              ; 8969  81: adpcm1.bin 0800-11FF, 0.7 s; main $9B65
        FCB    $01,$13,$1F              ; 896C  82: adpcm1.bin 1200-1DFF, 0.8 s; main $91E7
        FCB    $01,$1F,$33              ; 896F  83: adpcm1.bin 1E00-31FF, 1.3 s; no direct use found in the main CPU
        FCB    $01,$33,$4D              ; 8972  84: adpcm1.bin 3200-4BFF, 1.7 s; main $BD33
        FCB    $01,$4D,$69              ; 8975  85: adpcm1.bin 4C00-67FF, 1.8 s; main $C2F8
        FCB    $02,$90,$99              ; 8978  86: adpcm2.bin 9000-97FF, 0.5 s; main $9628 $9687 table $9A54
        FCB    $02,$00,$16              ; 897B  87: adpcm2.bin 0000-15FF, 1.4 s; main b5:58C8
        FCB    $02,$99,$A4              ; 897E  88: adpcm2.bin 9800-A3FF, 0.8 s; main table $A394
        FCB    $01,$69,$75              ; 8981  89: adpcm1.bin 6800-73FF, 0.8 s; no direct use found in the main CPU
        FCB    $01,$75,$86              ; 8984  8A: adpcm1.bin 7400-85FF, 1.2 s; main $C04A
        FCB    $02,$16,$25              ; 8987  8B: adpcm2.bin 1600-23FF, 0.9 s; main b5:5943
        FCB    $02,$25,$35              ; 898A  8C: adpcm2.bin 2400-33FF, 1.0 s; main $A493 $CD76
        FCB    $01,$86,$93              ; 898D  8D: adpcm1.bin 8600-91FF, 0.8 s; main $AE44
        FCB    $01,$93,$9D              ; 8990  8E: adpcm1.bin 9200-9BFF, 0.7 s; main $9979
        FCB    $01,$9D,$A7              ; 8993  8F: adpcm1.bin 9C00-A5FF, 0.7 s; main $9871
        FCB    $01,$A7,$B2              ; 8996  90: adpcm1.bin A600-B1FF, 0.8 s; main b0:7D08 $CCB9
        FCB    $02,$A4,$AF              ; 8999  91: adpcm2.bin A400-ADFF, 0.7 s; main $A779 table $A394
        FCB    $02,$AF,$B7              ; 899C  92: adpcm2.bin AE00-B5FF, 0.5 s; main $B543 $B608
        FCB    $02,$35,$4D              ; 899F  93: adpcm2.bin 3400-4BFF, 1.6 s; main $C82A
        FCB    $02,$4D,$79              ; 89A2  94: adpcm2.bin 4C00-77FF, 2.9 s; main b1:62E9
        FCB    $01,$B2,$E7              ; 89A5  95: adpcm1.bin B200-E5FF, 3.4 s; main b1:62DE
        FCB    $02,$79,$8F              ; 89A8  96: adpcm2.bin 7800-8DFF, 1.4 s; main b5:77AD
        FCB    $02,$B4,$CE              ; 89AB  97: adpcm2.bin B400-CDFF, 1.7 s; main b1:4242 table $A394
        FCB    $02,$D1,$E5              ; 89AE  98: adpcm2.bin D000-E3FF, 1.3 s; main $AD9C table $9A54
        FCB    $02,$E5,$F4              ; 89B1  99: adpcm2.bin E400-F3FF, 1.0 s; main $B492
        FCB    $02,$F4,$FD              ; 89B4  9A: adpcm2.bin F400-FBFF, 0.5 s; main b3:7337

* Note number to YM2151 key code: b6-b4 octave, b3-b0 note (0 = C#; values 3, 7, 11, 15 do not exist). Notes 0-2 give the lowest key.
* One octave per line. The player uses 1-5F.
snd_key_codes
        FCB    $00                      ; 89B7
        FCB    $00,$00,$01,$02,$04,$05,$06,$08,$09,$0A,$0C,$0D ; 89B8  octave 0
        FCB    $0E,$10,$11,$12,$14,$15,$16,$18,$19,$1A,$1C,$1D ; 89C4  octave 1
        FCB    $1E,$20,$21,$22,$24,$25,$26,$28,$29,$2A,$2C,$2D ; 89D0  octave 2
        FCB    $2E,$30,$31,$32,$34,$35,$36,$38,$39,$3A,$3C,$3D ; 89DC  octave 3
        FCB    $3E,$40,$41,$42,$44,$45,$46,$48,$49,$4A,$4C,$4D ; 89E8  octave 4
        FCB    $4E,$50,$51,$52,$54,$55,$56,$58,$59,$5A,$5C,$5D ; 89F4  octave 5
        FCB    $5E,$60,$61,$62,$64,$65,$66,$68,$69,$6A,$6C,$6D ; 8A00  octave 6
        FCB    $6E,$70,$71,$72,$74,$75,$76,$78,$79,$7A,$7C,$7D ; 8A0C  octave 7; the last entry is out of reach

* Velocity curves 1-7, 32 values each: what a velocity 0-31 adds to the level of an operator.
snd_vel_curve_1
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$01,$01,$01 ; 8A18
        FCB    $01,$01,$01,$01,$02,$02,$02,$02,$02,$02,$02,$02,$03,$03,$03,$03 ; 8A28
snd_vel_curve_2
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$01,$01,$01,$01,$01,$01,$01,$01 ; 8A38
        FCB    $02,$02,$02,$02,$02,$02,$02,$02,$03,$03,$03,$03,$04,$04,$04,$04 ; 8A48
snd_vel_curve_3
        FCB    $00,$00,$00,$00,$01,$01,$01,$01,$02,$02,$02,$02,$03,$03,$03,$03 ; 8A58
        FCB    $04,$04,$04,$04,$05,$05,$05,$05,$06,$06,$06,$06,$07,$07,$07,$07 ; 8A68
snd_vel_curve_4
        FCB    $00,$00,$00,$00,$01,$01,$01,$02,$02,$02,$03,$03,$03,$04,$04,$04 ; 8A78
        FCB    $05,$05,$05,$06,$06,$06,$06,$07,$07,$07,$07,$07,$08,$08,$08,$08 ; 8A88
snd_vel_curve_5
        FCB    $00,$00,$01,$01,$02,$02,$03,$03,$04,$04,$05,$05,$06,$06,$07,$07 ; 8A98
        FCB    $08,$08,$09,$09,$0A,$0A,$0A,$0A,$0B,$0B,$0B,$0B,$0C,$0C,$0C,$0C ; 8AA8
snd_vel_curve_6
        FCB    $00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$0B,$0C,$0D,$0E,$0F ; 8AB8
        FCB    $10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$1A,$1B,$1C,$1D,$1E,$1F ; 8AC8
snd_vel_curve_7
        FCB    $00,$02,$04,$06,$08,$0A,$0C,$0E,$10,$12,$14,$16,$18,$1A,$1C,$1E ; 8AD8
        FCB    $20,$22,$24,$26,$28,$2A,$2C,$2E,$30,$32,$34,$36,$38,$3A,$3C,$3E ; 8AE8

* Not used, no reference found.
        FCB    $3C,$3E,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8AF8
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8B08
        FCB    $00,$00                  ; 8B18

* Not used: 8B1A-8FFF is identical to sprites.bin offset $10B1A, sprite graphics left in the ROM image.
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,$84,$0C,$6A ; 8B1A
        FCB    $2E,$A6,$0E,$4C,$84,$88,$00,$00,$00,$00,$0C,$C3,$3C,$87,$EB,$AD ; 8B2A
        FCB    $E1,$08,$84,$C8,$CF,$6D,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8B3A
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8B4A
        FCB    $00,$00,$00,$00,$00,$00,$08,$00,$00,$00,$00,$88,$EE,$22,$2E,$A6 ; 8B5A
        FCB    $A2,$4C,$44,$88,$88,$00,$1B,$A7,$D1,$D3,$D3,$C0,$80,$DB,$4A,$0A ; 8B6A
        FCB    $43,$72,$98,$25,$42,$FF,$00,$00,$00,$88,$CF,$FC,$FE,$FF,$E7,$77 ; 8B7A
        FCB    $77,$7E,$BF,$7F,$CC,$07,$00,$00,$FF,$13,$AB,$5F,$DB,$39,$13,$FE ; 8B8A
        FCB    $CD,$09,$1A,$35,$2B,$53,$00,$00,$11,$22,$45,$57,$56,$23,$13,$13 ; 8B9A
        FCB    $11,$11,$33,$00,$11,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8BAA
        FCB    $00,$00,$00,$00,$00,$00,$F0,$F8,$7C,$3E,$76,$72,$72,$76,$3B,$31 ; 8BBA
        FCB    $31,$13,$13,$13,$3B,$37,$0F,$75,$34,$0C,$88,$80,$08,$80,$8C,$60 ; 8BCA
        FCB    $06,$EC,$2E,$12,$01,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8BDA
        FCB    $08,$0C,$97,$CA,$0C,$4A,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8BEA
        FCB    $34,$53,$14,$05,$41,$52,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8BFA
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8C0A
        FCB    $00,$88,$88,$44,$4C,$A2,$00,$88,$88,$44,$4C,$2A,$A2,$A6,$A6,$95 ; 8C1A
        FCB    $1D,$86,$86,$0B,$BC,$78,$3B,$0E,$C3,$E1,$F0,$F0,$F0,$F0,$F0,$78 ; 8C2A
        FCB    $9E,$B8,$56,$45,$33,$11,$00,$00,$00,$00,$88,$88,$88,$88,$88,$88 ; 8C3A
        FCB    $88,$00,$00,$00,$00,$00,$A6,$E2,$D1,$97,$A4,$42,$95,$77,$DD,$8A ; 8C4A
        FCB    $8E,$77,$19,$EE,$00,$00,$34,$BC,$9A,$54,$23,$22,$11,$11,$00,$00 ; 8C5A
        FCB    $11,$11,$22,$77,$00,$00,$11,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8C6A
        FCB    $00,$00,$00,$00,$00,$00,$6D,$F8,$69,$14,$9A,$DE,$DC,$EF,$EE,$99 ; 8C7A
        FCB    $00,$00,$00,$00,$88,$88,$08,$F8,$8C,$0E,$0E,$0E,$1D,$19,$33,$33 ; 8C8A
        FCB    $77,$FF,$11,$1D,$68,$F0,$FC,$23,$00,$11,$22,$45,$47,$8B,$8B,$04 ; 8C9A
        FCB    $8E,$8A,$44,$45,$23,$22,$34,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8CAA
        FCB    $00,$00,$00,$00,$00,$00,$88,$4C,$4C,$4C,$22,$22,$EE,$66,$66,$EE ; 8CBA
        FCB    $00,$00,$00,$00,$00,$00,$3C,$70,$BC,$B8,$74,$44,$FF,$06,$08,$FF ; 8CCA
        FCB    $00,$00,$00,$00,$00,$00,$11,$11,$00,$00,$00,$00,$00,$33,$45,$77 ; 8CDA
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8CEA
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8CFA
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8D0A
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,$08,$08 ; 8D1A
        FCB    $00,$00,$00,$00,$00,$00,$00,$88,$CC,$E6,$E2,$A1,$58,$BC,$56,$67 ; 8D2A
        FCB    $55,$9B,$53,$A6,$EE,$0C,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8D3A
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8D4A
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$08,$0C,$06,$22,$01,$01,$11,$13 ; 8D5A
        FCB    $2D,$8E,$00,$00,$00,$00,$40,$06,$41,$4C,$48,$C8,$CC,$EC,$EE,$EF ; 8D6A
        FCB    $DE,$FF,$FF,$FF,$33,$2A,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8D7A
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8D8A
        FCB    $00,$00,$00,$88,$44,$4C,$00,$88,$88,$44,$44,$4C,$2A,$2E,$2E,$2E ; 8D9A
        FCB    $95,$95,$1D,$86,$87,$1A,$1D,$77,$0E,$C3,$E1,$E1,$F0,$F0,$F0,$78 ; 8DAA
        FCB    $70,$BC,$AD,$56,$56,$23,$00,$00,$00,$00,$00,$88,$88,$88,$CC,$CC ; 8DBA
        FCB    $CC,$CC,$88,$00,$00,$00,$A2,$A6,$A6,$D1,$D3,$86,$21,$60,$FF,$55 ; 8DCA
        FCB    $02,$06,$1D,$EE,$00,$00,$BC,$78,$34,$B8,$56,$23,$22,$11,$00,$00 ; 8DDA
        FCB    $00,$00,$00,$33,$00,$00,$22,$11,$11,$00,$00,$00,$00,$00,$00,$00 ; 8DEA
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8DFA
        FCB    $00,$00,$00,$00,$6E,$0D,$00,$00,$00,$00,$00,$88,$CC,$CC,$EE,$EE ; 8E0A
        FCB    $E6,$66,$66,$6E,$AE,$6F,$00,$00,$00,$00,$FF,$13,$AB,$5F,$DB,$39 ; 8E1A
        FCB    $13,$FE,$CD,$09,$1A,$35,$00,$00,$00,$00,$11,$22,$45,$57,$56,$23 ; 8E2A
        FCB    $13,$13,$11,$1D,$F3,$62,$00,$04,$E6,$ED,$A7,$F5,$F4,$D6,$FB,$FD ; 8E3A
        FCB    $FE,$7F,$75,$BB,$BF,$FE,$FF,$3F,$F7,$FF,$B5,$13,$13,$31,$10,$09 ; 8E4A
        FCB    $DA,$2F,$AF,$D9,$57,$33,$2B,$53,$0F,$0F,$1F,$16,$B2,$B0,$9A,$19 ; 8E5A
        FCB    $8D,$46,$33,$00,$00,$00,$53,$42,$C3,$F7,$BF,$FF,$77,$33,$11,$11 ; 8E6A
        FCB    $00,$00,$00,$00,$00,$00,$07,$69,$4B,$07,$9E,$9A,$47,$45,$EE,$99 ; 8E7A
        FCB    $11,$00,$00,$00,$88,$88,$22,$77,$CC,$06,$0E,$0F,$0E,$0C,$00,$11 ; 8E8A
        FCB    $77,$11,$1D,$F1,$E1,$69,$00,$00,$00,$11,$11,$22,$45,$45,$02,$47 ; 8E9A
        FCB    $47,$44,$44,$22,$22,$22,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8EAA
        FCB    $00,$00,$00,$00,$00,$00,$88,$4C,$4C,$C4,$4C,$CC,$CC,$CC,$CC,$CC ; 8EBA
        FCB    $00,$00,$00,$00,$00,$00,$70,$70,$BC,$9E,$8F,$77,$FF,$06,$08,$FF ; 8ECA
        FCB    $00,$00,$00,$00,$00,$00,$11,$11,$00,$00,$00,$00,$00,$33,$45,$77 ; 8EDA
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8EEA
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8EFA
        FCB    $00,$08,$86,$7A,$36,$24,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8F0A
        FCB    $00,$E7,$01,$00,$00,$0C,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8F1A
        FCB    $6B,$05,$0C,$4C,$C7,$BF,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8F2A
        FCB    $CB,$8C,$80,$81,$EB,$52,$2C,$F0,$FE,$37,$11,$00,$00,$00,$00,$00 ; 8F3A
        FCB    $00,$00,$00,$00,$00,$00,$CB,$7C,$23,$00,$00,$00,$00,$00,$00,$00 ; 8F4A
        FCB    $00,$00,$00,$00,$00,$00,$23,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8F5A
        FCB    $00,$00,$00,$00,$00,$00,$33,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8F6A
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8F7A
        FCB    $00,$00,$00,$00,$00,$08,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8F8A
        FCB    $00,$00,$00,$65,$1D,$4D,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 8F9A
        FCB    $00,$00,$00,$00,$00,$88,$00,$00,$00,$00,$00,$88,$88,$CC,$CC,$CC ; 8FAA
        FCB    $CC,$CC,$88,$08,$FF,$B9,$88,$80,$88,$08,$00,$00,$00,$00,$00,$00 ; 8FBA
        FCB    $00,$00,$00,$00,$00,$00,$44,$4D,$81,$9E,$6D,$1F,$24,$6A,$C4,$C4 ; 8FCA
        FCB    $CC,$08,$88,$00,$00,$00,$CC,$C4,$EA,$6E,$7F,$EF,$CF,$6E,$EE,$EF ; 8FDA
        FCB    $BC,$FC,$EB,$FF,$EE,$00,$3E,$5B,$AD,$9A,$18,$18,$18,$99,$BD,$CF ; 8FEA
        FCB    $F5,$BF,$7B,$3F,$F7,$DF  ; 8FFA

* Headers of songs and FM effects, index = command number. 13-15 are empty, larger numbers run into the data behind.
* Header: number of tracks (b7 set = effect, one track on channel 7), tempo, then per track: sequence, first voice.
* One tick = (256 - tempo) periods of timer A, about 1.0 ms each.
snd_songs
        FCB    $00,$00                  ; 9000
        FDB    snd_song_01              ; 9002  01
        FDB    snd_fx_02                ; 9004  02
        FDB    snd_song_03              ; 9006  03
        FDB    snd_fx_04                ; 9008  04
        FDB    snd_song_05              ; 900A  05
        FDB    snd_song_06              ; 900C  06
        FDB    snd_song_07              ; 900E  07
        FDB    snd_song_08              ; 9010  08
        FDB    snd_song_09              ; 9012  09
        FDB    snd_song_0A              ; 9014  0A
        FDB    snd_song_0B              ; 9016  0B
        FDB    snd_song_0C              ; 9018  0C
        FDB    snd_song_0D              ; 901A  0D
        FDB    snd_song_0E              ; 901C  0E
        FDB    snd_fx_0F                ; 901E  0F
        FDB    snd_fx_10                ; 9020  10
        FDB    snd_fx_11                ; 9022  11
        FDB    snd_fx_12                ; 9024  12
        FCB    $00,$00                  ; 9026  unused numbers 13-15
        FCB    $00,$00                  ; 9028
        FCB    $00,$00                  ; 902A

* Command 01: song, 7 tracks, 16 ms per tick, 3168 ticks = 50.8 s, then repeats. Sent by the main CPU: attract mode, $834D and $80DC.
snd_song_01
        FCB    $07,$F0                  ; 902C  tracks, tempo
        FDB    snd_song_01_ch0          ; 902E  channel 0
        FDB    snd_voice_29             ; 9030
        FDB    snd_song_01_ch1          ; 9032  channel 1
        FDB    snd_voice_13             ; 9034
        FDB    snd_song_01_ch2          ; 9036  channel 2
        FDB    snd_voice_33             ; 9038
        FDB    snd_song_01_ch3          ; 903A  channel 3
        FDB    snd_voice_33             ; 903C
        FDB    snd_song_01_ch4          ; 903E  channel 4
        FDB    snd_voice_33             ; 9040
        FDB    snd_song_01_ch5          ; 9042  channel 5
        FDB    snd_voice_37             ; 9044
        FDB    snd_song_01_ch6          ; 9046  channel 6
        FDB    snd_voice_41             ; 9048
snd_song_01_ch0
        FCB    $86,$00                  ; 904A  transpose +0
        FCB    $88,$FA                  ; 904C  gate time
        FCB    $00,$60                  ; 904E
        FCB    $80                      ; 9050  loop A start
        FCB    $85,$C8                  ; 9051  level
        FCB    $33,$24,$35,$3C,$36,$24,$38,$3C,$33,$24,$35,$3C,$36,$24,$38,$3C ; 9053
        FCB    $33,$24,$35,$3C,$36,$24,$38,$3C ; 9063
        FCB    $85,$D2                  ; 906B  level
        FCB    $2F,$08,$33,$08,$36,$08,$3B,$08,$3D,$08,$3B,$08,$2F,$08,$31,$08 ; 906D
        FCB    $33,$08,$36,$08,$3B,$08,$32,$08,$35,$08,$3A,$08,$3E,$08,$41,$08 ; 907D
        FCB    $3F,$08,$3A,$08          ; 908D
        FCB    $84                      ; 9091  voice
        FDB    snd_voice_29             ; 9092
        FCB    $85,$DC                  ; 9094  level
        FCB    $00,$18,$3A,$0C,$3D,$0C,$3F,$30,$00,$0C,$42,$0C,$41,$12,$3F,$06 ; 9096
        FCB    $41,$30,$00,$0C,$44,$0C,$42,$12,$41,$06,$42,$30,$00,$0C,$46,$0C ; 90A6
        FCB    $44,$0C,$42,$0C,$44,$18,$3F,$0C,$44,$24,$44,$0C,$46,$0C,$47,$30 ; 90B6
        FCB    $00,$0C,$42,$0C,$42,$0C,$47,$0C,$46,$30,$00,$0C,$42,$0C,$42,$0C ; 90C6
        FCB    $46,$0C,$44,$90,$00,$18,$3A,$0C,$3D,$0C,$3F,$30,$00,$0C,$42,$0C ; 90D6
        FCB    $41,$12,$3F,$06,$41,$30,$00,$0C,$44,$0C,$42,$12,$41,$06,$42,$30 ; 90E6
        FCB    $00,$0C,$46,$0C,$44,$0C,$42,$0C,$44,$18,$3F,$0C,$44,$24,$44,$0C ; 90F6
        FCB    $46,$0C,$47,$30,$00,$0C,$42,$0C,$42,$0C,$47,$0C,$46,$30,$00,$0C ; 9106
        FCB    $42,$0C,$42,$0C,$46,$0C,$44,$30,$00,$0C,$44,$0C,$47,$0C,$49,$6C ; 9116
        FCB    $3F,$24,$41,$24,$44,$0C,$42,$54,$00,$18,$3F,$24,$41,$24,$3D,$0C ; 9126
        FCB    $42,$3C,$00,$30,$3F,$24,$41,$24,$44,$0C,$42,$3C,$00,$0C,$3F,$0C ; 9136
        FCB    $42,$0C,$44,$CC          ; 9146
        FCB    $82,$00                  ; 914A  end of loop A, 256 passes
        FCB    $87                      ; 914C  end of track
snd_song_01_ch1
        FCB    $86,$00                  ; 914D  transpose +0
        FCB    $85,$F0                  ; 914F  level
        FCB    $00,$60                  ; 9151
        FCB    $80                      ; 9153  loop A start
        FCB    $20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C ; 9154
        FCB    $20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C ; 9164
        FCB    $20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C ; 9174
        FCB    $20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C ; 9184
        FCB    $20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C ; 9194
        FCB    $20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C ; 91A4
        FCB    $25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$26,$18 ; 91B4
        FCB    $26,$0C,$26,$0C,$26,$0C,$00,$30,$27,$0C,$27,$0C,$27,$0C,$27,$0C ; 91C4
        FCB    $27,$0C,$27,$0C,$27,$0C,$27,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C ; 91D4
        FCB    $25,$0C,$25,$0C,$25,$0C,$25,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; 91E4
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C ; 91F4
        FCB    $20,$0C,$20,$0C,$22,$0C,$22,$0C,$23,$0C,$23,$0C,$23,$0C,$23,$0C ; 9204
        FCB    $23,$0C,$23,$0C,$23,$0C,$23,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C ; 9214
        FCB    $22,$0C,$22,$0C,$22,$0C,$22,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C ; 9224
        FCB    $20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C ; 9234
        FCB    $00,$30,$27,$0C,$27,$0C,$27,$0C,$27,$0C,$27,$0C,$27,$0C,$27,$0C ; 9244
        FCB    $27,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C ; 9254
        FCB    $25,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; 9264
        FCB    $1E,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$22,$0C ; 9274
        FCB    $22,$0C,$23,$0C,$23,$0C,$23,$0C,$23,$0C,$23,$0C,$23,$0C,$23,$0C ; 9284
        FCB    $23,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C ; 9294
        FCB    $22,$0C,$28,$0C,$28,$0C,$28,$0C,$28,$0C,$28,$0C,$28,$0C,$27,$0C ; 92A4
        FCB    $25,$18,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C ; 92B4
        FCB    $20,$24,$22,$30,$23,$18,$27,$0C,$25,$0C,$23,$0C,$1E,$06,$20,$06 ; 92C4
        FCB    $25,$0C,$23,$0C,$22,$0C,$20,$24,$22,$30,$27,$18,$1E,$18,$2A,$0C ; 92D4
        FCB    $20,$0C,$2C,$0C,$22,$0C,$2E,$0C,$20,$24,$22,$30,$23,$18,$2F,$0C ; 92E4
        FCB    $22,$0C,$2E,$0C,$1E,$0C,$20,$0C,$23,$0C,$25,$18,$25,$0C,$25,$0C ; 92F4
        FCB    $25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C ; 9304
        FCB    $25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C ; 9314
        FCB    $82,$00                  ; 931E  end of loop A, 256 passes
        FCB    $87                      ; 9320  end of track
snd_song_01_ch2
        FCB    $00,$60                  ; 9321
        FCB    $80                      ; 9323  loop A start
        FCB    $00,$18                  ; 9324
        FCB    $84                      ; 9326  voice
        FDB    snd_voice_33             ; 9327
        FCB    $85,$D2                  ; 9329  level
        FCB    $86,$0C                  ; 932B  transpose +12
        FCB    $27,$0C,$00,$0C,$00,$18,$29,$18,$00,$18,$2A,$0C,$00,$0C,$00,$18 ; 932D
        FCB    $2C,$18,$00,$18,$27,$0C,$00,$0C,$00,$18,$29,$18,$00,$18,$2A,$0C ; 933D
        FCB    $00,$0C,$00,$18,$2C,$18,$00,$18,$27,$0C,$00,$0C,$00,$18,$29,$18 ; 934D
        FCB    $00,$18,$2A,$0C,$00,$0C,$00,$18,$2C,$18,$2A,$48,$2A,$0C,$2E,$3C ; 935D
        FCB    $86,$00                  ; 936D  transpose +0
        FCB    $84                      ; 936F  voice
        FDB    snd_voice_20             ; 9370
        FCB    $85,$BE                  ; 9372  level
        FCB    $00,$30,$2A,$06,$2A,$06,$00,$06,$2A,$06,$2A,$06,$00,$06,$2A,$06 ; 9374
        FCB    $2A,$06,$00,$06,$2A,$06,$2A,$06,$00,$06,$2A,$0C,$2A,$0C,$2C,$06 ; 9384
        FCB    $2C,$06,$00,$06,$2C,$06,$2C,$06,$00,$06,$2C,$06,$2C,$06,$00,$06 ; 9394
        FCB    $2C,$06,$2C,$06,$00,$06,$2C,$0C,$2C,$0C,$2E,$06,$2E,$06,$00,$06 ; 93A4
        FCB    $2E,$06,$2E,$06,$00,$06,$2E,$06,$2E,$06,$00,$06,$2E,$06,$2E,$06 ; 93B4
        FCB    $00,$06,$2E,$0C,$2E,$0C,$30,$06,$30,$06,$00,$06,$30,$06,$30,$06 ; 93C4
        FCB    $00,$06,$30,$06,$30,$06,$00,$06,$30,$06,$30,$06,$00,$06,$30,$0C ; 93D4
        FCB    $30,$0C,$2F,$06,$2F,$06,$00,$06,$2F,$06,$2F,$06,$00,$06,$2F,$06 ; 93E4
        FCB    $2F,$06,$00,$06,$2F,$06,$2F,$06,$00,$06,$2F,$0C,$2F,$0C,$2E,$06 ; 93F4
        FCB    $2E,$06,$00,$06,$2E,$06,$2E,$06,$00,$06,$2E,$06,$2E,$06,$00,$06 ; 9404
        FCB    $2E,$06,$2E,$06,$00,$06,$2E,$0C,$2E,$0C,$2C,$06,$2C,$06,$00,$06 ; 9414
        FCB    $2C,$06,$2C,$06,$00,$06,$2C,$06,$2C,$06,$00,$06,$2C,$06,$2C,$06 ; 9424
        FCB    $00,$06,$2C,$0C,$2C,$0C,$00,$60,$2A,$06,$2A,$06,$00,$06,$2A,$06 ; 9434
        FCB    $2A,$06,$00,$06,$2A,$06,$2A,$06,$00,$06,$2A,$06,$2A,$06,$00,$06 ; 9444
        FCB    $2A,$0C,$2A,$0C,$2C,$06,$2C,$06,$00,$06,$2C,$06,$2C,$06,$00,$06 ; 9454
        FCB    $2C,$06,$2C,$06,$00,$06,$2C,$06,$2C,$06,$00,$06,$2C,$0C,$2C,$0C ; 9464
        FCB    $2E,$06,$2E,$06,$00,$06,$2E,$06,$2E,$06,$00,$06,$2E,$06,$2E,$06 ; 9474
        FCB    $00,$06,$2E,$06,$2E,$06,$00,$06,$2E,$0C,$2E,$0C,$30,$06,$30,$06 ; 9484
        FCB    $00,$06,$30,$06,$30,$06,$00,$06,$30,$06,$30,$06,$00,$06,$30,$06 ; 9494
        FCB    $30,$06,$00,$06,$30,$0C,$30,$0C,$2F,$06,$2F,$06,$00,$06,$2F,$06 ; 94A4
        FCB    $2F,$06,$00,$06,$2F,$06,$2F,$06,$00,$06,$2F,$06,$2F,$06,$00,$06 ; 94B4
        FCB    $2F,$0C,$2F,$0C,$2E,$06,$2E,$06,$00,$06,$2E,$06,$2E,$06,$00,$06 ; 94C4
        FCB    $2E,$06,$2E,$06,$00,$06,$2E,$06,$2E,$06,$00,$06,$2E,$0C,$2E,$0C ; 94D4
        FCB    $2C,$06,$2C,$06,$00,$06,$2C,$06,$2C,$06,$00,$06,$2C,$06,$2C,$06 ; 94E4
        FCB    $00,$06,$2C,$06,$2C,$0C,$2F,$0C,$31,$6C ; 94F4
        FCB    $84                      ; 94FE  voice
        FDB    snd_voice_24             ; 94FF
        FCB    $86,$00                  ; 9501  transpose +0
        FCB    $85,$CD                  ; 9503  level
        FCB    $27,$24,$29,$30,$2A,$24  ; 9505
        FCB    $86,$0C                  ; 950B  transpose +12
        FCB    $2A,$0C,$00,$0C,$2A,$06,$2A,$06,$00,$06,$2A,$06,$2A,$0C,$2A,$0C ; 950D
        FCB    $86,$F4                  ; 951D  transpose -12
        FCB    $27,$24,$29,$30,$2A,$24  ; 951F
        FCB    $86,$0C                  ; 9525  transpose +12
        FCB    $2A,$0C,$00,$06,$2A,$06,$00,$06,$2A,$06,$2A,$06,$2A,$06,$2A,$06 ; 9527
        FCB    $2A,$06,$00,$06,$2A,$06  ; 9537
        FCB    $86,$F4                  ; 953D  transpose -12
        FCB    $27,$24,$29,$30,$2A,$24  ; 953F
        FCB    $86,$0C                  ; 9545  transpose +12
        FCB    $2A,$0C,$00,$0C,$2A,$06,$2A,$06,$27,$0C,$2A,$0C ; 9547
        FCB    $84                      ; 9553  voice
        FDB    snd_voice_33             ; 9554
        FCB    $85,$C8                  ; 9556  level
        FCB    $86,$0C                  ; 9558  transpose +12
        FCB    $2C,$CC                  ; 955A
        FCB    $86,$F4                  ; 955C  transpose -12
        FCB    $82,$00                  ; 955E  end of loop A, 256 passes
        FCB    $87                      ; 9560  end of track
snd_song_01_ch3
        FCB    $00,$60                  ; 9561
        FCB    $80                      ; 9563  loop A start
        FCB    $00,$0C                  ; 9564
        FCB    $86,$0C                  ; 9566  transpose +12
        FCB    $84                      ; 9568  voice
        FDB    snd_voice_33             ; 9569
        FCB    $85,$D2                  ; 956B  level
        FCB    $23,$18,$00,$0C,$00,$0C,$25,$24,$00,$0C,$27,$18,$00,$0C,$00,$0C ; 956D
        FCB    $29,$24,$00,$0C,$23,$18,$00,$0C,$00,$0C,$25,$24,$00,$0C,$27,$18 ; 957D
        FCB    $00,$0C,$00,$0C,$29,$24,$00,$0C,$23,$18,$00,$0C,$00,$0C,$25,$24 ; 958D
        FCB    $00,$0C,$27,$18,$00,$0C,$00,$0C,$29,$24,$27,$54,$29,$3C ; 959D
        FCB    $84                      ; 95AB  voice
        FDB    snd_voice_20             ; 95AC
        FCB    $85,$BE                  ; 95AE  level
        FCB    $86,$00                  ; 95B0  transpose +0
        FCB    $00,$30,$27,$06,$27,$06,$00,$06,$27,$06,$27,$06,$00,$06,$27,$06 ; 95B2
        FCB    $27,$06,$00,$06,$27,$06,$27,$06,$00,$06,$27,$0C,$27,$0C,$29,$06 ; 95C2
        FCB    $29,$06,$00,$06,$29,$06,$29,$06,$00,$06,$29,$06,$29,$06,$00,$06 ; 95D2
        FCB    $29,$06,$29,$06,$00,$06,$29,$0C,$29,$0C,$2A,$06,$2A,$06,$00,$06 ; 95E2
        FCB    $2A,$06,$2A,$06,$00,$06,$2A,$06,$2A,$06,$00,$06,$2A,$06,$2A,$06 ; 95F2
        FCB    $00,$06,$2A,$0C,$2A,$0C,$2C,$06,$2C,$06,$00,$06,$2C,$06,$2C,$06 ; 9602
        FCB    $00,$06,$2C,$06,$2C,$06,$00,$06,$2C,$06,$2C,$06,$00,$06,$2C,$0C ; 9612
        FCB    $2C,$0C,$2A,$06,$2A,$06,$00,$06,$2A,$06,$2A,$06,$00,$06,$2A,$06 ; 9622
        FCB    $2A,$06,$00,$06,$2A,$06,$2A,$06,$00,$06,$2A,$0C,$2A,$0C,$29,$06 ; 9632
        FCB    $29,$06,$00,$06,$29,$06,$29,$06,$00,$06,$29,$06,$29,$06,$00,$06 ; 9642
        FCB    $29,$06,$29,$06,$00,$06,$29,$0C,$29,$0C,$27,$06,$27,$06,$00,$06 ; 9652
        FCB    $27,$06,$27,$06,$00,$06,$27,$06,$27,$06,$00,$06,$27,$06,$27,$06 ; 9662
        FCB    $00,$06,$27,$0C,$27,$0C,$00,$60,$27,$06,$27,$06,$00,$06,$27,$06 ; 9672
        FCB    $27,$06,$00,$06,$27,$06,$27,$06,$00,$06,$27,$06,$27,$06,$00,$06 ; 9682
        FCB    $27,$0C,$27,$0C,$29,$06,$29,$06,$00,$06,$29,$06,$29,$06,$00,$06 ; 9692
        FCB    $29,$06,$29,$06,$00,$06,$29,$06,$29,$06,$00,$06,$29,$0C,$29,$0C ; 96A2
        FCB    $2A,$06,$2A,$06,$00,$06,$2A,$06,$2A,$06,$00,$06,$2A,$06,$2A,$06 ; 96B2
        FCB    $00,$06,$2A,$06,$2A,$06,$00,$06,$2A,$0C,$2A,$0C,$2C,$06,$2C,$06 ; 96C2
        FCB    $00,$06,$2C,$06,$2C,$06,$00,$06,$2C,$06,$2C,$06,$00,$06,$2C,$06 ; 96D2
        FCB    $2C,$06,$00,$06,$2C,$0C,$2C,$0C,$2A,$06,$2A,$06,$00,$06,$2A,$06 ; 96E2
        FCB    $2A,$06,$00,$06,$2A,$06,$2A,$06,$00,$06,$2A,$06,$2A,$06,$00,$06 ; 96F2
        FCB    $2A,$0C,$2A,$0C,$29,$06,$29,$06,$00,$06,$29,$06,$29,$06,$00,$06 ; 9702
        FCB    $29,$06,$29,$06,$00,$06,$29,$06,$29,$06,$00,$06,$29,$0C,$29,$0C ; 9712
        FCB    $27,$06,$27,$06,$00,$06,$27,$06,$27,$06,$00,$06,$27,$06,$27,$06 ; 9722
        FCB    $00,$06,$27,$06,$27,$0C,$2A,$0C,$2C,$6C ; 9732
        FCB    $84                      ; 973C  voice
        FDB    snd_voice_24             ; 973D
        FCB    $85,$CD                  ; 973F  level
        FCB    $86,$00                  ; 9741  transpose +0
        FCB    $2F,$24,$25,$30,$27,$24  ; 9743
        FCB    $86,$0C                  ; 9749  transpose +12
        FCB    $27,$0C,$00,$0C,$27,$06,$27,$06,$00,$06,$27,$06,$27,$0C,$27,$0C ; 974B
        FCB    $86,$F4                  ; 975B  transpose -12
        FCB    $2F,$24,$25,$30,$27,$24  ; 975D
        FCB    $86,$0C                  ; 9763  transpose +12
        FCB    $27,$0C,$00,$06,$27,$06,$00,$06,$27,$06,$27,$06,$27,$06,$27,$06 ; 9765
        FCB    $27,$06,$00,$06,$27,$06  ; 9775
        FCB    $86,$F4                  ; 977B  transpose -12
        FCB    $2F,$24,$25,$30,$27,$24  ; 977D
        FCB    $86,$0C                  ; 9783  transpose +12
        FCB    $27,$0C,$00,$0C,$27,$06,$27,$06,$2F,$0C,$27,$0C ; 9785
        FCB    $84                      ; 9791  voice
        FDB    snd_voice_33             ; 9792
        FCB    $85,$C8                  ; 9794  level
        FCB    $86,$0C                  ; 9796  transpose +12
        FCB    $27,$CC                  ; 9798
        FCB    $86,$F4                  ; 979A  transpose -12
        FCB    $82,$00                  ; 979C  end of loop A, 256 passes
        FCB    $87                      ; 979E  end of track
snd_song_01_ch4
        FCB    $00,$60                  ; 979F
        FCB    $80                      ; 97A1  loop A start
        FCB    $84                      ; 97A2  voice
        FDB    snd_voice_33             ; 97A3
        FCB    $85,$D2                  ; 97A5  level
        FCB    $86,$0C                  ; 97A7  transpose +12
        FCB    $1E,$24,$20,$3C,$23,$24,$25,$3C,$1E,$24,$20,$3C,$23,$24,$25,$30 ; 97A9
        FCB    $31,$0C,$1E,$24,$20,$3C,$23,$24,$25,$3C,$23,$54,$26,$3C ; 97B9
        FCB    $84                      ; 97C7  voice
        FDB    snd_voice_29             ; 97C8
        FCB    $86,$F4                  ; 97CA  transpose -12
        FCB    $85,$D2                  ; 97CC  level
        FCB    $88,$FA                  ; 97CE  gate time
        FCB    $00,$30,$33,$60,$35,$60,$36,$60,$38,$60,$3B,$60,$3D,$60,$3F,$60 ; 97D0
        FCB    $00,$60,$33,$60,$35,$60,$36,$60,$38,$60,$3B,$60,$3D,$60,$3F,$54 ; 97E0
        FCB    $42,$6C                  ; 97F0
        FCB    $84                      ; 97F2  voice
        FDB    snd_voice_24             ; 97F3
        FCB    $85,$D2                  ; 97F5  level
        FCB    $88,$C8                  ; 97F7  gate time
        FCB    $86,$00                  ; 97F9  transpose +0
        FCB    $1E,$24,$20,$30,$22,$24  ; 97FB
        FCB    $86,$0C                  ; 9801  transpose +12
        FCB    $22,$0C,$00,$0C,$22,$06,$22,$06,$00,$06,$22,$06,$22,$0C,$22,$0C ; 9803
        FCB    $86,$00                  ; 9813  transpose +0
        FCB    $1E,$24,$20,$30,$22,$24  ; 9815
        FCB    $86,$0C                  ; 981B  transpose +12
        FCB    $22,$0C,$00,$06,$22,$06,$00,$06,$22,$06,$22,$06,$22,$06,$22,$06 ; 981D
        FCB    $22,$06,$00,$06,$22,$06  ; 982D
        FCB    $86,$00                  ; 9833  transpose +0
        FCB    $1E,$24,$20,$30,$22,$24  ; 9835
        FCB    $86,$0C                  ; 983B  transpose +12
        FCB    $22,$0C,$00,$0C,$22,$06,$22,$06,$1E,$0C,$22,$0C ; 983D
        FCB    $84                      ; 9849  voice
        FDB    snd_voice_33             ; 984A
        FCB    $85,$C8                  ; 984C  level
        FCB    $86,$0C                  ; 984E  transpose +12
        FCB    $25,$CC                  ; 9850
        FCB    $86,$00                  ; 9852  transpose +0
        FCB    $82,$00                  ; 9854  end of loop A, 256 passes
        FCB    $87                      ; 9856  end of track
snd_song_01_ch5
        FCB    $86,$00                  ; 9857  transpose +0
        FCB    $85,$E6                  ; 9859  level
        FCB    $00,$30,$29,$06,$20,$06,$00,$06,$29,$06,$24,$0C,$24,$0C ; 985B
        FCB    $80                      ; 9869  loop A start
        FCB    $84                      ; 986A  voice
        FDB    snd_voice_39             ; 986B
        FCB    $85,$D2                  ; 986D  level
        FCB    $81                      ; 986F  loop B start
        FCB    $3D,$0C,$3D,$0C          ; 9870
        FCB    $84                      ; 9874  voice
        FDB    snd_voice_40             ; 9875
        FCB    $85,$E6                  ; 9877  level
        FCB    $31,$0C                  ; 9879
        FCB    $84                      ; 987B  voice
        FDB    snd_voice_39             ; 987C
        FCB    $85,$D2                  ; 987E  level
        FCB    $3D,$0C,$3D,$0C,$3D,$0C  ; 9880
        FCB    $84                      ; 9886  voice
        FDB    snd_voice_40             ; 9887
        FCB    $85,$E6                  ; 9889  level
        FCB    $31,$0C                  ; 988B
        FCB    $84                      ; 988D  voice
        FDB    snd_voice_39             ; 988E
        FCB    $85,$D2                  ; 9890  level
        FCB    $3D,$0C                  ; 9892
        FCB    $83,$03                  ; 9894  end of loop B, 3 passes
        FCB    $84                      ; 9896  voice
        FDB    snd_voice_39             ; 9897
        FCB    $85,$D2                  ; 9899  level
        FCB    $3D,$0C,$3D,$0C          ; 989B
        FCB    $84                      ; 989F  voice
        FDB    snd_voice_40             ; 98A0
        FCB    $85,$E6                  ; 98A2  level
        FCB    $31,$0C                  ; 98A4
        FCB    $84                      ; 98A6  voice
        FDB    snd_voice_39             ; 98A7
        FCB    $85,$D2                  ; 98A9  level
        FCB    $3D,$0C,$3D,$0C,$3D,$0C  ; 98AB
        FCB    $84                      ; 98B1  voice
        FDB    snd_voice_40             ; 98B2
        FCB    $85,$E6                  ; 98B4  level
        FCB    $31,$0C,$31,$0C          ; 98B6
        FCB    $84                      ; 98BA  voice
        FDB    snd_voice_39             ; 98BB
        FCB    $85,$D2                  ; 98BD  level
        FCB    $81                      ; 98BF  loop B start
        FCB    $3D,$0C,$3D,$0C          ; 98C0
        FCB    $84                      ; 98C4  voice
        FDB    snd_voice_40             ; 98C5
        FCB    $85,$E6                  ; 98C7  level
        FCB    $31,$0C                  ; 98C9
        FCB    $84                      ; 98CB  voice
        FDB    snd_voice_39             ; 98CC
        FCB    $85,$D2                  ; 98CE  level
        FCB    $3D,$0C,$3D,$0C,$3D,$0C  ; 98D0
        FCB    $84                      ; 98D6  voice
        FDB    snd_voice_40             ; 98D7
        FCB    $85,$E6                  ; 98D9  level
        FCB    $31,$0C                  ; 98DB
        FCB    $84                      ; 98DD  voice
        FDB    snd_voice_39             ; 98DE
        FCB    $85,$D2                  ; 98E0  level
        FCB    $3D,$0C                  ; 98E2
        FCB    $83,$03                  ; 98E4  end of loop B, 3 passes
        FCB    $84                      ; 98E6  voice
        FDB    snd_voice_40             ; 98E7
        FCB    $85,$E6                  ; 98E9  level
        FCB    $31,$0C,$31,$0C,$31,$0C,$31,$0C,$00,$18,$31,$06,$31,$06,$00,$06 ; 98EB
        FCB    $31,$06                  ; 98FB
        FCB    $84                      ; 98FD  voice
        FDB    snd_voice_39             ; 98FE
        FCB    $85,$D2                  ; 9900  level
        FCB    $81                      ; 9902  loop B start
        FCB    $3D,$0C,$3D,$0C          ; 9903
        FCB    $84                      ; 9907  voice
        FDB    snd_voice_40             ; 9908
        FCB    $85,$E6                  ; 990A  level
        FCB    $31,$0C                  ; 990C
        FCB    $84                      ; 990E  voice
        FDB    snd_voice_39             ; 990F
        FCB    $85,$D2                  ; 9911  level
        FCB    $3D,$0C,$3D,$0C,$3D,$0C  ; 9913
        FCB    $84                      ; 9919  voice
        FDB    snd_voice_40             ; 991A
        FCB    $85,$E6                  ; 991C  level
        FCB    $31,$0C                  ; 991E
        FCB    $84                      ; 9920  voice
        FDB    snd_voice_39             ; 9921
        FCB    $85,$D2                  ; 9923  level
        FCB    $3D,$0C                  ; 9925
        FCB    $83,$03                  ; 9927  end of loop B, 3 passes
        FCB    $84                      ; 9929  voice
        FDB    snd_voice_39             ; 992A
        FCB    $85,$D2                  ; 992C  level
        FCB    $3D,$0C,$3D,$0C          ; 992E
        FCB    $84                      ; 9932  voice
        FDB    snd_voice_40             ; 9933
        FCB    $85,$E6                  ; 9935  level
        FCB    $31,$0C                  ; 9937
        FCB    $84                      ; 9939  voice
        FDB    snd_voice_39             ; 993A
        FCB    $85,$D2                  ; 993C  level
        FCB    $3D,$0C,$3D,$0C,$3D,$0C  ; 993E
        FCB    $84                      ; 9944  voice
        FDB    snd_voice_40             ; 9945
        FCB    $85,$E6                  ; 9947  level
        FCB    $31,$0C,$31,$0C          ; 9949
        FCB    $84                      ; 994D  voice
        FDB    snd_voice_39             ; 994E
        FCB    $85,$D2                  ; 9950  level
        FCB    $81                      ; 9952  loop B start
        FCB    $3D,$0C,$3D,$0C          ; 9953
        FCB    $84                      ; 9957  voice
        FDB    snd_voice_40             ; 9958
        FCB    $85,$E6                  ; 995A  level
        FCB    $31,$0C                  ; 995C
        FCB    $84                      ; 995E  voice
        FDB    snd_voice_39             ; 995F
        FCB    $85,$D2                  ; 9961  level
        FCB    $3D,$0C,$3D,$0C,$3D,$0C  ; 9963
        FCB    $84                      ; 9969  voice
        FDB    snd_voice_40             ; 996A
        FCB    $85,$E6                  ; 996C  level
        FCB    $31,$0C                  ; 996E
        FCB    $84                      ; 9970  voice
        FDB    snd_voice_39             ; 9971
        FCB    $85,$D2                  ; 9973  level
        FCB    $3D,$0C                  ; 9975
        FCB    $83,$03                  ; 9977  end of loop B, 3 passes
        FCB    $84                      ; 9979  voice
        FDB    snd_voice_37             ; 997A
        FCB    $85,$E6                  ; 997C  level
        FCB    $29,$06,$29,$06,$25,$0C,$22,$0C,$1E,$0C ; 997E
        FCB    $84                      ; 9988  voice
        FDB    snd_voice_40             ; 9989
        FCB    $85,$E6                  ; 998B  level
        FCB    $00,$18,$31,$06,$31,$06,$00,$06,$31,$06 ; 998D
        FCB    $84                      ; 9997  voice
        FDB    snd_voice_39             ; 9998
        FCB    $85,$D2                  ; 999A  level
        FCB    $81                      ; 999C  loop B start
        FCB    $3D,$0C,$3D,$0C          ; 999D
        FCB    $84                      ; 99A1  voice
        FDB    snd_voice_40             ; 99A2
        FCB    $85,$E6                  ; 99A4  level
        FCB    $31,$0C                  ; 99A6
        FCB    $84                      ; 99A8  voice
        FDB    snd_voice_39             ; 99A9
        FCB    $85,$D2                  ; 99AB  level
        FCB    $3D,$0C,$3D,$0C,$3D,$0C  ; 99AD
        FCB    $84                      ; 99B3  voice
        FDB    snd_voice_40             ; 99B4
        FCB    $85,$E6                  ; 99B6  level
        FCB    $31,$0C                  ; 99B8
        FCB    $84                      ; 99BA  voice
        FDB    snd_voice_39             ; 99BB
        FCB    $85,$D2                  ; 99BD  level
        FCB    $3D,$0C                  ; 99BF
        FCB    $83,$03                  ; 99C1  end of loop B, 3 passes
        FCB    $84                      ; 99C3  voice
        FDB    snd_voice_39             ; 99C4
        FCB    $85,$D2                  ; 99C6  level
        FCB    $3D,$0C,$3D,$0C          ; 99C8
        FCB    $84                      ; 99CC  voice
        FDB    snd_voice_40             ; 99CD
        FCB    $85,$E6                  ; 99CF  level
        FCB    $31,$0C                  ; 99D1
        FCB    $84                      ; 99D3  voice
        FDB    snd_voice_39             ; 99D4
        FCB    $85,$D2                  ; 99D6  level
        FCB    $3D,$0C,$3D,$0C,$3D,$0C  ; 99D8
        FCB    $84                      ; 99DE  voice
        FDB    snd_voice_40             ; 99DF
        FCB    $85,$E6                  ; 99E1  level
        FCB    $31,$0C,$31,$0C          ; 99E3
        FCB    $84                      ; 99E7  voice
        FDB    snd_voice_39             ; 99E8
        FCB    $85,$D2                  ; 99EA  level
        FCB    $3D,$0C,$3D,$0C          ; 99EC
        FCB    $84                      ; 99F0  voice
        FDB    snd_voice_40             ; 99F1
        FCB    $85,$E6                  ; 99F3  level
        FCB    $31,$0C                  ; 99F5
        FCB    $84                      ; 99F7  voice
        FDB    snd_voice_39             ; 99F8
        FCB    $85,$D2                  ; 99FA  level
        FCB    $3D,$0C,$3D,$0C,$3D,$0C  ; 99FC
        FCB    $84                      ; 9A02  voice
        FDB    snd_voice_40             ; 9A03
        FCB    $85,$E6                  ; 9A05  level
        FCB    $31,$0C                  ; 9A07
        FCB    $84                      ; 9A09  voice
        FDB    snd_voice_39             ; 9A0A
        FCB    $85,$D2                  ; 9A0C  level
        FCB    $3D,$0C                  ; 9A0E
        FCB    $84                      ; 9A10  voice
        FDB    snd_voice_39             ; 9A11
        FCB    $85,$D2                  ; 9A13  level
        FCB    $3D,$0C,$3D,$0C          ; 9A15
        FCB    $84                      ; 9A19  voice
        FDB    snd_voice_40             ; 9A1A
        FCB    $85,$E6                  ; 9A1C  level
        FCB    $31,$0C                  ; 9A1E
        FCB    $84                      ; 9A20  voice
        FDB    snd_voice_39             ; 9A21
        FCB    $85,$D2                  ; 9A23  level
        FCB    $3D,$0C,$3D,$0C,$3D,$0C  ; 9A25
        FCB    $84                      ; 9A2B  voice
        FDB    snd_voice_40             ; 9A2C
        FCB    $85,$E6                  ; 9A2E  level
        FCB    $31,$0C                  ; 9A30
        FCB    $84                      ; 9A32  voice
        FDB    snd_voice_39             ; 9A33
        FCB    $85,$D2                  ; 9A35  level
        FCB    $3D,$0C                  ; 9A37
        FCB    $84                      ; 9A39  voice
        FDB    snd_voice_39             ; 9A3A
        FCB    $85,$D2                  ; 9A3C  level
        FCB    $3D,$0C,$3D,$0C          ; 9A3E
        FCB    $84                      ; 9A42  voice
        FDB    snd_voice_40             ; 9A43
        FCB    $85,$E6                  ; 9A45  level
        FCB    $31,$0C                  ; 9A47
        FCB    $84                      ; 9A49  voice
        FDB    snd_voice_39             ; 9A4A
        FCB    $85,$D2                  ; 9A4C  level
        FCB    $3D,$0C,$3D,$0C          ; 9A4E
        FCB    $84                      ; 9A52  voice
        FDB    snd_voice_40             ; 9A53
        FCB    $85,$E6                  ; 9A55  level
        FCB    $31,$0C,$31,$0C,$31,$0C  ; 9A57
        FCB    $84                      ; 9A5D  voice
        FDB    snd_voice_39             ; 9A5E
        FCB    $85,$D2                  ; 9A60  level
        FCB    $3D,$0C                  ; 9A62
        FCB    $84                      ; 9A64  voice
        FDB    snd_voice_40             ; 9A65
        FCB    $85,$E6                  ; 9A67  level
        FCB    $31,$0C,$31,$0C          ; 9A69
        FCB    $84                      ; 9A6D  voice
        FDB    snd_voice_39             ; 9A6E
        FCB    $85,$D2                  ; 9A70  level
        FCB    $3D,$0C,$3D,$0C,$3D,$0C  ; 9A72
        FCB    $84                      ; 9A78  voice
        FDB    snd_voice_40             ; 9A79
        FCB    $85,$E6                  ; 9A7B  level
        FCB    $36,$06,$36,$06,$33,$06,$33,$06 ; 9A7D
        FCB    $81                      ; 9A85  loop B start
        FCB    $84                      ; 9A86  voice
        FDB    snd_voice_39             ; 9A87
        FCB    $85,$D2                  ; 9A89  level
        FCB    $3D,$0C,$3D,$0C          ; 9A8B
        FCB    $84                      ; 9A8F  voice
        FDB    snd_voice_40             ; 9A90
        FCB    $85,$E6                  ; 9A92  level
        FCB    $31,$0C                  ; 9A94
        FCB    $84                      ; 9A96  voice
        FDB    snd_voice_39             ; 9A97
        FCB    $85,$D2                  ; 9A99  level
        FCB    $3D,$0C,$3D,$0C,$3D,$0C  ; 9A9B
        FCB    $84                      ; 9AA1  voice
        FDB    snd_voice_40             ; 9AA2
        FCB    $85,$E6                  ; 9AA4  level
        FCB    $31,$0C                  ; 9AA6
        FCB    $84                      ; 9AA8  voice
        FDB    snd_voice_39             ; 9AA9
        FCB    $85,$D2                  ; 9AAB  level
        FCB    $3D,$0C                  ; 9AAD
        FCB    $84                      ; 9AAF  voice
        FDB    snd_voice_39             ; 9AB0
        FCB    $85,$D2                  ; 9AB2  level
        FCB    $3D,$0C,$3D,$0C          ; 9AB4
        FCB    $84                      ; 9AB8  voice
        FDB    snd_voice_40             ; 9AB9
        FCB    $85,$E6                  ; 9ABB  level
        FCB    $31,$0C                  ; 9ABD
        FCB    $84                      ; 9ABF  voice
        FDB    snd_voice_39             ; 9AC0
        FCB    $85,$D2                  ; 9AC2  level
        FCB    $3D,$0C,$3D,$0C,$3D,$0C  ; 9AC4
        FCB    $84                      ; 9ACA  voice
        FDB    snd_voice_40             ; 9ACB
        FCB    $85,$E6                  ; 9ACD  level
        FCB    $31,$0C,$31,$0C          ; 9ACF
        FCB    $83,$03                  ; 9AD3  end of loop B, 3 passes
        FCB    $84                      ; 9AD5  voice
        FDB    snd_voice_39             ; 9AD6
        FCB    $85,$D2                  ; 9AD8  level
        FCB    $3D,$0C,$3D,$0C          ; 9ADA
        FCB    $84                      ; 9ADE  voice
        FDB    snd_voice_40             ; 9ADF
        FCB    $85,$E6                  ; 9AE1  level
        FCB    $31,$0C                  ; 9AE3
        FCB    $84                      ; 9AE5  voice
        FDB    snd_voice_39             ; 9AE6
        FCB    $85,$D2                  ; 9AE8  level
        FCB    $3D,$0C,$3D,$0C,$3D,$0C  ; 9AEA
        FCB    $84                      ; 9AF0  voice
        FDB    snd_voice_40             ; 9AF1
        FCB    $85,$E6                  ; 9AF3  level
        FCB    $31,$0C                  ; 9AF5
        FCB    $84                      ; 9AF7  voice
        FDB    snd_voice_39             ; 9AF8
        FCB    $85,$D2                  ; 9AFA  level
        FCB    $3D,$0C                  ; 9AFC
        FCB    $84                      ; 9AFE  voice
        FDB    snd_voice_40             ; 9AFF
        FCB    $85,$E6                  ; 9B01  level
        FCB    $00,$0C,$31,$0C,$31,$0C,$31,$0C,$31,$0C,$31,$0C,$31,$06,$31,$06 ; 9B03
        FCB    $31,$06,$31,$06          ; 9B13
        FCB    $82,$00                  ; 9B17  end of loop A, 256 passes
        FCB    $87                      ; 9B19  end of track
snd_song_01_ch6
        FCB    $85,$E6                  ; 9B1A  level
        FCB    $00,$60                  ; 9B1C
        FCB    $80                      ; 9B1E  loop A start
        FCB    $22,$18,$00,$18,$22,$18,$00,$18,$22,$18,$00,$18,$22,$0C,$22,$0C ; 9B1F
        FCB    $00,$18,$22,$18,$00,$18,$22,$18,$00,$18,$22,$18,$00,$18,$22,$0C ; 9B2F
        FCB    $22,$0C,$00,$18,$22,$18,$00,$18,$22,$18,$00,$18,$22,$18,$00,$18 ; 9B3F
        FCB    $22,$0C,$22,$0C,$00,$18,$22,$18,$00,$18,$22,$18,$00,$18,$22,$18 ; 9B4F
        FCB    $00,$18,$00,$30,$22,$18,$00,$18,$22,$18,$00,$18,$22,$18,$00,$18 ; 9B5F
        FCB    $22,$0C,$22,$0C,$00,$18,$22,$18,$00,$18,$22,$18,$00,$18,$22,$18 ; 9B6F
        FCB    $00,$18,$22,$0C,$22,$0C,$00,$18,$22,$18,$00,$18,$22,$18,$00,$18 ; 9B7F
        FCB    $22,$18,$00,$18,$22,$0C,$22,$0C,$00,$18,$22,$18,$00,$18,$22,$18 ; 9B8F
        FCB    $00,$18,$22,$18,$00,$18,$00,$30,$22,$18,$00,$18,$22,$18,$00,$18 ; 9B9F
        FCB    $22,$18,$00,$18,$22,$0C,$22,$0C,$00,$18,$22,$18,$00,$18,$22,$18 ; 9BAF
        FCB    $00,$18,$22,$18,$00,$18,$22,$0C,$22,$0C,$00,$18,$22,$18,$00,$18 ; 9BBF
        FCB    $22,$18,$00,$18,$22,$18,$00,$18,$22,$0C,$22,$0C,$00,$18,$22,$18 ; 9BCF
        FCB    $00,$18,$22,$18,$00,$0C,$22,$0C,$00,$0C,$22,$0C,$00,$18,$22,$18 ; 9BDF
        FCB    $00,$18,$22,$0C,$00,$0C,$00,$0C,$22,$0C,$00,$24,$22,$0C,$00,$0C ; 9BEF
        FCB    $22,$0C,$00,$18,$22,$18,$00,$18,$22,$0C,$00,$0C,$00,$0C,$22,$0C ; 9BFF
        FCB    $00,$24,$22,$0C,$00,$0C,$22,$0C,$00,$18,$22,$18,$00,$18,$22,$0C ; 9C0F
        FCB    $00,$0C,$00,$0C,$22,$0C,$00,$18,$22,$0C,$00,$0C,$00,$0C,$22,$0C ; 9C1F
        FCB    $00,$18,$22,$18,$00,$0C,$22,$0C,$00,$0C,$22,$0C,$00,$18,$22,$18 ; 9C2F
        FCB    $00,$18,$22,$18,$00,$18,$22,$18,$00,$18 ; 9C3F
        FCB    $82,$00                  ; 9C49  end of loop A, 256 passes
        FCB    $87                      ; 9C4B  end of track

* Command 02: FM effect, 1 track, 6 ms per tick, 36 ticks = 0.2 s, plays once. Sent by the main CPU: after a coin or service switch, $89C5.
snd_fx_02
        FCB    $81,$FA                  ; 9C4C  tracks, tempo
        FDB    snd_fx_02_ch7            ; 9C4E  channel 7
        FDB    snd_voice_43             ; 9C50
snd_fx_02_ch7
        FCB    $86,$FA                  ; 9C52  transpose -6
        FCB    $85,$F0                  ; 9C54  level
        FCB    $3A,$06,$46,$06,$3A,$06,$46,$06,$3A,$06,$46,$06 ; 9C56
        FCB    $87                      ; 9C62  end of track

* Command 03: song, 6 tracks, 22 ms per tick, 1152 ticks = 25.4 s, then repeats. Sent by the main CPU: b0:555A, b0:64DA, b5:5D3C.
snd_song_03
        FCB    $06,$EA                  ; 9C63  tracks, tempo
        FDB    snd_song_03_ch0          ; 9C65  channel 0
        FDB    snd_voice_18             ; 9C67
        FDB    snd_song_03_ch1          ; 9C69  channel 1
        FDB    snd_voice_29             ; 9C6B
        FDB    snd_song_03_ch2          ; 9C6D  channel 2
        FDB    snd_voice_29             ; 9C6F
        FDB    snd_song_03_ch3          ; 9C71  channel 3
        FDB    snd_voice_18             ; 9C73
        FDB    snd_song_03_ch4          ; 9C75  channel 4
        FDB    snd_voice_13             ; 9C77
        FDB    snd_song_03_ch5          ; 9C79  channel 5
        FDB    snd_voice_37             ; 9C7B
snd_song_03_ch0
        FCB    $86,$00                  ; 9C7D  transpose +0
        FCB    $80                      ; 9C7F  loop A start
        FCB    $85,$DC                  ; 9C80  level
        FCB    $00,$60,$00,$60,$27,$01,$28,$01,$29,$01,$2A,$01,$2B,$01,$2C,$01 ; 9C82
        FCB    $2D,$01,$2E,$01,$2F,$01,$30,$01,$31,$01,$32,$01,$33,$01,$34,$01 ; 9C92
        FCB    $35,$01,$36,$01,$37,$01,$38,$01,$39,$01,$3A,$01,$3B,$01,$3C,$01 ; 9CA2
        FCB    $3D,$01,$3E,$01,$3F,$01,$40,$01,$41,$01,$40,$01,$3F,$01,$3E,$01 ; 9CB2
        FCB    $3D,$01,$3C,$01,$3B,$01,$3A,$01,$39,$01,$38,$01,$37,$01,$36,$01 ; 9CC2
        FCB    $35,$01,$34,$01,$33,$01,$32,$01,$33,$01,$34,$01,$35,$01,$36,$01 ; 9CD2
        FCB    $37,$01,$38,$01,$39,$01,$3A,$01,$3B,$01,$3C,$01,$3D,$01,$3E,$01 ; 9CE2
        FCB    $3F,$01,$40,$01,$41,$01,$42,$01,$43,$01,$44,$01,$45,$01,$46,$01 ; 9CF2
        FCB    $45,$01,$44,$01,$43,$01,$42,$01,$41,$01,$40,$01,$3F,$01,$3E,$01 ; 9D02
        FCB    $3D,$01,$3C,$01,$3B,$01,$3A,$01,$39,$01,$38,$01,$37,$01,$36,$01 ; 9D12
        FCB    $35,$01,$34,$01,$33,$01,$32,$01,$31,$01,$30,$01,$2F,$01,$2E,$01 ; 9D22
        FCB    $2D,$01,$2C,$01,$2B,$01,$2A,$01,$29,$01,$28,$01,$27,$01,$26,$01 ; 9D32
        FCB    $25,$01,$24,$01,$23,$01,$22,$01,$21,$01,$20,$01,$1F,$01,$1E,$01 ; 9D42
        FCB    $1D,$01,$1C,$01,$1B,$01,$1C,$01,$1D,$01,$1E,$01,$1F,$01,$20,$01 ; 9D52
        FCB    $21,$01,$22,$01,$23,$01,$24,$01,$25,$01,$26,$01,$27,$01,$26,$01 ; 9D62
        FCB    $25,$01,$24,$01,$23,$01,$22,$01,$21,$01,$20,$01,$21,$01,$22,$01 ; 9D72
        FCB    $23,$01,$24,$01,$25,$01,$26,$01,$27,$01,$28,$01,$29,$01,$2A,$01 ; 9D82
        FCB    $2B,$01,$2C,$01,$2D,$01,$2E,$01,$2F,$01,$30,$01,$31,$01,$32,$01 ; 9D92
        FCB    $33,$01,$34,$01,$35,$01,$36,$01,$37,$01,$38,$01,$39,$01,$3A,$01 ; 9DA2
        FCB    $3B,$01,$3C,$01,$3D,$01,$3E,$01,$3F,$01,$40,$01,$41,$01,$42,$01 ; 9DB2
        FCB    $43,$01,$44,$01,$45,$01,$46,$01,$47,$01,$48,$01,$49,$01,$48,$01 ; 9DC2
        FCB    $47,$01,$46,$01,$45,$01,$44,$01,$43,$01,$42,$01,$41,$01,$40,$01 ; 9DD2
        FCB    $3F,$01,$3E,$01,$3D,$01,$3E,$01,$3F,$01,$40,$01,$41,$01,$41,$01 ; 9DE2
        FCB    $43,$01,$44,$01,$45,$01,$46,$01,$47,$01,$48,$01,$49,$01,$47,$01 ; 9DF2
        FCB    $48,$01,$49,$01          ; 9E02
        FCB    $85,$C8                  ; 9E06  level
        FCB    $81                      ; 9E08  loop B start
        FCB    $20,$18,$26,$18,$23,$18,$29,$18,$20,$18,$26,$18,$23,$18,$29,$18 ; 9E09
        FCB    $20,$18,$26,$18,$23,$18,$29,$18,$2C,$18,$2B,$18,$2A,$18,$29,$18 ; 9E19
        FCB    $83,$02                  ; 9E29  end of loop B, 2 passes
        FCB    $82,$00                  ; 9E2B  end of loop A, 256 passes
        FCB    $87                      ; 9E2D  end of track
snd_song_03_ch1
        FCB    $85,$D2                  ; 9E2E  level
        FCB    $80                      ; 9E30  loop A start
        FCB    $86,$0C                  ; 9E31  transpose +12
        FCB    $1B,$06,$1B,$06,$1B,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06 ; 9E33
        FCB    $1B,$06,$1B,$06,$27,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06 ; 9E43
        FCB    $1B,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06 ; 9E53
        FCB    $1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06,$1B,$06,$27,$06,$27,$06 ; 9E63
        FCB    $1B,$06,$1B,$06,$1B,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06 ; 9E73
        FCB    $1B,$06,$1B,$06,$27,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06 ; 9E83
        FCB    $1B,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06 ; 9E93
        FCB    $1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06,$1B,$06,$27,$06,$27,$06 ; 9EA3
        FCB    $86,$F4                  ; 9EB3  transpose -12
        FCB    $81                      ; 9EB5  loop B start
        FCB    $38,$06,$3B,$06,$3E,$06,$38,$06,$3B,$06,$3F,$06,$38,$06,$3B,$06 ; 9EB6
        FCB    $41,$06,$38,$06,$3B,$06,$3F,$06,$38,$06,$3B,$06,$3E,$06,$38,$06 ; 9EC6
        FCB    $38,$06,$3B,$06,$3E,$06,$38,$06,$3B,$06,$3F,$06,$38,$06,$3B,$06 ; 9ED6
        FCB    $41,$06,$38,$06,$3B,$06,$3F,$06,$38,$06,$3B,$06,$3E,$06,$38,$06 ; 9EE6
        FCB    $38,$06,$3B,$06,$3E,$06,$38,$06,$3B,$06,$3F,$06,$38,$06,$3B,$06 ; 9EF6
        FCB    $41,$06,$38,$06,$3B,$06,$3F,$06,$38,$06,$3B,$06,$3E,$06,$38,$06 ; 9F06
        FCB    $38,$06,$3B,$06,$3E,$06,$38,$06,$3B,$06,$3F,$06,$38,$06,$3B,$06 ; 9F16
        FCB    $41,$06,$38,$06,$3B,$06,$3F,$06,$38,$06,$3B,$06,$3E,$06,$38,$06 ; 9F26
        FCB    $83,$02                  ; 9F36  end of loop B, 2 passes
        FCB    $82,$00                  ; 9F38  end of loop A, 256 passes
        FCB    $87                      ; 9F3A  end of track
snd_song_03_ch2
        FCB    $86,$00                  ; 9F3B  transpose +0
        FCB    $85,$D2                  ; 9F3D  level
        FCB    $80                      ; 9F3F  loop A start
        FCB    $1B,$06,$1B,$06,$1B,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06 ; 9F40
        FCB    $1B,$06,$1B,$06,$27,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06 ; 9F50
        FCB    $1B,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06 ; 9F60
        FCB    $1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06,$1B,$06,$27,$06,$27,$06 ; 9F70
        FCB    $1B,$06,$1B,$06,$1B,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06 ; 9F80
        FCB    $1B,$06,$1B,$06,$27,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06 ; 9F90
        FCB    $1B,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06 ; 9FA0
        FCB    $1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06,$1B,$06,$27,$06,$27,$06 ; 9FB0
        FCB    $81                      ; 9FC0  loop B start
        FCB    $3B,$06,$3E,$06,$41,$06,$3B,$06,$3E,$06,$42,$06,$3B,$06,$3E,$06 ; 9FC1
        FCB    $44,$06,$3B,$06,$3E,$06,$42,$06,$3B,$06,$3E,$06,$41,$06,$3B,$06 ; 9FD1
        FCB    $3B,$06,$3E,$06,$41,$06,$3B,$06,$3E,$06,$42,$06,$3B,$06,$3E,$06 ; 9FE1
        FCB    $44,$06,$3B,$06,$3E,$06,$42,$06,$3B,$06,$3E,$06,$41,$06,$3B,$06 ; 9FF1
        FCB    $3B,$06,$3E,$06,$41,$06,$3B,$06,$3E,$06,$42,$06,$3B,$06,$3E,$06 ; A001
        FCB    $44,$06,$3B,$06,$3E,$06,$42,$06,$3B,$06,$3E,$06,$41,$06,$3B,$06 ; A011
        FCB    $3B,$06,$3E,$06,$41,$06,$3B,$06,$3E,$06,$42,$06,$3B,$06,$3E,$06 ; A021
        FCB    $44,$06,$3B,$06,$3E,$06,$42,$06,$3B,$06,$3E,$06,$41,$06,$3B,$06 ; A031
        FCB    $83,$02                  ; A041  end of loop B, 2 passes
        FCB    $82,$00                  ; A043  end of loop A, 256 passes
        FCB    $87                      ; A045  end of track
snd_song_03_ch3
        FCB    $86,$00                  ; A046  transpose +0
        FCB    $85,$D2                  ; A048  level
        FCB    $80                      ; A04A  loop A start
        FCB    $00,$60,$00,$60,$00,$60,$00,$60 ; A04B
        FCB    $81                      ; A053  loop B start
        FCB    $20,$18,$26,$18,$23,$18,$29,$18,$20,$18,$26,$18,$23,$18,$29,$18 ; A054
        FCB    $20,$18,$26,$18,$23,$18,$29,$18,$2F,$18,$2E,$18,$2D,$18,$2C,$18 ; A064
        FCB    $83,$02                  ; A074  end of loop B, 2 passes
        FCB    $82,$00                  ; A076  end of loop A, 256 passes
        FCB    $87                      ; A078  end of track
snd_song_03_ch4
        FCB    $86,$0C                  ; A079  transpose +12
        FCB    $85,$DC                  ; A07B  level
        FCB    $80                      ; A07D  loop A start
        FCB    $1B,$06,$1B,$06,$1B,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06 ; A07E
        FCB    $1B,$06,$1B,$06,$27,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06 ; A08E
        FCB    $1B,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06 ; A09E
        FCB    $1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06,$1B,$06,$27,$06,$27,$06 ; A0AE
        FCB    $1B,$06,$1B,$06,$1B,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06 ; A0BE
        FCB    $1B,$06,$1B,$06,$27,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06 ; A0CE
        FCB    $1B,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06,$1B,$06,$27,$06,$1B,$06 ; A0DE
        FCB    $1B,$06,$1B,$06,$27,$06,$1B,$06,$27,$06,$1B,$06,$27,$06,$27,$06 ; A0EE
        FCB    $81                      ; A0FE  loop B start
        FCB    $00,$60,$00,$60,$00,$60,$00,$60 ; A0FF
        FCB    $83,$02                  ; A107  end of loop B, 2 passes
        FCB    $82,$00                  ; A109  end of loop A, 256 passes
        FCB    $87                      ; A10B  end of track
snd_song_03_ch5
        FCB    $86,$00                  ; A10C  transpose +0
        FCB    $85,$D2                  ; A10E  level
        FCB    $80                      ; A110  loop A start
        FCB    $00,$60,$00,$60,$00,$60,$00,$30,$00,$18,$29,$06,$29,$06,$29,$06 ; A111
        FCB    $29,$06                  ; A121
        FCB    $81                      ; A123  loop B start
        FCB    $00,$60,$00,$60,$00,$60,$00,$60 ; A124
        FCB    $83,$02                  ; A12C  end of loop B, 2 passes
        FCB    $82,$00                  ; A12E  end of loop A, 256 passes
        FCB    $87                      ; A130  end of track

* Command 04: FM effect, 1 track, 12 ms per tick, 30 ticks = 0.4 s, plays once. Sent by the main CPU: b0:4389.
snd_fx_04
        FCB    $81,$F4                  ; A131  tracks, tempo
        FDB    snd_fx_04_ch7            ; A133  channel 7
        FDB    snd_voice_42             ; A135
snd_fx_04_ch7
        FCB    $86,$01                  ; A137  transpose +1
        FCB    $85,$FF                  ; A139  level
        FCB    $31,$06,$35,$06,$38,$06,$3C,$06,$3F,$06 ; A13B
        FCB    $87                      ; A145  end of track
        FCB    $87                      ; A146  not used, second end mark

* Command 05: song, 2 tracks, 21 ms per tick, 864 ticks = 18.2 s, plays once. No direct use found in the main CPU.
snd_song_05
        FCB    $02,$EB                  ; A147  tracks, tempo
        FDB    snd_song_05_ch0          ; A149  channel 0
        FDB    snd_voice_13             ; A14B
        FDB    snd_song_05_ch1          ; A14D  channel 1
        FDB    snd_voice_25             ; A14F
snd_song_05_ch0
        FCB    $86,$00                  ; A151  transpose +0
        FCB    $85,$F0                  ; A153  level
        FCB    $80                      ; A155  loop A start
        FCB    $22,$06,$22,$06,$22,$06,$28,$06,$22,$06,$27,$06,$2C,$06,$28,$06 ; A156
        FCB    $22,$06,$22,$06,$28,$06,$27,$06,$2C,$06,$28,$06,$22,$06,$27,$06 ; A166
        FCB    $27,$06,$22,$06,$2A,$06,$27,$06,$28,$06,$25,$06,$28,$06,$2A,$06 ; A176
        FCB    $25,$06,$28,$06,$22,$06,$25,$06,$2A,$06,$22,$06,$22,$06,$25,$06 ; A186
        FCB    $28,$06,$28,$06,$22,$06,$25,$06,$28,$06,$2A,$06,$2A,$06,$22,$06 ; A196
        FCB    $22,$06,$22,$06,$25,$06,$28,$06,$25,$06,$2A,$06,$28,$06,$27,$06 ; A1A6
        FCB    $31,$06,$2E,$06,$2C,$06,$2E,$06,$2C,$06,$28,$06,$27,$06,$2C,$06 ; A1B6
        FCB    $28,$06,$2C,$06,$27,$06,$25,$06,$28,$06,$27,$06,$25,$06,$24,$06 ; A1C6
        FCB    $82,$02                  ; A1D6  end of loop A, 2 passes
        FCB    $22,$30,$00,$30          ; A1D8
        FCB    $87                      ; A1DC  end of track
snd_song_05_ch1
        FCB    $86,$00                  ; A1DD  transpose +0
        FCB    $85,$DC                  ; A1DF  level
        FCB    $80                      ; A1E1  loop A start
        FCB    $22,$06,$22,$06,$22,$06,$28,$06,$22,$06,$27,$06,$2C,$06,$28,$06 ; A1E2
        FCB    $22,$06,$22,$06,$28,$06,$27,$06,$2C,$06,$28,$06,$22,$06,$27,$06 ; A1F2
        FCB    $27,$06,$22,$06,$2A,$06,$27,$06,$28,$06,$25,$06,$28,$06,$2A,$06 ; A202
        FCB    $25,$06,$28,$06,$22,$06,$25,$06,$2A,$06,$22,$06,$22,$06,$25,$06 ; A212
        FCB    $28,$06,$28,$06,$22,$06,$25,$06,$28,$06,$2A,$06,$2A,$06,$22,$06 ; A222
        FCB    $22,$06,$22,$06,$25,$06,$28,$06,$25,$06,$2A,$06,$28,$06,$27,$06 ; A232
        FCB    $31,$06,$2E,$06,$2C,$06,$2E,$06,$2C,$06,$28,$06,$27,$06,$2C,$06 ; A242
        FCB    $28,$06,$2C,$06,$27,$06,$25,$06,$28,$06,$27,$06,$25,$06,$24,$06 ; A252
        FCB    $82,$02                  ; A262  end of loop A, 2 passes
        FCB    $22,$30,$00,$30          ; A264
        FCB    $87                      ; A268  end of track

* Command 06: song, 5 tracks, 26 ms per tick, 2496 ticks = 65.0 s, plays once. Sent by the main CPU: b3:726F.
snd_song_06
        FCB    $05,$E6                  ; A269  tracks, tempo
        FDB    snd_song_06_ch0          ; A26B  channel 0
        FDB    snd_voice_16             ; A26D
        FDB    snd_song_06_ch1          ; A26F  channel 1
        FDB    snd_voice_16             ; A271
        FDB    snd_song_06_ch2          ; A273  channel 2
        FDB    snd_voice_16             ; A275
        FDB    snd_song_06_ch3          ; A277  channel 3
        FDB    snd_voice_16             ; A279
        FDB    snd_song_06_ch4          ; A27B  channel 4
        FDB    snd_voice_16             ; A27D
snd_song_06_ch0
        FCB    $86,$F4                  ; A27F  transpose -12
        FCB    $85,$D2                  ; A281  level
        FCB    $31,$60                  ; A283
        FCB    $80                      ; A285  loop A start
        FCB    $3F,$0C,$3D,$0C,$3F,$0C,$44,$0C,$3F,$0C,$3D,$0C,$3F,$0C,$3D,$0C ; A286
        FCB    $3C,$0C,$3A,$0C,$3C,$0C,$3D,$0C,$3F,$0C,$41,$0C,$42,$0C,$44,$0C ; A296
        FCB    $46,$0C,$42,$0C,$3F,$0C,$3D,$0C,$3C,$0C,$3A,$0C,$3C,$0C,$3D,$0C ; A2A6
        FCB    $3F,$0C,$41,$0C,$42,$0C,$3D,$0C,$3F,$0C,$3C,$0C,$3A,$0C,$38,$0C ; A2B6
        FCB    $3F,$0C,$3D,$0C,$3F,$0C,$44,$0C,$3F,$0C,$3D,$0C,$3F,$0C,$3D,$0C ; A2C6
        FCB    $3C,$0C,$3A,$0C,$3C,$0C,$3D,$0C,$3F,$0C,$41,$0C,$42,$0C,$44,$0C ; A2D6
        FCB    $46,$0C,$42,$0C,$3F,$0C,$3D,$0C,$3C,$0C,$3A,$0C,$3C,$0C,$3D,$0C ; A2E6
        FCB    $3F,$0C,$41,$0C,$42,$0C,$3D,$0C,$3F,$0C,$3C,$0C,$3A,$0C,$38,$0C ; A2F6
        FCB    $41,$0C,$3A,$0C,$3D,$0C,$3F,$0C,$41,$0C,$3F,$0C,$44,$0C,$42,$0C ; A306
        FCB    $41,$0C,$42,$0C,$44,$0C,$41,$0C,$3F,$0C,$41,$0C,$3D,$0C,$3C,$0C ; A316
        FCB    $3A,$18,$41,$18,$3D,$0C,$44,$18,$3D,$0C,$3A,$18,$41,$18,$42,$0C ; A326
        FCB    $44,$0C,$46,$0C,$48,$0C  ; A336
        FCB    $82,$02                  ; A33C  end of loop A, 2 passes
        FCB    $49,$60                  ; A33E
        FCB    $87                      ; A340  end of track
snd_song_06_ch1
        FCB    $86,$F4                  ; A341  transpose -12
        FCB    $85,$BE                  ; A343  level
        FCB    $2E,$60                  ; A345
        FCB    $80                      ; A347  loop A start
        FCB    $38,$0C,$35,$0C,$3D,$0C,$35,$0C,$38,$0C,$35,$0C,$31,$0C,$33,$0C ; A348
        FCB    $38,$0C,$35,$0C,$31,$0C,$35,$0C,$38,$0C,$35,$0C,$3A,$0C,$35,$0C ; A358
        FCB    $36,$0C,$31,$0C,$36,$0C,$31,$0C,$36,$0C,$31,$0C,$3A,$0C,$36,$0C ; A368
        FCB    $38,$60,$38,$0C,$35,$0C,$3D,$0C,$35,$0C,$38,$0C,$35,$0C,$31,$0C ; A378
        FCB    $33,$0C,$38,$0C,$35,$0C,$31,$0C,$35,$0C,$38,$0C,$35,$0C,$3A,$0C ; A388
        FCB    $35,$0C,$36,$0C,$31,$0C,$36,$0C,$31,$0C,$36,$0C,$31,$0C,$3A,$0C ; A398
        FCB    $36,$0C,$38,$60,$35,$0C,$3A,$0C,$3D,$0C,$35,$0C,$3A,$0C,$3D,$0C ; A3A8
        FCB    $35,$0C,$3A,$0C,$33,$0C,$38,$0C,$3C,$0C,$33,$0C,$38,$0C,$3C,$0C ; A3B8
        FCB    $33,$0C,$38,$0C,$36,$18,$3D,$18,$3A,$0C,$41,$18,$3D,$0C,$36,$18 ; A3C8
        FCB    $3D,$18,$3D,$0C,$3C,$0C,$3A,$0C,$38,$0C ; A3D8
        FCB    $82,$02                  ; A3E2  end of loop A, 2 passes
        FCB    $3A,$60                  ; A3E4
        FCB    $87                      ; A3E6  end of track
snd_song_06_ch2
        FCB    $86,$F4                  ; A3E7  transpose -12
        FCB    $85,$D2                  ; A3E9  level
        FCB    $2A,$48,$30,$18          ; A3EB
        FCB    $80                      ; A3EF  loop A start
        FCB    $00,$60,$00,$60,$00,$60  ; A3F0
        FCB    $86,$0C                  ; A3F6  transpose +12
        FCB    $85,$BE                  ; A3F8  level
        FCB    $00,$30,$00,$18,$36,$06,$38,$06,$3A,$06,$3C,$06,$3D,$54,$3F,$0C ; A3FA
        FCB    $3C,$24,$3A,$24,$3D,$0C,$3F,$0C,$41,$30,$42,$30,$46,$24,$44,$3C ; A40A
        FCB    $41,$0C,$3A,$0C,$3D,$0C,$3F,$0C,$41,$0C,$3F,$0C,$44,$0C,$42,$0C ; A41A
        FCB    $41,$0C,$42,$0C,$44,$0C,$41,$0C,$3F,$0C,$41,$0C,$3D,$0C,$3C,$0C ; A42A
        FCB    $3A,$18,$41,$18,$3D,$0C,$44,$18,$3D,$0C,$3A,$18,$41,$18,$42,$0C ; A43A
        FCB    $44,$0C,$46,$0C,$48,$0C  ; A44A
        FCB    $86,$F4                  ; A450  transpose -12
        FCB    $82,$02                  ; A452  end of loop A, 2 passes
        FCB    $86,$0C                  ; A454  transpose +12
        FCB    $41,$60                  ; A456
        FCB    $87                      ; A458  end of track
snd_song_06_ch3
        FCB    $86,$F4                  ; A459  transpose -12
        FCB    $85,$D2                  ; A45B  level
        FCB    $35,$18,$38,$18,$36,$18,$33,$18 ; A45D
        FCB    $80                      ; A465  loop A start
        FCB    $00,$18,$2C,$18,$31,$18,$2C,$0C,$2D,$0C,$2E,$18,$30,$18,$31,$18 ; A466
        FCB    $35,$18,$36,$0C,$35,$0C,$33,$0C,$31,$24,$30,$0C,$31,$0C,$2E,$0C ; A476
        FCB    $2C,$54,$00,$18,$2C,$18,$31,$18,$2C,$0C,$2D,$0C,$2E,$18,$30,$18 ; A486
        FCB    $31,$18,$35,$18,$36,$0C,$35,$0C,$33,$0C,$31,$24,$30,$0C,$31,$0C ; A496
        FCB    $2E,$0C,$2C,$54,$31,$0C,$35,$0C,$2E,$0C,$31,$0C,$35,$0C,$31,$0C ; A4A6
        FCB    $2E,$0C,$31,$0C,$33,$0C,$38,$0C,$27,$0C,$3C,$0C,$33,$0C,$3C,$0C ; A4B6
        FCB    $2C,$0C,$3C,$0C,$33,$18,$3A,$18,$36,$0C,$3D,$18,$3A,$0C,$33,$18 ; A4C6
        FCB    $3A,$18,$33,$0C,$35,$0C,$36,$0C,$38,$0C ; A4D6
        FCB    $82,$02                  ; A4E0  end of loop A, 2 passes
        FCB    $31,$60                  ; A4E2
        FCB    $87                      ; A4E4  end of track
snd_song_06_ch4
        FCB    $86,$F4                  ; A4E5  transpose -12
        FCB    $85,$D2                  ; A4E7  level
        FCB    $20,$60                  ; A4E9
        FCB    $80                      ; A4EB  loop A start
        FCB    $25,$48,$19,$0C,$24,$0C,$22,$48,$22,$0C,$20,$0C,$1E,$48,$1E,$0C ; A4EC
        FCB    $22,$0C,$20,$18,$22,$18,$24,$18,$20,$18,$25,$48,$19,$0C,$24,$0C ; A4FC
        FCB    $22,$48,$22,$0C,$20,$0C,$1E,$48,$1E,$0C,$22,$0C,$20,$18,$22,$18 ; A50C
        FCB    $24,$18,$25,$18,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; A51C
        FCB    $1E,$18,$1D,$0C,$1D,$0C,$1D,$0C,$1D,$0C,$1D,$0C,$1D,$0C,$1D,$18 ; A52C
        FCB    $27,$0C,$27,$0C,$25,$0C,$25,$0C,$22,$0C,$20,$18,$22,$0C,$20,$0C ; A53C
        FCB    $20,$0C,$1E,$0C,$1E,$0C,$20,$0C,$22,$0C,$24,$0C,$20,$0C ; A54C
        FCB    $82,$02                  ; A55A  end of loop A, 2 passes
        FCB    $25,$60                  ; A55C
        FCB    $87                      ; A55E  end of track

* Command 07: song, 7 tracks, 20 ms per tick, 2784 ticks = 55.7 s, then repeats. Sent by the main CPU: mission 1 (counted from 0), table $835E.
snd_song_07
        FCB    $07,$EC                  ; A55F  tracks, tempo
        FDB    snd_song_07_ch0          ; A561  channel 0
        FDB    snd_voice_14             ; A563
        FDB    snd_song_07_ch1          ; A565  channel 1
        FDB    snd_voice_25             ; A567
        FDB    snd_song_07_ch2          ; A569  channel 2
        FDB    snd_voice_25             ; A56B
        FDB    snd_song_07_ch3          ; A56D  channel 3
        FDB    snd_voice_25             ; A56F
        FDB    snd_song_07_ch4          ; A571  channel 4
        FDB    snd_voice_25             ; A573
        FDB    snd_song_07_ch5          ; A575  channel 5
        FDB    snd_voice_40             ; A577
        FDB    snd_song_07_ch6          ; A579  channel 6
        FDB    snd_voice_41             ; A57B
snd_song_07_ch0
        FCB    $86,$00                  ; A57D  transpose +0
        FCB    $85,$F0                  ; A57F  level
        FCB    $00,$60,$00,$60,$20,$12,$20,$06,$00,$30,$00,$12,$1E,$06,$20,$12 ; A581
        FCB    $20,$06,$00,$48,$20,$12,$20,$06,$00,$30,$2A,$06,$2C,$06,$00,$06 ; A591
        FCB    $1E,$06,$20,$12,$20,$06,$00,$48 ; A5A1
        FCB    $80                      ; A5A9  loop A start
        FCB    $81                      ; A5AA  loop B start
        FCB    $20,$12,$20,$06,$00,$30,$00,$12,$1E,$06,$20,$12,$20,$06,$00,$48 ; A5AB
        FCB    $20,$12,$20,$06,$00,$30,$00,$12,$1E,$06,$20,$12,$20,$06,$00,$48 ; A5BB
        FCB    $83,$02                  ; A5CB  end of loop B, 2 passes
        FCB    $20,$12,$20,$06,$00,$30,$00,$12,$1E,$06,$20,$12,$20,$06,$00,$48 ; A5CD
        FCB    $20,$12,$20,$06,$00,$30,$00,$12,$1E,$06,$20,$12,$20,$06,$00,$48 ; A5DD
        FCB    $20,$12,$20,$06,$00,$30,$00,$12,$1E,$06,$20,$12,$20,$06,$00,$48 ; A5ED
        FCB    $20,$12,$20,$06,$00,$30,$00,$12,$1E,$06,$20,$12,$20,$06,$00,$48 ; A5FD
        FCB    $20,$18,$22,$18,$23,$18,$25,$12,$27,$06,$00,$06,$27,$06,$27,$06 ; A60D
        FCB    $00,$06,$27,$06,$00,$06,$25,$06,$00,$06,$27,$12,$27,$06,$00,$18 ; A61D
        FCB    $20,$18,$22,$18,$23,$18,$25,$12,$27,$06,$00,$06,$27,$06,$27,$06 ; A62D
        FCB    $00,$06,$27,$06,$00,$06,$25,$06,$00,$06,$27,$12,$27,$06,$00,$18 ; A63D
        FCB    $20,$18,$22,$18,$23,$18,$25,$12,$27,$66,$00,$06,$33,$06,$31,$06 ; A64D
        FCB    $2E,$06,$2C,$06,$2A,$06,$27,$06,$26,$06,$25,$06,$23,$06,$22,$06 ; A65D
        FCB    $20,$06,$1E,$06,$1F,$12  ; A66D
        FCB    $82,$00                  ; A673  end of loop A, 256 passes
        FCB    $87                      ; A675  end of track
snd_song_07_ch1
        FCB    $86,$00                  ; A676  transpose +0
        FCB    $85,$D2                  ; A678  level
        FCB    $39,$08,$39,$08,$39,$08,$39,$08,$39,$08,$39,$08,$39,$08,$39,$08 ; A67A
        FCB    $39,$08,$39,$08,$39,$08,$39,$08,$39,$08,$39,$08,$39,$08,$39,$08 ; A68A
        FCB    $39,$08,$39,$08,$00,$30,$00,$60,$00,$60,$00,$60,$00,$60 ; A69A
        FCB    $80                      ; A6A8  loop A start
        FCB    $84                      ; A6A9  voice
        FDB    snd_voice_34             ; A6AA
        FCB    $85,$BE                  ; A6AC  level
        FCB    $81                      ; A6AE  loop B start
        FCB    $00,$06,$38,$06,$36,$06,$00,$06,$38,$06,$00,$06,$36,$06,$00,$06 ; A6AF
        FCB    $38,$06,$00,$06,$36,$06,$00,$06,$38,$06,$36,$06,$36,$06,$38,$06 ; A6BF
        FCB    $00,$06,$38,$06,$36,$06,$00,$06,$38,$06,$00,$06,$36,$06,$00,$06 ; A6CF
        FCB    $38,$06,$00,$06,$36,$06,$00,$06,$38,$06,$36,$06,$3A,$06,$38,$06 ; A6DF
        FCB    $00,$06,$38,$06,$36,$06,$00,$06,$38,$06,$00,$06,$36,$06,$00,$06 ; A6EF
        FCB    $38,$06,$00,$06,$36,$06,$00,$06,$38,$06,$36,$06,$36,$06,$38,$06 ; A6FF
        FCB    $00,$06,$38,$06,$36,$06,$00,$06,$38,$06,$00,$06,$36,$06,$00,$06 ; A70F
        FCB    $38,$06,$00,$06,$36,$06,$00,$06,$38,$06,$36,$06,$3A,$06,$38,$06 ; A71F
        FCB    $83,$02                  ; A72F  end of loop B, 2 passes
        FCB    $36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06 ; A731
        FCB    $35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06 ; A741
        FCB    $34,$06,$34,$06,$34,$06,$34,$06,$34,$06,$34,$06,$34,$06,$34,$06 ; A751
        FCB    $33,$06,$33,$06,$33,$06,$33,$06,$33,$06,$33,$06,$33,$06,$33,$06 ; A761
        FCB    $38,$06,$38,$06,$38,$06,$38,$06,$38,$06,$38,$06,$38,$06,$38,$06 ; A771
        FCB    $39,$06,$39,$06,$39,$06,$39,$06,$39,$06,$39,$06,$39,$06,$39,$06 ; A781
        FCB    $36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06 ; A791
        FCB    $35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06 ; A7A1
        FCB    $36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06 ; A7B1
        FCB    $35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06 ; A7C1
        FCB    $34,$06,$34,$06,$34,$06,$34,$06,$34,$06,$34,$06,$34,$06,$34,$06 ; A7D1
        FCB    $33,$06,$33,$06,$33,$06,$33,$06,$33,$06,$33,$06,$33,$06,$33,$06 ; A7E1
        FCB    $31,$06,$31,$06,$31,$06,$31,$06,$31,$06,$31,$06,$31,$06,$31,$06 ; A7F1
        FCB    $30,$06,$30,$06,$30,$06,$30,$06,$30,$06,$30,$06,$30,$06,$30,$06 ; A801
        FCB    $2F,$06,$2F,$06,$2F,$06,$2F,$06,$2F,$06,$2F,$06,$2F,$06,$2F,$06 ; A811
        FCB    $2C,$04,$2D,$04,$2E,$04,$2F,$04,$30,$04,$31,$04,$32,$04,$33,$04 ; A821
        FCB    $34,$04,$35,$04,$36,$04,$37,$04 ; A831
        FCB    $84                      ; A839  voice
        FDB    snd_voice_00             ; A83A
        FCB    $85,$D2                  ; A83C  level
        FCB    $33,$18,$35,$18,$36,$18,$38,$12,$3A,$06,$00,$06,$3A,$06,$3A,$06 ; A83E
        FCB    $00,$06,$3A,$06,$00,$06,$38,$06,$00,$06,$3A,$12,$3A,$06,$00,$18 ; A84E
        FCB    $33,$18,$35,$18,$36,$18,$38,$12,$3A,$06,$00,$06,$3A,$06,$3A,$06 ; A85E
        FCB    $00,$06,$3A,$06,$00,$06,$38,$06,$00,$06,$3A,$12,$3A,$06,$00,$18 ; A86E
        FCB    $33,$18,$35,$18,$36,$18,$38,$12,$3A,$66 ; A87E
        FCB    $86,$0C                  ; A888  transpose +12
        FCB    $00,$06,$33,$06,$31,$06,$2E,$06,$2C,$06,$2A,$06,$27,$06,$26,$06 ; A88A
        FCB    $25,$06,$2F,$06,$22,$06,$20,$06,$1E,$06,$1F,$12 ; A89A
        FCB    $86,$00                  ; A8A6  transpose +0
        FCB    $82,$00                  ; A8A8  end of loop A, 256 passes
        FCB    $87                      ; A8AA  end of track
snd_song_07_ch2
        FCB    $86,$00                  ; A8AB  transpose +0
        FCB    $85,$C8                  ; A8AD  level
        FCB    $88,$C8                  ; A8AF  gate time
        FCB    $3D,$08,$3D,$08,$3D,$08,$3D,$08,$3D,$08,$3D,$08,$3D,$08,$3D,$08 ; A8B1
        FCB    $3D,$08,$3D,$08,$3D,$08,$3D,$08,$3D,$08,$3D,$08,$3D,$08,$3D,$08 ; A8C1
        FCB    $3D,$08,$3D,$08,$00,$30,$00,$60,$00,$60,$00,$60 ; A8D1
        FCB    $84                      ; A8DD  voice
        FDB    snd_voice_00             ; A8DE
        FCB    $85,$C8                  ; A8E0  level
        FCB    $86,$00                  ; A8E2  transpose +0
        FCB    $00,$48,$38,$01,$37,$01,$36,$01,$35,$01,$34,$01,$33,$01,$32,$01 ; A8E4
        FCB    $31,$01,$30,$01,$2F,$01,$2E,$01,$2D,$01,$2C,$01,$2B,$01,$2A,$01 ; A8F4
        FCB    $29,$01,$28,$01,$27,$01,$26,$01,$25,$01,$24,$01,$23,$01,$22,$01 ; A904
        FCB    $21,$01                  ; A914
        FCB    $80                      ; A916  loop A start
        FCB    $84                      ; A917  voice
        FDB    snd_voice_00             ; A918
        FCB    $85,$C8                  ; A91A  level
        FCB    $81                      ; A91C  loop B start
        FCB    $00,$18,$00,$0C,$33,$06,$33,$06,$36,$06,$38,$06,$36,$06,$00,$06 ; A91D
        FCB    $3B,$18,$00,$60,$00,$18,$00,$0C,$33,$06,$33,$06,$36,$06,$38,$06 ; A92D
        FCB    $36,$06,$00,$06,$3B,$18,$00,$60 ; A93D
        FCB    $83,$02                  ; A945  end of loop B, 2 passes
        FCB    $84                      ; A947  voice
        FDB    snd_voice_35             ; A948
        FCB    $85,$C8                  ; A94A  level
        FCB    $36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06 ; A94C
        FCB    $35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06 ; A95C
        FCB    $34,$06,$34,$06,$34,$06,$34,$06,$34,$06,$34,$06,$34,$06,$34,$06 ; A96C
        FCB    $33,$06,$33,$06,$33,$06,$33,$06,$33,$06,$33,$06,$33,$06,$33,$06 ; A97C
        FCB    $38,$06,$38,$06,$38,$06,$38,$06,$38,$06,$38,$06,$38,$06,$38,$06 ; A98C
        FCB    $37,$06,$37,$06,$37,$06,$37,$06,$37,$06,$37,$06,$37,$06,$37,$06 ; A99C
        FCB    $36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06 ; A9AC
        FCB    $35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06 ; A9BC
        FCB    $36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06,$36,$06 ; A9CC
        FCB    $35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06,$35,$06 ; A9DC
        FCB    $34,$06,$34,$06,$34,$06,$34,$06,$34,$06,$34,$06,$34,$06,$34,$06 ; A9EC
        FCB    $33,$06,$33,$06,$33,$06,$33,$06,$33,$06,$33,$06,$33,$06,$33,$06 ; A9FC
        FCB    $31,$06,$31,$06,$31,$06,$31,$06,$31,$06,$31,$06,$31,$06,$31,$06 ; AA0C
        FCB    $30,$06,$30,$06,$30,$06,$30,$06,$30,$06,$30,$06,$30,$06,$30,$06 ; AA1C
        FCB    $2F,$06,$2F,$06,$2F,$06,$2F,$06,$2F,$06,$2F,$06,$2F,$06,$2F,$06 ; AA2C
        FCB    $2C,$04,$2D,$04,$2E,$04,$2F,$04,$30,$04,$31,$04,$32,$04,$33,$04 ; AA3C
        FCB    $34,$04,$35,$04,$36,$04,$37,$04 ; AA4C
        FCB    $84                      ; AA54  voice
        FDB    snd_voice_00             ; AA55
        FCB    $85,$D2                  ; AA57  level
        FCB    $2F,$18,$31,$18,$33,$18,$35,$12,$36,$06,$00,$06,$36,$06,$36,$06 ; AA59
        FCB    $00,$06,$36,$06,$00,$06,$36,$06,$00,$06,$36,$12,$36,$06,$00,$18 ; AA69
        FCB    $2F,$18,$31,$18,$33,$18,$35,$12,$36,$06,$00,$06,$36,$06,$36,$06 ; AA79
        FCB    $00,$06,$36,$06,$00,$06,$36,$06,$00,$06,$36,$12,$36,$06,$00,$18 ; AA89
        FCB    $2F,$18,$31,$18,$33,$18,$35,$12,$36,$66,$00,$06,$33,$06,$31,$06 ; AA99
        FCB    $2E,$06,$2C,$06,$2A,$06,$27,$06,$26,$06,$25,$06,$2F,$06,$22,$06 ; AAA9
        FCB    $20,$06,$1E,$06,$1F,$12  ; AAB9
        FCB    $86,$00                  ; AABF  transpose +0
        FCB    $82,$00                  ; AAC1  end of loop A, 256 passes
        FCB    $87                      ; AAC3  end of track
snd_song_07_ch3
        FCB    $86,$00                  ; AAC4  transpose +0
        FCB    $85,$C8                  ; AAC6  level
        FCB    $42,$08,$42,$08,$42,$08,$42,$08,$42,$08,$42,$08,$42,$08,$42,$08 ; AAC8
        FCB    $42,$08,$42,$08,$42,$08,$42,$08,$42,$08,$42,$08,$42,$08,$42,$08 ; AAD8
        FCB    $42,$08,$42,$08,$00,$30,$00,$60,$00,$60,$00,$60,$00,$60 ; AAE8
        FCB    $80                      ; AAF6  loop A start
        FCB    $81                      ; AAF7  loop B start
        FCB    $00,$30                  ; AAF8
        FCB    $84                      ; AAFA  voice
        FDB    snd_voice_25             ; AAFB
        FCB    $85,$C8                  ; AAFD  level
        FCB    $00,$18,$3F,$12,$3F,$06,$00,$18,$00,$06,$3B,$06,$3D,$06,$3B,$06 ; AAFF
        FCB    $3F,$06,$3D,$06,$3B,$06,$38,$06,$3A,$06,$36,$12,$00,$48,$3F,$12 ; AB0F
        FCB    $3F,$06,$00,$18,$00,$06,$3B,$06,$3D,$06,$3B,$06,$3F,$06,$3D,$06 ; AB1F
        FCB    $3B,$06,$38,$06,$3A,$06,$36,$12 ; AB2F
        FCB    $83,$02                  ; AB37  end of loop B, 2 passes
        FCB    $84                      ; AB39  voice
        FDB    snd_voice_17             ; AB3A
        FCB    $85,$AA                  ; AB3C  level
        FCB    $36,$30,$35,$30,$34,$30,$33,$30,$38,$30,$37,$30,$36,$30,$37,$30 ; AB3E
        FCB    $38,$30,$39,$30,$3A,$30,$3B,$30,$3C,$30,$3D,$30,$32,$30,$00,$30 ; AB4E
        FCB    $84                      ; AB5E  voice
        FDB    snd_voice_00             ; AB5F
        FCB    $85,$D2                  ; AB61  level
        FCB    $2A,$18,$2C,$18,$2E,$18,$31,$12,$33,$06,$00,$06,$33,$06,$33,$06 ; AB63
        FCB    $00,$06,$33,$06,$00,$06,$31,$06,$00,$06,$33,$12,$33,$06,$00,$18 ; AB73
        FCB    $2A,$18,$2C,$18,$2E,$18,$31,$12,$33,$06,$00,$06,$33,$06,$33,$06 ; AB83
        FCB    $00,$06,$33,$06,$00,$06,$31,$06,$00,$06,$33,$12,$33,$06,$00,$18 ; AB93
        FCB    $2A,$18,$2C,$18,$2E,$18,$31,$12,$33,$66,$00,$06,$33,$06,$31,$06 ; ABA3
        FCB    $2E,$06,$2C,$06,$2A,$06,$27,$06,$26,$06,$25,$06,$2F,$06,$22,$06 ; ABB3
        FCB    $20,$06,$1E,$06,$1F,$12  ; ABC3
        FCB    $86,$00                  ; ABC9  transpose +0
        FCB    $82,$00                  ; ABCB  end of loop A, 256 passes
        FCB    $87                      ; ABCD  end of track
snd_song_07_ch4
        FCB    $86,$00                  ; ABCE  transpose +0
        FCB    $85,$D2                  ; ABD0  level
        FCB    $42,$08,$42,$08,$42,$08,$3D,$08,$3D,$08,$3D,$08,$37,$08,$37,$08 ; ABD2
        FCB    $37,$08,$36,$08,$36,$08,$36,$08,$31,$08,$31,$08,$31,$08,$2B,$08 ; ABE2
        FCB    $2B,$08,$27,$08,$00,$30,$00,$60,$00,$60,$00,$60,$00,$60 ; ABF2
        FCB    $80                      ; AC00  loop A start
        FCB    $81                      ; AC01  loop B start
        FCB    $00,$30                  ; AC02
        FCB    $84                      ; AC04  voice
        FDB    snd_voice_33             ; AC05
        FCB    $85,$BE                  ; AC07  level
        FCB    $00,$18,$44,$12,$44,$06,$00,$18,$00,$06,$3B,$06,$3D,$06,$3B,$06 ; AC09
        FCB    $3F,$06,$3D,$06,$3B,$06,$38,$06,$3A,$06,$36,$12,$00,$48,$44,$12 ; AC19
        FCB    $44,$06,$00,$18,$00,$06,$3B,$06,$3D,$06,$3B,$06,$3F,$06,$3D,$06 ; AC29
        FCB    $3B,$06,$38,$06,$3A,$06,$36,$12 ; AC39
        FCB    $83,$02                  ; AC41  end of loop B, 2 passes
        FCB    $84                      ; AC43  voice
        FDB    snd_voice_17             ; AC44
        FCB    $85,$AA                  ; AC46  level
        FCB    $31,$30,$30,$30,$2F,$30,$2E,$30,$33,$30,$32,$30,$31,$30,$30,$30 ; AC48
        FCB    $31,$30,$32,$30,$33,$30,$34,$30,$35,$30,$36,$30,$37,$30,$00,$30 ; AC58
        FCB    $00,$60,$00,$60,$00,$60,$00,$60 ; AC68
        FCB    $84                      ; AC70  voice
        FDB    snd_voice_29             ; AC71
        FCB    $85,$AA                  ; AC73  level
        FCB    $3A,$C0,$00,$60          ; AC75
        FCB    $82,$00                  ; AC79  end of loop A, 256 passes
        FCB    $87                      ; AC7B  end of track
snd_song_07_ch5
        FCB    $86,$00                  ; AC7C  transpose +0
        FCB    $85,$DC                  ; AC7E  level
        FCB    $00,$60,$00,$48,$3A,$06,$3A,$06,$3A,$06,$3C,$06 ; AC80
        FCB    $84                      ; AC8C  voice
        FDB    snd_voice_39             ; AC8D
        FCB    $85,$C8                  ; AC8F  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06 ; AC91
        FCB    $84                      ; AC99  voice
        FDB    snd_voice_40             ; AC9A
        FCB    $85,$DC                  ; AC9C  level
        FCB    $31,$06                  ; AC9E
        FCB    $84                      ; ACA0  voice
        FDB    snd_voice_39             ; ACA1
        FCB    $85,$C8                  ; ACA3  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; ACA5
        FCB    $84                      ; ACB3  voice
        FDB    snd_voice_40             ; ACB4
        FCB    $85,$DC                  ; ACB6  level
        FCB    $31,$06                  ; ACB8
        FCB    $84                      ; ACBA  voice
        FDB    snd_voice_39             ; ACBB
        FCB    $85,$C8                  ; ACBD  level
        FCB    $3D,$06,$3D,$06,$3D,$06  ; ACBF
        FCB    $84                      ; ACC5  voice
        FDB    snd_voice_39             ; ACC6
        FCB    $85,$C8                  ; ACC8  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06 ; ACCA
        FCB    $84                      ; ACD2  voice
        FDB    snd_voice_40             ; ACD3
        FCB    $85,$DC                  ; ACD5  level
        FCB    $31,$06                  ; ACD7
        FCB    $84                      ; ACD9  voice
        FDB    snd_voice_39             ; ACDA
        FCB    $85,$C8                  ; ACDC  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; ACDE
        FCB    $84                      ; ACEC  voice
        FDB    snd_voice_40             ; ACED
        FCB    $85,$DC                  ; ACEF  level
        FCB    $31,$06                  ; ACF1
        FCB    $84                      ; ACF3  voice
        FDB    snd_voice_39             ; ACF4
        FCB    $85,$C8                  ; ACF6  level
        FCB    $3D,$06,$3D,$06,$3D,$06  ; ACF8
        FCB    $84                      ; ACFE  voice
        FDB    snd_voice_39             ; ACFF
        FCB    $85,$C8                  ; AD01  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06 ; AD03
        FCB    $84                      ; AD0B  voice
        FDB    snd_voice_40             ; AD0C
        FCB    $85,$DC                  ; AD0E  level
        FCB    $31,$06                  ; AD10
        FCB    $84                      ; AD12  voice
        FDB    snd_voice_39             ; AD13
        FCB    $85,$C8                  ; AD15  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; AD17
        FCB    $84                      ; AD25  voice
        FDB    snd_voice_40             ; AD26
        FCB    $85,$DC                  ; AD28  level
        FCB    $31,$06                  ; AD2A
        FCB    $84                      ; AD2C  voice
        FDB    snd_voice_39             ; AD2D
        FCB    $85,$C8                  ; AD2F  level
        FCB    $3D,$06,$3D,$06,$3D,$06  ; AD31
        FCB    $84                      ; AD37  voice
        FDB    snd_voice_39             ; AD38
        FCB    $85,$C8                  ; AD3A  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06 ; AD3C
        FCB    $84                      ; AD44  voice
        FDB    snd_voice_40             ; AD45
        FCB    $85,$DC                  ; AD47  level
        FCB    $31,$06                  ; AD49
        FCB    $84                      ; AD4B  voice
        FDB    snd_voice_39             ; AD4C
        FCB    $85,$C8                  ; AD4E  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; AD50
        FCB    $84                      ; AD5E  voice
        FDB    snd_voice_40             ; AD5F
        FCB    $85,$DC                  ; AD61  level
        FCB    $31,$0C,$31,$06,$31,$06  ; AD63
        FCB    $80                      ; AD69  loop A start
        FCB    $84                      ; AD6A  voice
        FDB    snd_voice_39             ; AD6B
        FCB    $85,$C8                  ; AD6D  level
        FCB    $81                      ; AD6F  loop B start
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06 ; AD70
        FCB    $84                      ; AD78  voice
        FDB    snd_voice_40             ; AD79
        FCB    $85,$DC                  ; AD7B  level
        FCB    $31,$06                  ; AD7D
        FCB    $84                      ; AD7F  voice
        FDB    snd_voice_39             ; AD80
        FCB    $85,$C8                  ; AD82  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; AD84
        FCB    $84                      ; AD92  voice
        FDB    snd_voice_40             ; AD93
        FCB    $85,$DC                  ; AD95  level
        FCB    $31,$06                  ; AD97
        FCB    $84                      ; AD99  voice
        FDB    snd_voice_39             ; AD9A
        FCB    $85,$C8                  ; AD9C  level
        FCB    $3D,$06,$3D,$06,$3D,$06  ; AD9E
        FCB    $83,$0F                  ; ADA4  end of loop B, 15 passes
        FCB    $84                      ; ADA6  voice
        FDB    snd_voice_39             ; ADA7
        FCB    $85,$C8                  ; ADA9  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06 ; ADAB
        FCB    $84                      ; ADB3  voice
        FDB    snd_voice_40             ; ADB4
        FCB    $85,$DC                  ; ADB6  level
        FCB    $31,$06                  ; ADB8
        FCB    $84                      ; ADBA  voice
        FDB    snd_voice_39             ; ADBB
        FCB    $85,$C8                  ; ADBD  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; ADBF
        FCB    $84                      ; ADCD  voice
        FDB    snd_voice_40             ; ADCE
        FCB    $85,$DC                  ; ADD0  level
        FCB    $31,$06,$31,$06,$2C,$06,$2C,$06 ; ADD2
        FCB    $84                      ; ADDA  voice
        FDB    snd_voice_32             ; ADDB
        FCB    $85,$E6                  ; ADDD  level
        FCB    $38,$18                  ; ADDF
        FCB    $84                      ; ADE1  voice
        FDB    snd_voice_40             ; ADE2
        FCB    $85,$DC                  ; ADE4  level
        FCB    $31,$06                  ; ADE6
        FCB    $84                      ; ADE8  voice
        FDB    snd_voice_39             ; ADE9
        FCB    $85,$C8                  ; ADEB  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; ADED
        FCB    $84                      ; ADFB  voice
        FDB    snd_voice_40             ; ADFC
        FCB    $85,$DC                  ; ADFE  level
        FCB    $31,$06                  ; AE00
        FCB    $84                      ; AE02  voice
        FDB    snd_voice_39             ; AE03
        FCB    $85,$C8                  ; AE05  level
        FCB    $3D,$06,$3D,$06,$3D,$06  ; AE07
        FCB    $84                      ; AE0D  voice
        FDB    snd_voice_39             ; AE0E
        FCB    $85,$C8                  ; AE10  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06 ; AE12
        FCB    $84                      ; AE1A  voice
        FDB    snd_voice_40             ; AE1B
        FCB    $85,$DC                  ; AE1D  level
        FCB    $31,$06                  ; AE1F
        FCB    $84                      ; AE21  voice
        FDB    snd_voice_39             ; AE22
        FCB    $85,$C8                  ; AE24  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; AE26
        FCB    $84                      ; AE34  voice
        FDB    snd_voice_40             ; AE35
        FCB    $85,$DC                  ; AE37  level
        FCB    $35,$06,$33,$06,$31,$0C  ; AE39
        FCB    $84                      ; AE3F  voice
        FDB    snd_voice_39             ; AE40
        FCB    $85,$C8                  ; AE42  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06 ; AE44
        FCB    $84                      ; AE4C  voice
        FDB    snd_voice_40             ; AE4D
        FCB    $85,$DC                  ; AE4F  level
        FCB    $31,$06                  ; AE51
        FCB    $84                      ; AE53  voice
        FDB    snd_voice_39             ; AE54
        FCB    $85,$C8                  ; AE56  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; AE58
        FCB    $84                      ; AE66  voice
        FDB    snd_voice_40             ; AE67
        FCB    $85,$DC                  ; AE69  level
        FCB    $31,$06                  ; AE6B
        FCB    $84                      ; AE6D  voice
        FDB    snd_voice_39             ; AE6E
        FCB    $85,$C8                  ; AE70  level
        FCB    $3D,$06,$3D,$06,$3D,$06  ; AE72
        FCB    $84                      ; AE78  voice
        FDB    snd_voice_39             ; AE79
        FCB    $85,$C8                  ; AE7B  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06 ; AE7D
        FCB    $84                      ; AE85  voice
        FDB    snd_voice_40             ; AE86
        FCB    $85,$DC                  ; AE88  level
        FCB    $31,$06                  ; AE8A
        FCB    $84                      ; AE8C  voice
        FDB    snd_voice_39             ; AE8D
        FCB    $85,$C8                  ; AE8F  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; AE91
        FCB    $84                      ; AE9F  voice
        FDB    snd_voice_40             ; AEA0
        FCB    $85,$DC                  ; AEA2  level
        FCB    $35,$06,$33,$06,$31,$0C  ; AEA4
        FCB    $84                      ; AEAA  voice
        FDB    snd_voice_39             ; AEAB
        FCB    $85,$C8                  ; AEAD  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06 ; AEAF
        FCB    $84                      ; AEB7  voice
        FDB    snd_voice_40             ; AEB8
        FCB    $85,$DC                  ; AEBA  level
        FCB    $31,$06                  ; AEBC
        FCB    $84                      ; AEBE  voice
        FDB    snd_voice_39             ; AEBF
        FCB    $85,$C8                  ; AEC1  level
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; AEC3
        FCB    $84                      ; AED1  voice
        FDB    snd_voice_40             ; AED2
        FCB    $85,$DC                  ; AED4  level
        FCB    $31,$06                  ; AED6
        FCB    $84                      ; AED8  voice
        FDB    snd_voice_39             ; AED9
        FCB    $85,$C8                  ; AEDB  level
        FCB    $3D,$06,$3D,$06,$3D,$06  ; AEDD
        FCB    $84                      ; AEE3  voice
        FDB    snd_voice_39             ; AEE4
        FCB    $85,$C8                  ; AEE6  level
        FCB    $00,$0C,$3D,$0C          ; AEE8
        FCB    $84                      ; AEEC  voice
        FDB    snd_voice_40             ; AEED
        FCB    $85,$DC                  ; AEEF  level
        FCB    $31,$0C                  ; AEF1
        FCB    $84                      ; AEF3  voice
        FDB    snd_voice_39             ; AEF4
        FCB    $85,$C8                  ; AEF6  level
        FCB    $3D,$0C,$3D,$0C,$3D,$0C  ; AEF8
        FCB    $84                      ; AEFE  voice
        FDB    snd_voice_40             ; AEFF
        FCB    $85,$DC                  ; AF01  level
        FCB    $35,$06,$33,$06,$31,$06,$31,$06,$00,$06,$31,$06,$31,$06,$31,$06 ; AF03
        FCB    $31,$06,$31,$06,$31,$06,$31,$06,$31,$06,$31,$06,$31,$06,$31,$06 ; AF13
        FCB    $31,$06,$31,$06,$31,$06,$31,$06 ; AF23
        FCB    $82,$00                  ; AF2B  end of loop A, 256 passes
        FCB    $87                      ; AF2D  end of track
snd_song_07_ch6
        FCB    $86,$00                  ; AF2E  transpose +0
        FCB    $85,$E6                  ; AF30  level
        FCB    $00,$60,$00,$60,$20,$12,$20,$06,$00,$30,$00,$12,$1E,$06,$20,$12 ; AF32
        FCB    $20,$06                  ; AF42
        FCB    $84                      ; AF44  voice
        FDB    snd_voice_27             ; AF45
        FCB    $85,$C8                  ; AF47  level
        FCB    $00,$0C,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$00,$06 ; AF49
        FCB    $3D,$06                  ; AF59
        FCB    $84                      ; AF5B  voice
        FDB    snd_voice_41             ; AF5C
        FCB    $85,$E6                  ; AF5E  level
        FCB    $00,$0C,$20,$12,$20,$06,$00,$30,$00,$12,$1E,$06,$20,$12,$20,$06 ; AF60
        FCB    $00,$0C                  ; AF70
        FCB    $84                      ; AF72  voice
        FDB    snd_voice_27             ; AF73
        FCB    $85,$C8                  ; AF75  level
        FCB    $3D,$0C,$3D,$06,$3D,$06,$00,$06,$3D,$06,$3D,$06,$00,$06,$3D,$06 ; AF77
        FCB    $3D,$06                  ; AF87
        FCB    $84                      ; AF89  voice
        FDB    snd_voice_41             ; AF8A
        FCB    $85,$E6                  ; AF8C  level
        FCB    $80                      ; AF8E  loop A start
        FCB    $81                      ; AF8F  loop B start
        FCB    $20,$12,$20,$06,$00,$30,$00,$12,$1E,$06,$20,$12,$20,$06,$00,$48 ; AF90
        FCB    $20,$12,$20,$06,$00,$30,$00,$12,$1E,$06,$20,$12,$20,$06,$00,$48 ; AFA0
        FCB    $83,$02                  ; AFB0  end of loop B, 2 passes
        FCB    $20,$12,$20,$06,$00,$30,$00,$12,$1E,$06,$20,$12,$20,$06,$00,$48 ; AFB2
        FCB    $20,$12,$20,$06,$00,$30,$00,$12,$1E,$06,$20,$12,$20,$06,$00,$48 ; AFC2
        FCB    $20,$12,$20,$06,$00,$30,$00,$12,$1E,$06,$20,$12,$20,$06,$00,$48 ; AFD2
        FCB    $20,$12,$20,$06,$00,$30,$00,$12,$1E,$06,$20,$12,$20,$06,$00,$48 ; AFE2
        FCB    $20,$18,$20,$18,$20,$18,$20,$12,$20,$06,$00,$06,$20,$06,$20,$06 ; AFF2
        FCB    $00,$06,$20,$06,$00,$06,$20,$06,$00,$06,$20,$12,$20,$06,$00,$18 ; B002
        FCB    $20,$18,$20,$18,$20,$18,$20,$12,$20,$06,$00,$06,$20,$06,$20,$06 ; B012
        FCB    $00,$06,$20,$06,$00,$06,$20,$06,$00,$06,$20,$12,$20,$06,$00,$18 ; B022
        FCB    $20,$18,$20,$18,$20,$18,$20,$12,$20,$06,$00,$18,$00,$18,$00,$18 ; B032
        FCB    $00,$18,$00,$06,$20,$06,$20,$06,$20,$06,$20,$06,$20,$06,$20,$06 ; B042
        FCB    $20,$06,$20,$06,$20,$06,$20,$06,$20,$06,$20,$06,$20,$06,$00,$0C ; B052
        FCB    $82,$00                  ; B062  end of loop A, 256 passes
        FCB    $87                      ; B064  end of track

* Command 08: song, 5 tracks, 23 ms per tick, 288 ticks = 6.6 s, plays once. No direct use found in the main CPU.
snd_song_08
        FCB    $05,$E9                  ; B065  tracks, tempo
        FDB    snd_song_08_ch0          ; B067  channel 0
        FDB    snd_voice_44             ; B069
        FDB    snd_song_08_ch1          ; B06B  channel 1
        FDB    snd_voice_02             ; B06D
        FDB    snd_song_08_ch2          ; B06F  channel 2
        FDB    snd_voice_45             ; B071
        FDB    snd_song_08_ch3          ; B073  channel 3
        FDB    snd_voice_44             ; B075
        FDB    snd_song_08_ch4          ; B077  channel 4
        FDB    snd_voice_02             ; B079
snd_song_08_ch0
        FCB    $86,$00                  ; B07B  transpose +0
        FCB    $85,$D2                  ; B07D  level
        FCB    $38,$0C,$31,$0C,$33,$0C,$38,$0C,$33,$0C,$31,$0C,$2E,$0C,$31,$0C ; B07F
        FCB    $38,$0C,$31,$0C,$33,$0C,$38,$0C,$36,$0C,$35,$0C,$33,$0C,$31,$0C ; B08F
        FCB    $33,$60                  ; B09F
        FCB    $87                      ; B0A1  end of track
snd_song_08_ch1
        FCB    $86,$00                  ; B0A2  transpose +0
        FCB    $85,$BE                  ; B0A4  level
        FCB    $38,$0C,$31,$0C,$33,$0C,$38,$0C,$33,$0C,$31,$0C,$2E,$0C,$31,$0C ; B0A6
        FCB    $38,$0C,$31,$0C,$33,$0C,$38,$0C,$36,$0C,$35,$0C,$33,$0C,$31,$0C ; B0B6
        FCB    $33,$60                  ; B0C6
        FCB    $87                      ; B0C8  end of track
snd_song_08_ch2
        FCB    $86,$F4                  ; B0C9  transpose -12
        FCB    $85,$C8                  ; B0CB  level
        FCB    $88,$FF                  ; B0CD  gate time
        FCB    $89,$DC                  ; B0CF  velocity
        FCB    $27,$C0                  ; B0D1
        FCB    $85,$BE                  ; B0D3  level
        FCB    $27,$60                  ; B0D5
        FCB    $87                      ; B0D7  end of track
snd_song_08_ch3
        FCB    $86,$0C                  ; B0D8  transpose +12
        FCB    $85,$BE                  ; B0DA  level
        FCB    $00,$60,$38,$0C,$31,$0C,$33,$0C,$38,$0C,$36,$0C,$35,$0C,$33,$0C ; B0DC
        FCB    $31,$0C,$33,$0C,$2A,$0C,$2E,$48 ; B0EC
        FCB    $87                      ; B0F4  end of track
snd_song_08_ch4
        FCB    $86,$0C                  ; B0F5  transpose +12
        FCB    $85,$BE                  ; B0F7  level
        FCB    $00,$60,$38,$0C,$31,$0C,$33,$0C,$38,$0C,$36,$0C,$35,$0C,$33,$0C ; B0F9
        FCB    $31,$0C                  ; B109
        FCB    $86,$F4                  ; B10B  transpose -12
        FCB    $27,$0C,$2A,$0C,$2E,$48  ; B10D
        FCB    $87                      ; B113  end of track

* Command 09: song, 7 tracks, 16 ms per tick, 5472 ticks = 87.7 s, then repeats. Sent by the main CPU: mission 0, table $835E; $86C4.
snd_song_09
        FCB    $07,$F0                  ; B114  tracks, tempo
        FDB    snd_song_09_ch0          ; B116  channel 0
        FDB    snd_voice_35             ; B118
        FDB    snd_song_09_ch1          ; B11A  channel 1
        FDB    snd_voice_18             ; B11C
        FDB    snd_song_09_ch2          ; B11E  channel 2
        FDB    snd_voice_00             ; B120
        FDB    snd_song_09_ch3          ; B122  channel 3
        FDB    snd_voice_00             ; B124
        FDB    snd_song_09_ch4          ; B126  channel 4
        FDB    snd_voice_13             ; B128
        FDB    snd_song_09_ch5          ; B12A  channel 5
        FDB    snd_voice_39             ; B12C
        FDB    snd_song_09_ch6          ; B12E  channel 6
        FDB    snd_voice_40             ; B130
snd_song_09_ch0
        FCB    $00,$60                  ; B132
        FCB    $86,$00                  ; B134  transpose +0
        FCB    $80                      ; B136  loop A start
        FCB    $84                      ; B137  voice
        FDB    snd_voice_35             ; B138
        FCB    $85,$BE                  ; B13A  level
        FCB    $89,$FA                  ; B13C  velocity
        FCB    $81                      ; B13E  loop B start
        FCB    $2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C ; B13F
        FCB    $2E,$0C,$2E,$0C,$2E,$0C,$31,$24,$30,$18,$2E,$0C,$2E,$0C,$2E,$0C ; B14F
        FCB    $2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C ; B15F
        FCB    $33,$24,$35,$18,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C ; B16F
        FCB    $2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$31,$24,$30,$18,$2E,$0C ; B17F
        FCB    $2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C ; B18F
        FCB    $2E,$0C,$2E,$0C,$31,$0C,$33,$0C,$35,$0C,$38,$0C,$3A,$0C ; B19F
        FCB    $83,$02                  ; B1AD  end of loop B, 2 passes
        FCB    $2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C ; B1AF
        FCB    $2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C ; B1BF
        FCB    $2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C ; B1CF
        FCB    $2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C ; B1DF
        FCB    $2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C ; B1EF
        FCB    $2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C ; B1FF
        FCB    $2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C ; B20F
        FCB    $2A,$0C,$31,$0C,$30,$0C,$31,$0C,$32,$0C,$33,$0C,$34,$0C,$35,$0C ; B21F
        FCB    $2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C ; B22F
        FCB    $2E,$0C,$2E,$0C,$2E,$0C,$31,$24,$30,$18,$2E,$0C,$2E,$0C,$2E,$0C ; B23F
        FCB    $2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C ; B24F
        FCB    $33,$24,$35,$18,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C ; B25F
        FCB    $2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$31,$24,$30,$18,$2E,$0C ; B26F
        FCB    $2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C,$2E,$0C ; B27F
        FCB    $2E,$0C,$2E,$0C,$31,$0C,$33,$0C,$35,$0C,$38,$0C,$3A,$0C,$2A,$0C ; B28F
        FCB    $2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C ; B29F
        FCB    $2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C ; B2AF
        FCB    $2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C ; B2BF
        FCB    $2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C ; B2CF
        FCB    $2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C ; B2DF
        FCB    $2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C ; B2EF
        FCB    $2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2A,$0C,$2C,$0C ; B2FF
        FCB    $2C,$0C,$2C,$0C,$2E,$0C,$2E,$0C,$2F,$0C,$2F,$0C,$30,$0C ; B30F
        FCB    $89,$78                  ; B31D  velocity
        FCB    $84                      ; B31F  voice
        FDB    snd_voice_29             ; B320
        FCB    $85,$C8                  ; B322  level
        FCB    $88,$FF                  ; B324  gate time
        FCB    $38,$C0,$3B,$C0,$39,$C0,$38,$60,$00,$0C,$38,$0C,$00,$18,$38,$30 ; B326
        FCB    $3A,$C0,$3C,$C0,$3A,$C0,$00,$0C,$3C,$0C,$00,$18,$3C,$30,$00,$0C ; B336
        FCB    $3C,$0C,$00,$0C,$3F,$3C  ; B346
        FCB    $82,$00                  ; B34C  end of loop A, 256 passes
        FCB    $87                      ; B34E  end of track
snd_song_09_ch1
        FCB    $86,$00                  ; B34F  transpose +0
        FCB    $00,$60                  ; B351
        FCB    $80                      ; B353  loop A start
        FCB    $84                      ; B354  voice
        FDB    snd_voice_18             ; B355
        FCB    $85,$C8                  ; B357  level
        FCB    $88,$E6                  ; B359  gate time
        FCB    $81                      ; B35B  loop B start
        FCB    $00,$60                  ; B35C
        FCB    $83,$08                  ; B35E  end of loop B, 8 passes
        FCB    $38,$06,$39,$06,$38,$B4,$38,$C0,$38,$06,$39,$06,$38,$B4,$38,$84 ; B360
        FCB    $00,$0C                  ; B370
        FCB    $84                      ; B372  voice
        FDB    snd_voice_24             ; B373
        FCB    $89,$B4                  ; B375  velocity
        FCB    $85,$C8                  ; B377  level
        FCB    $88,$C8                  ; B379  gate time
        FCB    $00,$30,$36,$0C,$3D,$0C,$38,$0C,$36,$0C,$3D,$0C,$36,$0C,$38,$0C ; B37B
        FCB    $36,$0C,$38,$0C,$3F,$0C,$3A,$0C,$38,$0C,$3F,$0C,$38,$0C,$3A,$0C ; B38B
        FCB    $38,$0C,$3A,$0C,$41,$0C,$3D,$0C,$46,$0C,$41,$0C,$3A,$0C,$3D,$0C ; B39B
        FCB    $41,$0C,$46,$0C,$42,$0C,$44,$0C,$41,$0C,$42,$0C,$3F,$0C,$41,$0C ; B3AB
        FCB    $3D,$0C,$36,$0C,$3D,$0C,$38,$0C,$36,$0C,$3D,$0C,$36,$0C,$38,$0C ; B3BB
        FCB    $36,$0C,$38,$0C,$3F,$0C,$3A,$0C,$38,$0C,$3F,$0C,$38,$0C,$3A,$0C ; B3CB
        FCB    $38,$0C,$3A,$0C,$41,$0C,$3D,$0C,$46,$0C,$41,$0C,$3A,$0C,$3D,$0C ; B3DB
        FCB    $41,$0C                  ; B3EB
        FCB    $84                      ; B3ED  voice
        FDB    snd_voice_18             ; B3EE
        FCB    $85,$CD                  ; B3F0  level
        FCB    $88,$E6                  ; B3F2  gate time
        FCB    $00,$60,$3A,$C0,$3A,$C0,$38,$06,$39,$06,$3A,$B4,$3A,$84,$00,$0C ; B3F4
        FCB    $84                      ; B404  voice
        FDB    snd_voice_24             ; B405
        FCB    $85,$C8                  ; B407  level
        FCB    $88,$C8                  ; B409  gate time
        FCB    $89,$B4                  ; B40B  velocity
        FCB    $00,$30,$36,$0C,$36,$0C,$3D,$0C,$38,$0C,$36,$0C,$3D,$0C,$36,$0C ; B40D
        FCB    $38,$0C,$36,$0C,$38,$0C,$3F,$0C,$3A,$0C,$38,$0C,$3F,$0C,$38,$0C ; B41D
        FCB    $3A,$0C,$38,$0C,$3A,$0C,$41,$0C,$3D,$0C,$3A,$0C,$41,$0C,$3A,$0C ; B42D
        FCB    $3D,$0C,$41,$0C,$46,$0C,$42,$0C,$44,$0C,$41,$0C,$42,$0C,$3F,$0C ; B43D
        FCB    $41,$0C,$3D,$0C,$36,$0C,$3D,$0C,$38,$0C,$36,$0C,$3D,$0C,$36,$0C ; B44D
        FCB    $38,$0C,$36,$0C,$38,$0C,$3F,$0C,$3A,$0C,$38,$0C,$3F,$0C,$38,$0C ; B45D
        FCB    $3A,$0C,$38,$0C,$3A,$0C,$41,$0C,$3D,$0C,$3A,$0C,$41,$0C,$3A,$0C ; B46D
        FCB    $3D,$0C,$38,$06,$3F,$06,$42,$06,$38,$06,$3F,$06,$42,$06,$38,$06 ; B47D
        FCB    $3F,$06,$42,$06,$38,$06,$3F,$06,$42,$06,$38,$06,$3F,$06,$42,$06 ; B48D
        FCB    $38,$06                  ; B49D
        FCB    $84                      ; B49F  voice
        FDB    snd_voice_29             ; B4A0
        FCB    $89,$78                  ; B4A2  velocity
        FCB    $85,$D2                  ; B4A4  level
        FCB    $88,$FF                  ; B4A6  gate time
        FCB    $34,$C0,$36,$C0,$34,$C0,$33,$60,$00,$0C,$33,$0C,$00,$18,$33,$30 ; B4A8
        FCB    $35,$C0,$38,$C0,$36,$C0,$00,$0C,$39,$0C,$00,$18,$39,$30,$00,$0C ; B4B8
        FCB    $39,$0C,$00,$0C,$3C,$3C  ; B4C8
        FCB    $82,$00                  ; B4CE  end of loop A, 256 passes
        FCB    $87                      ; B4D0  end of track
snd_song_09_ch2
        FCB    $85,$C3                  ; B4D1  level
        FCB    $00,$60                  ; B4D3
        FCB    $80                      ; B4D5  loop A start
        FCB    $84                      ; B4D6  voice
        FDB    snd_voice_00             ; B4D7
        FCB    $85,$CD                  ; B4D9  level
        FCB    $89,$C8                  ; B4DB  velocity
        FCB    $81                      ; B4DD  loop B start
        FCB    $00,$0C,$31,$0C,$30,$0C,$00,$0C,$31,$0C,$30,$0C,$00,$0C,$31,$0C ; B4DE
        FCB    $00,$0C,$31,$0C,$30,$0C,$33,$24,$33,$18,$00,$0C,$31,$0C,$30,$0C ; B4EE
        FCB    $00,$0C,$31,$0C,$30,$0C,$00,$0C,$31,$0C,$00,$0C,$31,$0C,$30,$0C ; B4FE
        FCB    $33,$24,$33,$18,$00,$0C,$31,$0C,$30,$0C,$00,$0C,$31,$0C,$30,$0C ; B50E
        FCB    $00,$0C,$31,$0C,$00,$0C,$31,$0C,$30,$0C,$33,$24,$33,$18,$00,$0C ; B51E
        FCB    $31,$0C,$30,$0C,$00,$0C,$31,$0C,$30,$0C,$00,$0C,$35,$0C,$00,$0C ; B52E
        FCB    $36,$0C,$00,$0C,$31,$0C,$33,$0C,$35,$0C,$38,$0C,$3A,$0C ; B53E
        FCB    $83,$02                  ; B54C  end of loop B, 2 passes
        FCB    $84                      ; B54E  voice
        FDB    snd_voice_02             ; B54F
        FCB    $88,$FF                  ; B551  gate time
        FCB    $85,$BE                  ; B553  level
        FCB    $2A,$60,$2C,$60,$2E,$60,$30,$60,$31,$60,$33,$60,$35,$60 ; B555
        FCB    $84                      ; B563  voice
        FDB    snd_voice_00             ; B564
        FCB    $85,$CD                  ; B566  level
        FCB    $31,$0C,$3D,$0C,$3C,$0C,$3D,$0C,$3E,$0C,$3F,$0C,$40,$0C,$41,$0C ; B568
        FCB    $00,$0C,$31,$0C,$30,$0C,$00,$0C,$31,$0C,$30,$0C,$00,$0C,$31,$0C ; B578
        FCB    $00,$0C,$31,$0C,$30,$0C,$33,$24,$33,$18,$00,$0C,$31,$0C,$30,$0C ; B588
        FCB    $00,$0C,$31,$0C,$30,$0C,$00,$0C,$31,$0C,$00,$0C,$31,$0C,$30,$0C ; B598
        FCB    $33,$24,$33,$18,$00,$0C,$31,$0C,$30,$0C,$00,$0C,$31,$0C,$30,$0C ; B5A8
        FCB    $00,$0C,$31,$0C,$00,$0C,$31,$0C,$30,$0C,$33,$24,$33,$18,$00,$0C ; B5B8
        FCB    $31,$0C,$30,$0C,$00,$0C,$31,$0C,$30,$0C,$00,$0C,$35,$0C,$00,$0C ; B5C8
        FCB    $36,$0C,$00,$0C,$31,$0C,$33,$0C,$35,$0C,$38,$0C,$3A,$0C ; B5D8
        FCB    $84                      ; B5E6  voice
        FDB    snd_voice_02             ; B5E7
        FCB    $88,$FF                  ; B5E9  gate time
        FCB    $85,$BE                  ; B5EB  level
        FCB    $2A,$60,$2C,$60,$2E,$60,$30,$60,$31,$60,$33,$60,$35,$60 ; B5ED
        FCB    $84                      ; B5FB  voice
        FDB    snd_voice_00             ; B5FC
        FCB    $85,$00                  ; B5FE  level
        FCB    $00,$48                  ; B600
        FCB    $84                      ; B602  voice
        FDB    snd_voice_35             ; B603
        FCB    $89,$BE                  ; B605  velocity
        FCB    $85,$DC                  ; B607  level
        FCB    $86,$00                  ; B609  transpose +0
        FCB    $2C,$06,$2F,$06,$31,$06,$34,$06,$36,$03,$38,$5D,$00,$0C,$34,$03 ; B60B
        FCB    $35,$03,$36,$06,$38,$0C,$3D,$0C,$3B,$0C,$38,$0C,$36,$0C,$38,$0C ; B61B
        FCB    $40,$03,$41,$03,$42,$12,$40,$18,$3F,$06,$40,$06,$3F,$06,$3B,$06 ; B62B
        FCB    $38,$0C,$36,$0C,$34,$0C,$31,$0C,$36,$03,$37,$03,$38,$2A,$31,$0C ; B63B
        FCB    $34,$0C,$36,$0C,$34,$06,$36,$06,$38,$0C,$36,$06,$38,$06,$39,$06 ; B64B
        FCB    $38,$06,$39,$06,$3B,$06,$3D,$06,$3F,$06,$40,$06,$42,$06,$45,$04 ; B65B
        FCB    $40,$04,$3D,$04,$44,$04,$40,$04,$3D,$04,$45,$04,$40,$04,$3D,$04 ; B66B
        FCB    $44,$04,$40,$04,$3D,$04,$45,$04,$40,$04,$3D,$04,$44,$04,$40,$04 ; B67B
        FCB    $3D,$04,$45,$04,$40,$04,$3D,$04,$44,$04,$40,$04,$3D,$04,$44,$04 ; B68B
        FCB    $42,$04,$3F,$04,$44,$04,$42,$04,$3F,$04,$44,$04,$42,$04,$3F,$04 ; B69B
        FCB    $44,$04,$42,$04,$3F,$04,$44,$04,$42,$04,$3F,$04,$44,$04,$42,$04 ; B6AB
        FCB    $3F,$04,$44,$04,$42,$04,$3F,$04,$44,$04,$42,$04,$3F,$04,$46,$03 ; B6BB
        FCB    $47,$03,$48,$03,$49,$3F,$49,$0C,$47,$0C,$46,$18 ; B6CB
        FCB    $86,$0C                  ; B6D7  transpose +12
        FCB    $00,$0C,$3C,$0C,$38,$0C,$35,$0C,$31,$0C,$30,$0C,$2E,$0C,$2C,$0C ; B6D9
        FCB    $31,$0C,$35,$0C,$38,$0C,$3C,$0C,$3D,$0C,$3F,$0C,$3C,$06,$3D,$06 ; B6E9
        FCB    $3C,$48,$38,$04,$39,$04,$3A,$04,$38,$60,$00,$0C,$35,$0C,$3A,$0C ; B6F9
        FCB    $41,$18,$35,$0C,$3A,$0C,$41,$18,$35,$0C,$3A,$0C,$41,$18,$35,$0C ; B709
        FCB    $3A,$0C,$41,$0C,$46,$06,$44,$06,$42,$06,$44,$06,$42,$06,$41,$06 ; B719
        FCB    $42,$06,$41,$06,$3F,$06,$41,$06,$3F,$06,$3D,$06,$3F,$06,$3D,$06 ; B729
        FCB    $3C,$06,$3A,$06,$39,$06,$38,$06,$36,$06,$35,$06,$33,$06,$31,$06 ; B739
        FCB    $30,$06,$2E,$06,$2C,$06,$2E,$06,$2A,$06,$2C,$06,$29,$06,$2A,$06 ; B749
        FCB    $27,$06,$25,$06          ; B759
        FCB    $82,$00                  ; B75D  end of loop A, 256 passes
        FCB    $87                      ; B75F  end of track
snd_song_09_ch3
        FCB    $85,$C3                  ; B760  level
        FCB    $00,$60                  ; B762
        FCB    $80                      ; B764  loop A start
        FCB    $84                      ; B765  voice
        FDB    snd_voice_00             ; B766
        FCB    $85,$C3                  ; B768  level
        FCB    $89,$C8                  ; B76A  velocity
        FCB    $81                      ; B76C  loop B start
        FCB    $00,$0C,$35,$0C,$33,$0C,$00,$0C,$35,$0C,$27,$0C,$00,$0C,$35,$0C ; B76D
        FCB    $00,$0C,$35,$0C,$27,$0C,$38,$24,$36,$18,$00,$0C,$35,$0C,$33,$0C ; B77D
        FCB    $00,$0C,$35,$0C,$27,$0C,$00,$0C,$35,$0C,$00,$0C,$35,$0C,$27,$0C ; B78D
        FCB    $36,$24,$38,$18,$00,$0C,$35,$0C,$33,$0C,$00,$0C,$35,$0C,$27,$0C ; B79D
        FCB    $00,$0C,$35,$0C,$00,$0C,$35,$0C,$33,$0C,$38,$24,$36,$18,$00,$0C ; B7AD
        FCB    $35,$0C,$33,$0C,$00,$0C,$35,$0C,$27,$0C,$00,$0C,$38,$0C,$00,$0C ; B7BD
        FCB    $3A,$0C,$00,$0C,$3D,$0C,$3F,$0C,$41,$0C,$44,$0C,$46,$0C ; B7CD
        FCB    $83,$02                  ; B7DB  end of loop B, 2 passes
        FCB    $84                      ; B7DD  voice
        FDB    snd_voice_02             ; B7DE
        FCB    $88,$FF                  ; B7E0  gate time
        FCB    $85,$BE                  ; B7E2  level
        FCB    $2E,$60,$30,$60,$31,$60,$33,$60,$35,$60,$36,$60,$38,$60 ; B7E4
        FCB    $84                      ; B7F2  voice
        FDB    snd_voice_00             ; B7F3
        FCB    $85,$C3                  ; B7F5  level
        FCB    $00,$60,$00,$0C,$35,$0C,$33,$0C,$00,$0C,$35,$0C,$27,$0C,$00,$0C ; B7F7
        FCB    $35,$0C,$00,$0C,$35,$0C,$27,$0C,$38,$24,$36,$18,$00,$0C,$35,$0C ; B807
        FCB    $33,$0C,$00,$0C,$35,$0C,$27,$0C,$00,$0C,$35,$0C,$00,$0C,$35,$0C ; B817
        FCB    $27,$0C,$36,$24,$38,$18,$00,$0C,$35,$0C,$33,$0C,$00,$0C,$35,$0C ; B827
        FCB    $27,$0C,$00,$0C,$35,$0C,$00,$0C,$35,$0C,$33,$0C,$38,$24,$36,$18 ; B837
        FCB    $00,$0C,$35,$0C,$33,$0C,$00,$0C,$35,$0C,$27,$0C,$00,$0C,$38,$0C ; B847
        FCB    $00,$0C,$3A,$0C,$00,$0C,$3D,$0C,$3F,$0C,$41,$0C,$44,$0C,$46,$0C ; B857
        FCB    $84                      ; B867  voice
        FDB    snd_voice_02             ; B868
        FCB    $88,$FF                  ; B86A  gate time
        FCB    $85,$BE                  ; B86C  level
        FCB    $2E,$60,$30,$60,$31,$60,$33,$60,$35,$60,$36,$60,$38,$60,$00,$60 ; B86E
        FCB    $00,$60,$00,$60,$00,$60,$00,$60,$00,$60,$00,$60,$00,$60,$00,$60 ; B87E
        FCB    $00,$60,$00,$60,$00,$60,$00,$60,$00,$60,$00,$60,$00,$60,$00,$60 ; B88E
        FCB    $82,$00                  ; B89E  end of loop A, 256 passes
        FCB    $87                      ; B8A0  end of track
snd_song_09_ch4
        FCB    $86,$00                  ; B8A1  transpose +0
        FCB    $85,$E6                  ; B8A3  level
        FCB    $00,$60                  ; B8A5
        FCB    $80                      ; B8A7  loop A start
        FCB    $81                      ; B8A8  loop B start
        FCB    $22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C ; B8A9
        FCB    $22,$0C,$22,$0C,$22,$0C,$25,$0C,$25,$0C,$25,$0C,$24,$0C,$24,$0C ; B8B9
        FCB    $22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C ; B8C9
        FCB    $22,$0C,$22,$0C,$22,$0C,$27,$0C,$27,$0C,$27,$0C,$29,$0C,$29,$0C ; B8D9
        FCB    $22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C ; B8E9
        FCB    $22,$0C,$22,$0C,$22,$0C,$25,$0C,$25,$0C,$25,$0C,$24,$0C,$24,$0C ; B8F9
        FCB    $22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C ; B909
        FCB    $22,$0C,$22,$0C,$22,$0C,$25,$0C,$27,$0C,$29,$0C,$2C,$0C,$2E,$0C ; B919
        FCB    $83,$02                  ; B929  end of loop B, 2 passes
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; B92B
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; B93B
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; B94B
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; B95B
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; B96B
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; B97B
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; B98B
        FCB    $25,$0C,$25,$0C,$24,$0C,$25,$0C,$26,$0C,$27,$0C,$28,$0C,$29,$0C ; B99B
        FCB    $22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C ; B9AB
        FCB    $22,$0C,$22,$0C,$22,$0C,$25,$0C,$25,$0C,$25,$0C,$24,$0C,$24,$0C ; B9BB
        FCB    $22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C ; B9CB
        FCB    $22,$0C,$22,$0C,$22,$0C,$27,$0C,$27,$0C,$27,$0C,$29,$0C,$29,$0C ; B9DB
        FCB    $22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C ; B9EB
        FCB    $22,$0C,$22,$0C,$22,$0C,$25,$0C,$25,$0C,$25,$0C,$24,$0C,$24,$0C ; B9FB
        FCB    $22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C ; BA0B
        FCB    $22,$0C,$22,$0C,$22,$0C,$25,$0C,$27,$0C,$29,$0C,$2C,$0C,$2E,$0C ; BA1B
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; BA2B
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; BA3B
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; BA4B
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; BA5B
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; BA6B
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; BA7B
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; BA8B
        FCB    $25,$0C,$25,$0C,$24,$0C,$25,$0C,$26,$0C,$27,$0C,$28,$0C,$29,$0C ; BA9B
        FCB    $85,$DC                  ; BAAB  level
        FCB    $25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C ; BAAD
        FCB    $25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C,$25,$0C ; BABD
        FCB    $23,$0C,$23,$0C,$23,$0C,$23,$0C,$23,$0C,$23,$0C,$23,$0C,$23,$0C ; BACD
        FCB    $23,$0C,$23,$0C,$23,$0C,$23,$0C,$23,$0C,$23,$0C,$23,$0C,$23,$0C ; BADD
        FCB    $21,$0C,$21,$0C,$21,$0C,$21,$0C,$21,$0C,$21,$0C,$21,$0C,$21,$0C ; BAED
        FCB    $21,$0C,$21,$0C,$21,$0C,$21,$0C,$21,$0C,$21,$0C,$21,$0C,$21,$0C ; BAFD
        FCB    $20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C ; BB0D
        FCB    $00,$0C,$20,$0C,$00,$18,$20,$18,$20,$0C,$21,$0C,$22,$0C,$22,$0C ; BB1D
        FCB    $22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C ; BB2D
        FCB    $22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$22,$0C,$20,$0C,$20,$0C ; BB3D
        FCB    $20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C ; BB4D
        FCB    $20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$20,$0C,$1E,$0C,$1E,$0C ; BB5D
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C ; BB6D
        FCB    $1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$1E,$0C,$00,$0C,$1D,$0C ; BB7D
        FCB    $00,$18,$1D,$30,$00,$0C,$1D,$0C,$00,$0C,$1D,$0C,$1D,$0C,$20,$0C ; BB8D
        FCB    $21,$0C,$22,$0C          ; BB9D
        FCB    $82,$00                  ; BBA1  end of loop A, 256 passes
        FCB    $87                      ; BBA3  end of track
snd_song_09_ch5
        FCB    $86,$00                  ; BBA4  transpose +0
        FCB    $85,$D2                  ; BBA6  level
        FCB    $00,$60                  ; BBA8
        FCB    $80                      ; BBAA  loop A start
        FCB    $31,$0C,$31,$0C,$31,$0C,$31,$0C,$31,$0C,$31,$0C,$31,$0C,$31,$0C ; BBAB
        FCB    $82,$00                  ; BBBB  end of loop A, 256 passes
        FCB    $87                      ; BBBD  end of track
snd_song_09_ch6
        FCB    $86,$00                  ; BBBE  transpose +0
        FCB    $85,$E6                  ; BBC0  level
        FCB    $00,$30,$2A,$06,$22,$06,$1D,$0C,$25,$0C,$29,$06,$29,$06 ; BBC2
        FCB    $85,$D2                  ; BBD0  level
        FCB    $80                      ; BBD2  loop A start
        FCB    $84                      ; BBD3  voice
        FDB    snd_voice_41             ; BBD4
        FCB    $85,$E6                  ; BBD6  level
        FCB    $22,$18                  ; BBD8
        FCB    $84                      ; BBDA  voice
        FDB    snd_voice_40             ; BBDB
        FCB    $85,$D2                  ; BBDD  level
        FCB    $31,$0C,$00,$0C          ; BBDF
        FCB    $84                      ; BBE3  voice
        FDB    snd_voice_41             ; BBE4
        FCB    $85,$E6                  ; BBE6  level
        FCB    $22,$18                  ; BBE8
        FCB    $84                      ; BBEA  voice
        FDB    snd_voice_40             ; BBEB
        FCB    $85,$D2                  ; BBED  level
        FCB    $31,$0C,$00,$0C          ; BBEF
        FCB    $84                      ; BBF3  voice
        FDB    snd_voice_41             ; BBF4
        FCB    $85,$E6                  ; BBF6  level
        FCB    $22,$18                  ; BBF8
        FCB    $84                      ; BBFA  voice
        FDB    snd_voice_40             ; BBFB
        FCB    $85,$D2                  ; BBFD  level
        FCB    $31,$0C                  ; BBFF
        FCB    $84                      ; BC01  voice
        FDB    snd_voice_41             ; BC02
        FCB    $85,$E6                  ; BC04  level
        FCB    $22,$0C,$00,$0C,$22,$0C  ; BC06
        FCB    $84                      ; BC0C  voice
        FDB    snd_voice_40             ; BC0D
        FCB    $85,$D2                  ; BC0F  level
        FCB    $31,$0C                  ; BC11
        FCB    $84                      ; BC13  voice
        FDB    snd_voice_41             ; BC14
        FCB    $85,$E6                  ; BC16  level
        FCB    $22,$0C                  ; BC18
        FCB    $82,$00                  ; BC1A  end of loop A, 256 passes
        FCB    $87                      ; BC1C  end of track

* Command 0A: song, 7 tracks, 22 ms per tick, 4032 ticks = 88.8 s, then repeats. Sent by the main CPU: mission 2, table $835E.
snd_song_0A
        FCB    $07,$EA                  ; BC1D  tracks, tempo
        FDB    snd_song_0A_ch0          ; BC1F  channel 0
        FDB    snd_voice_01             ; BC21
        FDB    snd_song_0A_ch1          ; BC23  channel 1
        FDB    snd_voice_01             ; BC25
        FDB    snd_song_0A_ch2          ; BC27  channel 2
        FDB    snd_voice_01             ; BC29
        FDB    snd_song_0A_ch3          ; BC2B  channel 3
        FDB    snd_voice_01             ; BC2D
        FDB    snd_song_0A_ch4          ; BC2F  channel 4
        FDB    snd_voice_01             ; BC31
        FDB    snd_song_0A_ch5          ; BC33  channel 5
        FDB    snd_voice_39             ; BC35
        FDB    snd_song_0A_ch6          ; BC37  channel 6
        FDB    snd_voice_40             ; BC39
snd_song_0A_ch0
        FCB    $86,$00                  ; BC3B  transpose +0
        FCB    $85,$D2                  ; BC3D  level
        FCB    $88,$E6                  ; BC3F  gate time
        FCB    $1D,$C0,$00,$C0          ; BC41
        FCB    $85,$DC                  ; BC45  level
        FCB    $80                      ; BC47  loop A start
        FCB    $2E,$48,$2C,$0C,$29,$60,$25,$0C,$29,$0C,$27,$3C,$25,$0C,$22,$6C ; BC48
        FCB    $2E,$48,$31,$0C,$2E,$60,$2E,$0C,$31,$0C,$32,$0C,$33,$30,$35,$0C ; BC58
        FCB    $2E,$6C,$00,$60,$00,$60,$00,$18,$46,$18,$00,$30,$00,$0C,$46,$0C ; BC68
        FCB    $00,$18,$00,$30,$00,$18,$46,$18,$00,$0C,$49,$0C,$46,$0C,$00,$0C ; BC78
        FCB    $00,$0C,$46,$0C,$00,$18,$00,$30,$00,$18,$46,$18,$00,$0C,$49,$0C ; BC88
        FCB    $46,$0C,$00,$0C,$00,$0C,$46,$0C,$00,$18 ; BC98
        FCB    $84                      ; BCA2  voice
        FDB    snd_voice_35             ; BCA3
        FCB    $85,$D2                  ; BCA5  level
        FCB    $86,$F4                  ; BCA7  transpose -12
        FCB    $00,$30                  ; BCA9
        FCB    $81                      ; BCAB  loop B start
        FCB    $38,$06,$3A,$06,$3A,$06,$3A,$06,$3A,$06,$3A,$06,$3A,$06,$3A,$06 ; BCAC
        FCB    $3A,$06,$3A,$06,$3A,$06,$3A,$06,$3D,$18,$38,$06,$3A,$06,$3A,$06 ; BCBC
        FCB    $3A,$06,$3A,$06,$3A,$06,$3A,$06,$3A,$06,$3A,$06,$3A,$06,$3A,$06 ; BCCC
        FCB    $3A,$06,$3F,$0C,$3D,$0C,$38,$06,$3A,$06,$3A,$06,$3A,$06,$3A,$06 ; BCDC
        FCB    $3A,$06,$3A,$06,$3A,$06,$3A,$06,$3A,$06,$3A,$06,$3A,$06,$3A,$06 ; BCEC
        FCB    $3D,$12,$38,$06,$3A,$06,$3A,$06,$3A,$06,$3A,$06,$41,$06,$3A,$06 ; BCFC
        FCB    $3A,$06,$3F,$06,$3A,$06,$3A,$06,$3D,$06,$3A,$06,$3A,$06,$38,$06 ; BD0C
        FCB    $3A,$06                  ; BD1C
        FCB    $83,$02                  ; BD1E  end of loop B, 2 passes
        FCB    $84                      ; BD20  voice
        FDB    snd_voice_28             ; BD21
        FCB    $85,$D2                  ; BD23  level
        FCB    $86,$F4                  ; BD25  transpose -12
        FCB    $00,$60,$00,$60          ; BD27
        FCB    $81                      ; BD2B  loop B start
        FCB    $33,$06,$38,$06,$3D,$06,$33,$06,$38,$06,$3D,$06,$33,$06,$38,$06 ; BD2C
        FCB    $3D,$06,$33,$06,$38,$06,$3D,$06,$33,$06,$38,$06,$3D,$06,$33,$06 ; BD3C
        FCB    $35,$06,$3A,$06,$3F,$06,$35,$06,$3A,$06,$3F,$06,$35,$06,$3A,$06 ; BD4C
        FCB    $3F,$06,$35,$06,$3A,$06,$3F,$06,$35,$06,$3A,$06,$3F,$06,$35,$06 ; BD5C
        FCB    $36,$06,$3C,$06,$41,$06,$36,$06,$3C,$06,$41,$06,$36,$06,$3C,$06 ; BD6C
        FCB    $41,$06,$36,$06,$3C,$06,$41,$06,$36,$06,$3C,$06,$41,$06,$36,$06 ; BD7C
        FCB    $35,$06,$3A,$06,$3F,$06,$35,$06,$3A,$06,$3F,$06,$35,$06,$3A,$06 ; BD8C
        FCB    $3F,$06,$35,$06,$3A,$06,$3F,$06,$35,$06,$3A,$06,$3F,$06,$35,$06 ; BD9C
        FCB    $83,$02                  ; BDAC  end of loop B, 2 passes
        FCB    $84                      ; BDAE  voice
        FDB    snd_voice_01             ; BDAF
        FCB    $85,$DC                  ; BDB1  level
        FCB    $86,$00                  ; BDB3  transpose +0
        FCB    $00,$60,$00,$60,$00,$60,$00,$60 ; BDB5
        FCB    $82,$00                  ; BDBD  end of loop A, 256 passes
        FCB    $87                      ; BDBF  end of track
snd_song_0A_ch1
        FCB    $86,$00                  ; BDC0  transpose +0
        FCB    $85,$D2                  ; BDC2  level
        FCB    $88,$E6                  ; BDC4  gate time
        FCB    $00,$30,$21,$C0,$30,$90  ; BDC6
        FCB    $85,$DC                  ; BDCC  level
        FCB    $80                      ; BDCE  loop A start
        FCB    $3A,$48,$38,$0C,$35,$60,$31,$0C,$35,$0C,$33,$3C,$31,$0C,$3A,$6C ; BDCF
        FCB    $3A,$48,$3D,$0C,$3A,$60,$3A,$0C,$3D,$0C,$3E,$0C,$3F,$30,$41,$0C ; BDDF
        FCB    $3A,$6C,$00,$60,$00,$60,$00,$18,$41,$18,$00,$30,$00,$0C,$41,$0C ; BDEF
        FCB    $00,$18,$00,$30,$00,$18,$41,$18,$00,$0C,$50,$0C,$41,$0C,$00,$0C ; BDFF
        FCB    $00,$0C,$41,$0C,$00,$18,$00,$30,$00,$18,$41,$18,$00,$0C,$50,$0C ; BE0F
        FCB    $41,$0C,$00,$0C,$00,$0C,$41,$0C,$00,$18 ; BE1F
        FCB    $85,$BE                  ; BE29  level
        FCB    $00,$30                  ; BE2B
        FCB    $81                      ; BE2D  loop B start
        FCB    $41,$48,$44,$18,$41,$48,$46,$0C,$44,$0C,$41,$48,$00,$06,$44,$12 ; BE2E
        FCB    $41,$18,$00,$06,$48,$06,$00,$0C,$46,$06,$00,$0C,$44,$06,$00,$0C ; BE3E
        FCB    $3F,$06,$41,$06          ; BE4E
        FCB    $83,$02                  ; BE52  end of loop B, 2 passes
        FCB    $00,$60                  ; BE54
        FCB    $84                      ; BE56  voice
        FDB    snd_voice_28             ; BE57
        FCB    $85,$D2                  ; BE59  level
        FCB    $86,$00                  ; BE5B  transpose +0
        FCB    $00,$60                  ; BE5D
        FCB    $81                      ; BE5F  loop B start
        FCB    $33,$06,$2C,$06,$31,$06,$33,$06,$31,$06,$33,$06,$2C,$06,$31,$06 ; BE60
        FCB    $33,$06,$2C,$06,$31,$06,$33,$06,$31,$06,$33,$06,$2C,$06,$31,$06 ; BE70
        FCB    $36,$06,$2E,$06,$33,$06,$35,$06,$33,$06,$35,$06,$2E,$06,$33,$06 ; BE80
        FCB    $35,$06,$2E,$06,$33,$06,$35,$06,$2E,$06,$33,$06,$35,$06,$33,$06 ; BE90
        FCB    $36,$06,$30,$06,$35,$06,$36,$06,$35,$06,$36,$06,$30,$06,$35,$06 ; BEA0
        FCB    $36,$06,$30,$06,$35,$06,$36,$06,$30,$06,$35,$06,$36,$06,$35,$06 ; BEB0
        FCB    $36,$06,$2E,$06,$33,$06,$35,$06,$33,$06,$35,$06,$2E,$06,$33,$06 ; BEC0
        FCB    $35,$06,$2E,$06,$33,$06,$35,$06,$33,$06,$35,$06,$2E,$06,$33,$06 ; BED0
        FCB    $83,$02                  ; BEE0  end of loop B, 2 passes
        FCB    $00,$60                  ; BEE2
        FCB    $84                      ; BEE4  voice
        FDB    snd_voice_01             ; BEE5
        FCB    $85,$DC                  ; BEE7  level
        FCB    $86,$00                  ; BEE9  transpose +0
        FCB    $00,$60,$00,$60,$00,$60  ; BEEB
        FCB    $82,$00                  ; BEF1  end of loop A, 256 passes
        FCB    $87                      ; BEF3  end of track
snd_song_0A_ch2
        FCB    $86,$00                  ; BEF4  transpose +0
        FCB    $85,$D2                  ; BEF6  level
        FCB    $88,$E6                  ; BEF8  gate time
        FCB    $00,$60,$27,$C0,$33,$60  ; BEFA
        FCB    $85,$DC                  ; BF00  level
        FCB    $80                      ; BF02  loop A start
        FCB    $35,$48,$33,$0C,$30,$60,$2C,$0C,$30,$0C,$2E,$3C,$2C,$0C,$29,$6C ; BF03
        FCB    $35,$48,$38,$0C,$35,$60,$35,$0C,$38,$0C,$37,$0C,$36,$30,$3A,$0C ; BF13
        FCB    $35,$6C,$00,$60,$00,$60,$00,$18,$3A,$18,$00,$30,$00,$0C,$3A,$0C ; BF23
        FCB    $00,$18,$00,$30,$00,$18,$3A,$18,$00,$0C,$3D,$0C,$3A,$0C,$00,$0C ; BF33
        FCB    $00,$0C,$3A,$0C,$00,$18,$00,$30,$00,$18,$3A,$18,$00,$0C,$3D,$0C ; BF43
        FCB    $3A,$0C,$00,$0C,$00,$0C,$3A,$0C,$00,$18 ; BF53
        FCB    $85,$BE                  ; BF5D  level
        FCB    $00,$30                  ; BF5F
        FCB    $81                      ; BF61  loop B start
        FCB    $3A,$48,$3D,$18,$3A,$48,$3F,$0C,$3D,$0C,$3A,$48,$00,$06,$3D,$12 ; BF62
        FCB    $3A,$18,$00,$06,$41,$06,$00,$0C,$3F,$06,$00,$0C,$3D,$06,$00,$0C ; BF72
        FCB    $38,$06,$3A,$06          ; BF82
        FCB    $83,$02                  ; BF86  end of loop B, 2 passes
        FCB    $00,$60,$00,$60          ; BF88
        FCB    $84                      ; BF8C  voice
        FDB    snd_voice_28             ; BF8D
        FCB    $85,$C8                  ; BF8F  level
        FCB    $86,$00                  ; BF91  transpose +0
        FCB    $81                      ; BF93  loop B start
        FCB    $3D,$06,$3F,$06,$44,$06,$3F,$06,$3D,$06,$3F,$06,$3D,$06,$3F,$06 ; BF94
        FCB    $44,$06,$3F,$06,$3D,$06,$3F,$06,$3D,$06,$3F,$06,$44,$06,$3F,$06 ; BFA4
        FCB    $3F,$06,$41,$06,$46,$06,$41,$06,$3F,$06,$41,$06,$3F,$06,$41,$06 ; BFB4
        FCB    $46,$06,$41,$06,$3F,$06,$41,$06,$3F,$06,$41,$06,$46,$06,$41,$06 ; BFC4
        FCB    $41,$06,$42,$06,$48,$06,$42,$06,$41,$06,$42,$06,$41,$06,$42,$06 ; BFD4
        FCB    $48,$06,$42,$06,$41,$06,$42,$06,$41,$06,$42,$06,$48,$06,$42,$06 ; BFE4
        FCB    $3F,$06,$41,$06,$46,$06,$41,$06,$3F,$06,$41,$06,$3F,$06,$41,$06 ; BFF4
        FCB    $46,$06,$41,$06,$3F,$06,$41,$06,$3F,$06,$41,$06,$46,$06,$41,$06 ; C004
        FCB    $83,$02                  ; C014  end of loop B, 2 passes
        FCB    $00,$60,$00,$60          ; C016
        FCB    $84                      ; C01A  voice
        FDB    snd_voice_01             ; C01B
        FCB    $85,$DC                  ; C01D  level
        FCB    $86,$00                  ; C01F  transpose +0
        FCB    $00,$60,$00,$60          ; C021
        FCB    $82,$00                  ; C025  end of loop A, 256 passes
        FCB    $87                      ; C027  end of track
snd_song_0A_ch3
        FCB    $86,$00                  ; C028  transpose +0
        FCB    $85,$D2                  ; C02A  level
        FCB    $88,$E6                  ; C02C  gate time
        FCB    $00,$60,$00,$30,$2A,$E4  ; C02E
        FCB    $84                      ; C034  voice
        FDB    snd_voice_24             ; C035
        FCB    $85,$D2                  ; C037  level
        FCB    $00,$0C                  ; C039
        FCB    $80                      ; C03B  loop A start
        FCB    $00,$48,$00,$0C,$46,$54,$44,$0C,$41,$60,$46,$54,$44,$0C,$41,$60 ; C03C
        FCB    $46,$54,$44,$0C,$41,$24,$42,$30,$44,$0C,$46,$6C,$00,$60,$00,$60 ; C04C
        FCB    $00,$60,$00,$60,$00,$60,$00,$60,$00,$60,$00,$60 ; C05C
        FCB    $81                      ; C068  loop B start
        FCB    $00,$60                  ; C069
        FCB    $83,$04                  ; C06B  end of loop B, 4 passes
        FCB    $46,$C0,$46,$C0          ; C06D
        FCB    $81                      ; C071  loop B start
        FCB    $00,$60                  ; C072
        FCB    $83,$02                  ; C074  end of loop B, 2 passes
        FCB    $81                      ; C076  loop B start
        FCB    $00,$60,$00,$60,$00,$60,$00,$60 ; C077
        FCB    $83,$02                  ; C07F  end of loop B, 2 passes
        FCB    $84                      ; C081  voice
        FDB    snd_voice_12             ; C082
        FCB    $85,$E6                  ; C084  level
        FCB    $86,$F4                  ; C086  transpose -12
        FCB    $36,$90,$3D,$90,$41,$60  ; C088
        FCB    $84                      ; C08E  voice
        FDB    snd_voice_24             ; C08F
        FCB    $85,$D2                  ; C091  level
        FCB    $86,$00                  ; C093  transpose +0
        FCB    $82,$00                  ; C095  end of loop A, 256 passes
        FCB    $87                      ; C097  end of track
snd_song_0A_ch4
        FCB    $86,$00                  ; C098  transpose +0
        FCB    $85,$D2                  ; C09A  level
        FCB    $00,$60,$00,$60,$2D,$C0  ; C09C
        FCB    $84                      ; C0A2  voice
        FDB    snd_voice_14             ; C0A3
        FCB    $85,$F0                  ; C0A5  level
        FCB    $86,$00                  ; C0A7  transpose +0
        FCB    $80                      ; C0A9  loop A start
        FCB    $22,$0C,$22,$0C,$22,$0C,$1D,$0C,$20,$0C,$20,$0C,$00,$0C,$1D,$0C ; C0AA
        FCB    $22,$0C,$22,$0C,$22,$0C,$1D,$0C,$20,$0C,$20,$0C,$1D,$0C,$20,$0C ; C0BA
        FCB    $22,$0C,$22,$0C,$22,$0C,$2E,$0C,$25,$0C,$20,$0C,$20,$0C,$22,$18 ; C0CA
        FCB    $22,$0C,$22,$0C,$1D,$0C,$20,$0C,$20,$0C,$00,$0C,$21,$0C,$22,$0C ; C0DA
        FCB    $22,$0C,$22,$0C,$1D,$0C,$20,$0C,$20,$0C,$00,$0C,$1D,$0C,$22,$0C ; C0EA
        FCB    $22,$0C,$22,$0C,$1D,$0C,$20,$0C,$20,$0C,$1D,$0C,$20,$0C,$22,$0C ; C0FA
        FCB    $22,$0C,$22,$0C,$2E,$0C,$25,$0C,$20,$0C,$20,$0C,$22,$18,$22,$0C ; C10A
        FCB    $22,$0C,$1D,$0C,$20,$0C,$20,$0C,$00,$0C,$21,$0C,$22,$0C,$22,$0C ; C11A
        FCB    $22,$0C,$1D,$0C,$20,$0C,$20,$0C,$00,$0C,$1D,$0C,$22,$0C,$22,$0C ; C12A
        FCB    $22,$0C,$1D,$0C,$20,$0C,$20,$0C,$1D,$0C,$20,$0C,$22,$0C,$22,$0C ; C13A
        FCB    $22,$0C,$2E,$0C,$25,$0C,$20,$0C,$20,$0C,$22,$18,$22,$0C,$22,$0C ; C14A
        FCB    $1D,$0C,$20,$0C,$20,$0C,$00,$0C,$21,$0C,$22,$0C,$22,$0C,$22,$0C ; C15A
        FCB    $1D,$0C,$20,$0C,$20,$0C,$00,$0C,$1D,$0C,$22,$0C,$22,$0C,$22,$0C ; C16A
        FCB    $1D,$0C,$20,$0C,$20,$0C,$1D,$0C,$20,$0C,$22,$0C,$22,$0C,$22,$0C ; C17A
        FCB    $2E,$0C,$25,$0C,$20,$0C,$20,$0C,$22,$18,$22,$0C,$22,$0C,$1D,$0C ; C18A
        FCB    $20,$0C,$20,$0C,$00,$0C,$21,$0C ; C19A
        FCB    $81                      ; C1A2  loop B start
        FCB    $20,$06,$22,$06,$22,$06,$22,$06,$22,$06,$22,$06,$22,$06,$22,$06 ; C1A3
        FCB    $22,$06,$22,$06,$22,$06,$22,$06,$25,$18,$20,$06,$22,$06,$22,$06 ; C1B3
        FCB    $22,$06,$22,$06,$22,$06,$22,$06,$22,$06,$22,$06,$22,$06,$22,$06 ; C1C3
        FCB    $22,$06,$27,$0C,$25,$0C,$20,$06,$22,$06,$22,$06,$22,$06,$22,$06 ; C1D3
        FCB    $22,$06,$22,$06,$22,$06,$22,$06,$22,$06,$22,$06,$22,$06,$22,$06 ; C1E3
        FCB    $25,$12,$20,$06,$22,$06,$22,$06,$22,$06,$22,$06,$29,$06,$22,$06 ; C1F3
        FCB    $22,$06,$27,$06,$22,$06,$22,$06,$25,$06,$22,$06,$22,$06,$20,$06 ; C203
        FCB    $22,$06                  ; C213
        FCB    $83,$02                  ; C215  end of loop B, 2 passes
        FCB    $00,$60,$00,$48,$27,$06,$25,$06,$24,$06,$3B,$06 ; C217
        FCB    $81                      ; C223  loop B start
        FCB    $22,$06,$22,$06,$22,$06,$22,$06,$00,$06,$20,$06,$20,$06,$20,$06 ; C224
        FCB    $22,$12,$22,$06,$00,$06,$20,$06,$00,$06,$20,$06,$22,$06,$22,$06 ; C234
        FCB    $22,$06,$22,$06,$00,$06,$20,$06,$20,$06,$00,$06,$22,$06,$00,$06 ; C244
        FCB    $22,$06,$22,$06,$00,$06,$20,$06,$20,$06,$20,$06,$24,$06,$24,$06 ; C254
        FCB    $00,$06,$24,$06,$24,$06,$00,$06,$24,$06,$24,$06,$00,$06,$24,$06 ; C264
        FCB    $24,$06,$00,$06,$24,$06,$24,$06,$00,$06,$24,$06,$00,$06,$22,$06 ; C274
        FCB    $22,$06,$22,$06,$22,$06,$22,$06,$00,$06,$00,$06,$00,$06,$00,$06 ; C284
        FCB    $22,$06,$22,$06,$20,$06,$20,$06,$20,$06,$20,$06 ; C294
        FCB    $83,$02                  ; C2A0  end of loop B, 2 passes
        FCB    $00,$60,$00,$60,$00,$60,$00,$60 ; C2A2
        FCB    $82,$00                  ; C2AA  end of loop A, 256 passes
        FCB    $87                      ; C2AC  end of track
snd_song_0A_ch5
        FCB    $86,$00                  ; C2AD  transpose +0
        FCB    $85,$C8                  ; C2AF  level
        FCB    $80                      ; C2B1  loop A start
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$0C,$3D,$06,$3D,$06,$3D,$06 ; C2B2
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$0C,$3D,$06,$3D,$06 ; C2C2
        FCB    $82,$00                  ; C2CE  end of loop A, 256 passes
        FCB    $87                      ; C2D0  end of track
snd_song_0A_ch6
        FCB    $86,$00                  ; C2D1  transpose +0
        FCB    $85,$96                  ; C2D3  level
        FCB    $00,$60,$00,$60,$00,$60,$00,$60 ; C2D5
        FCB    $80                      ; C2DD  loop A start
        FCB    $81                      ; C2DE  loop B start
        FCB    $31,$18,$31,$18,$31,$18,$31,$18 ; C2DF
        FCB    $83,$0F                  ; C2E7  end of loop B, 15 passes
        FCB    $31,$18,$31,$18,$31,$18  ; C2E9
        FCB    $85,$DC                  ; C2EF  level
        FCB    $31,$06,$31,$06,$00,$06,$31,$06 ; C2F1
        FCB    $81                      ; C2F9  loop B start
        FCB    $31,$18,$31,$18,$31,$18,$31,$18 ; C2FA
        FCB    $83,$08                  ; C302  end of loop B, 8 passes
        FCB    $00,$60,$00,$60          ; C304
        FCB    $84                      ; C308  voice
        FDB    snd_voice_38             ; C309
        FCB    $85,$E6                  ; C30B  level
        FCB    $81                      ; C30D  loop B start
        FCB    $3D,$18,$3D,$18,$3D,$18,$3D,$18 ; C30E
        FCB    $83,$08                  ; C316  end of loop B, 8 passes
        FCB    $84                      ; C318  voice
        FDB    snd_voice_40             ; C319
        FCB    $85,$A0                  ; C31B  level
        FCB    $31,$18,$31,$18,$31,$18,$31,$18,$31,$18,$31,$18,$31,$18,$31,$18 ; C31D
        FCB    $31,$18,$31,$18,$31,$18,$31,$18,$31,$18,$31,$18,$31,$18 ; C32D
        FCB    $85,$C8                  ; C33B  level
        FCB    $31,$06,$31,$06,$31,$06,$31,$06 ; C33D
        FCB    $85,$96                  ; C345  level
        FCB    $82,$00                  ; C347  end of loop A, 256 passes
        FCB    $87                      ; C349  end of track

* Command 0B: song, 7 tracks, 21 ms per tick, 1920 ticks = 40.4 s, then repeats. No direct use found in the main CPU.
snd_song_0B
        FCB    $07,$EB                  ; C34A  tracks, tempo
        FDB    snd_song_0B_ch0          ; C34C  channel 0
        FDB    snd_voice_22             ; C34E
        FDB    snd_song_0B_ch1          ; C350  channel 1
        FDB    snd_voice_13             ; C352
        FDB    snd_song_0B_ch2          ; C354  channel 2
        FDB    snd_voice_26             ; C356
        FDB    snd_song_0B_ch3          ; C358  channel 3
        FDB    snd_voice_26             ; C35A
        FDB    snd_song_0B_ch4          ; C35C  channel 4
        FDB    snd_voice_26             ; C35E
        FDB    snd_song_0B_ch5          ; C360  channel 5
        FDB    snd_voice_39             ; C362
        FDB    snd_song_0B_ch6          ; C364  channel 6
        FDB    snd_voice_41             ; C366
snd_song_0B_ch0
        FCB    $86,$00                  ; C368  transpose +0
        FCB    $85,$D2                  ; C36A  level
        FCB    $80                      ; C36C  loop A start
        FCB    $25,$06,$2A,$06,$2F,$06,$33,$06,$27,$06,$2C,$06,$31,$06,$35,$06 ; C36D
        FCB    $32,$0C,$33,$0C,$34,$0C,$36,$0C ; C37D
        FCB    $84                      ; C385  voice
        FDB    snd_voice_30             ; C386
        FCB    $85,$D2                  ; C388  level
        FCB    $00,$48,$2C,$06,$2E,$06,$31,$06,$33,$06,$35,$12,$38,$42,$3F,$0C ; C38A
        FCB    $3D,$12,$38,$30,$3A,$06,$3B,$06,$3A,$06,$38,$06,$36,$06,$35,$12 ; C39A
        FCB    $31,$36,$2E,$06,$31,$06,$00,$06,$35,$06,$33,$24,$34,$0C,$35,$0C ; C3AA
        FCB    $00,$0C,$2C,$06,$2E,$06,$31,$06,$33,$06,$35,$12,$38,$42,$3F,$0C ; C3BA
        FCB    $3D,$12,$38,$36,$3D,$06,$3F,$06,$00,$06,$3D,$06,$41,$12,$42,$06 ; C3CA
        FCB    $41,$06,$3F,$06,$3D,$06,$3C,$06,$3A,$06,$39,$06,$38,$06,$36,$06 ; C3DA
        FCB    $35,$06,$33,$06,$31,$06,$30,$06,$2C,$0C,$2E,$06,$30,$06,$31,$06 ; C3EA
        FCB    $33,$06,$35,$06,$36,$06,$38,$18,$3A,$18,$3C,$0C,$3A,$06,$3C,$0C ; C3FA
        FCB    $3A,$06,$00,$06,$3C,$06,$00,$06,$3A,$06,$00,$06,$3C,$06,$3C,$0C ; C40A
        FCB    $3A,$0C,$3D,$0C,$3C,$06,$3D,$0C,$3C,$06,$00,$06,$3D,$06,$00,$06 ; C41A
        FCB    $3C,$06,$00,$06,$3F,$06,$3F,$06,$3D,$06,$3C,$06,$3A,$06,$3C,$0C ; C42A
        FCB    $3A,$06,$3C,$0C,$3A,$06,$00,$06,$3C,$06,$00,$06,$3A,$06,$00,$06 ; C43A
        FCB    $3C,$06,$3C,$0C,$3A,$0C,$3D,$0C,$3C,$06,$3D,$0C,$3C,$06,$00,$06 ; C44A
        FCB    $3D,$06,$00,$06,$3C,$06,$00,$06,$41,$06,$41,$06,$3F,$06,$3D,$06 ; C45A
        FCB    $3F,$06,$41,$12,$3F,$06,$00,$18,$3D,$12,$3C,$06,$00,$0C,$38,$54 ; C46A
        FCB    $38,$06,$3A,$06,$3C,$06,$3D,$06,$41,$12,$3F,$06,$00,$18,$3D,$12 ; C47A
        FCB    $3C,$06,$00,$18,$41,$12,$3F,$06,$00,$18,$3D,$12,$3C,$06,$00,$18 ; C48A
        FCB    $00,$0C,$41,$06,$00,$06,$00,$06,$3F,$06,$00,$06,$00,$06,$3D,$06 ; C49A
        FCB    $00,$06,$00,$06,$3C,$06,$00,$06,$00,$06,$3D,$06,$00,$06,$00,$06 ; C4AA
        FCB    $3A,$06,$3C,$06,$3D,$06,$3E,$06,$3F,$06,$41,$06,$42,$06,$44,$30 ; C4BA
        FCB    $84                      ; C4CA  voice
        FDB    snd_voice_22             ; C4CB
        FCB    $85,$D2                  ; C4CD  level
        FCB    $82,$00                  ; C4CF  end of loop A, 256 passes
        FCB    $87                      ; C4D1  end of track
snd_song_0B_ch1
        FCB    $86,$00                  ; C4D2  transpose +0
        FCB    $85,$EB                  ; C4D4  level
        FCB    $80                      ; C4D6  loop A start
        FCB    $25,$18,$27,$18,$24,$0C,$25,$0C,$26,$0C,$28,$0C,$00,$60,$25,$0C ; C4D7
        FCB    $31,$0C,$25,$0C,$31,$0C,$25,$06,$25,$06,$25,$0C,$23,$0C,$22,$0C ; C4E7
        FCB    $20,$0C,$2C,$0C,$20,$0C,$2C,$0C,$20,$06,$20,$0C,$20,$06,$20,$0C ; C4F7
        FCB    $1F,$0C,$1E,$0C,$2A,$0C,$1E,$0C,$2A,$0C,$1E,$06,$1E,$06,$00,$06 ; C507
        FCB    $1E,$06,$22,$0C,$2E,$0C,$27,$12,$27,$06,$27,$0C,$22,$0C,$20,$0C ; C517
        FCB    $00,$0C,$00,$0C,$00,$0C,$25,$0C,$31,$0C,$25,$0C,$31,$0C,$25,$06 ; C527
        FCB    $25,$06,$25,$0C,$23,$0C,$22,$0C,$20,$0C,$2C,$0C,$20,$0C,$2C,$0C ; C537
        FCB    $20,$06,$20,$0C,$20,$06,$20,$0C,$1F,$0C,$1E,$0C,$2A,$0C,$1E,$0C ; C547
        FCB    $2A,$0C,$1E,$06,$1E,$06,$00,$06,$1E,$06,$1E,$0C,$1F,$0C,$20,$12 ; C557
        FCB    $2C,$06,$20,$0C,$2C,$0C,$20,$0C,$2C,$0C,$20,$0C,$2C,$0C,$19,$0C ; C567
        FCB    $25,$0C,$19,$0C,$25,$0C,$19,$0C,$25,$0C,$19,$0C,$25,$0C,$1B,$0C ; C577
        FCB    $27,$0C,$1B,$0C,$27,$0C,$1B,$0C,$27,$0C,$1B,$0C,$27,$0C,$1D,$0C ; C587
        FCB    $29,$0C,$1D,$0C,$29,$0C,$1D,$0C,$29,$0C,$1D,$0C,$29,$0C,$1E,$0C ; C597
        FCB    $2A,$0C,$1E,$0C,$2A,$0C,$1E,$0C,$2A,$0C,$1E,$0C,$2A,$0C,$1E,$12 ; C5A7
        FCB    $1D,$06,$00,$18,$27,$12,$29,$06,$00,$0C,$25,$18,$31,$0C,$27,$0C ; C5B7
        FCB    $33,$0C,$28,$0C,$34,$0C,$29,$0C,$35,$0C,$1E,$12,$1D,$06,$00,$18 ; C5C7
        FCB    $27,$12,$29,$06,$00,$18,$1E,$12,$1D,$06,$00,$18,$27,$12,$29,$06 ; C5D7
        FCB    $00,$18,$00,$0C,$2A,$06,$00,$06,$00,$06,$29,$06,$00,$06,$00,$06 ; C5E7
        FCB    $27,$06,$00,$06,$00,$06,$22,$06,$00,$06,$00,$06,$27,$06,$00,$06 ; C5F7
        FCB    $00,$06,$20,$06,$00,$06,$20,$06,$20,$06,$20,$06,$00,$06,$20,$06 ; C607
        FCB    $20,$30                  ; C617
        FCB    $82,$00                  ; C619  end of loop A, 256 passes
        FCB    $87                      ; C61B  end of track
snd_song_0B_ch2
        FCB    $86,$F4                  ; C61C  transpose -12
        FCB    $85,$D2                  ; C61E  level
        FCB    $88,$FA                  ; C620  gate time
        FCB    $80                      ; C622  loop A start
        FCB    $33,$18,$35,$18,$36,$0C,$37,$0C,$38,$0C,$3A,$0C,$00,$60,$38,$60 ; C623
        FCB    $36,$60,$35,$60,$36,$24,$36,$0C,$35,$0C,$00,$0C,$00,$18,$38,$60 ; C633
        FCB    $36,$60,$35,$60,$35,$30,$36,$18,$38,$18,$3C,$60,$3D,$60,$3C,$60 ; C643
        FCB    $3D,$60,$3D,$12,$3C,$06,$00,$18,$3A,$12,$3C,$06,$00,$0C,$3C,$6C ; C653
        FCB    $3D,$12,$3C,$06,$00,$18,$3A,$12,$3C,$06,$00,$18,$3D,$12,$3C,$06 ; C663
        FCB    $00,$18,$3A,$12,$3C,$06,$00,$18,$00,$0C,$3D,$06,$00,$06,$00,$06 ; C673
        FCB    $3C,$06,$00,$06,$00,$06,$3A,$06,$00,$06,$00,$06,$38,$06,$00,$06 ; C683
        FCB    $00,$06,$3A,$06,$00,$06,$00,$06,$38,$2A,$3D,$30 ; C693
        FCB    $82,$00                  ; C69F  end of loop A, 256 passes
        FCB    $87                      ; C6A1  end of track
snd_song_0B_ch3
        FCB    $86,$F4                  ; C6A2  transpose -12
        FCB    $85,$D2                  ; C6A4  level
        FCB    $88,$FA                  ; C6A6  gate time
        FCB    $80                      ; C6A8  loop A start
        FCB    $2F,$18,$31,$18,$32,$0C,$33,$0C,$34,$0C,$36,$0C,$00,$60,$35,$60 ; C6A9
        FCB    $33,$60,$31,$60,$31,$24,$31,$0C,$30,$0C,$00,$0C,$00,$18,$35,$60 ; C6B9
        FCB    $33,$60,$31,$60,$31,$30,$33,$18,$35,$18,$38,$60,$3A,$60,$38,$60 ; C6C9
        FCB    $3A,$60,$3A,$12,$38,$06,$00,$18,$36,$12,$38,$06,$00,$0C,$38,$6C ; C6D9
        FCB    $3A,$12,$38,$06,$00,$18,$36,$12,$38,$06,$00,$18,$3A,$12,$38,$06 ; C6E9
        FCB    $00,$18,$36,$12,$38,$06,$00,$18,$00,$0C,$3A,$06,$00,$06,$00,$06 ; C6F9
        FCB    $38,$06,$00,$06,$00,$06,$36,$06,$00,$06,$00,$06,$35,$06,$00,$06 ; C709
        FCB    $00,$06,$36,$06,$00,$06,$00,$06,$36,$2A,$3A,$30 ; C719
        FCB    $82,$00                  ; C725  end of loop A, 256 passes
        FCB    $87                      ; C727  end of track
snd_song_0B_ch4
        FCB    $86,$F4                  ; C728  transpose -12
        FCB    $85,$D2                  ; C72A  level
        FCB    $88,$FA                  ; C72C  gate time
        FCB    $80                      ; C72E  loop A start
        FCB    $2A,$18,$2C,$18,$2D,$0C,$2E,$0C,$2F,$0C,$31,$0C,$00,$60,$3C,$60 ; C72F
        FCB    $3B,$60,$3A,$60,$2D,$24,$2D,$0C,$2C,$0C,$00,$0C,$00,$18,$30,$60 ; C73F
        FCB    $2F,$60,$2E,$60,$2E,$30,$30,$18,$31,$18,$35,$60,$36,$60,$35,$60 ; C74F
        FCB    $36,$60,$35,$12,$33,$06,$00,$18,$31,$12,$33,$06,$00,$0C,$38,$6C ; C75F
        FCB    $35,$12,$33,$06,$00,$18,$31,$12,$33,$06,$00,$18,$35,$12,$33,$06 ; C76F
        FCB    $00,$18,$31,$12,$33,$06,$00,$18,$00,$0C,$35,$06,$00,$06,$00,$06 ; C77F
        FCB    $33,$06,$00,$06,$00,$06,$31,$06,$00,$06,$00,$06,$31,$06,$00,$06 ; C78F
        FCB    $00,$06,$31,$06,$00,$06,$00,$06,$31,$2A,$38,$30 ; C79F
        FCB    $82,$00                  ; C7AB  end of loop A, 256 passes
        FCB    $87                      ; C7AD  end of track
snd_song_0B_ch5
        FCB    $86,$00                  ; C7AE  transpose +0
        FCB    $85,$C8                  ; C7B0  level
        FCB    $80                      ; C7B2  loop A start
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C7B3
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$00,$06 ; C7C3
        FCB    $00,$60,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C7D3
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C7E3
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C7F3
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C803
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C813
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C823
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C833
        FCB    $00,$06,$00,$30,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C843
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C853
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C863
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C873
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C883
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C893
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C8A3
        FCB    $3D,$06,$00,$06,$00,$30,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C8B3
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C8C3
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C8D3
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C8E3
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C8F3
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C903
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C913
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C923
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C933
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C943
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C953
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C963
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C973
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C983
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C993
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C9A3
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C9B3
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C9C3
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C9D3
        FCB    $3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06,$3D,$06 ; C9E3
        FCB    $3D,$06,$3D,$06,$3D,$06  ; C9F3
        FCB    $82,$00                  ; C9F9  end of loop A, 256 passes
        FCB    $87                      ; C9FB  end of track
snd_song_0B_ch6
        FCB    $86,$00                  ; C9FC  transpose +0
        FCB    $85,$E6                  ; C9FE  level
        FCB    $80                      ; CA00  loop A start
        FCB    $22,$18                  ; CA01
        FCB    $84                      ; CA03  voice
        FDB    snd_voice_40             ; CA04
        FCB    $85,$D2                  ; CA06  level
        FCB    $31,$18                  ; CA08
        FCB    $84                      ; CA0A  voice
        FDB    snd_voice_41             ; CA0B
        FCB    $85,$E6                  ; CA0D  level
        FCB    $22,$18                  ; CA0F
        FCB    $84                      ; CA11  voice
        FDB    snd_voice_40             ; CA12
        FCB    $85,$D2                  ; CA14  level
        FCB    $31,$0C,$31,$0C          ; CA16
        FCB    $85,$E6                  ; CA1A  level
        FCB    $00,$0C,$31,$0C,$31,$0C,$00,$0C,$31,$06,$31,$06,$00,$06,$31,$06 ; CA1C
        FCB    $31,$0C,$31,$0C          ; CA2C
        FCB    $81                      ; CA30  loop B start
        FCB    $84                      ; CA31  voice
        FDB    snd_voice_41             ; CA32
        FCB    $85,$E6                  ; CA34  level
        FCB    $22,$18                  ; CA36
        FCB    $84                      ; CA38  voice
        FDB    snd_voice_40             ; CA39
        FCB    $85,$DC                  ; CA3B  level
        FCB    $31,$18                  ; CA3D
        FCB    $84                      ; CA3F  voice
        FDB    snd_voice_41             ; CA40
        FCB    $85,$E6                  ; CA42  level
        FCB    $22,$18                  ; CA44
        FCB    $84                      ; CA46  voice
        FDB    snd_voice_40             ; CA47
        FCB    $85,$DC                  ; CA49  level
        FCB    $31,$18                  ; CA4B
        FCB    $83,$03                  ; CA4D  end of loop B, 3 passes
        FCB    $84                      ; CA4F  voice
        FDB    snd_voice_41             ; CA50
        FCB    $85,$E6                  ; CA52  level
        FCB    $22,$18                  ; CA54
        FCB    $84                      ; CA56  voice
        FDB    snd_voice_40             ; CA57
        FCB    $85,$DC                  ; CA59  level
        FCB    $31,$0C,$31,$0C,$31,$0C,$00,$0C,$31,$06,$31,$06,$00,$06,$31,$06 ; CA5B
        FCB    $81                      ; CA6B  loop B start
        FCB    $84                      ; CA6C  voice
        FDB    snd_voice_41             ; CA6D
        FCB    $85,$E6                  ; CA6F  level
        FCB    $22,$18                  ; CA71
        FCB    $84                      ; CA73  voice
        FDB    snd_voice_40             ; CA74
        FCB    $85,$DC                  ; CA76  level
        FCB    $31,$18                  ; CA78
        FCB    $84                      ; CA7A  voice
        FDB    snd_voice_41             ; CA7B
        FCB    $85,$E6                  ; CA7D  level
        FCB    $22,$18                  ; CA7F
        FCB    $84                      ; CA81  voice
        FDB    snd_voice_40             ; CA82
        FCB    $85,$DC                  ; CA84  level
        FCB    $31,$18                  ; CA86
        FCB    $83,$03                  ; CA88  end of loop B, 3 passes
        FCB    $84                      ; CA8A  voice
        FDB    snd_voice_41             ; CA8B
        FCB    $85,$E6                  ; CA8D  level
        FCB    $22,$18                  ; CA8F
        FCB    $84                      ; CA91  voice
        FDB    snd_voice_40             ; CA92
        FCB    $85,$DC                  ; CA94  level
        FCB    $31,$18,$31,$06,$31,$06,$00,$06,$31,$06,$31,$06,$31,$06,$31,$06 ; CA96
        FCB    $31,$06                  ; CAA6
        FCB    $81                      ; CAA8  loop B start
        FCB    $84                      ; CAA9  voice
        FDB    snd_voice_41             ; CAAA
        FCB    $85,$E6                  ; CAAC  level
        FCB    $22,$18                  ; CAAE
        FCB    $84                      ; CAB0  voice
        FDB    snd_voice_40             ; CAB1
        FCB    $85,$DC                  ; CAB3  level
        FCB    $31,$18                  ; CAB5
        FCB    $84                      ; CAB7  voice
        FDB    snd_voice_41             ; CAB8
        FCB    $85,$E6                  ; CABA  level
        FCB    $22,$18                  ; CABC
        FCB    $84                      ; CABE  voice
        FDB    snd_voice_40             ; CABF
        FCB    $85,$DC                  ; CAC1  level
        FCB    $31,$18                  ; CAC3
        FCB    $83,$04                  ; CAC5  end of loop B, 4 passes
        FCB    $84                      ; CAC7  voice
        FDB    snd_voice_41             ; CAC8
        FCB    $85,$E6                  ; CACA  level
        FCB    $22,$12,$22,$06          ; CACC
        FCB    $84                      ; CAD0  voice
        FDB    snd_voice_40             ; CAD1
        FCB    $85,$DC                  ; CAD3  level
        FCB    $31,$18                  ; CAD5
        FCB    $84                      ; CAD7  voice
        FDB    snd_voice_41             ; CAD8
        FCB    $85,$E6                  ; CADA  level
        FCB    $22,$12,$22,$06          ; CADC
        FCB    $84                      ; CAE0  voice
        FDB    snd_voice_40             ; CAE1
        FCB    $85,$DC                  ; CAE3  level
        FCB    $31,$0C                  ; CAE5
        FCB    $84                      ; CAE7  voice
        FDB    snd_voice_41             ; CAE8
        FCB    $85,$E6                  ; CAEA  level
        FCB    $22,$0C,$00,$0C,$31,$0C,$31,$0C,$00,$0C,$31,$06,$31,$06,$00,$06 ; CAEC
        FCB    $31,$06,$31,$0C,$31,$0C  ; CAFC
        FCB    $84                      ; CB02  voice
        FDB    snd_voice_41             ; CB03
        FCB    $85,$E6                  ; CB05  level
        FCB    $22,$12,$22,$06          ; CB07
        FCB    $84                      ; CB0B  voice
        FDB    snd_voice_40             ; CB0C
        FCB    $85,$DC                  ; CB0E  level
        FCB    $31,$18                  ; CB10
        FCB    $84                      ; CB12  voice
        FDB    snd_voice_41             ; CB13
        FCB    $85,$E6                  ; CB15  level
        FCB    $22,$12,$22,$06          ; CB17
        FCB    $84                      ; CB1B  voice
        FDB    snd_voice_40             ; CB1C
        FCB    $85,$DC                  ; CB1E  level
        FCB    $31,$18                  ; CB20
        FCB    $84                      ; CB22  voice
        FDB    snd_voice_41             ; CB23
        FCB    $85,$E6                  ; CB25  level
        FCB    $22,$12,$22,$06          ; CB27
        FCB    $84                      ; CB2B  voice
        FDB    snd_voice_40             ; CB2C
        FCB    $85,$DC                  ; CB2E  level
        FCB    $31,$18                  ; CB30
        FCB    $84                      ; CB32  voice
        FDB    snd_voice_41             ; CB33
        FCB    $85,$E6                  ; CB35  level
        FCB    $22,$18                  ; CB37
        FCB    $84                      ; CB39  voice
        FDB    snd_voice_40             ; CB3A
        FCB    $85,$DC                  ; CB3C  level
        FCB    $31,$06,$31,$06,$31,$06,$31,$06,$00,$0C,$31,$06,$00,$06,$31,$06 ; CB3E
        FCB    $31,$06,$00,$06,$31,$06,$31,$06,$00,$06,$18,$06,$31,$06,$00,$06 ; CB4E
        FCB    $31,$06,$31,$06,$00,$06,$31,$06,$31,$06,$00,$06,$31,$06,$31,$06 ; CB5E
        FCB    $31,$06,$00,$06,$31,$06,$31,$0C,$31,$0C ; CB6E
        FCB    $85,$DC                  ; CB78  level
        FCB    $31,$06,$31,$06,$00,$06,$31,$06 ; CB7A
        FCB    $84                      ; CB82  voice
        FDB    snd_voice_41             ; CB83
        FCB    $85,$E6                  ; CB85  level
        FCB    $82,$00                  ; CB87  end of loop A, 256 passes
        FCB    $87                      ; CB89  end of track

* Command 0C: song, 5 tracks, 19 ms per tick, 192 ticks = 3.7 s, plays once. Sent by the main CPU: $8569.
snd_song_0C
        FCB    $05,$ED                  ; CB8A  tracks, tempo
        FDB    snd_song_0C_ch0          ; CB8C  channel 0
        FDB    snd_voice_01             ; CB8E
        FDB    snd_song_0C_ch1          ; CB90  channel 1
        FDB    snd_voice_01             ; CB92
        FDB    snd_song_0C_ch2          ; CB94  channel 2
        FDB    snd_voice_01             ; CB96
        FDB    snd_song_0C_ch3          ; CB98  channel 3
        FDB    snd_voice_01             ; CB9A
        FDB    snd_song_0C_ch4          ; CB9C  channel 4
        FDB    snd_voice_01             ; CB9E
snd_song_0C_ch0
        FCB    $86,$00                  ; CBA0  transpose +0
        FCB    $85,$D2                  ; CBA2  level
        FCB    $31,$08,$31,$08,$31,$08,$31,$08,$31,$08,$31,$08,$31,$08,$31,$08 ; CBA4
        FCB    $31,$08,$31,$08,$31,$08,$31,$08,$31,$60 ; CBB4
        FCB    $87                      ; CBBE  end of track
snd_song_0C_ch1
        FCB    $86,$00                  ; CBBF  transpose +0
        FCB    $85,$D2                  ; CBC1  level
        FCB    $00,$18,$36,$08,$36,$08,$36,$08,$36,$08,$36,$08,$36,$08,$36,$08 ; CBC3
        FCB    $36,$08,$36,$08,$36,$60  ; CBD3
        FCB    $87                      ; CBD9  end of track
snd_song_0C_ch2
        FCB    $86,$00                  ; CBDA  transpose +0
        FCB    $85,$D2                  ; CBDC  level
        FCB    $00,$30,$3B,$08,$3B,$08,$3B,$08,$3A,$08,$3A,$08,$3A,$08,$3A,$60 ; CBDE
        FCB    $87                      ; CBEE  end of track
snd_song_0C_ch3
        FCB    $86,$00                  ; CBEF  transpose +0
        FCB    $85,$DC                  ; CBF1  level
        FCB    $00,$60,$3D,$60          ; CBF3
        FCB    $87                      ; CBF7  end of track
snd_song_0C_ch4
        FCB    $86,$00                  ; CBF8  transpose +0
        FCB    $85,$B4                  ; CBFA  level
        FCB    $88,$FF                  ; CBFC  gate time
        FCB    $25,$60                  ; CBFE
        FCB    $88,$C8                  ; CC00  gate time
        FCB    $1E,$60                  ; CC02
        FCB    $87                      ; CC04  end of track

* Command 0D: song, 7 tracks, 16 ms per tick, 2400 ticks = 38.4 s, then repeats. Sent by the main CPU: mission 3, table $835E.
snd_song_0D
        FCB    $07,$F0                  ; CC05  tracks, tempo
        FDB    snd_song_0D_ch0          ; CC07  channel 0
        FDB    snd_voice_19             ; CC09
        FDB    snd_song_0D_ch1          ; CC0B  channel 1
        FDB    snd_voice_20             ; CC0D
        FDB    snd_song_0D_ch2          ; CC0F  channel 2
        FDB    snd_voice_31             ; CC11
        FDB    snd_song_0D_ch3          ; CC13  channel 3
        FDB    snd_voice_31             ; CC15
        FDB    snd_song_0D_ch4          ; CC17  channel 4
        FDB    snd_voice_14             ; CC19
        FDB    snd_song_0D_ch5          ; CC1B  channel 5
        FDB    snd_voice_39             ; CC1D
        FDB    snd_song_0D_ch6          ; CC1F  channel 6
        FDB    snd_voice_40             ; CC21
snd_song_0D_ch0
        FCB    $86,$0C                  ; CC23  transpose +12
        FCB    $85,$C8                  ; CC25  level
        FCB    $00,$0C,$35,$0C,$38,$0C,$39,$0C,$3A,$0C,$38,$0C,$35,$0C,$3C,$0C ; CC27
        FCB    $80                      ; CC37  loop A start
        FCB    $3A,$0C,$39,$0C,$3A,$0C,$3D,$0C,$3C,$0C,$3A,$0C,$38,$0C,$35,$0C ; CC38
        FCB    $3A,$0C,$39,$0C,$3A,$0C,$3C,$0C,$3D,$0C,$3F,$0C,$3D,$0C,$3C,$0C ; CC48
        FCB    $39,$0C,$3A,$0C,$34,$0C,$35,$0C,$30,$0C,$31,$0C,$2D,$0C,$2E,$0C ; CC58
        FCB    $28,$0C,$29,$0C,$2D,$0C,$2E,$0C,$30,$0C,$31,$0C,$34,$0C,$35,$0C ; CC68
        FCB    $3A,$0C,$39,$0C,$3A,$0C,$3D,$0C,$3C,$0C,$3A,$0C,$38,$0C,$35,$0C ; CC78
        FCB    $3A,$0C,$39,$0C,$3A,$0C,$3C,$0C,$3D,$0C,$3F,$0C,$3D,$0C,$3C,$0C ; CC88
        FCB    $39,$0C,$3A,$0C,$34,$0C,$35,$0C,$30,$0C,$31,$0C,$2D,$0C,$2E,$0C ; CC98
        FCB    $28,$0C,$29,$0C,$2D,$0C,$2E,$0C,$30,$0C,$31,$0C,$34,$0C,$35,$0C ; CCA8
        FCB    $3A,$0C,$36,$0C,$33,$0C,$3D,$0C,$3C,$0C,$3A,$0C,$36,$0C,$33,$0C ; CCB8
        FCB    $3A,$0C,$36,$0C,$33,$0C,$3D,$0C,$3C,$0C,$3A,$0C,$3C,$0C,$3D,$0C ; CCC8
        FCB    $3A,$0C,$35,$0C,$31,$0C,$3C,$0C,$3D,$0C,$3C,$0C,$3A,$0C,$35,$0C ; CCD8
        FCB    $3C,$0C,$3D,$0C,$3F,$0C,$3D,$0C,$3C,$0C,$3A,$0C,$39,$0C,$3A,$0C ; CCE8
        FCB    $3A,$0C,$36,$0C,$33,$0C,$3D,$0C,$3C,$0C,$3A,$0C,$36,$0C,$33,$0C ; CCF8
        FCB    $3A,$0C,$36,$0C,$33,$0C,$3D,$0C,$3C,$0C,$3A,$0C,$3C,$0C,$3D,$0C ; CD08
        FCB    $3D,$0C,$00,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3F,$18,$3D,$0C,$3C,$3C ; CD18
        FCB    $84                      ; CD28  voice
        FDB    snd_voice_35             ; CD29
        FCB    $85,$B4                  ; CD2B  level
        FCB    $86,$00                  ; CD2D  transpose +0
        FCB    $29,$0C,$2C,$0C,$2D,$0C,$2E,$0C,$29,$18,$22,$18,$25,$0C,$27,$0C ; CD2F
        FCB    $25,$0C,$2A,$0C,$2A,$0C,$00,$0C,$29,$18,$29,$0C,$2C,$0C,$2D,$0C ; CD3F
        FCB    $2E,$0C,$29,$18,$22,$18,$25,$0C,$27,$0C,$25,$0C,$2A,$0C,$2A,$0C ; CD4F
        FCB    $00,$0C,$29,$18,$29,$0C,$2C,$0C,$2D,$0C,$2E,$0C,$30,$0C,$31,$0C ; CD5F
        FCB    $34,$0C,$35,$0C,$39,$0C,$3A,$0C,$3C,$0C,$3D,$0C,$3F,$0C,$3C,$0C ; CD6F
        FCB    $3A,$0C,$39,$0C,$29,$0C,$39,$0C,$3C,$0C,$00,$0C,$2E,$0C,$00,$0C ; CD7F
        FCB    $3C,$0C,$00,$0C,$31,$0C,$00,$0C,$33,$0C,$34,$0C,$35,$0C,$38,$0C ; CD8F
        FCB    $39,$0C,$3A,$0C,$38,$0C,$35,$0C,$3C,$0C ; CD9F
        FCB    $84                      ; CDA9  voice
        FDB    snd_voice_19             ; CDAA
        FCB    $85,$C8                  ; CDAC  level
        FCB    $86,$0C                  ; CDAE  transpose +12
        FCB    $82,$00                  ; CDB0  end of loop A, 256 passes
        FCB    $87                      ; CDB2  end of track
snd_song_0D_ch1
        FCB    $86,$00                  ; CDB3  transpose +0
        FCB    $85,$BE                  ; CDB5  level
        FCB    $00,$60                  ; CDB7
        FCB    $80                      ; CDB9  loop A start
        FCB    $22,$0C,$29,$0C,$22,$0C,$29,$0C,$22,$0C,$29,$0C,$22,$0C,$29,$0C ; CDBA
        FCB    $22,$0C,$29,$0C,$22,$0C,$29,$0C,$22,$0C,$29,$0C,$22,$0C,$29,$0C ; CDCA
        FCB    $22,$0C,$29,$0C,$22,$0C,$29,$0C,$22,$0C,$29,$0C,$22,$0C,$29,$0C ; CDDA
        FCB    $22,$0C,$29,$0C,$22,$0C,$29,$0C,$22,$0C,$29,$0C,$22,$0C,$29,$0C ; CDEA
        FCB    $22,$0C,$29,$0C,$22,$0C,$29,$0C,$22,$0C,$29,$0C,$22,$0C,$29,$0C ; CDFA
        FCB    $22,$0C,$29,$0C,$22,$0C,$29,$0C,$22,$0C,$29,$0C,$22,$0C,$29,$0C ; CE0A
        FCB    $22,$0C,$22,$0C          ; CE1A
        FCB    $85,$C8                  ; CE1E  level
        FCB    $39,$0C,$3A,$0C,$34,$0C,$35,$0C,$30,$0C,$31,$0C,$2D,$0C,$2E,$0C ; CE20
        FCB    $30,$0C,$31,$0C,$34,$0C,$35,$0C,$39,$0C,$3A,$0C ; CE30
        FCB    $84                      ; CE3C  voice
        FDB    snd_voice_21             ; CE3D
        FCB    $85,$D2                  ; CE3F  level
        FCB    $86,$00                  ; CE41  transpose +0
        FCB    $36,$18,$33,$0C,$3A,$18,$3A,$0C,$36,$0C,$33,$0C,$36,$18,$33,$0C ; CE43
        FCB    $3A,$18,$3A,$0C,$3C,$0C,$3D,$0C,$41,$0C,$3D,$0C,$00,$0C,$3A,$24 ; CE53
        FCB    $41,$18,$44,$0C,$3D,$0C,$00,$0C,$3A,$24,$35,$18,$36,$18,$33,$0C ; CE63
        FCB    $3A,$18,$3A,$0C,$36,$0C,$33,$0C,$36,$18,$33,$0C,$3A,$18,$3A,$0C ; CE73
        FCB    $3C,$0C,$3D,$0C          ; CE83
        FCB    $84                      ; CE87  voice
        FDB    snd_voice_23             ; CE88
        FCB    $85,$D2                  ; CE8A  level
        FCB    $86,$00                  ; CE8C  transpose +0
        FCB    $00,$60,$00,$30,$00,$0C,$29,$0C,$2C,$0C,$2D,$0C,$2E,$0C,$29,$18 ; CE8E
        FCB    $22,$18,$25,$0C,$27,$0C,$25,$0C,$2A,$0C,$2A,$0C,$00,$0C,$29,$18 ; CE9E
        FCB    $29,$0C,$2C,$0C,$2D,$0C,$2E,$0C,$29,$18,$22,$18,$25,$0C,$27,$0C ; CEAE
        FCB    $25,$0C,$2A,$0C,$2A,$0C,$00,$0C,$29,$18,$29,$0C,$2C,$0C,$2D,$0C ; CEBE
        FCB    $2E,$0C,$30,$0C,$31,$0C,$34,$0C,$35,$0C,$39,$0C,$3A,$0C,$3C,$0C ; CECE
        FCB    $3D,$0C,$3F,$0C,$3C,$0C,$3A,$0C,$39,$0C,$29,$0C,$39,$0C,$3C,$0C ; CEDE
        FCB    $00,$0C,$2E,$0C,$00,$0C,$3C,$0C,$00,$0C,$31,$0C,$00,$0C,$33,$0C ; CEEE
        FCB    $34,$0C,$00,$0C,$00,$18  ; CEFE
        FCB    $84                      ; CF04  voice
        FDB    snd_voice_20             ; CF05
        FCB    $85,$BE                  ; CF07  level
        FCB    $00,$30                  ; CF09
        FCB    $82,$00                  ; CF0B  end of loop A, 256 passes
        FCB    $87                      ; CF0D  end of track
snd_song_0D_ch2
        FCB    $86,$00                  ; CF0E  transpose +0
        FCB    $85,$C8                  ; CF10  level
        FCB    $00,$60                  ; CF12
        FCB    $80                      ; CF14  loop A start
        FCB    $3A,$24,$3A,$0C,$00,$0C,$3A,$0C,$00,$18,$3A,$24,$3A,$0C,$00,$0C ; CF15
        FCB    $3A,$0C,$00,$0C,$3A,$0C,$3A,$60,$35,$60,$3A,$24,$3A,$0C,$00,$0C ; CF25
        FCB    $3A,$0C,$00,$18,$3A,$24,$3A,$0C,$00,$0C,$3A,$0C,$00,$0C,$3A,$0C ; CF35
        FCB    $3A,$60,$41,$60,$00,$60,$00,$60 ; CF45
        FCB    $84                      ; CF4D  voice
        FDB    snd_voice_29             ; CF4E
        FCB    $85,$BE                  ; CF50  level
        FCB    $86,$00                  ; CF52  transpose +0
        FCB    $00,$60,$00,$60,$00,$60,$00,$60 ; CF54
        FCB    $85,$D2                  ; CF5C  level
        FCB    $3A,$60,$39,$24,$39,$0C,$00,$30,$35,$60,$3A,$24,$39,$0C,$00,$30 ; CF5E
        FCB    $35,$60,$3A,$24,$39,$0C,$00,$30,$00,$60,$00,$60 ; CF6E
        FCB    $84                      ; CF7A  voice
        FDB    snd_voice_31             ; CF7B
        FCB    $85,$C8                  ; CF7D  level
        FCB    $2E,$0C,$3A,$0C,$2E,$0C,$3C,$0C,$2E,$0C,$3D,$0C,$2E,$0C,$3F,$0C ; CF7F
        FCB    $40,$0C,$41,$54          ; CF8F
        FCB    $82,$00                  ; CF93  end of loop A, 256 passes
        FCB    $87                      ; CF95  end of track
snd_song_0D_ch3
        FCB    $85,$C8                  ; CF96  level
        FCB    $86,$00                  ; CF98  transpose +0
        FCB    $00,$60                  ; CF9A
        FCB    $80                      ; CF9C  loop A start
        FCB    $35,$24,$35,$0C,$00,$0C,$35,$0C,$00,$18,$35,$24,$35,$0C,$00,$0C ; CF9D
        FCB    $35,$0C,$00,$0C,$35,$0C,$35,$60,$2E,$60,$35,$24,$35,$0C,$00,$0C ; CFAD
        FCB    $35,$0C,$00,$18,$35,$24,$35,$0C,$00,$0C,$35,$0C,$00,$0C,$35,$0C ; CFBD
        FCB    $35,$60,$2E,$60          ; CFCD
        FCB    $84                      ; CFD1  voice
        FDB    snd_voice_21             ; CFD2
        FCB    $85,$C8                  ; CFD4  level
        FCB    $86,$00                  ; CFD6  transpose +0
        FCB    $2A,$0C,$00,$0C,$2A,$0C,$2A,$0C,$00,$30,$2A,$0C,$00,$0C,$2A,$0C ; CFD8
        FCB    $2A,$0C,$00,$30,$29,$0C,$29,$0C,$00,$0C,$29,$0C,$00,$30,$29,$0C ; CFE8
        FCB    $00,$0C,$29,$0C,$29,$0C,$00,$30,$2A,$0C,$00,$0C,$2A,$0C,$2A,$0C ; CFF8
        FCB    $00,$30,$2A,$0C,$00,$0C,$2A,$0C,$2A,$0C,$00,$0C ; D008
        FCB    $84                      ; D014  voice
        FDB    snd_voice_29             ; D015
        FCB    $85,$C8                  ; D017  level
        FCB    $86,$00                  ; D019  transpose +0
        FCB    $00,$0C,$00,$0C,$00,$0C  ; D01B
        FCB    $85,$C8                  ; D021  level
        FCB    $34,$60,$33,$24,$33,$0C,$00,$30,$2E,$60,$34,$24,$33,$0C,$00,$30 ; D023
        FCB    $2E,$60,$34,$24,$33,$0C,$00,$30,$00,$60 ; D033
        FCB    $84                      ; D03D  voice
        FDB    snd_voice_31             ; D03E
        FCB    $85,$C8                  ; D040  level
        FCB    $86,$00                  ; D042  transpose +0
        FCB    $00,$60,$00,$60,$00,$60  ; D044
        FCB    $82,$00                  ; D04A  end of loop A, 256 passes
        FCB    $87                      ; D04C  end of track
snd_song_0D_ch4
        FCB    $86,$00                  ; D04D  transpose +0
        FCB    $85,$DC                  ; D04F  level
        FCB    $00,$0C,$29,$0C,$2C,$0C,$2D,$0C,$2E,$0C,$2C,$0C,$29,$0C,$25,$0C ; D051
        FCB    $80                      ; D061  loop A start
        FCB    $22,$0C,$22,$0C,$25,$0C,$24,$0C,$25,$0C,$29,$0C,$22,$0C,$21,$0C ; D062
        FCB    $22,$0C,$22,$0C,$25,$0C,$24,$0C,$25,$0C,$29,$0C,$1D,$0C,$21,$0C ; D072
        FCB    $22,$0C,$22,$0C,$21,$0C,$21,$0C,$20,$0C,$20,$0C,$21,$0C,$21,$0C ; D082
        FCB    $22,$0C,$22,$0C,$25,$0C,$24,$0C,$22,$0C,$1D,$0C,$20,$0C,$21,$0C ; D092
        FCB    $22,$0C,$22,$0C,$25,$0C,$24,$0C,$25,$0C,$29,$0C,$22,$0C,$21,$0C ; D0A2
        FCB    $22,$0C,$22,$0C,$25,$0C,$24,$0C,$25,$0C,$29,$0C,$1D,$0C,$21,$0C ; D0B2
        FCB    $22,$0C,$22,$0C,$21,$0C,$21,$0C,$20,$0C,$20,$0C,$21,$0C,$21,$0C ; D0C2
        FCB    $22,$0C,$22,$0C,$25,$0C,$24,$0C,$22,$0C,$1D,$0C,$20,$0C,$21,$0C ; D0D2
        FCB    $27,$0C,$00,$0C,$27,$0C,$27,$0C,$00,$0C,$2A,$0C,$2C,$0C,$2E,$0C ; D0E2
        FCB    $27,$0C,$00,$0C,$27,$0C,$27,$0C,$27,$0C,$27,$0C,$25,$0C,$24,$0C ; D0F2
        FCB    $22,$0C,$22,$0C,$00,$0C,$22,$0C,$22,$0C,$22,$0C,$25,$0C,$29,$0C ; D102
        FCB    $22,$0C,$00,$0C,$22,$0C,$22,$0C,$00,$0C,$25,$0C,$29,$0C,$28,$0C ; D112
        FCB    $27,$0C,$00,$0C,$27,$0C,$27,$0C,$00,$0C,$2A,$0C,$2C,$0C,$2E,$0C ; D122
        FCB    $27,$0C,$00,$0C,$27,$0C,$27,$0C,$27,$0C,$27,$0C,$25,$0C,$24,$0C ; D132
        FCB    $22,$0C,$22,$0C,$00,$0C,$22,$0C,$00,$0C,$27,$0C,$27,$0C,$27,$0C ; D142
        FCB    $29,$0C,$29,$0C,$29,$0C,$29,$0C,$00,$0C,$29,$0C,$2C,$0C,$2D,$0C ; D152
        FCB    $2E,$0C,$29,$18,$22,$18,$25,$0C,$27,$0C,$25,$0C,$2A,$0C,$2A,$0C ; D162
        FCB    $00,$0C,$29,$18,$29,$0C,$2C,$0C,$2D,$0C,$2E,$0C,$29,$18,$22,$18 ; D172
        FCB    $25,$0C,$27,$0C,$25,$0C,$2A,$0C,$2A,$0C,$00,$0C,$29,$18,$29,$0C ; D182
        FCB    $2C,$0C,$2D,$0C,$2E,$0C,$30,$0C,$31,$0C,$34,$0C,$35,$0C,$39,$0C ; D192
        FCB    $3A,$0C,$3C,$0C,$3D,$0C,$3F,$0C,$3C,$0C,$3A,$0C,$39,$0C,$29,$0C ; D1A2
        FCB    $39,$0C,$3C,$0C,$22,$0C,$00,$0C,$22,$0C,$00,$0C,$22,$0C,$00,$0C ; D1B2
        FCB    $22,$0C,$00,$0C,$1D,$0C,$29,$0C,$2C,$0C,$2D,$0C,$2E,$0C,$2C,$0C ; D1C2
        FCB    $29,$0C,$25,$0C          ; D1D2
        FCB    $82,$00                  ; D1D6  end of loop A, 256 passes
        FCB    $87                      ; D1D8  end of track
snd_song_0D_ch5
        FCB    $86,$00                  ; D1D9  transpose +0
        FCB    $85,$D2                  ; D1DB  level
        FCB    $00,$60                  ; D1DD
        FCB    $80                      ; D1DF  loop A start
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D1E0
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D1F0
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D200
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D210
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D220
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D230
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D240
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D250
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D260
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D270
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D280
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D290
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D2A0
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D2B0
        FCB    $00,$60,$00,$60,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D2C0
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D2D0
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D2E0
        FCB    $3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C,$3D,$0C ; D2F0
        FCB    $3D,$0C,$3D,$0C,$00,$60,$00,$0C,$3D,$0C,$00,$0C,$3D,$0C,$00,$0C ; D300
        FCB    $3D,$0C,$00,$0C,$3D,$0C,$00,$60 ; D310
        FCB    $82,$00                  ; D318  end of loop A, 256 passes
        FCB    $87                      ; D31A  end of track
snd_song_0D_ch6
        FCB    $86,$00                  ; D31B  transpose +0
        FCB    $85,$E6                  ; D31D  level
        FCB    $00,$30,$00,$18,$31,$18  ; D31F
        FCB    $80                      ; D325  loop A start
        FCB    $81                      ; D326  loop B start
        FCB    $84                      ; D327  voice
        FDB    snd_voice_41             ; D328
        FCB    $85,$E6                  ; D32A  level
        FCB    $22,$18                  ; D32C
        FCB    $84                      ; D32E  voice
        FDB    snd_voice_40             ; D32F
        FCB    $85,$C8                  ; D331  level
        FCB    $31,$18                  ; D333
        FCB    $84                      ; D335  voice
        FDB    snd_voice_41             ; D336
        FCB    $85,$E6                  ; D338  level
        FCB    $22,$18                  ; D33A
        FCB    $84                      ; D33C  voice
        FDB    snd_voice_40             ; D33D
        FCB    $85,$C8                  ; D33F  level
        FCB    $31,$18                  ; D341
        FCB    $83,$07                  ; D343  end of loop B, 7 passes
        FCB    $84                      ; D345  voice
        FDB    snd_voice_41             ; D346
        FCB    $85,$E6                  ; D348  level
        FCB    $22,$18                  ; D34A
        FCB    $84                      ; D34C  voice
        FDB    snd_voice_40             ; D34D
        FCB    $85,$C8                  ; D34F  level
        FCB    $31,$18                  ; D351
        FCB    $84                      ; D353  voice
        FDB    snd_voice_41             ; D354
        FCB    $85,$E6                  ; D356  level
        FCB    $22,$0C                  ; D358
        FCB    $84                      ; D35A  voice
        FDB    snd_voice_40             ; D35B
        FCB    $85,$C8                  ; D35D  level
        FCB    $31,$0C,$31,$0C,$31,$0C  ; D35F
        FCB    $81                      ; D365  loop B start
        FCB    $84                      ; D366  voice
        FDB    snd_voice_41             ; D367
        FCB    $85,$E6                  ; D369  level
        FCB    $22,$18                  ; D36B
        FCB    $84                      ; D36D  voice
        FDB    snd_voice_40             ; D36E
        FCB    $85,$C8                  ; D370  level
        FCB    $31,$0C                  ; D372
        FCB    $84                      ; D374  voice
        FDB    snd_voice_41             ; D375
        FCB    $85,$E6                  ; D377  level
        FCB    $22,$0C                  ; D379
        FCB    $84                      ; D37B  voice
        FDB    snd_voice_40             ; D37C
        FCB    $85,$C8                  ; D37E  level
        FCB    $00,$18,$31,$18          ; D380
        FCB    $83,$02                  ; D384  end of loop B, 2 passes
        FCB    $84                      ; D386  voice
        FDB    snd_voice_41             ; D387
        FCB    $85,$E6                  ; D389  level
        FCB    $22,$0C,$22,$0C          ; D38B
        FCB    $84                      ; D38F  voice
        FDB    snd_voice_40             ; D390
        FCB    $85,$C8                  ; D392  level
        FCB    $31,$0C                  ; D394
        FCB    $84                      ; D396  voice
        FDB    snd_voice_41             ; D397
        FCB    $85,$E6                  ; D399  level
        FCB    $22,$0C                  ; D39B
        FCB    $84                      ; D39D  voice
        FDB    snd_voice_40             ; D39E
        FCB    $85,$C8                  ; D3A0  level
        FCB    $00,$18,$31,$18          ; D3A2
        FCB    $81                      ; D3A6  loop B start
        FCB    $84                      ; D3A7  voice
        FDB    snd_voice_41             ; D3A8
        FCB    $85,$E6                  ; D3AA  level
        FCB    $22,$18                  ; D3AC
        FCB    $84                      ; D3AE  voice
        FDB    snd_voice_40             ; D3AF
        FCB    $85,$C8                  ; D3B1  level
        FCB    $31,$0C                  ; D3B3
        FCB    $84                      ; D3B5  voice
        FDB    snd_voice_41             ; D3B6
        FCB    $85,$E6                  ; D3B8  level
        FCB    $22,$0C                  ; D3BA
        FCB    $84                      ; D3BC  voice
        FDB    snd_voice_40             ; D3BD
        FCB    $85,$C8                  ; D3BF  level
        FCB    $00,$18,$31,$18          ; D3C1
        FCB    $83,$02                  ; D3C5  end of loop B, 2 passes
        FCB    $84                      ; D3C7  voice
        FDB    snd_voice_41             ; D3C8
        FCB    $85,$E6                  ; D3CA  level
        FCB    $22,$18                  ; D3CC
        FCB    $84                      ; D3CE  voice
        FDB    snd_voice_40             ; D3CF
        FCB    $85,$C8                  ; D3D1  level
        FCB    $31,$0C                  ; D3D3
        FCB    $84                      ; D3D5  voice
        FDB    snd_voice_41             ; D3D6
        FCB    $85,$E6                  ; D3D8  level
        FCB    $22,$0C                  ; D3DA
        FCB    $84                      ; D3DC  voice
        FDB    snd_voice_40             ; D3DD
        FCB    $85,$C8                  ; D3DF  level
        FCB    $00,$18,$31,$0C,$31,$0C,$31,$0C,$00,$0C,$31,$0C,$31,$0C,$00,$0C ; D3E1
        FCB    $31,$0C,$31,$0C,$31,$0C,$31,$0C,$31,$0C,$00,$0C,$31,$0C,$31,$0C ; D3F1
        FCB    $00,$0C,$31,$0C,$31,$0C  ; D401
        FCB    $84                      ; D407  voice
        FDB    snd_voice_41             ; D408
        FCB    $85,$E6                  ; D40A  level
        FCB    $22,$0C,$22,$0C          ; D40C
        FCB    $84                      ; D410  voice
        FDB    snd_voice_40             ; D411
        FCB    $85,$C8                  ; D413  level
        FCB    $31,$0C                  ; D415
        FCB    $84                      ; D417  voice
        FDB    snd_voice_41             ; D418
        FCB    $85,$E6                  ; D41A  level
        FCB    $22,$0C                  ; D41C
        FCB    $84                      ; D41E  voice
        FDB    snd_voice_40             ; D41F
        FCB    $85,$C8                  ; D421  level
        FCB    $00,$0C,$31,$0C,$31,$18  ; D423
        FCB    $84                      ; D429  voice
        FDB    snd_voice_41             ; D42A
        FCB    $85,$E6                  ; D42C  level
        FCB    $22,$0C,$22,$0C          ; D42E
        FCB    $84                      ; D432  voice
        FDB    snd_voice_40             ; D433
        FCB    $85,$C8                  ; D435  level
        FCB    $31,$0C                  ; D437
        FCB    $84                      ; D439  voice
        FDB    snd_voice_41             ; D43A
        FCB    $85,$E6                  ; D43C  level
        FCB    $22,$0C                  ; D43E
        FCB    $84                      ; D440  voice
        FDB    snd_voice_40             ; D441
        FCB    $85,$C8                  ; D443  level
        FCB    $00,$0C,$31,$0C,$31,$0C,$31,$0C ; D445
        FCB    $84                      ; D44D  voice
        FDB    snd_voice_41             ; D44E
        FCB    $85,$E6                  ; D450  level
        FCB    $22,$0C,$22,$0C          ; D452
        FCB    $84                      ; D456  voice
        FDB    snd_voice_40             ; D457
        FCB    $85,$C8                  ; D459  level
        FCB    $31,$0C                  ; D45B
        FCB    $84                      ; D45D  voice
        FDB    snd_voice_41             ; D45E
        FCB    $85,$E6                  ; D460  level
        FCB    $22,$0C                  ; D462
        FCB    $84                      ; D464  voice
        FDB    snd_voice_40             ; D465
        FCB    $85,$C8                  ; D467  level
        FCB    $00,$0C,$31,$0C,$00,$0C,$31,$0C ; D469
        FCB    $84                      ; D471  voice
        FDB    snd_voice_41             ; D472
        FCB    $85,$E6                  ; D474  level
        FCB    $22,$0C,$22,$0C          ; D476
        FCB    $84                      ; D47A  voice
        FDB    snd_voice_40             ; D47B
        FCB    $85,$C8                  ; D47D  level
        FCB    $31,$0C                  ; D47F
        FCB    $84                      ; D481  voice
        FDB    snd_voice_41             ; D482
        FCB    $85,$E6                  ; D484  level
        FCB    $22,$0C                  ; D486
        FCB    $84                      ; D488  voice
        FDB    snd_voice_40             ; D489
        FCB    $85,$C8                  ; D48B  level
        FCB    $00,$0C,$31,$06,$31,$06,$31,$0C,$31,$0C ; D48D
        FCB    $81                      ; D497  loop B start
        FCB    $31,$18,$00,$18,$00,$30  ; D498
        FCB    $83,$02                  ; D49E  end of loop B, 2 passes
        FCB    $84                      ; D4A0  voice
        FDB    snd_voice_41             ; D4A1
        FCB    $85,$E6                  ; D4A3  level
        FCB    $22,$0C                  ; D4A5
        FCB    $84                      ; D4A7  voice
        FDB    snd_voice_40             ; D4A8
        FCB    $85,$C8                  ; D4AA  level
        FCB    $31,$0C                  ; D4AC
        FCB    $84                      ; D4AE  voice
        FDB    snd_voice_41             ; D4AF
        FCB    $85,$E6                  ; D4B1  level
        FCB    $22,$0C                  ; D4B3
        FCB    $84                      ; D4B5  voice
        FDB    snd_voice_40             ; D4B6
        FCB    $85,$C8                  ; D4B8  level
        FCB    $31,$0C                  ; D4BA
        FCB    $84                      ; D4BC  voice
        FDB    snd_voice_41             ; D4BD
        FCB    $85,$E6                  ; D4BF  level
        FCB    $22,$0C                  ; D4C1
        FCB    $84                      ; D4C3  voice
        FDB    snd_voice_40             ; D4C4
        FCB    $85,$C8                  ; D4C6  level
        FCB    $31,$0C                  ; D4C8
        FCB    $84                      ; D4CA  voice
        FDB    snd_voice_41             ; D4CB
        FCB    $85,$E6                  ; D4CD  level
        FCB    $22,$0C                  ; D4CF
        FCB    $84                      ; D4D1  voice
        FDB    snd_voice_40             ; D4D2
        FCB    $85,$C8                  ; D4D4  level
        FCB    $31,$0C,$31,$18,$00,$18  ; D4D6
        FCB    $85,$E6                  ; D4DC  level
        FCB    $00,$18,$31,$18          ; D4DE
        FCB    $82,$00                  ; D4E2  end of loop A, 256 passes
        FCB    $87                      ; D4E4  end of track

* Command 0E: song, 6 tracks, 28 ms per tick, 1536 ticks = 43.1 s, then repeats. Sent by the main CPU: missions 0-2, table $86D0, sent at $85E5.
snd_song_0E
        FCB    $06,$E4                  ; D4E5  tracks, tempo
        FDB    snd_song_0E_ch0          ; D4E7  channel 0
        FDB    snd_voice_25             ; D4E9
        FDB    snd_song_0E_ch1          ; D4EB  channel 1
        FDB    snd_voice_25             ; D4ED
        FDB    snd_song_0E_ch2          ; D4EF  channel 2
        FDB    snd_voice_25             ; D4F1
        FDB    snd_song_0E_ch3          ; D4F3  channel 3
        FDB    snd_voice_15             ; D4F5
        FDB    snd_song_0E_ch4          ; D4F7  channel 4
        FDB    snd_voice_13             ; D4F9
        FDB    snd_song_0E_ch5          ; D4FB  channel 5
        FDB    snd_voice_41             ; D4FD
snd_song_0E_ch0
        FCB    $86,$00                  ; D4FF  transpose +0
        FCB    $85,$D2                  ; D501  level
        FCB    $89,$B4                  ; D503  velocity
        FCB    $88,$FF                  ; D505  gate time
        FCB    $80                      ; D507  loop A start
        FCB    $00,$48,$00,$06,$36,$12,$00,$48,$00,$06,$38,$12,$00,$48,$00,$06 ; D508
        FCB    $36,$12,$00,$48,$00,$06,$38,$12,$00,$48,$00,$06,$36,$12,$00,$48 ; D518
        FCB    $00,$06,$38,$12,$00,$48,$00,$06,$36,$12,$00,$48,$00,$06,$38,$12 ; D528
        FCB    $36,$48,$00,$06,$38,$12,$3A,$60,$38,$48,$00,$06,$35,$12,$36,$48 ; D538
        FCB    $36,$18,$36,$48,$38,$18,$3A,$48,$36,$0C,$3A,$0C,$3A,$60,$3A,$30 ; D548
        FCB    $3A,$06,$3F,$06,$3E,$06,$3F,$06,$40,$06,$41,$06,$42,$06,$43,$06 ; D558
        FCB    $82,$00                  ; D568  end of loop A, 256 passes
        FCB    $87                      ; D56A  end of track
snd_song_0E_ch1
        FCB    $86,$00                  ; D56B  transpose +0
        FCB    $85,$D2                  ; D56D  level
        FCB    $89,$B4                  ; D56F  velocity
        FCB    $88,$FF                  ; D571  gate time
        FCB    $80                      ; D573  loop A start
        FCB    $00,$48,$00,$06,$33,$12,$00,$48,$00,$06,$35,$12,$00,$48,$00,$06 ; D574
        FCB    $33,$12,$00,$48,$00,$06,$35,$12,$00,$48,$00,$06,$33,$12,$00,$48 ; D584
        FCB    $00,$06,$35,$12,$00,$48,$00,$06,$33,$12,$00,$48,$00,$06,$35,$12 ; D594
        FCB    $33,$48,$00,$06,$35,$12,$36,$60,$35,$48,$00,$06,$31,$12,$33,$48 ; D5A4
        FCB    $31,$18,$33,$48,$35,$18,$36,$60,$38,$60,$37,$60 ; D5B4
        FCB    $82,$00                  ; D5C0  end of loop A, 256 passes
        FCB    $87                      ; D5C2  end of track
snd_song_0E_ch2
        FCB    $86,$00                  ; D5C3  transpose +0
        FCB    $85,$D2                  ; D5C5  level
        FCB    $89,$B4                  ; D5C7  velocity
        FCB    $88,$FF                  ; D5C9  gate time
        FCB    $80                      ; D5CB  loop A start
        FCB    $00,$48,$00,$06,$2F,$12,$00,$48,$00,$06,$31,$12,$00,$48,$00,$06 ; D5CC
        FCB    $2F,$12,$00,$48,$00,$06,$31,$12,$00,$48,$00,$06,$2F,$12,$00,$48 ; D5DC
        FCB    $00,$06,$31,$12,$00,$48,$00,$06,$2F,$12,$00,$48,$00,$06,$31,$12 ; D5EC
        FCB    $2F,$48,$00,$06,$31,$12,$33,$60,$31,$48,$00,$06,$2C,$12,$2E,$48 ; D5FC
        FCB    $2E,$18,$3B,$48,$31,$18,$33,$60,$33,$60,$33,$60 ; D60C
        FCB    $82,$00                  ; D618  end of loop A, 256 passes
        FCB    $87                      ; D61A  end of track
snd_song_0E_ch3
        FCB    $86,$00                  ; D61B  transpose +0
        FCB    $85,$C8                  ; D61D  level
        FCB    $80                      ; D61F  loop A start
        FCB    $00,$60,$00,$60,$00,$60,$00,$60 ; D620
        FCB    $81                      ; D628  loop B start
        FCB    $3D,$06,$3B,$06,$3D,$06,$3F,$06,$38,$06,$3B,$06,$38,$06,$3D,$06 ; D629
        FCB    $3D,$06,$3C,$06,$38,$06,$36,$06,$3D,$06,$3B,$06,$3A,$06,$3F,$06 ; D639
        FCB    $83,$0C                  ; D649  end of loop B, 12 passes
        FCB    $82,$00                  ; D64B  end of loop A, 256 passes
        FCB    $87                      ; D64D  end of track
snd_song_0E_ch4
        FCB    $86,$00                  ; D64E  transpose +0
        FCB    $85,$F0                  ; D650  level
        FCB    $80                      ; D652  loop A start
        FCB    $20,$06,$00,$06,$20,$0C,$20,$06,$00,$06,$20,$0C,$20,$06,$00,$06 ; D653
        FCB    $20,$0C,$20,$06,$23,$0C,$22,$06,$20,$06,$00,$06,$20,$0C,$20,$06 ; D663
        FCB    $00,$06,$20,$0C,$20,$06,$00,$06,$20,$0C,$20,$06,$25,$0C,$23,$06 ; D673
        FCB    $20,$06,$00,$06,$20,$0C,$20,$06,$00,$06,$20,$0C,$20,$06,$00,$06 ; D683
        FCB    $20,$0C,$20,$06,$23,$0C,$22,$06,$20,$06,$00,$06,$20,$0C,$20,$06 ; D693
        FCB    $00,$06,$20,$0C,$20,$06,$00,$06,$20,$0C,$20,$06,$25,$0C,$23,$06 ; D6A3
        FCB    $20,$06,$00,$06,$20,$0C,$20,$06,$00,$06,$20,$0C,$20,$06,$00,$06 ; D6B3
        FCB    $20,$0C,$20,$06,$23,$0C,$22,$06,$20,$06,$00,$06,$20,$0C,$20,$06 ; D6C3
        FCB    $00,$06,$20,$0C,$20,$06,$00,$06,$20,$0C,$20,$06,$25,$0C,$23,$06 ; D6D3
        FCB    $20,$06,$00,$06,$20,$0C,$20,$06,$00,$06,$20,$0C,$20,$06,$00,$06 ; D6E3
        FCB    $20,$0C,$20,$06,$23,$0C,$22,$06,$20,$06,$00,$06,$20,$0C,$20,$06 ; D6F3
        FCB    $00,$06,$20,$0C,$20,$06,$00,$06,$20,$0C,$20,$06,$25,$0C,$24,$06 ; D703
        FCB    $23,$06,$00,$06,$23,$0C,$23,$06,$00,$06,$23,$0C,$23,$06,$00,$06 ; D713
        FCB    $23,$0C,$23,$06,$00,$06,$23,$0C,$23,$06,$00,$06,$23,$0C,$23,$06 ; D723
        FCB    $00,$06,$23,$0C,$23,$06,$00,$06,$23,$0C,$23,$06,$00,$06,$23,$0C ; D733
        FCB    $25,$06,$00,$06,$25,$0C,$25,$06,$00,$06,$25,$0C,$25,$06,$00,$06 ; D743
        FCB    $25,$0C,$25,$06,$00,$06,$25,$0C,$27,$06,$00,$06,$27,$0C,$27,$06 ; D753
        FCB    $00,$06,$27,$0C,$27,$06,$00,$06,$27,$0C,$25,$06,$00,$06,$25,$0C ; D763
        FCB    $23,$06,$00,$06,$23,$0C,$23,$06,$00,$06,$23,$0C,$23,$06,$00,$06 ; D773
        FCB    $23,$0C,$22,$06,$00,$06,$22,$0C,$20,$06,$00,$06,$20,$0C,$20,$06 ; D783
        FCB    $00,$06,$20,$0C,$20,$06,$00,$06,$20,$0C,$20,$06,$00,$06,$20,$0C ; D793
        FCB    $27,$06,$00,$06,$27,$0C,$27,$06,$00,$06,$27,$0C,$27,$06,$00,$06 ; D7A3
        FCB    $27,$0C,$27,$06,$00,$06,$27,$0C,$27,$06,$00,$06,$27,$0C,$27,$06 ; D7B3
        FCB    $00,$06,$27,$0C,$2E,$06,$00,$06,$2E,$0C,$21,$06,$00,$06,$21,$0C ; D7C3
        FCB    $82,$00                  ; D7D3  end of loop A, 256 passes
        FCB    $87                      ; D7D5  end of track
snd_song_0E_ch5
        FCB    $86,$00                  ; D7D6  transpose +0
        FCB    $85,$DC                  ; D7D8  level
        FCB    $80                      ; D7DA  loop A start
        FCB    $20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18 ; D7DB
        FCB    $20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18 ; D7EB
        FCB    $20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18 ; D7FB
        FCB    $20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18 ; D80B
        FCB    $20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18 ; D81B
        FCB    $20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18 ; D82B
        FCB    $20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18,$20,$18 ; D83B
        FCB    $20,$18,$20,$18,$20,$18,$20,$18 ; D84B
        FCB    $82,$00                  ; D853  end of loop A, 256 passes
        FCB    $87                      ; D855  end of track

* Command 0F: FM effect, 1 track, 23 ms per tick, 8 ticks = 0.2 s, plays once. Sent by the main CPU: b1:5CCA.
snd_fx_0F
        FCB    $81,$E9                  ; D856  tracks, tempo
        FDB    snd_fx_0F_ch7            ; D858  channel 7
        FDB    snd_voice_03             ; D85A
snd_fx_0F_ch7
        FCB    $86,$DA                  ; D85C  transpose -38
        FCB    $85,$FA                  ; D85E  level
        FCB    $46,$00                  ; D860
        FCB    $87                      ; D862  end of track

* Command 10: FM effect, 1 track, 23 ms per tick, 8 ticks = 0.2 s, plays once. Sent by the main CPU: b5:5CDD, b5:5D5A.
snd_fx_10
        FCB    $81,$E9                  ; D863  tracks, tempo
        FDB    snd_fx_10_ch7            ; D865  channel 7
        FDB    snd_voice_04             ; D867
snd_fx_10_ch7
        FCB    $86,$00                  ; D869  transpose +0
        FCB    $85,$FA                  ; D86B  level
        FCB    $46,$00                  ; D86D
        FCB    $87                      ; D86F  end of track

* Command 11: FM effect, 1 track, 22 ms per tick, 48 ticks = 1.1 s, plays once. Sent by the main CPU: b5:5EE4.
snd_fx_11
        FCB    $81,$EA                  ; D870  tracks, tempo
        FDB    snd_fx_11_ch7            ; D872  channel 7
        FDB    snd_voice_05             ; D874
snd_fx_11_ch7
        FCB    $86,$D0                  ; D876  transpose -48
        FCB    $85,$FA                  ; D878  level
        FCB    $46,$30                  ; D87A
        FCB    $87                      ; D87C  end of track

* Command 12: FM effect, 1 track, 22 ms per tick, 12 ticks = 0.3 s, plays once. Sent by the main CPU: b5:723F.
snd_fx_12
        FCB    $81,$EA                  ; D87D  tracks, tempo
        FDB    snd_fx_12_ch7            ; D87F  channel 7
        FDB    snd_voice_06             ; D881
snd_fx_12_ch7
        FCB    $86,$00                  ; D883  transpose +0
        FCB    $85,$FA                  ; D885  level
        FCB    $46,$0C                  ; D887
        FCB    $87                      ; D889  end of track

* FM voices, $25 bytes each. Operators always in the order M1, M2, C1, C2.
* +00 LFO: 0 = leave as is, else load +01 to +04: frequency, AM depth, PM depth (b7 set), waveform
* +05 transpose  +06 feedback and algorithm (register $20)  +07 key fraction  +08 LFO sensitivity PM/AM
* +09 detune 1 / multiple  +0D velocity curve 0-7  +11 loudest level 0-127  +15 key scale / attack rate
* +19 LFO AM enable / decay rate  +1D detune 2 / sustain rate  +21 sustain level (inverted) / release rate
* Voice 0: used by 07 09
snd_voice_00
        FCB    $01,$C8,$03,$9E,$02      ; D88A  LFO
        FCB    $00,$3A,$00,$21          ; D88F  transpose, algorithm, fraction, LFO sensitivity
        FCB    $41,$63,$41,$51          ; D893  detune, multiple
        FCB    $01,$01,$01,$01          ; D897  velocity curves
        FCB    $73,$66,$6E,$7F          ; D89B  levels
        FCB    $0D,$0F,$15,$52          ; D89F  attack
        FCB    $06,$08,$0E,$03          ; D8A3  decay
        FCB    $02,$00,$00,$00          ; D8A7  sustain rate
        FCB    $E8,$E8,$D8,$D8          ; D8AB  sustain level, release

* Voice 1: used by 0A 0C
snd_voice_01
        FCB    $01,$C8,$00,$A3,$02      ; D8AF  LFO
        FCB    $00,$3A,$28,$33          ; D8B4  transpose, algorithm, fraction, LFO sensitivity
        FCB    $71,$17,$41,$41          ; D8B8  detune, multiple
        FCB    $01,$01,$01,$01          ; D8BC  velocity curves
        FCB    $72,$60,$62,$7F          ; D8C0  levels
        FCB    $10,$10,$0F,$15          ; D8C4  attack
        FCB    $0E,$0E,$0E,$08          ; D8C8  decay
        FCB    $0A,$4A,$0A,$06          ; D8CC  sustain rate
        FCB    $E3,$0A,$E3,$FA          ; D8D0  sustain level, release

* Voice 2: used by 08 09
snd_voice_02
        FCB    $01,$CA,$03,$BC,$02      ; D8D4  LFO
        FCB    $00,$3A,$00,$30          ; D8D9  transpose, algorithm, fraction, LFO sensitivity
        FCB    $51,$55,$41,$51          ; D8DD  detune, multiple
        FCB    $03,$01,$01,$05          ; D8E1  velocity curves
        FCB    $6D,$71,$55,$7F          ; D8E5  levels
        FCB    $1C,$13,$1C,$0D          ; D8E9  attack
        FCB    $07,$09,$07,$04          ; D8ED  decay
        FCB    $00,$00,$00,$00          ; D8F1  sustain rate
        FCB    $E3,$C2,$E3,$F7          ; D8F5  sustain level, release

* Voice 3: used by 0F
snd_voice_03
        FCB    $00,$00,$00,$80,$00      ; D8F9  LFO
        FCB    $00,$3A,$00,$00          ; D8FE  transpose, algorithm, fraction, LFO sensitivity
        FCB    $60,$11,$22,$72          ; D902  detune, multiple
        FCB    $00,$00,$00,$00          ; D906  velocity curves
        FCB    $6E,$6F,$64,$7F          ; D90A  levels
        FCB    $1F,$1F,$1F,$1F          ; D90E  attack
        FCB    $00,$00,$00,$00          ; D912  decay
        FCB    $80,$40,$00,$00          ; D916  sustain rate
        FCB    $FE,$FE,$FE,$FE          ; D91A  sustain level, release

* Voice 4: used by 10
snd_voice_04
        FCB    $00,$00,$00,$80,$00      ; D91E  LFO
        FCB    $00,$3A,$00,$00          ; D923  transpose, algorithm, fraction, LFO sensitivity
        FCB    $60,$11,$2F,$72          ; D927  detune, multiple
        FCB    $00,$00,$00,$00          ; D92B  velocity curves
        FCB    $6E,$6F,$64,$7F          ; D92F  levels
        FCB    $1F,$1F,$1F,$1F          ; D933  attack
        FCB    $00,$00,$00,$00          ; D937  decay
        FCB    $80,$40,$00,$00          ; D93B  sustain rate
        FCB    $F9,$F9,$F9,$F9          ; D93F  sustain level, release

* Voice 5: used by 11
snd_voice_05
        FCB    $00,$00,$00,$80,$00      ; D943  LFO
        FCB    $00,$3A,$50,$00          ; D948  transpose, algorithm, fraction, LFO sensitivity
        FCB    $60,$15,$20,$70          ; D94C  detune, multiple
        FCB    $00,$00,$00,$00          ; D950  velocity curves
        FCB    $6A,$6A,$6A,$7F          ; D954  levels
        FCB    $1F,$1F,$1F,$1F          ; D958  attack
        FCB    $09,$09,$05,$0B          ; D95C  decay
        FCB    $80,$40,$00,$00          ; D960  sustain rate
        FCB    $07,$07,$07,$07          ; D964  sustain level, release

* Voice 6: used by 12
snd_voice_06
        FCB    $00,$00,$00,$80,$00      ; D968  LFO
        FCB    $00,$1A,$00,$00          ; D96D  transpose, algorithm, fraction, LFO sensitivity
        FCB    $4F,$6A,$45,$51          ; D971  detune, multiple
        FCB    $00,$00,$00,$00          ; D975  velocity curves
        FCB    $70,$5F,$68,$7F          ; D979  levels
        FCB    $1F,$1F,$1F,$1F          ; D97D  attack
        FCB    $06,$06,$06,$06          ; D981  decay
        FCB    $00,$00,$00,$00          ; D985  sustain rate
        FCB    $08,$08,$08,$08          ; D989  sustain level, release

* Voice 7: not used by any song
snd_voice_07
        FCB    $01,$C8,$03,$9E,$02      ; D98D  LFO
        FCB    $00,$1A,$00,$21          ; D992  transpose, algorithm, fraction, LFO sensitivity
        FCB    $41,$63,$41,$51          ; D996  detune, multiple
        FCB    $05,$05,$05,$04          ; D99A  velocity curves
        FCB    $70,$5F,$68,$7F          ; D99E  levels
        FCB    $0D,$0F,$15,$52          ; D9A2  attack
        FCB    $06,$08,$0E,$03          ; D9A6  decay
        FCB    $02,$00,$00,$00          ; D9AA  sustain rate
        FCB    $E8,$E8,$D8,$D8          ; D9AE  sustain level, release

* Voice 8: not used by any song
snd_voice_08
        FCB    $01,$C8,$03,$9E,$02      ; D9B2  LFO
        FCB    $00,$1A,$00,$21          ; D9B7  transpose, algorithm, fraction, LFO sensitivity
        FCB    $41,$63,$41,$51          ; D9BB  detune, multiple
        FCB    $05,$05,$05,$04          ; D9BF  velocity curves
        FCB    $70,$5F,$68,$7F          ; D9C3  levels
        FCB    $0D,$0F,$15,$52          ; D9C7  attack
        FCB    $06,$08,$0E,$03          ; D9CB  decay
        FCB    $02,$00,$00,$00          ; D9CF  sustain rate
        FCB    $E8,$E8,$D8,$D8          ; D9D3  sustain level, release

* Voice 9: not used by any song
snd_voice_09
        FCB    $01,$C8,$03,$9E,$02      ; D9D7  LFO
        FCB    $00,$1A,$00,$21          ; D9DC  transpose, algorithm, fraction, LFO sensitivity
        FCB    $41,$63,$41,$51          ; D9E0  detune, multiple
        FCB    $05,$05,$05,$04          ; D9E4  velocity curves
        FCB    $70,$5F,$68,$7F          ; D9E8  levels
        FCB    $0D,$0F,$15,$52          ; D9EC  attack
        FCB    $06,$08,$0E,$03          ; D9F0  decay
        FCB    $02,$00,$00,$00          ; D9F4  sustain rate
        FCB    $E8,$E8,$D8,$D8          ; D9F8  sustain level, release

* Voice 10: not used by any song
snd_voice_10
        FCB    $01,$C8,$03,$9E,$02      ; D9FC  LFO
        FCB    $00,$1A,$00,$21          ; DA01  transpose, algorithm, fraction, LFO sensitivity
        FCB    $41,$63,$41,$51          ; DA05  detune, multiple
        FCB    $05,$05,$05,$04          ; DA09  velocity curves
        FCB    $70,$5F,$68,$7F          ; DA0D  levels
        FCB    $0D,$0F,$15,$52          ; DA11  attack
        FCB    $06,$08,$0E,$03          ; DA15  decay
        FCB    $02,$00,$00,$00          ; DA19  sustain rate
        FCB    $E8,$E8,$D8,$D8          ; DA1D  sustain level, release

* Voice 11: not used by any song
snd_voice_11
        FCB    $01,$C8,$00,$9E,$00      ; DA21  LFO
        FCB    $00,$3C,$00,$33          ; DA26  transpose, algorithm, fraction, LFO sensitivity
        FCB    $41,$41,$4B,$41          ; DA2A  detune, multiple
        FCB    $04,$06,$04,$06          ; DA2E  velocity curves
        FCB    $6F,$7F,$65,$78          ; DA32  levels
        FCB    $10,$12,$1F,$5F          ; DA36  attack
        FCB    $06,$03,$0F,$0F          ; DA3A  decay
        FCB    $01,$06,$06,$04          ; DA3E  sustain rate
        FCB    $F3,$FC,$02,$02          ; DA42  sustain level, release

* Voice 12: used by 0A
snd_voice_12
        FCB    $02,$A2,$00,$FF,$01      ; DA46  LFO
        FCB    $00,$3E,$00,$70          ; DA4B  transpose, algorithm, fraction, LFO sensitivity
        FCB    $42,$42,$42,$41          ; DA4F  detune, multiple
        FCB    $00,$00,$07,$07          ; DA53  velocity curves
        FCB    $59,$78,$7A,$78          ; DA57  levels
        FCB    $04,$04,$04,$00          ; DA5B  attack
        FCB    $00,$00,$00,$00          ; DA5F  decay
        FCB    $02,$02,$02,$02          ; DA63  sustain rate
        FCB    $F2,$F2,$F2,$F0          ; DA67  sustain level, release

* Voice 13: used by 01 03 05 09 0B 0E
snd_voice_13
        FCB    $00,$00,$00,$80,$00      ; DA6B  LFO
        FCB    $00,$20,$00,$00          ; DA70  transpose, algorithm, fraction, LFO sensitivity
        FCB    $76,$75,$70,$71          ; DA74  detune, multiple
        FCB    $02,$02,$02,$02          ; DA78  velocity curves
        FCB    $6D,$4F,$73,$7F          ; DA7C  levels
        FCB    $1F,$1F,$1F,$1F          ; DA80  attack
        FCB    $07,$06,$09,$07          ; DA84  decay
        FCB    $07,$06,$06,$0D          ; DA88  sustain rate
        FCB    $D9,$E9,$E9,$09          ; DA8C  sustain level, release

* Voice 14: used by 07 0A 0D
snd_voice_14
        FCB    $00,$00,$00,$80,$00      ; DA90  LFO
        FCB    $00,$28,$00,$00          ; DA95  transpose, algorithm, fraction, LFO sensitivity
        FCB    $72,$71,$70,$71          ; DA99  detune, multiple
        FCB    $01,$01,$01,$01          ; DA9D  velocity curves
        FCB    $79,$5A,$70,$7F          ; DAA1  levels
        FCB    $1E,$18,$1C,$1C          ; DAA5  attack
        FCB    $0E,$0A,$04,$05          ; DAA9  decay
        FCB    $09,$08,$06,$07          ; DAAD  sustain rate
        FCB    $46,$46,$46,$47          ; DAB1  sustain level, release

* Voice 15: used by 0E
snd_voice_15
        FCB    $00,$00,$00,$80,$00      ; DAB5  LFO
        FCB    $40,$34,$00,$00          ; DABA  transpose, algorithm, fraction, LFO sensitivity
        FCB    $40,$4E,$40,$10          ; DABE  detune, multiple
        FCB    $00,$01,$00,$01          ; DAC2  velocity curves
        FCB    $7F,$71,$6C,$7F          ; DAC6  levels
        FCB    $1F,$1F,$1F,$1F          ; DACA  attack
        FCB    $01,$0D,$16,$14          ; DACE  decay
        FCB    $00,$0F,$07,$14          ; DAD2  sustain rate
        FCB    $D5,$0A,$98,$08          ; DAD6  sustain level, release

* Voice 16: used by 06
snd_voice_16
        FCB    $02,$CB,$00,$E4,$02      ; DADA  LFO
        FCB    $00,$2C,$00,$30          ; DADF  transpose, algorithm, fraction, LFO sensitivity
        FCB    $41,$52,$52,$56          ; DAE3  detune, multiple
        FCB    $00,$05,$05,$05          ; DAE7  velocity curves
        FCB    $75,$67,$67,$7F          ; DAEB  levels
        FCB    $1F,$4E,$0E,$4E          ; DAEF  attack
        FCB    $00,$08,$08,$08          ; DAF3  decay
        FCB    $00,$00,$00,$00          ; DAF7  sustain rate
        FCB    $F2,$D7,$E6,$E7          ; DAFB  sustain level, release

* Voice 17: used by 07
snd_voice_17
        FCB    $02,$CB,$00,$E4,$02      ; DAFF  LFO
        FCB    $0C,$3D,$00,$30          ; DB04  transpose, algorithm, fraction, LFO sensitivity
        FCB    $41,$52,$52,$52          ; DB08  detune, multiple
        FCB    $00,$07,$07,$07          ; DB0C  velocity curves
        FCB    $69,$7F,$7F,$7F          ; DB10  levels
        FCB    $0F,$4A,$4B,$4C          ; DB14  attack
        FCB    $00,$08,$08,$08          ; DB18  decay
        FCB    $00,$01,$00,$01          ; DB1C  sustain rate
        FCB    $F0,$D6,$E6,$E7          ; DB20  sustain level, release

* Voice 18: used by 03 09
snd_voice_18
        FCB    $02,$CB,$00,$E4,$02      ; DB24  LFO
        FCB    $F4,$3C,$00,$30          ; DB29  transpose, algorithm, fraction, LFO sensitivity
        FCB    $72,$14,$44,$44          ; DB2D  detune, multiple
        FCB    $00,$01,$01,$02          ; DB31  velocity curves
        FCB    $73,$7F,$7F,$7F          ; DB35  levels
        FCB    $0A,$4A,$4A,$4A          ; DB39  attack
        FCB    $00,$05,$08,$05          ; DB3D  decay
        FCB    $00,$01,$01,$01          ; DB41  sustain rate
        FCB    $F2,$D6,$D7,$D7          ; DB45  sustain level, release

* Voice 19: used by 0D
snd_voice_19
        FCB    $02,$CB,$03,$DA,$02      ; DB49  LFO
        FCB    $00,$34,$00,$31          ; DB4E  transpose, algorithm, fraction, LFO sensitivity
        FCB    $41,$41,$41,$41          ; DB52  detune, multiple
        FCB    $00,$07,$00,$07          ; DB56  velocity curves
        FCB    $73,$7F,$6E,$7F          ; DB5A  levels
        FCB    $14,$0F,$14,$0F          ; DB5E  attack
        FCB    $0D,$0A,$0D,$0A          ; DB62  decay
        FCB    $00,$00,$00,$00          ; DB66  sustain rate
        FCB    $E3,$C8,$E3,$B7          ; DB6A  sustain level, release

* Voice 20: used by 01 0D
snd_voice_20
        FCB    $02,$C9,$03,$DA,$02      ; DB6E  LFO
        FCB    $00,$34,$00,$31          ; DB73  transpose, algorithm, fraction, LFO sensitivity
        FCB    $41,$41,$41,$41          ; DB77  detune, multiple
        FCB    $00,$04,$00,$04          ; DB7B  velocity curves
        FCB    $73,$7F,$6E,$7F          ; DB7F  levels
        FCB    $14,$12,$14,$14          ; DB83  attack
        FCB    $0D,$0A,$0D,$0A          ; DB87  decay
        FCB    $00,$00,$00,$00          ; DB8B  sustain rate
        FCB    $E3,$C8,$E3,$D8          ; DB8F  sustain level, release

* Voice 21: used by 0D
snd_voice_21
        FCB    $02,$CB,$05,$5A,$02      ; DB93  LFO
        FCB    $00,$3D,$00,$22          ; DB98  transpose, algorithm, fraction, LFO sensitivity
        FCB    $41,$41,$41,$41          ; DB9C  detune, multiple
        FCB    $03,$07,$07,$07          ; DBA0  velocity curves
        FCB    $6B,$7F,$7F,$78          ; DBA4  levels
        FCB    $4D,$12,$14,$55          ; DBA8  attack
        FCB    $07,$08,$0E,$03          ; DBAC  decay
        FCB    $00,$00,$00,$00          ; DBB0  sustain rate
        FCB    $E4,$E8,$E8,$EA          ; DBB4  sustain level, release

* Voice 22: used by 0B
snd_voice_22
        FCB    $02,$CB,$08,$78,$02      ; DBB8  LFO
        FCB    $18,$3E,$00,$41          ; DBBD  transpose, algorithm, fraction, LFO sensitivity
        FCB    $41,$41,$41,$41          ; DBC1  detune, multiple
        FCB    $03,$07,$07,$07          ; DBC5  velocity curves
        FCB    $64,$50,$7F,$7F          ; DBC9  levels
        FCB    $1F,$10,$4C,$4C          ; DBCD  attack
        FCB    $07,$07,$02,$02          ; DBD1  decay
        FCB    $01,$01,$01,$01          ; DBD5  sustain rate
        FCB    $A8,$A8,$D8,$D8          ; DBD9  sustain level, release

* Voice 23: used by 0D
snd_voice_23
        FCB    $02,$CB,$0A,$FF,$02      ; DBDD  LFO
        FCB    $00,$04,$00,$31          ; DBE2  transpose, algorithm, fraction, LFO sensitivity
        FCB    $43,$42,$43,$41          ; DBE6  detune, multiple
        FCB    $00,$07,$00,$07          ; DBEA  velocity curves
        FCB    $66,$7F,$64,$7F          ; DBEE  levels
        FCB    $1F,$0C,$1F,$0C          ; DBF2  attack
        FCB    $08,$00,$08,$00          ; DBF6  decay
        FCB    $01,$01,$01,$01          ; DBFA  sustain rate
        FCB    $E3,$F7,$E3,$F7          ; DBFE  sustain level, release

* Voice 24: used by 01 09 0A
snd_voice_24
        FCB    $02,$C8,$03,$D0,$02      ; DC02  LFO
        FCB    $00,$3A,$00,$21          ; DC07  transpose, algorithm, fraction, LFO sensitivity
        FCB    $41,$41,$41,$42          ; DC0B  detune, multiple
        FCB    $00,$00,$00,$04          ; DC0F  velocity curves
        FCB    $76,$64,$6E,$7F          ; DC13  levels
        FCB    $0D,$07,$07,$52          ; DC17  attack
        FCB    $09,$00,$00,$03          ; DC1B  decay
        FCB    $01,$02,$02,$00          ; DC1F  sustain rate
        FCB    $A2,$F2,$F2,$D8          ; DC23  sustain level, release

* Voice 25: used by 05 07 0E
snd_voice_25
        FCB    $00,$00,$00,$80,$00      ; DC27  LFO
        FCB    $00,$3C,$28,$00          ; DC2C  transpose, algorithm, fraction, LFO sensitivity
        FCB    $11,$72,$5F,$44          ; DC30  detune, multiple
        FCB    $01,$01,$00,$01          ; DC34  velocity curves
        FCB    $76,$75,$5D,$7F          ; DC38  levels
        FCB    $1A,$5A,$1A,$5A          ; DC3C  attack
        FCB    $09,$09,$06,$06          ; DC40  decay
        FCB    $00,$00,$80,$00          ; DC44  sustain rate
        FCB    $D6,$F6,$F6,$D6          ; DC48  sustain level, release

* Voice 26: used by 0B
snd_voice_26
        FCB    $00,$00,$00,$80,$00      ; DC4C  LFO
        FCB    $00,$07,$00,$00          ; DC51  transpose, algorithm, fraction, LFO sensitivity
        FCB    $41,$44,$42,$48          ; DC55  detune, multiple
        FCB    $07,$07,$07,$07          ; DC59  velocity curves
        FCB    $7F,$7F,$7F,$7F          ; DC5D  levels
        FCB    $1F,$1F,$1F,$1F          ; DC61  attack
        FCB    $05,$05,$05,$05          ; DC65  decay
        FCB    $00,$00,$00,$00          ; DC69  sustain rate
        FCB    $DA,$DA,$DA,$DA          ; DC6D  sustain level, release

* Voice 27: used by 07
snd_voice_27
        FCB    $02,$BA,$05,$80,$02      ; DC71  LFO
        FCB    $00,$3D,$00,$03          ; DC76  transpose, algorithm, fraction, LFO sensitivity
        FCB    $71,$78,$13,$11          ; DC7A  detune, multiple
        FCB    $00,$07,$07,$07          ; DC7E  velocity curves
        FCB    $50,$7F,$7F,$7F          ; DC82  levels
        FCB    $5F,$1F,$5F,$1F          ; DC86  attack
        FCB    $08,$09,$09,$08          ; DC8A  decay
        FCB    $C1,$00,$00,$00          ; DC8E  sustain rate
        FCB    $10,$05,$05,$04          ; DC92  sustain level, release

* Voice 28: used by 0A
snd_voice_28
        FCB    $00,$00,$00,$80,$00      ; DC96  LFO
        FCB    $24,$34,$00,$00          ; DC9B  transpose, algorithm, fraction, LFO sensitivity
        FCB    $46,$4F,$44,$4E          ; DC9F  detune, multiple
        FCB    $00,$07,$00,$07          ; DCA3  velocity curves
        FCB    $71,$7F,$70,$7F          ; DCA7  levels
        FCB    $1F,$1F,$1F,$1F          ; DCAB  attack
        FCB    $00,$0B,$00,$0B          ; DCAF  decay
        FCB    $C0,$43,$80,$43          ; DCB3  sustain rate
        FCB    $F0,$05,$F0,$04          ; DCB7  sustain level, release

* Voice 29: used by 01 03 07 09 0D
snd_voice_29
        FCB    $02,$CB,$00,$E4,$02      ; DCBB  LFO
        FCB    $00,$3C,$00,$20          ; DCC0  transpose, algorithm, fraction, LFO sensitivity
        FCB    $42,$42,$42,$41          ; DCC4  detune, multiple
        FCB    $00,$02,$00,$02          ; DCC8  velocity curves
        FCB    $65,$7F,$65,$7F          ; DCCC  levels
        FCB    $5F,$54,$1F,$54          ; DCD0  attack
        FCB    $0A,$0A,$0A,$0A          ; DCD4  decay
        FCB    $00,$00,$00,$00          ; DCD8  sustain rate
        FCB    $D7,$E7,$D7,$E7          ; DCDC  sustain level, release

* Voice 30: used by 0B
snd_voice_30
        FCB    $02,$CB,$05,$EE,$02      ; DCE0  LFO
        FCB    $00,$3C,$28,$21          ; DCE5  transpose, algorithm, fraction, LFO sensitivity
        FCB    $12,$71,$42,$41          ; DCE9  detune, multiple
        FCB    $00,$07,$00,$06          ; DCED  velocity curves
        FCB    $70,$7F,$6E,$7F          ; DCF1  levels
        FCB    $5F,$5F,$1F,$5F          ; DCF5  attack
        FCB    $0A,$0A,$00,$0A          ; DCF9  decay
        FCB    $00,$00,$00,$00          ; DCFD  sustain rate
        FCB    $D0,$EA,$D9,$EA          ; DD01  sustain level, release

* Voice 31: used by 0D
snd_voice_31
        FCB    $02,$CB,$00,$E4,$02      ; DD05  LFO
        FCB    $00,$3C,$00,$20          ; DD0A  transpose, algorithm, fraction, LFO sensitivity
        FCB    $11,$72,$71,$12          ; DD0E  detune, multiple
        FCB    $00,$07,$00,$07          ; DD12  velocity curves
        FCB    $6E,$7F,$6E,$7F          ; DD16  levels
        FCB    $5F,$5F,$5F,$5F          ; DD1A  attack
        FCB    $0A,$0A,$00,$0A          ; DD1E  decay
        FCB    $00,$01,$00,$01          ; DD22  sustain rate
        FCB    $E2,$EA,$FA,$EA          ; DD26  sustain level, release

* Voice 32: used by 07
snd_voice_32
        FCB    $02,$C8,$0A,$F8,$02      ; DD2A  LFO
        FCB    $18,$3C,$00,$21          ; DD2F  transpose, algorithm, fraction, LFO sensitivity
        FCB    $14,$71,$74,$11          ; DD33  detune, multiple
        FCB    $00,$07,$00,$07          ; DD37  velocity curves
        FCB    $64,$7F,$69,$7F          ; DD3B  levels
        FCB    $1F,$5F,$1F,$5F          ; DD3F  attack
        FCB    $00,$09,$00,$09          ; DD43  decay
        FCB    $00,$00,$00,$00          ; DD47  sustain rate
        FCB    $F2,$74,$F2,$74          ; DD4B  sustain level, release

* Voice 33: used by 01 07
snd_voice_33
        FCB    $02,$C9,$00,$D0,$02      ; DD4F  LFO
        FCB    $00,$3A,$00,$30          ; DD54  transpose, algorithm, fraction, LFO sensitivity
        FCB    $41,$41,$41,$42          ; DD58  detune, multiple
        FCB    $00,$00,$02,$02          ; DD5C  velocity curves
        FCB    $64,$6C,$69,$7F          ; DD60  levels
        FCB    $14,$14,$1F,$1F          ; DD64  attack
        FCB    $00,$00,$00,$00          ; DD68  decay
        FCB    $0C,$0C,$01,$01          ; DD6C  sustain rate
        FCB    $F2,$F2,$F2,$FF          ; DD70  sustain level, release

* Voice 34: used by 07
snd_voice_34
        FCB    $00,$00,$00,$80,$00      ; DD74  LFO
        FCB    $00,$3B,$00,$00          ; DD79  transpose, algorithm, fraction, LFO sensitivity
        FCB    $4F,$46,$40,$41          ; DD7D  detune, multiple
        FCB    $02,$02,$02,$02          ; DD81  velocity curves
        FCB    $64,$64,$64,$7F          ; DD85  levels
        FCB    $1F,$1F,$1F,$1F          ; DD89  attack
        FCB    $0C,$00,$0A,$03          ; DD8D  decay
        FCB    $0F,$00,$00,$01          ; DD91  sustain rate
        FCB    $03,$F5,$A5,$AC          ; DD95  sustain level, release

* Voice 35: used by 07 09 0A 0D
snd_voice_35
        FCB    $00,$00,$00,$80,$00      ; DD99  LFO
        FCB    $F4,$3A,$00,$00          ; DD9E  transpose, algorithm, fraction, LFO sensitivity
        FCB    $72,$11,$12,$41          ; DDA2  detune, multiple
        FCB    $00,$02,$02,$02          ; DDA6  velocity curves
        FCB    $64,$72,$6E,$7F          ; DDAA  levels
        FCB    $1F,$1F,$1F,$5F          ; DDAE  attack
        FCB    $00,$00,$00,$00          ; DDB2  decay
        FCB    $00,$00,$00,$01          ; DDB6  sustain rate
        FCB    $F3,$F3,$F3,$FA          ; DDBA  sustain level, release

* Voice 36: not used by any song
snd_voice_36
        FCB    $00,$00,$00,$80,$00      ; DDBE  LFO
        FCB    $F4,$3D,$00,$00          ; DDC3  transpose, algorithm, fraction, LFO sensitivity
        FCB    $71,$71,$71,$71          ; DDC7  detune, multiple
        FCB    $03,$07,$07,$07          ; DDCB  velocity curves
        FCB    $69,$7F,$7F,$7F          ; DDCF  levels
        FCB    $14,$12,$12,$12          ; DDD3  attack
        FCB    $0F,$0B,$0C,$0C          ; DDD7  decay
        FCB    $00,$00,$00,$00          ; DDDB  sustain rate
        FCB    $E3,$08,$08,$08          ; DDDF  sustain level, release

* Voice 37: used by 01 03
snd_voice_37
        FCB    $02,$FF,$00,$FF,$03      ; DDE3  LFO
        FCB    $F0,$3B,$00,$70          ; DDE8  transpose, algorithm, fraction, LFO sensitivity
        FCB    $43,$40,$41,$40          ; DDEC  detune, multiple
        FCB    $00,$00,$00,$00          ; DDF0  velocity curves
        FCB    $77,$70,$77,$7F          ; DDF4  levels
        FCB    $1F,$1F,$1F,$1F          ; DDF8  attack
        FCB    $0E,$0E,$0E,$0E          ; DDFC  decay
        FCB    $04,$14,$00,$14          ; DE00  sustain rate
        FCB    $F8,$5C,$08,$5C          ; DE04  sustain level, release

* Voice 38: used by 0A
snd_voice_38
        FCB    $02,$AF,$00,$FF,$02      ; DE08  LFO
        FCB    $00,$06,$00,$70          ; DE0D  transpose, algorithm, fraction, LFO sensitivity
        FCB    $40,$60,$40,$40          ; DE11  detune, multiple
        FCB    $00,$07,$07,$07          ; DE15  velocity curves
        FCB    $75,$73,$7F,$7F          ; DE19  levels
        FCB    $1F,$1F,$1F,$1F          ; DE1D  attack
        FCB    $0F,$11,$10,$10          ; DE21  decay
        FCB    $0F,$00,$40,$40          ; DE25  sustain rate
        FCB    $FA,$0A,$0A,$0A          ; DE29  sustain level, release

* Voice 39: used by 01 07 09 0A 0B 0D
snd_voice_39
        FCB    $00,$00,$00,$80,$00      ; DE2D  LFO
        FCB    $78,$1B,$00,$00          ; DE32  transpose, algorithm, fraction, LFO sensitivity
        FCB    $46,$45,$43,$40          ; DE36  detune, multiple
        FCB    $00,$00,$00,$00          ; DE3A  velocity curves
        FCB    $7F,$7F,$7F,$7F          ; DE3E  levels
        FCB    $1F,$1F,$1F,$1F          ; DE42  attack
        FCB    $00,$07,$14,$12          ; DE46  decay
        FCB    $00,$C8,$00,$C0          ; DE4A  sustain rate
        FCB    $0F,$77,$0F,$0A          ; DE4E  sustain level, release

* Voice 40: used by 01 07 09 0A 0B 0D
snd_voice_40
        FCB    $00,$00,$00,$80,$00      ; DE52  LFO
        FCB    $EA,$3A,$00,$00          ; DE57  transpose, algorithm, fraction, LFO sensitivity
        FCB    $4F,$40,$20,$70          ; DE5B  detune, multiple
        FCB    $00,$00,$00,$00          ; DE5F  velocity curves
        FCB    $7F,$7F,$7F,$77          ; DE63  levels
        FCB    $1F,$1F,$1F,$1F          ; DE67  attack
        FCB    $0D,$0D,$0D,$0D          ; DE6B  decay
        FCB    $80,$40,$00,$00          ; DE6F  sustain rate
        FCB    $0E,$0E,$0E,$0E          ; DE73  sustain level, release

* Voice 41: used by 01 07 09 0B 0D 0E
snd_voice_41
        FCB    $00,$00,$00,$80,$00      ; DE77  LFO
        FCB    $00,$3D,$00,$00          ; DE7C  transpose, algorithm, fraction, LFO sensitivity
        FCB    $41,$40,$20,$70          ; DE80  detune, multiple
        FCB    $00,$00,$00,$00          ; DE84  velocity curves
        FCB    $7F,$7F,$7F,$7F          ; DE88  levels
        FCB    $1F,$1F,$1F,$1F          ; DE8C  attack
        FCB    $0E,$0E,$0E,$0E          ; DE90  decay
        FCB    $80,$40,$00,$00          ; DE94  sustain rate
        FCB    $0F,$0F,$0F,$0F          ; DE98  sustain level, release

* Voice 42: used by 04
snd_voice_42
        FCB    $00,$00,$00,$80,$00      ; DE9C  LFO
        FCB    $00,$3A,$C8,$00          ; DEA1  transpose, algorithm, fraction, LFO sensitivity
        FCB    $60,$11,$2F,$74          ; DEA5  detune, multiple
        FCB    $00,$00,$00,$00          ; DEA9  velocity curves
        FCB    $60,$60,$60,$7F          ; DEAD  levels
        FCB    $1F,$1F,$1F,$1F          ; DEB1  attack
        FCB    $00,$00,$00,$00          ; DEB5  decay
        FCB    $00,$00,$00,$00          ; DEB9  sustain rate
        FCB    $F5,$F5,$F5,$F5          ; DEBD  sustain level, release

* Voice 43: used by 02
snd_voice_43
        FCB    $00,$00,$00,$80,$00      ; DEC1  LFO
        FCB    $00,$3E,$C8,$00          ; DEC6  transpose, algorithm, fraction, LFO sensitivity
        FCB    $6F,$11,$27,$7A          ; DECA  detune, multiple
        FCB    $00,$00,$00,$00          ; DECE  velocity curves
        FCB    $6E,$7F,$7F,$7F          ; DED2  levels
        FCB    $1F,$1F,$1F,$1F          ; DED6  attack
        FCB    $00,$00,$00,$00          ; DEDA  decay
        FCB    $80,$40,$00,$00          ; DEDE  sustain rate
        FCB    $F2,$F5,$F5,$F5          ; DEE2  sustain level, release

* Voice 44: used by 08
snd_voice_44
        FCB    $02,$C3,$00,$FF,$02      ; DEE6  LFO
        FCB    $00,$3F,$00,$20          ; DEEB  transpose, algorithm, fraction, LFO sensitivity
        FCB    $1F,$72,$74,$11          ; DEEF  detune, multiple
        FCB    $02,$02,$02,$02          ; DEF3  velocity curves
        FCB    $6E,$7F,$7F,$7F          ; DEF7  levels
        FCB    $1D,$1D,$1D,$1D          ; DEFB  attack
        FCB    $0A,$0A,$0A,$0A          ; DEFF  decay
        FCB    $00,$00,$00,$00          ; DF03  sustain rate
        FCB    $03,$03,$03,$03          ; DF07  sustain level, release

* Voice 45: used by 08
snd_voice_45
        FCB    $02,$CB,$00,$E4,$02      ; DF0B  LFO
        FCB    $00,$3C,$00,$20          ; DF10  transpose, algorithm, fraction, LFO sensitivity
        FCB    $42,$42,$42,$41          ; DF14  detune, multiple
        FCB    $00,$02,$00,$02          ; DF18  velocity curves
        FCB    $70,$7F,$6E,$7F          ; DF1C  levels
        FCB    $5F,$54,$1F,$54          ; DF20  attack
        FCB    $0A,$0A,$0A,$0A          ; DF24  decay
        FCB    $00,$00,$00,$00          ; DF28  sustain rate
        FCB    $D6,$E4,$D6,$E4          ; DF2C  sustain level, release

* Not used: rest of another build of the sprite CPU ROM. Long pieces are identical to sprite CPU $DF9F-$FFEF,
* from $F386 on at the same address; the pointers in between differ.
        FCB    $1A,$8E,$1C,$8E,$1E,$8E,$20,$0E,$2B,$F8,$08,$08,$08,$F8,$40,$F8 ; DF30
        FCB    $20,$08,$50,$08,$30,$08,$18,$27,$DF,$39,$09,$71,$09,$70,$8E,$22 ; DF40
        FCB    $8E,$24,$8E,$26,$8E,$28,$0E,$2A,$27,$DF,$69,$09,$77,$09,$76,$8E ; DF50
        FCB    $22,$8E,$2C,$8E,$26,$0E,$28,$8E,$2E,$F8,$08,$08,$08,$F8,$40,$F8 ; DF60
        FCB    $20,$08,$50,$08,$38,$08,$20,$27,$DF,$69,$09,$7D,$09,$7C,$8E,$1A ; DF70
        FCB    $8E,$30,$8E,$1E,$0E,$20,$8E,$32,$27,$DF,$99,$8E,$00,$8E,$02,$0E ; DF80
        FCB    $11,$8E,$04,$8E,$06,$09,$47,$09,$46,$F8,$50,$F8,$30,$F8,$18,$08 ; DF90
        FCB    $40,$08,$20,$F8,$08,$08,$08,$27,$DF,$B8,$8E,$00,$0E,$02,$8E,$12 ; DFA0
        FCB    $8E,$04,$8E,$14,$09,$57,$09,$56,$F8,$50,$F8,$38,$F8,$20,$08,$40 ; DFB0
        FCB    $08,$20,$F8,$08,$08,$08,$27,$DF,$99,$8E,$08,$8E,$0A,$0E,$10,$8E ; DFC0
        FCB    $0C,$8E,$0E,$09,$51,$09,$50,$27,$DF,$B8,$8E,$08,$0E,$0A,$8E,$16 ; DFD0
        FCB    $8E,$0C,$8E,$18,$09,$5D,$09,$5C,$05,$C8,$98,$10,$40,$C8,$9A,$10 ; DFE0
        FCB    $20,$48,$A0,$10,$08,$C8,$9C,$00,$30,$C8,$9E,$00,$10,$E0,$A3,$E0 ; DFF0
        FCB    $C6,$E0,$D9,$E0,$EC,$E0,$FF,$E1,$22,$E1,$35,$E1,$48,$E1,$5B,$E1 ; E000
        FCB    $70,$E1,$91,$E1,$A6,$E1,$BF,$E1,$D0,$E1,$E9,$E2,$02,$E2,$13,$E2 ; E010
        FCB    $28,$E2,$43,$E2,$52,$E2,$7F,$E2,$8E,$E2,$AF,$E2,$D4,$E2,$ED,$E3 ; E020
        FCB    $02,$E3,$02,$E3,$02,$E3,$02,$E3,$02,$E3,$02,$E3,$02,$E3,$02,$E3 ; E030
        FCB    $1B,$E3,$3C,$E3,$3C,$E3,$3C,$E3,$3C,$E3,$3C,$E3,$3C,$E3,$3C,$E3 ; E040
        FCB    $3C,$E3,$3C,$E3,$3C,$E3,$3C,$E3,$65,$E3,$82,$E3,$9B,$E3,$9B,$E3 ; E050
        FCB    $9B,$E3,$9B,$E3,$9B,$E3,$9B,$E3,$C0,$E3,$E1,$E4,$0E,$E4,$33,$E4 ; E060
        FCB    $33,$E4,$33,$E4,$33,$E4,$33,$E4,$33,$E4,$33,$E4,$33,$E4,$33,$E4 ; E070
        FCB    $33,$E4,$33,$E4,$33,$E4,$54,$E4,$71,$E4,$8E,$E4,$AB,$E4,$C8,$E4 ; E080
        FCB    $D9,$E4,$F2,$E5,$11,$E5,$22,$E5,$41,$E5,$52,$E5,$71,$E5,$90,$E5 ; E090
        FCB    $A1,$E5,$B2,$28,$E0,$B6,$0A,$19,$09,$5F,$89,$60,$09,$67,$0A,$1A ; E0A0
        FCB    $09,$63,$89,$64,$09,$66,$F8,$48,$F8,$38,$F8,$20,$F8,$08,$08,$48 ; E0B0
        FCB    $08,$38,$08,$20,$08,$08,$28,$E0,$B6,$0A,$1B,$09,$69,$89,$6A,$09 ; E0C0
        FCB    $71,$0A,$1C,$09,$6D,$89,$6E,$09,$70,$28,$E0,$B6,$0A,$1B,$09,$69 ; E0D0
        FCB    $89,$72,$09,$77,$0A,$1C,$09,$6D,$89,$74,$09,$76,$28,$E0,$B6,$0A ; E0E0
        FCB    $19,$09,$5F,$89,$78,$09,$7D,$0A,$1A,$09,$63,$89,$7A,$09,$7C,$28 ; E0F0
        FCB    $E1,$12,$0A,$11,$0A,$12,$89,$40,$09,$47,$0A,$13,$0A,$14,$89,$44 ; E100
        FCB    $09,$46,$F8,$48,$F8,$38,$F8,$20,$F8,$08,$08,$48,$08,$38,$08,$20 ; E110
        FCB    $08,$08,$28,$E1,$12,$0A,$11,$0A,$12,$89,$52,$09,$57,$0A,$13,$0A ; E120
        FCB    $14,$89,$54,$09,$56,$28,$E1,$12,$0A,$15,$0A,$16,$89,$4A,$09,$51 ; E130
        FCB    $0A,$17,$0A,$18,$89,$4E,$09,$50,$28,$E1,$12,$0A,$15,$0A,$16,$89 ; E140
        FCB    $58,$09,$5D,$0A,$17,$0A,$18,$89,$5A,$09,$5C,$05,$8A,$1E,$F8,$40 ; E150
        FCB    $89,$02,$F8,$20,$09,$0F,$F8,$08,$89,$04,$08,$30,$89,$06,$08,$10 ; E160
        FCB    $08,$0A,$1D,$F8,$48,$09,$09,$F8,$38,$89,$0A,$F8,$20,$09,$0F,$F8 ; E170
        FCB    $08,$0A,$2A,$08,$48,$09,$0D,$08,$38,$09,$0E,$08,$28,$89,$06,$08 ; E180
        FCB    $10,$05,$8A,$22,$E0,$30,$89,$1A,$F0,$30,$89,$1C,$00,$30,$89,$1E ; E190
        FCB    $00,$10,$89,$20,$10,$20,$06,$8A,$24,$D0,$08,$89,$24,$E0,$18,$09 ; E1A0
        FCB    $29,$E0,$00,$89,$26,$F0,$18,$09,$28,$F0,$00,$89,$2A,$00,$18,$04 ; E1B0
        FCB    $88,$D6,$00,$30,$88,$D8,$00,$10,$89,$FA,$10,$40,$88,$DC,$10,$20 ; E1C0
        FCB    $06,$88,$DE,$08,$10,$88,$E0,$18,$10,$88,$E2,$28,$20,$08,$D5,$28 ; E1D0
        FCB    $08,$09,$F9,$38,$18,$08,$E5,$38,$08,$06,$49,$2C,$28,$20,$CA,$26 ; E1E0
        FCB    $28,$08,$C9,$2E,$18,$18,$49,$30,$18,$00,$C9,$32,$08,$08,$C9,$34 ; E1F0
        FCB    $F8,$08,$04,$89,$10,$00,$30,$89,$12,$00,$10,$8A,$20,$10,$30,$89 ; E200
        FCB    $16,$10,$10,$05,$09,$39,$F0,$08,$89,$36,$00,$20,$09,$38,$00,$08 ; E210
        FCB    $8A,$28,$10,$30,$89,$3C,$10,$10,$26,$E2,$37,$88,$CA,$88,$CC,$08 ; E220
        FCB    $D3,$8A,$36,$88,$D0,$08,$D2,$F8,$40,$F8,$20,$F8,$08,$08,$40,$08 ; E230
        FCB    $20,$08,$08,$26,$E2,$37,$88,$A2,$88,$A4,$08,$A1,$8A,$2C,$88,$A8 ; E240
        FCB    $08,$D4,$0B,$88,$AA,$F8,$30,$08,$A5,$F8,$18,$08,$A1,$F8,$08,$0A ; E250
        FCB    $2B,$08,$48,$08,$AD,$08,$38,$08,$B1,$08,$28,$08,$A9,$08,$18,$08 ; E260
        FCB    $D4,$08,$08,$0A,$38,$18,$48,$08,$AF,$18,$38,$08,$B0,$28,$38,$26 ; E270
        FCB    $E2,$37,$88,$B2,$88,$B4,$08,$BB,$8A,$2E,$88,$B8,$08,$BA,$08,$88 ; E280
        FCB    $BC,$F8,$40,$08,$C1,$F8,$28,$08,$B5,$F8,$18,$08,$BB,$F8,$08,$8A ; E290
        FCB    $30,$08,$40,$08,$C0,$08,$28,$08,$B9,$08,$18,$08,$BA,$08,$08,$09 ; E2A0
        FCB    $88,$C2,$F8,$30,$08,$A5,$F8,$18,$08,$A1,$F8,$08,$8A,$32,$08,$40 ; E2B0
        FCB    $08,$C9,$08,$28,$08,$A9,$08,$18,$08,$D4,$08,$08,$8A,$34,$18,$40 ; E2C0
        FCB    $08,$C8,$28,$38,$06,$83,$D8,$F8,$40,$84,$C8,$F8,$20,$04,$CA,$F8 ; E2D0
        FCB    $08,$83,$DA,$08,$40,$04,$CD,$08,$28,$84,$CE,$08,$10,$05,$84,$D0 ; E2E0
        FCB    $F8,$30,$84,$D2,$F8,$10,$83,$DC,$08,$30,$84,$D6,$08,$10,$84,$D8 ; E2F0
        FCB    $18,$20,$06,$8F,$BA,$F8,$40,$89,$EC,$F8,$20,$09,$F3,$F8,$08,$8F ; E300
        FCB    $BC,$08,$40,$89,$F0,$08,$20,$09,$F2,$08,$08,$08,$8F,$BE,$F8,$40 ; E310
        FCB    $09,$E9,$F8,$28,$09,$ED,$F8,$18,$09,$F3,$F8,$08,$8F,$C0,$08,$40 ; E320
        FCB    $09,$F8,$08,$28,$09,$F1,$08,$18,$09,$F2,$08,$08,$0A,$4C,$57,$10 ; E330
        FCB    $38,$CD,$D6,$00,$40,$CC,$5A,$00,$20,$4C,$63,$00,$08,$CD,$DA,$F0 ; E340
        FCB    $40,$CC,$5E,$F0,$20,$4C,$62,$F0,$08,$CC,$60,$E0,$40,$4C,$56,$F0 ; E350
        FCB    $58,$4C,$55,$E0,$58,$07,$CD,$F0,$00,$40,$CC,$72,$00,$20,$4C,$78 ; E360
        FCB    $00,$08,$CC,$74,$F0,$30,$CC,$76,$F0,$10,$4C,$79,$F0,$48,$CC,$6E ; E370
        FCB    $E0,$40,$06,$4C,$6D,$10,$38,$CD,$E4,$00,$40,$CC,$66,$00,$20,$4C ; E380
        FCB    $6C,$00,$08,$CC,$68,$F0,$30,$CC,$6A,$F0,$10,$09,$CA,$00,$10,$40 ; E390
        FCB    $C8,$64,$10,$20,$48,$61,$10,$08,$C8,$66,$00,$30,$C8,$68,$00,$10 ; E3A0
        FCB    $D8,$4A,$18,$20,$58,$4F,$18,$08,$D8,$4C,$08,$20,$58,$4E,$08,$08 ; E3B0
        FCB    $08,$C8,$6A,$10,$30,$48,$71,$10,$08,$CA,$02,$00,$40,$C8,$6E,$00 ; E3C0
        FCB    $20,$48,$70,$00,$08,$D8,$56,$14,$2C,$58,$60,$14,$14,$D8,$58,$04 ; E3D0
        FCB    $2C,$0B,$48,$71,$10,$08,$48,$6F,$00,$18,$48,$70,$00,$08,$C8,$72 ; E3E0
        FCB    $08,$40,$48,$77,$08,$28,$CA,$04,$F8,$40,$48,$76,$F8,$28,$D8,$50 ; E3F0
        FCB    $14,$48,$58,$55,$14,$30,$D8,$52,$04,$48,$58,$54,$04,$30,$09,$48 ; E400
        FCB    $71,$10,$08,$48,$6F,$00,$18,$48,$70,$00,$08,$4A,$06,$FE,$48,$48 ; E410
        FCB    $83,$FE,$38,$48,$87,$FE,$28,$48,$84,$EE,$58,$4A,$07,$EE,$48,$48 ; E420
        FCB    $86,$EE,$38,$08,$CD,$A2,$10,$40,$CD,$A4,$10,$20,$4D,$B6,$10,$08 ; E430
        FCB    $CD,$A6,$00,$40,$CD,$A8,$00,$20,$4D,$B7,$00,$08,$CD,$AA,$F0,$30 ; E440
        FCB    $4D,$B8,$F0,$08,$07,$CD,$AC,$18,$40,$CD,$AE,$18,$20,$4D,$B9,$18 ; E450
        FCB    $08,$CD,$B0,$08,$40,$CD,$B2,$08,$20,$4D,$BA,$08,$08,$CD,$B4,$F8 ; E460
        FCB    $30,$07,$CD,$BC,$28,$30,$CD,$BE,$18,$30,$CD,$C0,$18,$10,$CD,$C2 ; E470
        FCB    $08,$40,$CD,$C4,$08,$20,$4D,$BB,$08,$08,$CD,$C6,$00,$30,$07,$4D ; E480
        FCB    $D2,$28,$28,$CD,$C8,$18,$40,$CD,$CA,$18,$20,$4D,$D1,$18,$08,$CD ; E490
        FCB    $CC,$08,$40,$CD,$CE,$08,$20,$4D,$D0,$08,$08,$07,$48,$78,$18,$28 ; E4A0
        FCB    $48,$79,$18,$08,$CA,$08,$08,$30,$C8,$7C,$08,$10,$C8,$7E,$F8,$20 ; E4B0
        FCB    $48,$80,$F8,$08,$48,$81,$E8,$08,$04,$CA,$0A,$08,$30,$C8,$8A,$08 ; E4C0
        FCB    $10,$CA,$0C,$F8,$30,$C8,$8E,$F8,$10,$06,$48,$97,$08,$38,$C8,$90 ; E4D0
        FCB    $08,$10,$4A,$10,$F8,$48,$48,$93,$F8,$38,$C8,$94,$F8,$20,$48,$96 ; E4E0
        FCB    $F8,$08,$27,$E5,$03,$8F,$A0,$8F,$A2,$8F,$A4,$8F,$A6,$0F,$A8,$09 ; E4F0
        FCB    $67,$09,$66,$F8,$40,$F8,$20,$08,$50,$08,$30,$08,$18,$F8,$08,$08 ; E500
        FCB    $08,$27,$E5,$03,$8F,$AA,$8F,$AC,$8F,$AE,$8F,$B0,$0F,$A9,$09,$71 ; E510
        FCB    $09,$70,$27,$E5,$33,$8F,$AA,$8F,$B2,$8F,$AE,$0F,$B0,$8F,$B4,$09 ; E520
        FCB    $77,$09,$76,$F8,$40,$F8,$20,$08,$50,$08,$38,$08,$20,$F8,$08,$08 ; E530
        FCB    $08,$27,$E5,$33,$8F,$A0,$8F,$B6,$8F,$A4,$0F,$A6,$8F,$B8,$09,$7D ; E540
        FCB    $09,$7C,$27,$E5,$63,$8F,$86,$8F,$88,$0F,$8E,$8F,$8A,$8F,$8C,$09 ; E550
        FCB    $47,$09,$46,$F8,$50,$F8,$30,$F8,$18,$08,$40,$08,$20,$F8,$08,$08 ; E560
        FCB    $08,$27,$E5,$82,$8F,$86,$0F,$88,$8F,$98,$8F,$8A,$8F,$9A,$09,$57 ; E570
        FCB    $09,$56,$F8,$50,$F8,$38,$F8,$20,$08,$40,$08,$20,$F8,$08,$08,$08 ; E580
        FCB    $27,$E5,$63,$8F,$90,$8F,$92,$0F,$8F,$8F,$94,$8F,$96,$09,$51,$09 ; E590
        FCB    $50,$27,$E5,$82,$8F,$90,$0F,$92,$8F,$9C,$8F,$94,$8F,$9E,$09,$5D ; E5A0
        FCB    $09,$5C,$05,$CA,$0E,$10,$40,$C8,$9A,$10,$20,$48,$A0,$10,$08,$C8 ; E5B0
        FCB    $9C,$00,$30,$C8,$9E,$00,$10,$E6,$BE,$E6,$C3,$E6,$CE,$E6,$D3,$E6 ; E5C0
        FCB    $9B,$E6,$A6,$E6,$AE,$E6,$B3,$E6,$DE,$E6,$EF,$E6,$FA,$E7,$0F,$E7 ; E5D0
        FCB    $18,$E7,$2B,$E7,$34,$E7,$3D,$E7,$48,$E7,$55,$E7,$5A,$E7,$5F,$E7 ; E5E0
        FCB    $74,$E7,$79,$E7,$7E,$E7,$93,$E7,$98,$E7,$AD,$E7,$C2,$E7,$C2,$E7 ; E5F0
        FCB    $C2,$E7,$C2,$E7,$C2,$E7,$C2,$E7,$C2,$E7,$C2,$E7,$C2,$E7,$D5,$E7 ; E600
        FCB    $DA,$E7,$DF,$E7,$EA,$E7,$F5,$E7,$F5,$E7,$F5,$E7,$F5,$E7,$F5,$E7 ; E610
        FCB    $F5,$E8,$00,$E8,$05,$E8,$12,$E8,$23,$E8,$38,$E8,$49,$E8,$54,$E8 ; E620
        FCB    $5F,$E8,$5F,$E8,$70,$E8,$70,$E8,$70,$E8,$70,$E8,$70,$E8,$70,$E8 ; E630
        FCB    $70,$E8,$70,$E8,$70,$E8,$78,$E8,$78,$E8,$78,$E8,$78,$E8,$78,$E8 ; E640
        FCB    $95,$E8,$B2,$E8,$CF,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8 ; E650
        FCB    $E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E8,$E9 ; E660
        FCB    $09,$E9,$26,$E9,$43,$E9,$64,$E9,$85,$E9,$9E,$E9,$BD,$E9,$D6,$E9 ; E670
        FCB    $E7,$E9,$F8,$EA,$09,$EA,$2A,$EA,$4F,$EA,$68,$EA,$81,$EA,$A0,$EA ; E680
        FCB    $BD,$EA,$CE,$EA,$DF,$EB,$00,$EB,$15,$EB,$32,$C4,$87,$00,$F8,$30 ; E690
        FCB    $F8,$10,$08,$30,$08,$10,$A4,$87,$E6,$9E,$00,$10,$04,$12,$E4,$87 ; E6A0
        FCB    $08,$E6,$9E,$24,$E6,$9E,$87,$08,$87,$14,$87,$0C,$87,$16,$E4,$87 ; E6B0
        FCB    $18,$E6,$9E,$24,$E6,$9E,$87,$18,$87,$28,$87,$1C,$87,$2A,$E4,$87 ; E6C0
        FCB    $20,$E6,$9E,$24,$E6,$9E,$87,$20,$87,$2C,$87,$24,$87,$2E,$04,$86 ; E6D0
        FCB    $A4,$F8,$30,$86,$A6,$F8,$10,$06,$A3,$08,$28,$86,$A8,$08,$10,$C4 ; E6E0
        FCB    $86,$A6,$F8,$10,$08,$10,$F8,$30,$08,$30,$05,$86,$AE,$E8,$20,$86 ; E6F0
        FCB    $B0,$F8,$20,$06,$B4,$F8,$08,$86,$B2,$08,$20,$06,$B5,$08,$08,$C3 ; E700
        FCB    $86,$B6,$D8,$10,$E8,$10,$F8,$10,$24,$E7,$23,$06,$C9,$86,$CA,$86 ; E710
        FCB    $CC,$86,$CE,$F8,$28,$F8,$10,$08,$30,$08,$10,$C3,$86,$D0,$08,$10 ; E720
        FCB    $18,$10,$28,$10,$C3,$C6,$BC,$18,$08,$08,$08,$F8,$08,$24,$E7,$23 ; E730
        FCB    $06,$C8,$86,$C2,$86,$C4,$86,$C6,$03,$86,$D6,$F8,$10,$86,$D8,$08 ; E740
        FCB    $20,$06,$DA,$08,$08,$E4,$86,$92,$E6,$9E,$E4,$86,$9A,$E6,$9E,$05 ; E750
        FCB    $06,$71,$F8,$28,$86,$72,$F8,$10,$86,$74,$08,$30,$86,$76,$08,$10 ; E760
        FCB    $86,$78,$18,$30,$E4,$86,$7A,$E6,$9E,$E4,$86,$82,$E6,$9E,$05,$06 ; E770
        FCB    $A2,$F8,$28,$86,$8A,$F8,$10,$86,$8C,$08,$30,$86,$8E,$08,$10,$86 ; E780
        FCB    $90,$18,$30,$E4,$86,$E4,$E6,$9E,$05,$86,$EC,$F8,$20,$06,$F0,$F8 ; E790
        FCB    $08,$86,$EE,$08,$20,$06,$F1,$08,$08,$06,$F9,$18,$28,$05,$86,$F2 ; E7A0
        FCB    $F8,$20,$06,$F6,$F8,$08,$86,$F4,$08,$20,$06,$F7,$08,$08,$06,$F8 ; E7B0
        FCB    $18,$18,$24,$E7,$CD,$87,$76,$87,$78,$87,$7A,$07,$75,$F8,$30,$F8 ; E7C0
        FCB    $10,$08,$30,$08,$18,$E4,$87,$7C,$E6,$9E,$E4,$87,$84,$E6,$9E,$24 ; E7D0
        FCB    $E7,$CD,$87,$8C,$87,$8E,$87,$90,$07,$92,$24,$E7,$CD,$87,$94,$87 ; E7E0
        FCB    $96,$87,$98,$07,$93,$C4,$C7,$D8,$08,$30,$08,$10,$F8,$30,$F8,$10 ; E7F0
        FCB    $E4,$C7,$E0,$E7,$F8,$C5,$C7,$E8,$18,$20,$08,$30,$08,$10,$F8,$30 ; E800
        FCB    $F8,$10,$04,$C7,$BA,$08,$30,$C7,$9A,$10,$10,$C7,$BC,$F8,$30,$C7 ; E810
        FCB    $9E,$00,$10,$05,$47,$A9,$10,$28,$C7,$9A,$10,$10,$C7,$9C,$00,$30 ; E820
        FCB    $C7,$9E,$00,$10,$C7,$A0,$F0,$30,$04,$C7,$A2,$08,$30,$C7,$A4,$08 ; E830
        FCB    $10,$47,$A8,$F8,$28,$C7,$A6,$F8,$10,$C4,$C7,$AA,$10,$30,$10,$10 ; E840
        FCB    $00,$30,$00,$10,$C4,$C7,$B2,$10,$30,$10,$10,$00,$30,$00,$10,$04 ; E850
        FCB    $88,$22,$00,$30,$88,$24,$00,$10,$88,$26,$10,$20,$08,$28,$10,$08 ; E860
        FCB    $F8,$10,$F8,$F8,$08,$10,$08,$F8,$07,$12,$7E,$E8,$18,$07,$C4,$F8 ; E870
        FCB    $28,$87,$BE,$F8,$10,$87,$C0,$08,$30,$87,$C2,$08,$10,$1F,$F8,$F8 ; E880
        FCB    $18,$1F,$F9,$08,$18,$07,$07,$C5,$F8,$28,$87,$C6,$F8,$10,$87,$C8 ; E890
        FCB    $08,$30,$87,$CA,$08,$10,$1F,$FB,$0A,$18,$1F,$FA,$08,$28,$1F,$FC ; E8A0
        FCB    $FA,$18,$07,$87,$CC,$F8,$30,$87,$CE,$F8,$10,$87,$D0,$08,$30,$87 ; E8B0
        FCB    $D2,$08,$10,$12,$9E,$18,$28,$12,$BD,$28,$28,$1F,$FD,$18,$28,$06 ; E8C0
        FCB    $12,$98,$E8,$28,$87,$D4,$F8,$30,$87,$CE,$F8,$10,$87,$D6,$08,$30 ; E8D0
        FCB    $87,$D2,$08,$10,$1F,$FE,$F8,$28,$08,$91,$7A,$F8,$20,$11,$87,$F8 ; E8E0
        FCB    $08,$91,$7C,$08,$30,$91,$7E,$08,$10,$07,$35,$08,$28,$87,$30,$18 ; E8F0
        FCB    $20,$87,$32,$28,$20,$07,$34,$28,$08,$07,$91,$80,$F8,$20,$11,$86 ; E900
        FCB    $F8,$08,$91,$82,$08,$30,$91,$84,$08,$10,$87,$36,$18,$20,$87,$38 ; E910
        FCB    $28,$20,$07,$3A,$28,$08,$07,$91,$88,$08,$30,$91,$8A,$08,$10,$91 ; E920
        FCB    $8C,$18,$30,$11,$93,$18,$18,$07,$3B,$18,$28,$87,$3C,$28,$20,$07 ; E930
        FCB    $3E,$28,$08,$08,$91,$9C,$00,$30,$91,$9E,$00,$10,$91,$A0,$10,$20 ; E940
        FCB    $11,$A2,$10,$08,$87,$40,$08,$30,$87,$42,$08,$10,$07,$3F,$18,$28 ; E950
        FCB    $87,$44,$18,$10,$08,$91,$A4,$EB,$20,$91,$A6,$FB,$20,$11,$AC,$FB ; E960
        FCB    $08,$91,$A8,$0B,$20,$91,$AA,$1B,$20,$87,$46,$EC,$2F,$87,$48,$FC ; E970
        FCB    $2F,$87,$4A,$0C,$2F,$06,$C7,$4C,$10,$30,$C7,$4E,$10,$10,$C7,$50 ; E980
        FCB    $00,$20,$51,$E3,$10,$28,$D1,$CA,$00,$30,$D1,$CC,$00,$10,$27,$E9 ; E990
        FCB    $AF,$51,$E2,$D1,$DE,$D1,$E0,$C7,$5E,$C7,$60,$C7,$62,$C7,$64,$10 ; E9A0
        FCB    $28,$00,$30,$00,$10,$10,$30,$10,$10,$00,$30,$00,$10,$06,$47,$6A ; E9B0
        FCB    $10,$28,$C7,$52,$00,$30,$C7,$54,$00,$10,$D1,$C4,$10,$30,$D1,$C6 ; E9C0
        FCB    $10,$10,$D1,$C8,$00,$20,$27,$E9,$AF,$47,$6B,$C7,$66,$C7,$68,$D1 ; E9D0
        FCB    $D6,$D1,$D8,$D1,$DA,$D1,$DC,$27,$E9,$AF,$51,$E2,$D1,$DE,$D1,$E0 ; E9E0
        FCB    $C7,$56,$C7,$60,$C7,$58,$C7,$64,$27,$E9,$AF,$51,$E2,$D1,$DE,$D1 ; E9F0
        FCB    $E0,$C7,$5A,$C7,$60,$C7,$5C,$C7,$64,$08,$51,$E2,$10,$28,$D1,$DE ; EA00
        FCB    $00,$30,$D1,$E0,$00,$10,$47,$74,$20,$18,$C7,$6C,$10,$30,$C7,$6E ; EA10
        FCB    $10,$10,$C7,$70,$00,$30,$C7,$72,$00,$10,$09,$47,$6B,$10,$28,$C7 ; EA20
        FCB    $66,$00,$30,$C7,$68,$00,$10,$D2,$5C,$10,$40,$52,$61,$10,$28,$D1 ; EA30
        FCB    $D8,$10,$10,$D2,$5E,$00,$40,$52,$60,$00,$28,$D1,$DC,$00,$10,$06 ; EA40
        FCB    $46,$DB,$10,$18,$C6,$DC,$00,$30,$C6,$DE,$00,$10,$D2,$62,$10,$30 ; EA50
        FCB    $D2,$66,$00,$30,$D2,$64,$08,$10,$06,$C6,$E0,$00,$30,$C6,$E2,$00 ; EA60
        FCB    $10,$D2,$68,$10,$20,$52,$6D,$10,$08,$D2,$6A,$00,$20,$52,$6C,$00 ; EA70
        FCB    $08,$27,$EA,$92,$47,$6B,$C7,$66,$C7,$68,$D1,$E4,$D1,$E8,$D1,$E6 ; EA80
        FCB    $D1,$EA,$10,$28,$00,$30,$00,$10,$10,$30,$00,$30,$10,$10,$00,$10 ; EA90
        FCB    $07,$47,$6B,$10,$28,$C7,$66,$00,$30,$C7,$68,$00,$10,$D1,$D6,$10 ; EAA0
        FCB    $30,$D1,$DA,$00,$30,$D1,$EC,$1A,$20,$D1,$EE,$0A,$10,$27,$EA,$92 ; EAB0
        FCB    $47,$6B,$C7,$66,$C7,$68,$D1,$CE,$D1,$D0,$D1,$D8,$D1,$DC,$27,$EA ; EAC0
        FCB    $92,$47,$6B,$C7,$66,$C7,$68,$D1,$D2,$D1,$D4,$D1,$D8,$D1,$DC,$08 ; EAD0
        FCB    $47,$6B,$10,$28,$C7,$66,$00,$30,$C7,$68,$00,$10,$51,$C3,$20,$18 ; EAE0
        FCB    $D1,$F0,$10,$30,$D1,$F2,$10,$10,$D1,$F4,$00,$30,$D1,$F6,$00,$10 ; EAF0
        FCB    $05,$03,$ED,$F8,$20,$83,$EE,$F8,$08,$83,$F0,$08,$18,$83,$F2,$08 ; EB00
        FCB    $F8,$03,$F4,$08,$E0,$07,$C6,$C4,$18,$30,$C6,$C6,$18,$10,$46,$C8 ; EB10
        FCB    $28,$28,$C6,$C2,$28,$10,$9B,$28,$08,$30,$9B,$2A,$08,$10,$9B,$2C ; EB20
        FCB    $18,$30,$09,$C6,$C4,$18,$30,$C6,$C6,$18,$10,$46,$C8,$28,$28,$C6 ; EB30
        FCB    $C2,$28,$10,$9B,$2E,$F8,$20,$1B,$36,$F8,$08,$9B,$30,$08,$30,$9B ; EB40
        FCB    $32,$08,$10,$9B,$34,$18,$30,$EC,$51,$EC,$56,$EC,$5B,$EC,$66,$EC ; EB50
        FCB    $2B,$EC,$36,$EC,$41,$EC,$46,$EC,$71,$EC,$76,$EC,$87,$EC,$9C,$EC ; EB60
        FCB    $A5,$EC,$B8,$EC,$C1,$EC,$CA,$EC,$D5,$EC,$E2,$EC,$ED,$EC,$F2,$ED ; EB70
        FCB    $09,$ED,$0E,$ED,$13,$ED,$20,$ED,$25,$ED,$3A,$ED,$4F,$ED,$4F,$ED ; EB80
        FCB    $4F,$ED,$4F,$ED,$4F,$ED,$4F,$ED,$4F,$ED,$4F,$ED,$4F,$ED,$5A,$ED ; EB90
        FCB    $5F,$ED,$64,$ED,$69,$ED,$6E,$ED,$6E,$ED,$6E,$ED,$6E,$ED,$6E,$ED ; EBA0
        FCB    $6E,$ED,$6E,$ED,$6E,$ED,$6E,$ED,$7C,$ED,$91,$ED,$9C,$ED,$A7,$ED ; EBB0
        FCB    $AC,$ED,$AC,$ED,$B7,$ED,$B7,$ED,$B7,$ED,$B7,$ED,$B7,$ED,$B7,$ED ; EBC0
        FCB    $B7,$ED,$B7,$ED,$B7,$ED,$BF,$ED,$BF,$ED,$C7,$ED,$C7,$ED,$C7,$ED ; EBD0
        FCB    $E4,$EE,$01,$EE,$1E,$EE,$37,$EE,$48,$EE,$59,$EE,$62,$EE,$79,$EE ; EBE0
        FCB    $86,$EE,$93,$EE,$A0,$EE,$B7,$EE,$C4,$EE,$D1,$EE,$DE,$EE,$EF,$EF ; EBF0
        FCB    $10,$EF,$2D,$EF,$4A,$EF,$6B,$EF,$8C,$EF,$A9,$EF,$C6,$EF,$DF,$EF ; EC00
        FCB    $FE,$F0,$0F,$F0,$20,$F0,$41,$F0,$66,$F0,$7F,$F0,$98,$F0,$B7,$F0 ; EC10
        FCB    $D4,$F0,$E5,$F0,$F6,$F1,$17,$F1,$17,$F1,$34,$C4,$85,$BA,$F8,$30 ; EC20
        FCB    $F8,$10,$08,$30,$08,$10,$24,$EC,$2E,$85,$BA,$85,$C2,$85,$BE,$85 ; EC30
        FCB    $C4,$E4,$85,$D2,$EC,$2E,$24,$EC,$2E,$85,$D2,$85,$DA,$85,$D6,$85 ; EC40
        FCB    $DC,$E4,$85,$C6,$EC,$2E,$E4,$85,$DE,$EC,$2E,$24,$EC,$2E,$85,$DE ; EC50
        FCB    $85,$E6,$85,$E2,$85,$E8,$24,$EC,$2E,$85,$C6,$85,$CE,$85,$CA,$85 ; EC60
        FCB    $D0,$E4,$84,$78,$EC,$2E,$04,$84,$80,$F8,$30,$84,$82,$08,$30,$84 ; EC70
        FCB    $7A,$F8,$10,$84,$7E,$08,$10,$05,$84,$84,$E8,$20,$84,$86,$F8,$20 ; EC80
        FCB    $04,$8A,$F8,$08,$84,$88,$08,$20,$04,$8B,$08,$08,$C3,$84,$92,$D8 ; EC90
        FCB    $10,$E8,$10,$F8,$10,$24,$EC,$B0,$04,$A4,$84,$9E,$84,$A0,$84,$A2 ; ECA0
        FCB    $F8,$28,$F8,$10,$08,$30,$08,$10,$C3,$84,$A6,$08,$10,$18,$10,$28 ; ECB0
        FCB    $10,$C3,$C4,$98,$18,$08,$08,$08,$F8,$08,$24,$EC,$B0,$04,$B0,$84 ; ECC0
        FCB    $8C,$84,$8E,$84,$90,$03,$84,$AC,$F8,$10,$04,$A5,$08,$28,$84,$AE ; ECD0
        FCB    $08,$10,$C4,$84,$3E,$F8,$30,$08,$30,$F8,$10,$08,$10,$E4,$84,$46 ; ECE0
        FCB    $EC,$E5,$25,$EC,$FF,$04,$34,$84,$1C,$84,$1E,$84,$20,$84,$22,$F8 ; ECF0
        FCB    $28,$F8,$10,$08,$30,$08,$10,$18,$30,$E4,$84,$24,$EC,$E5,$E4,$84 ; ED00
        FCB    $2C,$EC,$E5,$25,$EC,$FF,$04,$35,$84,$36,$84,$38,$84,$3A,$84,$3C ; ED10
        FCB    $E4,$84,$B2,$EC,$2E,$05,$84,$BA,$F8,$20,$04,$BE,$F8,$08,$84,$BC ; ED20
        FCB    $08,$20,$04,$BF,$08,$08,$09,$96,$18,$28,$05,$84,$C0,$F8,$20,$04 ; ED30
        FCB    $C4,$F8,$08,$84,$C2,$08,$20,$04,$C5,$08,$08,$04,$B1,$18,$18,$C4 ; ED40
        FCB    $86,$00,$F8,$30,$F8,$10,$08,$30,$08,$10,$E4,$86,$08,$ED,$52,$E4 ; ED50
        FCB    $86,$18,$ED,$52,$E4,$86,$20,$ED,$52,$E4,$86,$10,$ED,$52,$84,$C5 ; ED60
        FCB    $B6,$00,$30,$96,$08,$10,$B8,$F0,$30,$9A,$F8,$10,$05,$45,$95,$08 ; ED70
        FCB    $28,$C5,$96,$08,$10,$C5,$98,$F8,$30,$C5,$9A,$F8,$10,$C5,$9C,$E8 ; ED80
        FCB    $30,$C4,$C5,$9E,$00,$30,$00,$10,$F0,$30,$F0,$10,$C4,$C5,$A6,$08 ; ED90
        FCB    $30,$08,$10,$F8,$30,$F8,$10,$E4,$C5,$AE,$ED,$9F,$C4,$81,$F8,$F8 ; EDA0
        FCB    $30,$F8,$10,$08,$30,$08,$10,$F8,$10,$F8,$F8,$08,$18,$08,$00,$F8 ; EDB0
        FCB    $18,$F8,$00,$08,$18,$08,$00,$07,$06,$2E,$F8,$1C,$12,$7E,$E8,$18 ; EDC0
        FCB    $86,$28,$F8,$10,$86,$2A,$08,$30,$86,$2C,$08,$10,$1F,$F8,$F8,$18 ; EDD0
        FCB    $1F,$F9,$08,$18,$07,$06,$42,$F8,$28,$86,$30,$F8,$10,$86,$32,$08 ; EDE0
        FCB    $30,$86,$34,$08,$10,$1F,$FB,$0A,$18,$1F,$FA,$08,$28,$1F,$FC,$FA ; EDF0
        FCB    $18,$07,$86,$36,$F8,$30,$86,$38,$F8,$10,$86,$3A,$08,$30,$86,$3C ; EE00
        FCB    $08,$10,$06,$4A,$18,$28,$12,$BD,$28,$28,$1F,$FD,$18,$28,$06,$86 ; EE10
        FCB    $3E,$F8,$30,$86,$40,$08,$30,$86,$38,$F8,$10,$86,$3C,$08,$10,$12 ; EE20
        FCB    $98,$E8,$28,$1F,$FE,$F8,$28,$04,$86,$4E,$F8,$10,$06,$4D,$08,$28 ; EE30
        FCB    $86,$50,$08,$10,$06,$70,$18,$18,$04,$06,$4C,$F8,$28,$86,$44,$F8 ; EE40
        FCB    $10,$86,$46,$08,$30,$86,$48,$08,$10,$02,$86,$52,$00,$30,$86,$54 ; EE50
        FCB    $00,$10,$25,$EE,$6F,$86,$66,$06,$6A,$86,$68,$85,$C8,$85,$CC,$F8 ; EE60
        FCB    $30,$08,$48,$08,$30,$F8,$10,$08,$10,$25,$EE,$6F,$86,$6C,$06,$6B ; EE70
        FCB    $86,$6E,$85,$E0,$85,$E4,$25,$EE,$6F,$86,$66,$06,$6A,$86,$68,$85 ; EE80
        FCB    $E6,$85,$E8,$25,$EE,$6F,$86,$6C,$06,$6B,$86,$6E,$85,$CE,$85,$D0 ; EE90
        FCB    $25,$EE,$AD,$06,$5A,$86,$56,$86,$58,$85,$BC,$85,$C0,$F8,$48,$F8 ; EEA0
        FCB    $30,$08,$30,$F8,$10,$08,$10,$25,$EE,$AD,$06,$5B,$86,$5C,$86,$5E ; EEB0
        FCB    $85,$C2,$85,$C4,$25,$EE,$AD,$06,$5A,$86,$56,$86,$58,$85,$D4,$85 ; EEC0
        FCB    $D8,$25,$EE,$AD,$06,$5B,$86,$5C,$86,$5E,$85,$DA,$85,$DC,$04,$06 ; EED0
        FCB    $62,$00,$28,$86,$60,$00,$10,$86,$64,$10,$30,$06,$63,$10,$18,$08 ; EEE0
        FCB    $91,$7A,$F8,$20,$11,$87,$F8,$08,$91,$7C,$08,$30,$91,$7E,$08,$10 ; EEF0
        FCB    $04,$FF,$08,$28,$84,$00,$18,$20,$84,$02,$28,$20,$04,$08,$28,$08 ; EF00
        FCB    $07,$91,$80,$F8,$20,$11,$86,$F8,$08,$91,$82,$08,$30,$91,$84,$08 ; EF10
        FCB    $10,$84,$04,$18,$20,$84,$06,$28,$20,$04,$09,$28,$08,$07,$91,$88 ; EF20
        FCB    $08,$30,$91,$8A,$08,$10,$91,$8C,$18,$30,$11,$93,$18,$18,$04,$0A ; EF30
        FCB    $18,$28,$04,$0B,$28,$28,$84,$0C,$28,$10,$08,$91,$9C,$00,$30,$91 ; EF40
        FCB    $9E,$00,$10,$91,$A0,$10,$20,$11,$A2,$10,$08,$84,$0E,$08,$30,$84 ; EF50
        FCB    $12,$08,$10,$84,$10,$18,$30,$84,$14,$18,$10,$08,$91,$A4,$EB,$20 ; EF60
        FCB    $91,$A6,$FB,$20,$11,$AC,$FB,$08,$91,$A8,$0B,$20,$91,$AA,$1B,$20 ; EF70
        FCB    $84,$16,$EC,$2F,$84,$18,$FC,$2F,$84,$1A,$0C,$2F,$07,$C4,$4E,$10 ; EF80
        FCB    $30,$C4,$50,$10,$10,$44,$54,$00,$28,$C4,$52,$00,$10,$51,$E3,$10 ; EF90
        FCB    $28,$D1,$CA,$00,$30,$D1,$CC,$00,$10,$07,$51,$E2,$10,$28,$D1,$DE ; EFA0
        FCB    $00,$30,$D1,$E0,$00,$10,$C4,$62,$10,$30,$C4,$66,$10,$10,$C4,$64 ; EFB0
        FCB    $00,$30,$C4,$68,$00,$10,$06,$44,$55,$10,$28,$C4,$56,$00,$30,$C4 ; EFC0
        FCB    $58,$00,$10,$D1,$C4,$10,$30,$D1,$C6,$10,$10,$D1,$C8,$00,$20,$27 ; EFD0
        FCB    $EF,$F0,$44,$6E,$C4,$6A,$C4,$6C,$D1,$D6,$D1,$D8,$D1,$DA,$D1,$DC ; EFE0
        FCB    $10,$28,$00,$30,$00,$10,$10,$30,$10,$10,$00,$30,$00,$10,$27,$EF ; EFF0
        FCB    $F0,$51,$E2,$D1,$DE,$D1,$E0,$C4,$5A,$C4,$66,$C4,$5C,$C4,$68,$27 ; F000
        FCB    $EF,$F0,$51,$E2,$D1,$DE,$D1,$E0,$C4,$5E,$C4,$66,$C4,$60,$C4,$68 ; F010
        FCB    $08,$51,$E2,$10,$28,$D1,$DE,$00,$30,$D1,$E0,$00,$10,$44,$6F,$20 ; F020
        FCB    $18,$C4,$70,$10,$30,$C4,$72,$10,$10,$C4,$74,$00,$30,$C4,$76,$00 ; F030
        FCB    $10,$09,$44,$6E,$10,$28,$C4,$6A,$00,$30,$C4,$6C,$00,$10,$D2,$5C ; F040
        FCB    $10,$40,$52,$61,$10,$28,$D1,$D8,$10,$10,$D2,$5E,$00,$40,$52,$60 ; F050
        FCB    $00,$28,$D1,$DC,$00,$10,$06,$44,$F6,$10,$18,$C4,$EE,$00,$30,$C4 ; F060
        FCB    $F0,$00,$10,$D2,$62,$10,$30,$D2,$66,$00,$30,$D2,$64,$08,$10,$06 ; F070
        FCB    $C4,$F2,$00,$30,$C4,$F4,$00,$10,$D2,$68,$10,$20,$52,$6D,$10,$08 ; F080
        FCB    $D2,$6A,$00,$20,$52,$6C,$00,$08,$27,$F0,$A9,$44,$6E,$C4,$6A,$C4 ; F090
        FCB    $6C,$D1,$E4,$D1,$E8,$D1,$E6,$D1,$EA,$10,$28,$00,$30,$00,$10,$10 ; F0A0
        FCB    $30,$00,$30,$10,$10,$00,$10,$07,$44,$6E,$10,$28,$C4,$6A,$00,$30 ; F0B0
        FCB    $C4,$6C,$00,$10,$D1,$D6,$10,$30,$D1,$DA,$00,$30,$D1,$EC,$1A,$20 ; F0C0
        FCB    $D1,$EE,$0A,$10,$27,$F0,$A9,$44,$6E,$C4,$6A,$C4,$6C,$D1,$CE,$D1 ; F0D0
        FCB    $D0,$D1,$D8,$D1,$DC,$27,$F0,$A9,$44,$6E,$C4,$6A,$C4,$6C,$D1,$D2 ; F0E0
        FCB    $D1,$D4,$D1,$D8,$D1,$DC,$08,$44,$6E,$10,$28,$C4,$6A,$00,$30,$C4 ; F0F0
        FCB    $6C,$00,$10,$51,$C3,$20,$18,$D1,$F0,$10,$30,$D1,$F2,$10,$10,$D1 ; F100
        FCB    $F4,$00,$30,$D1,$F6,$00,$10,$07,$C4,$8E,$18,$30,$C4,$90,$18,$10 ; F110
        FCB    $44,$B0,$28,$28,$C4,$8C,$28,$10,$9B,$28,$08,$30,$9B,$2A,$08,$10 ; F120
        FCB    $9B,$2C,$18,$30,$09,$C4,$8E,$18,$30,$C4,$90,$18,$10,$44,$B0,$28 ; F130
        FCB    $28,$C4,$8C,$28,$10,$9B,$2E,$F8,$20,$1B,$36,$F8,$08,$9B,$30,$08 ; F140
        FCB    $30,$9B,$32,$08,$10,$9B,$34,$18,$30,$F1,$C1,$F1,$CC,$F1,$D7,$F1 ; F150
        FCB    $DC,$F1,$E7,$F1,$EC,$F1,$F7,$F1,$FC,$F2,$07,$F2,$18,$F2,$2D,$F2 ; F160
        FCB    $42,$F2,$4B,$F2,$4B,$F2,$4B,$F2,$54,$F2,$54,$F2,$61,$F2,$66,$F2 ; F170
        FCB    $6B,$F2,$80,$F2,$85,$F2,$8A,$F2,$9F,$F2,$9F,$F2,$9F,$F2,$9F,$F2 ; F180
        FCB    $9F,$F2,$9F,$F2,$AD,$F2,$B8,$F2,$B8,$F2,$B8,$F2,$B8,$F2,$B8,$F2 ; F190
        FCB    $B8,$F2,$B8,$F2,$B8,$F2,$B8,$F2,$B8,$F2,$B8,$F2,$B8,$F2,$B8,$F2 ; F1A0
        FCB    $B8,$F2,$B8,$F2,$B8,$F2,$B8,$F2,$B8,$F2,$C9,$F2,$DE,$F2,$EF,$F2 ; F1B0
        FCB    $FA,$C4,$8D,$4A,$F8,$30,$F8,$10,$08,$30,$08,$10,$24,$F1,$C4,$8D ; F1C0
        FCB    $4A,$8D,$5A,$8D,$4E,$8D,$5C,$E4,$8D,$52,$F1,$C4,$24,$F1,$C4,$8D ; F1D0
        FCB    $52,$8D,$5E,$8D,$56,$8D,$60,$E4,$8D,$32,$F1,$C4,$24,$F1,$C4,$8D ; F1E0
        FCB    $32,$8D,$42,$8D,$36,$8D,$44,$E4,$8D,$3A,$F1,$C4,$24,$F1,$C4,$8D ; F1F0
        FCB    $3A,$8D,$46,$8D,$3E,$8D,$48,$04,$8C,$00,$F8,$30,$8C,$02,$F8,$10 ; F200
        FCB    $8C,$04,$08,$20,$0C,$23,$08,$08,$05,$8C,$06,$F8,$30,$8C,$02,$F8 ; F210
        FCB    $10,$8C,$08,$08,$30,$0C,$05,$08,$18,$0C,$23,$08,$08,$05,$8C,$0A ; F220
        FCB    $E8,$20,$8C,$0C,$F8,$20,$0C,$11,$F8,$08,$8C,$0E,$08,$20,$0C,$10 ; F230
        FCB    $08,$08,$C3,$8C,$12,$D8,$10,$E8,$10,$F8,$10,$C3,$CC,$18,$18,$08 ; F240
        FCB    $08,$08,$F8,$08,$03,$8C,$1E,$F8,$10,$8C,$20,$08,$20,$0C,$22,$08 ; F250
        FCB    $08,$E4,$8D,$22,$F1,$C4,$E4,$8D,$2A,$F1,$C4,$05,$8D,$00,$F8,$20 ; F260
        FCB    $0D,$21,$F8,$08,$8D,$02,$08,$30,$8D,$04,$08,$10,$8D,$06,$18,$30 ; F270
        FCB    $E4,$8D,$08,$F1,$C4,$E4,$8D,$10,$F1,$C4,$05,$8D,$18,$F8,$20,$0D ; F280
        FCB    $20,$F8,$08,$8D,$1A,$08,$30,$8D,$1C,$08,$10,$8D,$1E,$18,$30,$84 ; F290
        FCB    $8D,$98,$F8,$10,$9E,$F8,$30,$A0,$08,$30,$9C,$08,$10,$C4,$8D,$96 ; F2A0
        FCB    $F4,$30,$F4,$10,$04,$30,$04,$10,$04,$4C,$E7,$10,$08,$CC,$DC,$00 ; F2B0
        FCB    $10,$CC,$F8,$08,$30,$CC,$FA,$F8,$30,$05,$CC,$D8,$10,$20,$4C,$E7 ; F2C0
        FCB    $10,$08,$CC,$DA,$00,$30,$CC,$DC,$00,$10,$CC,$DE,$F0,$30,$04,$CC ; F2D0
        FCB    $E0,$08,$30,$CC,$E2,$08,$10,$CC,$E4,$F8,$20,$4C,$E6,$F8,$08,$C4 ; F2E0
        FCB    $CC,$E8,$10,$30,$10,$10,$00,$30,$00,$10,$C4,$CC,$F0,$0C,$30,$0C ; F2F0
        FCB    $10,$FC,$30,$FC,$10,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; F300
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; F310
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; F320
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; F330
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; F340
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; F350
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; F360
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; F370
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; F380
        FCB    $F3,$B2,$F3,$C7,$F3,$D4,$F3,$E1,$F3,$F6,$F4,$07,$F4,$1A,$F4,$25 ; F390
        FCB    $F4,$36,$F4,$47,$F4,$58,$F4,$69,$F4,$7A,$F4,$8B,$F4,$9C,$F4,$A9 ; F3A0
        FCB    $F4,$BE,$05,$8E,$BE,$EC,$1E,$8E,$C0,$FC,$1E,$0E,$C5,$FC,$06,$8E ; F3B0
        FCB    $C2,$0C,$1E,$0E,$C4,$0C,$06,$03,$8E,$C6,$00,$0E,$8E,$C8,$10,$0E ; F3C0
        FCB    $8E,$CA,$20,$0E,$03,$8E,$CC,$FD,$0F,$8E,$CE,$0D,$0F,$8E,$D0,$1D ; F3D0
        FCB    $0F,$05,$8E,$D2,$FB,$18,$8E,$D4,$0B,$18,$8E,$D6,$1B,$18,$0E,$D8 ; F3E0
        FCB    $FB,$00,$0E,$D9,$0B,$00,$04,$8F,$00,$02,$18,$0F,$0E,$02,$00,$8F ; F3F0
        FCB    $02,$12,$18,$0F,$12,$12,$00,$24,$F4,$12,$8F,$04,$0F,$09,$8F,$06 ; F400
        FCB    $0F,$08,$04,$18,$04,$00,$14,$18,$14,$00,$24,$F4,$12,$8F,$0A,$0F ; F410
        FCB    $16,$8F,$0C,$0F,$1A,$04,$0F,$0F,$00,$1E,$8F,$10,$00,$06,$0F,$13 ; F420
        FCB    $10,$1E,$8F,$14,$10,$06,$04,$0F,$17,$04,$28,$8F,$18,$04,$10,$0F ; F430
        FCB    $1B,$14,$28,$8F,$1C,$14,$10,$04,$8F,$1E,$01,$1C,$0F,$23,$01,$04 ; F440
        FCB    $8F,$20,$11,$1C,$0F,$22,$11,$04,$04,$8F,$24,$01,$1F,$0F,$29,$01 ; F450
        FCB    $07,$8F,$26,$11,$1F,$0F,$28,$11,$07,$04,$8F,$2A,$03,$1F,$0F,$2F ; F460
        FCB    $03,$07,$8F,$2C,$13,$1F,$0F,$2E,$13,$07,$04,$8F,$30,$FC,$1F,$0F ; F470
        FCB    $35,$FC,$07,$8F,$32,$0C,$1F,$0F,$34,$0C,$07,$04,$8F,$36,$06,$1C ; F480
        FCB    $0F,$3B,$06,$04,$8F,$38,$16,$1C,$0F,$3A,$16,$04,$03,$8F,$3C,$DC ; F490
        FCB    $10,$8F,$3E,$EC,$10,$8F,$40,$FC,$10,$05,$8F,$42,$F0,$20,$0F,$49 ; F4A0
        FCB    $F0,$08,$8F,$44,$00,$20,$0F,$48,$00,$08,$8F,$46,$10,$10,$89,$00 ; F4B0
        FCB    $00,$F0,$10,$00,$F0,$00,$00,$F0,$F0,$00,$00,$10,$00,$00,$00,$00 ; F4C0
        FCB    $00,$F0,$00,$10,$10,$00,$10,$00,$00,$10,$F0,$F4,$E7,$F4,$F2,$F4 ; F4D0
        FCB    $F9,$F5,$0C,$F5,$17,$F5,$22,$22,$F4,$EE,$8D,$62,$8D,$64,$F8,$10 ; F4E0
        FCB    $08,$10,$22,$F4,$EE,$8D,$66,$8D,$68,$24,$F5,$04,$8D,$6A,$0D,$6F ; F4F0
        FCB    $8D,$6C,$0D,$6E,$F8,$20,$F8,$08,$08,$20,$08,$08,$24,$F5,$04,$8D ; F500
        FCB    $70,$0D,$75,$8D,$72,$0D,$74,$24,$F5,$04,$8D,$76,$0D,$7B,$8D,$78 ; F510
        FCB    $0D,$7A,$24,$F5,$04,$8D,$7C,$0D,$81,$8D,$7E,$0D,$80,$F5,$39,$F5 ; F520
        FCB    $44,$F5,$4B,$F5,$52,$F5,$59,$F5,$60,$22,$F5,$40,$8D,$82,$8D,$84 ; F530
        FCB    $F8,$10,$08,$10,$22,$F5,$40,$8D,$86,$8D,$88,$22,$F5,$40,$8D,$8A ; F540
        FCB    $8D,$8C,$22,$F5,$40,$8D,$8E,$8D,$90,$22,$F5,$40,$8D,$92,$8D,$94 ; F550
        FCB    $84,$00,$00,$F8,$08,$00,$F8,$F8,$00,$08,$08,$00,$08,$F8,$F5,$A2 ; F560
        FCB    $F5,$A7,$F5,$AC,$F5,$B1,$F5,$B6,$F5,$BB,$F5,$C0,$F5,$C5,$F5,$CA ; F570
        FCB    $F5,$CF,$F5,$D4,$F5,$D9,$F5,$DE,$F5,$E3,$F5,$E8,$F5,$ED,$F5,$F2 ; F580
        FCB    $F5,$F7,$F5,$FC,$F6,$01,$F6,$06,$F6,$0B,$F6,$10,$F6,$15,$F6,$1A ; F590
        FCB    $F6,$1F,$01,$09,$A8,$00,$00,$01,$09,$A9,$00,$00,$01,$09,$AA,$00 ; F5A0
        FCB    $00,$01,$09,$AB,$00,$00,$01,$09,$AC,$00,$00,$01,$09,$AD,$00,$00 ; F5B0
        FCB    $01,$09,$AE,$00,$00,$01,$09,$AF,$00,$00,$01,$09,$B0,$00,$00,$01 ; F5C0
        FCB    $09,$B1,$00,$00,$01,$09,$B2,$00,$00,$01,$09,$B3,$00,$00,$01,$09 ; F5D0
        FCB    $B4,$00,$00,$01,$09,$B5,$00,$00,$01,$09,$B6,$00,$00,$01,$09,$B7 ; F5E0
        FCB    $00,$00,$01,$09,$B8,$00,$00,$01,$09,$B9,$00,$00,$01,$09,$BA,$00 ; F5F0
        FCB    $00,$01,$09,$BB,$00,$00,$01,$09,$BC,$00,$00,$01,$09,$BD,$00,$00 ; F600
        FCB    $01,$09,$BE,$00,$00,$01,$09,$BF,$00,$00,$01,$09,$C0,$00,$00,$01 ; F610
        FCB    $00,$00,$00,$00,$F6,$4E,$F6,$59,$F6,$64,$F6,$6B,$F6,$72,$F6,$79 ; F620
        FCB    $F6,$80,$F6,$87,$F6,$87,$F6,$8E,$F6,$95,$F6,$9C,$F6,$A3,$F6,$AC ; F630
        FCB    $F6,$B5,$F6,$C0,$F6,$C7,$F6,$D5,$F6,$DE,$F6,$E3,$F6,$EC,$22,$F6 ; F640
        FCB    $55,$09,$C1,$09,$C5,$F8,$00,$08,$00,$22,$F6,$60,$89,$C2,$09,$C4 ; F650
        FCB    $00,$08,$00,$F0,$22,$F6,$60,$89,$C6,$09,$CB,$22,$F6,$60,$89,$C8 ; F660
        FCB    $09,$CA,$22,$F6,$55,$09,$CC,$09,$CD,$22,$F6,$55,$09,$CE,$09,$CF ; F670
        FCB    $22,$F6,$55,$09,$D0,$09,$D1,$22,$F6,$55,$09,$D8,$09,$D9,$22,$F6 ; F680
        FCB    $55,$09,$DC,$09,$DD,$22,$F6,$55,$09,$E4,$09,$E5,$22,$F6,$55,$09 ; F690
        FCB    $DA,$09,$DB,$02,$09,$D3,$F8,$F8,$89,$D6,$08,$00,$02,$09,$E8,$F8 ; F6A0
        FCB    $F8,$89,$E6,$08,$00,$22,$F6,$BC,$89,$DE,$09,$E3,$00,$08,$00,$F0 ; F6B0
        FCB    $22,$F6,$BC,$89,$E0,$09,$E2,$84,$00,$00,$F8,$08,$00,$F8,$F8,$00 ; F6C0
        FCB    $08,$08,$00,$08,$F8,$02,$09,$DC,$F8,$00,$09,$DB,$08,$00,$01,$09 ; F6D0
        FCB    $DC,$00,$00,$02,$09,$DA,$F8,$00,$09,$DB,$09,$00,$01,$09,$DB,$00 ; F6E0
        FCB    $00,$F7,$2F,$F7,$34,$F7,$39,$F7,$3E,$F7,$43,$F7,$48,$F7,$4D,$F7 ; F6F0
        FCB    $52,$F7,$57,$F7,$5C,$F7,$61,$F7,$66,$F7,$6B,$F7,$70,$F7,$75,$F7 ; F700
        FCB    $7A,$F7,$7F,$F7,$84,$F7,$89,$F7,$8E,$F7,$93,$F7,$98,$F7,$9D,$F7 ; F710
        FCB    $A2,$F7,$A7,$F7,$AC,$F7,$B1,$F7,$BC,$F7,$C3,$F7,$CA,$F7,$D1,$01 ; F720
        FCB    $0E,$7E,$00,$00,$01,$0E,$82,$00,$00,$01,$0E,$86,$00,$00,$01,$0E ; F730
        FCB    $8A,$00,$00,$01,$0E,$8E,$00,$00,$01,$0E,$7F,$00,$00,$01,$0E,$83 ; F740
        FCB    $00,$00,$01,$0E,$87,$00,$00,$01,$0E,$8B,$00,$00,$01,$0E,$8F,$00 ; F750
        FCB    $00,$01,$0E,$92,$00,$00,$01,$0E,$80,$00,$00,$01,$0E,$84,$00,$00 ; F760
        FCB    $01,$0E,$88,$00,$00,$01,$0E,$8C,$00,$00,$01,$0E,$90,$00,$00,$01 ; F770
        FCB    $0E,$93,$00,$00,$01,$0E,$81,$00,$00,$01,$0E,$85,$00,$00,$01,$0E ; F780
        FCB    $89,$00,$00,$01,$0E,$8D,$00,$00,$01,$0E,$91,$00,$00,$01,$0E,$7D ; F790
        FCB    $00,$00,$01,$0E,$AA,$00,$00,$01,$0E,$94,$00,$00,$01,$0E,$95,$00 ; F7A0
        FCB    $00,$22,$F7,$B8,$8E,$96,$8E,$9A,$F8,$00,$08,$00,$22,$F7,$B8,$8E ; F7B0
        FCB    $9E,$8E,$A2,$22,$F7,$B8,$8E,$98,$8E,$9C,$22,$F7,$B8,$8E,$A0,$8E ; F7C0
        FCB    $A4,$22,$F7,$B8,$8E,$A6,$8E,$A8,$F8,$06,$F8,$0B,$F8,$10,$F8,$15 ; F7D0
        FCB    $F8,$1A,$F8,$1F,$F8,$24,$F8,$29,$F8,$2E,$F8,$33,$F8,$38,$F8,$3D ; F7E0
        FCB    $F8,$42,$F8,$47,$F8,$4C,$F8,$51,$F8,$56,$F8,$5B,$F8,$60,$F8,$69 ; F7F0
        FCB    $F8,$72,$F8,$77,$F8,$7C,$01,$00,$E7,$00,$00,$01,$00,$E8,$00,$00 ; F800
        FCB    $01,$00,$E9,$00,$00,$01,$00,$EA,$00,$00,$01,$00,$EB,$00,$00,$01 ; F810
        FCB    $00,$EC,$00,$00,$01,$00,$ED,$00,$00,$01,$00,$EE,$00,$00,$01,$00 ; F820
        FCB    $EF,$00,$00,$01,$00,$F0,$00,$00,$01,$00,$F1,$00,$00,$01,$00,$F2 ; F830
        FCB    $00,$00,$01,$00,$F3,$00,$00,$01,$00,$F4,$00,$00,$01,$00,$F5,$00 ; F840
        FCB    $00,$01,$00,$F6,$00,$00,$01,$00,$F7,$00,$00,$01,$80,$F8,$00,$10 ; F850
        FCB    $02,$00,$FA,$F8,$08,$00,$FB,$08,$08,$02,$00,$FE,$08,$18,$00,$FF ; F860
        FCB    $00,$08,$01,$80,$FC,$00,$10,$01,$03,$F7,$00,$10,$02,$0A,$AE,$F8 ; F870
        FCB    $08,$0A,$AF,$08,$08,$F8,$87,$03,$86,$FA,$F0,$00,$86,$FC,$00,$00 ; F880
        FCB    $86,$FE,$10,$00,$F8,$A0,$F8,$B5,$F8,$D0,$F8,$DF,$F8,$EE,$F8,$FD ; F890
        FCB    $05,$8E,$46,$E0,$F0,$8E,$48,$F0,$F0,$8E,$4A,$00,$F0,$8E,$4C,$10 ; F8A0
        FCB    $F0,$8E,$4E,$20,$F0,$26,$F8,$C4,$0E,$5C,$0E,$5D,$0E,$5D,$0E,$5D ; F8B0
        FCB    $0E,$5D,$0E,$45,$DA,$08,$EA,$08,$FA,$08,$0A,$08,$1A,$08,$2A,$08 ; F8C0
        FCB    $26,$F8,$C4,$0E,$50,$0E,$54,$0E,$54,$0E,$54,$0E,$54,$0E,$58,$26 ; F8D0
        FCB    $F8,$C4,$0E,$51,$0E,$55,$0E,$55,$0E,$55,$0E,$55,$0E,$59,$26,$F8 ; F8E0
        FCB    $C4,$0E,$52,$0E,$56,$0E,$56,$0E,$56,$0E,$56,$0E,$5A,$26,$F8,$C4 ; F8F0
        FCB    $0E,$53,$0E,$57,$0E,$57,$0E,$57,$0E,$57,$0E,$5B,$F9,$14,$F9,$1F ; F900
        FCB    $F9,$26,$F9,$2D,$22,$F9,$1B,$0A,$F4,$0A,$F6,$F8,$00,$08,$00,$22 ; F910
        FCB    $F9,$1B,$0A,$F5,$0A,$F7,$22,$F9,$1B,$0A,$F9,$0A,$F8,$09,$0A,$FA ; F920
        FCB    $F8,$48,$0A,$FA,$F8,$38,$0A,$FA,$F8,$28,$8A,$FC,$F8,$10,$0A,$FB ; F930
        FCB    $08,$48,$0A,$FB,$08,$38,$0A,$FB,$08,$28,$0A,$FB,$08,$18,$0A,$FE ; F940
        FCB    $08,$08,$F9,$5A,$F9,$67,$F9,$80,$F9,$9D,$03,$82,$C6,$F0,$00,$82 ; F950
        FCB    $C8,$00,$00,$82,$CA,$10,$00,$06,$82,$CC,$F0,$08,$02,$D5,$F0,$F0 ; F960
        FCB    $82,$CE,$00,$18,$82,$D0,$00,$F8,$82,$D2,$10,$08,$02,$D4,$10,$F0 ; F970
        FCB    $07,$82,$D6,$F0,$10,$82,$D8,$F0,$F0,$82,$DA,$00,$10,$82,$DC,$00 ; F980
        FCB    $F0,$82,$DE,$10,$10,$82,$E0,$10,$F0,$02,$C5,$20,$E8,$04,$02,$E6 ; F990
        FCB    $E8,$08,$82,$E2,$F8,$00,$82,$E4,$08,$00,$02,$E7,$18,$08,$F9,$B4 ; F9A0
        FCB    $F9,$D5,$F9,$FE,$08,$8E,$5E,$08,$00,$8E,$64,$18,$00,$0E,$71,$28 ; F9B0
        FCB    $F8,$8E,$60,$F0,$F0,$0E,$62,$F0,$D8,$0E,$63,$E0,$D8,$0E,$77,$D8 ; F9C0
        FCB    $D8,$0E,$7C,$C8,$D0,$0A,$8E,$66,$10,$F8,$8E,$68,$20,$F8,$8E,$6A ; F9D0
        FCB    $D8,$E0,$8E,$6C,$E8,$F0,$0E,$70,$E8,$D8,$8E,$6E,$F8,$F0,$0E,$77 ; F9E0
        FCB    $C8,$D0,$0E,$77,$B8,$C8,$0E,$77,$A8,$C0,$0E,$7C,$98,$B8,$08,$8E ; F9F0
        FCB    $78,$10,$00,$8E,$7A,$20,$00,$8E,$72,$E8,$F0,$0E,$76,$E8,$D8,$8E ; FA00
        FCB    $74,$F8,$F0,$0E,$77,$D8,$D8,$0E,$77,$C8,$D0,$0E,$7C,$B8,$C8,$FA ; FA10
        FCB    $25,$FA,$56,$FA,$6F,$0C,$82,$46,$E8,$50,$82,$48,$E8,$30,$82,$4A ; FA20
        FCB    $E8,$10,$82,$4C,$F8,$50,$82,$4E,$F8,$30,$82,$50,$F8,$10,$C2,$4C ; FA30
        FCB    $08,$50,$C2,$4E,$08,$30,$C2,$50,$08,$10,$C2,$46,$18,$50,$C2,$48 ; FA40
        FCB    $18,$30,$C2,$4A,$18,$10,$06,$82,$3A,$E8,$50,$82,$3C,$E8,$30,$82 ; FA50
        FCB    $3E,$E8,$10,$C2,$3A,$18,$50,$C2,$3C,$18,$30,$C2,$3E,$18,$10,$06 ; FA60
        FCB    $82,$40,$E8,$50,$82,$42,$E8,$30,$82,$44,$E8,$10,$C2,$40,$18,$50 ; FA70
        FCB    $C2,$42,$18,$30,$C2,$44,$18,$10,$FA,$8C,$FA,$B5,$0A,$02,$EC,$F0 ; FA80
        FCB    $48,$02,$EC,$F0,$38,$82,$EC,$F0,$20,$02,$F2,$F0,$08,$82,$E8,$00 ; FA90
        FCB    $40,$82,$EE,$00,$20,$02,$F3,$00,$08,$82,$EA,$10,$40,$82,$F0,$10 ; FAA0
        FCB    $20,$02,$F4,$10,$08,$06,$82,$F6,$F0,$40,$82,$F8,$F0,$20,$02,$F5 ; FAB0
        FCB    $F0,$08,$82,$FA,$10,$40,$82,$FC,$10,$20,$02,$FE,$10,$08,$FA,$D6 ; FAC0
        FCB    $FA,$DD,$FA,$EE,$FA,$FB,$C2,$8A,$A0,$F8,$10,$08,$10,$04,$0E,$DC ; FAD0
        FCB    $F8,$18,$0E,$DA,$F8,$08,$0E,$DE,$08,$18,$0E,$DB,$08,$08,$03,$0D ; FAE0
        FCB    $FB,$00,$38,$0D,$FC,$00,$28,$8E,$DE,$00,$10,$03,$0D,$FD,$00,$38 ; FAF0
        FCB    $0D,$FE,$00,$28,$8E,$DC,$00,$10,$FB,$16,$FB,$1F,$FB,$28,$FB,$35 ; FB00
        FCB    $FB,$50,$FB,$5F,$FB,$82,$02,$0E,$DA,$F8,$08,$0E,$DB,$08,$08,$02 ; FB10
        FCB    $8E,$DC,$F8,$10,$8E,$DE,$08,$10,$03,$8E,$E8,$08,$F0,$0E,$EB,$18 ; FB20
        FCB    $F8,$0E,$EC,$18,$E8,$26,$FB,$44,$0E,$F1,$8E,$F2,$0E,$F5,$8E,$F6 ; FB30
        FCB    $8E,$F8,$0E,$FA,$08,$F8,$08,$E0,$18,$F8,$18,$E0,$28,$F0,$28,$D8 ; FB40
        FCB    $26,$FB,$44,$0E,$E3,$8E,$E4,$0E,$E7,$8E,$E8,$8E,$EA,$0E,$EC,$28 ; FB50
        FCB    $FB,$72,$8E,$EE,$0E,$FB,$8E,$F0,$8E,$F2,$8E,$F4,$8E,$F6,$8E,$F8 ; FB60
        FCB    $0E,$FA,$08,$F0,$08,$D8,$18,$F0,$18,$D0,$28,$F0,$28,$D0,$38,$E0 ; FB70
        FCB    $38,$C8,$28,$FB,$72,$8E,$E0,$0E,$ED,$8E,$E2,$8E,$E4,$8E,$E6,$8E ; FB80
        FCB    $E8,$8E,$EA,$0E,$EC,$FB,$9D,$FB,$CE,$FB,$FF,$FC,$34,$0C,$85,$EC ; FB90
        FCB    $F0,$40,$05,$F2,$F0,$28,$05,$F2,$F0,$18,$05,$F4,$F0,$08,$85,$EE ; FBA0
        FCB    $00,$40,$05,$EF,$00,$28,$05,$EF,$00,$18,$05,$F5,$00,$08,$85,$F0 ; FBB0
        FCB    $10,$40,$05,$F1,$10,$28,$05,$F1,$10,$18,$05,$F6,$10,$08,$0C,$85 ; FBC0
        FCB    $EC,$F0,$40,$05,$F2,$F0,$28,$05,$F2,$F0,$18,$05,$F4,$F0,$08,$85 ; FBD0
        FCB    $EE,$00,$40,$05,$EF,$00,$28,$05,$EF,$00,$18,$05,$F5,$00,$08,$85 ; FBE0
        FCB    $EA,$10,$40,$05,$EB,$10,$28,$05,$EB,$10,$18,$05,$F3,$10,$08,$0D ; FBF0
        FCB    $85,$EC,$F0,$40,$05,$F2,$F0,$28,$05,$F2,$F0,$18,$05,$F4,$F0,$08 ; FC00
        FCB    $85,$F8,$00,$40,$05,$F9,$00,$28,$05,$F9,$00,$18,$05,$F7,$00,$08 ; FC10
        FCB    $05,$FA,$10,$48,$05,$FB,$10,$38,$05,$FB,$10,$28,$05,$FB,$10,$18 ; FC20
        FCB    $05,$FE,$10,$08,$08,$85,$FC,$F0,$40,$05,$FD,$F0,$28,$05,$FD,$F0 ; FC30
        FCB    $18,$05,$FF,$F0,$08,$85,$FA,$00,$40,$05,$FB,$00,$28,$05,$FB,$00 ; FC40
        FCB    $18,$05,$FE,$00,$08,$FC,$57,$06,$0B,$F7,$D8,$F0,$0B,$F8,$E8,$F0 ; FC50
        FCB    $8B,$FA,$F8,$08,$0B,$F9,$F8,$F0,$8B,$FC,$08,$08,$0B,$FE,$18,$10 ; FC60
        FCB    $FC,$7A,$FC,$BF,$FC,$F4,$FD,$35,$FD,$66,$11,$0F,$4A,$F0,$48,$0F ; FC70
        FCB    $4A,$F0,$38,$0F,$4A,$F0,$28,$0F,$4A,$F0,$18,$0F,$4A,$F0,$08,$0F ; FC80
        FCB    $68,$F0,$F8,$0F,$4A,$00,$48,$0F,$4B,$00,$38,$0F,$4C,$00,$28,$0F ; FC90
        FCB    $4D,$00,$18,$0F,$4A,$00,$08,$0F,$69,$00,$F8,$0F,$4A,$10,$48,$0F ; FCA0
        FCB    $4A,$10,$38,$0F,$4A,$10,$28,$0F,$4A,$10,$18,$0F,$4A,$10,$08,$0D ; FCB0
        FCB    $8F,$4E,$F0,$40,$8F,$50,$F0,$20,$0F,$59,$F0,$08,$0F,$6A,$F0,$F8 ; FCC0
        FCB    $8F,$52,$00,$40,$8F,$54,$00,$20,$0F,$5A,$00,$08,$0F,$6B,$00,$F8 ; FCD0
        FCB    $0F,$4A,$10,$48,$0F,$56,$10,$38,$8F,$57,$10,$20,$0F,$4A,$10,$08 ; FCE0
        FCB    $0F,$6C,$10,$F8,$10,$0F,$4E,$F0,$48,$0F,$5B,$F0,$38,$8F,$5C,$F0 ; FCF0
        FCB    $20,$0F,$5E,$F0,$08,$8F,$6E,$F0,$F0,$0F,$5F,$00,$48,$0F,$60,$00 ; FD00
        FCB    $58,$0F,$63,$00,$18,$0F,$64,$00,$08,$0F,$6D,$00,$F8,$0F,$61,$10 ; FD10
        FCB    $48,$0F,$62,$10,$38,$0F,$65,$10,$28,$0F,$66,$10,$18,$0F,$67,$10 ; FD20
        FCB    $08,$8F,$70,$10,$F0,$0C,$0F,$4E,$F0,$48,$8F,$72,$F0,$30,$8F,$74 ; FD30
        FCB    $F0,$10,$8F,$80,$F0,$F0,$8F,$76,$00,$40,$8F,$78,$00,$20,$0F,$7F ; FD40
        FCB    $00,$08,$8F,$82,$00,$F0,$8F,$7A,$10,$40,$8F,$7C,$10,$20,$0F,$7E ; FD50
        FCB    $10,$08,$8F,$84,$10,$F0,$C3,$8F,$80,$F0,$F0,$00,$F0,$10,$F0,$FD ; FD60
        FCB    $81,$FD,$8A,$FD,$8F,$FD,$98,$FD,$9D,$FD,$A2,$FD,$A7,$FD,$AC,$FD ; FD70
        FCB    $B1,$02,$04,$F9,$00,$00,$02,$FF,$00,$D8,$01,$03,$FD,$00,$00,$02 ; FD80
        FCB    $84,$FA,$F8,$00,$84,$FC,$08,$00,$01,$03,$F9,$00,$00,$01,$03,$FA ; FD90
        FCB    $00,$00,$01,$03,$FB,$00,$00,$01,$03,$FC,$00,$00,$01,$03,$FD,$00 ; FDA0
        FCB    $00,$01,$03,$FE,$00,$00,$FD,$B8,$09,$03,$E8,$F0,$08,$03,$E9,$00 ; FDB0
        FCB    $08,$03,$EA,$10,$08,$03,$E8,$00,$18,$03,$E9,$10,$18,$03,$EA,$20 ; FDC0
        FCB    $18,$03,$E8,$10,$28,$03,$E9,$20,$28,$03,$EA,$30,$28,$FE,$11,$FE ; FDD0
        FCB    $20,$FE,$25,$FE,$32,$FE,$4F,$FE,$6A,$FE,$79,$FE,$98,$FE,$A9,$FE ; FDE0
        FCB    $B4,$FE,$BC,$FE,$C1,$FE,$C9,$FE,$F4,$FF,$1B,$FF,$3A,$FF,$4B,$FF ; FDF0
        FCB    $62,$FF,$77,$FF,$88,$FF,$99,$FF,$B4,$FF,$C3,$FF,$C8,$FF,$CD,$FF ; FE00
        FCB    $D6,$23,$FE,$1A,$8F,$CA,$8F,$CC,$0F,$D9,$00,$30,$00,$10,$10,$30 ; FE10
        FCB    $E3,$8F,$CE,$FE,$1A,$03,$8F,$D4,$00,$10,$8F,$D6,$10,$20,$0F,$D8 ; FE20
        FCB    $10,$08,$07,$AF,$E2,$08,$20,$2F,$E7,$08,$08,$AF,$E4,$18,$20,$2F ; FE30
        FCB    $E6,$18,$08,$8F,$DE,$00,$20,$0F,$E0,$00,$08,$0F,$DD,$10,$28,$26 ; FE40
        FCB    $FE,$5E,$AF,$E8,$A7,$02,$A7,$04,$A7,$06,$8F,$DA,$0F,$DC,$F8,$30 ; FE50
        FCB    $F8,$10,$08,$30,$08,$10,$FC,$2E,$FC,$16,$26,$FE,$5E,$AF,$E8,$A7 ; FE60
        FCB    $10,$A7,$04,$A7,$12,$8F,$DA,$0F,$DC,$27,$FE,$8A,$AF,$EA,$A7,$0A ; FE70
        FCB    $27,$0C,$2F,$E1,$A7,$0E,$8F,$DA,$0F,$DC,$F8,$30,$F8,$10,$08,$38 ; FE80
        FCB    $08,$28,$08,$10,$FD,$2E,$FD,$16,$27,$FE,$8A,$AF,$EA,$A7,$14,$27 ; FE90
        FCB    $0C,$2F,$E1,$A7,$16,$8F,$DA,$0F,$DC,$C4,$83,$48,$F8,$30,$F8,$10 ; FEA0
        FCB    $08,$30,$08,$10,$A4,$83,$FE,$AC,$48,$50,$4C,$52,$E4,$83,$54,$FE ; FEB0
        FCB    $AC,$A4,$83,$FE,$AC,$54,$5C,$58,$5E,$2A,$FE,$E0,$1F,$EC,$9F,$F4 ; FEC0
        FCB    $1F,$EF,$1F,$F0,$9F,$F6,$1F,$F3,$83,$48,$83,$50,$83,$4C,$83,$52 ; FED0
        FCB    $0A,$38,$0A,$20,$0A,$08,$1A,$38,$1A,$20,$1A,$08,$F8,$30,$F8,$10 ; FEE0
        FCB    $08,$30,$08,$10,$29,$FF,$09,$1F,$EC,$9F,$F4,$1F,$EF,$1F,$F0,$9F ; FEF0
        FCB    $F6,$1F,$F3,$87,$F2,$87,$F4,$87,$F6,$0A,$38,$0A,$20,$0A,$08,$1A ; FF00
        FCB    $38,$1A,$20,$1A,$08,$08,$30,$08,$10,$18,$30,$27,$FF,$2C,$9F,$EC ; FF10
        FCB    $9F,$EE,$9F,$F0,$9F,$F2,$87,$F8,$87,$FA,$87,$FC,$0A,$30,$0A,$10 ; FF20
        FCB    $1A,$30,$1A,$10,$08,$30,$08,$10,$18,$30,$27,$FF,$2C,$9F,$EC,$9F ; FF30
        FCB    $EE,$9F,$F0,$9F,$F2,$87,$F2,$87,$F4,$87,$F6,$2A,$FE,$E0,$0F,$EC ; FF40
        FCB    $8F,$F4,$0F,$EF,$0F,$F0,$8F,$F6,$0F,$F3,$83,$48,$83,$50,$83,$4C ; FF50
        FCB    $83,$52,$29,$FF,$09,$0F,$EC,$8F,$F4,$0F,$EF,$0F,$F0,$8F,$F6,$0F ; FF60
        FCB    $F3,$87,$F2,$87,$F4,$87,$F6,$27,$FF,$2C,$8F,$EC,$8F,$EE,$8F,$F0 ; FF70
        FCB    $8F,$F2,$87,$F8,$87,$FA,$87,$FC,$27,$FF,$2C,$8F,$EC,$8F,$EE,$8F ; FF80
        FCB    $F0,$8F,$F2,$87,$F2,$87,$F4,$87,$F6,$26,$FF,$A8,$1F,$EC,$9F,$F4 ; FF90
        FCB    $1F,$EF,$1F,$F0,$9F,$F6,$1F,$F3,$F8,$38,$F8,$20,$F8,$08,$08,$38 ; FFA0
        FCB    $08,$20,$08,$08,$26,$FF,$A8,$0F,$EC,$8F,$F4,$0F,$EF,$0F,$F0,$8F ; FFB0
        FCB    $F6,$0F,$F3,$01,$07,$FE,$00,$00,$01,$07,$FF,$00,$00,$02,$18,$00 ; FFC0
        FCB    $F8,$00,$18,$01,$08,$00,$02,$08,$02,$F8,$00,$08,$03,$08,$00,$00 ; FFD0
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$C0,$00,$C0,$01,$C0,$02 ; FFE0

* Vectors: reserved, SWI3, SWI2, FIRQ, IRQ, SWI, NMI, RESET. The unused ones restart the program.
        FDB    snd_reset                ; FFF0  reserved
        FDB    snd_reset                ; FFF2  SWI3
        FDB    snd_reset                ; FFF4  SWI2
        FDB    snd_firq_timer           ; FFF6  FIRQ
        FDB    snd_irq_latch            ; FFF8  IRQ
        FDB    snd_reset                ; FFFA  SWI
        FDB    snd_reset                ; FFFC  NMI
        FDB    snd_reset                ; FFFE  RESET
