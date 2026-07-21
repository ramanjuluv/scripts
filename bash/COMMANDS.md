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

Continue with [the grep/ripgrep guide](../grep/CHEATSHEET.md) for fixed text,
regular expressions, include/exclude globs, context, and exit status.

## Inspect files, links, and permissions

```bash
file archive.zip            # identify content/type
stat file                   # timestamps, size, owner, and mode
realpath path               # absolute resolved path
ln -s target link-name      # create a symbolic link
readlink link-name          # show a symbolic-link target
chmod u+x script.sh         # add execute permission for the owner
chmod 644 file              # owner read/write; everyone else read-only
chmod 755 directory         # owner full access; everyone else read/enter
chown USER:GROUP path       # change ownership; often needs sudo
```

Do not use `chmod 777` as a generic fix. Inspect `ls -l`, understand which
identity needs access, and grant only that access.

## Filter and transform text

```bash
grep -n 'error' app.log     # matching lines with line numbers
cut -d, -f1 data.csv        # first comma-delimited field (not a full CSV parser)
sort names.txt              # lexicographic sort
sort names.txt | uniq       # adjacent unique lines
sort names.txt | uniq -c    # counts per unique line
wc -l file                  # line count
tr '[:lower:]' '[:upper:]'  # translate characters from standard input
sed -n '10,20p' file       # print lines 10 through 20
awk '{print $1}' file       # print the first whitespace-delimited field
```

Use NUL delimiters when filenames can contain spaces or newlines:

```bash
find . -type f -print0 | xargs -0 command
```

Inspect the generated command before combining `find`/`xargs` with deletion.

## Archives and downloads

```bash
tar -tf archive.tar.gz              # list without extracting
tar -xzf archive.tar.gz             # extract gzip-compressed tar
tar -czf archive.tar.gz directory/  # create it
unzip -l archive.zip                # list a zip
unzip archive.zip -d destination/
curl --fail --location --output file URL
sha256sum file                      # calculate a checksum
```

Compare a downloaded checksum with the value published through a trusted
source. See [the curl guide](../curl/CHEATSHEET.md) for HTTP examples.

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

## Jobs, sessions, and services

```bash
command &                   # start a background job
jobs                        # jobs owned by this shell
fg %1                       # bring job 1 to the foreground
bg %1                       # continue stopped job 1 in the background
wait                        # wait for child jobs
nohup command >app.log 2>&1 &
systemctl status SERVICE    # systemd service state
journalctl -u SERVICE -e    # recent service log
```

Use tmux when work must survive a disconnected terminal; `nohup` is not a
replacement for session organization or log management.

## Shell state and scripts

```bash
history                     # command history
source script.sh            # execute in the current shell
bash script.sh              # execute in a child Bash process
printf '%s\n' "$?"         # previous command's exit status
env                         # exported environment
set                         # shell variables, functions, and options
bash -n script.sh           # parse without executing
```

`source` can change the current directory, variables, aliases, and functions.
Source only files you trust and use a child process for ordinary scripts.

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

## Learning policy

Use full commands in scripts and while building muscle memory. This toolkit's
abbreviations are disabled by default; run `shortcuthelp` to see the optional
layer and every expansion. Commands such as `mkcd` are kept because they name a
multi-step action (`mkdir` followed by `cd`) rather than hiding one command.
