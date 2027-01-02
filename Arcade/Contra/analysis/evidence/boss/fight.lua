-- fight logger. F_V = variant to study; F_HP = its hits held at this value; other variants killed by K_WEAK. F_PAD = pad pattern while it fights. F_SNAP = every n frames, F_MAX = snapshots; F_END=1 stop when it is gone
dofile(os.getenv("F_COV") and "../tools/mame/cov.lua" or "../tools/mame/lib.lua")
local V,HP,PAD,SN,MX=E("F_V",0),E("F_HP",28),E("F_PAD",-1),E("F_SNAP",0),E("F_MAX",48)
local pf={}; for _,f in pairs(m.ioport.ports[":P1"].fields) do pf[f.mask]=f end
local seen,acts,la,ls,t0,n,over={},{},nil,nil,nil,0,false
local function tap(b,a,f) taps[#taps+1]=sp:install_read_tap(a,a,"f"..b..a,function() if pc()==a and bank==b then f() end end) end
local function me() return rd(0x1d40)~=0 and rd(0x1d89)==V end
local function cnt(k) acts[k]=(acts[k] or 0)+1 end
tap(6,0x6a1f,function() if me() then cnt("choose A="..st["A"].value) end end)
tap(6,0x6a80,function() if me() then local z=st["CC"].value&4~=0; cnt(z and "weak: three" or "weak: discs"); print(string.format("  f%d 6A80 B=%02X count=%02X h=%02X",fr,st["B"].value,rd(0x1d7b),rd(0x1d44))) end end)
tap(6,0x69c0,function() if me() then cnt("time"); print(string.format("  f%d time 1A=%02X hits %d",fr,rd(0x1d6a),rd(0x1d7f))) end end)
tap(6,0x6afa,function() cnt("6AFA leaving") end)
tap(6,0x6b8e,function() print(string.format("  f%d 6B8E U=%04X C=%d rec -10..: %02X %02X",fr,st["U"].value,st["CC"].value&1,rd(st["U"].value-16),rd(st["U"].value-15))) end)
tap(6,0x6cf6,function() end)
if os.getenv("F_FULL") then local sv={}; tap(6,0x6b8b,function() if me() then for i=0,7 do local a=0x1530+i*0x18; sv[i]=rd(a); if rd(a)==0 then wr(a,1) end end end end); tap(6,0x6b8e,function() if me() then for i=0,7 do if sv[i]==0 then wr(0x1530+i*0x18,0) end end; n9=6 end end)
 tap(6,0x6bf0,function() if me() then n9=6 end end) end
hooks[#hooks+1]=function()
 if (n9 or 0)>0 then n9=n9-1; local t={}; for i=0,8 do t[#t+1]=string.format("%02X.%02X",rd(0x1530+i*0x18),rd(0x1531+i*0x18)) end; print("   f"..fr.." records "..table.concat(t," ")) end
 if rd(0x1005)~=4 then if t0 and not over then print("f"..fr.." step/mode",rd(0x1001),rd(0x1005)); over=true end return end
 if me() then if not t0 then t0=fr; print("f"..fr.." appears, scroll "..string.format("%04X",rw(0x10b0))) end
  local s,a=rd(0x1d41),rd(0x1d42)
  if s>=1 and a<0x80 then if HP>0 then wr(0x1d7f,HP) end
   if PAD>=0 and s==2 then for k=0,5 do pf[1<<k]:set_value(PAD&(1<<k)~=0 and (k~=4 or fr%6<3) and 1 or 0) end end end
  if a~=la or s~=ls then la,ls=a,s; cnt("action "..a); print(string.format("f%d state %d action %02X h %02X v %02X t %d p1 h%02X v%02X scroll %04X",fr,s,a,rd(0x1d44),rd(0x1d46),rd(0x1d9f),rd(0x1204),rd(0x1206),rw(0x10b0))) end
  for r=0x1540,0x1648,0x18 do if rd(r-16)~=0 then local k=string.format("shot type %02X",rd(r-15)); if not seen[k] then seen[k]=true; print("  f"..fr.." "..k,string.format("h%02X v%02X",rd(r-12),rd(r-10))) end end end
  if SN>0 and s==2 and fr%SN==0 and n<MX then n=n+1; m.video:snapshot() end
 elseif t0 and not over then over=true; print("f"..fr.." gone"); if E("F_END",1)==1 then m:exit() end end end
stopper2=emu.add_machine_stop_notifier(function() for k,v in pairs(acts) do print("total",k,v) end end)
