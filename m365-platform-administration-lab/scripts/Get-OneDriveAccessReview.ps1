<#
.SYNOPSIS
    Performs OneDrive access review from sample lab CSV data (simulation mode).

.DESCRIPTION
    Reads onedrive-access-review.csv and flags:
      - High external sharing counts
      - Sensitive data flags combined with sharing risk
      - Stale access reviews (ReviewNeeded)

    PRODUCTION (requires SharePoint Administrator / Reports reader):
      # SharePoint Admin Center > Reports > Sharing
      # Lists shared files and external sharing by user

      # Microsoft Graph (OneDrive usage — with appropriate licenses/scopes)
      # GET /reports/getOneDriveUsageAccountDetail

      # Microsoft Purview — sensitive data and DLP reports

.EXAMPLE
    .\Get-OneDriveAccessReview.ps1
    .\Get-OneDriveAccessReview.ps1 -ExternalSharingThreshold 5
#>

[CmdletBinding()]
param(
    [string]$DataPath,
    [int]$ExternalSharingThreshold = 10,
    [int]$ReviewStaleDays = 90,
    [string]$OutputPath
)

. (Join-Path $PSScriptRoot "M365LabHelpers.ps1")

if (-not $DataPath)   { $DataPath = Get-M365LabDataPath -FileName "onedrive-access-review.csv" }
if (-not $OutputPath) { $OutputPath = Get-M365DefaultOutputPath -FileName "onedrive-access-review-report.csv" }

Write-M365LabBanner -Title "OneDrive Access Review" -DataPath $DataPath

# --- Step 1: Import OneDrive review cohort ---
$users = Import-M365LabCsv -Path $DataPath -Label "OneDrive access review"
$today = Get-Date

Write-Host "Total users in review: $($users.Count)" -ForegroundColor Green

# --- Step 2: High external sharing ---
$highSharing = $users | Where-Object { [int]$_.ExternalSharingCount -ge $ExternalSharingThreshold }
Write-M365Table -Data ($highSharing | Select-Object User, Department, ExternalSharingCount, SharedFilesCount) `
    -Title "High External Sharing (>= $ExternalSharingThreshold links)"

# --- Step 3: Sensitive data flagged users ---
$sensitive = $users | Where-Object { $_.SensitiveDataFlag -eq 'Yes' }
Write-M365Table -Data ($sensitive | Select-Object User, Department, ExternalSharingCount, SensitiveDataFlag, LastReviewDate) `
    -Title "Users with SensitiveDataFlag = Yes"

# --- Step 4: Build access review report ---
$report = foreach ($user in $users) {
    $daysSinceReview = ($today - [datetime]$user.LastReviewDate).Days
    $flags = [System.Collections.Generic.List[string]]::new()
    $riskLevel = 'Low'

    if ([int]$user.ExternalSharingCount -ge $ExternalSharingThreshold) {
        $flags.Add('HighExternalSharing')
        $riskLevel = 'Medium'
    }
    if ($user.SensitiveDataFlag -eq 'Yes') {
        $flags.Add('SensitiveData')
        if ([int]$user.ExternalSharingCount -ge $ExternalSharingThreshold) { $riskLevel = 'High' }
        elseif ($riskLevel -eq 'Low') { $riskLevel = 'Medium' }
    }
    if ($daysSinceReview -gt $ReviewStaleDays) { $flags.Add('StaleReview') }
    if ($user.ReviewNeeded -eq 'Yes') { $flags.Add('ReviewNeeded') }
    if ([int]$user.ExternalSharingCount -ge 20) { $riskLevel = 'High' }

    $flagArray = @($flags | Select-Object -Unique)

    [PSCustomObject]@{
        User                 = $user.User
        Department           = $user.Department
        SharedFilesCount     = $user.SharedFilesCount
        ExternalSharingCount = $user.ExternalSharingCount
        SensitiveDataFlag    = $user.SensitiveDataFlag
        LastReviewDate       = $user.LastReviewDate
        DaysSinceReview      = $daysSinceReview
        RiskLevel            = if ($flagArray.Count -eq 0) { 'Low' } else { $riskLevel }
        Flags                = ($flagArray -join '; ')
        RecommendedAction    = Get-M365RemediationAction -Flags $flagArray -ResourceType 'OneDrive'
    }
}

# --- Step 5: Show users requiring priority review ---
$priority = $report | Where-Object { $_.RiskLevel -eq 'High' -or $_.RiskLevel -eq 'Medium' } | Sort-Object @{
    Expression = { switch ($_.RiskLevel) { 'High' {1} 'Medium' {2} default {3} } }
}
Write-M365Table -Data ($priority | Select-Object User, Department, RiskLevel, Flags, RecommendedAction) `
    -Title "Priority OneDrive Reviews"

# --- Step 6: Export report ---
Export-M365LabReport -Data $report -OutputPath $OutputPath

Write-Host ""
$highRisk = @($report | Where-Object { $_.RiskLevel -eq 'High' }).Count
$mediumRisk = @($report | Where-Object { $_.RiskLevel -eq 'Medium' }).Count
Write-Host "Summary: $highRisk High-risk and $mediumRisk Medium-risk users." -ForegroundColor Cyan
Write-M365RiskSummary -Report $report
