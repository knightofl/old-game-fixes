-- PC 엔진 이식에 필요한 기록: 화면 RAM에 쓰는 명령, 쓰인 타일/속성, 스프라이트, 명령별 실행 횟수. 결과는 log/TAG.prof
-- probe.lua를 불러 그 입력과 단계 강제를 그대로 쓴다. M_FROM = 실행 횟수를 세기 시작하는 프레임
local root = os.getenv("M_ROOT")
dofile(root .. "/tools/mame/probe.lua")
local m = manager.machine
local cpu = m.devices[":maincpu"]; local mem = cpu.spaces["program"]
local st = cpu.state["CURPC"]
local vw, cells, spr, hist, f0, fr = {}, {}, {}, {}, tonumber(os.getenv("M_FROM") or "1920"), 0
ptaps = {}
ptaps[1] = mem:install_write_tap(0x3800, 0x3fff, "vw", function(o, d) local p = st.value; vw[p] = (vw[p] or 0) + 1 end)
ptaps[2] = mem:install_read_tap(0x6000, 0xcf58, "ex", function(o) if fr >= f0 and st.value == o then hist[o] = (hist[o] or 0) + 1 end end)
pfr = emu.add_machine_frame_notifier(function()
  fr = fr + 1
  if fr % 4 == 0 then
    for a = 0x3c40, 0x3fbf do local k = mem:read_u8(a) + 256 * mem:read_u8(a - 0x400); cells[k] = (cells[k] or 0) + 1 end
    for a = 0x2800, 0x288c, 4 do if mem:read_u8(a + 1) ~= 0xfc then local k = mem:read_u8(a) * 256 + mem:read_u8(a + 2); spr[k] = (spr[k] or 0) + 1 end end end
end)
pstop = emu.add_machine_stop_notifier(function()
  local out = io.open("log/" .. os.getenv("M_TAG") .. ".prof", "w")
  out:write("frames ", fr - f0, "\n")
  for n, t in pairs { V = vw, C = cells, S = spr, H = hist } do for k, v in pairs(t) do out:write(string.format("%s %04X %d\n", n, k, v)) end end
  out:close() end)
