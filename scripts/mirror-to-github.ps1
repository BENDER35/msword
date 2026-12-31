# ESPEJO ESTANDAR - PowerShell (corregido)
# GitLab -> GitHub: empuja ramas y etiquetas.
param(
    [string]$GithubRepo = $env:GITHUB_REPO
)

$ErrorActionPreference = "Stop"
# Disponible en PowerShell 7.3+; inofensivo en Windows PowerShell 5.1.
$PSNativeCommandUseErrorActionPreference = $true

function Assert-LastExit {
    param([string]$Message)
    if ($LASTEXITCODE -ne 0) { throw "$Message (codigo $LASTEXITCODE)" }
}

if (-not $env:GH_TOKEN) { throw "Define GH_TOKEN (secreto/variable local)" }
if (-not $GithubRepo) { $GithubRepo = "BENDER35/msword.git" }

$url = "https://x-access-token:$($env:GH_TOKEN)@github.com/$GithubRepo"
$remote = "github-mirror"

git remote remove $remote 2>$null
git remote add $remote $url
Assert-LastExit "git remote add"

if ((git rev-parse --is-shallow-repository) -eq "true") {
    git fetch --unshallow --tags origin
    Assert-LastExit "git fetch --unshallow"
}
git fetch --force --prune --prune-tags --tags origin
Assert-LastExit "git fetch origin"

$refs = git for-each-ref --format="%(refname)" refs/remotes/origin/
Assert-LastExit "git for-each-ref"
$specs = @()
$keep = @()
foreach ($ref in $refs) {
    $branch = $ref -replace '^refs/remotes/origin/', ''
    if ($branch -eq 'HEAD') { continue }
    $specs += "${ref}:refs/heads/${branch}"
    $keep += $branch
}
if ($specs.Count -eq 0) { throw "No se encontraron ramas en origin" }
$specs += '+refs/tags/*:refs/tags/*'

git -c credential.helper= push --force --prune $remote @specs
Assert-LastExit "git push"

# Prune mirror branches that no longer exist on origin.
$remoteRefs = @(git ls-remote --heads $remote)
Assert-LastExit "git ls-remote"
foreach ($line in $remoteRefs) {
    if (-not $line) { continue }
    $parts = $line -split "`t", 2
    if ($parts.Count -lt 2) { continue }
    $remoteBranch = $parts[1] -replace '^refs/heads/', ''
    if ($keep -notcontains $remoteBranch) {
        git -c credential.helper= push $remote ":refs/heads/${remoteBranch}"
        Assert-LastExit "git push prune $remoteBranch"
    }
}

Write-Host "[ok] espejo GitLab -> GitHub actualizado"
