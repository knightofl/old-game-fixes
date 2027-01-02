# 기지(스테이지 1, 4)의 미로

셀 데이터 b9:6822, b9:6AE2에서 만든 지도와 경로. 스테이지 번호는 0부터 센다. `S` 출발, `^v><` 진행 방향, `C` 핵이 있는 방, `B` 마지막 방, `L`/`R` 모퉁이(플레이어가 볼 때 왼쪽/오른쪽으로 나감), `+` 이긴 뒤 걸어가는 칸.
일부 구간은 MAME에서 위치를 강제로 옮겨 확인했다(`analysis/evidence/maps/walk.lua`).
## Stage 1: 22 rooms

```
      y 0123456789012345
 x  0   ................
 x  1   ................
 x  2   ................
 x  3   ................
 x  4   ................
 x  5   RC>>>R....+.....
 x  6   ^....C....+.....
 x  7   ^....v....+.....
 x  8   ^....v....+.....
 x  9   ^....v....B.....
 x 10   S....LC>>>L.....
```

Route:

 1. x10 y0  dir 0: value 20
 2. x9  y0  dir 0: value 05
 3. x8  y0  dir 0: value 0F
 4. x7  y0  dir 0: value 10
 5. x6  y0  dir 0: value 11
 6. x5  y0  dir 0: value 01, closed ahead, way out right
 7. x5  y1  dir 2: value 85, enemies (layout 0): types 10
 8. x5  y2  dir 2: value 0F
 9. x5  y3  dir 2: value 10
10. x5  y4  dir 2: value 11
11. x5  y5  dir 2: value 01, closed ahead, way out right
12. x6  y5  dir 1: value 86, enemies (layout 1): types 10 1D
13. x7  y5  dir 1: value 12
14. x8  y5  dir 1: value 13
15. x9  y5  dir 1: value 14
16. x10 y5  dir 1: value 02, closed ahead, way out left
17. x10 y6  dir 2: value 86, enemies (layout 3): types 10 1D 1E
18. x10 y7  dir 2: value 12
19. x10 y8  dir 2: value 13
20. x10 y9  dir 2: value 14
21. x10 y10 dir 2: value 02, closed ahead, way out left
22. x9  y10 dir 0: value 8B, enemies (layout 8): types 11 1D 1D


## Stage 4: 27 rooms

```
      y 0123456789012345
 x  0   ..........RC>>>R
 x  1   ..........^....B
 x  2   ..........^....+
 x  3   ..........^....+
 x  4   ..........C....+
 x  5   .....RC>>>L....+
 x  6   .....^..........
 x  7   .....^..........
 x  8   .....^..........
 x  9   .....C..........
 x 10   S>>>>L..........
```

Route:

 1. x10 y0  dir 2: value 20
 2. x10 y1  dir 2: value 06
 3. x10 y2  dir 2: value 12
 4. x10 y3  dir 2: value 13
 5. x10 y4  dir 2: value 14
 6. x10 y5  dir 2: value 02, closed ahead, way out left
 7. x9  y5  dir 0: value 85, enemies (layout 5): types 10 1D 1D
 8. x8  y5  dir 0: value 0F
 9. x7  y5  dir 0: value 10
10. x6  y5  dir 0: value 11
11. x5  y5  dir 0: value 01, closed ahead, way out right
12. x5  y6  dir 2: value 86, enemies (layout 4): types 10 1D 1D
13. x5  y7  dir 2: value 12
14. x5  y8  dir 2: value 13
15. x5  y9  dir 2: value 14
16. x5  y10 dir 2: value 02, closed ahead, way out left
17. x4  y10 dir 0: value 85, enemies (layout 3): types 10 1D 1E
18. x3  y10 dir 0: value 0F
19. x2  y10 dir 0: value 10
20. x1  y10 dir 0: value 11
21. x0  y10 dir 0: value 01, closed ahead, way out right
22. x0  y11 dir 2: value 85, enemies (layout 7): types 10 1D 1D 1D 1E 1E
23. x0  y12 dir 2: value 0F
24. x0  y13 dir 2: value 10
25. x0  y14 dir 2: value 11
26. x0  y15 dir 2: value 01, closed ahead, way out right
27. x1  y15 dir 1: value 8B, enemies (layout 9): types 11 1D 1D 1E


## Meaning of a cell byte (one for each viewing direction)
- b7 = room with a core: C31D sets fight_lock, core_active (the electric fence) and maze_boss_new, then CDEC places the enemies of the layout for this row y. All 9 cells with b7 have a layout with type $10 or, in the last room, $11.
  Every core room is the first room after a corner, and every corner is followed by one, so both descriptions (core / after a corner) fit; the code uses the bit only for the core. The first rooms after the start (05 in stage 1, 06 in stage 4) show the same pictures without b7.
- b0-5 = room picture (b9:6280). Below 3 = closed ahead (C1F7). 0 = no room in this direction (picture 00 exists and looks like an open passage: seen only when forced).
- 1 = corner seen on arrival, way out on the player's RIGHT; 2 = the same with the way out on the LEFT. Holds for all 9 corners of the two routes; the pictures differ only in the outer two tiles of each side.
- 0C (after a right turn) and 0D (after a left turn) = what lies in the direction of the way out. The code only tests them (>= 3 = open): the player changes direction and cell at the same time (C217), so these pictures are not shown on the route.
- 0F 10 11 and 12 13 14 = the three pictures of the rooms between two corners: the closed wall comes nearer; 05 / 06 / 0B = the picture before them (long passage, wall far away); 20 = first room.
- Going back: a corridor room has 0 in the opposite direction. Only the corners x5 y5 and x10 y5 of stage 1 have an open byte (0D, 0C) behind the player: from the cell data one room back is possible there, showing picture 00; the only way on is then back again.
  Forced walk from x5 y5: OBSERVED picture 00 at x5 y4 and the return. In normal play it cannot happen: down lies down (9786), so corridor_exit is reached only with left or right (984E) and up (97B8).
- After the end (C25E) the players walk 4 rooms on; the picture stays (C2A3), only the marker on the plan moves (`+`).
- Pictures 03 04 07-0A 0E 15-1F 21 22 are not used by either maze.
