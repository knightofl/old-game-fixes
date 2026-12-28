-- sync.lua, plus: frames per pass of each main loop. Arcade: by the PC of the NMI acknowledge; port: by stage of the game (return bank and address)
dofile("../tools/mame/sync.lua")
local m = manager.machine; local pce = m.system.name == "pce"; local cpu = m.devices[":maincpu"]; local sp = cpu.spaces["program"]; local fr, last, h = 0, 0, {}
nf = emu.add_machine_frame_notifier(function() fr = fr + 1 end)
local function ev(k) local d = math.min(fr - last, 6); last = fr; h[k] = h[k] or {}; h[k][d] = (h[k][d] or 0) + 1 end
if pce then local a; for l in io.lines(os.getenv("K_LBL") or "../pce/build/ddragon.lbl") do local x, k = l:match("^al (%x+) %.(%S+)$"); if k == "frame_sync" then a = tonumber(x, 16) - 0xe000 end end
  tx = sp:install_read_tap(a, a, "f", function(o) if cpu.state["PC"].value == a + 0xe000 then local s = cpu.state["S"].value; ev(string.format("%02X%02X", sp:read_u8(0x1f0100 + (s + 2 & 255)), sp:read_u8(0x1f0100 + (s + 1 & 255)))) end end)
else tx = sp:install_write_tap(0x380b, 0x380b, "f", function(o, d) local p = cpu.state["PC"].value; if p > 0x8300 and p < 0x8700 then ev(string.format("%04X", p)) end end) end
st = emu.add_machine_stop_notifier(function() for k, t in pairs(h) do local s = k; for d = 0, 6 do s = s .. string.format("  %d:%d", d, t[d] or 0) end; print("loop", s) end end)
