# requests of the main CPU in all situations -> analysis/evidence/sound/req_*.txt ; fade state at every new tune (82FA)
cd "$(dirname "$0")/../../.."
X="S_REQ=w_sound/sites.txt S_PC=82fa,8323,80f8 S_SHOW=602C:4,6036:2,6000,6003,6006,6009 S_N=3000"
r() { n=$1; t=$2; shift 2; env K_TAG=w_sound1 $X "$@" tools/mame.sh snd.lua $t > analysis/evidence/sound/req_$n.txt 2>&1; }
r demo 200 K_DSW=DSW2:80=00
for s in 0 1 2 3 4 5 6; do r s$s 170 K_PLAY=1 K_STAGE=$s K_GOD=1 K_KEEP=1 K_WEAK=1 K_TWO=1 K_SEED=$((s+3)); done
for w in 0 1 2 3 4; do r w$w 50 K_PLAY=1 K_STAGE=0 K_GOD=1 K_KEEP=1 K_WEAPON=$w; r v$w 50 K_PLAY=1 K_STAGE=1 K_GOD=1 K_KEEP=1 K_WEAPON=$w; done
r die 170 K_PLAY=1 K_STAGE=0 K_SEED=5
r die3 170 K_PLAY=1 K_STAGE=3 K_SEED=6 K_TWO=1
r end 170 K_PLAY=1 K_STAGE=6 K_GOD=1 K_KEEP=1 K_WEAK=1 K_SEED=21
r service 80 K_SERVICE=1
