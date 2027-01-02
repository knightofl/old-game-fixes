-- PC 엔진판의 래스터 분할 점검: 아래쪽 스크롤(split_y)을 쓰는 순간을 모은다. 실행 조건은 pce.lua와 같고(M_BASE=sync.lua면 그 무작위 플레이), M_EVERY(기본 1000)프레임마다 결과를 적는다.
-- 값 = 나누는 줄이 시작된 뒤의 CPU 사이클(한 줄 = 455). 이 줄의 스크롤은 MAME에서 85, 그다음 줄은 540에서 정해지므로 모든 값이 그 사이에 있어야 한다
dofile("../tools/mame/" .. (os.getenv("M_BASE") or "pce.lua"))
local m = manager.machine; local cpu = m.devices[":maincpu"]; local sp = cpu.spaces["program"]; local fr = 0
local scr; for _, s in pairs(m.screens) do scr = s end
local sel, cnt, err = 0, {}, nil
local line = { [23] = 7, [39] = 23 }                                    -- 쓰는 값 -> 마지막으로 위쪽 부분인 줄
local function onw(off, data)
  local r = off & 3
  if r == 0 then sel = data & 31
  elseif r == 2 and sel == 8 and line[data] then
    local q = math.floor(-scr:time_until_pos(0, 0) * 7159090.9 + 0.5) % 455 -- 줄 안의 위치. 인터럽트(376) 뒤에 쓰므로 그보다 작으면 다음 줄이다
    if q >= 420 then q = q - 455 end
    local t = cnt[data] or { n = 0, h = {} }; cnt[data] = t; t.n = t.n + 1; t.h[q] = (t.h[q] or 0) + 1
  end
end
local function safe(o, d) local ok, e = pcall(onw, o, d); if not ok then err = e end end
tap0 = sp:install_write_tap(0x1fe000, 0x1fe003, "vdc", safe); tap1 = cpu.spaces["io"]:install_write_tap(0, 3, "st", safe)      -- ST0-ST2는 I/O 공간으로 나간다
nraster = emu.add_machine_frame_notifier(function()
  fr = fr + 1
  if fr % (tonumber(os.getenv("M_EVERY") or "1000")) ~= 0 then return end
  if err then print("오류", err) end
  for k, t in pairs(cnt) do
    local a = {}; for q in pairs(t.h) do a[#a + 1] = q end; table.sort(a); local s, run = "", 0
    for _, q in ipairs(a) do for _, p in ipairs { 0.01, 0.1, 0.5, 0.9, 0.99, 0.999 } do if run < p * t.n and run + t.h[q] >= p * t.n then s = s .. string.format(" %g%%:%d", p * 100, q) end end; run = run + t.h[q] end
    print(string.format("f %d 나누는 값 %d: %d번, 처음 %d 끝 %d |%s", fr, k, t.n, a[1], a[#a], s))
  end
end)
