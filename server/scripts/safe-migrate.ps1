# Safe-Migrate.ps1
# Usage: .\scripts\safe-migrate.ps1 "migration_name"

param (
    [string]$MigrationName = "update"
)

Write-Host "🛡️  Starting Safe Migration Workflow..." -ForegroundColor Cyan

# 1. Run Dynamic Backup
Write-Host "📦 Backing up data..." -ForegroundColor Yellow
node scripts/backup-data.js

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Backup failed! Aborting migration to prevent data loss." -ForegroundColor Red
    exit 1
}

# 2. Run Migration
Write-Host "🚀 Running Prisma Migration..." -ForegroundColor Yellow
npx prisma migrate dev --name $MigrationName

if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠️ Migration failed or was cancelled." -ForegroundColor Red
    # Optional: Offer restore? 
    # For now, just warn.
    exit 1
}

Write-Host "✅ Migration Complete!" -ForegroundColor Green
