-- 원본 드라이버의 앞 상태를 넣고 변환한 드라이버를 돌려 뒤 상태와 비교한다. 환경변수: SND(파일) LBL
local A = {}
for l in io.lines(os.getenv("LBL")) do local a, n = l:match("^al (%x+) %.([%w_]+)"); if a then A[n] = tonumber(a, 16) end end
local all = io.open(os.getenv("SND"), "rb"):read("a")
local ram, cpu, REC = emu.memType.pceWorkRam, emu.cpuType.pce, 546
local n, i, cur, bad, t0, mx, sum = #all // REC, 0, nil, 0, 0, 0, 0
local function clock() return emu.getState()["cpu.cycleCount"] end
local function ex(k, f) emu.addMemoryCallback(f, emu.callbackType.exec, A[k], A[k], cpu, emu.memType.pceMemory) end
local where = {}
local done
ex("ready", function()
  if done then return end
  if cur then
    local p, d = cur * REC, {}
    local o = p + 2 + 272
    local function r(a) return emu.read(0x200 + a, ram) end
    local skip = {}
    for c = 0, 3 do if all:byte(o + 1 + 0x15 + 32 * c) & 3 == 0 then      -- 무음 단계의 톤 주기는 원본에서도 정해지지 않은 값
      local b = 0x10 + 32 * c; skip[b + 0x15] = true; skip[b + 0x16] = true
      local v = c == 3 and 2 or c; skip[256 + 2 * v] = true; skip[257 + 2 * v] = true end end
    for a = 0x10, 0xF7 do local w, g = all:byte(o + 1 + a), r(a); if w ~= g and not skip[a] then d[#d + 1] = string.format("C%03X:%02X>%02X", a, w, g) end end
    for a = 0, 13 do local w, g = all:byte(o + 257 + a), emu.read(A.psg + a, ram)
      if w ~= g and not skip[256 + a] and not (a < 6 and a % 2 == 1 and w & 15 == g & 15) then d[#d + 1] = string.format("R%d:%02X>%02X", a, w, g) end end
    if #d > 0 then bad = bad + 1
      for _, x in ipairs(d) do local k = x:match("^[^:]+"); where[k] = (where[k] or 0) + 1 end
      if bad <= tonumber(os.getenv("SHOW") or "3") then print("다름", cur, "종류", all:byte(p + 1), string.format("%02X", all:byte(p + 2)), table.concat(d, " ", 1, math.min(#d, 12))) end end
  end
  if i >= n then
    local t = {}; for k, v in pairs(where) do t[#t + 1] = k .. "=" .. v end
    print(string.format("기록 %d 불일치 %d  cycle 평균 %d 최대 %d", n, bad, sum // n, mx), table.concat(t, " ", 1, math.min(#t, 10))); done = true; emu.stop(0); return end
  cur = i; i = i + 1
  local p = cur * REC
  for a = 0, 255 do emu.write(0x200 + a, all:byte(p + 3 + a), ram) end
  for a = 0, 13 do emu.write(A.psg + a, all:byte(p + 259 + a), ram) end
  emu.write(A.zN, all:byte(p + 2), ram); emu.write(A.zCMD, all:byte(p + 1) == 0 and 20 or 22, ram)
end)
ex("t_start", function() t0 = clock() end)
ex("t_end", function() local c = clock() - t0; sum = sum + c; if c > mx then mx = c end end)
