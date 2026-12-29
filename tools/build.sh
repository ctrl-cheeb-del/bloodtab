#!/bin/sh
# Builds everything the other tools need into build/.
set -e
cd "$(dirname "$0")/.."
export PATH="$HOME/.blood/bin:$PATH"
mkdir -p build
blood build -o build/bloodtab
for t in drive menu settings native crowd; do swiftc -O tools/$t.swift -o build/$t; done
# Test apps have to be real bundles, or macOS keeps no record of them.
for i in 1 2 3; do
  d=build/crowd$i.app/Contents
  mkdir -p "$d/MacOS"
  cp build/crowd "$d/MacOS/crowd$i"
  printf '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>test.crowd%s</string><key>CFBundleName</key><string>crowd%s</string><key>CFBundleExecutable</key><string>crowd%s</string></dict></plist>' $i $i $i > "$d/Info.plist"
done
