"""IDA에서 실행해 이름·주석·함수·명령 위치를 JSON으로 뽑는다. 저장 위치는 환경 변수 HINOTORI_JSON (기본 /tmp/ida.json)."""
import json
import os

import ida_bytes
import idautils
import idc

out = {"names": [], "cmts": [], "heads": [], "funcs": [], "code": []}
for seg in idautils.Segments():
    for ea in range(seg, idc.get_segm_end(seg)):
        flags = ida_bytes.get_flags(ea)
        if ida_bytes.has_user_name(flags):
            out["names"].append([ea, idc.get_name(ea)])
        if ida_bytes.has_cmt(flags) and idc.get_cmt(ea, 0):
            out["cmts"].append([ea, idc.get_cmt(ea, 0)])
        head = []
        while (line := idc.get_extra_cmt(ea, idc.E_PREV + len(head))) is not None:
            head.append(line)
        if head:
            out["heads"].append([ea, head])
        if ida_bytes.is_code(flags):
            out["code"].append([ea, idc.get_item_size(ea), idc.print_insn_mnem(ea)])
for f in idautils.Functions():
    out["funcs"].append([f, [[a, b] for a, b in idautils.Chunks(f)], idc.get_func_cmt(f, 0) or ""])
with open(os.environ.get("HINOTORI_JSON", "/tmp/ida.json"), "w", encoding="utf-8") as fh:
    json.dump(out, fh, ensure_ascii=False)
print({k: len(v) for k, v in out.items()})
