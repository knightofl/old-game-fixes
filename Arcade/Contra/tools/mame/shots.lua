-- 화면 사진: K_SHOTS="프레임,프레임,.." 에 snap/contra/NNNN.png 저장. lib.lua의 환경 변수(K_PLAY, K_STAGE ..)를 함께 쓸 수 있다
dofile(os.getenv("K_LIB") or "../tools/mame/lib.lua")
local want = {}; for n in (os.getenv("K_SHOTS") or ""):gmatch("%d+") do want[tonumber(n)] = true end
hooks[#hooks + 1] = function() if want[fr] then m.video:snapshot(); print("shot", fr, "mode", rd(0x1001), "attract", rd(0x1003), "step", rd(0x1005), rd(0x1007), "stage", rd(0x10c6), "dist", rw(0x10b0), rw(0x10b4)) end end
