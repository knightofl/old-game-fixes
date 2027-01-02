"""trans.sh의 촬영에서 검은 화면 앞뒤의 서로 다른 14장을 한 줄로 늘어놓는다: trans.py 출력.png 폴더들"""
import sys, glob, os, subprocess
out = []
for d in sys.argv[2:]:
    u = []; last = None
    for f in sorted(glob.glob(f"runtime/snap/{d}/*.png")):
        b = open(f, "rb").read()
        if b != last: u.append(f)
        last = b
    bl = [i for i, f in enumerate(u) if os.path.getsize(f) < 1500]; i = bl[0] if bl else 0          # 검은 화면은 파일이 작다
    out += (u[max(0, i - 3):] + [u[-1]] * 14)[:14]
subprocess.run([sys.executable, "-I", "pce/tools/sheet.py", sys.argv[1], "14", "1"] + out, check=True)
