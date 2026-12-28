#!/bin/sh
set -eu

src=$(dirname "$(readlink -f "$0")")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp /etc/hosts "$work/original"
cp /etc/hosts "$work/hosts"

unshare -rm sh -eu -c '
    mount --bind "$1/hosts" /etc/hosts
    sh "$2/install.sh" >/dev/null
    sh "$2/install.sh" >/dev/null
    expected=$(wc -l <"$2/hosts.txt")
    [ "$(grep -c "^0.0.0.0 " /etc/hosts)" -ge "$expected" ]
    [ "$(grep -c "^# BEGIN opencode-guard" /etc/hosts)" -eq 1 ]
    getent ahostsv4 api.deepseek.com | grep -q "^0.0.0.0"
    sh "$2/install.sh" remove >/dev/null
    cmp /etc/hosts "$1/original"
' test "$work" "$src"

echo PASS
