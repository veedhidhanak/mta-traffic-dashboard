# One-time GitHub setup script for MTA Traffic Dashboard
# Usage:  .\setup-github.ps1 -Username "your-github-username" -RepoName "mta-traffic-dashboard" -Private:$false
#
# Prereqs:
#   - Git installed (https://git-scm.com/download/win)
#   - Optional: GitHub CLI installed and authenticated (`gh auth login`) to auto-create the repo
#
# What it does:
#   1. Initializes a local git repo (if not already)
#   2. Creates a sensible .gitignore
#   3. Makes the initial commit
#   4. Creates the GitHub repo via `gh` (if available) OR prints the URL for you to create manually
#   5. Adds the remote and pushes to main

param(
    [Parameter(Mandatory = $true)] [string]$Username,
    [string]$RepoName = "mta-traffic-dashboard",
    [switch]$Private
)

$ErrorActionPreference = "Stop"
Set-Location -Path $PSScriptRoot

Write-Host "==> Project folder: $(Get-Location)" -ForegroundColor Cyan

# 1. Check git
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "Git is not installed. Download it here: https://git-scm.com/download/win" -ForegroundColor Red
    exit 1
}

# 2. .gitignore
if (-not (Test-Path ".gitignore")) {
    Write-Host "==> Creating .gitignore" -ForegroundColor Cyan
@"
# Node
node_modules/
npm-debug.log*
yarn-debug.log*
yarn-error.log*
.env
.env.local
.env.*.local

# Python
__pycache__/
*.py[cod]
*.egg-info/
.venv/
venv/
env/

# Build output
dist/
build/
.next/
out/

# IDE / OS
.vscode/
.idea/
.DS_Store
Thumbs.db
"@ | Out-File -FilePath ".gitignore" -Encoding utf8
}

# 3. git init + commit
if (-not (Test-Path ".git")) {
    Write-Host "==> Initializing git repo" -ForegroundColor Cyan
    git init -b main | Out-Null
}

git add .
$staged = git diff --cached --name-only
if ($staged) {
    git commit -m "Initial commit" | Out-Null
    Write-Host "==> Initial commit created" -ForegroundColor Green
} else {
    Write-Host "==> Nothing new to commit" -ForegroundColor Yellow
}

# 4. Create remote repo
$remoteUrl = "https://github.com/$Username/$RepoName.git"
$visibility = if ($Private) { "--private" } else { "--public" }

if (Get-Command gh -ErrorAction SilentlyContinue) {
    Write-Host "==> Creating GitHub repo via gh CLI" -ForegroundColor Cyan
    try {
        gh repo create "$Username/$RepoName" $visibility --source=. --remote=origin --push
        Write-Host "✅ Done! Repo: https://github.com/$Username/$RepoName" -ForegroundColor Green
        exit 0
    } catch {
        Write-Host "gh failed; falling back to manual remote add." -ForegroundColor Yellow
    }
}

# 5. Manual fallback
Write-Host ""
Write-Host "==> Manual step needed:" -ForegroundColor Yellow
Write-Host "   1. Open https://github.com/new"
Write-Host "   2. Repo name: $RepoName  (leave it empty — no README/.gitignore/license)"
Write-Host "   3. Click Create repository"
Write-Host ""
Read-Host "Press ENTER once the empty repo exists on GitHub"

git remote remove origin 2>$null
git remote add origin $remoteUrl
git push -u origin main

Write-Host "✅ Pushed to $remoteUrl" -ForegroundColor Green
