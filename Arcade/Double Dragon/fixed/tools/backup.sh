#!/bin/sh
# usage: tools/backup.sh [NAME]   the whole project -> backup/NAME.zip (default ddragon_backup_YYYYMMDD) and .sha256
# Left out: backup/ itself, macOS files (.DS_Store, ._*), Python caches, locks, and everything in runtime/ and build/ that the tools make again.
# Kept of runtime/: roms (link), log/*.cov (execution records), prof/*.hist (placement of the code of the port). -X: no macOS attributes, -y: links stay links
cd "$(dirname "$0")/../.."; P=ddragon; N=${1:-ddragon_backup_$(date +%Y%m%d)}; O=$P/backup/$N.zip
mkdir -p $P/backup; [ -e "$O" ] && { echo "$O exists"; exit 1; }
zip -q -r -X -y -9 "$O" $P -x "$P/backup/*" "*/.DS_Store" "*/._*" "*/__pycache__/*" "*.lock" "*/pce/build/main.o" "*/pce/build/main.lst" "*/pce/build/code.bin" \
 "$P/runtime/home/*" "$P/runtime/snap/*" "$P/runtime/mdfn/*" "$P/runtime/ym/*" "$P/runtime/sq/*" "$P/runtime/*.bin" "$P/runtime/*.wav" "$P/runtime/*.png" \
 "$P/runtime/log/*.txt" "$P/runtime/log/*.cmd" "$P/runtime/log/*.frames" "$P/runtime/prof/*.vid"
cd $P/backup && shasum -a 256 "$N.zip" > "$N.zip.sha256" && ls -l "$N.zip" && unzip -tq "$N.zip"
