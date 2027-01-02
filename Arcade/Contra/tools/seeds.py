#!/usr/bin/env python3
"""Interrupt/reset vectors as disassembly seeds. Everything else comes from analysis/map/<cpu>.map"""
import os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
img = open(f"{ROOT}/regions/" + {"main": "main_fixed_8000", "sound": "sound_8000"}[sys.argv[1]] + ".bin", "rb").read()
print("\n".join(sorted({img[o:o + 2].hex().upper() for o in range(0x7FF2, 0x8000, 2)} - {"FFFF"})))
