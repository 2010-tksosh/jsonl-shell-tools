#!/usr/bin/env bash
# Shared helpers for JSONL shell tools.
set -u

jsonl_die() {
    printf 'jsonl: %s\n' "$*" >&2
    exit 2
}

jsonl_require_file() {
    local file=$1
    [ -f "$file" ] || jsonl_die "not a file: $file"
    [ -r "$file" ] || jsonl_die "not readable: $file"
}

jsonl_require_uint() {
    local value=$1
    case "$value" in
        ''|*[!0-9]*) return 1 ;;
        *) return 0 ;;
    esac
}

jsonl_count_records() {
    local file=$1
    awk 'NF { n++ } END { print n + 0 }' "$file"
}

jsonl_head_records() {
    local limit=$1
    local file=$2
    awk -v limit="$limit" 'NF { if (n < limit) { print; n++ } }' "$file"
}
