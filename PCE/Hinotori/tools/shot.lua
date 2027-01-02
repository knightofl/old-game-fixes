-- 시연 ROM을 조작하면서 화면을 저장하고 틱당 cycle을 잰다. 환경변수: OUT LBL FRAMES KEYS("시작-끝:버튼,버튼;...")
local A = {}
for l in io.lines(os.getenv("LBL")) do local a, n = l:match("^al (%x+) %.([%w_]+)"); if a then A[n] = tonumber(a, 16) end end
local keys = {}
for a, b, k in (os.getenv("KEYS") or ""):gmatch("(%d+)%-(%d+):([%w,]+)") do keys[#keys + 1] = {tonumber(a), tonumber(b), k} end
local want = {}; for n in os.getenv("FRAMES"):gmatch("%d+") do want[tonumber(n)] = true; LAST = tonumber(n) end
local f, cpu = 0, emu.cpuType.pce
local function clock() return emu.getState()["cpu.cycleCount"] end
local function ex(n, fn) if A[n] then emu.addMemoryCallback(fn, emu.callbackType.exec, A[n], A[n], cpu, emu.memType.pceMemory) end end
local t, sum, cnt, mx = nil, 0, 0, 0
local v, vmx = nil, 0
local inv, go = os.getenv("INV"), os.getenv("GO")   -- INV=1 피격 무효, GO="구역 위치 x y" 첫 틱에 옮김
local wr, first = emu.memType.pceWorkRam, true
local KEY = os.getenv("KEYALL")
ex("tick", function()
  t = clock()
  if inv then emu.write(0x5E2, 1, wr) end
  if KEY then for a = 0x68C, 0x6EF do emu.write(a, 1, wr) end end
  if go and first and f > 60 then
    local v = {}; for n in go:gmatch("%d+") do v[#v + 1] = tonumber(n) end
    emu.write(0x586, v[1], wr); emu.write(0x587, v[2], wr); emu.write(0x588, 0, wr); emu.write(0x58A, v[3] or 128, wr); emu.write(0x589, v[4] or 128, wr); emu.write(0x585, 0x80, wr)
  end
  if f > 60 then first = false end
  local bh = os.getenv("BOSSHP")      -- BOSSHP="프레임 값": 그 프레임부터 보스의 HP를 값 이하로
  if bh then local a, h = bh:match("(%d+) (%d+)")
    if f >= tonumber(a) then for o = 0x1400, 0x1880, 0x80 do local ty = emu.read(o, wr)
      if ty >= 0x1B and ty <= 0x20 and emu.read(o + 0x12, wr) > tonumber(h) then emu.write(o + 0x12, tonumber(h), wr) end end end
  end
  local wp = os.getenv("WEAPON"); if wp then emu.write(0x640, tonumber(wp), wr) end
  if os.getenv("TRACE") and f % 120 < 2 then print(string.format("f%d area %d pos %d boss %d step %d dead %d timer %d x %d y %d st %d msk %d", f, emu.read(0x580, wr), emu.read(0x402, wr),
    emu.read(0x1D00, wr), emu.read(0x1D01, wr), emu.read(0x1D02, wr), emu.read(0x1D03, wr), emu.read(0x609, wr), emu.read(0x60B, wr), emu.read(0x600, wr), emu.read(A.zCel, wr))) end
end)
-- MASKCHK=1: 일부만 보이는 스프라이트의 그림이 "원래 그림 - 가린 줄"과 같은지 틱마다 확인
local MC, mk, mn, mbad, mshot = os.getenv("MASKCHK"), nil, 0, 0, 0
if MC then
  local function r(a) return emu.read(a, wr) end
  local function vr(w) return emu.read(w * 2, emu.memType.pceVideoRam) | emu.read(w * 2 + 1, emu.memType.pceVideoRam) << 8 end
  ex("build_masks", function() mk = {}; for k = 0, 31 do mk[k] = r(0x1EA0 + k) end end)
  ex("tick_done", function()
    if not mk then return end
    local k = 0
    while k < 32 do
      local m, step = mk[k], 1
      local pair = k < 31 and r(0x1E81 + k) & 0x40 ~= 0
      if m ~= 0 then
        local v, src = r(0x1EA0 + k), 0x2000 + (r(0x1E02 + 4 * k) >> 2) * 64
        if pair then
          step = 2
          if k == 6 or k == 8 then src = 0x5000 + (r(0x61C) >> 2) * 128 + (k == 8 and 64 or 0)
          elseif r(0x1E80 + k) & 15 == 0 then src = 0x2000 + (r(0x1E06 + 4 * k) >> 2) * 64
          else src = src + 0x2000 end
        end
        mn = mn + 1
        if m & 0x7F >= 16 then if v ~= 0xFF then mbad = mbad + 1 end
        elseif v == 0 or v == 0xFF then mbad = mbad + 1
        else
          local ok = true
          for w = 0, 63 do local l, e = w & 15, vr(src + w)
            if m & 0x80 ~= 0 then if l < m & 0x7F then e = 0 end elseif l >= 16 - m then e = 0 end
            if vr(0x7800 + (v - 1) * 64 + w) ~= e then ok = false end end
          if not ok then mbad = mbad + 1; if mbad < 5 then print("mask bad", f, k, m, v) end end
          if k == 6 and mshot < 6 and m & 0x7F > 4 and m & 0x7F < 12 then mshot = mshot + 1; want[f + 3] = true end
        end
      end
      k = k + step
    end
    mk = nil
  end)
end
ex("tick_end", function() if t then local d = clock() - t; sum = sum + d; cnt = cnt + 1; if d > mx then mx = d end end end)
-- 부팅 로고와 타이틀을 건너뛰고 바로 새 게임으로 (NOSKIP=1이면 그대로)
local skip = not os.getenv("NOSKIP")
ex("scr_tick", function() if skip and f > 4 then emu.write(0x300, 3, wr); emu.write(0x301, 0, wr); skip = false end end)
ex("area_change", function() t = nil end)   -- 구역 적재 틱은 재지 않는다
ex("vbl", function() v = clock() end)
ex("vbl_end", function() if v then local d = clock() - v; if d > vmx then vmx = d end end end)
emu.addEventCallback(function()
  local s = {}
  for _, k in ipairs(keys) do if f >= k[1] and f < k[2] then for b in k[3]:gmatch("%w+") do s[b] = true end end end
  if os.getenv("BOT") then      -- 보스 밑에서 연사, 이기면 출구(객체 B 5번)로
    local function r(a) return emu.read(a, wr) end
    local tx, ty = nil, 190
    for o = 0x1400, 0x1880, 0x80 do local t = r(o); if t >= 0x1B and t <= 0x20 then tx, ty = r(o + 5), math.min(r(o + 3) + 60, 195) end end
    if r(0x1D02) == 1 and r(0x1D00) == 0 then for o = 0xC00, 0xF80, 0x80 do if r(o) == 5 then tx, ty = r(o + 5) + 15, r(o + 3) - 32 end end end
    if tx then local x, y = r(0x609), r(0x60B)
      if x < tx - 4 then s.right = true elseif x > tx + 4 then s.left = true end
      if y > ty + 4 then s.up = true elseif y < ty - 4 then s.down = true end end
    if f % 12 < 6 then s.ii = true end
  end
  emu.setInput(s, 0)
end, emu.eventType.inputPolled)
-- PSGLOG=파일: 프레임마다 가상 AY 레지스터 14개와 PC 엔진 PSG 채널 0~4의 {주기 하위, 상위, 음량, 노이즈}를 적는다
local plog = os.getenv("PSGLOG") and io.open(os.getenv("PSGLOG"), "wb")
if plog then
  local sel, st = 0, {}; for c = 0, 7 do st[c] = {0, 0, 0, 0} end
  emu.addMemoryCallback(function(a, v) a = a & 15
    if a == 0 then sel = v & 7 elseif a >= 2 and a <= 4 then st[sel][a - 1] = v elseif a == 7 then st[sel][4] = v end
  end, emu.callbackType.write, 0x800, 0x809, cpu, emu.memType.pceMemory)
  local trig = 0; ex("snd_out", function() trig = emu.read(A.sEnvT, wr) end)
  ex("snd_done", function() local t = {}
    for r = 0, 13 do t[#t + 1] = string.char(emu.read(A.psg + r, wr)) end
    t[#t + 1] = string.char(trig)
    for c = 0, 4 do for k = 1, 4 do t[#t + 1] = string.char(st[c][k]) end end
    plog:write(table.concat(t)) end)
end
-- SONGS="프레임:번호 ...": 페이드아웃이 막 끝난 것처럼 적어서 드라이버가 그 번호를 틀게 한다
if os.getenv("SONGS") then local q = {}; for a, b in os.getenv("SONGS"):gmatch("(%d+):(%d+)") do q[tonumber(a)] = tonumber(b) end
  ex("snd_tick", function() if q[f] then emu.write(0x2F5, 15, wr); emu.write(0x2F6, 8, wr); emu.write(0x2F4, q[f], wr); q[f] = nil end end)
end
-- STOPT="프레임 틱수": 그 프레임에 스크롤 정지 타이머를 넣는다 (SONGS로 76=4Ch를 함께 틀면 정지 아이템과 같다)
if os.getenv("STOPT") then local a, n = os.getenv("STOPT"):match("(%d+) (%d+)")
  ex("tick", function() if a and f >= tonumber(a) then emu.write(0x680, tonumber(n), wr); a = nil end end)
end
if os.getenv("SNDTRACE") then local o = ""
  ex("snd_done", function() local x = string.format("%02X %02X %02X %02X", emu.read(0x212, wr), emu.read(0x232, wr), emu.read(0x252, wr), emu.read(0x272, wr))
    if x ~= o then print("snd", f, x, "area " .. emu.read(0x580, wr)); o = x end end)
end
local pl
emu.addEventCallback(function()
  f = f + 1
  if os.getenv("PALCHK") then      -- 색 6~9의 변화: 배경 / 스프라이트 팔레트 0
    local t = {}
    for _, b in ipairs({0, 0x200}) do for c = 6, 9 do t[#t + 1] = string.format("%03X", emu.read(b + 2 * c, emu.memType.pcePaletteRam) | emu.read(b + 2 * c + 1, emu.memType.pcePaletteRam) << 8) end end
    local x = table.concat(t, " "); if x ~= pl then print("pal", f, x); pl = x end
  end
  if want[f] then local h = io.open(string.format("%s/f%05d.png", os.getenv("OUT"), f), "wb"); h:write(emu.takeScreenshot()); h:close() end
  local hang = cnt == lastcnt and (hangn or 0) + 1 or 0; hangn = hang; lastcnt = cnt      -- 틱이 40프레임 동안 안 돌면 알린다
  if hang >= 40 and hang < 44 then local s = emu.getState(); print(string.format("HANG f%d pc %04X sp %02X a %02X x %02X y %02X mpr6 %02X area %d pos %04X rst %04X idx %04X ptr %02X%02X", f, s["cpu.pc"], s["cpu.sp"], s["cpu.a"], s["cpu.x"], s["cpu.y"], s["memoryManager.mpr[6]"], emu.read(0x580, wr), emu.read16(0x402, wr), emu.read16(0x587, wr), emu.read16(0x900, wr), emu.read(A.zH0, wr), emu.read(A.zL0, wr))) end
  if f >= LAST then
    if MC then print('mask', mn, 'bad', mbad) end
    print(string.format("ticks %d avg %d max %d vblank max %d pl_x %d pl_y %d state %d pad %02X pad6 %02X area %d decals %d", cnt, sum // math.max(cnt, 1), mx, vmx,
      emu.read(0x609, emu.memType.pceWorkRam), emu.read(0x60B, emu.memType.pceWorkRam), emu.read(0x600, emu.memType.pceWorkRam), emu.read(A.zPad, emu.memType.pceWorkRam), emu.read(A.zPad6, emu.memType.pceWorkRam), emu.read(0x580, emu.memType.pceWorkRam), emu.read(A.zNd, emu.memType.pceWorkRam)))
    emu.stop(0)
  end
end, emu.eventType.endFrame)
