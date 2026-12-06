#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
dart run jaspr_cli:jaspr build --verbose

output="$PWD/build/pages/liquify"
rm -rf "$output"
mkdir -p "$output/docs"
cd build/jaspr
cp -R playground/. "$output/"
cp styles.css "$output/docs/"
while IFS= read -r -d '' page; do
  mkdir -p "$output/docs/$(dirname "$page")"
  cp "$page" "$output/docs/$page"
done < <(find . \( -name packages -o -name .dart_tool -o -path ./playground \) -prune -o -type f -name index.html -print0)
