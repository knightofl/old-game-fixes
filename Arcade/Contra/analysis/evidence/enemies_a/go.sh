#!/bin/zsh
# go.sh name seconds VAR=..  : one run of maze.lua
n=$1; t=$2; shift 2
env K_TAG=w_enemies_a_$n K_PLAY=1 K_KEEP=1 "$@" tools/mame.sh ../../analysis/evidence/enemies_a/maze.lua $t > analysis/evidence/enemies_a/run_$n.txt 2>&1
grep -E 'NOROOM|ROOM|1E |GHOST|TOTAL|MAX|WALK' analysis/evidence/enemies_a/run_$n.txt | head -${LINES_:-70}; tail -4 analysis/evidence/enemies_a/run_$n.txt
