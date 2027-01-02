-- 시험 ROM에 사례를 하나씩 넣어 돌리고 결과 RAM과 cycle을 적는다. 환경변수: CASES(입력) RESULT(출력) LBL
local A = {}
for l in io.lines(os.getenv("LBL")) do
  local a, n = l:match("^al (%x+) %.([%w_]+)")
  if a then A[n] = tonumber(a, 16) end
end
local f = io.open(os.getenv("CASES"), "rb"); local all = f:read("a"); f:close()
local out = io.open(os.getenv("RESULT"), "ab")
local ram, cpu = emu.memType.pceWorkRam, emu.cpuType.pce
local REC = 8193
local n, i, t0, cyc = #all // REC, tonumber(os.getenv("FIRST") or "0"), 0, 0
local function clock() return emu.getState()["cpu.cycleCount"] end
local function exec(name, fn) emu.addMemoryCallback(fn, emu.callbackType.exec, A[name], A[name], cpu, emu.memType.pceMemory) end
PC = {}
if os.getenv("COVER") then
  for b = 1, 7 do      -- 물리 뱅크마다 따로 (콜백에 오는 주소는 CPU 주소다)
    emu.addMemoryCallback(function(a) PC[b * 0x2000 + (a & 0x1FFF)] = true end, emu.callbackType.exec, b * 0x2000, b * 0x2000 + 0x1FFF, cpu, emu.memType.pcePrgRom)
  end
end
local last, seen = -1, 0
local req, slog = {}, io.open(os.getenv("RESULT") .. ".snd", "ab")      -- 요청한 사운드 번호, 사례마다 한 줄
exec("sound_request", function() req[#req + 1] = string.format("%02x", emu.getState()["cpu.a"]) end)
exec("ready", function()
  if last >= 0 then
    local t = {}
    for a = 0, 8191 do t[a + 1] = string.char(emu.read(a, ram)) end
    slog:write(table.concat(req), "\n")
    out:write(string.pack("<I4", cyc), table.concat(t))
  end
  if i >= n then
    if os.getenv("COVER") then
      local c = io.open(os.getenv("RESULT") .. ".cov", "w")
      for a in pairs(PC) do c:write(string.format("%05X\n", a)) end
      c:close()
    end
    slog:close(); out:close(); emu.stop(0); return end
  local p = i * REC
  for a = 0x200, 8191 do emu.write(a, all:byte(p + 2 + a), ram) end
  for a = 0, 0x1F do emu.write(a, 0, ram) end
  emu.write(A.zCMD, all:byte(p + 1) * 2, ram)
  req = {}; last = i; i = i + 1; seen = 0
end)
exec("t_start", function() t0 = clock() end)
exec("t_end", function() cyc = clock() - t0 end)
local frames = 0
emu.addEventCallback(function()
  frames = frames + 1
  if frames == 1 or frames % 600 == 0 then print("frame " .. frames .. " case " .. i) end
  seen = seen + 1
  if seen > 20 then
    local st = emu.getState()
    print(string.format("stuck case %d pc %04X sp %02X", last, st["cpu.pc"], st["cpu.sp"])); out:close(); emu.stop(3)
  end
end, emu.eventType.endFrame)
