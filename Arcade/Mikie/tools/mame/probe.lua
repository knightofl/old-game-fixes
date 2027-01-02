-- 무작위 입력으로 게임을 돌리며 의심 지점의 레지스터/RAM을 기록한다.
-- 환경 변수: M_TAG 로그 이름, M_STAGE 시작 방, M_LOOP 바퀴 수, M_LEVEL 난이도, M_SEED,
--   M_CHEAT=1 잡히지 않음, M_SNAP n프레임마다 화면, M_EXIT=1 출구를 연다. 강제로 바꾼 값은 FORCED로 기록한다.
local E = function(n, d) return tonumber(os.getenv(n) or "") or d end
local m = manager.machine
local cpu, snd = m.devices[":maincpu"], m.devices[":audiocpu"]
local mem, smem = cpu.spaces["program"], snd.spaces["program"]
local out = io.open("log/" .. (os.getenv("M_TAG") or "run") .. ".log", "w")
math.randomseed(E("M_SEED", 1))
local r8 = function(a) return mem:read_u8(a) end
local r16 = function(a) return mem:read_u16(a) end
local reg = function(n) return cpu.state[n].value end
local fr, cnt, order = 0, {}, {}
local function note(k)
  if not cnt[k] then cnt[k] = { n = 0, first = fr, st = r8(0x2971), lp = r8(0x2983) }; order[#order + 1] = k end
  cnt[k].n = cnt[k].n + 1
end
local busy = false
taps = {}   -- 전역이어야 GC로 감시점이 사라지지 않는다
local HS = os.getenv("M_SET") == "mikiehs"   -- 코드 주소가 다르므로 mikie용 감시점은 걸지 않는다
-- 두 세트에 똑같이 있는 자리: mikie 주소 -> mikiehs 주소
local MAP = { [0xab86] = 0xab80, [0xaba6] = 0xaba0, [0xab9d] = 0xab97, [0xaba5] = 0xab9f, [0xabbd] = 0xabb7, [0xabc5] = 0xabbf,
  [0xcee7] = 0xcd95, [0xcf30] = 0xcdde, [0x8858] = 0x8843, [0x886b] = 0x8856, [0x88b0] = 0x889b, [0xb724] = 0xb6fe }
local function exec(a, f, hs)          -- 명령 $a가 실행되기 직전에 f를 부른다
  if HS and not hs then a = MAP[a]; if not a then return end elseif hs and not HS then return end
  taps[#taps + 1] = mem:install_read_tap(a, a, "x" .. a, function(o)
    if busy or reg("CURPC") ~= a then return end
    busy = true; f(); busy = false end)
end
local function rtap(a, name)
  taps[#taps + 1] = mem:install_read_tap(a, a, name, function(o)
    if busy then return end; local p = reg("CURPC"); if p >= 0xccdd and p < 0xcf59 or p < 0x6200 then return end
    busy = true; note(string.format("READ %s pc=%04X", name, p)); busy = false end)
end
-- 주인공 상태에 쓰는 모든 값
taps[#taps + 1] = mem:install_write_tap(0x2c01, 0x2c01, "state", function(o, d)
  if busy or r8(0x2920) == 0 then return end
  busy = true; note(string.format("STATE<-%02X pc=%04X", d, reg("CURPC"))); busy = false end)
for _, a in ipairs { 0x309a, 0x2f95, 0x2f96, 0x2964, 0x2966, 0x2969, 0x2f5a, 0x28ce, 0x3200 } do rtap(a, string.format("%04X", a)) end
exec(0x97bc, function() note("EXEC scene_dispatch 97BC") end)
exec(0x992c, function() note("SORT count=" .. r8(0x2951)) end)
exec(0x6271, function() note("SPRITES used=" .. (reg("U") - 0x2800) // 4) end)
for a, nm in pairs { [0xb319] = "B319 volley first round clock", [0xb2c9] = "B2C9 volley clock", [0x8924] = "8924 clear obj11", [0x9151] = "9151 headbutt sprite",
  [0x91f2] = "91F2 headbutt target test", [0xbf63] = "BF63 ending done", [0xbd11] = "BD11 snd 11", [0xbd25] = "BD25 snd 15", [0xbd8e] = "BD8E snd 2A", [0xb032] = "B032 enemy shake" } do
  exec(a, function() note(nm .. " stage=" .. r8(0x2971)) end, true) end
exec(0x9299, function() local u = reg("U") - 0x10; note(string.format("9299 SHOUT HIT stage=%d target=obj%d active=%d", r8(0x2971), (u - 0x2c00) // 0x38, r8(u))) end, true)
if HS then notes13 = emu.add_machine_frame_notifier(function() if r8(0x2920) ~= 0 and r8(0x2908) == 4 then
  local l = {}; for _, i in ipairs { 1, 2, 3, 9, 10, 13 } do local a = 0x2c00 + 0x38 * i; if r8(a) > 0 then l[#l + 1] = i end end
  note("PRESENT stage=" .. r8(0x2971) .. " obj " .. table.concat(l, ",")) end end) end
if E("M_CHASE", 0) > 0 then   -- 고함칠 때 주인공 앞에 그 객체가 있는 것처럼 상대 좌표를 옮긴다 (강제)
  exec(0x91f2, function() local a = 0x2c00 + 0x38 * E("M_CHASE"); if r8(a) == 0 or r8(a + 1) == 0x0a then return end
    local d = r8(0x2c0d); local dx, dy = ({ [0] = 8, 0, -8, 0 })[d], ({ [0] = 0, -8, 0, 8 })[d]
    for _, o in ipairs { 0, 0x28 } do for k, v in pairs { [4] = dx, [6] = dy } do mem:write_u8(a + o + k, (r8(0x2c00 + o + k) + v) & 255) end end
    note("FORCED obj" .. E("M_CHASE") .. " in front, stage=" .. r8(0x2971)) end, true) end
-- 길 찾기: 원래 결과와 짝이 되는 루틴대로 고친 결과를 비교
local function edge(col, ax, lo, hi, c1, c2, off)   -- 장애물 목록에서 첫 충돌이 있는가
  local u = r16(0x29b4); local n = 0
  while r8(u) ~= 0 and n < 40 do
    if col(u, ax) and r8(u + off) <= hi and r8(u + off) >= lo then return true end
    u = u + 4; n = n + 1 end
  return false
end
exec(0xab86, function()
  local yin = function(u, y) return y <= r8(u) and y >= r8(u + 1) end
  local hi, lo = r8(0x2950), r8(0x2951)
  local a, b = edge(yin, r8(0x2950), lo, hi, 0, 0, 3), edge(yin, r8(0x2955), lo, hi, 0, 0, 3)
  want = b; note("AB86 calls"); if a ~= b then note(string.format("AB86 DIFF orig=%s fixed=%s", a, b)) end end)
exec(0xaba6, function()
  local o = function(u, x) return x >= r8(u + 2) and x >= r8(u + 3) end
  local g = function(u, x) return x >= r8(u + 2) and x <= r8(u + 3) end
  local hi, lo, x = r8(0x2952), r8(0x2953), r8(0x2954)
  local a, b = edge(o, x, lo, hi, 0, 0, 0), edge(g, x, lo, hi, 0, 0, 0)
  want = b; note("ABA6 calls"); if a ~= b then note(string.format("ABA6 DIFF orig=%s fixed=%s", a, b)) end end)
-- 실제로 돌아간 결과(캐리)를 바른 판정과 견준다
for a, t in pairs { [0xab9d] = { "AB86", true }, [0xaba5] = { "AB86", false }, [0xabbd] = { "ABA6", true }, [0xabc5] = { "ABA6", false } } do
  exec(a, function() note("RESULT " .. t[1] .. (want == t[2] and " right" or " WRONG")) end) end
exec(0xcee7, function() note("SELFTEST rom_bad_count=" .. r8(0x300a)) end); exec(0xcf30, function() note("SELFTEST rom_bad_count=" .. r8(0x300a)) end)
exec(0xaa77, function() note("AIM X equal"); if r8(0x2950) ~= r8(0x295a) or r8(0x2951) ~= r8(0x295a) then note("AIM X equal, stale range") end end)
exec(0xaa88, function() note("AIM Y equal"); if r8(0x2952) ~= r8(0x295b) or r8(0x2953) ~= r8(0x295b) then note("AIM Y equal, stale range") end end)
exec(0xaf54, function() local x = reg("X"); note(string.format("AF54 X=%04X tested_on=%d obj1_on=%d", x, r8(x - 0x10) > 0 and 1 or 0, r8(0x2c38) > 0 and 1 or 0)) end)
exec(0x78d1, function() note(string.format("78D1 room2_init Y=%04X", reg("Y"))) end)
exec(0xb38a, function() note(string.format("B38A volley launch, aim_shot=%04X", r16(0x3101))) end)
exec(0xb398, function() note(string.format("B398 launch slot=%04X", reg("X"))) end)
exec(0xc35c, function()
  local x, d = reg("X"), nil
  if r8(0x2c38) > 0 then d = math.max(0x60, math.min(255, math.abs(r8(x - 12) - r8(0x2c3c)) + math.abs(r8(x - 10) - r8(0x2c3e)))) end
  out:write(string.format("f%d LEAVE stage=%d delay=%02X obj1=%d obj2=%d delay_by_obj1=%s\n", fr, r8(0x2971), reg("A"), r8(0x2c38), r8(0x2c70), d and string.format("%02X", d) or "-")) end)
exec(0x88b0, function() local y = reg("Y") - 0x28; if r8(y) == 0 then note(string.format("AIM candidate inactive %04X", y)) else note(string.format("AIM candidate active %04X", y)) end end)
exec(0x8858, function() local y = reg("Y") - 0x28; note(string.format("AIM TARGET %04X active=%d", y, r8(y) > 0 and 1 or 0)) end)
if E("M_CORNER", 0) == 1 then exec(0x886b, function() mem:write_u8(0x2c2c, 0x18); mem:write_u8(0x2c2e, 0x18); note("FORCED aim origin 18,18") end) end
exec(0xb724, function() note("PATROL dir=" .. r8(reg("X") + 8)) end)
exec(0xca22, function() note("THROWN CHECK in room " .. r8(0x2971)) end)
exec(0xca3c, function() note("THROWN HIT in room " .. r8(0x2971)) end)
if E("M_CHEAT", 1) == 1 then
  taps[#taps + 1] = mem:install_write_tap(0x29b2, 0x29b2, "caught", function(o, d)
    if d ~= 0 and r8(0x2920) ~= 0 then return 0 end end)
end
-- 사운드 CPU
taps[#taps + 1] = smem:install_read_tap(0x1e20, 0x1e20, "s1e20", function() if snd.state["CURPC"].value == 0x1e20 then note("SOUND EXEC 1E20") end end)
taps[#taps + 1] = smem:install_read_tap(0x1dc2, 0x1dc2, "s1dc2", function() if snd.state["CURPC"].value == 0x1dc2 then note("SOUND fx0c start") end end)

if E("M_SEAT", 0) == 1 then for i = 0, 8 do for _, o in ipairs { 0x20, 0x21 } do rtap(0x2ca8 + 0x38 * i + o, string.format("obj%d+%02X", 3 + i, o)) end end end
local function key(tag, name, v) m.ioport.ports[tag].fields[name]:set_value(v) end
for name, port in pairs { M_DSW1 = ":DSW1", M_DSW2 = ":DSW2", M_DSW3 = ":DSW3" } do
  local v = tonumber(os.getenv(name) or "")
  if v then for _, f in pairs(m.ioport.ports[port].fields) do f.user_value = v & f.mask end end
end
local dirs = { "P1 Left", "P1 Right", "P1 Up", "P1 Down" }
local forced, last, still, stillmax, lx, ly = false, "", 0, 0, 0, 0
notifier = emu.add_machine_frame_notifier(function()
  fr = fr + 1
  for a, nm in pairs { [0x4000] = 0x0b, [0x400a] = 0x0c } do       -- 효과음 $0B/$0C의 길이
    fxt = fxt or {}; if smem:read_u8(a) == nm then fxt[nm] = (fxt[nm] or 0) + 1 elseif fxt[nm] then note(string.format("FX %02X length=%d frames", nm, fxt[nm])); fxt[nm] = nil end end
  if fr < 400 then return end
  local t = (fr - 400) % 1200
  if r8(0x2920) == 0 then
    if E("M_NOCOIN", 0) == 1 then return end
    key(":SYSTEM", "Coin 1", (t >= 20 and t < 30) and 1 or 0)
    key(":SYSTEM", "1 Player Start", (t >= 160 and t < 170) and 1 or 0); forced = false; return end
  key(":SYSTEM", "Coin 1", 0); key(":SYSTEM", "1 Player Start", 0)
  local gs = r8(0x2908)
  if not forced and gs == 1 then
    forced = true; local s = E("M_STAGE", 0)
    if s > 0 or E("M_LOOP", 0) > 0 or E("M_LEVEL", 0) > 0 then
      mem:write_u8(0x2971, s); mem:write_u8(0x2983, E("M_LOOP", 0)); mem:write_u8(0x2973, E("M_LEVEL", 0)); mem:write_u8(0x2974, E("M_LEVEL", 0))
      mem:write_u8(0x2972, (s == 1 or s == 3) and (s == 1 and 3 or 5) or 0)
      for i, r in ipairs { 0, 4, 5, 2 } do mem:write_u8(0x298c + i, r == s and 1 or 0) end
      mem:write_u8(0x2987, 0x33); mem:write_u8(0x2988, 0xac); mem:write_u8(0x298c, s == 3 and 0x0e or 5)
      if s ~= 0 then mem:write_u8(0x2989, 0x60) end
      if s == 1 or s == 3 then          -- 입구 위치, Y, 구간 번호를 실제 표($D641, $F3DE)와 맞춘다
        local bottom = E("M_FLOOR", 0) == 2
        mem:write_u8(0x2972, bottom and (s == 1 and 8 or 9) or (s == 1 and 3 or 5))
        mem:write_u8(0x2988, bottom and 0x1a or 0xac); mem:write_u8(0x2987, bottom and (s == 1 and 0xa3 or 0x26) or (s == 1 and 0xa3 or 0x5e))
        mem:write_u8(0x298a, s == 1 and (bottom and 5 or 6) or (bottom and 6 or 0)); mem:write_u8(0x298c, bottom and (s == 1 and 0x0b or 0x13) or (s == 1 and 5 or 0x0e)) end
      out:write(string.format("f%d FORCED stage=%d loop=%d level=%d\n", fr, s, E("M_LOOP", 0), E("M_LEVEL", 0))) end
  end
  if gs == 4 and E("M_EXIT", 0) == 1 and fr % 1200 == 0 and r8(0x31fd) == 0 then mem:write_u8(0x31fd, 1); out:write("f" .. fr .. " FORCED exit_open\n") end
  if E("M_END", 0) == 1 and gs == 4 and r8(0x2971) == 6 and fr > 2300 then   -- 정원: 하트를 다 모은 것으로 하고 출구 자리에 세운다
    mem:write_u8(0x31fd, 1); mem:write_u8(0x2c04, 0x80); mem:write_u8(0x2c06, 0x8e); out:write("f" .. fr .. " FORCED garden exit\n") end
  if gs == 4 and fr % 12 == 0 then
    if math.random(3) == 1 or r8(0x2c04) == lx and r8(0x2c06) == ly then
      for _, d in ipairs(dirs) do key(":P1", d, 0) end; key(":P1", dirs[math.random(4)], 1) end
    lx, ly = r8(0x2c04), r8(0x2c06)
  end
  key(":P1", "P1 Button 1", fr % 38 < 5 and 1 or 0); key(":P1", "P1 Button 2", fr % 46 < 5 and 1 or 0)
  -- obj13이 방향 0으로 멈춰 있는 시간
  if gs == 4 and r8(0x2ed8) > 0 and (r8(0x2971) == 1 or r8(0x2971) == 3) and r8(0x2ef0) == 0 then still = still + 1 else
    if still > 60 then out:write(string.format("f%d OBJ13 stood still (dir 0) %d frames, x=%02X zone=%d player zone=%d\n", fr, still, r8(0x2edc), r8(0x2eda), r8(0x2c02))) end; still = 0 end
  if still > stillmax then stillmax = still end
  local s = string.format("gs=%d stage=%d loop=%d exit=%d caught=%d", gs, r8(0x2971), r8(0x2983), r8(0x31fd) > 0 and 1 or 0, r8(0x29b2))
  if s ~= last then out:write(string.format("f%d %s lives=%d\n", fr, s, r8(0x2970))); last = s end
  if E("M_BUTT", 0) == 1 and gs == 4 and r8(0x2c01) == 4 and r8(0x31f8) == 6 then m.video:snapshot(); out:write(string.format("f%d BUTT SNAP dir=%d x=%02X y=%02X\n", fr, r8(0x2c0d), r8(0x2c04), r8(0x2c06))) end
  local sn = E("M_SNAP", 0); if sn > 0 and fr % sn == 0 then m.video:snapshot()
    local t = {}; for i = 0, 16 do local a = 0x2c00 + 0x38 * i; if r8(a) > 0 then t[#t + 1] = string.format("obj%d(x%02X y%02X t%02X)", i, r8(a + 4), r8(a + 6), r8(a + 8)) end end
    out:write("f" .. fr .. " SNAP stage=" .. r8(0x2971) .. " gs=" .. gs .. " " .. table.concat(t, " ") .. "\n") end
end)
stopper = emu.add_machine_stop_notifier(function()
  out:write("---- counts\nobj13 longest dir0 = " .. stillmax .. "\n")
  table.sort(order)
  for _, k in ipairs(order) do local v = cnt[k]; out:write(string.format("%s n=%d first=f%d stage=%d loop=%d\n", k, v.n, v.first, v.st, v.lp)) end
  out:close()
end)
