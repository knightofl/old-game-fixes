"""Mesen 코어가 실제로 내는 소리를 WAV로 녹음한다. 사용법: python3 -I record_wav.py ROM 출력.wav 초 [시작할_프레임]
시작할_프레임을 주면 그때 게임 상태를 3(시작)으로 바꿔 타이틀에서 게임으로 넘어간다."""
import ctypes, os, sys, time, pathlib
os.environ.setdefault('SDL_AUDIODRIVER', 'dummy'); os.environ.setdefault('SDL_VIDEODRIVER', 'dummy')
home = pathlib.Path(__file__).resolve().parent.parent / 'build/mesen_home/MesenCE'
m = ctypes.CDLL(str(home / 'MesenCore.so')); b = lambda s: str(s).encode(); B = ctypes.c_bool
m.InitDll()
m.InitializeEmu.argtypes = [ctypes.c_char_p, ctypes.c_void_p, ctypes.c_void_p, B, B, B, B]
m.InitializeEmu(b(home), None, None, True, False, True, True)
m.LoadRom.argtypes = [ctypes.c_char_p, ctypes.c_char_p]; m.LoadRom.restype = B
m.WaveRecord.argtypes = [ctypes.c_char_p]
print('load', m.LoadRom(b(os.path.abspath(sys.argv[1])), b'')); m.WaveRecord(b(os.path.abspath(sys.argv[2])))
if len(sys.argv) > 4:
    m.InitializeDebugger()
    lua = f"local f=0 emu.addEventCallback(function() f=f+1 if f=={sys.argv[4]} then emu.write(0x300,3,emu.memType.pceWorkRam) emu.write(0x301,0,emu.memType.pceWorkRam) end end, emu.eventType.endFrame)"
    m.LoadScript.argtypes = [ctypes.c_char_p] * 3 + [ctypes.c_int32]
    print('script', m.LoadScript(b's.lua', b'', lua.encode(), -1))
time.sleep(float(sys.argv[3])); m.WaveStop(); print('ok'); sys.stdout.flush(); os._exit(0)
