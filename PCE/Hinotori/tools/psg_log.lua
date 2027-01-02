-- 부팅부터 프레임마다 가상 AY 레지스터와 PC 엔진 PSG에 쓴 값을 적는다(psg_wav.py 형식). 환경변수: LBL PSGLOG LAST KEYS
local A = {}
for l in io.lines(os.getenv("LBL")) do local a, n = l:match("^al (%x+) %.([%w_]+)"); if a then A[n] = tonumber(a, 16) end end
local keys = {}
for a, b, k in (os.getenv("KEYS") or ""):gmatch("(%d+)%-(%d+):(%w+)") do keys[#keys + 1] = {tonumber(a), tonumber(b), k} end
local cpu, wr, pm = emu.cpuType.pce, emu.memType.pceWorkRam, emu.memType.pceMemory
local f, sel, st, glob, trig = 0, 0, {}, {}, 0
for c = 0, 7 do st[c] = {0, 0, 0, 0} end
local out = io.open(os.getenv("PSGLOG"), "wb")
emu.addMemoryCallback(function(a, v) a = a & 15
  if a == 0 then sel = v & 7 elseif a == 1 or a == 8 or a == 9 then if glob[a] ~= v then glob[a] = v; print("f" .. f, string.format("$080%X=%02X", a, v)) end
  elseif a >= 2 and a <= 4 then st[sel][a - 1] = v elseif a == 5 then if st[sel][5] ~= v then st[sel][5] = v; print("f" .. f, string.format("ch%d $0805=%02X", sel, v)) end
  elseif a == 7 then st[sel][4] = v end end, emu.callbackType.write, 0x800, 0x809, cpu, pm)
emu.addMemoryCallback(function() trig = emu.read(A.sEnvT, wr) end, emu.callbackType.exec, A.snd_out, A.snd_out, cpu, pm)
local done = false
emu.addMemoryCallback(function() done = true end, emu.callbackType.exec, A.snd_done, A.snd_done, cpu, pm)
emu.addEventCallback(function()
  local t = {}; for r = 0, 13 do t[#t + 1] = string.char(emu.read(A.psg + r, wr)) end
  t[#t + 1] = string.char(done and trig or 0); for c = 0, 4 do for k = 1, 4 do t[#t + 1] = string.char(st[c][k]) end end
  out:write(table.concat(t)); done = false; f = f + 1
  if f == tonumber(os.getenv("LAST")) then out:close(); emu.stop(0) end end, emu.eventType.endFrame)
emu.addEventCallback(function() local p = {}
  for _, k in ipairs(keys) do if f >= k[1] and f < k[2] then p[k[3]] = true end end
  emu.setInput(p, 0) end, emu.eventType.inputPolled)
