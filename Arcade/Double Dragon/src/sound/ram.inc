* Hardware registers and RAM variables

cmd_cur                 EQU    $0000   ; command being executed, 0 = idle
chan_cmd                EQU    $0002   ; 8 bytes, number of the song or effect that owns each YM2151 channel, 0 = free; channels 0-6 music, 7 effects
chan_cmd_6              EQU    $0008
chan_cmd_7              EQU    $0009
cmd_pending             EQU    $000A   ; written by the sound latch IRQ, taken by snd_dispatch
seq_base                EQU    $000B   ; 8 words, start of the sequence of each track
seq_base_7              EQU    $0019   ; entry of channel 7
seq_pos                 EQU    $001B   ; 8 words, displacement of the next event from seq_base
trk_timer               EQU    $002B   ; 8 records of 4 bytes: prescaler (counts up to 0), prescaler reload = tempo, ticks left, event due (b7 = key off due)
trk_ticks               EQU    $002D   ; trk_timer+2, ticks until the next event
trk_due                 EQU    $002E   ; trk_timer+3, nonzero = event due, b7 = gate time over
cur_chan                EQU    $004B   ; channel being processed
fx_prio                 EQU    $004D   ; only used by the unreachable effect player at $8097
jump_ptr                EQU    $004E   ; word for the indirect jump of the track command dispatcher
jump_ptr_lo             EQU    $004F
chan_con                EQU    $0050   ; 8 bytes, YM2151 algorithm (low 3 bits of register $20)
cur_con                 EQU    $0058   ; algorithm of the current channel
chan_transpose          EQU    $0059   ; 8 bytes, signed, added to every note
track_count             EQU    $0061
inv_tmp                 EQU    $0063
adpcm0_prio             EQU    $0064   ; priority of the sample on ADPCM chip 0
adpcm1_prio             EQU    $0065   ; priority of the sample on ADPCM chip 1
new_prio                EQU    $0066
cur_tempo               EQU    $0067   ; tempo byte of the song header; also a scratch copy of a prescaler reload
raw_note                EQU    $006B   ; only used by the unreachable player at $85C0
chan_raw                EQU    $006C   ; 8 bytes, only used by the unreachable players
timer_hold              EQU    $0074   ; nonzero = the FIRQ does not advance the track timers
gate_timer              EQU    $0076   ; 8 records of 3 bytes: prescaler (counts up to 0), prescaler reload, ticks until key off
loop_a_mark             EQU    $008E   ; 8 words, seq_pos behind command 80
loop_b_mark             EQU    $009E   ; 8 words, seq_pos behind command 81
loop_a_n                EQU    $00AE   ; 8 bytes, passes left of loop A, 0 = loop not started
loop_b_n                EQU    $00BE   ; 8 bytes, passes left of loop B
op_level                EQU    $00CE   ; 8 records of 4 bytes, loudness per operator in the order M1 M2 C1 C2; total level register = (255 - value) / 2
op_vel_curve            EQU    $00EE   ; 8 records of 4 bytes, velocity curve 0-7 per operator
IO_SOUNDLATCH           EQU    $1000
IO_ADPCM_STATUS         EQU    $1800
IO_YM_ADDR              EQU    $2800
IO_YM_DATA              EQU    $2801
IO_ADPCM0_START         EQU    $3800
IO_ADPCM1_START         EQU    $3801
IO_ADPCM0_END           EQU    $3802
IO_ADPCM1_END           EQU    $3803
IO_ADPCM0_POS           EQU    $3804
IO_ADPCM1_POS           EQU    $3805
IO_ADPCM0_STOP          EQU    $3806
IO_ADPCM1_STOP          EQU    $3807
