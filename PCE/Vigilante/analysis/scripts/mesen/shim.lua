-- Run bot.lua on the main_shim ROM with two out-of-bounds reads of the *original* game reproduced (reloc_test.py).
-- Both read code of banks 1-5 as data, so their results depend on where that code is:
--   1. some enemy animation frames carry no hit box pointer; sub_00_E233 takes the next frame's bytes as a pointer
--      (seen: $A78F, inside code);
--   2. demo_input_table has 4 entries, player_30_enter also indexes it with stage 4: the pointer is made of the bytes
--      of the following JSR ($4520), and the demo then replays code bytes as pad input.
-- For exactly these reads the byte of the original ROM (SHIM_ORIG) is returned.
-- SHIM_KIND=cfg4c (variant cfg4c_shim) handles a third one: the last stage asks the tile loader sub_00_EEF1 for more
-- tiles than are stored, so it decompresses whatever follows in bank $2C ($58000-$591EF: sound code, song tables
-- with pointers) into unused video RAM.
dofile(os.getenv("MESEN_SCRIPT_DIR") .. "/bot.lua")
local f = assert(io.open(os.getenv("SHIM_ORIG"), "rb")); local orig = f:read("a"); f:close()
local shift = 16                                       -- reloc_test.SHIFT: how far the code of banks 1-5 moved
local log, mode, count = L.open("shim.txt"), nil, 0
local function arm(pc, len, m)
  L.on(pc, function() mode = m end)
  L.on(pc + len, function() mode = nil end)
end
if os.getenv("SHIM_KIND") == "cfg4c" then
  for _, pc in ipairs({0xEF0D, 0xEF3C, 0xEF55}) do arm(pc, 2, "tiles") end          -- LDA ($26)
else
  for _, pc in ipairs({0xE233, 0xE267, 0xE26D, 0xE298}) do arm(pc, 2, "box") end    -- LDA ($24) / LDA ($24),y
  arm(0xE1E3, 2, "demo")                                                            -- LDA ($49)
  arm(0x4EB6 + shift, 3, "table"); arm(0x4EBC + shift, 3, "table")                  -- LDA demo_input_table,y
end
emu.addMemoryCallback(function(addr, value)
  if not mode then return end
  local a = emu.convertAddress(addr, emu.memType.pceMemory)
  if not a or a.memType ~= emu.memType.pcePrgRom then return end
  local main = a.address >= 0x2000 and a.address < 0xC000
  local from
  if mode == "tiles" then
    if a.address < 0x58000 or a.address >= 0x591F0 then return end
    from = a.address
  elseif not main then return
  elseif mode == "box" then from = a.address
  elseif mode == "demo" and a.address < 0x58D6 then from = a.address              -- below the recorded streams
  elseif mode == "table" and a.address >= 0x2EFD + shift then from = a.address - shift
  else return end
  count = count + 1
  if count <= 200 then log:write(string.format("%s %04X rom %05X\n", mode, addr, a.address)); log:flush() end
  return orig:byte(from + 1)
end, emu.callbackType.read, 0, 0xFFFF, emu.cpuType.pce, emu.memType.pceMemory)
