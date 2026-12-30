#!/bin/sh
# Run analyzeHeadless with all Ghidra user state (incl. the HuC6280 extension) under analysis/.
# usage: analysis/scripts/ghidra_headless.sh <analyzeHeadless args...>
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
mkdir -p "$ROOT/analysis/ghidra_config" "$ROOT/analysis/ghidra_cache" "$ROOT/analysis/ghidra_tmp"
XDG_CONFIG_HOME="$ROOT/analysis/ghidra_config" \
XDG_CACHE_HOME="$ROOT/analysis/ghidra_cache" \
TMPDIR="$ROOT/analysis/ghidra_tmp" \
exec /home/nightpilot/apps/ghidra_12.2_PUBLIC/support/analyzeHeadless "$@"
