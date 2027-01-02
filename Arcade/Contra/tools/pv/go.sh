cd /Users/knightofl/rea-work/contra; rm -f runtime/pv/result.txt; python3 -I tools/pv_build.py | grep -v "errors 0\|defined twice: {}\|without address: [234] "| cut -c1-600; python3 -I tools/pv/mklist.py >/dev/null; python3 -I tools/pv.py | cut -c1-900 | grep .; [ -f runtime/pv/result.txt ] || { echo FAILED; exit 1; }
awk -F'|' '$3>0 && $3!=$4' runtime/pv/result.txt | cut -c1-${W:-120}
