# Repository-local GitHub HTTPS authentication

This repository uses the HTTPS remote:

```bash
https://github.com/ramanjuluv/scripts.git
```

PowerShell already worked because Windows Git can use the Windows credential
environment. WSL failed because WSL Git is a separate Git installation with its
own configuration and authentication environment. In this machine's WSL config,
Git inherited `credential.helper=manager-core`, but that helper is not available
inside WSL.

This repository deliberately resets inherited credential helpers for
`https://github.com` and uses GitHub CLI for HTTPS Git authentication. The
override lives only in `.git/config`, so it affects only this checkout.

## Verify

```bash
gh auth status
git remote -v
git config --local --show-origin --get-regexp '^credential\.'
git ls-remote origin HEAD
git fetch --dry-run origin
git push --dry-run
```

GitHub CLI must be installed and authenticated separately in Windows and WSL:

```bash
gh auth login
```

Use the same checks from PowerShell in `D:\scripts` and from WSL in
`/mnt/d/scripts`.

## Apply or repair

From WSL, bash, or zsh:

```bash
./setup-git-auth.sh
```

From PowerShell:

```powershell
.\setup-git-auth.ps1
```

Both helpers are idempotent and modify only this repository's `.git/config`.
They do not modify global Git config, system Git config, SSH config, GitHub CLI
config, Git Credential Manager, Windows Credential Manager, PATH, or shell
profiles.

## Exact local configuration

```ini
[credential "https://github.com"]
    helper =
    helper = !gh auth git-credential
```

The empty helper entry resets inherited helpers for this URL. The second helper
asks GitHub CLI for credentials when Git performs HTTPS operations against
GitHub.

## Rollback

Remove only this repository's local override:

```bash
git config --local --unset-all credential.https://github.com.helper
```

PowerShell equivalent:

```powershell
git config --local --unset-all credential.https://github.com.helper
```

After rollback, this repository will again inherit whatever global or system
credential helpers are configured on that machine.

## Safety notes

Never commit tokens, passwords, or credential files. GitHub account passwords
are not used for HTTPS Git operations; authenticate with `gh auth login` or a
credential manager instead.
