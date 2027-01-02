-- Video registers, palette and tile RAM of a running stage -> analysis/evidence/vram/vram_<K_TAG>.bin : regs chip 1, regs chip 2 (8 + 8), 1000-10FF, palette 0C00-0CFF, 2000-3000, 4000-5000. V_AT = frame (default 1100). For tools/edit.py check
dofile("../tools/mame/lib.lua"); local r = { [0] = {}, [1] = {} }
taps[#taps + 1] = sp:install_write_tap(0x0000, 0x0007, "k1", function(o, d) r[0][o] = d end)
taps[#taps + 1] = sp:install_write_tap(0x0060, 0x0067, "k2", function(o, d) r[1][o - 0x60] = d end)
hooks[#hooks + 1] = function() if fr == E("V_AT", 1100) then local f = io.open("../analysis/evidence/vram/vram_" .. os.getenv("K_TAG") .. ".bin", "wb")
  for c = 0, 1 do for i = 0, 7 do f:write(string.char(r[c][i] or 0)) end end
  f:write(sp:read_range(0x1000, 0x10ff, 8), sp:read_range(0x0c00, 0x0cff, 8), sp:read_range(0x2000, 0x2fff, 8), sp:read_range(0x4000, 0x4fff, 8)); f:close(); m.video:snapshot() end end
