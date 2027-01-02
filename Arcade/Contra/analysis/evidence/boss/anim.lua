-- distinct cases: last frame of a script at the four "follow the pointer" places (U = address of the pointer), full loads out of a step, and first frames loaded with b7 in the duration
dofile("../tools/mame/lib.lua"); local c={}
local function add(k) c[k]=(c[k] or 0)+1 end
local function T(b,a,f) taps[#taps+1]=sp:install_read_tap(a,a,"t"..a,function() if pc()==a and bank==b then f() end end) end
for _,a in ipairs({0x73ea,0x7420,0x7454,0x7487}) do T(10,a,function() local u=st["U"].value; add(string.format("ptr %04X at %04X -> %04X",a,u,rw(u))) end) end
for _,a in ipairs({0x73f6,0x742d,0x7460}) do T(10,a,function() add(string.format("reload %04X frame %04X kind %X -> %X", a, st["U"].value, rd(st["X"].value+(a==0x742d and 0x1c or 4)), rd(st["U"].value-1)>>4)) end) end
for a,o in pairs({[0x7327]=3,[0x734d]=3,[0x7378]=4,[0x7398]=1}) do T(10,a,function() local u=st["U"].value; if rd(u+o)>=0x80 and rd(u+o)<0xf0 then add(string.format("first+last frame %04X dur %02X",u,rd(u+o))) end end) end
for _,a in ipairs({0x7534,0x7544,0x740e,0x751d}) do T(10,a,function() add(string.format("exec %04X",a)) end) end
stopper=emu.add_machine_stop_notifier(function() local t={}; for k,v in pairs(c) do t[#t+1]=k.."  x"..v end; table.sort(t); for _,s in ipairs(t) do print(s) end end)
