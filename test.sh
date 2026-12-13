#!/bin/sh
set -eu
# 非公開フィールドも検査できるよう試験ごとに同じモジュールへ連結する。
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
sigil check relay.sigil
mkdir "$tmp/a" "$tmp/b" "$tmp/c" "$tmp/d" "$tmp/e" "$tmp/f" "$tmp/g" "$tmp/h" "$tmp/i" "$tmp/j"
for suite in checks sync_checks deadline_checks receipt_checks grant_checks revocation_checks handover_checks update_checks; do
  cat relay.sigil fixtures.sigil "$suite.sigil" > "$tmp/relay.sigil"
  (
    cd "$tmp"
    sigil build relay.sigil main -o "$suite"
    result=$("./$suite")
    echo "$suite = $result"
    test "$result" = 0
  )
done
