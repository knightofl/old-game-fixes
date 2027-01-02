# 원본과 PCE의 창 화면을 떠서 픽셀을 비교: cmp_window.sh 이름 상태 대기초 (결과는 /tmp/opencode/win)
cd "$(dirname "$0")/.."; R="${MSX_ROM:-$PWD/../hinotori/Hinotori - Houou Hen (Japan).rom}"; O=/tmp/opencode/win/$1; mkdir -p $O; rm -f $O/*
MP=""; PP=""; for a in $(seq 80 4 236); do h=$(printf '%02X' $a); MP="$MP C8$h=1"; PP="$PP""26$h=1,"; done
VOUT=$O ST=$2 WAITS=$3 POKES="$MP C874=3 C878=6 C884=2 C845=C8 $4" SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy openmsx -machine C-BIOS_MSX2 -cart "$R" -romtype Konami -script tools/msx_window.tcl >$O/log 2>&1
P4=$(echo $4 | sed 's/C4/25/g; s/ /,/g'); F=$(awk "BEGIN{print int(700+$3*60)}")
POKE="700:${PP}2674=3,2678=6,2684=2,2645=C8,${P4:+$P4,}2300=$(printf %X $2),2301=0" sh tools/screen.sh $O/p "$F" "620-626:run" | tail -3 | head -2
python3 -I tools/cmp_window.py $1
