#!/bin/sh
# Builds the throwaway test apps as real app bundles: build/crowd1 .. crowd3 are links to them.
cd "$(dirname "$0")/.."
swiftc -O tools/crowd.swift -o build/crowd
for i in 1 2 3; do
  d=build/crowd$i.app/Contents; mkdir -p $d/MacOS; cp build/crowd $d/MacOS/crowd$i
  printf '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>test.crowd%s</string><key>CFBundleName</key><string>crowd%s</string><key>CFBundleExecutable</key><string>crowd%s</string></dict></plist>' $i $i $i > $d/Info.plist
done
