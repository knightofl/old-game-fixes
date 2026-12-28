#!/bin/sh
# tools/multi.sh "name|env ..." ... : sync runs in parallel (arcade + port), one summary each
cd "$(dirname "$0")/.."; mkdir -p runtime/log
for j in "$@"; do n=${j%%|*}; e=${j#*|}
 ( env $e K_TAG=a_$n tools/mame.sh sync.lua ${T:-300} >runtime/log/sa_$n.txt 2>&1 ) & ( env $e K_TAG=p_$n tools/mame_pce.sh sync.lua ${T:-300} >runtime/log/sp_$n.txt 2>&1 ) & 
done; wait
for j in "$@"; do n=${j%%|*}; echo "== $j"; grep passes runtime/log/sa_$n.txt runtime/log/sp_$n.txt | cut -d_ -f2-; N=${N:-6} python3 -I tools/syncdiff.py a_$n p_$n; rm -f runtime/sync_a_$n.bin runtime/sync_p_$n.bin; done
