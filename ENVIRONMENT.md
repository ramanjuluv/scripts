# Environment variables and PATH

Environment variables are strings inherited by child processes. `PATH` is a
list of directories the shell searches when you type a command without a full
path. Learn to inspect command resolution before changing it.

## Inspect the current environment

### Bash/Zsh

```bash
printenv                         # exported environment variables
printenv HOME
printf '%s\n' "$PATH" | tr ':' '\n'
command -v git                   # first executable that will run
type -a git                      # every resolution, including functions/aliases
```

### PowerShell

```powershell
Get-ChildItem Env:
$HOME
$env:USERPROFILE
$env:Path -split [IO.Path]::PathSeparator
Get-Command git -All
where.exe git                    # executable paths only
```

`Get-Command` is more complete than `where.exe` because PowerShell resolves
aliases and functions before external executables.

## Set and remove a variable for this shell

### Bash/Zsh

```bash
export NODE_ENV=development
printf '%s\n' "$NODE_ENV"
unset NODE_ENV
```

An assignment before a command applies only to that process:

```bash
NODE_ENV=test npm test
```

### PowerShell

```powershell
$env:NODE_ENV = 'development'
$env:NODE_ENV
Remove-Item Env:NODE_ENV
```

For one child process without retaining the value, save and restore it or use a
new PowerShell process:

```powershell
pwsh -NoProfile -Command '$env:NODE_ENV="test"; npm test'
```

## Add a directory to PATH for this shell

Prepending gives your directory priority; appending lets existing commands win.

### Bash

```bash
export PATH="$HOME/.local/bin:$PATH"  # prepend
export PATH="$PATH:$HOME/tools/bin"  # append
hash -r                               # clear Bash's remembered command paths
```

### Zsh

Zsh exposes `PATH` through the `path` array and can remove duplicates:

```zsh
typeset -U path PATH
path=("$HOME/.local/bin" $path)
rehash
```

### PowerShell

```powershell
$bin = Join-Path $HOME '.local\bin'
$env:Path = "$bin$([IO.Path]::PathSeparator)$env:Path"
```

Always quote paths. Do not add a script file itself to `PATH`; add the directory
containing it. Verify afterward with `command -v` or `Get-Command -All`.

## Persist PATH safely

This repository makes two narrow PATH changes:

- Bash/Zsh profiles prepend `$SCRIPTS_HOME/bash` and `$SCRIPTS_HOME/tools` to
  the current shell PATH.
- `install.ps1` appends `SCRIPTS_HOME\ps` and `SCRIPTS_HOME\tools` to the
  persistent Windows **user** PATH. The PowerShell profile also adds them to
  the current session so a newly loaded profile works immediately.

These directories contain descriptive script names such as `bootstrap.sh`,
`devsetup.ps1`, and `doctor.sh`. They do not contain replacements for `git`,
`grep`, `tmux`, or other native commands. Skip Windows environment persistence
with `./install.ps1 -SkipEnvironment`; the profile session setup still applies.

Keep all other machine-specific PATH entries in this repo's untracked local
profile:

```bash
# ~/.config/scripts/local.sh
export PATH="$HOME/.local/bin:$PATH"
```

```powershell
# ~/.config/scripts/local.ps1
$personalBin = Join-Path $HOME '.local\bin'
if (Test-Path $personalBin) {
    $env:Path = "$personalBin$([IO.Path]::PathSeparator)$env:Path"
}
```

For a persistent Windows user variable independent of PowerShell profiles:

```powershell
$directory = "$HOME\.local\bin"
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$entries = @($userPath -split ';' | Where-Object { $_ })
if ($directory -notin $entries) {
    [Environment]::SetEnvironmentVariable(
        'Path',
        (($entries + $directory) -join ';'),
        'User'
    )
}
```

Open a new terminal after changing a persistent Windows environment variable.
Avoid writing `$env:Path` directly into the user-level value: the current value
often contains merged system entries and can create duplication.

Audit resolution and duplicates at any time:

```bash
doctor.sh
type -a devsetup.sh git
```

```powershell
doctor.ps1
Get-Command devsetup.ps1, git -All
```

## Windows, WSL, and path translation

```bash
wslpath -w "$PWD"                   # /mnt/d/work -> D:\work
wslpath -u 'D:\work\project'        # D:\work\project -> /mnt/d/work/project
explorer.exe .
cmd.exe /c where git
powershell.exe -NoProfile -Command '$env:Path'
```

Windows and WSL have separate environments. WSL can invoke Windows executables
when interop is enabled, but installing a Linux executable in WSL is usually
more predictable for Linux scripts.

## Common variables

| Variable | Purpose |
|---|---|
| `PATH` | Executable search directories |
| `HOME` / PowerShell `$HOME` | Unix home environment variable / PowerShell automatic home path |
| `USERPROFILE` | Windows profile directory |
| `PWD` | Current Unix shell directory |
| `SHELL` | Login shell path on Unix |
| `EDITOR`, `VISUAL` | Preferred terminal/full-screen editor |
| `TEMP`, `TMP` | Temporary-file locations |
| `XDG_CONFIG_HOME` | Optional Unix configuration root |
| `PSModulePath` | PowerShell module search directories |
| `PATHEXT` | Executable extensions recognized by Windows |
| `SCRIPTS_HOME` | This repository root, set by its profiles |

Tool-specific variables belong in the tool's cheat sheet or machine-local
profile. Run the tool's native help first—for example, `ollama serve --help`.

## `.env` files and secrets

A `.env` file is a convention, not a shell standard. Frameworks parse it in
different ways. Do not blindly `source .env`: shell syntax inside an untrusted
file executes commands. Keep secrets out of Git, add local `.env` files to
`.gitignore`, and prefer an OS credential store or password manager.

Useful diagnostics:

```bash
env -i HOME="$HOME" PATH="$PATH" command   # nearly clean Unix environment
```

```powershell
Get-ChildItem Env: | Sort-Object Name
$env:Path -split [IO.Path]::PathSeparator |
    Group-Object |
    Where-Object Count -gt 1
```
