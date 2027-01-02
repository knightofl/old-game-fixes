R=open('regions/main_bank9_6000.bin','rb').read(); step={0:(-1,0),1:(1,0),2:(0,1),3:(0,-1)}; turn={0:(3,1,2,0),1:(2,0,3,1),2:(0,3,1,2),3:(1,2,0,3)}
arrow='^v><'; o=[]
F=open('regions/main_fixed_8000.bin','rb').read(); g=lambda a:F[a-0x8000]; w=lambda a:g(a)*256+g(a+1)
o.append('''# The mazes of the two bases (stages 1 and 4)

Made by analysis/evidence/maps/mazes.py from the cell data b9:6822 (stage 1) and b9:6AE2 (stage 4), checked with forced walks in the running game (analysis/evidence/maps/walk.lua).
Drawn as on the plan at the top of the monitor: x (0-10) grows downwards, y (0-15) to the right (CB82: marker h = $62 + (15 - y) * 8, v = $14 + x * 4). Directions: 0 `^` (x-1), 1 `v` (x+1), 2 `>` (y+1), 3 `<` (y-1).

`S` start, `^v><` room and walking direction, `C` room with a core (type $10), `B` last room (type $11), `L`/`R` corner: way out on the left / right as the player sees it, `+` cells walked after the end, `.` no room.
''')
for nm,base,d,st in(('Stage 1',0x822,0,1),('Stage 4',0xAE2,2,4)):
    c=lambda x,y:R[base+(x*16+y)*4:][:4]; G=[['.']*16 for _ in range(11)]; x,y=10,0; n=0; route=[]; lay=w(0xFCF4+2*st)
    while True:
        n+=1; v=c(x,y)[d]; k='S' if n==1 else arrow[d]; t='value %02X'%v
        if v&0x80:
            a=w(0xFF06+2*g(lay+y)); e=[]
            while g(a)!=0xff: e.append('%02X'%g(a)); a+=3
            k='B' if v==0x8b else 'C'; t+=', enemies (layout %d): types '%g(lay+y)+' '.join(e)
        nd=d
        if v<3:
            l,b,r,_=turn[d]; nd=l if c(x,y)[l]>=3 else r; k='L' if nd==l else 'R'; t+=', closed ahead, way out '+('left' if nd==l else 'right')
        G[x][y]=k; route.append('%2d. x%-2d y%-2d dir %d: %s'%(n,x,y,d,t))
        if k=='B': break
        d=nd; x+=step[d][0]; y+=step[d][1]
    a,b=x,y
    for i in range(4): a+=step[d][0]; b+=step[d][1]; G[a][b]='+'
    o.append(f'\n## {nm}: {n} rooms\n\n```\n      y 0123456789012345')
    for i in range(11): o.append(' x %2d   '%i+''.join(G[i]))
    o.append('```\n\nRoute:\n\n'+'\n'.join(route)+'\n')
o.append('''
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
''')
open('docs/mazes.md','w').write('\n'.join(o))
