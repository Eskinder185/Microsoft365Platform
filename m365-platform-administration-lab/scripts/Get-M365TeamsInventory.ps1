<#
.SYNOPSIS
    Reviews Microsoft Teams inventory from sample lab CSV data (simulation mode).

.DESCRIPTION
    Reads teams-inventory.csv and flags governance risks:
      - Inactive Teams (no activity beyond threshold)
      - Missing or unclear owners
      - High guest counts
      - Non-compliant naming
      - Resources marked ReviewNeeded

    PRODUCTION (requires admin roles — do not run without authorization):
      # Microsoft Graph — Teams and group inventory
      # Connect-MgGraph -Scopes "Group.Read.All","User.Read.All","Reports.Read.All"
      # Get-MgGroup -Filter "resourceProvisioningOptions/Any(x:x eq 'Team')" -All

      # Microsoft Teams PowerShell
      # Connect-MicrosoftTeams
      # Get-Team | Select-Object DisplayName, GroupId, Visibility

      # Teams usage activity (last message/meeting dates)
      # GET https://graph.microsoft.com/v1.0/reports/getTeamsUserActivityDetail(period='D30')

.EXAMPLE
    .\Get-M365TeamsInventory.ps1
    .\Get-M365TeamsInventory.ps1 -InactivityDays 90
#>

[CmdletBinding()]
param(
    [string]$DataPath,
    [int]$InactivityDays = 180,
    [string]$OutputPath
)

. (Join-Path $PSScriptRoot "M365LabHelpers.ps1")

if (-not $DataPath)   { $DataPath = Get-M365LabDataPath -FileName "teams-inventory.csv" }
if (-not $OutputPath) { $OutputPath = Get-M365DefaultOutputPath -FileName "teams-governance-review.csv" }

Write-M365LabBanner -Title "Microsoft Teams Inventory Review" -DataPath $DataPath

# --- Step 1: Import sample Teams inventory CSV ---
$teams = Import-M365LabCsv -Path $DataPath -Label "Teams inventory"
$today = Get-Date

Write-Host "Total Teams in inventory: $($teams.Count)" -ForegroundColor Green

# --- Step 2: Display full inventory ---
Write-M365Table -Data $teams -Title "All Teams"

# --- Step 3: Flag inactive Teams (no activity beyond threshold) ---
$inactiveTeams = $teams | Where-Object {
    $lastActivity = [datetime]$_.LastActivityDate
    ($today - $lastActivity).Days -gt $InactivityDays
}
Write-M365Table -Data $inactiveTeams -Title "Inactive Teams (>$InactivityDays days since LastActivityDate)"

# --- Step 4: Flag owner and guest risks ---
$ownerGuestRisks = $teams | Where-Object {
    (Test-M365InvalidOwner -Owner $_.Owner) -or ([int]$_.GuestUsers -gt 5)
}
Write-M365Table -Data ($ownerGuestRisks | Select-Object TeamName, Owner, GuestUsers, Status, ReviewNeeded) `
    -Title "Missing/Unclear Owner or Guest Count > 5"

# --- Step 5: Build governance report with flags and risk levels ---
$report = foreach ($team in $teams) {
    $lastActivity = [datetime]$team.LastActivityDate
    $daysSince = ($today - $lastActivity).Days
    $flags = [System.Collections.Generic.List[string]]::new()

    if ($daysSince -gt $InactivityDays) { $flags.Add('Inactive') }
    if (Test-M365InvalidOwner -Owner $team.Owner) { $flags.Add('MissingOwner') }
    if ([int]$team.GuestUsers -gt 0) { $flags.Add('HasGuests') }
    if ([int]$team.GuestUsers -gt 5) { $flags.Add('HighGuestCount') }
    if ($team.ReviewNeeded -eq 'Yes') { $flags.Add('ReviewNeeded') }
    if (-not (Test-M365NamingCompliance -Name $team.TeamName)) { $flags.Add('NamingNonCompliant') }

    $flagArray = @($flags | Select-Object -Unique)
    $risk = Get-M365RiskLevel -Flags $flagArray -Owner $team.Owner -DaysInactive $daysSince -InactivityDays $InactivityDays

    [PSCustomObject]@{
        TeamName          = $team.TeamName
        Owner             = $team.Owner
        Department        = $team.Department
        LastActivityDate  = $team.LastActivityDate
        DaysSinceActivity = $daysSince
        MemberCount       = $team.MemberCount
        GuestUsers        = $team.GuestUsers
        Status            = $team.Status
        RiskLevel         = if ($flagArray.Count -eq 0) { 'Low' } else { $risk }
        Flags             = ($flagArray -join '; ')
        RecommendedAction = Get-M365RemediationAction -Flags $flagArray -ResourceType 'Team'
    }
}

# --- Step 6: Show flagged Teams sorted by risk ---
$flagged = $report | Where-Object { $_.Flags } | Sort-Object @{
    Expression = { switch ($_.RiskLevel) { 'High' {1} 'Medium' {2} default {3} } }
}
Write-M365Table -Data ($flagged | Select-Object TeamName, RiskLevel, Flags, RecommendedAction) `
    -Title "Flagged Teams (by risk)"

# --- Step 7: Export report to reports/output/ ---
Export-M365LabReport -Data $report -OutputPath $OutputPath

# --- Step 8: Summary ---
$flaggedCount = @($flagged).Count
$inactiveCount = @($report | Where-Object { $_.Flags -match 'Inactive' }).Count
Write-Host ""
Write-Host "Summary: $flaggedCount of $($teams.Count) Teams flagged ($inactiveCount inactive)." -ForegroundColor Cyan
Write-M365RiskSummary -Report $report
