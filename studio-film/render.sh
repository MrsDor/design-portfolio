#!/bin/bash
set -eu
root="$(cd "$(dirname "$0")" && pwd)"
export FILM_OUTPUT="$(pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
case "${1:-render}" in
  preview) file=stills.png ;;
  render) file=render.mp4 ;;
  *) echo 'Use preview or render'; exit 2 ;;
esac
if [ -e "$file" ]; then echo "$file already exists. Choose another output directory."; exit 1; fi
swiftc -O "$root/motion.swift" -o "$tmp/film"
if [ "$file" = stills.png ]; then "$tmp/film" preview; else "$tmp/film"; fi
test -s "$file"
echo "$FILM_OUTPUT/$file"
