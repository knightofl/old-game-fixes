# Jump Timing Fix (variant b) — 6502 Analysis (Original vs. Patched)

[English](#english) | [한국어](#한국어)

> **Variant b.** This document describes the optional **`430b_Donkey_Kong_FIX_b.dsk`** (patch `Donkey_Kong_Apple2_v1.0b.ips`). It differs from the main version (`JUMP_TIMING.md`) only in the fall profile at the end of the jump (V table index 11–20): the main version ends the fall with `1, 1`, this variant ends it with `2, 2, 2, 2, 2, 3`. Everything else (rise, hang time, horizontal table, air time, jump routine) is the same.
>
> **변형 b.** 이 문서는 선택용 **`430b_Donkey_Kong_FIX_b.dsk`**(패치 `Donkey_Kong_Apple2_v1.0b.ips`)를 설명합니다. 기본 버전(`JUMP_TIMING.md`)과 다른 점은 점프 끝부분의 낙하 속도열(V 테이블 인덱스 11~20)뿐입니다. 기본 버전은 낙하를 `1, 1`로 끝내고, 이 변형은 `2, 2, 2, 2, 2, 3`으로 끝냅니다. 나머지(상승, 정점 체공, 가로 테이블, 체공 시간, 점프 루틴)는 같습니다.

---

## English

### Summary

The original Apple II *Donkey Kong* jump follows a **constant-velocity triangle**: Mario rises 2 rows per frame, then falls 2 rows per frame, and moves forward only in the middle of the arc. It looks like a straight "up, then sideways, then down" motion instead of a ballistic jump.

The fix changes **only two 27-byte data tables**. The jump routine's machine code is **byte-for-byte identical** to the original.

| Property | Original | Patched | Changed? |
|---|---|---|---|
| Air time (flat ground) | 21 frames | 21 frames | No |
| Apex height | 16 rows | 16 rows | No |
| Forward travel (full jump) | 14 steps (4 byte-columns = 28 px) | 14 steps | No |
| Frames spent at the apex (max height) | 2 | **4** | Yes |
| Rise profile (rows/frame) | 1, 2, 2, 2, 2, 2, 2, 1, 1 (constant) | 3, 3, 2, 2, 2, 1, 1, 1, 1 (decelerating) | Yes |
| Fall profile (rows/frame) | 1, 1, 2, 2, 2, 2, 2, 2, 1, 1 (constant) | 0, 1, 1, 1, 2, 2, 2, 2, 2, 3 (accelerating) | Yes |
| Forward motion | None for the first 5 frames, then 1–2 steps/frame | Spread evenly from frame 0 | Yes |

So the jump clears the same obstacles and, on flat ground, lands in the same place, but the arc is now gravity-like: fast launch, a short hang at the top, accelerating descent, and forward motion from the first frame.

> **Note on "time".** A frame here is one pass through the game's main loop. The Apple II version has no frame-rate lock, so wall-clock jump duration depends on how much work the loop does (for example, many rolling barrels make every frame longer). This is original behaviour and is not changed.

### Where the jump lives

All addresses are in the 6502 memory image after the game's custom loader has copied the disk to `$0800–$9FFF` and jumped to `$4000`.

| Item | Address | `.dsk` file offset |
|---|---|---|
| Jump routine (unchanged) | `$4EBC–$4F69` | — |
| Horizontal-steps table (`H`) | `$8118–$8132` (27 bytes) | `0x7618` |
| Vertical-delta table (`V`) | `$8133–$814D` (27 bytes) | `0x7633` |

The loader reads track 14 from sector 15 downward, so a memory page `$xx00` is not at a simple linear file offset. Use the offsets above, or compute: for `a >= $0800`, `k = (a >> 8) - 8`, `sector = 15 - k` (while negative: `sector += 16`, `track -= 1`, starting from track 14), file offset = `(track * 16 + sector) * 256 + (a & $FF)`.

### How the routine works

Annotated disassembly of the **original** code. The patched disk contains the same instructions at the same addresses. Zero-page names are inferred from the code and in-game observation.

```
        ; $11 = jump frame index (0..26)     $07 = facing (0 = left, else right)
        ; $03 = Mario X (byte column)        $06 = Mario Y (row, grows downward)
        ; $02 = pixel-shift phase (0..6)     $12 = blocked flag     $0E = scratch
4EBC  LDX $11
4EBE  LDA $8118,X        ; H[frame] = number of horizontal steps this frame
4EC1  STA $0E
4EC3  LDA $04 : STA $03  ; restore working position from saved position
4EC7  LDA $05 : STA $06
4ECB  LDA $1D : STA $EB  ; sprite pointer for the jump frame
4ECF  LDA $1E : STA $EC
4ED3  LDA $07
4ED5  BNE $4EE1          ; facing right -> right-hand loop
        ; --- facing left ---
4ED7  JSR $4F85          ;   select left-facing sprite frame
4EDA  LDA $12 : BEQ $4EEB
4EDE  JMP $4F03          ;   blocked -> skip horizontal movement
4EEB  LDA $0E : BEQ $4F03
4EEF  JSR $4F6C          ;   one step left  (2 px)
4EF2  DEC $0E
4EF4  JMP $4EEB          ;   repeat H[frame] times
        ; --- facing right ---
4EE1  JSR $4FCC          ;   select right-facing sprite frame
4EE4  LDA $12 : BEQ $4EF7
4EE8  JMP $4F03
4EF7  LDA $0E : BEQ $4F03
4EFB  JSR $4FB1          ;   one step right (2 px)
4EFE  DEC $0E
4F00  JMP $4EF7

        ; --- vertical movement ---
4F03  LDX $11
4F05  LDA $8133,X        ; V[frame] = rows to move this frame
4F08  STA $0E
4F0A  CPX #$0B           ; frames 0..10  -> rising
4F0C  BCS $4F19
4F0E  LDA $0E : BEQ $4F24
4F12  DEC $06            ;   Y -= 1 (up)
4F14  DEC $0E
4F16  JMP $4F0E
4F19  LDA $0E : BEQ $4F24 ; frames 11..26 -> falling
4F1D  INC $06            ;   Y += 1 (down)
4F1F  DEC $0E
4F21  JMP $4F19

4F24  LDA #$10 : STA $08 ; sprite height 16 rows
4F28  LDA #$03 : STA $58 ; sprite width 3 bytes
4F2C  LDA $57 : BEQ $4F36
4F30  INC $58            ; carrying the hammer: 4 bytes wide, 20 rows
4F32  LDA #$14 : STA $08
4F36  INC $11            ; next frame
4F38  LDA $11
4F3A  CMP #$1B           ; 27 frames done?
4F3C  BNE $4F51
4F3E  LDA #$00           ; end of jump: clear jump state
4F40  STA $11 : STA $10 : STA $12 : STA $B5
4F48  LDA #$03 : STA $9E : STA $BB
4F4E  JMP $4813          ; back to the main loop
4F51  LDX $11
4F53  LDA $8724,X        ; (original) per-frame jump-sound pitch
4F56  STA $00
4F58  LDA #$03 : STA $01 ; duration 3 units (about 7.5 ms)
4F5C  JSR $7DE7          ; speaker routine
4F5F  LDX #$00 : LDY #$03
4F63  INX : BNE $4F63    ; short pacing delay
4F66  DEY : BNE $4F63
4F69  JMP $4813
```

Key points:

- The index `$11` runs 0–26. The comparison `CPX #$0B` fixes the split: **frames 0–10 move Y up, frames 11–26 move Y down**. The patch keeps this split.
- Frames 0–20 form the jump itself: the up and down totals are both 16 rows, so Mario returns to launch height at index 20. A normal jump on flat ground ends there: the ground-contact flag `$13` is set by the collision routines at `$4A34` / `$4A0D`, and the landing code at `$4967–$497E` clears the jump state (`$11`, `$10`, `$12`, `$B5` = 0). In the simulator the index reaches 21 and is then reset to 0. (A second landing path at `$4945–$4964` is used when the flag is set during the first frames of the jump; it requires index ≥ 4.)
- Frames 21–26 are only reached if Mario is still airborne after returning to launch height (for example, jumping off a ledge). They move Mario further down.
- The horizontal table is consumed one *step* at a time; each step is a 2-pixel move implemented by the 7-phase shift counter `$02` (see `$4F6C` and `$4FB1`).

### Why identical code gives a different jump

The jump routine contains no timing or physics constants of its own. Every frame it only does two table look-ups (`LDA $8118,X` and `LDA $8133,X`, where `X` is the frame index) and then moves Mario by the numbers it finds. Changing the numbers in the tables therefore changes the whole motion, while the instructions stay exactly as they were. In the patched disk, the bytes of the routine (`$4EBC–$4F52`) are identical to the original, and in the same address range 10 of the 27 `H` bytes and 15 of the 27 `V` bytes differ.

Worked example for frame index 0 (the first frame after take-off), same instructions, different table values:

```
                      original            patched
LDA $8118,X           A = $00 (H[0])      A = $01 (H[0])    ; horizontal steps
 -> step loop         0 steps             1 step  (2 px forward)
LDA $8133,X           A = $01 (V[0])      A = $03 (V[0])    ; rows to rise
 -> DEC $06 loop      Y -= 1              Y -= 3
```

The same data in assembler form (as it appears in the game image):

```
; ORIGINAL H_STEPS  ; $8118
        .BYTE $00,$00,$00,$00,$00,$01,$01,$01,$01
        .BYTE $02,$01,$02,$01,$01,$01,$01,$00,$00
        .BYTE $00,$00,$00,$01,$00,$00,$00,$00,$00
; PATCHED  H_STEPS  ; $8118
        .BYTE $01,$00,$01,$00,$01,$01,$00,$01,$01
        .BYTE $00,$01,$00,$01,$01,$00,$01,$01,$00
        .BYTE $01,$00,$01,$01,$00,$00,$00,$00,$00

; ORIGINAL V_ROWS  ; $8133
        .BYTE $01,$01,$02,$02,$02,$02,$02,$02,$01
        .BYTE $01,$00,$01,$01,$02,$02,$02,$02,$02
        .BYTE $02,$01,$01,$03,$02,$02,$01,$01,$01
; PATCHED (variant b)  V_ROWS  ; $8133
        .BYTE $03,$03,$02,$02,$02,$01,$01,$01,$01
        .BYTE $00,$00,$00,$01,$01,$01,$02,$02,$02
        .BYTE $02,$02,$03,$02,$02,$02,$02,$02,$02
```

### What the patch changes

Only data. The jump routine is untouched.

```
H table  $8118 (27 bytes)
  original: 00 00 00 00 00 01 01 01 01 02 01 02 01 01 01 01 00 00 00 00 00 01 00 00 00 00 00
  patched : 01 00 01 00 01 01 00 01 01 00 01 00 01 01 00 01 01 00 01 00 01 01 00 00 00 00 00

V table  $8133 (27 bytes)
  original: 01 01 02 02 02 02 02 02 01 01 00 01 01 02 02 02 02 02 02 01 01 03 02 02 01 01 01
  patched : 03 03 02 02 02 01 01 01 01 00 00 00 01 01 01 02 02 02 02 02 03 02 02 02 02 02 02
```

Frame-by-frame view. "Height" is the cumulative rise in rows (rising for index 0–10, falling afterwards):

| Frame | V orig | Height orig | V patched | Height patched | H orig | H patched |
|---:|---:|---:|---:|---:|---:|---:|
| 0 | 1 | 1 | 3 | 3 | 0 | 1 |
| 1 | 1 | 2 | 3 | 6 | 0 | 0 |
| 2 | 2 | 4 | 2 | 8 | 0 | 1 |
| 3 | 2 | 6 | 2 | 10 | 0 | 0 |
| 4 | 2 | 8 | 2 | 12 | 0 | 1 |
| 5 | 2 | 10 | 1 | 13 | 1 | 1 |
| 6 | 2 | 12 | 1 | 14 | 1 | 0 |
| 7 | 2 | 14 | 1 | 15 | 1 | 1 |
| 8 | 1 | 15 | 1 | 16 | 1 | 1 |
| 9 | 1 | 16 | 0 | 16 | 2 | 0 |
| 10 | 0 | 16 | 0 | 16 | 1 | 1 |
| 11 | 1 | 15 | 0 | 16 | 2 | 0 |
| 12 | 1 | 14 | 1 | 15 | 1 | 1 |
| 13 | 2 | 12 | 1 | 14 | 1 | 1 |
| 14 | 2 | 10 | 1 | 13 | 1 | 0 |
| 15 | 2 | 8 | 2 | 11 | 1 | 1 |
| 16 | 2 | 6 | 2 | 9 | 0 | 1 |
| 17 | 2 | 4 | 2 | 7 | 0 | 0 |
| 18 | 2 | 2 | 2 | 5 | 0 | 1 |
| 19 | 1 | 1 | 2 | 3 | 0 | 0 |
| 20 | 1 | 0 | 3 | 0 | 0 | 1 |
| 21 | 3 | -3 | 2 | -2 | 1 | 1 |
| 22 | 2 | -5 | 2 | -4 | 0 | 0 |
| 23 | 2 | -7 | 2 | -6 | 0 | 0 |
| 24 | 1 | -8 | 2 | -8 | 0 | 0 |
| 25 | 1 | -9 | 2 | -10 | 0 | 0 |
| 26 | 1 | -10 | 2 | -12 | 0 | 0 |

Arc shape for a flat-ground jump (index 0–20, height in rows):

```
Original
 16 |         ██          
 15 |        █  █         
 14 |       █    █        
 13 |                     
 12 |      █      █       
 11 |                     
 10 |     █        █      
  9 |                     
  8 |    █          █     
  7 |                     
  6 |   █            █    
  5 |                     
  4 |  █              █   
  3 |                     
  2 | █                █  
  1 |█                  █ 
  0 |····················█
    +012345678901234567890

Patched (variant b)
 16 |        ████         
 15 |       █    █        
 14 |      █      █       
 13 |     █        █      
 12 |    █                
 11 |               █     
 10 |   █                 
  9 |                █    
  8 |  █                  
  7 |                 █   
  6 | █                   
  5 |                  █  
  4 |                     
  3 |█                  █ 
  2 |                     
  1 |                     
  0 |····················█
    +012345678901234567890
```

#### Vertical

- **Original:** 2 rows/frame up and down (1 at the ends). The result is a pointed triangle with a 2-frame peak.
- **Patched:** fast launch (3, 3), steady deceleration, a **4-frame hang** at 16 rows (index 8–11), then a smooth acceleration (1, 1, 1, 2, 2, 2, 2, 2) up to a single 3-row frame at index 20, the last frame of a flat jump. Unlike the main version there is no 1, 1 slow-down at the end.
- Totals are unchanged: 16 rows up, 16 rows down, 21 frames.

#### Horizontal

- **Original:** all 14 steps happen between frames 5 and 21, bunched around the middle. During the first 5 frames Mario rises straight up.
- **Patched:** the same 14 steps are spread across frames 0–21 in a 1,0,1,0,1,1,0,… pattern, so Mario travels forward from the moment he leaves the ground. Total distance is unchanged.

#### Fall-through tail (index 21–26)

The original continues 3, 2, 2, 1, 1, 1 rows (10 total); the patch uses 2 rows for each of the six frames (12 total). A jump that lands on the take-off floor ends at index 20 and never reaches this tail, but a jump that drops onto a **lower** platform does (the index keeps counting until ground contact, and the jump ends by itself at index 27). In this variant the speed sequence on such a drop is 2, 2, 2, 2, 2, 3, 2, 2, 2, ...: a single 3 at index 20 and no slow-down. (The main version has 3, 3, 1, 1, 2, 2, ... here, where the 1, 1 appear as a short hitch.)

Why not end the fall with 3, 3 or 4, 4 instead? The ground test looks at a single pixel row per frame, so a step of 3 or more rows can jump over the floor. In a limited simulator sweep (stages 2–4, jumps after different walk distances, 126 cases), endings of 3, 3 and of 4, 4, and a tail of 3-row steps, each made at least one jump in the elevator stage fall through a floor and kill Mario where the original lands safely. A last frame of 3 combined with a 2-row tail did not (366 cases, all landing on the same floor as the original).

#### Why a 4-frame hang

Hang lengths of 4, 6 and 8 frames were compared during development, always keeping the 21-frame air time and 16-row apex. Longer hangs looked floatier, but at 6 frames the author could no longer clear barrels rolling in quick succession; **4 frames** was kept as the compromise between a natural arc and playability.

### Jump sound hook (separate from timing)

The only other code touched inside the jump routine is the sound call at `$4F53–$4F5E`:

```
original:  4F53  LDA $8724,X    ; pitch from original table
           4F56  STA $00
           4F58  LDA #$03       ; duration
           4F5A  STA $01
           4F5C  JSR $7DE7

patched:   4F53  LDA $97C0,X    ; pitch from new table
           4F56  STA $00
           4F58  JSR $98A0      ; new helper: loads duration, plays, optional rest
           4F5B  NOP ×4
```

The helper plays each jump frame with the same total duration (3 units) as the original, so frame pacing is unchanged.

### Verification

- Arcs were measured by running the patched and original disk images frame by frame in a 6502 simulator and reading `$11` (jump index), `$06` (Y) and `$03` (X). The measured arcs match the table predictions above.
- Flat-ground jump: 21 frames in both versions.
- Forward jump (measured X delta in byte columns per frame): original `0 0 0 0 0 1 1 1 1 2 2 3 3 3 4 4 4 4 4 4 4 4`, patched `1 1 1 1 1 1 1 2 2 2 2 2 3 3 3 3 3 3 4 4 4 4`. The final distance is the same (4 byte columns).
- Landing checks (jumps after different walk distances and directions) on flat floors gave the same landing position and air time as the original. A sweep of 366 jumps in stages 2–4 (both directions, walk distances 0–60 steps) ended on the same floor as the original in every case. Stage start tests (stages 1–4 with random input) behave the same as the original.
- Play-tested by the author in the Aiie emulator. Real hardware and other emulators are not yet tested.

### How to re-create it with a hex editor

On an original `430b - Donkey Kong.dsk` (SHA-256 `c9c6c773…7350e54`), write the 27 `H` bytes at file offset `0x7618` and the 27 `V` bytes at `0x7633` (use the variant b values listed above). That alone reproduces the jump timing fix (without the other patch features).

---

## 한국어

### 요약

원본 Apple II *동키콩*의 점프는 **등속 삼각형 궤적**입니다. 프레임당 2행씩 올라가고 2행씩 내려오며, 앞으로는 궤적 중간에서만 이동합니다. 그래서 중력의 영향을 받는 포물선이 아니라 "위로 올라갔다 → 옆으로 → 아래로" 움직이는 것처럼 보입니다.

수정은 **27바이트짜리 데이터 테이블 두 개만** 바꿉니다. 점프 루틴의 기계어 코드는 원본과 **바이트 단위로 동일**합니다.

| 항목 | 원본 | 수정본 | 변경 |
|---|---|---|---|
| 체공 시간(평지) | 21프레임 | 21프레임 | 없음 |
| 최고 높이 | 16행 | 16행 | 없음 |
| 전진 거리(점프 한 번) | 14스텝 (4바이트 열 = 28px) | 14스텝 | 없음 |
| 정점(최고 높이)에 머무는 프레임 | 2 | **4** | 변경 |
| 상승 속도(행/프레임) | 1,2,2,2,2,2,2,1,1 (일정) | 3,3,2,2,2,1,1,1,1 (감속) | 변경 |
| 하강 속도(행/프레임) | 1,1,2,2,2,2,2,2,1,1 (일정) | 0,1,1,1,2,2,2,2,2,3 (가속) | 변경 |
| 전진 이동 | 처음 5프레임은 0, 이후 프레임당 1~2스텝 | 0프레임부터 고르게 분산 | 변경 |

즉 같은 장애물을 넘고 평지에서는 같은 위치에 착지하지만, 궤적이 중력을 받는 것처럼 바뀝니다. 빠르게 도약하고, 정점에서 잠깐 떠 있다가, 가속하며 내려오고, 첫 프레임부터 앞으로 나아갑니다.

> **"시간"에 대한 참고.** 여기서 프레임은 게임 메인 루프를 한 번 도는 것을 뜻합니다. Apple II 버전에는 프레임 속도 고정 장치가 없어서, 실제 점프 시간은 루프가 처리하는 일의 양에 따라 달라집니다(예: 굴러오는 통이 많으면 프레임마다 느려집니다). 이는 원본의 동작이며 수정하지 않았습니다.

### 점프 코드의 위치

주소는 게임의 로더가 디스크를 `$0800–$9FFF`에 읽어 들이고 `$4000`으로 점프한 뒤의 6502 메모리 기준입니다.

| 항목 | 주소 | `.dsk` 파일 오프셋 |
|---|---|---|
| 점프 루틴 (변경 없음) | `$4EBC–$4F69` | — |
| 가로 스텝 테이블 (`H`) | `$8118–$8132` (27바이트) | `0x7618` |
| 세로 이동량 테이블 (`V`) | `$8133–$814D` (27바이트) | `0x7633` |

로더는 14번 트랙의 15번 섹터부터 거꾸로 읽기 때문에 메모리 페이지 `$xx00`이 파일에서 단순한 선형 위치에 있지 않습니다. 위 오프셋을 쓰거나 다음 식으로 계산하세요. `a >= $0800`일 때 `k = (a >> 8) - 8`, `섹터 = 15 - k`(음수가 되면 `섹터 += 16`, `트랙 -= 1`, 시작은 트랙 14), 파일 오프셋 = `(트랙 * 16 + 섹터) * 256 + (a & $FF)`.

### 점프 루틴의 동작

**원본** 코드의 주석 처리된 디스어셈블리는 위 영어 섹션과 같습니다. 수정본 디스크에도 같은 주소에 같은 명령어가 들어 있습니다. 제로 페이지 변수의 이름은 코드와 게임 내 관찰로 추정한 것입니다.

핵심 포인트는 다음과 같습니다.

- 인덱스 `$11`은 0~26까지 증가합니다. `CPX #$0B` 비교가 구분 기준이 되어 **0~10프레임은 Y를 위로, 11~26프레임은 Y를 아래로** 이동합니다. 수정본도 이 구분을 유지합니다.
- 0~20프레임이 점프 자체입니다. 올라간 합과 내려온 합이 모두 16행이라 인덱스 20에서 출발 높이로 돌아옵니다. 평지의 일반 점프는 여기서 끝납니다. 충돌 루틴(`$4A34`, `$4A0D`)이 바닥 접촉 플래그 `$13`을 세우면 `$4967–$497E`의 착지 코드가 점프 상태(`$11`, `$10`, `$12`, `$B5`)를 0으로 지웁니다. 시뮬레이터에서는 인덱스가 21까지 올라갔다가 0으로 초기화됩니다. (점프 시작 직후에 플래그가 서는 경우를 위한 두 번째 착지 경로가 `$4945–$4964`에 있으며, 인덱스가 4 이상이어야 동작합니다.)
- 21~26프레임은 출발 높이로 돌아온 뒤에도 공중에 있을 때(예: 발판 끝에서 뛰어내릴 때)만 실행되며, 마리오를 더 아래로 내립니다.
- 가로 테이블은 한 번에 한 *스텝*씩 소비되며, 한 스텝은 7단계 시프트 위상 카운터 `$02`로 구현된 2픽셀 이동입니다(`$4F6C`, `$4FB1` 참조).

### 코드가 같은데 점프가 달라지는 이유

점프 루틴에는 타이밍이나 물리 상수가 들어 있지 않습니다. 매 프레임 테이블을 두 번 읽기만 합니다(`LDA $8118,X`, `LDA $8133,X`, 여기서 `X`는 프레임 인덱스). 그리고 읽은 숫자만큼 마리오를 움직입니다. 그래서 테이블의 숫자만 바꾸면 명령어는 그대로인데 움직임 전체가 바뀝니다. 수정본 디스크에서 루틴(`$4EBC–$4F52`)의 바이트는 원본과 같고, 같은 범위의 테이블에서는 `H` 27바이트 중 10바이트, `V` 27바이트 중 15바이트가 다릅니다.

프레임 인덱스 0(도약 직후 첫 프레임)의 예입니다. 명령어는 같고 테이블 값만 다릅니다.

```
                      원본                수정본
LDA $8118,X           A = $00 (H[0])      A = $01 (H[0])    ; 가로 스텝 수
 -> 스텝 루프         0 스텝              1 스텝 (앞으로 2px)
LDA $8133,X           A = $01 (V[0])      A = $03 (V[0])    ; 올라갈 행 수
 -> DEC $06 루프      Y -= 1              Y -= 3
```

같은 데이터를 어셈블러 형식으로 쓰면 영어 섹션의 `.BYTE` 목록과 같습니다.

### 수정 내용

데이터만 바꿨습니다. 점프 루틴은 그대로입니다.

```
H 테이블  $8118 (27바이트)
  원본  : 00 00 00 00 00 01 01 01 01 02 01 02 01 01 01 01 00 00 00 00 00 01 00 00 00 00 00
  수정본: 01 00 01 00 01 01 00 01 01 00 01 00 01 01 00 01 01 00 01 00 01 01 00 00 00 00 00

V 테이블  $8133 (27바이트)
  원본  : 01 01 02 02 02 02 02 02 01 01 00 01 01 02 02 02 02 02 02 01 01 03 02 02 01 01 01
  수정본: 03 03 02 02 02 01 01 01 01 00 00 00 01 01 01 02 02 02 02 02 03 02 02 02 02 02 02
```

프레임별 비교표와 궤적 그래프는 위 영어 섹션을 참고하세요. "높이"는 누적 상승량(행)이며, 인덱스 0~10은 상승, 이후는 하강입니다.

#### 세로 이동

- **원본:** 위아래 모두 프레임당 2행(양 끝은 1행)이라 정점이 2프레임인 뾰족한 삼각형이 됩니다.
- **수정본:** 빠른 도약(3, 3), 꾸준한 감속, 16행에서 **4프레임 체공**(인덱스 8~11), 이후 1,1,1,2,2,2,2,2로 부드럽게 가속하다가 평지 점프의 마지막 프레임(인덱스 20)에서만 3행입니다. 기본 버전과 달리 끝에서 1,1로 느려지는 구간이 없습니다.
- 합계는 그대로입니다. 위로 16행, 아래로 16행, 21프레임입니다.

#### 가로 이동

- **원본:** 14스텝 전부가 5~21프레임 사이, 특히 중간에 몰려 있습니다. 처음 5프레임은 마리오가 수직으로만 올라갑니다.
- **수정본:** 같은 14스텝을 0~21프레임에 1,0,1,0,1,1,0,… 패턴으로 분산했습니다. 마리오는 땅을 떠나는 순간부터 앞으로 나아가며, 총 이동 거리는 같습니다.

#### 낙하 연장 구간 (인덱스 21~26)

원본은 3,2,2,1,1,1행(합 10)이고 수정본은 여섯 프레임 모두 2행(합 12)입니다. 출발한 바닥으로 돌아와 착지하는 점프는 인덱스 20에서 끝나므로 이 구간에 닿지 않지만, **더 낮은 발판**으로 떨어지는 점프는 이 구간을 지납니다(바닥에 닿을 때까지 인덱스가 계속 올라가고, 점프는 인덱스 27에서 저절로 끝납니다). 이 변형에서 낮은 곳으로 떨어지는 속도열은 2, 2, 2, 2, 2, 3, 2, 2, 2, ...로, 인덱스 20의 3 하나만 있고 느려지는 구간이 없습니다. (기본 버전은 여기서 3, 3, 1, 1, 2, 2, ...가 되어 1, 1이 잠깐 멈칫하는 구간으로 나타납니다.)

낙하를 3, 3이나 4, 4로 끝내지 않은 이유는 착지 판정이 프레임마다 화면의 한 줄만 보기 때문입니다. 한 프레임에 3행 이상 내려가면 바닥을 건너뛸 수 있습니다. 제한된 시뮬레이터 점검(스테이지 2~4, 걷는 거리를 바꾼 점프 126가지)에서 3, 3으로 끝내는 경우, 4, 4로 끝내는 경우, 꼬리를 3행으로 하는 경우 모두 엘리베이터 스테이지에서 원본은 안전하게 착지하는 점프가 바닥을 뚫고 떨어져 마리오가 죽는 경우가 한 건 이상 나왔습니다. 마지막 프레임만 3이고 꼬리가 2행인 조합은 366가지 모두 원본과 같은 층에 착지했습니다.

#### 정점 체공을 4프레임으로 한 이유

체공 시간 21프레임과 최고 높이 16행을 유지한 채 정점 체공을 4, 6, 8프레임으로 비교했습니다. 길수록 붕 뜬 느낌은 커졌지만 6프레임에서는 연달아 굴러오는 통을 넘을 수 없게 되어, 자연스러운 궤적과 조작성의 절충점으로 **4프레임**을 선택했습니다.

### 점프 효과음 연결 (타이밍과는 별개)

점프 루틴 안에서 바꾼 다른 코드는 `$4F53–$4F5E`의 효과음 호출뿐입니다. 원본은 `$8724` 테이블에서 음높이를 읽어 길이 3으로 재생합니다. 수정본은 `$97C0` 테이블에서 음높이를 읽고 `JSR $98A0` 도우미 루틴을 호출합니다. 이 도우미는 프레임마다 원본과 같은 총 길이(3단위)로 재생하므로 프레임 진행 속도는 달라지지 않습니다.

### 검증

- 원본과 수정본 디스크 이미지를 6502 시뮬레이터에서 프레임 단위로 돌려 `$11`(점프 인덱스), `$06`(Y), `$03`(X)를 읽어 궤적을 측정했습니다. 측정값은 위 테이블에서 예측한 궤적과 일치합니다.
- 평지 점프는 두 버전 모두 21프레임입니다.
- 전진 점프의 프레임별 X 이동량(바이트 열 단위)은 원본 `0 0 0 0 0 1 1 1 1 2 2 3 3 3 4 4 4 4 4 4 4 4`, 수정본 `1 1 1 1 1 1 1 2 2 2 2 2 3 3 3 3 3 3 4 4 4 4`이며 최종 거리는 같습니다(4바이트 열).
- 걷는 거리와 방향을 바꿔 가며 한 평지 착지 점검에서 착지 위치와 체공 시간이 원본과 같았습니다. 스테이지 2~4에서 방향과 걷는 거리(0~60걸음)를 바꾼 점프 366가지도 모두 원본과 같은 층에 착지했습니다. 스테이지 1~4 시작 테스트(무작위 입력)도 원본과 같게 동작합니다.
- 제작자가 Aiie 에뮬레이터에서 직접 플레이하며 확인했습니다. 실제 하드웨어와 다른 에뮬레이터는 아직 테스트하지 않았습니다.

### 헥스 에디터로 직접 재현하기

원본 `430b - Donkey Kong.dsk`(SHA-256 `c9c6c773…7350e54`)에서 파일 오프셋 `0x7618`에 `H` 27바이트를, `0x7633`에 `V` 27바이트(위에 적은 변형 b 값)를 쓰면 점프 타이밍 수정만 재현됩니다(다른 패치 기능은 제외).
