-- dump VRAM, palette-independent state and RAM of the port at frame K_AT to runtime/pcedump.bin (64 KB VRAM + 8 KB RAM), print devices with K_DEV
local m = manager.machine; local fr, at = 0, tonumber(os.getenv("K_AT"))
if os.getenv("K_DEV") then for t, d in pairs(m.devices) do local s = {}; for n in pairs(d.spaces) do s[#s + 1] = n end; if #s > 0 then print(t, table.concat(s, ",")) end end end
local sp = m.devices[":maincpu"].spaces["program"]
n = emu.add_machine_frame_notifier(function() fr = fr + 1
  if fr == at then local dev; for t, d in pairs(m.devices) do if t:find("huc6270") then dev = d end end
    local names, vi = {}, nil; for k, i in pairs(dev.items) do names[#names + 1] = k; if k:find("vram") then vi = i end end
    if os.getenv("K_DEV") then print(dev.tag, table.concat(names, " ")) end
    local it = emu.item(vi); local o = {}; for a = 0, 0x7fff do local w = it:read(a); o[#o + 1] = string.char(w & 255, w >> 8) end
    for a = 0, 0x1fff do o[#o + 1] = string.char(sp:read_u8(0x1f0000 + a)) end
    local f = io.open("pcedump.bin", "wb"); f:write(table.concat(o)); f:close()
  end
end)
