-- 아케이드(mikie)와 PC 엔진판(pce)을 같은 조건으로 돌리고, irq_handler를 부를 때마다 RAM $2800-$37FF를 log/TAG.sync에 적는다.
-- 입력과 강제 값은 처리한 프레임 번호와 RAM 상태만으로 정하므로 두 기계에서 같다.
-- 환경: M_N 프레임 수, M_ATTRACT=1 시작 버튼을 누르지 않음, M_STAGE M_LOOP M_LEVEL M_FLOOR M_SEED, M_CHEAT=0 잡힐 수 있음, M_EXIT=1 출구를 연다, M_END=1 엔딩으로, M_TWO=1 2인용, M_SHOTS="프레임,.."
local E = function(n, d) return tonumber(os.getenv(n) or "") or d end
local m = manager.machine; local cpu = m.devices[":maincpu"]; local sp = cpu.spaces["program"]; local st = cpu.state
local PCE = m.system.name == "pce"; local lbl = {}
if PCE then for l in io.lines((os.getenv("PCE_BUILD") or "../pce/gen/mikie") .. "/mikie.lbl") do local a, n = l:match("al (%x+) %.(%S+)"); if a then lbl[n] = tonumber(a, 16) end end end
local P = function(a) return PCE and 0x1f0000 + (a & 0x1fff) or a end
local r8 = function(a) return sp:read_u8(P(a)) end; local w8 = function(a, v) sp:write_u8(P(a), v) end
local out = io.open("log/" .. os.getenv("M_TAG") .. ".sync", "wb"); local want = {}
for x in (os.getenv("M_SHOTS") or ""):gmatch("%d+") do want[tonumber(x)] = true end
n = 0; local N = E("M_N", 2000); local forced, dir, lx, ly = false, 0, 0, 0; local sys, p1 = 0, 0; local seed = E("M_SEED", 1)
local function rnd(k, i) local v = (i * 7919 + seed * 104729 + 12345) & 0xffffffff; for _ = 1, 3 do v = (v * 1103515245 + 12345) & 0x7fffffff end; return (v >> 12) % k end
local function force()
  if n == 0 then w8(0x292f, 0xff); w8(0x2940, 1) end                    -- 무료 플레이
  sys, p1 = 0, 0
  if r8(0x2920) == 0 then forced = false; if E("M_ATTRACT", 0) == 0 and n % 400 >= 100 and n % 400 < 106 then sys = E("M_TWO", 0) == 1 and 0x10 or 8 end; return end
  local gs = r8(0x2908)
  if not forced and gs == 1 then forced = true; local s = E("M_STAGE", 0)
    if s > 0 or E("M_LOOP", 0) > 0 or E("M_LEVEL", 0) > 0 then
      w8(0x2971, s); w8(0x2983, E("M_LOOP", 0)); w8(0x2973, E("M_LEVEL", 0)); w8(0x2974, E("M_LEVEL", 0)); w8(0x2972, 0)
      for i, r in ipairs { 0, 4, 5, 2 } do w8(0x298c + i, r == s and 1 or 0) end
      w8(0x2987, 0x33); w8(0x2988, 0xac); w8(0x298c, s == 3 and 0x0e or 5); if s ~= 0 then w8(0x2989, 0x60) end
      if s == 1 or s == 3 then local b = E("M_FLOOR", 0) == 2
        w8(0x2972, b and (s == 1 and 8 or 9) or (s == 1 and 3 or 5)); w8(0x2988, b and 0x1a or 0xac); w8(0x2987, b and (s == 1 and 0xa3 or 0x26) or (s == 1 and 0xa3 or 0x5e))
        w8(0x298a, s == 1 and (b and 5 or 6) or (b and 6 or 0)); w8(0x298c, b and (s == 1 and 0x0b or 0x13) or (s == 1 and 5 or 0x0e)) end end end
  if E("M_SCORE", 0) > 0 and gs == 4 and r8(0x297d) == 0 then w8(0x297d, E("M_SCORE", 0)) end           -- 점수를 올린다(순위 입력 확인용)
  if gs == 4 and E("M_EXIT", 0) == 1 and n % 900 == 0 and r8(0x31fd) == 0 then w8(0x31fd, 1) end
  if E("M_END", 0) == 1 and gs == 4 and r8(0x2971) == 6 and n > 1500 then w8(0x31fd, 1); w8(0x2c04, 0x80); w8(0x2c06, 0x8e) end
  if gs == 4 and n % 12 == 0 then if rnd(3, n) == 0 or r8(0x2c04) == lx and r8(0x2c06) == ly then dir = 1 << rnd(4, n + 1) end; lx, ly = r8(0x2c04), r8(0x2c06) end
  p1 = dir | (n % 38 < 5 and 0x10 or 0) | (n % 46 < 5 and 0x20 or 0)
end
local function step()
  local t = {}; for a = 0x2800, 0x37ff do t[#t + 1] = string.char(r8(a)) end; out:write(table.concat(t))
  if want[n] then m.video:snapshot() end
  force(); if PCE then w8(lbl.io_system, 0xff - sys); w8(lbl.io_p1, 0xff - p1); w8(lbl.io_p2, 0xff) end
  if onstep then onstep(n) end
  n = n + 1; if n >= N then out:close(); m:exit() end
end
local at = PCE and lbl.far_s_irq_handler or 0x620a; local ph = PCE and (at >= 0xe000 and at - 0xe000 or at - 0xc000 + 0x2000) or at; local done = false
-- 아케이드에서 작업(방 그리기 등)이 끝나기 전에 온 인터럽트는 건너뛴다(RTI를 읽게 한다). PC 엔진판은 언제나 작업을 끝낸 뒤 다음 프레임으로 가기 때문이다
local function busy()
  if PCE then return false end
  local s = st["S"].value; local pc = r8(s + 10) * 256 + r8(s + 11); if pc == 0x7001 then return false end
  return not (pc >= 0x61a2 and pc <= 0x61a5 or pc >= 0x61bc and pc <= 0x61fb) or r8(r8(0x2914) * 256 + r8(0x2915)) < 0x80
end
t1 = sp:install_read_tap(ph, ph, "irq", function(o) if not done and st["CURPC"].value == at then
  done = true; if E("M_RAW", 0) == 0 and busy() then sp:write_u8(0x2007, 0); sp:write_u8(0x2007, 1); done = false; return 0x3b end; step(); done = false end end)
if not PCE then
  t2 = sp:install_read_tap(0x2400, 0x2402, "in", function(o, d) return o == 0x2400 and 0xff - sys or o == 0x2401 and 0xff - p1 or 0xff end)
end
if E("M_CHEAT", 1) == 1 then t3 = sp:install_write_tap(P(0x29b2), P(0x29b2), "caught", function(o, d) if d ~= 0 and r8(0x2920) ~= 0 then return 0 end end) end
-- M_WATCH="주소:프레임1-프레임2" 그 사이에 주소에 쓴 명령을 찍는다
local wa, w1, w2 = (os.getenv("M_WATCH") or ""):match("(%x+):(%d+)-(%d+)")
if wa then wa = tonumber(wa, 16); t9 = sp:install_write_tap(P(wa), P(wa), "watch", function(o, d) if n >= tonumber(w1) and n <= tonumber(w2) then
  local s = ""; for _, r in ipairs { "PC", "A", "B", "X", "Y", "U", "MPR4" } do if st[r] then s = s .. r .. "=" .. string.format("%X ", st[r].value) end end
  if PCE then for i = 0, 6 do s = s .. string.format("%02X ", r8(0x2000 + i)) end; s = s .. "stack "; for i = 1, 14 do s = s .. string.format("%02X ", r8(0x2100 + ((st["X"].value * 0 + st["S"].value + i) & 255))) end end
  print("WATCH", n, string.format("%04X <- %02X", wa, d), s) end end) end
-- M_AUDIT=1 자료 포인터로 이상한 곳(0-$27FF의 하드웨어 밖, 코드 $6000-$CF58)을 읽는 명령을 찾는다
if E("M_AUDIT", 0) == 1 then local seen = {}
  local function chk(o, d) local pc = st["CURPC"].value; if pc < 0x6097 or o >= pc and o < pc + 6 then return end
    local k = pc * 65536 + o; if not seen[k] and (o < 0x2000 or o >= 0x2600) then seen[k] = true; local q = seen[pc] or 0; seen[pc] = q + 1; if q < 6 then print("AUDIT", n, string.format("PC %04X read %04X = %02X stage %d", pc, o, d, r8(0x2971))) end end end
  if PCE then t7 = sp:install_read_tap(0x1fe000, 0x1fffff, "au", function(o, d) local pc = st["CURPC"].value; if pc >= 0x8000 and pc < 0xc000 and st["MPR4"].value < lbl.NATIVEBANK and not seen[pc] then seen[pc] = true; print("AUDIT", n, string.format("PC %X:%04X read IO %04X", st["MPR" .. (pc >> 13)].value, pc, o & 0x1fff)) end end)
  else t7 = sp:install_read_tap(0x0000, 0x27ff, "au0", chk); t8 = sp:install_read_tap(0x6000, 0xcf58, "au1", chk) end end
-- 멈춤 감시: 60프레임 동안 irq_handler를 부르지 않으면 어디에 있는지 찍고 끝낸다
local ln, lc, hang = -1, 0, 0
nh = emu.add_machine_frame_notifier(function() if n ~= ln then ln, lc = n, 0; return end; lc = lc + 1
  if lc >= 60 and PCE then local s = ""; for i = 0, 40 do s = s .. string.format("%02X ", r8(0x2000 + i)) end; local k = ""; for i = 1, 24 do k = k .. string.format("%02X ", r8(0x2100 + ((st["S"].value + i) & 255))) end
    print("HANG", n, string.format("PC %04X MPR4 %X A %X X %X Y %X", st["CURPC"].value, st["MPR4"].value, st["A"].value, st["X"].value, st["Y"].value), s, k); hang = hang + 1; if hang > 6 then out:close(); m:exit() end end end)
-- M_COMBO=1 화면에 나온 타일 조합(색 RAM의 비트 5-7, 번호) 가운데 pce/tools/combos.txt에 없는 것을 찍는다
if E("M_COMBO", 0) == 1 then local known, seen = {}, {}
  for l in io.lines("../pce/tools/combos.txt") do for x in l:gmatch("%x%x%x%x?") do known[tonumber(x, 16)] = true end end
  local prev = onstep; onstep = function(k) if prev then prev(k) end; if k % 5 ~= 0 then return end
    for a = 0x3c40, 0x3fbf do local c, v = sp:read_u8(P(a - 0x400)), sp:read_u8(P(a)); local id = (c & 0xe0) << 3 | v; if not seen[id] then seen[id] = true; if not known[id] then print("COMBO", k, string.format("%04X at %04X stage %d gs %d", id, a, r8(0x2971), r8(0x2908))) end end end end end
