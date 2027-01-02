-- coverage + events for the main flow. F_PRESS="frame:PORT:bit[:hold],.."  F_SNAP="frame,.." F_CHG="1005,107C:4,.." print on change
-- F_WHEN="ADDR=VAL,..;ADDR=VAL,..|..." once, when the condition holds: do the writes ("P:SYSTEM:8" presses). F_CMD=1 log each different command run and request; "CMD:0600" in F_WHEN adds a drawing command
dofile("../tools/mame/pvtrace.lua")
local function split(v, p) local t = {}; for s in (os.getenv(v) or ""):gmatch(p or "[^,]+") do t[#t + 1] = s end return t end
local press, snap, chg, when = {}, {}, {}, {}
for _, s in ipairs(split("F_PRESS")) do local f, p, b, h = s:match("(%d+):(%w+):(%x+):?(%d*)"); press[#press + 1] = { tonumber(f), ":" .. p, tonumber(b, 16), tonumber(h) or 4 } end
for _, s in ipairs(split("F_SNAP")) do snap[tonumber(s)] = true end
for _, s in ipairs(split("F_CHG")) do local a, n = s:match("(%x+):?(%d*)"); chg[#chg + 1] = { s, tonumber(a, 16), tonumber(n) or 1, "" } end
for _, s in ipairs(split("F_WHEN", "[^|]+")) do local c, w = s:match("(.-);(.*)"); local e = { c = {}, w = {} }
  for a, o, v in c:gmatch("(%x+)([=<>~])(%x+)") do e.c[#e.c + 1] = { tonumber(a, 16), o, tonumber(v, 16) } end
  for a, v in w:gmatch("(%x%x%x%x)=(%x%x)") do e.w[#e.w + 1] = { tonumber(a, 16), tonumber(v, 16) } end; e.snap = w:match("SNAP"); e.cmd = {}; for x in w:gmatch("CMD:(%x+)") do e.cmd[#e.cmd + 1] = tonumber(x, 16) end; e.d = tonumber(w:match("DELAY(%d+)") or "0"); for p, b in w:gmatch("P:(%w+):(%x+)") do e.p = { ":" .. p, tonumber(b, 16) } end
  when[#when + 1] = e end
local function setp(port, bit, on) for _, f in pairs(m.ioport.ports[port].fields) do if f.mask == bit then f:set_value(on and 1 or 0) end end end
hooks[#hooks + 1] = function()
  for _, p in ipairs(press) do if fr >= p[1] and fr < p[1] + p[4] then setp(p[2], p[3], true) elseif fr == p[1] + p[4] then setp(p[2], p[3], false) end end
  local n = 0; local i = 1; while i <= #when do local e = when[i]; local ok = true
    if not e.at then for _, c in ipairs(e.c) do local x = c[1] == 0 and fr or rd(c[1]); ok = ok and (c[2] == "=" and x == c[3] or c[2] == ">" and x > c[3] or c[2] == "<" and x < c[3] or c[2] == "~" and x ~= c[3]) end; if ok then e.at = fr + e.d end end
    if e.at and fr >= e.at then for _, w in ipairs(e.w) do wr(w[1], w[2]) end; for _, x in ipairs(e.cmd) do local q = rw(0x100c); wr(q, x >> 8); wr(q + 1, x & 255); q = q + 2; if q > 0x11af then q = 0x1170 end; wr(0x100c, q >> 8); wr(0x100d, q & 255) end; if e.p then press[#press + 1] = { fr, e.p[1], e.p[2], 4 } end; if e.snap then snap[fr + 1] = true end
      print("f" .. fr .. " event " .. i); table.remove(when, i); break -- in order
    else break end end
  local t = {}; for _, c in ipairs(chg) do local h = ""; for k = 0, c[3] - 1 do h = h .. string.format("%02X", rd(c[2] + k)) end; if h ~= c[4] then t[#t + 1] = c[1] .. ": " .. c[4] .. ">" .. h; c[4] = h end end
  if #t > 0 then print("f" .. fr, table.concat(t, "  ")) end
  if snap[fr] then print("snap f" .. fr); m.video:snapshot() end end
if E("F_CMD", 0) == 1 then local seen, req = {}, {}
  taps[#taps + 1] = sp:install_read_tap(0x8124, 0x8124, "cmd", function() if pc() == 0x8124 then local k = string.format("%02X%02X", st["A"].value >> 1, st["B"].value); if not seen[k] then seen[k] = 0; print("cmd " .. k .. " f" .. fr) end; seen[k] = seen[k] + 1 end end) end
local nc = {}; for _, s in ipairs(split("F_COUNT")) do local b, a = parse(s); taps[#taps + 1] = sp:install_read_tap(a, a, "n" .. s, function() if pc() == a and (not b or b == bank) then nc[s] = (nc[s] or 0) + 1; if E("F_CN", 6) >= nc[s] then print(string.format("f%d at %s bank %X A=%02X B=%02X X=%04X Y=%04X U=%04X from %04X", fr, s, bank, st["A"].value, st["B"].value, st["X"].value, st["Y"].value, st["U"].value, rw(st["S"].value))) end end end) end
for _, k in ipairs({ "F_WR", "F_RD" }) do for _, s in ipairs(split(k)) do local a, b = s:match("^(%x+)-?(%x*)$"); a = tonumber(a, 16); b = tonumber(b, 16) or a; local seen = {}
  local f = function(o, d) local p = where(pc()); if o == pc() then return end; local q = p .. (E("F_VAL", 0) == 1 and string.format("=%02X", d & 0xff) or ""); if not seen[q] then seen[q] = 0; print(string.format("f%d %s %04X=%02X by %s X=%04X", fr, k, o, d & 0xff, p, st["X"].value)) end; seen[q] = seen[q] + 1 end
  taps[#taps + 1] = k == "F_WR" and sp:install_write_tap(a, b, k .. s, f) or sp:install_read_tap(a, b, k .. s, f) end end
stopper2 = emu.add_machine_stop_notifier(function() for k, n in pairs(nc) do print("count", k, n) end end)
