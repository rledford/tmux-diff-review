#!/usr/bin/env sh
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PLUGIN_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

. "$SCRIPT_DIR/helpers.sh"

pane_id="$(tmux display-message -p "#{pane_id}")"
pane_current_path="$(tmux display-message -p "#{pane_current_path}")"

git_dir="$(resolve_git_cwd "$pane_id" "$pane_current_path")"

picker_depth="$(get_tmux_option "$DIFF_REVIEW_PICKER_DEPTH_OPTION" "$DIFF_REVIEW_PICKER_DEPTH_DEFAULT")"

if ! check_git_repo "$git_dir"; then
  launch_picker "$git_dir" "$pane_id" "$picker_depth" "$PLUGIN_DIR" || exit 0
  git_dir="$(resolve_git_cwd "$pane_id" "$pane_current_path")"
fi

check_git_repo "$git_dir" || exit 0

if has_diff "$git_dir" && ! has_untracked "$git_dir"; then
  launch_picker "$git_dir" "$pane_id" "$picker_depth" "$PLUGIN_DIR" || exit 0
  git_dir="$(resolve_git_cwd "$pane_id" "$pane_current_path")"
  if has_diff "$git_dir" && ! has_untracked "$git_dir"; then
    tmux display-message "diff-review: no unstaged or untracked changes"
    exit 0
  fi
fi

if ! command -v nvim >/dev/null 2>&1; then
  tmux display-message "diff-review: nvim not found in PATH"
  exit 0
fi

width="$(get_tmux_option "$DIFF_REVIEW_WIDTH_OPTION" "$DIFF_REVIEW_WIDTH_DEFAULT")"
height="$(get_tmux_option "$DIFF_REVIEW_HEIGHT_OPTION" "$DIFF_REVIEW_HEIGHT_DEFAULT")"
clipboard_cmd="$(get_tmux_option "$DIFF_REVIEW_CLIPBOARD_COMMAND_OPTION" "$DIFF_REVIEW_CLIPBOARD_COMMAND_DEFAULT")"
export_key="$(get_tmux_option "$DIFF_REVIEW_EXPORT_KEY_OPTION" "$DIFF_REVIEW_EXPORT_KEY_DEFAULT")"

tmpfile="$(mktemp -t tmux-diff-review.XXXXXX)"
trap 'rm -f "$tmpfile"' EXIT INT TERM

build_unstaged_diff "$git_dir" "$tmpfile"

tmux display-popup -E -d "$git_dir" -w "$width" -h "$height" -T " diff-review " \
  -e "NVIM_APPNAME=tmux-diff-review" \
  -e "TMUX_DIFF_REVIEW_CLIPBOARD_CMD=$clipboard_cmd" \
  -e "TMUX_DIFF_REVIEW_EXPORT_KEY=$export_key" \
  -- nvim -n -R "$tmpfile"
