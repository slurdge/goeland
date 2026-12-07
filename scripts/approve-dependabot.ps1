<#
.SYNOPSIS
  List open Dependabot PRs, optionally approve them and enable auto-merge.
  With no switches it only lists (dry run).
.PARAMETER Approve
  Approve each PR.
.PARAMETER AutoMerge
  Enable auto-merge on each PR with the given method: squash, merge or rebase.
.EXAMPLE
  .\approve-dependabot.ps1
  .\approve-dependabot.ps1 -Approve
  .\approve-dependabot.ps1 -Approve -AutoMerge squash
#>
param(
    [switch]$Approve,
    [ValidateSet('squash', 'merge', 'rebase')]
    [string]$AutoMerge
)

$prs = gh pr list --author "app/dependabot" --state open --json number,title | ConvertFrom-Json

if (-not $prs) {
    Write-Host "No open Dependabot PRs."
    return
}

foreach ($pr in $prs) {
    Write-Host "#$($pr.number) $($pr.title)"
    if ($Approve)   { gh pr review $pr.number --approve }
    if ($AutoMerge) { gh pr merge $pr.number --auto --$AutoMerge }
}

if (-not $Approve -and -not $AutoMerge) {
    Write-Host "`nDry run: use -Approve and/or -AutoMerge <squash|merge|rebase> to act."
}
