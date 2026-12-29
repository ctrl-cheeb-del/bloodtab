#!/bin/sh
# Real key presses against real apps, on Option+Tab so it cannot clash with another switcher. Refuses to run while the Mac is in use.
cd "$(dirname "$0")/.."
for i in 1 2 3; do build/crowd$i.app/Contents/MacOS/crowd$i 1 plain 30 & done
sleep 1.5
[ "$3" = other ] && { sleep 1; build/drive burst x cmd "${1:-30}" "$(build/bloodtab --hold-option --list 2>&1 | wc -l | tr -d ' ')" "${2:-1000,2500,6000,12000}"; exit; }
build/bloodtab --hold-option --trace > /tmp/bt.log 2>&1 & p=$!
sleep 1
n=$(build/bloodtab --hold-option --list 2>&1 | wc -l | tr -d ' ')
build/drive burst x opt "${1:-30}" "$n" "${2:-1000,2500,6000,12000}"
awk '/^list/{n=1} /^step/{n++} /^released/{print n":"$3"/"$6}' /tmp/bt.log | tr '\n' ' '; grep -c '^step\|^list' /tmp/bt.log; footprint $p 2>/dev/null | grep phys_footprint:; ps -o rss=,time= -p $p
kill $p
