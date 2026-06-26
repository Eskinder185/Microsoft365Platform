<#
.SYNOPSIS
    Shared helper functions for M365 Platform Administration Lab scripts.

.DESCRIPTION
    Dot-source this file from inventory scripts in simulation mode.
    Keeps naming, owner validation, risk levels, and remediation text consistent.

.NOTES
    Lab only — in production use Microsoft Graph, SharePoint Admin Center,
    Teams Admin Center, and Power Platform Admin Center exports.
#>

# Owners that indicate orphaned or ungoverned resources in the lab CSV data
$script:M365InvalidOwners = @('Unknown', 'Inactive User', 'Unclear', '')

# Department prefixes allowed by docs/naming-conventions.md (includes FAC = Facilities)
$script:M365DeptPrefixPattern = '^(EXT-|PROJ-)?(FIN|HR|ENG|IT|MKT|SALES|OPS|LEGAL|FAC)-'

function Test-M365InvalidOwner {
    param([string]$Owner)
    return $Owner -in $script:M365InvalidOwners
}

function Test-M365NamingCompliance {
    param([string]$Name)

    if ([string]::IsNullOrWhiteSpace($Name)) { return $false }
    if ($Name -match '\s') { return $false }
    if ($Name -match '(?i)^test') { return $false }
    if ($Name -match "(?i)^[A-Z][a-z]+'s") { return $false }
    if ($Name -match '^(?i)(temp-site|SharedDocuments|Johns-Project)') { return $false }
    if ($Name -match $script:M365DeptPrefixPattern) { return $true }
    if ($Name -match '^(APP|FLOW)-(FIN|HR|ENG|IT|MKT|SALES|OPS|LEGAL|FAC)-') { return $true }
    return $false
}

function Get-M365RemediationAction {
    param(
        [string[]]$Flags,
        [string]$ResourceType = 'Resource'
    )

    if (-not $Flags -or $Flags.Count -eq 0) {
        return 'No action required'
    }

    $actions = [System.Collections.Generic.List[string]]::new()

    if ($Flags -contains 'MissingOwner') {
        $actions.Add('Assign primary owner within 10 business days')
    }
    if ($Flags -contains 'Inactive') {
        $actions.Add('Notify owner for lifecycle review')
    }
    if ($Flags -contains 'HighGuestCount') {
        $actions.Add('Validate guest justification; remove stale guests')
    }
    if ($Flags -contains 'ExternalSharingWithoutExtPrefix') {
        $actions.Add('Disable external sharing or apply EXT- prefix after security approval')
    }
    if ($Flags -match 'RiskyConnector') {
        $actions.Add('Route to Security Team for connector and DLP review')
    }
    if ($Flags -contains 'SecurityReviewRequired') {
        $actions.Add('Complete Power Platform security review before production use')
    }
    if ($Flags -contains 'NamingNonCompliant') {
        $actions.Add('Rename or merge workspace per naming standards')
    }
    if ($Flags -contains 'HighExternalSharing' -or $Flags -contains 'SensitiveData') {
        $actions.Add('Review OneDrive links; revoke or shorten external access')
    }
    if ($Flags -contains 'HighStorage') {
        $actions.Add('Review site storage; archive stale content')
    }

    if ($actions.Count -eq 0) {
        return 'Review and remediate per governance framework'
    }

    return ($actions | Select-Object -Unique) -join '; '
}

# Returns Low, Medium, or High for consistent governance reporting
function Get-M365RiskLevel {
    param(
        [string[]]$Flags,
        [string]$Owner = '',
        [int]$DaysInactive = 0,
        [int]$InactivityDays = 180
    )

    if (Test-M365InvalidOwner -Owner $Owner) { return 'High' }
    if ($Flags -match 'RiskyConnector' -and (Test-M365InvalidOwner -Owner $Owner)) { return 'High' }
    if ($Flags -contains 'ExternalSharingWithoutExtPrefix' -and (Test-M365InvalidOwner -Owner $Owner)) { return 'High' }
    if ($Flags -contains 'HighExternalSharing' -and $Flags -contains 'SensitiveData') { return 'High' }
    if ($Flags -contains 'HighGuestCount' -or $Flags -contains 'SecurityReviewRequired') { return 'High' }
    if ($DaysInactive -gt 365 -or $Flags -contains 'Inactive') { return 'Medium' }
    if ($Flags -contains 'HasGuests' -or $Flags -contains 'ReviewNeeded') { return 'Medium' }
    if ($Flags.Count -gt 0) { return 'Low' }
    return 'Low'
}

function Get-M365LabDataPath {
    param([string]$FileName)
    $repoRoot = Split-Path -Parent $PSScriptRoot
    Join-Path $repoRoot "data\$FileName"
}

function Get-M365DefaultOutputPath {
    param([string]$FileName)
    $repoRoot = Split-Path -Parent $PSScriptRoot
    Join-Path $repoRoot "reports\output\$FileName"
}

function Write-M365LabBanner {
    param(
        [string]$Title,
        [string]$DataPath
    )
    Write-Host ""
    Write-Host "=== $Title (Simulation Mode) ===" -ForegroundColor Cyan
    Write-Host "Data source : $DataPath" -ForegroundColor Gray
    Write-Host "Report folder: reports/output/" -ForegroundColor Gray
    Write-Host "Run date    : $(Get-Date -Format 'yyyy-MM-dd HH:mm')" -ForegroundColor Gray
    Write-Host ""
}

function Import-M365LabCsv {
    param(
        [string]$Path,
        [string]$Label = 'CSV',
        [switch]$AllowMissing
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        if ($AllowMissing) {
            Write-Host "WARNING: $Label not found (skipped): $Path" -ForegroundColor Yellow
            return @()
        }
        Write-Host "ERROR: $Label file not found." -ForegroundColor Red
        Write-Host "       Expected path: $Path" -ForegroundColor Red
        Write-Host "       Run scripts from the scripts/ folder or pass -DataPath." -ForegroundColor Yellow
        exit 1
    }

    try {
        return @(Import-Csv -LiteralPath $Path)
    }
    catch {
        Write-Host "ERROR: Could not read $Label file: $_" -ForegroundColor Red
        exit 1
    }
}

function Export-M365LabReport {
    param(
        [object[]]$Data,
        [string]$OutputPath
    )

    $outputDir = Split-Path -Path $OutputPath -Parent
    if (-not (Test-Path -Path $outputDir)) {
        New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
    }

    $Data | Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8
    Write-Host "Report saved: $OutputPath" -ForegroundColor Green
}

function Write-M365Table {
    param(
        [object]$Data,
        [string]$Title
    )

    Write-Host "--- $Title ---" -ForegroundColor Yellow
    $rows = @($Data)
    if ($rows.Count -eq 0) {
        Write-Host "  (none found)" -ForegroundColor Gray
    }
    else {
        $rows | Format-Table -AutoSize | Out-String -Width 200 | Write-Host
    }
}

function Write-M365RiskSummary {
    param(
        [object[]]$Report,
        [string]$RiskProperty = 'RiskLevel'
    )

    $high   = @($Report | Where-Object { $_.$RiskProperty -eq 'High' }).Count
    $medium = @($Report | Where-Object { $_.$RiskProperty -eq 'Medium' }).Count
    $low    = @($Report | Where-Object { $_.$RiskProperty -eq 'Low' }).Count
    Write-Host "Risk summary: High=$high  Medium=$medium  Low=$low" -ForegroundColor Cyan
}
