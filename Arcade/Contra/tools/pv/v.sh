cd /Users/knightofl/rea-work/contra/runtime/pv
for n in "$@"; do ONLY=$n V=1 ./pv ../../roms/633i02.17a ../../roms/633m03.18a ${TR:-*.trc} 2>&1 | grep "|$n|\|   bad" > /tmp/v.$$; tail -1 /tmp/v.$$ | cut -c1-150; grep bad /tmp/v.$$ | head -${H:-2} | cut -c1-${C:-330}; done; rm -f /tmp/v.$$
