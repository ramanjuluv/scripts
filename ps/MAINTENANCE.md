# Safe Windows maintenance

Disk space and memory are different resources:

- `clean-c-drive.ps1` reclaims disk space from caches.
- `memory-report.ps1` explains current RAM pressure and its likely owners.
- Deleting cache files rarely lowers RAM use until the application holding that
  memory is closed or restarted.

## Disk cleanup

Always preview first:

```powershell
.\clean-c-drive.ps1
.\clean-c-drive.ps1 -MinimumAgeDays 14
```

Apply exactly what the preview reported:

```powershell
.\clean-c-drive.ps1 -MinimumAgeDays 14 -Apply
```

Optional categories are never enabled automatically:

| Switch | Effect | Trade-off |
|---|---|---|
| `-IncludeSystemCaches` | Old Windows temp/error-report files | Requires Administrator |
| `-IncludeDeveloperCaches` | NuGet, npm, pnpm, and pip caches | Dependencies may need downloading again |
| `-IncludeDockerBuildCache` | Old unused build cache and dangling images | Future Docker builds may be slower |
| `-IncludeWindowsComponentCleanup` | Runs Microsoft's DISM component cleanup | Requires Administrator and can take time |
| `-IncludeRecycleBin` | Permanently empties the Recycle Bin | Files can no longer be restored from it |

Combine `-Apply` with `-WhatIf` whenever you want PowerShell to preview the
mutating commands again:

```powershell
.\clean-c-drive.ps1 -Apply -IncludeDeveloperCaches -WhatIf
```

The script never targets WSL distributions, Docker volumes, stopped
containers, editor settings/extensions, source trees, browser profiles,
installed packages, or NuGet's global package folder.

### All supported cache cleanup

PowerShell switches use one leading dash, so the aggregate switch is `-All`
rather than Bash-style `--all`:

```powershell
.\clean-c-drive.ps1 -All
.\clean-c-drive.ps1 -All -Apply -WhatIf
.\clean-c-drive.ps1 -All -Apply
```

`-All` enables system caches, developer download caches, old Docker build
cache/dangling images, and standard Windows component cleanup. It deliberately
does not empty the Recycle Bin or remove personal/application configuration.
Add `-IncludeRecycleBin` separately if you have inspected it.

### Original aggressive behavior

The guarded [legacy cleaner](legacy-clean-c-drive.ps1) inventories the
application directories targeted by the original script:

```powershell
.\legacy-clean-c-drive.ps1 -All
.\legacy-clean-c-drive.ps1 -Target Cursor, Sigma
```

It can remove `.vscode`, `.docker`, `.wsl`, `.nuget`, package stores, and entire
application-data directories. This can reset extensions, credentials, settings,
or offline dependencies. Applying it therefore requires two explicit switches
and confirms each existing target:

```powershell
.\legacy-clean-c-drive.ps1 -All -Apply -AcknowledgeDataLoss -WhatIf
```

Remove `-WhatIf` only after reading every resolved path. Use the main cleaner's
`-All` mode for regular maintenance; reserve legacy mode for tools you have
uninstalled or deliberately want to reset.

## Memory diagnosis

```powershell
.\memory-report.ps1
.\memory-report.ps1 -Top 20
```

Common explanations for high usage include browser tabs, language servers,
Docker/WSL VMs, databases, and a development server with a memory leak. Close
or restart only a process you recognize.

When WSL is the confirmed owner and you have saved your work:

```powershell
.\memory-report.ps1 -ShutdownWsl -WhatIf
.\memory-report.ps1 -ShutdownWsl
```

Do not use scripts that force-trim every process or repeatedly clear Windows'
standby list. Standby memory is a performance cache that Windows automatically
reclaims when applications need it.

## Package updates

Winget updates are also preview-first:

```powershell
.\update-winget-apps.ps1
.\update-winget-apps.ps1 -Apply
```

Before applying upgrades, the script exports the installed package inventory
to `~/.local/state/shellcraft`. It checks Winget's real process exit code and
stops with an error if listing or upgrading fails. Unknown installed versions
are excluded unless `-IncludeUnknown` is explicitly supplied.

`winget export` scans the full Windows installed-app inventory, including apps
that are not upgrade candidates. Its expected “not available from any source”
correlation warnings are suppressed with Winget's native `--ignore-warnings`
option. The JSON backup is still created, and a real export failure still emits
a warning. The subsequent `winget upgrade --all` applies only packages Winget
currently considers eligible—the packages shown by the upgrade preview—not the
unmatched applications encountered during export.
