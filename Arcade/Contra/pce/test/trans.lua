dofile("../tools/mame/sync.lua")
local a,b,st=tonumber(os.getenv("V_A")),tonumber(os.getenv("V_B")),tonumber(os.getenv("V_S")); local k,c=0,0
vsn=emu.add_machine_frame_notifier(function() if n>=a and n<=b then if k%st==0 then manager.machine.video:snapshot(); print("V",c,n,string.format("%02X %02X %02X %02X stage %d",rd(0x1001),rd(0x1003),rd(0x1005),rd(0x1007),rd(0x10c6))); c=c+1 end; k=k+1 end end)
