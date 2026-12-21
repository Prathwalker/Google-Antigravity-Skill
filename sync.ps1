# Sync Antigravity global skills with GitHub (Windows PowerShell)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

$remote = git remote 2>$null
if (-not ($remote -contains "origin")) {
    Write-Error "No 'origin' remote configured. Run: git remote add origin <your-repo-url>"
    exit 1
}

$branch = (git rev-parse --abbrev-ref HEAD).Trim()
if ([string]::IsNullOrWhiteSpace($branch) -or $branch -eq "HEAD") {
    $branch = "main"
}

Write-Host "Pulling latest skills from origin/$branch..." -ForegroundColor Cyan
git fetch origin $branch 2>$null
if ($LASTEXITCODE -eq 0) {
    $hasRemoteBranch = git rev-parse --verify "origin/$branch" 2>$null
    if ($LASTEXITCODE -eq 0) {
        git pull --rebase --autostash origin $branch
        if ($LASTEXITCODE -ne 0) {
            Write-Error "Rebase failed due to a conflict. Resolve conflicts in $PSScriptRoot and run 'git rebase --continue'."
            exit 1
        }
    }
}

git add -A
$changes = git status --porcelain
if (-not $changes) {
    Write-Host "Skills are already up to date with GitHub." -ForegroundColor Green
    exit 0
}

$changedSkills = $changes | ForEach-Object {
    $path = $_.Substring(3).Trim('"')
    ($path -split '/')[0]
} | Sort-Object -Unique

$summary = ($changedSkills -join ", ")
if ($summary.Length -gt 72) {
    $summary = "$($changedSkills.Count) items"
}
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm"
$message = "Sync skills ($summary) - $timestamp"

Write-Host "Committing: $message" -ForegroundColor Cyan
git commit -m $message
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "Pushing to origin/$branch..." -ForegroundColor Cyan
git push -u origin $branch
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "All skills synced successfully!" -ForegroundColor Green
