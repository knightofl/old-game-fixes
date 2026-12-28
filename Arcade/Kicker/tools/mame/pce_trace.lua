-- instruction trace of the PC Engine port: runtime/pce_trace.txt, K_FROM / K_TO = frame numbers (run with -debug -debugger none)
local m = manager.machine; local fr = 0; local a, b = tonumber(os.getenv("K_FROM") or "0"), tonumber(os.getenv("K_TO") or "8")
m.debugger.execution_state = "run"
tr = emu.add_machine_frame_notifier(function() fr = fr + 1
  if fr == a then m.debugger:command("trace pce_trace.txt,maincpu,noloop") end
  if fr == b then m.debugger:command("trace off,maincpu"); m:exit() end end)
