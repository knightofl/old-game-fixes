-- PC 엔진판의 시험 실행. M_SHOTS="프레임,.." 화면 사진(runtime/snap/pce_TAG/), M_KEYS="프레임:키,.." 패드 1(RUN SELECT I II U D L R, 6프레임 동안), M_STAT=n n프레임마다 상태
m = manager.machine; cpu = m.devices[":maincpu"]; sp = cpu.spaces["program"]; st = cpu.state
local want, keys = {}, {}
for n in (os.getenv("M_SHOTS") or ""):gmatch("%d+") do want[tonumber(n)] = true end
for f, k in (os.getenv("M_KEYS") or ""):gmatch("(%d+):(%w+)") do keys[#keys + 1] = { tonumber(f), k } end
function rd(a) return sp:read_u8(0x1f0000 + (a & 0x1fff)) end          -- 작업 RAM: 논리 주소 $2000-$3FFF
function rw(a) return rd(a) * 256 + rd(a + 1) end
lbl = {}; for l in io.lines((os.getenv("PCE_BUILD") or "../pce/gen/mikie") .. "/mikie.lbl") do local a, n = l:match("al (%x+) %.(%S+)"); if a then lbl[n] = tonumber(a, 16) end end   -- 링커의 이름
function rv(n, i) return rd(lbl[n] + (i or 0)) end
hooks = {}; fr = 0
port = nil; for t, p in pairs(m.ioport.ports) do if p.fields["P1 Run"] or p.fields["P1 Button I"] then port = p end end
names = { RUN = "P1 Run", SELECT = "P1 Select", I = "P1 Button I", II = "P1 Button II", U = "P1 Up", D = "P1 Down", L = "P1 Left", R = "P1 Right" }
local stat = tonumber(os.getenv("M_STAT") or "0")
nfr = emu.add_machine_frame_notifier(function()
  fr = fr + 1
  for _, k in ipairs(keys) do local f = port.fields[names[k[2]]]; if fr == k[1] then f:set_value(1) elseif fr == k[1] + 6 then f:clear_value() end end
  for _, h in ipairs(hooks) do h() end
  local pc = st["PC"].value
  if not dead and pc >= lbl.brk_stop and pc <= lbl.brk_stop + 2 then dead = true     -- 폭주: 스택과 뱅크
    print("BRK", fr); local s = ""; for a = 0x2140, 0x21ff do s = s .. string.format("%02X ", rd(a)) end; print(s); s = ""; for a = 0, 0x2a do s = s .. string.format("%02X ", rd(a)) end; print("zp " .. s); s = ""
    for k, v in pairs(st) do s = s .. k .. "=" .. string.format("%X ", v.value) end; print(s) end
  if want[fr] then m.video:snapshot() end
  if stat > 0 and fr % stat == 0 then print(string.format("f %d pc %04X main %d attract %d game %d sub %d stage %d steps %d lost %d miss %d sat %d layout %d", fr, pc, rd(0x2902), rd(0x2905), rd(0x2908), rd(0x290b), rd(0x2971), rv("steps") + rv("steps", 1) * 256, rv("lost") + rv("lost", 1) * 256, rv("miss"), rv("sat_n"), rv("layout"))) end
end)
