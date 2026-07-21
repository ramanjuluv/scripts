<#
.SYNOPSIS
    Deep clean C:\ drive for Windows 10/11 (Home/Pro)

.DESCRIPTION
    Cleans leftover dev tools, Docker junk, EDB, Sigma, AppData caches, temp files, etc.

.NOTES
    Run as Administrator for full effect
#>

Write-Host "`n🚀 Starting Deep Clean..." -ForegroundColor Cyan

# --- SECTION 1: DELETE COMMON APP LEFTOVERS ---
$junkPatterns = @(
    "$env:USERPROFILE\.cursor",
    "$env:USERPROFILE\Sigma File Manager",
    "$env:USERPROFILE\sigma",
    "$env:USERPROFILE\postgresql_12",
    "$env:USERPROFILE\postgresql_13",
    "$env:USERPROFILE\edb_npgsql*",
    "$env:USERPROFILE\edb_languagepack_*",
    "$env:USERPROFILE\edb_pgagent_*",
    "$env:USERPROFILE\edb_slony_*",
    "$env:USERPROFILE\AppData\Local\Sigma File Manager",
    "$env:USERPROFILE\AppData\Roaming\Sigma File Manager",
    "$env:USERPROFILE\AppData\Local\Docker",
    "$env:USERPROFILE\.docker",
    "$env:USERPROFILE\.wsl",
    "$env:USERPROFILE\.pnpm-store",
    "$env:USERPROFILE\.node_modules",
    "$env:USERPROFILE\.vscode",
    "$env:USERPROFILE\.cache",
    "$env:USERPROFILE\.nuget"
)

Write-Host "`n🗑️ Deleting known junk folders/files..." -ForegroundColor Yellow

foreach ($pattern in $junkPatterns) {
    Get-ChildItem -Path $pattern -Force -ErrorAction SilentlyContinue | ForEach-Object {
        try {
            Remove-Item -Path $_.FullName -Recurse -Force -ErrorAction Stop
            Write-Host "✅ Removed: $($_.FullName)" -ForegroundColor DarkGray
        } catch {
            Write-Host "⚠️ Skipped (in use or protected): $($_.FullName)" -ForegroundColor DarkYellow
        }
    }
}

# --- SECTION 2: CLEAN TEMP FILES ---
Write-Host "`n🧹 Cleaning TEMP folders..." -ForegroundColor Yellow
$temps = @("$env:TEMP\*", "C:\Windows\Temp\*")
foreach ($tempPath in $temps) {
    Remove-Item $tempPath -Recurse -Force -ErrorAction SilentlyContinue
}

# --- SECTION 3: CLEAN APPDATA JUNK ---
Write-Host "🧼 Clearing AppData local caches..." -ForegroundColor Yellow
$appCachePaths = @(
    "$env:LOCALAPPDATA\Packages\*TemporaryCache*",
    "$env:LOCALAPPDATA\Temp\*",
    "$env:LOCALAPPDATA\CrashDumps\*"
)
foreach ($appPath in $appCachePaths) {
    Remove-Item $appPath -Recurse -Force -ErrorAction SilentlyContinue
}

# --- SECTION 4: CLEAN THUMBNAILS & DELIVERY OPTIMIZATION ---
Write-Host "🧽 Cleaning thumbnails and update leftovers..." -ForegroundColor Yellow
Remove-Item "$env:LOCALAPPDATA\Microsoft\Windows\Explorer\thumbcache_*.db" -Force -ErrorAction SilentlyContinue
Remove-Item "C:\Windows\SoftwareDistribution\DeliveryOptimization\*" -Recurse -Force -ErrorAction SilentlyContinue

# --- SECTION 5: CLEAR RECYCLE BIN (optional) ---
# Write-Host "♻️  Emptying Recycle Bin..." -ForegroundColor DarkGray
# Clear-RecycleBin -Force -ErrorAction SilentlyContinue

Write-Host "`n✅ Deep clean complete!" -ForegroundColor Green
