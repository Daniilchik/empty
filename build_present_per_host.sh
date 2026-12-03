#!/usr/bin/env bash
# За ОДИН проход по present_all.tsv делает для каждого журнала host_XX.tsv свой present_host_XX.tsv
# (только части блоков этого хоста — restore_direct.sh ищет по нему мгновенно).
# usage: bash build_present_per_host.sh <папка с host_XX.tsv> <present_all.tsv>
set -euo pipefail
export LC_ALL=C
L=${1:?usage: build_present_per_host.sh <lists dir> <present_all.tsv>}; PA=${2:?}
rm -f "$L"/present_host_*.tsv
awk -F'\t' -v L="$L" '
  FILENAME ~ /\/host_[0-9]+\.tsv$/ {
    h=FILENAME; sub(/.*\/host_/,"",h); sub(/\.tsv$/,"",h)
    n=split($4,b,";"); for(i=1;i<=n;i++){ split(b[i],x,":"); own[x[1]"\t"x[2]]=h }
    next }
  { k=$2"\t"$4; if (k in own) print > (L"/present_host_" own[k] ".tsv") }
' "$L"/host_*.tsv "$PA"
for f in "$L"/host_*.tsv; do
  h=$(basename "$f" .tsv | sed 's/host_//'); p="$L/present_host_$h.tsv"; [ -f "$p" ] || : > "$p"
  printf '  host_%s: файлов %6d, частей в present %8d\n' "$h" "$(wc -l < "$f")" "$(wc -l < "$p")"
done
