#!/bin/sh
# Real key presses between three throwaway apps, on Option+Tab. Refuses to run while someone is using the Mac.
#   tools/live.sh [rounds] [gaps between presses in microseconds]
cd "$(dirname "$0")/.."
log=build/live.log
for i in 1 2 3; do build/crowd$i.app/Contents/MacOS/crowd$i 1 plain 60 & done
sleep 1.5
build/bloodtab --hold-option --trace > $log 2>&1 & p=$!
sleep 1
build/drive burst x opt "${1:-30}" "$(build/bloodtab --hold-option --list 2>&1 | wc -l | tr -d ' ')" "${2:-1000,2500,6000,12000}"
echo "switches that needed a lift: $(grep -c 'lift 1$' $log), left covered: $(grep -c COVERED $log)"
footprint $p 2>/dev/null | grep phys_footprint:
kill $p; pkill -x 'crowd[123]'
