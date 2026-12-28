-- snapshots of the port: K_AT="60,120,..."; K_KEYS="frame:button:length,..." with run sel i ii up down left right
local m = manager.machine; local at, keys = {}, {}
for n in (os.getenv("K_AT") or ""):gmatch("%d+") do at[tonumber(n)] = true end
for f, b, l in (os.getenv("K_KEYS") or ""):gmatch("(%d+):(%a+):(%d+)") do keys[#keys + 1] = { tonumber(f), b, tonumber(l) } end
local names = { run = "Run", sel = "Select", i = "Button I", ii = "Button II", up = "Up", down = "Down", left = "Left", right = "Right" }
local fld = {}
for pn, p in pairs(m.ioport.ports) do for fn, f in pairs(p.fields) do
  for k, n in pairs(names) do if fn == "P1 " .. n or fn == "P1 Button " .. n or (n == "Button I" and fn == "P1 Button 1") or (n == "Button II" and fn == "P1 Button 2") then fld[k] = f end end
  if os.getenv("K_PORTS") then print(pn, fn) end
end end
local cpu = m.devices[":maincpu"]; local sp = cpu.spaces["program"]; local fr = 0
n = emu.add_machine_frame_notifier(function()
  fr = fr + 1
  for _, k in ipairs(keys) do if fld[k[2]] then if fr == k[1] then fld[k[2]]:set_value(1) elseif fr == k[1] + k[3] then fld[k[2]]:set_value(0) end end end
  if at[fr] then m.video:snapshot()
    local r = function(a) return sp:read_u8(0x1f0000 + a) end; local t = {}
    for h in (os.getenv("K_RAM") or "DE,26,36,37,AF6,AF7,AF8,A28,2B"):gmatch("%x+") do t[#t + 1] = h .. "=" .. string.format("%02X", r(tonumber(h, 16))) end
    print(string.format("fr %d pc %04X sp %02X ", fr, cpu.state["PC"].value, cpu.state["S"].value) .. table.concat(t, " ")) end
end)
