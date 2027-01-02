-- coverage of my range only (E000-F102, F980-F9EA): fast. -> runtime/log/<K_TAG>.cov in the format of cov.lua
dofile("../analysis/evidence/enemies_b/log.lua"); local x = {}
local function f(o) if not x[o] and pc() == o then x[o] = true end end
taps[#taps+1] = sp:install_read_tap(0xE000, 0xF102, "cov1", f); taps[#taps+1] = sp:install_read_tap(0xF980, 0xF9EA, "cov2", f)
stopper3 = emu.add_machine_stop_notifier(function() local h = io.open("log/" .. os.getenv("K_TAG") .. ".cov", "w"); for k in pairs(x) do h:write(string.format("X main - %04X\n", k)) end; h:close() end)
if os.getenv("K_X6") then local k = 0
  taps[#taps+1] = sp:install_read_tap(0xEABB, 0xEABB, "x3a", function() if pc() == 0xEABB and k < 5 then k = k + 1; wr(st["X"].value + 0x1a, 6 - k) end end)
  local function hp(o) if pc() == o then wr(st["X"].value + 0x1a, 0x7f) end end   -- creatures survive
  taps[#taps+1] = sp:install_read_tap(0xEC8D, 0xEC8D, "x38", hp); taps[#taps+1] = sp:install_read_tap(0xED68, 0xED68, "x39", hp)
  hooks[#hooks+1] = function() if fr > 600 then wr(0x3fc3, 3); wr(0x3fc8, 6) end end end
if os.getenv("K_R12") then taps[#taps+1] = sp:install_read_tap(0xE64B, 0xE64B, "r12", function() if pc() == 0xE64B then wr(0x3b50, 12) end end); taps[#taps+1] = sp:install_read_tap(0xE660, 0xE660, "r13", function() if pc() == 0xE660 then print("f"..fr.." boss_rate after the first death", rd(0x3b50)) end end) end
