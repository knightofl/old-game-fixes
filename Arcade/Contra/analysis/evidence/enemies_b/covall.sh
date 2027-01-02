#!/bin/sh
cd "$(dirname "$0")/../../.."; export K_QUIET=1 K_PLAY=1 K_GOD=1 K_KEEP=1; L=../../analysis/evidence/enemies_b/covr.lua
K_TAG=w_enemies_b_s6 K_STAGE=6 K_WEAK=1 tools/mame.sh $L 205 | tail -2
K_TAG=w_enemies_b_s6h K_STAGE=6 K_SEED=5 K_WEAPON=3 K_DSW="DSW2:18=00" K_POKE="600:3FC0=0F" tools/mame.sh $L 230 | tail -2
K_TAG=w_enemies_b_s3 K_STAGE=3 K_WEAK=1 K_FORCEHIT=10400:18 tools/mame.sh $L 185 | tail -2
K_TAG=w_enemies_b_s2 K_TWO=1 K_STAGE=2 K_FORCEHIT=6000:15 K_AIM=25,15 K_WEAPON=4 K_POKE="600:3FC0=0F" tools/mame.sh $L 130 | tail -2
