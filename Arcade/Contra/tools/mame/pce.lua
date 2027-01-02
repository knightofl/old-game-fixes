-- PC 엔진판의 시험 실행. K_SHOTS="프레임,.." 화면 사진(runtime/snap/pce/), K_KEYS="프레임:키,.." 패드 1(RUN SELECT I II U D L R, 6프레임 동안), K_STAT=n n프레임마다 상태
m = manager.machine; cpu = m.devices[":maincpu"]; sp = cpu.spaces["program"]; st = cpu.state
ram = nil; for k, r in pairs(m.memory.shares) do if k:find("maincpu_ram") or k:find("ram") then ram = ram or r end end
local want, keys = {}, {}
for n in (os.getenv("K_SHOTS") or ""):gmatch("%d+") do want[tonumber(n)] = true end
for f, k in (os.getenv("K_KEYS") or ""):gmatch("(%d+):(%w+)") do keys[#keys + 1] = {tonumber(f), k} end
function rd(a) return sp:read_u8(0x1f0000 + a) end       -- 작업 RAM의 바이트
function rw(a) return rd(a) * 256 + rd(a + 1) end
hooks = {}; fr = 0
lbl = {}; for l in io.lines("../pce/build/contra.lbl") do local a, n = l:match("al (%x+) %.(%S+)"); if a then lbl[n] = tonumber(a, 16) end end      -- 링커의 이름
function rv(n, i) return rd(lbl[n] % 0x2000 + (i or 0)) end
local port = nil; for t, p in pairs(m.ioport.ports) do if p.fields["P1 Run"] or p.fields["P1 Button I"] then port = p end end
local names = {RUN = "P1 Run", SELECT = "P1 Select", I = "P1 Button I", II = "P1 Button II", U = "P1 Up", D = "P1 Down", L = "P1 Left", R = "P1 Right"}
if os.getenv("K_PORTS") then for t, p in pairs(m.ioport.ports) do for n in pairs(p.fields) do print(t, n) end end; for k in pairs(m.memory.shares) do print("share", k) end; for k in pairs(cpu.spaces) do print("space", k) end end
stat = tonumber(os.getenv("K_STAT") or "0")
emu.register_frame_done(function()
  fr = fr + 1
  if port then for _, k in ipairs(keys) do local f = port.fields[names[k[2]]]; if f then if fr == k[1] then f:set_value(1) elseif fr == k[1] + 6 then f:clear_value() end end end end
  for _, h in ipairs(hooks) do h() end
  if not dead and st["PC"].value >= lbl.brk_stop and st["PC"].value <= lbl.brk_stop + 2 then dead = true     -- 폭주: 스택과 뱅크
    print("BRK", fr); local s = ""; for a = 0x1f0100 + 0xC0, 0x1f01ff do s = s .. string.format("%02X ", sp:read_u8(a)) end; print(s); s = ""; for a = 0, 0x2a do s = s .. string.format("%02X ", rd(a)) end; print("zp " .. s); s = ""
    for k, v in pairs(st) do s = s .. k .. "=" .. string.format("%X ", v.value) end; print(s) end
  if want[fr] then m.video:snapshot() end
  if stat > 0 and fr % stat == 0 then print(string.format("f %d pc %04X mode %d att %d step %d/%d stage %d vm %d dist %d/%d lost %d norep %d noblk %d sat %d", fr, st["PC"].value, rd(0x1001), rd(0x1003), rd(0x1005), rd(0x1007), rd(0xc6), rv("vmode"), rw(0xb0), rw(0xb4), rv("lost") + rv("lost", 1) * 256, rv("misc"), rv("misc", 1), rv("sat_n"))) end
end)
-- K_TRACE=프레임: 그 프레임부터 실행 주소를 고리에 기록하고 폭주(BRK) 때 마지막 것들을 찍는다
local trf = tonumber(os.getenv("K_TRACE") or "0")
if trf > 0 then
  local ring, rn, last, done = {}, 0, -1, false
  hooks[#hooks + 1] = function()
    if fr == trf then tap = sp:install_read_tap(0, 0xfffff, "tr", function(o, d) local p = st["CURPC"].value; if p ~= last and (p < 0xE000 or p > 0xE002) then last = p; rn = rn + 1; ring[rn % 200] = string.format("%04X:%02X/%02X", p, st["MPR5"].value, st["S"].value) end end) end
    if dead and not done then done = true; local s = ""; for i = rn - 199, rn do s = s .. (ring[i % 200] or "") .. " " end; print(s) end
  end
end
