#!/usr/bin/env bash
# shellcheck shell=bash
set -u

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

fail=0

check_eq() {
    local label=$1
    local expected=$2
    local actual=$3
    if [ "$expected" = "$actual" ]; then
        printf 'ok %s\n' "$label"
    else
        printf 'FAIL %s\n  expected: %s\n  actual:   %s\n' "$label" "$expected" "$actual" >&2
        fail=1
    fi
}

fixture="$tmp/access.jsonl"
printf '%s\n' '{"remote_addr":"10.0.0.1","status":200}' '' '{"remote_addr":"10.0.0.2","status":404}' '{"remote_addr":"10.0.0.3","status":200}' > "$fixture"

check_eq "count total" "3" "$("$root/bin/jsonl-count" --total "$fixture")"
check_eq "count quiet" "3" "$("$root/bin/jsonl-count" --quiet "$fixture")"
head_two=$("$root/bin/jsonl-head" -n 2 "$fixture")
expected_two=$(printf '%s\n%s' '{"remote_addr":"10.0.0.1","status":200}' '{"remote_addr":"10.0.0.2","status":404}')
check_eq "head two" "$expected_two" "$head_two"
check_eq "head stdin" '{"remote_addr":"10.0.0.1","status":200}' "$(printf '%s\n' '{"remote_addr":"10.0.0.1","status":200}' | "$root/bin/jsonl-head" -n 1 -)"

if "$root/bin/jsonl-head" -n nope "$fixture" >/dev/null 2>&1; then
    printf 'FAIL invalid limit accepted\n' >&2
    fail=1
else
    printf 'ok invalid limit rejected\n'
fi

if python3 - "$root/config/jsonl-tools.json" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    json.load(handle)
PY
then
    printf 'ok config parses\n'
else
    printf 'FAIL config does not parse\n' >&2
    fail=1
fi

for extra in "$root"/tests/test-*.sh; do
    [ -e "$extra" ] || continue
    "$extra" || fail=1
done

exit "$fail"
