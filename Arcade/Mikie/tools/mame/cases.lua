-- 드문 조건을 RAM에 직접 넣어 확인한다. M_CASE:
--   rank 순위표 STEP, sound 효과음 $0B, secret 숨은 문구, lives 숨은 잔기 설정, items 물건 표시 시간(M_STOCK0/M_STOCK1),
--   patrol 순찰 정지, target 없는 상대 조준, bonus 보너스 점수 넘침, cp1-cp4 복제 방지, ext 추가 ROM 표시
local E = function(n, d) return tonumber(os.getenv(n) or "") or d end
local case = os.getenv("M_CASE")
if os.getenv("M_SEED") then math.randomseed(E("M_SEED")) end
local m = manager.machine
local cpu = m.devices[":maincpu"]
local mem = cpu.spaces["program"]
local out = io.open("log/" .. (os.getenv("M_TAG") or case) .. ".log", "a")
local r8, w8 = function(a) return mem:read_u8(a) end, function(a, v) mem:write_u8(a, v) end
local pc = function() return cpu.state["CURPC"].value end
taps = {}
local busy = false
-- 두 세트에 똑같이 있는 자리: mikie 주소 -> mikiehs 주소. $d301은 "KONAMI" 문자열이다
local HS = os.getenv("M_SET") == "mikiehs"
local MAP = { [0x886b] = 0x8856, [0x8858] = 0x8843, [0xd301] = 0xd151, [0x6089] = 0x6089, [0x3d62] = 0x3d62, [0x648e] = 0x6493, [0x6657] = 0x663e,
  [0x3da2] = 0x3da2, [0x6e6f] = 0x6e5a, [0x6e80] = 0x6e6b, [0x92be] = 0x92d2, [0x92ca] = 0x92de, [0x91dc] = 0x91f2, [0xcda9] = 0xcc57, [0x6225] = 0x6225 }
local function at(a) return HS and assert(MAP[a], string.format("mikiehs 주소를 모름: %04X", a)) or a end
if HS then assert(case ~= "sound", "mikiehs에는 이 효과음이 없다") end
local function exec(a, f) a = at(a); taps[#taps + 1] = mem:install_read_tap(a, a, "x" .. a, function()
  if busy or pc() ~= a then return end; busy = true; f(); busy = false end) end
local function once(k) seen = seen or {}; if seen[k] then return false end; seen[k] = true; return true end
local fr = 0
local function log(s, ...) out:write("f" .. fr .. " " .. string.format(s, ...) .. "\n"); out:flush() end
local function key(tag, name, v) m.ioport.ports[tag].fields[name]:set_value(v) end
for name, port in pairs { M_DSW1 = ":DSW1", M_DSW2 = ":DSW2" } do
  local v = tonumber(os.getenv(name) or "")
  if v then for _, f in pairs(m.ioport.ports[port].fields) do f.user_value = v & f.mask end end end
-- 복제 방지: 검사하는 명령이 읽는 값만 바꾼다
local function fake(a, pcs, f) a = at(a); for i, q in ipairs(pcs) do pcs[i] = at(q) end; taps[#taps + 1] = mem:install_read_tap(a, a, "f" .. a, function(o, d)
  local p = pc(); for _, q in ipairs(pcs) do if p == q then if once("fake") then log("FAKED read $%04X at pc=%04X", a, p) end; return d ~ 1 end end end) end
if case == "cp1" then fake(0xd301, { 0x6089 }, 1) end
if case == "cp2" then exec(0x648e, function() if once("c") then log("CHECK 648E") end end); fake(0x3d62, { 0x648e }, 1); exec(0x6657, function() if once("a") then log("EXEC bad_copy_crash") end end) end
if case == "cp3" then fake(0x3da2, { 0x6e6f }, 1); exec(0x6e80, function() if once("a") then log("EXEC 6E80 LBRA $D791") end end) end
if case == "cp4" then fake(0xd301, { 0x92be }, 1); exec(0x92be, function() log("CHECK 92BE obj1_on=%d", r8(0x2c38)) end)
  exec(0x92ca, function() if (seen or {}).fake and r8(0x2c38) == 0 and once("b") then log("obj1 removed") end end)
  if HS then exec(0x91dc, function()   -- 고함 검사 직전에 obj13을 주인공 앞으로 옮긴다 (강제). obj1이 나온 뒤에만
    local a, d = 0x2ed8, r8(0x2c0d); if r8(a) == 0 or r8(a + 1) == 0x0a or not (r8(0x2c38) > 0 or (seen or {}).fake) then return end
    local dx, dy = ({ [0] = 8, 0, -8, 0 })[d], ({ [0] = 0, -8, 0, 8 })[d]
    for _, o in ipairs { 0, 0x28 } do w8(a + o + 4, (r8(0x2c04 + o) + dx) & 255); w8(a + o + 6, (r8(0x2c06 + o) + dy) & 255) end; if once("put") then log("FORCED obj13 in front") end end) end end
if case == "ext" then for i = 0x5ff0, 0x5fff do taps[#taps + 1] = mem:install_read_tap(i, i, "e" .. i, function(o)
  if fr >= E("M_AT", 0) then if once("x" .. pc()) then log("ext read pc=%04X", pc()) end; return i % 2 == 0 and 0x55 or 0xaa end end) end
  exec(0xcda9, function() log("EXEC JMP $4000") end); exec(0x6225, function() if once("j") then log("EXEC JMP $5000") end end) end
if case == "target" then
  exec(0x886b, function() w8(0x2c2c, 0x18); w8(0x2c2e, 0x18); log("FORCED player at 18,18; obj10 on=%d x=%02X y=%02X", r8(0x2e30), r8(0x2e5c), r8(0x2e5e)) end)
  exec(0x8858, function() local y = cpu.state["Y"].value - 0x28; log("TARGET %04X active=%d", y, r8(y)) end) end
if case == "patrol" then taps[#taps + 1] = mem:install_write_tap(0x29b2, 0x29b2, "caught", function(o, d) if d ~= 0 and r8(0x2920) ~= 0 then return 0 end end) end   -- 잡히지 않게
local smem = m.devices[":audiocpu"].spaces["program"]
local sbusy, notes = false, 0
if case == "sound" then taps[#taps + 1] = smem:install_write_tap(0x40ae, 0x40ae, "n", function() notes = notes + 1 end) end   -- 둘째 채널의 음 시간 변수
local stage = ({ items = 4, target = 4, cp4 = HS and 4 or 0, patrol = 1 })[case] or 0
local forced, play, st0 = false, 0, nil
local lastframe, prev = 0, {}
notifier = emu.add_machine_frame_notifier(function()
  fr = fr + 1
  if case == "cp1" and fr % 300 == 0 then log("pc=%04X main_state=%d", pc(), r8(0x2902)) end
  if (case == "cp2" or case == "cp3") and fr % 300 == 0 then log("pc=%04X main=%d attract=%d frame=%d", pc(), r8(0x2902), r8(0x2905), mem:read_u16(0x2921)) end
  if case == "sound" then   -- 조용할 때 슬롯 1, 6에 명령 $0B, $0C를 넣는다 (강제). 명령 해석 루틴이 하는 일과 같다
    if fr > 1290 then return end
    if fr == 1050 then for a, v in pairs { [0x4001] = 0, [0x400b] = 0, [0x4000] = 0x0b, [0x400a] = 0x0c } do smem:write_u8(a, v) end; log("FORCED sound slots 0B/0C") end
    for a, k in pairs { [0x4000] = "ch1", [0x400a] = "ch2" } do local v = smem:read_u8(a)
      if fr >= 1050 and v ~= prev[k] then log("%s slot command=%02X", k, v); prev[k] = v end end
    return end
  if case == "ext" then if fr % 60 == 0 and fr < 1500 then log("pc=%04X", pc()) end return end
  if fr < 720 and case ~= "secret" then return end
  if case == "cp2" then local t = fr % 1200; key(":SYSTEM", "Coin 1", t >= 20 and t < 30 and 1 or 0) end   -- 코인만 넣는다
  if case == "cp1" or case == "cp2" or case == "cp3" then return end
  if case == "secret" then
    if fr < 500 then return end
    key(":P1", "P1 Up", 1); key(":P2", "P2 Down", 1)
    local step = r8(0x2905) == 2 and r8(0x2908) or -1
    local c = r8(0x2fbc)
    if step == 6 and c < 4 then k = (k or 0) + 1; key(":SYSTEM", "1 Player Start", k % 8 < 4 and 1 or 0) else key(":SYSTEM", "1 Player Start", 0) end
    if step == 6 and prev.c ~= c then log("open step 6 count=%d", c); prev.c = c end
    local s = r8(0x2fbb); if (step == 7 or step == 8) and s ~= prev.s then log("step=%d secret_timer=%d", step, s); prev.s = s; if s == 4 then m.video:snapshot() end end
    return end
  if case == "rank" then
    if r8(0x2905) == 4 and r8(0x2902) == 1 then
      if r8(0x2908) == 0 then for i, v in ipairs { 5, 6, 7, 9, 10 } do w8(0x2a00 + 9 * (i - 1) + 3, 0); w8(0x2a00 + 9 * (i - 1) + 4, v) end; if once("r") then log("FORCED loops 5,6,7,9,10 (expected STEP 6,7,8,10,11)") end end
      if r8(0x2908) == 2 then prev.n = (prev.n or 0) + 1; if prev.n == 40 then m.video:snapshot(); log("snapshot") end end end
    return end
  -- 게임 시작
  local t = fr % 1200
  if r8(0x2920) == 0 then key(":SYSTEM", "Coin 1", t >= 20 and t < 30 and 1 or 0); key(":SYSTEM", "1 Player Start", t >= 160 and t < 170 and 1 or 0); return end
  key(":SYSTEM", "Coin 1", 0); key(":SYSTEM", "1 Player Start", 0)
  local gs = r8(0x2908)
  if case == "lives" then if gs == 4 and once("l") then log("lives=%d dsw1=%02X dsw2=%02X", r8(0x2970), r8(0x292f), r8(0x2930)) end return end
  if gs == 1 and not forced then forced = true
    if stage == 4 then w8(0x2971, 4); w8(0x2972, 0); w8(0x298d, 0); w8(0x298e, 1); w8(0x2989, 0xff); log("FORCED stage 4") end end
  if gs == 1 and case == "patrol" and once("p") then w8(0x2971, 1); w8(0x2972, 3); w8(0x298d, 0); w8(0x2987, 0xa3); w8(0x2988, 0xac); w8(0x298a, 6); w8(0x298c, 5); w8(0x2989, 0x60); log("FORCED stage 1, top floor") end
  if gs ~= 4 then return end
  play = play + 1; w8(0x29b2, 0)
  if case == "items" then w8(0x2c38, 0); w8(0x2ed8, 0); w8(0x2df8, 0)
    if play == 60 then w8(0x2b0d, E("M_STOCK0", 1)); w8(0x2b0e, E("M_STOCK1", 1)); w8(0x2b0f, 0); log("FORCED stock %d,%d,0", E("M_STOCK0", 1), E("M_STOCK1", 1)) end
    local on = r8(0x3038); if on ~= prev.on then log("sign sprite on=%d (shown for %d frames)", on, play - (prev.t or play)); prev.on = on; prev.t = play end end
  if case == "patrol" then
    local a = E("M_AT", 300)
    if play >= a and play < a + 40 then if play == a then z = r8(0x2c02) end; w8(0x2c02, 0) end
    if play == a or play == a + 40 then log("FORCED player zone %s", play == a and "0 (elsewhere)" or "restored"); if play > a then w8(0x2c02, z) end end
    local s = string.format("obj13 on=%d dir=%d zone=%d player_zone=%d", r8(0x2ed8), r8(0x2ef0), r8(0x2eda), r8(0x2c02))
    if s ~= prev.s or play % 600 == 0 then log("%s x=%02X y=%02X lastturn=%02X", s, r8(0x2edc), r8(0x2ede), r8(0x2ef3)); prev.s = s end end
  if case == "bonus" then
    if play == 60 then for i, v in ipairs { 0x99, 0x99, 0x50, 0x00 } do w8(0x297b + i, v) end; w8(0x2976, 0x99); w8(0x2977, 0x98); w8(0x2944, 1); log("FORCED score 99995000, next_bonus 9998, lives=%d step=%02X%02X", r8(0x2970), r8(0x2945), r8(0x2946)) end
    if play > 60 and play % 20 == 1 and play < 1200 then log("lives=%d next=%02X%02X", r8(0x2970), r8(0x2976), r8(0x2977)) end end
  if case == "target" or case == "cp4" then
    if fr % 10 == 0 then for _, d in ipairs { "P1 Left", "P1 Right", "P1 Up", "P1 Down" } do key(":P1", d, 0) end
      local px, py = r8(0x2c04), r8(0x2c06)
      local o = HS and case == "cp4" and 0x2ed8 or 0x2c38   -- mikiehs에서는 obj1에게 고함이 통하지 않아 방 4에서 obj13을 쫓는다
      local tx, ty = r8(o + 4), r8(o + 6)
      if math.random(case == "target" and 1 or 4) == 1 then key(":P1", ({ "P1 Left", "P1 Right", "P1 Up", "P1 Down" })[math.random(4)], 1)
      elseif math.abs(ty - py) > 4 then key(":P1", ty > py and "P1 Up" or "P1 Down", 1)
      else key(":P1", tx > px and "P1 Right" or "P1 Left", 1) end end
    key(":P1", "P1 Button 1", fr % 16 < 4 and 1 or 0); key(":P1", "P1 Button 2", fr % 22 < 4 and 1 or 0) end
end)
stopper = emu.add_machine_stop_notifier(function() out:close() end)
