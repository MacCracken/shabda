#!/usr/bin/env bash
# bench-history.sh — Run the benchmarks and append the results, in microseconds, to
# benches/history.csv. Compare rows of one session only: the machine is not the same twice.
#
# Rewritten in 3.3.0. It was still the Rust crate's: it ran `cargo bench`, and there is no
# Cargo.toml here any more.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

HISTORY_FILE="benches/history.csv"
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
GIT_REV=$(git rev-parse --short HEAD 2>/dev/null || echo "uncommitted")

OUTPUT=$(cyrius bench tests/shabda.bcyr)

# A result line reads "  g2p_hello_world: 10.968us avg (min=10.968us max=10.968us) [5000 iters]".
ROWS=$(printf '%s\n' "$OUTPUT" | awk -v stamp="$TIMESTAMP" -v rev="$GIT_REV" '
    $1 ~ /:$/ && $3 == "avg" {
        name = $1; sub(/:$/, "", name)
        us = $2 + 0
        if ($2 ~ /ns$/) { us = us / 1000 }
        else if ($2 ~ /ms$/) { us = us * 1000 }
        else if ($2 !~ /us$/) { us = us * 1000000 }
        printf "%s,%s,%s,%.3f\n", stamp, rev, name, us
    }')
[ -n "$ROWS" ] || { echo "No results in the output of cyrius bench:"; printf '%s\n' "$OUTPUT"; exit 1; }

mkdir -p benches
[ -f "$HISTORY_FILE" ] || echo "timestamp,git_rev,benchmark,time_us" > "$HISTORY_FILE"
printf '%s\n' "$ROWS" >> "$HISTORY_FILE"

echo "Benchmarks recorded to $HISTORY_FILE"
printf '%s\n' "$ROWS"
