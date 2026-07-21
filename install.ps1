[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ProfilePath = $PROFILE.CurrentUserAllHosts,
    [switch]$SkipEnvironment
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

if (-not $SkipEnvironment) {
    $currentScriptsHome = [Environment]::GetEnvironmentVariable('SCRIPTS_HOME', 'User')
    if ($currentScriptsHome -eq $repoRoot) {
        Write-Host 'User SCRIPTS_HOME already points to this repository.' -ForegroundColor DarkGray
    } elseif ($PSCmdlet.ShouldProcess('User environment variable SCRIPTS_HOME', "Set to $repoRoot")) {
        [Environment]::SetEnvironmentVariable('SCRIPTS_HOME', $repoRoot, 'User')
        $env:SCRIPTS_HOME = $repoRoot
        Write-Host "Set user SCRIPTS_HOME: $repoRoot" -ForegroundColor Green
    }

    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    $entries = @($userPath -split ';' | Where-Object { $_ })
    $required = @(
        (Join-Path $repoRoot 'ps'),
        (Join-Path $repoRoot 'tools')
    )
    $missing = @($required | Where-Object { $_ -notin $entries })
    if ($missing.Count -eq 0) {
        Write-Host 'User PATH already contains the repository script directories.' -ForegroundColor DarkGray
    } elseif ($PSCmdlet.ShouldProcess('User PATH', "Append $($missing -join ', ')")) {
        [Environment]::SetEnvironmentVariable(
            'Path',
            (($entries + $missing) -join ';'),
            'User'
        )
        Write-Host "Added to user PATH: $($missing -join ', ')" -ForegroundColor Green
    }
}

Write-Host 'Restart PowerShell, then run: devhelp' -ForegroundColor Cyan
