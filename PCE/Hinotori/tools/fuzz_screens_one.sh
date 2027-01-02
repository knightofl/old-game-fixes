cd "$(dirname "$0")/.."
s=$1; N=100000 T=500 INV=1 POKE="$2" sh tools/screen.sh $OUT/fz$s "$(seq -s' ' 2000 2000 30000)" "$(python3 tools/rand_screens.py $s 30000)" > $OUT/fz$s.log
echo "씨앗 $s: $(grep -c HANG $OUT/fz$s.log) 멈춤, 상태 $(grep -o 'st [0-9]*' $OUT/fz$s.log | sort | uniq -c | tr '\n' ' ') $(tail -1 $OUT/fz$s.log)"
