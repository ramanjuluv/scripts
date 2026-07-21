# grep and ripgrep cheat sheet

Use `grep` to learn the portable Unix search model. Use `rg` (ripgrep) for fast
recursive source-code searches. These examples use native command names and no
aliases.

## GNU grep essentials

```bash
grep 'error' app.log                    # matching lines
grep -i 'error' app.log                 # ignore case
grep -n 'error' app.log                 # include line numbers
grep -w 'port' config.txt               # whole words
grep -F 'a[b]' file.txt                 # fixed text, not a regular expression
grep -E 'warn|error' app.log            # extended regular expression
grep -v '^#' config.txt                 # lines that do not match
grep -c 'error' app.log                 # matching-line count
grep -l 'TODO' ./*.md                   # names of matching files
grep -oE '[0-9]+' file.txt              # print only matching portions
grep -A 2 -B 2 'panic' app.log          # two lines after and before
grep -C 3 'panic' app.log               # three context lines each side
```

Recursive searches:

```bash
grep -RIn 'TODO' src/                   # recursive, case-insensitive, line numbers
grep -RIn --include='*.js' 'fetch(' .
grep -RIn --exclude-dir=.git 'secret' .
```

Put options before patterns, quote patterns, and use `--` before a pattern that
starts with `-`:

```bash
grep -n -- '-ErrorAction' script.ps1
```

Exit status is `0` for a match, `1` for no match, and greater than `1` for an
error. This makes `grep -q` useful in conditions:

```bash
if grep -qF 'ready' status.txt; then
  printf 'ready\n'
fi
```

## ripgrep for repositories

`rg` recursively searches the current directory, respects `.gitignore`, and
skips hidden and binary files by default.

```bash
rg 'TODO'
rg -n -i 'error' src/
rg -F 'literal[text]' .
rg -g '*.ts' 'interface '
rg -g '!dist/**' 'oldName'
rg --hidden -g '!.git/**' 'setting'
rg -l 'pattern'                        # files with matches
rg --files                             # list searchable files
rg --files -g '*.md'
rg -C 2 'panic'
rg --replace 'newName' 'oldName'       # preview replacement text; does not edit
rg --type-list
```

Learn more with `man grep`, `grep --help`, and `rg --help`. GNU grep’s official
manual is at <https://www.gnu.org/software/grep/manual/grep.html>; ripgrep’s
official guide is at <https://github.com/BurntSushi/ripgrep/blob/master/GUIDE.md>.
