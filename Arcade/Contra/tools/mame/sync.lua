-- 아케이드와 PC 엔진판의 RAM 비교용 기록: 게임 한 프레임(frame_count 를 늘리는 쓰기)마다 재배치된 변수들을 같은 배치로 -> runtime/sync_<K_TAG>.bin
-- K_MODE=demo: 첫 데모 플레이. 아니면 시작 버튼으로 게임을 열고 프레임마다 같은 무작위 입력(K_SEED, K_TWO=1, K_BIAS)을 두 기계에 넣는다
-- K_STAGE=n 시작 스테이지, K_GOD=1 무적, K_KEEP=1 목숨 유지, K_WEAK=1 적의 내구력 1, K_WEAPON=n 무기를 300프레임마다 바꾼다, K_MAX 프레임 수, K_SHOTS="프레임,.." 화면 사진, K_POKEAT="프레임:주소=값,.."
local m = manager.machine; local cpu = m.devices[":maincpu"]; local mem = cpu.spaces["program"]; local pce = m.system.name == "pce"; local off = pce and 0x1F0000 or 0
local E = function(n, d) return tonumber(os.getenv(n) or "") or d end
local MAP = {{0x102B, 0x1100, 0x2B}, {0x3300, 0x3500, 0x200}, {0x3B00, 0x3C40, 0x400}, {0x3FC0, 0x3FE8, 0x540}, {0x5B00, 0x5B60, 0x570}, {0x4800, 0x4C00, 0x600}}
local function loc(a) if pce then for _, r in ipairs(MAP) do if a >= r[1] and a < r[2] then return a - r[1] + r[3] + off end end end; return a + off end
rd = function(a) return mem:read_u8(loc(a)) end; wr = function(a, v) mem:write_u8(loc(a), v) end; rw = function(a) return rd(a) * 256 + rd(a + 1) end
local OUT = {{0x1000, 0x102B}, {0x102B, 0x1100}, {0x1100, 0x1E00}, {0x3300, 0x3500}, {0x3B00, 0x3C40}, {0x3FC0, 0x3FE8}, {0x5B00, 0x5B60}, {0x4800, 0x4C00}, {0x0C00, 0x0D00}}
local tag = os.getenv("K_TAG") or (pce and "pce" or "arc"); local out = io.open("sync_" .. tag .. ".bin", "wb")
local demo = os.getenv("K_MODE") == "demo"; local two, max, bias, god, weak, stage = E("K_TWO", 0) == 1, E("K_MAX", 1000), E("K_BIAS", 60), E("K_GOD", 0) == 1, E("K_WEAK", 0) == 1, E("K_STAGE", -1)
local keep, weapon = E("K_KEEP", 0) == 1, tonumber(os.getenv("K_WEAPON") or "")
local shots = {}; for n in (os.getenv("K_SHOTS") or ""):gmatch("%d+") do shots[tonumber(n)] = true end
local pokes = {}; for f, a, v in (os.getenv("K_POKEAT") or ""):gmatch("(%d+):(%x+)=(%x+)") do pokes[#pokes + 1] = {tonumber(f), tonumber(a, 16), tonumber(v, 16)} end
local rs = E("K_SEED", 1) * 7919 + 13; local function rnd(k) rs = (rs * 1103515245 + 12345) % 2147483648; return (rs >> 12) % k + 1 end
local st = {{t = 0, d = 0, a = 0}, {t = 0, d = 0, a = 0}}; local port = {sys = 0xFF, p1 = 0xFF, p2 = 0xFF}; n = 0; local passes = 0; local on = false
local function think(i)
  local s = st[i]
  if s.t <= 0 then s.t = rnd(30) + 4; s.d = 0; local r = rnd(100); if r <= bias then s.d = 2 elseif r <= bias + 15 then s.d = 1 end
    r = rnd(100); if r <= 20 then s.d = s.d | 4 elseif r <= 35 then s.d = s.d | 8 end; s.a = rnd(4) end
  s.t = s.t - 1; local b = s.d; if n % 6 < 3 then b = b | 0x10 end; if s.a >= 3 and s.t % 16 < 4 then b = b | 0x20 end; return b ~ 0xFF
end
local lbl = {}; if pce then for l in io.lines("../pce/build/contra.lbl") do local a, k = l:match("al (%x+) %.(%S+)"); if a then lbl[k] = 0x1F0000 + tonumber(a, 16) % 0x2000 end end end
local function pass()
  passes = passes + 1; port.sys, port.p1, port.p2 = 0xFF, 0xFF, 0xFF
  if demo then if not on and rd(0x1003) == 3 and rd(0x1005) == 4 then on = true end
  elseif not on then
    if rd(0x1001) == 1 and rd(0x1003) == 2 and passes % 40 < 3 then port.sys = 0xF7 end
    if rd(0x1001) == 2 and stage >= 0 and rd(0x1005) <= 1 and rd(0x1007) <= 1 then wr(0x10C6, stage); wr(0x1092, stage) end
    if rd(0x1001) == 2 and rd(0x1005) == 4 then on = true end
  end
  if on then n = n + 1
    if not demo then
      for i = 1, two and 2 or 1 do local r = i == 1 and 0x1210 or 0x12D0
        if keep then wr(i == 1 and 0x1081 or 0x108D, 9) end
        if god and n > 5 then if rd(r + 5) & 0x80 == 0 then wr(r + 0x22, 0) end; wr(r + 5, rd(r + 5) | 0x80); wr(r + 0xA, 2) end
        if weapon and n % 300 == 20 then wr(0x1215 + (i - 1) * 0xC0, rd(0x1215 + (i - 1) * 0xC0) & 0x80 | (weapon + n // 300) % 5) end end
      if weak then for x = 0x19c0, 0x1d3f, 0x18 do if rd(x - 0x10) >= 0x40 and rd(x + 0x1a) > 1 and rd(x + 4) > 0 and rd(x + 4) < 8 then wr(x + 0x1a, 1) end end end
    end
    if not demo then port.p1 = think(1); if two then port.p2 = think(2) end
      if two and rd(0x1015) & 3 ~= 3 and n % 40 >= 20 and n % 40 < 23 then port.sys = 0xEF end end
    for _, p in ipairs(pokes) do if p[1] == n then wr(p[2], p[3]) end end
    for _, r in ipairs(OUT) do out:write(mem:read_range(loc(r[1]), loc(r[1]) + r[2] - r[1] - 1, 8)) end
    if shots[n] then m.video:snapshot(); print("shot", n) end
    if n % 500 == 0 then print(n, "stage", rd(0x10C6), "step", rd(0x1005), rd(0x1007), "dist", rw(0x10B0), rw(0x10B4)) end
    if n >= max then out:close(); m:exit() end
  end
  if pce and not demo then mem:write_u8(lbl.io_system, port.sys); mem:write_u8(lbl.io_p1, port.p1); mem:write_u8(lbl.io_p2, port.p2) end
end
T = {}; local FC = 0x1018 
if pce then T[1] = mem:install_write_tap(off + FC, off + FC, "fc", function(o, d) pass() end)
else
  T[1] = mem:install_write_tap(FC, FC, "fc", function(o, d) if cpu.state["PC"].value >= 0x81BA and cpu.state["PC"].value <= 0x81BE then pass() end end)
  T[2] = mem:install_read_tap(0x10, 0x16, "io", function(o, d)
    if o == 0x10 then return port.sys elseif o == 0x11 then return demo and 0xFF or port.p1 elseif o == 0x12 then return demo and 0xFF or port.p2 elseif o == 0x14 then return 0xF0 elseif o == 0x15 then return 0x5A elseif o == 0x16 then return 0xFF end end)
end

if pce then nn2 = emu.add_machine_frame_notifier(function() local p = cpu.state["PC"].value     -- 폭주(BRK)하면 스택을 찍고 끝낸다
  if p >= (lbl.brk_stop & 0x1fff) + 0xE000 and p <= (lbl.brk_stop & 0x1fff) + 0xE002 then local s = ""; for a = 0x1f0100 + cpu.state["S"].value - 12, 0x1f01ff do s = s .. string.format("%02X ", mem:read_u8(a)) end
    print("BRK pass", n, "MPR5", cpu.state["MPR5"].value, s); out:close(); m:exit() end end) end
-- K_WATCH="첫 프레임-끝:주소-끝": 그 사이의 쓰기를 명령 주소와 함께 찍는다(PC 엔진은 MPR5도)
do local a, b, c, d = (os.getenv("K_WATCH") or ""):match("(%d+)-(%d+):(%x+)-(%x+)")
  if a then a, b, c, d = tonumber(a), tonumber(b), tonumber(c, 16), tonumber(d, 16); T[9] = mem:install_write_tap(loc(c), loc(d), "w", function(o, v)
    if n >= a and n <= b then print(string.format("W %d %04X=%02X pc %04X %X", n, o - loc(c) + c, v, cpu.state["CURPC"].value, pce and cpu.state["MPR5"].value or 0)) end end) end end
-- K_TRACE=프레임: 그때부터 실행한 주소를 고리에 적고 폭주하면 마지막 것들을 찍는다
do local t0 = E("K_TRACE", 0); if t0 > 0 and pce then local ring, rn, last = {}, 0, -1; local ats, at = (os.getenv("K_AT") or ""):match("(%x+):(%x+)"); ats, at = tonumber(ats or "", 16), tonumber(at or "", 16)
  T[8] = mem:install_write_tap(off + FC, off + FC, "tr", function() if n >= t0 and not trt then trt = mem:install_read_tap(0, 0xfffff, "x", function() local p = cpu.state["CURPC"].value
    if p ~= last then last = p; if p >= (lbl.brk_stop & 0x1fff) + 0xE000 and p <= (lbl.brk_stop & 0x1fff) + 0xE002 then if not trd then trd = true; local s = ""; for i = rn - 5900, rn do s = s .. (ring[i % 6000] or "") .. " " end; print("TR " .. s) end
      else if at and p == at and cpu.state["MPR5"].value == ats then local s = string.format("AT %d A=%02X X=%02X Y=%02X zp", n, cpu.state["A"].value, cpu.state["X"].value, cpu.state["Y"].value); for a = 0, 14 do s = s .. string.format(" %02X", mem:read_u8(off + a)) end; print(s) end
        rn = rn + 1; ring[rn % 6000] = string.format("%04X:%X/%02X", p, cpu.state["MPR5"].value, cpu.state["S"].value) end end end) end end) end end
-- K_AT="세그먼트:주소": 추적 중에 그 명령의 레지스터와 제로 페이지 앞부분을 찍는다
-- K_PATH=프레임: 그 프레임에 실행한 주소를 차례로 path_<K_TAG>.txt 에 쓴다(이름은 pce/test/path.py 가 붙인다)
do local t0 = E("K_PATH", 0); if t0 > 0 then local f, last
  T[7] = mem:install_write_tap(pce and off + FC or FC, pce and off + FC or FC, "pt", function()
    if n == t0 and not f then f = io.open("path_" .. tag .. ".txt", "w"); local rom = function(o) local p = cpu.state["CURPC"].value; if f and p ~= last then last = p; f:write(string.format("%04X %X\n", p, pce and cpu.state["MPR5"].value or bank or 0)) end end
      T[6] = pce and mem:install_read_tap(0, 0xfffff, "x", rom) or mem:install_read_tap(0x6000, 0xffff, "x", rom)
    elseif n > t0 and f then f:close(); f = nil; T[6]:remove() end end) end end
