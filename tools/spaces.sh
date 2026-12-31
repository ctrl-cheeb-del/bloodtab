#!/bin/sh
# Switching in and out of full-screen apps, with throwaway apps on Option+Tab. Refuses to run while someone is using the Mac.
#   tools/spaces.sh [rounds]
cd "$(dirname "$0")/.."
[ "$(build/drive idle | cut -d. -f1)" -ge 45 ] || { echo BUSY; exit 3; }
export CHAIN=1
log=build/spaces.log; : > $log
app() { n=$1; shift; build/crowd$n.app/Contents/MacOS/crowd$n "$@" & }
wids() { build/bloodtab --hold-option --list 2>&1 | grep "^crowd$1 " | sed 's/.*wid \([0-9]*\).*/\1/'; }
to() { build/bloodtab --hold-option -focus "$1" >> $log 2>&1 & s=$!; build/drive see "$2" 2500; kill $s; wait $s 2>/dev/null; }

app 1 1 full 55; full=$!; sleep 2.5
build/bloodtab --hold-option --trace >> $log 2>&1 & p=$!
sleep 1
echo "- real keys, out of full screen and back"; build/drive hop opt "${1:-10}"
echo "- real keys, pressing again as soon as it arrives"; build/drive hop opt 6 0
kill $p
app 2 1 plain 35; plain=$!; sleep 1; w2=$(wids 2); w1=$(wids 1)
to "$w1" $full
echo "- out to a window on the desktop"; to "$w2" $plain
echo "- back into full screen"; to "$w1" $full
echo "- out to a hidden app"; app 3 1 hidden 8; h=$!; sleep 1.2; to "$(wids 3)" $h; kill $h
to "$w1" $full >/dev/null
echo "- out to a minimized window"; app 3 1 min 9; h=$!; sleep 1.6; to "$(wids 3)" $h; kill $h
echo "- from one full-screen app to another"; app 3 1 full 12; h=$!; sleep 2.5; to "$w1" $full; to "$(wids 3)" $h
kill $h $full $plain; sleep 1.5
echo "- between a full-screen window and a normal one of the same app"
build/bloodtab --hold-option >> $log 2>&1 & q=$!; sleep 1
app 1 2 full 16; h=$!; sleep 3; kill $q; now=$(build/bloodtab --hold-option --list 2>&1 | grep '^crowd1' | grep focused)
one=$(echo "$now" | sed 's/.*wid \([0-9]*\).*/\1/'); two=$(wids 1 | grep -v "$one")
for w in $two $one $two; do build/bloodtab --hold-option -focus "$w" >> $log 2>&1 & s=$!; sleep 1.4; build/bloodtab --hold-option --list 2>&1 | grep -q "wid $w focused" && echo ok || echo FAILED; kill $s; done
kill $h; sleep 1.5
echo "- an app that has been open for days, starting BloodTab while it is full screen"
app 2 1 old 40; h=$!; sleep 1; build/drive number $h; sleep 6
build/bloodtab --hold-option --trace >> $log 2>&1 & p=$!; sleep 1; build/drive hop opt 8; kill $p
kill $h; pkill -x 'crowd[123]'
echo "searches that had to be repeated: $(grep -c 'not found' $log), left covered: $(grep -c COVERED $log)"
