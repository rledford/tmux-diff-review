#!/usr/bin/env sh
PLUGIN_DIR="$(cd "$(dirname "$0")" && pwd)"

. "$PLUGIN_DIR/scripts/variables.sh"
. "$PLUGIN_DIR/scripts/helpers.sh"

if [ "$(readlink "$HOME/.config/tmux-diff-review" 2>/dev/null)" != "$PLUGIN_DIR/nvim" ]; then
  ln -sfn "$PLUGIN_DIR/nvim" "$HOME/.config/tmux-diff-review"
fi

key="$(get_tmux_option "$DIFF_REVIEW_KEY_OPTION" "$DIFF_REVIEW_KEY_DEFAULT")"
staged_key="$(get_tmux_option "$DIFF_REVIEW_STAGED_KEY_OPTION" "$DIFF_REVIEW_STAGED_KEY_DEFAULT")"

tmux bind-key "$key" run-shell "$PLUGIN_DIR/scripts/diff_review.sh"
tmux bind-key "$staged_key" run-shell "$PLUGIN_DIR/scripts/diff_review_staged.sh"
