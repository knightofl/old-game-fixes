#!/bin/sh
# For every variant with differences in reloc/result.tsv, trace the earliest differing scenario around the first
# differing frame (trace_diff.py). usage: trace_all.sh [frames before]
cd "$(dirname -- "$0")/../../.."
D=analysis/phase4/reloc
awk -F'\t' -v back="${1:-180}" 'NR>1 && $4>0 && $1!="control" { if (!($1 in f) || $5+0 < f[$1]) { f[$1]=$5+0; s[$1]=$2 } }
  END { for (v in f) print v, s[v], (f[v]>back ? f[v]-back : 0), f[v]+2 }' $D/result.tsv |
while read -r v s lo hi; do
  python3 -I analysis/scripts/disasm/trace_diff.py "$v" "$s" "$lo" "$hi" > "$D/d_$v.txt" 2>&1 &
done
sleep 1
while pgrep -f '[t]race_diff.py' >/dev/null; do sleep 5; done
for f in $D/d_*.txt; do
  v=${f##*/d_}; v=${v%.txt}
  awk -F"\t" -v v="$v" '$1==v && $4>0 {f=1} END {exit !f}' $D/result.tsv || continue
  echo "=== $v"; grep -E '^reads|^first|^no diff| >|^  >' "$f"
done
