-- PC trace of the port: ring buffer, printed when the PC enters K_LO-K_HI (default RAM) the first time
local m = manager.machine; local cpu = m.devices[":maincpu"]; local sp, st = cpu.spaces["program"], cpu.state
local lo, hi = tonumber(os.getenv("K_LO") or "0x2000"), tonumber(os.getenv("K_HI") or "0x3fff"); local allow = 0x2f08
local ring, n, done = {}, 0, false
tap = sp:install_read_tap(0, 0x1fffff, "pc", function(o, d)
  if done then return end
  local pc = st["PC"].value; if pc == ring[n % 400] then return end
  n = n + 1; ring[n % 400] = pc
  if pc < 0x2000 or (pc >= lo and pc <= hi and not (pc >= 0x2f00 and pc <= 0x2fff)) or st["S"].value < 0x90 then done = true; local t = {}; for i = 0, 7 do t[#t+1] = string.format("%02X", sp:read_u8(0x1f0f00 + i)) end; for i = st["S"].value, 255 do t[#t+1] = string.format("%02X", sp:read_u8(0x1f0100 + i)) end
    for i = 399, 0, -1 do if ring[(n - i) % 400] then t[#t + 1] = string.format("%04X", ring[(n - i) % 400]) end end
    print("S " .. string.format("%02X", st["S"].value) .. " n " .. n .. " " .. table.concat(t, " ")) end
end)
