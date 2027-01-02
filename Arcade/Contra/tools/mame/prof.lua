-- 이식 조사용: 명령 실행 횟수(주소별), RAM 쓰기 지도, V_EVERY 프레임마다 화면 상태.  -> runtime/prof/<K_TAG>.hist / .vid
-- .vid 기록: 프레임 u32, 1000-10FF, 칩 레지스터 8+8, 팔레트 0C00-0CFF, 칩 1 스프라이트 버퍼 (표시 중) 5*300, 칩 2 같은 것, 타일 2000-2FFF, 4000-47FF
dofile("../tools/mame/lib.lua"); local h, W, n, tag = {}, {}, 0, os.getenv("K_TAG") or "run"; local c1, c2 = {}, {}; for i = 0, 7 do c1[i] = 0; c2[i] = 0 end
taps[#taps + 1] = sp:install_write_tap(0, 0x67, "ctl", function(o, d) if o < 8 then c1[o] = d elseif o >= 0x60 then c2[o - 0x60] = d end end)
local play = false
if E("V_HIST", 1) == 1 then taps[#taps + 1] = sp:install_read_tap(0x6000, 0xffff, "pc", function(o) if play and o == st["CURPC"].value then local k = o < 0x8000 and o + (bank + 1) * 0x10000 or o; h[k] = (h[k] or 0) + 1 end end) end
taps[#taps + 1] = sp:install_write_tap(0x0c00, 0x5fff, "w", function(o) W[o] = (W[o] or 0) + 1 end)
local out = io.open("prof/" .. tag .. ".vid", "wb"); local ev = E("V_EVERY", 6)
hooks[#hooks + 1] = function() play = rd(0x1001) == 2 and rd(0x1005) == 4; if play then n = n + 1 end
  if fr % ev == 0 and rd(0x1001) >= 1 then local t = { string.pack("<I4", fr) }; local function add(a, b) for i = a, b do t[#t + 1] = string.char(rd(i)) end end
    add(0x1000, 0x10ff); for i = 0, 7 do t[#t + 1] = string.char(c1[i]) end; for i = 0, 7 do t[#t + 1] = string.char(c2[i]) end; add(0xc00, 0xcff)
    local b = c1[3] & 8 ~= 0 and 0x800 or 0; add(0x3000 + b, 0x3000 + b + 1499); b = c2[3] & 8 ~= 0 and 0x800 or 0; add(0x5000 + b, 0x5000 + b + 1499); add(0x2000, 0x2fff); add(0x4000, 0x47ff); out:write(table.concat(t)) end end
stp = emu.add_machine_stop_notifier(function() out:close(); local f = io.open("prof/" .. tag .. ".hist", "w"); f:write("frames " .. n .. "\n"); for k, v in pairs(h) do f:write(string.format("%s %d\n", k >= 0x10000 and string.format("b%X:%04X", (k >> 16) - 1, k & 0xffff) or string.format("%04X", k), v)) end; f:close()
  f = io.open("prof/" .. tag .. ".wr", "w"); for a = 0xc00, 0x5fff do if W[a] then f:write(string.format("%04X %d\n", a, W[a])) end end; f:close() end)
