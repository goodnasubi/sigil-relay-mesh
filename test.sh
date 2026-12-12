#!/bin/sh
set -eu
# 非公開フィールドの改変試験だけを同じモジュールに連結する。
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
sigil check relay.sigil
cat relay.sigil checks.sigil > "$tmp/relay.sigil"
cd "$tmp"
sigil build relay.sigil main -o checks
test "$(./checks)" = 0
