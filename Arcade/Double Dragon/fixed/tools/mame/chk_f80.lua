-- wrapper of watch.lua: K_PUT replaces K_SET (mame.sh uses K_SET as the machine name)
-- K_AT="pass:addr=val,..." writes at a pass; K_START="from-to:bits" start buttons (40/80); K_COIN="from-to" coin 1 closed in these frames after pass 1
local ge = os.getenv; os.getenv = function(n) if n == "K_SET" then return ge("K_PUT") end return ge(n) end
dofile("../tools/mame/watch.lua")
local c = manager.machine.devices[":maincpu"]; local sp = c.spaces["program"]; local st = c.state
local at, S = {}, {}
for p, a, v in (ge("K_AT") or ""):gmatch("(%d+):(%x+)=(%x+)") do p = tonumber(p); at[p] = at[p] or {}; table.insert(at[p], { tonumber(a, 16), tonumber(v, 16) }) end
for a, b, v in (ge("K_START") or ""):gmatch("(%d+)-(%d+):(%x+)") do S[#S + 1] = { tonumber(a), tonumber(b), tonumber(v, 16) } end
local fr, last = 0, 0
zt = {}
zt[1] = sp:install_read_tap(0x83DF, 0x83DF, "at", function() if st["CURPC"].value == 0x83DF and sync_n and sync_n ~= last then last = sync_n
  for _, w in ipairs(at[sync_n] or {}) do sp:write_u8(w[1], w[2]) end end end)
-- frame clock for start presses: frames since pass 1
zf = emu.add_machine_frame_notifier(function() if sync_n then fr = fr + 1; fr_n = fr end
  local cc = ge("K_COIN"); if cc and sync_n then local a, b = cc:match("(%d+)-(%d+)"); local on = fr >= tonumber(a) and fr < tonumber(b)
    for k, x in pairs(manager.machine.ioport.ports[":P2"].fields) do if k == "Coin 1" then x:set_value(on and 1 or 0) end end end
  local e = ge("K_EVERY"); if e and sync_n and fr % tonumber(e) == 0 then local t = {}
    for s in (ge("K_ESHOW") or ""):gmatch("[^,]+") do local a, n = s:match("^(%x+):?(%d*)$"); local h = ""; for i = 0, (tonumber(n) or 1) - 1 do h = h .. string.format("%02X", sp:read_u8(tonumber(a, 16) + i)) end; t[#t + 1] = a .. "=" .. h end
    print("f", fr, "pass", sync_n, "PC", string.format("%04X S=%04X", st["CURPC"].value, st["S"].value), table.concat(t, " ")) end
  for s in (ge("K_FSNAP") or ""):gmatch("%d+") do if fr == tonumber(s) then manager.machine.video:snapshot() end end end)
zt[2] = sp:install_read_tap(0x8754, 0x8754, "st", function() if st["CURPC"].value == 0x8754 then for _, s in ipairs(S) do if fr >= s[1] and fr < s[2] then st["B"].value = st["B"].value & (0xff ~ s[3]) end end end end)
-- K_IF="addr&mask:a=v,a=v" once at 83DF when the bits are set
local ia, im, il = (ge("K_IF") or ""):match("(%x+)&(%x+):(.*)"); local done = false
if ia then zt[3] = sp:install_read_tap(0x83DF, 0x83DF, "if", function() if not done and sync_n and st["CURPC"].value == 0x83DF and sp:read_u8(tonumber(ia, 16)) & tonumber(im, 16) ~= 0 then done = true
  print("IF fired pass", sync_n); for a, v in il:gmatch("(%x+)=(%x+)") do sp:write_u8(tonumber(a, 16), tonumber(v, 16)) end end end) end
local hc = ge("K_HOLD"); if hc then local a, b = hc:match("(%d+)-(%d+)"); a = tonumber(a); b = tonumber(b); zh = {}
  for i, pc in ipairs({ 0x8987, 0x89B8, 0x8A65 }) do zh[i] = sp:install_read_tap(pc, pc, "h" .. pc, function() if st["CURPC"].value == pc and fr >= a and fr < b then st["A"].value = st["A"].value & 0xBF end end) end end
