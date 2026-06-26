<#
.SYNOPSIS
    Reviews SharePoint Online site inventory from sample lab CSV data (simulation mode).

.DESCRIPTION
    Reads sharepoint-sites-inventory.csv and flags:
      - Missing or unclear site owners
      - External sharing enabled (especially without EXT- prefix)
      - Inactive sites (no modification beyond threshold)
      - High storage usage

    PRODUCTION (requires SharePoint Administrator role):
      # SharePoint Online PowerShell / PnP.PowerShell
      # Connect-PnPOnline -Url "https://contoso-admin.sharepoint.com" -Interactive
      # Get-PnPTenantSite | Select Title, Url, Owner, StorageUsageCurrent,
      #   SharingCapability, LastContentModifiedDate

      # SharePoint Admin Center > Active sites > Export

.EXAMPLE
    .\Get-SharePointSitesInventory.ps1
    .\Get-SharePointSitesInventory.ps1 -InactivityDays 90
#>

[CmdletBinding()]
param(
    [string]$DataPath,
    [int]$InactivityDays = 180,
    [string]$OutputPath
)

. (Join-Path $PSScriptRoot "M365LabHelpers.ps1")

if (-not $DataPath)   { $DataPath = Get-M365LabDataPath -FileName "sharepoint-sites-inventory.csv" }
if (-not $OutputPath) { $OutputPath = Get-M365DefaultOutputPath -FileName "sharepoint-governance-review.csv" }

Write-M365LabBanner -Title "SharePoint Online Site Inventory Review" -DataPath $DataPath

# --- Step 1: Import SharePoint site inventory ---
$sites = Import-M365LabCsv -Path $DataPath -Label "SharePoint sites inventory"
$today = Get-Date

Write-Host "Total sites in inventory: $($sites.Count)" -ForegroundColor Green

# --- Step 2: Display site ownership summary ---
Write-M365Table -Data ($sites | Select-Object SiteName, Owner, Department, Status) -Title "Site Ownership"

# --- Step 3: External sharing review ---
$externalSites = $sites | Where-Object { $_.ExternalSharingEnabled -eq 'Yes' }
Write-M365Table -Data ($externalSites | Select-Object SiteName, Owner, ExternalSharingEnabled, Status) `
    -Title "Sites with External Sharing Enabled"

# --- Step 4: Inactive sites ---
$inactiveSites = $sites | Where-Object {
    ($today - [datetime]$_.LastModifiedDate).Days -gt $InactivityDays
}
Write-M365Table -Data ($inactiveSites | Select-Object SiteName, Owner, LastModifiedDate, StorageUsedGB) `
    -Title "Inactive Sites (>$InactivityDays days since LastModifiedDate)"

# --- Step 5: Build governance report ---
$report = foreach ($site in $sites) {
    $daysSince = ($today - [datetime]$site.LastModifiedDate).Days
    $flags = [System.Collections.Generic.List[string]]::new()

    if ($daysSince -gt $InactivityDays) { $flags.Add('Inactive') }
    if ($site.ExternalSharingEnabled -eq 'Yes') { $flags.Add('ExternalSharing') }
    if ($site.ExternalSharingEnabled -eq 'Yes' -and $site.SiteName -notmatch '^EXT-') {
        $flags.Add('ExternalSharingWithoutExtPrefix')
    }
    if (Test-M365InvalidOwner -Owner $site.Owner) { $flags.Add('MissingOwner') }
    if ($site.ReviewNeeded -eq 'Yes') { $flags.Add('ReviewNeeded') }
    if ([double]$site.StorageUsedGB -gt 20) { $flags.Add('HighStorage') }
    if (-not (Test-M365NamingCompliance -Name $site.SiteName)) { $flags.Add('NamingNonCompliant') }

    $flagArray = @($flags | Select-Object -Unique)
    $risk = Get-M365RiskLevel -Flags $flagArray -Owner $site.Owner -DaysInactive $daysSince -InactivityDays $InactivityDays
    if ($flagArray -contains 'ExternalSharingWithoutExtPrefix' -and (Test-M365InvalidOwner -Owner $site.Owner)) {
        $risk = 'High'
    }

    [PSCustomObject]@{
        SiteName              = $site.SiteName
        URL                   = $site.URL
        Owner                 = $site.Owner
        Department            = $site.Department
        LastModifiedDate      = $site.LastModifiedDate
        DaysSinceModification = $daysSince
        StorageUsedGB         = $site.StorageUsedGB
        ExternalSharing       = $site.ExternalSharingEnabled
        Status                = $site.Status
        RiskLevel             = if ($flagArray.Count -eq 0) { 'Low' } else { $risk }
        Flags                 = ($flagArray -join '; ')
        RecommendedAction     = Get-M365RemediationAction -Flags $flagArray -ResourceType 'SharePoint Site'
    }
}

# --- Step 6: Show highest-risk sites ---
$flagged = $report | Where-Object { $_.Flags } | Sort-Object @{
    Expression = { switch ($_.RiskLevel) { 'High' {1} 'Medium' {2} default {3} } }
}
Write-M365Table -Data ($flagged | Select-Object SiteName, RiskLevel, Flags, RecommendedAction) `
    -Title "Flagged Sites (by risk)"

# --- Step 7: Export report ---
Export-M365LabReport -Data $report -OutputPath $OutputPath

Write-Host ""
Write-Host "Summary: $($flagged.Count) of $($sites.Count) sites flagged." -ForegroundColor Cyan
$extExceptions = @($report | Where-Object { $_.Flags -match 'ExternalSharingWithoutExtPrefix' }).Count
Write-Host "External sharing without EXT- prefix: $extExceptions site(s)." -ForegroundColor Cyan
Write-M365RiskSummary -Report $report
