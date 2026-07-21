<# Read-only portability and installation audit for Windows PowerShell 7. #>
[CmdletBinding()]
param()

$repoRoot = Split-Path -Parent $PSScriptRoot
$warnings = 0
function Write-Heading([string]$Text) { Write-Host "`n$Text" }
function Write-Ok([string]$Text) { Write-Host "  [ok]   $Text" -ForegroundColor Green }
function Write-Warn([string]$Text) {
    $script:warnings++
    Write-Host "  [warn] $Text" -ForegroundColor Yellow
}
function Write-Info([string]$Text) { Write-Host "  [info] $Text" -ForegroundColor Cyan }

Write-Heading 'Shellcraft doctor (read-only)'
Write-Info "repository: $repoRoot"
Write-Info "PowerShell: $($PSVersionTable.PSVersion) ($($PSVersionTable.PSEdition))"

$persistentPathEntries = @()
$persistentPathEntries += [Environment]::GetEnvironmentVariable('Path', 'User') -split ';'
$persistentPathEntries += [Environment]::GetEnvironmentVariable('Path', 'Machine') -split ';'
$persistentPathEntries = @($persistentPathEntries |
    Where-Object { $_ } |
    ForEach-Object { [Environment]::ExpandEnvironmentVariables($_) })
$pathExtensions = @(
    @($env:PATHEXT -split ';' | Where-Object { $_ }) +
    @('.COM', '.EXE', '.BAT', '.CMD', '.PS1') |
    Select-Object -Unique
)

function Find-PersistentCommand([string]$Name) {
    $candidateNames = if ([IO.Path]::GetExtension($Name)) {
        @($Name)
    } else {
        @($Name) + @($pathExtensions | ForEach-Object { "$Name$_" })
    }
    foreach ($directory in $persistentPathEntries) {
        foreach ($candidateName in $candidateNames) {
            $candidate = Join-Path $directory $candidateName
            if (Test-Path -LiteralPath $candidate -PathType Leaf) { return $candidate }
        }
    }
    return $null
}

Write-Heading 'Core commands'
foreach ($name in @('pwsh', 'git', 'ssh', 'curl.exe', 'winget', 'gsudo', 'docker', 'jq', 'rg', 'fd', 'fzf', 'bat', 'zoxide', 'code', 'ollama')) {
    if ($name -eq 'pwsh' -and $PSVersionTable.PSEdition -eq 'Core') {
        Write-Ok 'pwsh (current process)'
    } elseif (Get-Command $name -ErrorAction SilentlyContinue) {
        Write-Ok $name
    } else {
        $persistentCommand = Find-PersistentCommand $name
        if ($persistentCommand) {
            Write-Info "$name is on persistent Windows PATH but not this process PATH; open a new Windows terminal"
        } else {
            Write-Warn "$name is not available in this shell"
        }
    }
}

Write-Heading 'Repository integration'
if ($env:SCRIPTS_HOME -eq $repoRoot) { Write-Ok 'SCRIPTS_HOME points to this repository' }
else { Write-Warn 'SCRIPTS_HOME is unset or points elsewhere; restart after running install.ps1' }

$pathEntries = @($env:Path -split [regex]::Escape([string][IO.Path]::PathSeparator) | Where-Object { $_ })
foreach ($directory in @((Join-Path $repoRoot 'ps'), (Join-Path $repoRoot 'tools'))) {
    if ($directory -in $pathEntries) { Write-Ok "$directory is on PATH" }
    else { Write-Warn "$directory is not on PATH" }
}
if ((Test-Path $PROFILE.CurrentUserAllHosts) -and
    (Select-String -Path $PROFILE.CurrentUserAllHosts -SimpleMatch '# >>> shellcraft scripts >>>' -Quiet)) {
    Write-Ok "managed loader present in $($PROFILE.CurrentUserAllHosts)"
} else {
    Write-Warn 'managed loader absent from the current-user all-hosts profile'
}

Write-Heading 'Existing customization layers'
if (Test-Path $PROFILE.CurrentUserCurrentHost) {
    $currentHostProfile = Get-Content -Raw -Path $PROFILE.CurrentUserCurrentHost
    if ($currentHostProfile -match 'zoxide\s+init\s+powershell') {
        Write-Info "zoxide integration detected in $($PROFILE.CurrentUserCurrentHost)"
    }
    if ($currentHostProfile -match 'Set-PSReadLineOption\s+-EditMode') {
        Write-Info "a non-default PSReadLine edit mode is configured in $($PROFILE.CurrentUserCurrentHost)"
    }
    if ($currentHostProfile -match '(?m)^\s*function\s+prompt\b') {
        Write-Info "a custom prompt function is defined in $($PROFILE.CurrentUserCurrentHost)"
    }
    $customAliasCount = ([regex]::Matches($currentHostProfile, '(?im)^\s*(Set-Alias\b|function\s+(gs|ga|gcm|gd|glg|gco)\b)')).Count
    if ($customAliasCount -gt 0) {
        Write-Info "$customAliasCount custom alias/abbreviation declaration(s) detected in the current-host profile"
    }
}

Write-Heading 'Persistent user environment'
$userScriptsHome = [Environment]::GetEnvironmentVariable('SCRIPTS_HOME', 'User')
if ($userScriptsHome -eq $repoRoot) { Write-Ok 'user SCRIPTS_HOME is set' }
else { Write-Warn 'persistent user SCRIPTS_HOME is unset or points elsewhere' }
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$userEntries = @($userPath -split ';' | Where-Object { $_ })
foreach ($directory in @((Join-Path $repoRoot 'ps'), (Join-Path $repoRoot 'tools'))) {
    if ($directory -in $userEntries) { Write-Ok "$directory is in user PATH" }
    else { Write-Warn "$directory is absent from user PATH" }
}

Write-Heading 'PATH portability'
$duplicates = $pathEntries | Group-Object | Where-Object Count -gt 1
if ($duplicates) {
    Write-Warn 'PATH contains duplicate entries:'
    $duplicates | ForEach-Object { Write-Host "         $($_.Name) ($($_.Count) times)" }
} else { Write-Ok 'PATH contains no exact duplicate entries' }

Write-Heading 'Credential hygiene'
$secretCount = 0
$files = @(
    $PROFILE.CurrentUserAllHosts,
    $PROFILE.CurrentUserCurrentHost,
    (Join-Path $HOME '.config/scripts/local.ps1')
) | Select-Object -Unique
foreach ($file in $files) {
    if (-not (Test-Path $file)) { continue }
    $lineNumber = 0
    foreach ($line in Get-Content -Path $file) {
        $lineNumber++
        if ($line -match '^\s*\$env:([A-Za-z_][A-Za-z0-9_]*(TOKEN|SECRET|PASSWORD|PASSWD|API_KEY|PRIVATE_KEY)[A-Za-z0-9_]*)\s*=') {
            Write-Warn "possible plaintext credential: ${file}:$lineNumber ($($Matches[1]); value redacted)"
            $secretCount++
        }
    }
}
if ($secretCount -eq 0) { Write-Ok 'no obvious credential assignments found in inspected PowerShell startup files' }

Write-Heading 'Git identity'
if (Get-Command git -ErrorAction SilentlyContinue) {
    & git config --global --get user.name *> $null
    $hasName = $LASTEXITCODE -eq 0
    & git config --global --get user.email *> $null
    $hasEmail = $LASTEXITCODE -eq 0
    if ($hasName -and $hasEmail) { Write-Ok 'global Git user.name and user.email are set (values not displayed)' }
    else { Write-Info 'global Git identity is incomplete; see git/CHEATSHEET.md' }
}

Write-Host "`nDoctor finished with $warnings warning(s). No files were changed."
Write-Host 'Review warnings; missing optional tools do not make the repository unusable.'
