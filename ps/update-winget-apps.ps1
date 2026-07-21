# Silent Winget Update Script
# Save as: Update-WingetApps.ps1
# Run with gsudo or PowerShell (Admin)

Write-Host "🔄 Starting silent Winget update..." -ForegroundColor Cyan

try {
    winget upgrade --all --silent --accept-source-agreements --accept-package-agreements
    Write-Host "✅ All Winget apps updated silently." -ForegroundColor Green
} catch {
    Write-Host "⚠️ Update failed: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "📦 Script finished." -ForegroundColor Yellow
