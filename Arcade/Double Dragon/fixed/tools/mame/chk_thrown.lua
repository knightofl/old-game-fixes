-- W_SET replaces K_SET (mame.sh uses K_SET as the system name)
local ge = os.getenv; os.getenv = function(k) if k == "K_SET" then return ge("W_SET") end return ge(k) end
-- wrapper of watch.lua: coverage of b5:6000-7FFF, text messages, overflow of the squared distance, item counters below 0
dofile("../tools/mame/watch.lua")
local m = manager.machine; local cpu = m.devices[":maincpu"]; local sp = cpu.spaces["program"]; local st = cpu.state; local bank = 0
w5 = {}; w5[1] = sp:install_write_tap(0x3808, 0x3808, "b5w", function(o, d) bank = d >> 5 end)
local cov = {}; local ov, near = 0, 0; local neg = {}; local msgs = {}
local r = function(a) return sp:read_u8(a) end
local function where() return string.format("pass %s mis %d/%d/%d", tostring(sync_n or "-"), r(0x36), r(0x37), r(0x38)) end
local last = -1
w5[2] = sp:install_read_tap(0x5ffe, 0x7fff, "b5c", function(o) if bank ~= 5 then return end
  local pc = st["CURPC"].value; if pc == last then return end; last = pc
  if pc < 0x5fff or pc > 0x7fff then return end
  if pc >= 0x6000 then cov[pc] = (cov[pc] or 0) + 1 end
  if pc == 0x5fff then local a = st["A"].value; msgs[a] = (msgs[a] or 0) + 1
    if msgs[a] <= 3 then local s = st["S"].value; print(string.format("%s text %02X", where(), a)) end end
  if pc == 0x6ee5 or pc == 0x6f2c then near = near + 1; local d = st["A"].value * 256 + st["B"].value; local s = st["S"].value; local e = r(s) * 256 + r(s + 1)
    if d + e > 65535 then ov = ov + 1; if ov <= 15 then local x = st["X"].value; print(string.format("%s square overflow X=%04X dx=%02X dy=%02X code=%02X y=%04X", where(), x, r(x + (pc == 0x6ee5 and 0x3a or 0x3c)), r(x + (pc == 0x6ee5 and 0x3b or 0x3d)), (d + e & 0xffff) >> 8, r(x+6)*256+r(x+7))) end end end
end)
w5[3] = sp:install_write_tap(0x0e37, 0x0e3b, "cnt", function(o, d) if d > 0x7f then neg[o] = (neg[o] or 0) + 1; print(string.format("%s counter %04X=%02X by b%d:%04X", where(), o, d, bank, st["CURPC"].value)) end end)
we = emu.add_machine_stop_notifier(function()
  print("near", near, "overflow", ov); local t = {}; for a, n in pairs(msgs) do t[#t + 1] = string.format("%02X:%d", a, n) end; table.sort(t); print("msgs", table.concat(t, " "))
  local f = io.open("log/" .. (os.getenv("K_TAG") or "x") .. ".pc", "w"); for a, n in pairs(cov) do f:write(string.format("X main 5 %04X %d\n", a, n)) end; f:close() end)

-- forced situations: W_BOSS=1 record 0 is the last boss while $6ABD runs; W_HOLD=1 clock at 0 whenever a player holds somebody; W_LEAVE=pass boss flag set at that pass
local BOSS, HOLD, LEAVE = ge("W_BOSS"), ge("W_HOLD"), tonumber(ge("W_LEAVE") or "")
local w = function(a, v) sp:write_u8(a, v) end
if BOSS then w5[10] = sp:install_read_tap(0x6abd, 0x6abd, "boss", function() if bank == 5 and st["CURPC"].value == 0x6abd and st["X"].value == 0x45e and (sync_n or 0) > 60 then w(0x45f, 2); w(0x38, 1); w(0x45e+0x1f, 0x40) end end)
  w5[11] = sp:install_read_tap(0xba6a, 0xba6a, "bossx", function() if st["CURPC"].value == 0xba6a then w(0x38, 0) end end) end
if HOLD then w5[12] = sp:install_read_tap(0x6dd0, 0x6dd0, "hold", function() if bank == 5 and st["CURPC"].value == 0x6dd0 then local x = st["X"].value; local s = r(x + 0x1b) & 0x3f
    if s == 6 or s == 8 or s == 9 then w(0xe5d, 0); w(0xe5e, 0); print(where(), "clock 0, state", s, "partner", string.format("%02X%02X", r(x+0x2d), r(x+0x2e))) else w(0xe5e, 0x50) end end end) end
if LEAVE then w5[13] = sp:install_read_tap(0x6b2b, 0x6b2b, "leave", function() if bank == 5 and st["CURPC"].value == 0x6b2b and sync_n == LEAVE then w(0x9f2, r(0x9f2) | 0x80) end end) end

if ge("W_IMM") then w5[14] = sp:install_read_tap(0x6abd, 0x6abd, "imm", function() if bank == 5 and st["CURPC"].value == 0x6abd then local x = st["X"].value; if r(x + 1) == 2 and r(x + 0x1f) > 0 and r(x + 0x1f) < 0x30 then w(x + 0x1f, 0x35) end end end) end

if ge("W_BIMM") then w5[15] = sp:install_read_tap(0x6945, 0x6945, "bimm", function() if bank == 5 and st["CURPC"].value == 0x6945 then local x = st["X"].value; local e = r(x + 0x1f)
  if e > 0 and e < 0x80 then w(x + 0x1f, r(x + 1) == 2 and 0x35 or 1) end end end) end
local thrown = 0
if ge("W_THR") then w5[16] = sp:install_read_tap(0x66f1, 0x66f1, "thr", function() if bank == 5 and st["CURPC"].value == 0x66f1 and (sync_n or 0) > 500 and thrown < 3 then local x = st["X"].value
  if r(x) < 0xc0 or r(x + 0x1b) & 0x3f ~= 0 or r(0x75b) ~= 0 then return end; thrown = thrown + 1; local t = thrown == 2 and 0x45 or 0x25
  w(x + 0x34, 0x82); w(x + 0x35, 0x07); w(x + 0x36, 0x5b); w(0x75b + 0x16, 0); w(0x75b + 0x17, 3); w(0x75b + 0x34, t); w(0x75b + 0x1b, 2)
  print(where(), string.format("item with thrower bits %02X hits enemy %04X", t, x)) end end) end
