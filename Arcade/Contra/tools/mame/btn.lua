-- periodic buttons: see reach.lua, used by reach.lua and pvtrace.lua
local B, P2 = {}, manager.machine.ioport.ports
for p, mk, per, on, ph, a, b in (os.getenv("R_BTN") or ""):gmatch("(%w+):(%x+):(%d+):(%d+):(%d+):(%d+):(%d+)") do B[#B + 1] = { p, tonumber(mk, 16), tonumber(per), tonumber(on), tonumber(ph), tonumber(a), tonumber(b) } end
hooks[#hooks + 1] = function() local s = {}
  for _, b in ipairs(B) do local on = fr >= b[6] and fr < b[7] and (fr + b[5]) % b[3] < b[4]
    for k = 0, 7 do local bit = 1 << k; if b[2] & bit ~= 0 then local id = b[1] .. bit; s[id] = { b[1], bit, on or (s[id] and s[id][3]) } end end end
  for _, x in pairs(s) do for _, f in pairs(P2[":" .. x[1]].fields) do if f.mask == x[2] then f:set_value(x[3] and 1 or 0) end end end end
