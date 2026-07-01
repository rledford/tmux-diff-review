# tmux-diff-review

A tmux plugin that opens an interactive neovim-based diff review session in a popup overlay. Annotate selected diff lines with markdown comments and export them to the clipboard — without leaving your current workflow.

## What It Does

`tmux-diff-review` provides two keybindings for reviewing git diffs in a floating popup window:

- `<prefix>-g` — Opens a popup showing unstaged changes and untracked files for the current pane's git context.
- `<prefix>-G` — Opens a popup showing staged changes (`git diff --cached`) for the current pane's git context.

When the current pane is not inside a git repository, or when there are no relevant changes, a repo picker opens automatically so you can navigate to the repo you want to review.

Inside the popup, the diff is shown read-only on the left. A writable markdown comments buffer opens on the right. Select lines in the diff with a visual selection and press `<CR>` to create a comment block anchored to that range. When you are done, export all comment blocks to the clipboard with the configured export key.

## Requirements

- tmux >= 3.2
- neovim >= 0.8

## Installation

### Via TPM (Tmux Plugin Manager)

Add the following to your `~/.tmux.conf`:

```tmux
set -g @plugin 'rledford/tmux-diff-review'
```

Then press `prefix + I` to install.

### Manual

Clone the repository and run the entry point:

```sh
git clone https://github.com/rledford/tmux-diff-review ~/.tmux/plugins/tmux-diff-review
~/.tmux/plugins/tmux-diff-review/diff-review.tmux
```

## Default Keybindings

| Keybinding | Action |
|---|---|
| `<prefix>-g` | Open review session for unstaged and untracked changes |
| `<prefix>-G` | Open review session for staged changes |

## Review Session Controls

These keybindings are active inside the popup.

| Keybinding | Buffer | Action |
|---|---|---|
| `<CR>` (visual) | Diff | Create a comment block from the selected lines |
| `<C-h>` | Either | Move focus to the diff buffer |
| `<C-l>` | Either | Move focus to the comments buffer |
| `<leader>x` | Comments | Export all comment blocks to clipboard (configurable) |
| `q` | Either | Quit. If there are comment blocks, prompts for confirmation (`y`/`Y` to confirm, anything else cancels) before copying them to the clipboard and closing the popup. With no comments, quits immediately. |

When a visual selection is made in the diff buffer and `<CR>` is pressed, a comment block is appended to the comments buffer containing the selected diff lines in a fenced code block, anchored to the file and line range. The cursor moves to the comments buffer in insert mode so you can type your note immediately.

If the clipboard write fails when quitting via `q`, the quit is aborted (the popup stays open) so the comments aren't lost.

## Repo Picker

When the plugin is invoked from a pane whose working directory is not a git repository, or when the repository has no relevant changes, a picker opens instead of showing a message. The picker searches for git repositories under the current directory up to a configurable depth and lists them one per line.

| Keybinding | Action |
|---|---|
| `j` / `k` | Navigate the list |
| `/` | Search (built-in nvim search) |
| `<CR>` | Select the repository under the cursor |
| `q` | Close the picker without selecting |

The selected path is written to the per-pane cwd cache so subsequent invocations from the same pane go directly to that repository.

## Configuration

All options are set in `~/.tmux.conf`.

### `@diff-review-key`

The key used to trigger the unstaged/untracked diff popup. Default: `g`

```tmux
set -g @diff-review-key 'g'
```

### `@diff-review-staged-key`

The key used to trigger the staged diff popup. Default: `G`

```tmux
set -g @diff-review-staged-key 'G'
```

### `@diff-review-width`

The width of the popup as a percentage of the terminal width. Default: `80%`

```tmux
set -g @diff-review-width '80%'
```

### `@diff-review-height`

The height of the popup as a percentage of the terminal height. Default: `80%`

```tmux
set -g @diff-review-height '80%'
```

### `@diff-review-clipboard-command`

The command that receives exported comment blocks on stdin. Default: `pbcopy`

```tmux
set -g @diff-review-clipboard-command 'pbcopy'
```

Any command that reads from stdin works here, e.g. `xclip -selection clipboard` or `wl-copy`.

### `@diff-review-export-key`

The key that triggers clipboard export from the comments buffer. Default: `<leader>x`

```tmux
set -g @diff-review-export-key '<leader>x'
```

### `@diff-review-picker-depth`

The maximum directory depth searched when looking for git repositories in the picker. Default: `5`

```tmux
set -g @diff-review-picker-depth '5'
```

Increase this value if your repositories are nested deeper than five levels from the pane's working directory. Higher values increase traversal time on large directory trees.

## Agent CWD Hook

When a long-running agent is launched in a tmux pane and switches to a different working directory internally (e.g., into a worktree), the pane's `#{pane_current_path}` still reflects the shell's launch directory. To follow the agent's actual working directory, configure the agent to invoke the bundled hook script whenever its cwd changes.

The hook script is at `scripts/cwd_hook.sh`. It reads a JSON payload on stdin, extracts the `cwd` field, and writes it to `~/.cache/tmux-diff-review/<pane_id>.cwd`, where `<pane_id>` comes from the `TMUX_PANE` environment variable inherited from the pane the agent is running in. The plugin reads that file on each invocation and falls back to `#{pane_current_path}` when it is absent or stale.

### Claude Code

Add the hook to `~/.claude/settings.json`:

```json
{
  "hooks": {
    "UserPromptSubmit": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "~/.tmux/plugins/tmux-diff-review/scripts/cwd_hook.sh"
          }
        ]
      }
    ],
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "~/.tmux/plugins/tmux-diff-review/scripts/cwd_hook.sh"
          }
        ]
      }
    ]
  }
}
```

Adjust the path if the plugin lives elsewhere.
