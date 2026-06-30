#!/usr/bin/env sh
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/helpers.sh"

payload="$(cat)"

pane_id="$(printf '%s\n' "$payload" | sed -n 's/.*"pane_id"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)"
cwd="$(printf '%s\n' "$payload" | sed -n 's/.*"cwd"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)"

clean_id="${pane_id#%}"

if [ -n "$clean_id" ] && [ -n "$cwd" ]; then
  cache_dir="$(_diff_review_cache_dir)"
  mkdir -p "$cache_dir"
  printf '%s' "$cwd" > "$cache_dir/${clean_id}.cwd"
fi

exit 0
