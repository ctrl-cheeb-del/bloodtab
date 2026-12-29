#!/bin/sh
# Draws every style with awkward made-up windows into build/looks. No key presses, but the screen has to be unlocked.
cd "$(dirname "$0")/.."
rm -rf build/looks
mkdir -p build/looks
shot() { name=$1; shift; build/bloodtab --hold-option "$@" -out "$PWD/build/looks/$name.png" || echo "CRASH $name"; }
panel() { name=$1; shift; shot "$name" --picture "$@"; }
settings() { name=$1; shift; shot "$name" --picture-settings "$@"; }

panel icons-1 -demo 1 & panel icons-1-small -demo 1 -iconSize 48 -textSize 2 & panel icons-2-no-text -demo 2 -label 3 & panel icons-9 -demo 9 -highlight 1 & wait
panel icons-40 -demo 40 -highlight 2 -corners 2 & panel icons-150 -demo 150 -corners 1 & panel icons-300 -demo 300 & panel icons-9-huge -demo 9 -iconSize 256 -spacing 2 -textSize 2 & wait
panel titles-1 -demo 1 -style 1 & panel titles-10 -demo 10 -style 1 -highlight 1 & panel titles-10-huge -demo 10 -style 1 -iconSize 256 -textSize 2 -theme 1 -highlight 2 -corners 2 & panel titles-10-small -demo 10 -style 1 -iconSize 48 -textSize 0 -spacing 0 & wait
panel titles-60 -demo 60 -style 1 -label 2 & panel titles-300 -demo 300 -style 1 & panel solid-light -demo 6 -background 1 -theme 1 & panel solid-titles -demo 6 -style 1 -background 1 -highlight 1 & wait
panel nonsense -iconSize -5 -style 99 -label 99 -theme 99 -showDelayMs -1 -holdKey 9 -corners 77 -highlight 50 -textSize 9 -spacing 9 & settings look -tab 0 & settings windows -tab 1 & settings general -tab 2 & wait
for step in 0 1 2; do shot "welcome-$step" --picture-welcome -step $step & done; wait
echo "$(ls build/looks | wc -l | tr -d ' ') pictures in build/looks"
