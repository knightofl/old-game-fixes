-- 소리 하나만 들려준다. 아케이드와 PC 엔진 공용. K_CMD=16진 명령, PC 엔진은 K_BUF=snd_w 의 주소(16진)
-- 타이틀 그림(모드 1, 3, 단계 2)에서 타이머를 붙들어 게임이 다른 명령을 보내지 못하게 하고, 그 상태의 20프레임째에 끄기, 40프레임째에 명령을 보낸다. 보낸 때를 "CMD 초" 로 찍는다
local m = manager.machine; local mem = m.devices[":maincpu"].spaces["program"]; local cmd = tonumber(os.getenv("K_CMD"), 16); local n = 0
local buf = os.getenv("K_BUF") and tonumber(os.getenv("K_BUF"), 16); local off = buf and 0x1F0000 or 0
local function send(c) if buf then local b = 0x1F0000 + (buf - 0x2000); local w = mem:read_u8(b); mem:write_u8(b + 2 + w, c); mem:write_u8(b, (w + 1) & 7) else mem:write_u8(0x001C, c); mem:write_u8(0x001A, 0) end end
sub = emu.add_machine_frame_notifier(function()
  if mem:read_u8(off + 0x1001) == 1 and mem:read_u8(off + 0x1003) == 2 and mem:read_u8(off + 0x1005) == 2 then n = n + 1; mem:write_u8(off + 0x1004, 0xC0)
    if n == 20 then send(0) elseif n == 40 then send(cmd); print(string.format("CMD %.3f", m.time.seconds + m.time.attoseconds / 1e18)) end end end)
