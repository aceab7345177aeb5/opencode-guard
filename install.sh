#!/bin/sh
set -eu

[ "$(id -u)" -eq 0 ] || { echo "run with sudo" >&2; exit 1; }
src=$(dirname "$(readlink -f "$0")")
begin="# BEGIN opencode-guard"
end="# END opencode-guard"
staged=$(mktemp)
trap 'rm -f "$staged"' EXIT

sed "/^$begin\$/,/^$end\$/d" /etc/hosts >"$staged"

if [ "${1:-}" != remove ]; then
    {
        echo "$begin"
        while read -r host; do
            printf '0.0.0.0 %s\n:: %s\n' "$host" "$host"
        done <"$src/hosts.txt"
        echo "$end"
    } >>"$staged"
fi

cat "$staged" >/etc/hosts
echo "opencode-guard: ${1:-installed}"
