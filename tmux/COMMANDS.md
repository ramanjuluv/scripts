# tmux field guide

This config changes the tmux prefix to `Ctrl-a`. Press the prefix, release it,
then press the command key.

## Sessions

```bash
tmux new -s dev            # new named session
tmux ls                    # list sessions
tmux attach -t dev         # attach
tmux switch -t other       # switch from inside tmux
tmux rename-session -t dev api
tmux kill-session -t dev   # deliberately end one session
```

| Key | Action |
|---|---|
| `Ctrl-a d` | Detach; programs keep running |
| `Ctrl-a s` | Interactive session picker |
| `Ctrl-a $` | Rename current session |
| `Ctrl-a r` | Reload this repository's config |
| `Ctrl-a ?` | Show every tmux key binding |

## Windows and panes

| Key | Action |
|---|---|
| `Ctrl-a c` | New window in the current directory |
| `Ctrl-a ,` | Rename window |
| `Ctrl-a n` / `p` | Next / previous window |
| `Ctrl-a 1` … `9` | Select numbered window |
| `Ctrl-a &` | Close window (asks first) |
| `Ctrl-a \|` | Split right |
| `Ctrl-a -` | Split down |
| `Ctrl-a h/j/k/l` | Move between panes |
| `Ctrl-a H/J/K/L` | Resize repeatedly in five-cell steps |
| `Ctrl-a z` | Zoom/unzoom the current pane |
| `Ctrl-a x` | Close pane (asks first) |
| `Ctrl-a Space` | Cycle pane layouts |

## Scroll and copy

Press `Ctrl-a [` to enter copy mode. Navigate with Vim keys or the mouse,
press `v` to begin selection, and `y` to copy and exit. Press `q` to leave
without copying. Mouse scrolling enters copy mode automatically.

## A useful first layout

```text
window 1: editor          code/navigation
window 2: server          application process and logs
window 3: tests           watch mode or ad-hoc tests
window 4: scratch         git, curl, database shell
```

Sessions survive terminal disconnects, not machine reboots. They are excellent
for long-running work over SSH and for keeping each project's context together.
