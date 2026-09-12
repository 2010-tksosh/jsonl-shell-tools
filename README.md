# jsonl-shell-tools

Small shell wrappers for counting and slicing newline-delimited JSON, built around nginx access logs.

## Quick start

```
chmod +x bin/jsonl-count bin/jsonl-head
bin/jsonl-count --total var/access.jsonl
bin/jsonl-head -n 2 var/access.jsonl
```

Both commands ignore blank lines and treat every non-empty line as one record.

## Commands

`bin/jsonl-count [options] FILE...`

| Flag | Meaning |
| --- | --- |
| `-t`, `--total` | Print one total instead of per-file counts. |
| `-q`, `--quiet` | Print counts without filenames. |
| `-h`, `--help` | Show usage. |

`bin/jsonl-head [options] FILE`

| Flag | Meaning |
| --- | --- |
| `-n N` | Print the first N records. Default: 10. |
| `-h`, `--help` | Show usage. |

Use `-` as FILE for stdin in `jsonl-head`.

## Sample

Input `var/access.jsonl`:

```
{"remote_addr":"10.0.0.1","status":200,"request":"GET /"}
{"remote_addr":"10.0.0.2","status":404,"request":"GET /missing"}

{"remote_addr":"10.0.0.3","status":200,"request":"POST /api"}
```

```
$ bin/jsonl-count --total var/access.jsonl
3
$ bin/jsonl-head -n 1 var/access.jsonl
{"remote_addr":"10.0.0.1","status":200,"request":"GET /"}
```

## Config

`config/jsonl-tools.json` holds reference defaults and aliases. The wrappers do not parse it; it is a checked-in example for larger dotfile setups.

## Exit codes

| Code | Meaning |
| --- | --- |
| 0 | Success. |
| 2 | Usage error, invalid count, or unreadable file. |

## Tests

```
tests/run-tests.sh
```

The suite builds temporary JSONL fixtures, checks counts, slices, stdin handling, and config validity.
