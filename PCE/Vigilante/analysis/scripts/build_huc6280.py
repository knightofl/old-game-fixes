#!/usr/bin/env python3
"""Build a patched HuC6280 Ghidra extension inside analysis/ (run with: python3 -I).

Upstream: https://github.com/TiCoKH/Ghidra_HuC6280 (commit 09bfc1c), no license file.
Behaviour reference for the fixes: MAME src/devices/cpu/h6280 (references/raw/).
Every replacement must match exactly once, otherwise the build aborts.
"""
import os
import pathlib
import re
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = ROOT / "analysis/third_party/Ghidra_HuC6280/Ghidra/Processors/HuC6280"
EXT = ROOT / "analysis/ghidra_config/ghidra/ghidra_12.2_PUBLIC/Extensions/HuC6280"
GHIDRA = pathlib.Path("/home/nightpilot/apps/ghidra_12.2_PUBLIC")


def once(text, old, new, label):
    count = text.count(old)
    if count != 1:
        sys.exit(f"patch '{label}': expected 1 match, got {count}")
    return text.replace(old, new)


def block(text, start, new, label):
    """Replace a whole constructor that begins with `start` and ends at a column-0 '}'."""
    pattern = re.compile(re.escape(start) + r".*?\n\}\n", re.S)
    text, count = pattern.subn(lambda _: new, text)
    if count != 1:
        sys.exit(f"patch '{label}': expected 1 match, got {count}")
    return text


def patch_slaspec(s):
    # decode: TST #imm,zp encodes the immediate first
    s = once(s, 'is op=0x83; imm8; imm82', 'is op=0x83; imm82; imm8', "TST zp order")
    s = once(s, 'is op=0xA3 & X; imm8; imm82', 'is op=0xA3 & X; imm82; imm8', "TST zp,X order")
    s = once(s, "define pcodeop io_write;",
             "define pcodeop io_write;\ndefine pcodeop vdc_st0;\ndefine pcodeop vdc_st1;\n"
             "define pcodeop vdc_st2;\ndefine pcodeop mpr_write;\ndefine pcodeop mpr_read;",
             "pcodeops")
    s = block(s, ":BSR  REL", """:BSR  REL    is op=0x44; REL
{
    T = 0;
    *:2 (SP-1) = inst_next;
    SP = SP - 2;
    call REL;
}
""", "BSR is a call")
    s = once(s, "local target:2 = 0xFFFE;", "local target:2 = 0xFFF6;", "BRK vector")
    s = once(s, "local result = op1 & ~A;\n    Z = (result == 0);\n    N = (result & 0x80) != 0;\n    V = (result & 0x40) != 0;",
             "local result = op1 & ~A;\n    Z = (result == 0);\n    N = (op1 & 0x80) != 0;\n    V = (op1 & 0x40) != 0;\n    OPTB = result;",
             "TRB writeback")
    s = once(s, "local result = A | op1;\n    Z = (result == 0);\n    N = (result & 0x80) != 0;\n    V = (result & 0x40) != 0;",
             "local result = A | op1;\n    Z = (result == 0);\n    N = (op1 & 0x80) != 0;\n    V = (op1 & 0x40) != 0;\n    OPTB = result;",
             "TSB writeback")
    if s.count("mxval = A | op1;") != 2:
        sys.exit("patch 'ORA T-mode': expected 2 matches")
    s = s.replace("mxval = A | op1;", "mxval = mxval | op1;")
    for n in (0, 1, 2):
        s = once(s, f"VDC_ST{n} = imm8;", f"vdc_st{n}(imm8:1);", f"ST{n} side effect")
    s = block(s, ":TAM imm8", """:TAM "#"imm8    is op=0x53 ; imm8
{
    T = 0;
    mpr_write(imm8:1, A);
}
""", "TAM")
    s = block(s, ":TMA imm8", """:TMA "#"imm8    is op=0x43 ; imm8
{
    T = 0;
    A = mpr_read(imm8:1);
}
""", "TMA")
    # display: print RMB3 rather than RMB0x3
    s = once(s, "#MACROS", 'attach names [ bitindex ] [ "0" "1" "2" "3" "4" "5" "6" "7" ];\n\n#MACROS', "bit index names")
    for m in ("BBR", "BBS", "RMB", "SMB"):
        s = once(s, f":{m}^bitindex, imm8", f":{m}^bitindex imm8", f"{m} display")
    # display: JMP ($nnnn) must be distinguishable from JMP $nnnn
    s = once(s, "ADDRI:  imm16   is imm16", "ADDRI: (imm16)  is imm16", "indirect JMP parentheses")
    for op in ("vram_read", "memcpy_bw", "vram_write", "memcpy", "io_write"):
        s = once(s, f"   {op}(*:1 s, *:1 d, l);", f"   {op}(s, d, l);", f"{op} takes addresses")
    return s


def patch_pspec(s):
    # HuCard image: the CD System Card BIOS names would mislabel ROM code at $E000-$E0F0.
    s, count = re.subn(r"\s*<!--Only when CD System present-->.*?<!--Only when CD System present end-->",
                       "", s, flags=re.S)
    if count != 1:
        sys.exit("patch 'CD symbols': expected 1 match")
    return s


def main():
    if EXT.exists():
        shutil.rmtree(EXT)  # generated output only
    shutil.copytree(SRC, EXT)
    lang = EXT / "data/languages"
    (lang / "HuC6280.sla").unlink()
    for name, fn in (("HuC6280.slaspec", patch_slaspec), ("HuC6280.pspec", patch_pspec)):
        path = lang / name
        path.write_text(fn(path.read_text().replace("\r\n", "\n")))
    (EXT / "extension.properties").write_text(
        "name=HuC6280\ndescription=HuC6280 (patched local build)\nauthor=TiCoKH, patched\n"
        "createdOn=\nversion=12.2\n")
    env = dict(os.environ)
    for var, sub in (("XDG_CONFIG_HOME", "ghidra_config"), ("XDG_CACHE_HOME", "ghidra_cache"),
                     ("TMPDIR", "ghidra_tmp")):
        (ROOT / "analysis" / sub).mkdir(parents=True, exist_ok=True)
        env[var] = str(ROOT / "analysis" / sub)
    subprocess.run([str(GHIDRA / "support/sleigh"), str(lang / "HuC6280.slaspec")], check=True, cwd=lang, env=env)
    print("built", lang / "HuC6280.sla")


if __name__ == "__main__":
    main()
