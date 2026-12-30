-- BOT_PROBE: turn every armed thug the wave spawner creates into type $BOT_FORCE (B0, B4 ...), then run the
-- attack screenshots and log the damage codes. For states that normal runs never reached.
local force = tonumber(os.getenv("BOT_FORCE"), 16)
local out = L.open(BOT_OUT_NAME .. ".force")
emu.addMemoryCallback(function()                      -- $5AEE: just after obj_type_69 stored the new type
  local x = emu.getState()["cpu.x"]
  local t = L.r(0x2911 + x)
  if t >= 0xB0 and t <= 0xB6 then L.w(0x2911 + x, force) end
end, emu.callbackType.exec, 0x3AEE, 0x3AEE, emu.cpuType.pce, emu.memType.pcePrgRom)
emu.addMemoryCallback(function()                      -- $439F player_apply_damage
  local s = emu.getState(); local x = s["cpu.x"]
  out:write(string.format("dmg %02X v%d t%d %02X\n", L.r(0x2911 + x), L.r(0x2D7F + x), L.r(0x2D01 + x), s["cpu.a"]))
  out:flush()
end, emu.callbackType.exec, 0x239F, 0x239F, emu.cpuType.pce, emu.memType.pcePrgRom)
dofile(os.getenv("MESEN_SCRIPT_DIR") .. "/probe_attack.lua")
