#!/bin/sh
# run.sh NAME SECONDS  (environment = settings); output analysis/evidence/flow/NAME.txt
cd /Users/knightofl/rea-work/contra; N=$1; S=$2; shift 2
K_TAG=w_flow_$N tools/mame.sh ../../analysis/evidence/flow/flow.lua $S -snapname "w_flow/$N%i" "$@" > analysis/evidence/flow/$N.txt 2>&1
