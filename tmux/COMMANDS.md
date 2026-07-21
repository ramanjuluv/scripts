# tmux field guide — standard keys

The repository does not remap tmux keys. The prefix is the standard `Ctrl-b`:
hold Ctrl and press b, release both, then press the command key.

Verify the live server rather than assuming which config it loaded:

```bash
tmux show-options -gv prefix
tmux list-keys -T prefix
```

If a running server loaded an older config revision, reload it from the shell:

```bash
tmux source-file ~/.tmux.conf
```

## Sessions

```bash
tmux new-session -s dev      # create and attach to a named session
tmux list-sessions           # list sessions
tmux attach-session -t dev   # attach to an existing session
tmux switch-client -t other  # switch from inside tmux
tmux rename-session -t dev api
tmux kill-session -t dev     # deliberately terminate one session
```

| Standard key | Action |
|---|---|
| `Ctrl-b d` | Detach; programs continue running |
| `Ctrl-b s` | Choose a session |
| `Ctrl-b $` | Rename the current session |
| `Ctrl-b ?` | List standard key bindings |
| `Ctrl-b :` | Open the tmux command prompt |

## Windows

| Standard key | Action |
|---|---|
| `Ctrl-b c` | Create a window |
| `Ctrl-b ,` | Rename the current window |
| `Ctrl-b n` / `p` | Next / previous window |
| `Ctrl-b 0` … `9` | Select a numbered window |
| `Ctrl-b w` | Choose a window from a tree |
| `Ctrl-b &` | Kill the current window after confirmation |

Stock tmux window numbering starts at `0`. This repository does not change it.

## Panes

| Standard key | Action |
|---|---|
| `Ctrl-b %` | Split left/right (`split-window -h`) |
| `Ctrl-b "` | Split top/bottom (`split-window`) |
| `Ctrl-b Arrow` | Select a pane in that direction |
| `Ctrl-b o` | Select the next pane |
| `Ctrl-b q` | Display pane numbers; press a number to select |
| `Ctrl-b z` | Zoom or unzoom the current pane |
| `Ctrl-b x` | Kill the current pane after confirmation |
| `Ctrl-b Space` | Cycle layouts |
| `Ctrl-b Ctrl-Arrow` | Resize one cell repeatedly |
| `Ctrl-b Alt-Arrow` | Resize five cells repeatedly |

The words “horizontal” and “vertical” can be confusing: `split-window -h`
creates panes beside each other, while plain `split-window` creates panes above
and below each other.

## Copy mode and scrollback

| Standard key | Action |
|---|---|
| `Ctrl-b [` | Enter copy mode |
| `Ctrl-b PageUp` | Enter copy mode and move one page up |
| `Ctrl-b ]` | Paste the most recent tmux buffer |
| `q` | Exit copy mode |

The exact copy-selection keys depend on tmux's `mode-keys` option (`emacs` is
the stock default; `vi` is optional). Inspect it with:

```bash
tmux show-options -gwv mode-keys
tmux list-keys -T copy-mode
tmux list-keys -T copy-mode-vi
```

## Commands behind the keys

Learning the command names makes tmux scripting and troubleshooting easier:

```bash
tmux split-window -h
tmux split-window
tmux select-pane -L
tmux resize-pane -R 5
tmux new-window
tmux rename-window editor
tmux display-message -p '#S:#I.#P'
tmux source-file ~/.tmux.conf
```

Sessions survive terminal disconnects, not machine reboots. Use
`tmux list-commands` and `tmux command-prompt` (`Ctrl-b :`) to learn tmux's
native command language rather than memorizing custom bindings.
