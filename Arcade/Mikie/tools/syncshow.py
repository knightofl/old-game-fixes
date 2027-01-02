#!/usr/bin/env python3
"""기록에서 주소의 값을 프레임마다 보인다. 사용법: syncshow.py 시작 끝 주소,.. TAG .."""
import os, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + "/runtime/log/"
a, b = int(sys.argv[1]), int(sys.argv[2]); ad = [int(x, 16) for x in sys.argv[3].split(",")]; D = [open(R + t + ".sync", "rb").read() for t in sys.argv[4:]]
print("프레임", *(f"{x:04X}" for x in ad))
for i in range(a, b): print(f"{i:6d}", "  |  ".join(" ".join(f"{d[i * 4096 + x - 0x2800]:02X}  " for x in ad) for d in D))
