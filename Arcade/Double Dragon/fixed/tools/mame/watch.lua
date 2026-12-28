-- Questions about the running arcade game: sync.lua plays (all its variables work: K_AI K_WEAK K_KEEP K_TWO K_SEED K_MISSION K_MAX K_POKE), this logs. Output: stdout
-- K_PC="B806,b5:6910"   log registers each time the instruction there is executed (at most K_N, default 10, lines per address; a total is printed at the end)
-- K_SHOW="X+17,X+1B:2,0AEC,36"   memory shown with each line; register+hex offset or address, :bytes
-- K_WR="0E13,0AF6-0AF9"   log writes (value, PC of the writer); K_RD the same for reads      K_SET="b5:6910/X+17=80,B806/0AEC=1"   write memory when that PC is reached
-- K_SNAPS=n   snapshot at the next frame after each of the first n logged K_PC lines (-snapname "tag/%i")
local E = function(n, d) return tonumber(os.getenv(n) or "") or d end
dofile("../tools/mame/sync.lua")
local m = manager.machine; local cpu = m.devices[":maincpu"]; local sp = cpu.spaces["program"]; local st = cpu.state; local bank, N, snaps, want = 0, E("K_N", 10), E("K_SNAPS", 0), false
wtap = {}; wtap[1] = sp:install_write_tap(0x3808, 0x3808, "wb", function(o, d) bank = d >> 5 end)
local function pcs() local p = st["CURPC"].value; return (p >= 0x4000 and p < 0x8000) and string.format("b%d:%04X", bank, p) or string.format("%04X", p) end
local function where(s) local b, a = s:match("^b(%d):(%x+)$"); if b then return tonumber(b), tonumber(a, 16) end return nil, tonumber(s, 16) end
local function ea(s) local r, o = s:match("^([XYUS])%+(%x+)$"); if r then return st[r].value + tonumber(o, 16) & 0xffff end return tonumber(s, 16) end
local function show() local t = {}
  for s in (os.getenv("K_SHOW") or ""):gmatch("[^,]+") do local e, n = s:match("^(.-):(%d+)$"); e = e or s; local a = ea(e); local h = ""
    for i = 0, (tonumber(n) or 1) - 1 do h = h .. string.format("%02X", sp:read_u8(a + i)) end; t[#t + 1] = e .. "=" .. h end
  return table.concat(t, " ") end
local count = {}
local function line(key, txt) count[key] = (count[key] or 0) + 1; if count[key] <= N then print(string.format("pass %s mis %d/%d/%d %s", tostring(sync_n or "-"), sp:read_u8(0x36), sp:read_u8(0x37), sp:read_u8(0x38), txt)); return true end end
for s in (os.getenv("K_PC") or ""):gmatch("[^,]+") do local b, a = where(s); count[s] = 0
  wtap[#wtap + 1] = sp:install_read_tap(a, a, "w" .. s, function(o) if st["CURPC"].value == a and (not b or b == bank) then
    if line(s, string.format("%s A=%02X B=%02X X=%04X Y=%04X U=%04X S=%04X %s", s, st["A"].value, st["B"].value, st["X"].value, st["Y"].value, st["U"].value, st["S"].value, show())) and snaps > 0 then snaps = snaps - 1; want = true end end end) end
for q in (os.getenv("K_SET") or ""):gmatch("[^,]+") do local s, e, v = q:match("^(.-)/(.-)=(%x+)$"); local b, a = where(s)
  wtap[#wtap + 1] = sp:install_read_tap(a, a, "s" .. q, function(o) if st["CURPC"].value == a and (not b or b == bank) then sp:write_u8(ea(e), tonumber(v, 16)) end end) end
for _, k in ipairs({ "K_WR", "K_RD" }) do for s in (os.getenv(k) or ""):gmatch("[^,]+") do local a, b = s:match("^(%x+)-?(%x*)$"); a = tonumber(a, 16); b = tonumber(b, 16) or a
  local f = function(o, d) line(k .. s, string.format("%s %04X=%02X by %s X=%04X %s", k == "K_WR" and "write" or "read", o, d, pcs(), st["X"].value, show())) end
  wtap[#wtap + 1] = k == "K_WR" and sp:install_write_tap(a, b, k .. s, f) or sp:install_read_tap(a, b, k .. s, f) end end
wf = emu.add_machine_frame_notifier(function() if want then want = false; m.video:snapshot() end end)
ws = emu.add_machine_stop_notifier(function() for k, n in pairs(count) do print("total", k, n) end end)
