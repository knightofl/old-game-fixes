#!/bin/sh
# usage: run.sh STAGE SECONDS SNAPEVERY  (env passes through)
cd "$(dirname "$0")/../../.."
K_TAG=w_enemies_b$1 K_PLAY=1 K_STAGE=$1 K_GOD=1 K_KEEP=1 K_WEAK=${WEAK:-0} K_SNAP=$3 tools/mame.sh trace.lua $2 -snapname "w_enemies_b/s$1_%i" > analysis/evidence/enemies_b/trace$1.txt 2>&1
tail -12 analysis/evidence/enemies_b/trace$1.txt
