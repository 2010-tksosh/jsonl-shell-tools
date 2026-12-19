#!/usr/bin/env bash
# shellcheck shell=bash
set -u

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

fixture="$tmp/access.jsonl"
printf '%s\n' '{"remote_addr":"10.0.0.1","status":200}' > "$fixture"
out=$("$root/bin/jsonl-head" -n 0 "$fixture")
status=$?
if [ "$status" -eq 0 ] && [ -z "$out" ]; then
    printf 'ok zero limit\n'
    exit 0
fi
printf 'FAIL zero limit\n' >&2
exit 1
