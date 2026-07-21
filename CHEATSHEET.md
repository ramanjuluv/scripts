# Cross-shell cheat sheet

The best shortcut is the one whose full command you also understand.

| Task | PowerShell | Bash/Zsh |
|---|---|---|
| Current directory | `Get-Location` / `pwd` | `pwd` |
| List files | `Get-ChildItem` / `ls` | `ls` |
| Include hidden files | `Get-ChildItem -Force` / `la` | `ls -la` / `la` |
| Change directory | `Set-Location path` / `cd path` | `cd path` |
| Create file | `New-Item file.txt` / `ni file.txt` | `touch file.txt` / `ni file.txt` |
| Create directory | `New-Item -ItemType Directory dir` | `mkdir -p dir` |
| Create and enter | `mkcd dir` | `mkcd dir` |
| Copy | `Copy-Item src dst` / `cp` | `cp src dst` |
| Move/rename | `Move-Item old new` / `mv` | `mv old new` |
| Remove file | `Remove-Item file` / `rm` | `rm file` |
| Remove tree | `Remove-Item dir -Recurse` | `rm -r dir` |
| Read file | `Get-Content file` / `cat` | `cat file` / `less file` |
| Search text | `Select-String pattern files` | `rg pattern` |
| Find files | `Get-ChildItem -Recurse` | `rg --files` / `find` |
| Command location | `Get-Command name` / `which name` | `command -v name` |
| Environment variable | `$env:NAME` | `$NAME` |
| Set for this session | `$env:NAME = 'value'` | `export NAME=value` |
| Processes | `Get-Process` / `ps` | `ps aux` |
| Stop process | `Stop-Process -Id 123` | `kill 123` |
| Pipeline | `Get-Process \| Sort-Object CPU` | `ps aux \| sort` |
| Help | `Get-Help cmd -Examples` | `man cmd` / `cmd --help` |

## Shell operators

| Meaning | PowerShell 7+ | Bash/Zsh |
|---|---|---|
| Pipe output | `a \| b` | `a \| b` |
| Run next on success | `a && b` | `a && b` |
| Run next on failure | `a \|\| b` | `a \|\| b` |
| Redirect output | `cmd > file` | `cmd > file` |
| Append output | `cmd >> file` | `cmd >> file` |
| Discard output | `cmd > $null` | `cmd > /dev/null` |

PowerShell pipelines pass structured objects; Bash/Zsh pipelines pass text.
That single difference explains much of each shell's style.
