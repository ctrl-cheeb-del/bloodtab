#!/bin/sh
# Draws every style with awkward made-up windows into build/looks/*.png. Needs no key presses and works with the screen locked.
cd "$(dirname "$0")/.."
rm -rf build/looks; mkdir -p build/looks
shot() { n=$1; shift; build/bloodtab --hold-option --picture -out "$PWD/build/looks/$n.png" "$@" 2>&1 || echo "CRASH $n"; }
set_() { n=$1; shift; build/bloodtab --hold-option --picture-settings -out "$PWD/build/looks/$n.png" "$@" 2>&1 || echo "CRASH $n"; }
shot i01 -demo 1 & shot i01small -demo 1 -iconSize 48 -textSize 2 & shot i02none -demo 2 -label 3 & shot i09 -demo 9 -highlight 1 & wait
shot i40 -demo 40 -highlight 2 -corners 2 & shot i150 -demo 150 -corners 1 & shot i300 -demo 300 & shot i09big -demo 9 -iconSize 256 -spacing 2 -textSize 2 & wait
shot t01 -demo 1 -style 1 & shot t10 -demo 10 -style 1 -highlight 1 & shot t10big -demo 10 -style 1 -iconSize 256 -textSize 2 -theme 1 -highlight 2 -corners 2 & shot t10small -demo 10 -style 1 -iconSize 48 -textSize 0 -spacing 0 & wait
shot t60 -demo 60 -style 1 -label 2 & shot t300 -demo 300 -style 1 & shot isolid -demo 6 -background 1 -theme 1 & shot tsolid -demo 6 -style 1 -background 1 -highlight 1 & wait
shot junk -iconSize -5 -style 99 -label 99 -theme 99 -showDelayMs -1 -holdKey 9 -corners 77 -highlight 50 -textSize 9 -spacing 9 & set_ s0 -tab 0 & set_ s1 -tab 1 & set_ s2 -tab 2 & wait
set_ s0t -tab 0 -style 1 -highlight 1 -theme 1 & set_ s0b -tab 0 -iconSize 256 -spacing 2 -background 1 & wait
ls build/looks | wc -l
for n in 40 300; do build/bloodtab --hold-option --bench -demo $n; build/bloodtab --hold-option --bench -demo $n -style 1; done
