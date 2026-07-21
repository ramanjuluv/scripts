[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ProfilePath = $PROFILE.CurrentUserAllHosts
)

$ErrorActionPreference = 'Stop'
$repoRoot = $PSScriptRoot
$toolkitProfile = Join-Path $repoRoot 'ps/profile.ps1'
$escapedProfile = $toolkitProfile.Replace("'", "''")
$startMarker = '# >>> shellcraft scripts >>>'
$endMarker = '# <<< shellcraft scripts <<<'
$block = @"
$startMarker
if (Test-Path '$escapedProfile') { . '$escapedProfile' }
$endMarker
"@

function Set-ManagedProfileBlock {
    param(
        [Parameter(Mandatory)] [string]$Path,
        [Parameter(Mandatory)] [string]$Content
    )

    $existing = if (Test-Path $Path) { Get-Content -Raw -Path $Path } else { '' }
    $pattern = "(?ms)^$([regex]::Escape($startMarker))\r?\n.*?^$([regex]::Escape($endMarker))\r?\n?"
    $withoutBlock = [regex]::Replace($existing, $pattern, '').TrimEnd()
    $updated = if ($withoutBlock) { "$withoutBlock`r`n`r`n$Content`r`n" } else { "$Content`r`n" }

    if ($existing -eq $updated) {
        Write-Host "Already configured: $Path" -ForegroundColor DarkGray
        return
    }

    if ($PSCmdlet.ShouldProcess($Path, 'Install Shellcraft profile loader')) {
        $parent = Split-Path -Parent $Path
        if (-not (Test-Path $parent)) {
            New-Item -ItemType Directory -Path $parent -Force | Out-Null
        }
        if (Test-Path $Path) {
            $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
            Copy-Item -Path $Path -Destination "$Path.bak.$stamp"
        }
        Set-Content -Path $Path -Value $updated -NoNewline -Encoding utf8
        Write-Host "Configured PowerShell profile: $Path" -ForegroundColor Green
    }
}

Set-ManagedProfileBlock -Path $ProfilePath -Content $block
Write-Host 'Restart PowerShell, then run: devhelp' -ForegroundColor Cyan
