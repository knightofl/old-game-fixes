-- 상태 추적과 화면 저장. OUT LBL FRAMES KEYS("시작-끝:버튼;...") POKE("프레임:주소16=값16,...;")
local A = {}
for l in io.lines(os.getenv("LBL")) do local a, n = l:match("^al (%x+) %.([%w_]+)"); if a then A[n] = tonumber(a, 16) end end
local keys, want, LAST = {}, {}, 0
for a, b, k in (os.getenv("KEYS") or ""):gmatch("(%d+)%-(%d+):([%w,]+)") do keys[#keys + 1] = {tonumber(a), tonumber(b), k} end
for n in os.getenv("FRAMES"):gmatch("%d+") do want[tonumber(n)] = true; LAST = tonumber(n) end
local f, cpu, wr = 0, emu.cpuType.pce, emu.memType.pceWorkRam
local function ex(n, fn) emu.addMemoryCallback(fn, emu.callbackType.exec, A[n], A[n], cpu, emu.memType.pceMemory) end
local pk = {}
for n, l in (os.getenv("POKE") or ""):gmatch("(%d+):([%x=,]+)") do local t = {}; for a, v in l:gmatch("(%x+)=(%x+)") do t[#t + 1] = {tonumber(a, 16) - 0x2000, tonumber(v, 16)} end; pk[tonumber(n)] = t end
local inv, last, cnt, t0, mx, tk = os.getenv("INV"), "", 0, 0, 0, 0
local pend = {}
emu.addMemoryCallback(function() cnt = cnt + 1; if inv then emu.write(0x5E2, 1, wr) end
  for _, x in ipairs(pend) do emu.write(x[1], x[2], wr) end; pend = {} end, emu.callbackType.exec, A["scr_tick"], A["scr_tick"], cpu, emu.memType.pceMemory)
emu.addEventCallback(function()
  local s = {}
  for _, k in ipairs(keys) do if f >= k[1] and f < k[2] then for b in k[3]:gmatch("%w+") do s[b] = true end end end
  emu.setInput(s, 0)
end, emu.eventType.inputPolled)
emu.addMemoryCallback(function() if emu.read(A.zPadN,wr) ~= 0 or emu.getState()["memoryManager.mpr[2]"] ~= 8 then return end want[f + 20] = true; print(string.format("caption f%d rec %d left %d idx %d de %02X%02X hl %02X%02X pad %02X", f, emu.read(0x30D,wr), emu.read(0x30E,wr), emu.read(0x30B,wr), emu.read(A.zD0,wr),emu.read(A.zE0,wr),emu.read(A.zH0,wr),emu.read(A.zL0,wr),emu.read(A.zPadN,wr))) end, emu.callbackType.exec, A["q_demo_caption"], A["q_demo_caption"], cpu, emu.memType.pceMemory)
if os.getenv("HIT") then local tr={} for n in os.getenv("HIT"):gmatch("[%w_]+") do if A[n] then emu.addMemoryCallback(function() if f>=2700 and f<=2704 then tr[#tr+1]=n end end, emu.callbackType.exec, A[n], A[n], cpu, emu.memType.pceMemory) else print("no label",n) end end emu.addEventCallback(function() if f==2705 then print("HIT",table.concat(tr," ")) end end, emu.eventType.endFrame) end
if os.getenv("BOSS6") then emu.addMemoryCallback(function() if emu.read(0x300,wr)~=5 then return end; emu.write(0x5E2,1,wr); for a=0x68C,0x6EF do emu.write(a,1,wr) end; emu.write(0x640,3,wr); if f>=1500 then for o=0x1400,0x1880,0x80 do local ty=emu.read(o,wr); if ty>=0x1B and ty<=0x20 and emu.read(o+0x12,wr)>2 then emu.write(o+0x12,2,wr) end end end end, emu.callbackType.exec, A["scr_tick"], A["scr_tick"], cpu, emu.memType.pceMemory) emu.addEventCallback(function() if emu.read(0x300,wr)~=5 or f<720 then return end local r=function(a) return emu.read(a,wr) end local tx,ty=nil,190 for o=0x1400,0x1880,0x80 do local t=r(o); if t>=0x1B and t<=0x20 then tx,ty=r(o+5),math.min(r(o+3)+60,195) end end local s={} if tx then local x,y=r(0x609),r(0x60B) if x<tx-4 then s.right=true elseif x>tx+4 then s.left=true end if y>ty+4 then s.up=true elseif y<ty-4 then s.down=true end end if f%12<6 then s.ii=true end emu.setInput(s,0) end, emu.eventType.inputPolled) end
local lc, hang = -1, 0
emu.addEventCallback(function()
  f = f + 1
  if pk[f] then for _, x in ipairs(pk[f]) do pend[#pend + 1] = x end end
  local st = string.format("st %d.%d mode %d", emu.read(0x300, wr), emu.read(0x301, wr), emu.read(A.zMode, wr))
  if st ~= last then print("f" .. f, st, "area " .. emu.read(0x580, wr), "tick " .. cnt); last = st end
  if os.getenv("DUMP") then local n, a, l = os.getenv("DUMP"):match("(%d+) (%x+) (%x+)"); if f == tonumber(n) then local o = "" for i = 0, tonumber(l,16)-1 do o = o .. string.format("%02X", emu.read(tonumber(a,16) - 0x2000 + i, wr)); if i % 32 == 31 then print(o); o = "" end end; print("sheet", emu.read(A.zSheet, wr), "vs", emu.read(0x485, wr)) end end
  if want[f] then local h = io.open(string.format("%s/f%05d.png", os.getenv("OUT"), f), "wb"); h:write(emu.takeScreenshot()); h:close() end
  if cnt == lc then hang = hang + 1 else hang = 0 end; lc = cnt
  if hang == 60 then local s = emu.getState(); print(string.format("HANG f%d pc %04X sp %02X a %02X x %02X y %02X mpr %02X %02X", f, s["cpu.pc"], s["cpu.sp"], s["cpu.a"], s["cpu.x"], s["cpu.y"], s["memoryManager.mpr[2]"], s["memoryManager.mpr[6]"])) end
  if f >= LAST then print("ticks", cnt); emu.stop(0) end
end, emu.eventType.endFrame)
if os.getenv("ENDT") then
  local ls = ""
  emu.addEventCallback(function()
    local r = function(a) return emu.read(a - 0x2000, wr) end
    if r(0x2300) ~= 12 then return end
    local s = string.format("step %d.%d", r(0x2B20), r(0x2B21))
    if s ~= ls or f % 100000 == 0 then ls = s
      local t = ""; for k = 0, 11 do t = t .. string.format("%02X,%02X,%02X,%X ", r(0x3E00 + 4*k), r(0x3E01 + 4*k), r(0x3E02 + 4*k), r(0x3E80 + k)) end
      print("f" .. f, s, "objA " .. r(0x3400) .. " " .. r(0x3480), "B " .. r(0x2C00), t) end
  end, emu.eventType.endFrame)
end
if os.getenv("WATCH") then
  local a0,a1,ev=os.getenv("WATCH"):match("(%x+)%-(%x+) (%d+)")
  a0=tonumber(a0,16);a1=tonumber(a1,16);ev=tonumber(ev)
  emu.addEventCallback(function() if f%ev==0 then local t={} for a=a0,a1 do t[#t+1]=string.format("%02X",emu.read(a-0x2000,wr)) end print("w f"..f,table.concat(t," ")) end end, emu.eventType.endFrame)
end
