# Terminal tool catalog

This is a learning backlog, not an instruction to install everything. Prefer a
tool's native command names, `--help`, manual pages, and official documentation.
Add a tool when it solves a recurring problem and keep profile integration
separate from the cheat sheet.

## Repository cheat sheets

| Topic | Reference |
|---|---|
| Cross-shell operations | [CHEATSHEET.md](CHEATSHEET.md) |
| Environment variables and PATH | [ENVIRONMENT.md](ENVIRONMENT.md) |
| Customization inventory | [CUSTOMIZATIONS.md](CUSTOMIZATIONS.md) |
| Git | [git/CHEATSHEET.md](git/CHEATSHEET.md) |
| grep and ripgrep | [grep/CHEATSHEET.md](grep/CHEATSHEET.md) |
| Zsh setup | [zsh/SETUP.md](zsh/SETUP.md) |
| zoxide | [zoxide/CHEATSHEET.md](zoxide/CHEATSHEET.md) |
| Docker and Compose | [docker/CHEATSHEET.md](docker/CHEATSHEET.md) |
| SSH | [ssh/CHEATSHEET.md](ssh/CHEATSHEET.md) |
| curl | [curl/CHEATSHEET.md](curl/CHEATSHEET.md) |
| jq | [jq/CHEATSHEET.md](jq/CHEATSHEET.md) |
| gsudo | [gsudo/CHEATSHEET.md](gsudo/CHEATSHEET.md) |
| Ollama | [ollama/CHEATSHEET.md](ollama/CHEATSHEET.md) |
| tmux | [tmux/COMMANDS.md](tmux/COMMANDS.md) |
| Bash/Zsh | [bash/COMMANDS.md](bash/COMMANDS.md) |
| PowerShell | [ps/COMMANDS.md](ps/COMMANDS.md) |
| PowerShell setup | [ps/SETUP.md](ps/SETUP.md) |
| Microsoft PowerToys | [windows/POWERTOYS.md](windows/POWERTOYS.md) |
| Windows maintenance | [ps/MAINTENANCE.md](ps/MAINTENANCE.md) |

## Baseline tools

| Tool | Purpose | First native command |
|---|---|---|
| `git` | Version control | `git status` |
| `ssh` | Secure remote shell | `ssh -v HOST` |
| `curl` | HTTP and data transfer | `curl --help` |
| `rg` | Recursive text search | `rg 'PATTERN' PATH` |
| `fd` / `fdfind` | Friendly file search | `fd --help` |
| `fzf` | Fuzzy selection | `fzf --help` |
| `jq` | JSON query/filter language | `jq '.items[]' FILE` |
| `bat` / `batcat` | Syntax-aware file viewer | `bat --help` |
| `tree` | Directory tree | `tree -L 2` |
| `tmux` | Persistent terminal sessions | `tmux new-session -s dev` |
| `shellcheck` | Shell static analysis | `shellcheck SCRIPT.sh` |
| `gh` | GitHub CLI | `gh status` |

Debian/Ubuntu may install the executable names `fdfind` and `batcat`. This repo
does not hide that difference with aliases.

## Navigation, viewing, and shell experience

| Tool | Purpose | Native starting point |
|---|---|---|
| `less` | Page through text | `less FILE` |
| `man` | System manuals | `man COMMAND` |
| `eza` | Rich directory listing | `eza --help` |
| `zoxide` | Frecency-based navigation | `zoxide query --list` |
| `direnv` | Directory-scoped environments | `direnv status` |
| `starship` | Cross-shell prompt | `starship explain` |
| `tldr` | Community command examples | `tldr COMMAND` |

Learn `cd`, `ls`/`Get-ChildItem`, `find`/`Get-ChildItem -Recurse`, shell startup
files, and native manuals before replacing them.

## Process, disk, and performance

| Tool | Purpose | Native starting point |
|---|---|---|
| `ps` | Process snapshot | `ps aux` |
| `top` / `htop` / `btop` | Interactive process/resource view | `top` |
| `free` | Linux memory summary | `free -h` |
| `df` | Filesystem capacity | `df -h` |
| `du` | Directory/file usage | `du -sh PATH` |
| `ncdu` | Interactive disk usage | `ncdu PATH` |
| `lsof` | Open files and sockets | `lsof -i` |
| `ss` | Linux sockets | `ss -lntp` |
| `hyperfine` | Command benchmarking | `hyperfine 'COMMAND'` |
| `strace` | Linux system-call tracing | `strace -f COMMAND` |
| `journalctl` | systemd logs | `journalctl -e` |
| `systemctl` | systemd service control | `systemctl status SERVICE` |

PowerShell equivalents include `Get-Process`, `Get-Volume`,
`Get-NetTCPConnection`, `Get-WinEvent`, and `Get-Service`.

## Network and TLS

| Tool | Purpose | Native starting point |
|---|---|---|
| `ping` | Reachability/latency sampling | `ping HOST` |
| `traceroute` / `tracert.exe` | Network path | `traceroute HOST` |
| `dig` / `Resolve-DnsName` | DNS inspection | `dig NAME` |
| `curl` | HTTP requests | `curl -v URL` |
| `openssl` | TLS/certificate inspection | `openssl s_client -connect HOST:443` |
| `nc` / `ncat` | Raw TCP/UDP client/listener | `nc -vz HOST PORT` |
| `tcpdump` | Packet capture | `tcpdump --help` |
| `nmap` | Authorized network discovery | `nmap --help` |

Use packet capture and scanning only on systems and networks you are authorized
to inspect.

## Development quality and automation

| Tool | Purpose | Native starting point |
|---|---|---|
| `make` | Dependency-based task execution | `make --help` |
| `just` | Project command runner | `just --list` |
| `task` | YAML task runner | `task --list` |
| `shfmt` | Shell formatter | `shfmt -d SCRIPT.sh` |
| `pre-commit` | Repository hooks | `pre-commit run --all-files` |
| `mise` | Runtime/tool version manager | `mise doctor` |
| `docker` | Containers | `docker --help` |
| `docker compose` | Multi-container applications | `docker compose config` |
| `kubectl` | Kubernetes | `kubectl explain RESOURCE` |
| `helm` | Kubernetes packages | `helm show values CHART` |
| `terraform` / `tofu` | Infrastructure as code | `terraform plan` |

Prefer a repository's existing task runner and version manager before adding a
new one.

## Data and service clients

| Tool | Purpose | Native starting point |
|---|---|---|
| `sqlite3` | SQLite shell | `sqlite3 DATABASE` |
| `psql` | PostgreSQL client | `psql --help` |
| `mysql` | MySQL client | `mysql --help` |
| `redis-cli` | Redis client | `redis-cli --help` |
| `mongosh` | MongoDB shell | `mongosh --help` |

Do not put database passwords in commands because command lines may appear in
history and process listings. Use the client's supported credential mechanism.

## Windows and WSL

| Tool | Purpose | Native starting point |
|---|---|---|
| `pwsh` | PowerShell 7 | `$PSVersionTable` |
| `winget` | Windows packages | `winget search QUERY` |
| `gsudo` | Windows UAC elevation | `gsudo status` |
| `wsl` / `wsl.exe` | WSL management | `wsl --status` |
| `wt` | Windows Terminal | `wt --help` |
| `robocopy` | Resilient Windows copying | `robocopy /?` |
| `Get-Help` | PowerShell help system | `Get-Help COMMAND -Examples` |

Inside WSL, `sudo` means Linux root. `gsudo` means Windows elevation. Keep the
names distinct while learning.

## Local AI

| Tool | Purpose | Native starting point |
|---|---|---|
| `ollama` | Run/manage local models | `ollama --help` |

Models can use substantial disk, RAM, and GPU memory. Use `ollama ls`,
`ollama ps`, `ollama stop MODEL`, and the dedicated cheat sheet before deleting
models or treating their memory use as a Windows cache problem.

## Install the curated baseline

```bash
./bash/bootstrap.sh --dry-run
./bash/bootstrap.sh
```

The Unix installer supports Apt, DNF, and Homebrew. It installs a small reliable
baseline rather than every tool in this catalog.

```powershell
.\ps\bootstrap.ps1 -WhatIf
.\ps\bootstrap.ps1
.\ps\bootstrap.ps1 -Interactive
.\ps\bootstrap.ps1 -IncludeDesktopApps -IncludeChrome -WhatIf
.\ps\bootstrap.ps1 -IncludeDockerDesktop -WhatIf
```

The Windows baseline includes gsudo. `-IncludeDesktopApps` adds VS Code,
Windows Terminal, and PowerToys. Chrome, Docker Desktop, and Ollama require
`-IncludeChrome`, `-IncludeDockerDesktop`, and `-IncludeAITools` respectively.
Use `-Interactive` for `y/N` prompts. If Docker Engine already runs directly in
WSL, skip Docker Desktop unless you specifically want its Windows-managed VM,
GUI, or WSL integration.

| Optional switch | Installs | Default |
|---|---|---|
| `-IncludeDesktopApps` | VS Code, Windows Terminal, PowerToys | Off |
| `-IncludeChrome` | Google Chrome | Off |
| `-IncludeDockerDesktop` | Requests Docker Desktop; applies a WSL safety check and final confirmation | Off |
| `-IncludeAITools` | Ollama for Windows | Off |
| `-Interactive` | Asks `y/N` for each optional group above | Off |

When `-IncludeDockerDesktop` is supplied, the script checks the default WSL
distribution for a `docker` command. If found, Docker Desktop is skipped. A
deliberate dual-engine setup requires `-AllowDockerDesktopWithWslDocker` plus
confirmation. For unattended automation, `-AcceptDockerDesktopInstall`
replaces the final prompt but does not bypass the WSL safety check.

The Windows bootstrap checks command resolution, well-known application paths,
and Winget inventory before requesting an installation. It also passes
`--no-upgrade`, so bootstrap remains an install-missing-tools workflow rather
than silently upgrading or reinstalling recognized software. Use
`ps/update-winget-apps.ps1` when you deliberately want upgrades.

## Adoption discipline

1. State the recurring problem in one sentence.
2. Learn the platform's built-in command first.
3. Install one candidate and read `COMMAND --help`.
4. Use its full native syntax until it is familiar.
5. Add a cheat sheet with official links and safe examples.
6. Add profile integration only if it is explicit in `CUSTOMIZATIONS.md`.
7. Remove tools that overlap without earning their maintenance cost.
