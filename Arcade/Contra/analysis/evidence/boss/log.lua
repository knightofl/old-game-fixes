-- boss logger: B_EVERY frames between lines, B_SNAP frames between snapshots while boss exists, B_NOKILL=1 hold hits, B_HP=n set hits when fight starts; B_POS=hex start scroll skip
dofile("../tools/mame/lib.lua")
local ev,sn,hp=E("B_EVERY",60),E("B_SNAP",0),E("B_HP",-1)
local lt=""
hooks[#hooks+1]=function()
 if rd(0x1005)~=4 then return end
 if rd(0x1d40)~=0 then
  if hp>=0 and rd(0x1d41)==2 and rd(0x1d42)<0x80 then if E("B_ONCE",0)==0 or not hpd then wr(0x1d7f,hp); hpd=true end end
  local s=string.format("v%d st%d act%02X",rd(0x1d89),rd(0x1d41),rd(0x1d42))
  if s~=lt or fr%ev==0 then print(string.format("f%d %s step%d h=%02X v=%02X hp=%d t=%d 1A=%02X scroll %04X dy=%02X p1 h%02X v%02X mid %02X",fr,s,rd(0x1d43),rd(0x1d44),rd(0x1d46),rd(0x1d7f),rd(0x1d9f),rd(0x1d6a),rw(0x10b0),rd(0x10b9),rd(0x1204),rd(0x1206),rd(0x1d9e))) end
  if s~=lt then lt=s end
  if sn>0 and fr%sn==0 then m.video:snapshot() end
 elseif lt~="" then print("f"..fr.." boss gone") lt="" elseif fr%600==0 then print(string.format("f%d scroll %04X p1 h%02X",fr,rw(0x10b0),rd(0x1204))) end
end
-- B_PAD=n: hold this pad pattern (bits as in lib.lua) of player 1 while the boss fights (state 2); B_PADH: also in state 1
local pad=E("B_PAD",-1)
local pf={}; for _,f in pairs(m.ioport.ports[":P1"].fields) do pf[f.mask]=f end
hooks[#hooks+1]=function() if pad<0 or rd(0x1005)~=4 or rd(0x1d40)==0 or rd(0x1d41)<2 then return end
 for k=0,5 do local on=pad&(1<<k)~=0; if k==4 and on then on=fr%6<3 end; pf[1<<k]:set_value(on and 1 or 0) end end
