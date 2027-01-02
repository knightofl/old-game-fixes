# 여러 방을 한꺼번에 견준다. 사용법: [M_..=..] sh pce/test/all.sh "방들" 프레임수 [줄수]
cd "$(dirname "$0")/../.." || exit 1; mkdir -p runtime/log; export M_N=$2 N=${3:-12}
for s in $1; do (M_STAGE=$s T=s$s$V sh pce/test/cmp.sh > runtime/log/d$s$V.txt 2>&1) & done; wait
for s in $1; do echo "== 방 $s"; cat runtime/log/d$s$V.txt; done
