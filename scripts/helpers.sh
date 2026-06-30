#!/usr/bin/env sh
_vars="$(dirname "$0")/variables.sh"
[ -f "$_vars" ] && . "$_vars"
unset _vars

get_tmux_option() {
  _val="$(tmux show-option -gqv "$1")"
  if [ -z "$_val" ]; then
    echo "$2"
  else
    echo "$_val"
  fi
}

check_git_repo() {
  git -C "$1" rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 1
  return 0
}

has_diff() {
  git -C "$1" diff --quiet $2 2>/dev/null
  return $?
}

has_untracked() {
  [ -n "$(git -C "$1" ls-files --others --exclude-standard 2>/dev/null)" ]
}

has_staged() {
  git -C "$1" diff --cached --quiet 2>/dev/null
  return $?
}

_diff_review_cache_dir() {
  echo "$HOME/.cache/tmux-diff-review"
}

resolve_git_cwd() {
  if [ -n "$1" ]; then
    cache_file="$(_diff_review_cache_dir)/${1#%}.cwd"
    if [ -r "$cache_file" ]; then
      cwd="$(cat "$cache_file")"
      if [ -n "$cwd" ] && git -C "$cwd" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        echo "$cwd"
        return 0
      fi
    fi
  fi
  echo "$2"
  return 0
}

build_unstaged_diff() {
  LC_ALL=C git -C "$1" diff --no-color --no-ext-diff --ignore-submodules=all --src-prefix=a/ --dst-prefix=b/ >>"$2"
  git -C "$1" ls-files --others --exclude-standard | while IFS= read -r relpath; do
    [ -z "$relpath" ] && continue
    LC_ALL=C git -C "$1" diff --no-color --no-ext-diff --ignore-submodules=all --src-prefix=a/ --dst-prefix=b/ --no-index /dev/null "$relpath" >>"$2" || true
  done
}

build_staged_diff() {
  LC_ALL=C git -C "$1" diff --cached --no-color --no-ext-diff --ignore-submodules=all --src-prefix=a/ --dst-prefix=b/ >>"$2"
}

launch_picker() {
  selfile="$(mktemp -t diff-review-sel.XXXXXX)"
  tmux display-popup -E \
    -e "DIFF_REVIEW_SELECTION_FILE=$selfile" \
    -e "DIFF_REVIEW_SEARCH_DIR=$1" \
    -e "DIFF_REVIEW_PICKER_DEPTH=$3" \
    -- nvim -u "$4/nvim/picker_init.lua" --noplugin
  selection="$(cat "$selfile" 2>/dev/null)"
  rm -f "$selfile"
  if [ -n "$selection" ]; then
    mkdir -p "$(_diff_review_cache_dir)"
    printf '%s' "$selection" >"$(_diff_review_cache_dir)/${2#%}.cwd"
    return 0
  fi
  return 1
}
