# 전 스테이지 비교. 사용법: sh pce/test/all.sh "스테이지들" 프레임 줄수   (K_* 는 환경으로, NOARC=1)
cd "$(dirname "$0")/../.." || exit 1; mkdir -p runtime/log; export K_MAX=$2 K_KEEP=1 SEC=${SEC:-$(($2/15+40))}
for s in $1; do (K_STAGE=$s T=$s${V:-} sh pce/test/cmp.sh $3 > runtime/log/d$s${V:-}.txt 2>&1) & done; wait
for s in $1; do echo "== $s"; sed -n '/^==.*pce/,$p' runtime/log/d$s${V:-}.txt | grep -v Average | cut -c1-110; done
