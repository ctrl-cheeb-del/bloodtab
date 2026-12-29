#!/bin/sh
# Drives every in-switcher action against throwaway apps.
cd "$(dirname "$0")/.."
[ "$(build/drive idle | cut -d. -f1)" -ge 45 ] || { echo BUSY; exit 3; }
export CHAIN=1
build/bloodtab --hold-option --trace > build/features.log 2>&1 & p=$!
sleep 1
all() { build/bloodtab --hold-option --list 2>&1; }
list() { all | grep crowd; }
# Quit, close and minimise go to the last icon, so it must be a throwaway app every single time.
last() { all | tail -1 | grep -q '^crowd' || { echo "STOP: the last app is not a test app"; pkill crowd; kill $p; exit 1; }; build/drive keys $p opt "$1" "$2"; }
echo "- hidden app: expect crowd1 in front"; build/crowd1.app/Contents/MacOS/crowd1 1 hidden 30 & sleep 1.3; list; last 50,50 release; list; pkill crowd1; sleep 0.4
echo "- minimised: expect crowd2 in front"; build/crowd2.app/Contents/MacOS/crowd2 1 min 30 & sleep 1.8; list; last 50,50 release; list; pkill crowd2; sleep 0.4
echo "- W closes one of two windows"; build/crowd3.app/Contents/MacOS/crowd3 2 plain 40 & sleep 1.3; list; last 50,50,13 esc; echo after; list
echo "- M minimises"; last 50,50,46 esc; list
echo "- Q quits it"; last 50,50,12 esc; pgrep crowd3 || echo quit
echo "- click icon 1 of the list"; build/drive keys $p opt - "click:0/$(all | wc -l | tr -d ' ')"
kill $p
