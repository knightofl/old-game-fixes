-- tune.lua 와 같고, 채널마다 새 음의 (틱, 주기)를 찍는다: K_VPL, K_VPH, K_VEL = v_pl, v_ph, v_n 의 주소(16진)
dofile("../tools/mame/tune.lua")
local h = function(k) return tonumber(os.getenv(k), 16) + 0x1F0000 - 0x2000 end; local pl, ph, vn = h("K_VPL"), h("K_VPH"), h("K_VN"); local old = {}
sub2 = emu.add_machine_frame_notifier(function() for i = 0, 5 do local p = mem2:read_u8(pl + i) + 256 * mem2:read_u8(ph + i); if p ~= old[i] and n2 > 0 then print("N", i, n2, p) end; old[i] = p end; n2 = n2 + 1 end)
mem2 = manager.machine.devices[":maincpu"].spaces["program"]; n2 = -60
