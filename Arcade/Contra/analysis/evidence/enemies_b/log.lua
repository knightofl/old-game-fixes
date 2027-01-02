-- lib play + list of my enemy types when first seen / each state change; snapshot N frames after first sight; K_SNAP periodic; K_EVERY dump interval
dofile("../tools/mame/lib.lua")
local seen, prev, want = {}, {}, {}
local want_types = {}; for t in (os.getenv("K_TYPES") or ""):gmatch("%x+") do want_types[tonumber(t,16)] = true end
local delay, per, ev = E("K_DELAY", 40), E("K_SNAP", 0), E("K_EVERY", 0); local n = 0
local function snap(why) print(string.format("f%d SNAP %d %s", fr, n, why)); n = n + 1; m.video:snapshot() end
hooks[#hooks+1] = function()
  if rd(0x1001) ~= 2 or rd(0x1005) ~= 4 then return end
  local x = 0x19c0
  while x < 0x1d50 do local s = rd(x-0x10)
    if s ~= 0 then local t, st = rd(x-0xf), rd(x-0xe)
      local k = string.format("%04X:%02X:%02X", x, t, st)
      if prev[x] ~= k then prev[x] = k
        if not os.getenv("K_QUIET") then print(string.format("f%d s%d x%04X y%04X enemy %04X type %02X state %02X status %02X h %02X%02X v %d%02X hp %02X lock %02X", fr, rd(0x10c6), rw(0x10b4), rw(0x10b0), x, t, st, s, rd(x-0xd), rd(x-0xc), rd(x+3)&1, rd(x-0xa), rd(x+0x1a), rd(0x10e3))) end
        local kk = t*256+st
        if want_types[t] and not seen[kk] then seen[kk] = true; want[#want+1] = {fr+delay, string.format("type %02X state %02X x=%04X h%02X v%02X", t, st, x, rd(x-0xc), rd(x-0xa)), x, t} end end
      local c = rd(x+5); if c < 1 or c > 9 then c = 1 end; x = x + 0x18 * c
    else prev[x] = nil; x = x + 0x18 end end
  for i = #want, 1, -1 do if want[i][1] == fr then local w = want[i]; snap(w[2]..string.format(" now h%02X%02X v%d%02X type %02X", rd(w[3]-0xd), rd(w[3]-0xc), rd(w[3]+3)&1, rd(w[3]-0xa), rd(w[3]-0xf))); table.remove(want, i) end end
  if per > 0 and fr % per == 0 then snap("periodic") end
  if os.getenv("K_AT") then for f in os.getenv("K_AT"):gmatch("%d+") do if tonumber(f) == fr then snap("at") end end end
end
local last = ""
hooks[#hooks+1] = function() local s = string.format("mode %d step %d stage %d stage_step %d boss_dead %d clear %d ending %d act %d", rd(0x1001), rd(0x1005), rd(0x10c6), rd(0x10c7), rd(0x3b2d), rd(0x10d9), rd(0x3fe0), rd(0x1015)); if s ~= last and fr > 460 then last = s; print("f"..fr, s) end end
-- K_AIM=types: player 1 lines up below the first hittable enemy of these types and fires upwards; K_AIMH=1: horizontal stages: height is ignored, fire to the right
local aim = {}; for t in (os.getenv("K_AIM") or ""):gmatch("%x+") do aim[#aim+1] = tonumber(t,16) end
local PP = m.ioport.ports[":P1"]
local function put(b) for _, f in pairs(PP.fields) do for k = 0, 5 do if f.mask == 1 << k then f:set_value((b & (1 << k)) ~= 0 and 1 or 0) end end end end
if #aim > 0 then hooks[#hooks+1] = function()
  if rd(0x1001) ~= 2 or rd(0x1005) ~= 4 or fr < E("K_AIMFROM", 0) then return end
  local best
  for _, t in ipairs(aim) do for x = 0x19c0, 0x1d3f, 0x18 do if not best and rd(x-0x10) & 0xc4 == 0xc0 and rd(x-0xf) == t and rd(x+4) < 8 and rd(x+0xf) > 0 then best = x end end end
  if not best then return end
  local vh = rw(best-2); if vh > 32767 then vh = vh - 65536 end; local d = rd(best+9) + vh * E('K_LEAD',20) / 256 - rd(0x123a); if E('K_FIX',0) > 0 then d = E('K_FIX',0) - rd(0x123a); if math.abs(d) < 6 then d = 0 end end; if fr >= E('K_LOWFROM', 999999) and rd(best+0x1a) > 1 then wr(best+0x1a, 1) end; local b = 4; if math.abs(d) > 3 then b = d > 0 and 1 or 2 end
  if fr % 6 < 3 then b = b | 16 end
  put(b) end end
-- K_HP=1: print hit point changes of the aimed types
local hpv = {}
if os.getenv("K_HP") then hooks[#hooks+1] = function() if rd(0x1005) ~= 4 then return end; for x = 0x19c0, 0x1d3f, 0x18 do if rd(x-0x10) ~= 0 and rd(x+4) < 8 then local t = rd(x-0xf)
  for _, a in ipairs(aim) do if a == t then local v = rd(x+0x1a); local k = x*256+t; if hpv[k] ~= v then print(string.format("f%d HP %04X type %02X %s -> %02X", fr, x, t, hpv[k] and string.format("%02X", hpv[k]) or "-", v)); hpv[k] = v end end end end end end end
-- K_FORCEHIT="frame:type" : from that frame set the hit bits (b5, b4) of every record of that type every 8 frames (forced)
local ff, ft = (os.getenv("K_FORCEHIT") or ""):match("(%d+):(%x+)")
if ff then ff = tonumber(ff); ft = tonumber(ft, 16); hooks[#hooks+1] = function() if fr >= ff and fr % 8 == 0 and rd(0x1005) == 4 then for x = 0x19c0, 0x1d3f, 0x18 do if rd(x-0xf) == ft and rd(x-0x10) & 0x44 == 0x40 and rd(x+4) < 8 then wr(x-0x10, rd(x-0x10) | 0x30) end end end end end
-- avoid the crash of b0:79A2 (protected player touches the boss at $1D50): A = $FF at b0:79A0
taps[#taps+1] = sp:install_read_tap(0x79A0, 0x79A0, "nocrash", function() if bank == 0 and pc() == 0x79A0 then st["A"].value = 0xff end end)
