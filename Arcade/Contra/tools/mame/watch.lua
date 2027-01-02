-- Questions about the running game. lib.lua plays (its variables work); this logs to stdout.
-- K_PC="8675,b0:79A2" log registers when that instruction runs (first K_N lines each, default 8; totals at the end)   K_SHOW="X-0F,1080:4,tmp" memory shown with each line (register+/-hex or address, :bytes)
-- K_WR="1080,10F1-10F3" / K_RD log writes / reads (value, PC)   K_SET="8675/1080=01,b0:79A2/X+05=80" write memory when the PC is reached   K_WHEN="ADDR=VAL" log only while this byte holds
-- K_SNAPS=n snapshot after each of the first n logged K_PC lines (-snapname "tag/%i")
dofile("../tools/mame/lib.lua"); local N, snaps, want, count = E("K_N", 8), E("K_SNAPS", 0), false, {}
local wa, wv = (os.getenv("K_WHEN") or ""):match("(%x+)=(%x+)"); if wa then wa = tonumber(wa, 16); wv = tonumber(wv, 16) end
local function ea(s) local r, g, o = s:match("^([XYUS])([%+%-])(%x+)$"); if r then return st[r].value + (g == "+" and 1 or -1) * tonumber(o, 16) & 0xffff end return tonumber(s, 16) end
local function show() local t = {}; for s in (os.getenv("K_SHOW") or ""):gmatch("[^,]+") do local e, n = s:match("^(.-):(%d+)$"); e = e or s; local a, h = ea(e), ""
  for i = 0, (tonumber(n) or 1) - 1 do h = h .. string.format("%02X", rd(a + i)) end; t[#t + 1] = e .. "=" .. h end return table.concat(t, " ") end
local function line(k, txt) if wa and rd(wa) ~= wv then return end; count[k] = (count[k] or 0) + 1; if count[k] <= N then print(string.format("f%d s%d/%d/%d %s %s", fr, rd(0x1005), rd(0x10c6), rd(0x10c7), txt, show())); return true end end
for q in (os.getenv("K_SET") or ""):gmatch("[^,]+") do local s, e, v = q:match("^(.-)/(.-)=(%x+)$"); local b, a = parse(s)
  taps[#taps + 1] = sp:install_read_tap(a, a, "s" .. q, function() if pc() == a and (not b or b == bank) then wr(ea(e), tonumber(v, 16)) end end) end
for s in (os.getenv("K_PC") or ""):gmatch("[^,]+") do local b, a = parse(s); count[s] = 0
  taps[#taps + 1] = sp:install_read_tap(a, a, "w" .. s, function() if pc() == a and (not b or b == bank) then
    if line(s, string.format("%s A=%02X B=%02X X=%04X Y=%04X U=%04X", s, st["A"].value, st["B"].value, st["X"].value, st["Y"].value, st["U"].value)) and snaps > 0 then snaps = snaps - 1; want = true end end end) end
for _, k in ipairs({ "K_WR", "K_RD" }) do for s in (os.getenv(k) or ""):gmatch("[^,]+") do local a, b = s:match("^(%x+)-?(%x*)$"); a = tonumber(a, 16); b = tonumber(b, 16) or a
  local f = function(o, d) line(k .. s, string.format("%s %04X=%02X by %s X=%04X", k == "K_WR" and "write" or "read", o, d & 0xff, where(pc()), st["X"].value)) end
  taps[#taps + 1] = k == "K_WR" and sp:install_write_tap(a, b, k .. s, f) or sp:install_read_tap(a, b, k .. s, f) end end
hooks[#hooks + 1] = function() if want then want = false; m.video:snapshot() end end
stopper = emu.add_machine_stop_notifier(function() for k, n in pairs(count) do print("total", k, n) end end)
