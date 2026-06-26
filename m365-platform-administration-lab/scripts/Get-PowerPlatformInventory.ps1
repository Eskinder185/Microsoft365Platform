<#
.SYNOPSIS
    Reviews Power Platform app and flow inventory from sample lab CSV data (simulation mode).

.DESCRIPTION
    Reads power-platform-apps-inventory.csv and flags:
      - Apps requiring security review
      - Risky connectors (SQL, HTTP, Azure, Twitter, custom)
      - Missing or inactive owners
      - Apps in Default environment
      - Inactive or under-review status

    PRODUCTION (requires Power Platform Administrator role):
      # Power Platform Admin Center > Resources > Power Apps > Export
      # Power Platform Admin Center > Data policies (DLP)
      # Power Platform Admin Center > Environments

      # Legacy Power Apps admin module (where still supported):
      # Get-AdminPowerApp

.EXAMPLE
    .\Get-PowerPlatformInventory.ps1
#>

[CmdletBinding()]
param(
    [string]$DataPath,
    [string[]]$RiskyConnectors = @('SQL', 'HTTP', 'Azure', 'Twitter', 'Custom'),
    [string]$OutputPath
)

. (Join-Path $PSScriptRoot "M365LabHelpers.ps1")

if (-not $DataPath)   { $DataPath = Get-M365LabDataPath -FileName "power-platform-apps-inventory.csv" }
if (-not $OutputPath) { $OutputPath = Get-M365DefaultOutputPath -FileName "power-platform-governance-report.csv" }

Write-M365LabBanner -Title "Power Platform Inventory Review" -DataPath $DataPath

# --- Step 1: Import Power Platform inventory ---
$apps = Import-M365LabCsv -Path $DataPath -Label "Power Platform inventory"

Write-Host "Total apps/flows in inventory: $($apps.Count)" -ForegroundColor Green

# --- Step 2: Security review queue ---
$securityQueue = $apps | Where-Object { $_.SecurityReviewRequired -eq 'Yes' }
Write-M365Table -Data ($securityQueue | Select-Object AppName, Owner, ConnectorUsed, Status) `
    -Title "Apps/Flows Requiring Security Review"

# --- Step 3: Risky connectors ---
$riskyApps = $apps | Where-Object {
    $c = $_.ConnectorUsed
    foreach ($risk in $RiskyConnectors) {
        if ($c -match $risk) { return $true }
    }
    return $false
}
Write-M365Table -Data ($riskyApps | Select-Object AppName, Owner, ConnectorUsed, Environment) `
    -Title "Apps/Flows with Risky Connectors"

# --- Step 4: Ownership issues ---
$ownerIssues = $apps | Where-Object { Test-M365InvalidOwner -Owner $_.Owner }
Write-M365Table -Data ($ownerIssues | Select-Object AppName, Owner, Status, LastModifiedDate) `
    -Title "Missing or Inactive Owners"

# --- Step 5: Build governance report ---
$report = foreach ($app in $apps) {
    $flags = [System.Collections.Generic.List[string]]::new()
    $riskLevel = 'Low'

    if ($app.SecurityReviewRequired -eq 'Yes') { $flags.Add('SecurityReviewRequired') }
    if (Test-M365InvalidOwner -Owner $app.Owner) { $flags.Add('MissingOwner') }
    if ($app.Environment -eq 'Default') { $flags.Add('DefaultEnvironment') }
    if ($app.Status -eq 'Under Review') { $flags.Add('UnderReview') }
    if ($app.Status -eq 'Inactive') { $flags.Add('Inactive') }
    if (-not (Test-M365NamingCompliance -Name $app.AppName)) { $flags.Add('NamingNonCompliant') }

    foreach ($risk in $RiskyConnectors) {
        if ($app.ConnectorUsed -match $risk) {
            $flags.Add("RiskyConnector:$risk")
            $riskLevel = 'High'
        }
    }

    if ($app.SecurityReviewRequired -eq 'Yes' -and $riskLevel -ne 'High') { $riskLevel = 'Medium' }
    if ($flags -contains 'MissingOwner') { $riskLevel = 'High' }
    if ($flags -contains 'Inactive' -and $riskLevel -eq 'Low') { $riskLevel = 'Medium' }

    $flagArray = @($flags | Select-Object -Unique)

    [PSCustomObject]@{
        AppName                = $app.AppName
        Owner                  = $app.Owner
        Department             = $app.Department
        Environment            = $app.Environment
        ConnectorUsed          = $app.ConnectorUsed
        BusinessPurpose        = $app.BusinessPurpose
        LastModifiedDate       = $app.LastModifiedDate
        SecurityReviewRequired = $app.SecurityReviewRequired
        Status                 = $app.Status
        RiskLevel              = if ($flagArray.Count -eq 0) { 'Low' } else { $riskLevel }
        Flags                  = ($flagArray -join '; ')
        RecommendedAction      = Get-M365RemediationAction -Flags $flagArray -ResourceType 'Power App'
    }
}

# --- Step 6: Show high-risk apps ---
$highRisk = $report | Where-Object { $_.RiskLevel -eq 'High' } | Sort-Object AppName
Write-M365Table -Data ($highRisk | Select-Object AppName, Owner, RiskLevel, Flags, RecommendedAction) `
    -Title "High-Risk Power Platform Solutions"

# --- Step 7: Export report ---
Export-M365LabReport -Data $report -OutputPath $OutputPath

Write-Host ""
$highCount = @($highRisk).Count
$reviewPending = @($apps | Where-Object { $_.SecurityReviewRequired -eq 'Yes' }).Count
Write-Host "Summary: $highCount High-risk solution(s); $reviewPending require security review." -ForegroundColor Cyan
Write-M365RiskSummary -Report $report
