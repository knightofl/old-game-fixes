#!/bin/sh
# Corrections that do not run by themselves in scripted play: the situation is forced on the corrected arcade set and the corrected port, RAM compared.
# HIT lines = the corrected instruction ran (counted on the arcade). Runs four at a time; "duel" takes several minutes.
cd "$(dirname "$0")/.."; export SCRIPT=fixhit.lua
rep(){ o=""; for p in $(seq $1 $2); do for w in $3; do o="$o,$p:$w"; done; done; echo "$o"; }        # rep FROM TO "addr=val addr=val": the same values in every pass
T="K_TWO=1 K_KEEP=1 K_SEED=2 K_MAX=900"
L=$(rep 401 404 "03C=0F 03D=90 3A6=0F 3A7=F0 404=10 405=40 45E=C1 479=80 496=0F 462=10 463=10 464=01 465=30 466=01 467=00")
H=$(rep 600 640 "45F=03 479=8A 48D=01 48B=04 48C=00 41B=89 42D=04 42E=5E 3A8=01 3A9=26 3BD=80"); G=$(rep 401 420 "47F=07 49F=07 4A0=5B 496=0C"); S=$(rep 401 430 "776=8C")
N="300:3EA=00,300:3EB=05,300:3EE=A0"
tools/fixed_test.sh "life|200|K_AI=1 K_KEEP=1 K_SEED=2 K_MAX=1500 K_HIT=b0:4363,b0:4365 K_POKEAT=300:3EB=99,300:3EC=50,300:3EF=11" \
 "delete|200|K_SEED=2 K_MAX=1500 K_HIT=b3:6D27 K_POKEAT=$N K_JOY=360-379/9000:0,380-383/9000:10,384-389/9000:0,390-393/9000:20,394-399/9000:0,400-403/9000:10,404-409/9000:0,410-413/9000:10,414-419/9000:0,420-423/9000:20,424-429/9000:0,430-433/9000:10,434-440/9000:0,441-444/9000:10,445-450/9000:0,451-454/9000:10" \
 "names|200|K_TWO=1 K_SEED=4 K_MAX=1500 K_HIT=8881,888F K_POKEAT=$N,301:448=00,301:449=06,301:44C=A0" "held|200|$T K_HIT=A0B6 K_POKEAT=${H#,}"
tools/fixed_test.sh "whip|200|$T K_HIT=b1:49D0 K_POKEAT=400:75B=80,400:75C=11,400:771=80,400:772=07$G" \
 "sunk|200|$T K_HIT=BEE2 K_POKEAT=400:75B=C0,400:75C=11,400:772=00,400:75F=00,400:760=80,400:761=01,400:762=20,400:763=01,400:764=00,400:E39=01,400:773=00,400:774=00,400:776=8C$S" \
 "ladder|200|$T K_HIT=b1:4ADA,b1:4AE0 K_FORCE=B4A=03/401-404 K_POKEAT=${L#,}" "hole|200|$T K_HIT=b1:5DA9 K_FORCE=B4A=04/500-503 K_POKEAT=500:3A4=0C,500:3BD=81,501:3A4=0C,502:3A4=0C,503:3A4=0C"
[ "$1" = short ] || tools/fixed_test.sh "duel|900|K_AI=1 K_KEEP=1 K_KEEPTO=11999 K_WEAK=1 K_TWO=1 K_MISSION=3 K_SEED=2 K_MAX=13500 K_HIT=84B1 K_POKEAT=12000:3EE=80,12000:3EA=00"
