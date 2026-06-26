<#
.SYNOPSIS
    Finds inactive and high-risk Microsoft 365 resources across lab CSV inventories.

.DESCRIPTION
    Consolidates Teams, SharePoint, Power Platform, and OneDrive data into one
    remediation report sorted by risk level (High, Medium, Low).

    PRODUCTION would combine:
      - Microsoft Graph Teams activity reports
      - SharePoint site usage / Get-PnPTenantSite
      - Power Platform Admin Center app inventory
      - SharePoint sharing reports for OneDrive
      - Entra ID account status for owner validation

.EXAMPLE
    .\Find-InactiveResources.ps1
    .\Find-InactiveResources.ps1 -InactivityDays 90
#>

[CmdletBinding()]
param(
    [string]$TeamsDataPath,
    [string]$SharePointDataPath,
    [string]$PowerPlatformDataPath,
    [string]$OneDriveDataPath,
    [int]$InactivityDays = 180,
    [string]$OutputPath
)

. (Join-Path $PSScriptRoot "M365LabHelpers.ps1")

# Resolve paths after helpers load (uses $PSScriptRoot from this script)
if (-not $TeamsDataPath)         { $TeamsDataPath = Get-M365LabDataPath -FileName "teams-inventory.csv" }
if (-not $SharePointDataPath)    { $SharePointDataPath = Get-M365LabDataPath -FileName "sharepoint-sites-inventory.csv" }
if (-not $PowerPlatformDataPath) { $PowerPlatformDataPath = Get-M365LabDataPath -FileName "power-platform-apps-inventory.csv" }
if (-not $OneDriveDataPath)      { $OneDriveDataPath = Get-M365LabDataPath -FileName "onedrive-access-review.csv" }
if (-not $OutputPath)            { $OutputPath = Get-M365DefaultOutputPath -FileName "inactive-resources-consolidated.csv" }

Write-M365LabBanner -Title "Consolidated Inactive and High-Risk Resources" -DataPath "data/*.csv"
Write-Host "Inactivity threshold: $InactivityDays days" -ForegroundColor Gray
Write-Host ""

$today = Get-Date
$consolidated = [System.Collections.Generic.List[PSCustomObject]]::new()

function Test-M365CriticalOwner {
    param([string]$Owner)
    return $Owner -in @('Unknown', 'Inactive User')
}

function Test-M365UnclearOwner {
    param([string]$Owner)
    return $Owner -eq 'Unclear'
}

# Returns Low, Medium, or High aligned with data/inactive-resources-report.csv
function Get-ConsolidatedRiskLevel {
    param(
        [string]$Owner,
        [int]$DaysInactive,
        [bool]$ExternalSharing = $false,
        [bool]$RiskyConnector = $false,
        [bool]$SensitiveOneDrive = $false,
        [int]$ExternalShareCount = 0,
        [int]$GuestCount = 0
    )

    if (Test-M365CriticalOwner -Owner $Owner) { return 'High' }
    if ($SensitiveOneDrive -and $ExternalShareCount -ge 10) { return 'High' }
    if ((Test-M365UnclearOwner -Owner $Owner) -and $ExternalSharing) { return 'High' }
    if ($RiskyConnector -and (Test-M365CriticalOwner -Owner $Owner)) { return 'High' }

    if ($DaysInactive -gt $InactivityDays) { return 'Medium' }
    if (Test-M365UnclearOwner -Owner $Owner) { return 'Medium' }
    if ($RiskyConnector) { return 'Medium' }
    if ($SensitiveOneDrive -and $ExternalShareCount -ge 5) { return 'Medium' }
    if ($GuestCount -ge 5) { return 'Medium' }

    return 'Low'
}

# --- Step 1: Teams ---
$teams = Import-M365LabCsv -Path $TeamsDataPath -Label "Teams inventory" -AllowMissing
foreach ($team in $teams) {
    $daysInactive = ($today - [datetime]$team.LastActivityDate).Days
    $guestCount = [int]$team.GuestUsers
    $needsReview = $team.ReviewNeeded -eq 'Yes'
    $namingBad = -not (Test-M365NamingCompliance -Name $team.TeamName)
    $ownerCritical = Test-M365CriticalOwner -Owner $team.Owner
    $ownerUnclear = Test-M365UnclearOwner -Owner $team.Owner

    $include = $ownerCritical -or $ownerUnclear -or $daysInactive -gt $InactivityDays `
        -or ($needsReview -and ($namingBad -or $guestCount -ge 5))

    if ($include) {
        $risk = Get-ConsolidatedRiskLevel -Owner $team.Owner -DaysInactive $daysInactive `
            -GuestCount $guestCount

        $action = if ($ownerCritical) {
            'Assign owner or delete; review guest access'
        } elseif ($ownerUnclear) {
            'Assign owner; review guest users'
        } elseif ($namingBad -and $daysInactive -lt $InactivityDays) {
            'Merge or rename per naming standards'
        } elseif ($daysInactive -gt 365) {
            'Archive or delete after owner confirmation'
        } elseif ($guestCount -ge 5) {
            'Validate guest justification; complete review'
        } else {
            'Notify owner for lifecycle review'
        }

        $consolidated.Add([PSCustomObject]@{
            ResourceName      = $team.TeamName
            ResourceType      = 'Team'
            Owner             = $team.Owner
            Department        = $team.Department
            LastActivityDate  = $team.LastActivityDate
            DaysInactive      = $daysInactive
            RiskLevel         = $risk
            RecommendedAction = $action
        })
    }
}
Write-Host "Teams processed: $($teams.Count)" -ForegroundColor Gray

# --- Step 2: SharePoint ---
$sites = Import-M365LabCsv -Path $SharePointDataPath -Label "SharePoint inventory" -AllowMissing
foreach ($site in $sites) {
    $daysInactive = ($today - [datetime]$site.LastModifiedDate).Days
    $extSharing = ($site.ExternalSharingEnabled -eq 'Yes')
    $ownerCritical = Test-M365CriticalOwner -Owner $site.Owner
    $ownerUnclear = Test-M365UnclearOwner -Owner $site.Owner
    $needsReview = $site.ReviewNeeded -eq 'Yes'

    $include = $ownerCritical -or $ownerUnclear -or $daysInactive -gt $InactivityDays -or ($needsReview -and $extSharing)

    if ($include) {
        $risk = Get-ConsolidatedRiskLevel -Owner $site.Owner -DaysInactive $daysInactive `
            -ExternalSharing $extSharing

        $action = if ($extSharing -and ($ownerCritical -or $ownerUnclear)) {
            'Restrict external sharing; assign owner immediately'
        } elseif ($daysInactive -gt 365) {
            'Compliance review; archive or delete'
        } elseif ($ownerUnclear) {
            'Assign owner; archive or delete'
        } else {
            'Owner lifecycle review'
        }

        $consolidated.Add([PSCustomObject]@{
            ResourceName      = $site.SiteName
            ResourceType      = 'SharePoint Site'
            Owner             = $site.Owner
            Department        = $site.Department
            LastActivityDate  = $site.LastModifiedDate
            DaysInactive      = $daysInactive
            RiskLevel         = $risk
            RecommendedAction = $action
        })
    }
}
Write-Host "SharePoint sites processed: $($sites.Count)" -ForegroundColor Gray

# --- Step 3: Power Platform ---
$apps = Import-M365LabCsv -Path $PowerPlatformDataPath -Label "Power Platform inventory" -AllowMissing
foreach ($app in $apps) {
    $daysInactive = ($today - [datetime]$app.LastModifiedDate).Days
    $riskyConnector = $app.ConnectorUsed -match 'HTTP|SQL|Twitter|Azure'
    $ownerCritical = Test-M365CriticalOwner -Owner $app.Owner
    $needsReview = $app.SecurityReviewRequired -eq 'Yes'

    $include = $ownerCritical -or $daysInactive -gt $InactivityDays `
        -or $app.Status -eq 'Inactive' -or ($needsReview -and $riskyConnector)

    if ($include) {
        $risk = Get-ConsolidatedRiskLevel -Owner $app.Owner -DaysInactive $daysInactive `
            -RiskyConnector $riskyConnector

        $action = if ($ownerCritical -and $riskyConnector) {
            'Disable immediately; Security Team review required'
        } elseif ($riskyConnector) {
            'Complete security review for connectors'
        } elseif ($app.Status -eq 'Inactive') {
            'Decommission or re-validate business need'
        } else {
            'Owner confirmation for continued use'
        }

        $consolidated.Add([PSCustomObject]@{
            ResourceName      = $app.AppName
            ResourceType      = 'Power App'
            Owner             = $app.Owner
            Department        = $app.Department
            LastActivityDate  = $app.LastModifiedDate
            DaysInactive      = $daysInactive
            RiskLevel         = $risk
            RecommendedAction = $action
        })
    }
}
Write-Host "Power Platform solutions processed: $($apps.Count)" -ForegroundColor Gray

# --- Step 4: OneDrive sharing and access reviews ---
$users = Import-M365LabCsv -Path $OneDriveDataPath -Label "OneDrive access review" -AllowMissing
foreach ($user in $users) {
    $daysSinceReview = ($today - [datetime]$user.LastReviewDate).Days
    $extCount = [int]$user.ExternalSharingCount
    $sensitive = ($user.SensitiveDataFlag -eq 'Yes')
    $needsReview = $user.ReviewNeeded -eq 'Yes'

    $include = $needsReview -and ($sensitive -or $extCount -ge 5 -or $daysSinceReview -gt 120)

    if ($include) {
        $risk = Get-ConsolidatedRiskLevel -Owner $user.User -DaysInactive $daysSinceReview `
            -SensitiveOneDrive $sensitive -ExternalShareCount $extCount

        $action = if ($sensitive -and $extCount -ge 10) {
            'Reduce external shares; sensitive data review'
        } elseif ($extCount -ge 10) {
            'Finance user; review external sharing links'
        } elseif ($extCount -ge 5) {
            'Include in quarterly access review; reduce external shares'
        } else {
            'OneDrive sharing review; reduce external links'
        }

        $consolidated.Add([PSCustomObject]@{
            ResourceName      = $user.User
            ResourceType      = 'OneDrive User'
            Owner             = $user.User
            Department        = $user.Department
            LastActivityDate  = $user.LastReviewDate
            DaysInactive      = $daysSinceReview
            RiskLevel         = $risk
            RecommendedAction = $action
        })
    }
}
Write-Host "OneDrive users processed: $($users.Count)" -ForegroundColor Gray

# --- Step 5: Sort, display, export ---
$sorted = @($consolidated | Sort-Object @{
    Expression = { switch ($_.RiskLevel) { 'High' {1} 'Medium' {2} default {3} } }
}, @{ Expression = 'DaysInactive'; Descending = $true })

Write-M365Table -Data ($sorted | Select-Object ResourceName, ResourceType, Owner, DaysInactive, RiskLevel, RecommendedAction) `
    -Title "Consolidated Findings (by risk)"

Export-M365LabReport -Data $sorted -OutputPath $OutputPath

Write-Host ""
Write-Host "Summary: $($sorted.Count) resource(s) identified for remediation." -ForegroundColor Cyan
Write-M365RiskSummary -Report $sorted
