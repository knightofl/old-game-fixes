cd "$(dirname "$0")/../../.."
export K_DSW="DSW2:80=80" S_COV=1 S_N=4000 S_SHOW=60D5,60D6,601C,602D
K_TAG=w_sound1 S_CMD="$(cat analysis/evidence/sound/fx.env)" S_PC=80ed S_YM=1 S_REG=60-7F tools/mame.sh snd.lua 295 > analysis/evidence/sound/fx.txt 2>&1
K_TAG=w_sound1t S_CMD="$(cat analysis/evidence/sound/tunes.env)" S_PC=8974,8992,89b6,89d4,80ed,8080,c76b,c776 tools/mame.sh snd.lua 520 > analysis/evidence/sound/tunes.txt 2>&1
