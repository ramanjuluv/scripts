# Bash and Zsh field guide

## Learn these first

```bash
pwd                         # print current directory
ls -lah                     # detailed list, including hidden files
cd /path && cd -            # enter a path; then return to the previous one
mkdir -p src/api            # make nested directories
touch notes.md              # create a file or update its modified time
cp -r source destination    # copy a directory
mv old new                  # move or rename
rm file                     # remove a file (there is no recycle bin)
rm -r directory             # remove a tree; pause and check the path first
cat file                    # print a short file
less file                   # page through a long file; q exits
head -n 20 file             # first 20 lines
tail -f app.log             # follow a growing log; Ctrl-c stops
```

## Search efficiently

Install ripgrep (`rg`) and use it for most code searches:

```bash
rg 'TODO|FIXME'             # search text recursively
rg -n 'listen\(' src        # include line numbers, limit to src
rg --files                  # list non-ignored files
rg --files -g '*.json'      # list only JSON files
find . -type f -mtime -1    # files changed in the last day
command -v node             # show which executable will run
```

## Compose commands

```bash
first && second             # run second only if first succeeds
first || fallback           # fallback only if first fails
command > output.txt        # replace a file with standard output
command >> output.txt       # append standard output
command 2> errors.txt       # redirect errors
producer | consumer         # pipe text between programs
VAR=value command           # variable for one command only
export VAR=value            # variable for this shell and child processes
```

Quote variables unless you explicitly want word splitting: `"$file"`, not
`$file`. Prefer `$(command)` over legacy backticks. In scripts, start with
`#!/usr/bin/env bash` and `set -euo pipefail`, then validate parameters and
quote paths.

## Processes, network, and disk

```bash
ps aux                      # process snapshot
pgrep -af node              # find processes and full commands
kill PID                    # request a graceful stop
kill -9 PID                 # force stop; use only when graceful stop failed
df -h                       # filesystem free space
du -sh *                    # size of entries here
free -h                     # memory on Linux
ss -lntp                    # listening TCP ports on Linux
curl -I https://example.com # HTTP response headers
```

## WSL bridges

```bash
explorer.exe .              # Windows Explorer in this folder
code .                      # Windows VS Code with WSL integration
cmd.exe /c start .          # Windows default app for a path
wslpath -w "$PWD"           # translate WSL path to Windows path
powershell.exe -NoProfile   # enter Windows PowerShell from WSL
```

## History and keyboard

```text
Ctrl-r       reverse-search command history
Ctrl-a/e     start/end of the command line
Alt-b/f      move backward/forward one word
Ctrl-w       delete the previous word
Ctrl-u/k     delete to the start/end
Ctrl-l       clear the screen
Ctrl-c       interrupt the foreground command
Ctrl-z       suspend it; `fg` brings it back
```

Run `help name` for shell built-ins, `man command` for manuals, and
`type name` to learn whether a name is an alias, function, built-in, or binary.
