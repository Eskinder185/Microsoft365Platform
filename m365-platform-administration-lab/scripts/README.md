# PowerShell Scripts — Microsoft 365 Platform Administration Lab

Simulation-mode scripts that read sample CSV inventories from `../data/` and export governance reports to `../reports/output/`. They demonstrate the **review logic** platform administrators use with Microsoft Teams, SharePoint Online, OneDrive, and Power Platform—without requiring a live tenant.

---

## Requirements

| Requirement | Detail |
|-------------|--------|
| **OS** | Windows, macOS, or Linux with PowerShell |
| **PowerShell** | 5.1 or later (Windows PowerShell or PowerShell 7+) |
| **Permissions** | Read access to `../data/*.csv`; write access to `../reports/output/` |
| **Execution policy** | Lab only: `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` |
| **Modules** | None required for simulation mode |

### Production modules (reference only — not used in lab)

| Workload | Module / API |
|----------|----------------|
| Teams / Entra groups | `Microsoft.Graph` |
| Teams policies | `MicrosoftTeams` |
| SharePoint Online | `PnP.PowerShell` or SharePoint Online Management Shell |
| OneDrive sharing | SharePoint Admin Center reports, Microsoft Graph reports |
| Power Platform | Power Platform Admin Center exports |

---

## Quick Start

```powershell
cd m365-platform-administration-lab\scripts
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

.\Get-M365TeamsInventory.ps1
.\Get-SharePointSitesInventory.ps1
.\Get-OneDriveAccessReview.ps1
.\Get-PowerPlatformInventory.ps1
.\Find-InactiveResources.ps1
```

Reports are saved to `../reports/output/`.

---

## Scripts Overview

| Script | Input CSV | Output report |
|--------|-----------|---------------|
| `M365LabHelpers.ps1` | *(dot-sourced)* | Shared naming, risk, import/export helpers |
| `Get-M365TeamsInventory.ps1` | `teams-inventory.csv` | `reports/output/teams-governance-review.csv` |
| `Get-SharePointSitesInventory.ps1` | `sharepoint-sites-inventory.csv` | `reports/output/sharepoint-governance-review.csv` |
| `Get-OneDriveAccessReview.ps1` | `onedrive-access-review.csv` | `reports/output/onedrive-access-review-report.csv` |
| `Get-PowerPlatformInventory.ps1` | `power-platform-apps-inventory.csv` | `reports/output/power-platform-governance-report.csv` |
| `Find-InactiveResources.ps1` | All four inventories | `reports/output/inactive-resources-consolidated.csv` |

---

## Get-M365TeamsInventory.ps1

### What it does

- Lists all Teams from `teams-inventory.csv`
- Flags **inactive** Teams (default: >180 days since `LastActivityDate`)
- Flags **missing/unclear owners** (`Unknown`, `Inactive User`, `Unclear`)
- Flags **high guest counts** (>5 `GuestUsers`)
- Flags **naming violations** (spaces, personal names, non-standard prefixes)
- Assigns **RiskLevel**: Low, Medium, or High
- Exports full report with `Flags` and `RecommendedAction`

### Example commands

```powershell
.\Get-M365TeamsInventory.ps1
.\Get-M365TeamsInventory.ps1 -InactivityDays 90
.\Get-M365TeamsInventory.ps1 -DataPath "..\data\teams-inventory.csv"
```

### Example terminal output

```
=== Microsoft Teams Inventory Review (Simulation Mode) ===
Total Teams in inventory: 20
--- Inactive Teams (>180 days since LastActivityDate) ---
  MKT-Campaign-Summer2024, John's Team, test team 123 ...
--- Missing/Unclear Owner or Guest Count > 5 ---
  EXT-SALES-PartnerPortal-2025 (12 guests), test team 123 (Unknown owner) ...
Summary: 14 of 20 Teams flagged (6 inactive).
Risk summary: High=4  Medium=7  Low=3
```

### Lab examples flagged

| Team | Why |
|------|-----|
| `test team 123` | Unknown owner; non-compliant name; inactive |
| `EXT-SALES-PartnerPortal-2025` | 12 guests |
| `FIN-Budget-Team` | Duplicate of `FIN-BudgetPlanning-2025` |
| `Team Sales Updates` | Unclear owner; inactive |

---

## Get-SharePointSitesInventory.ps1

### What it does

- Reviews SharePoint site **ownership**
- Flags **external sharing** (`ExternalSharingEnabled = Yes`)
- Flags sharing **without EXT- prefix** on site name
- Finds **inactive sites** by `LastModifiedDate`
- Flags **high storage** (>20 GB)
- Exports `sharepoint-governance-review.csv`

### Example commands

```powershell
.\Get-SharePointSitesInventory.ps1
.\Get-SharePointSitesInventory.ps1 -InactivityDays 365
```

### Example findings

| Site | Risk |
|------|------|
| `temp-site` | Unknown owner + external sharing → **High** |
| `SharedDocuments-Old` | Unknown owner; 45.6 GB; inactive |
| `old-facilities` | Unclear owner; external sharing; Facilities dept |
| `SALES-ContosoDeal-2024` | External sharing without EXT- prefix |

---

## Get-OneDriveAccessReview.ps1

### What it does

- Reviews OneDrive **sharing posture** per user
- Flags **high external sharing** (default: ≥10 `ExternalSharingCount`)
- Combines **SensitiveDataFlag** with sharing for risk scoring
- Flags **stale reviews** and `ReviewNeeded = Yes`
- Exports `onedrive-access-review-report.csv`

### Example commands

```powershell
.\Get-OneDriveAccessReview.ps1
.\Get-OneDriveAccessReview.ps1 -ExternalSharingThreshold 5
.\Get-OneDriveAccessReview.ps1 -ReviewStaleDays 60
```

### Example findings

| User | Department | Risk | Why |
|------|------------|------|-----|
| Dana Kim | Sales | High | 22 external shares + sensitive data |
| Drew Martinez | Finance | High | 15 external shares + sensitive data |
| Taylor Brooks | Sales | High | 18 external shares + sensitive data |
| Renee Park | Facilities | Low | No external shares; compliant |
| Logan Price | Facilities | Low/Medium | 9 external shares; review due |

---

## Get-PowerPlatformInventory.ps1

### What it does

- Inventories Power Apps and flows from `power-platform-apps-inventory.csv`
- Flags `SecurityReviewRequired = Yes`
- Detects **risky connectors**: SQL, HTTP, Azure, Twitter
- Flags **orphaned owners** and **Default environment** usage
- Exports `power-platform-governance-report.csv`

### Example commands

```powershell
.\Get-PowerPlatformInventory.ps1
.\Get-PowerPlatformInventory.ps1 -RiskyConnectors @('SQL','HTTP')
```

### Example findings

| App / Flow | Risk | Why |
|------------|------|-----|
| `APP-UNKNOWN-LegacyTool` | High | Unknown owner; HTTP; Default env |
| `APP-IT-PasswordResetPortal` | High | Inactive owner; HTTP |
| `APP-FIN-BudgetDashboard` | High | SQL Server connector |
| `APP-MKT-SocialScheduler` | Medium | Twitter DLP violation; inactive |
| `APP-FAC-WorkOrderTracker` | Low | Compliant Facilities app |
| `FLOW-IT-TeamsRequest-Provision` | Medium | Security review required; Graph connector |

---

## Find-InactiveResources.ps1

### What it does

- Merges Teams, SharePoint, Power Platform, and OneDrive inventories
- Calculates **DaysInactive** from activity/review dates
- Assigns **RiskLevel** (Low, Medium, High)
- Sorts findings High → Medium → Low
- Exports `inactive-resources-consolidated.csv`

### Example commands

```powershell
.\Find-InactiveResources.ps1
.\Find-InactiveResources.ps1 -InactivityDays 90
```

### Example output summary

```
Teams processed: 20
SharePoint sites processed: 20
Power Platform solutions processed: 20
Summary: 22 resource(s) identified for remediation.
Risk summary: High=9  Medium=10  Low=3
```

---

## Understanding Report Columns

### Common flag values

| Flag | Meaning |
|------|---------|
| `Inactive` | No activity beyond inactivity threshold |
| `MissingOwner` | Owner is Unknown, Inactive User, or Unclear |
| `HighGuestCount` | More than 5 guest users on a Team |
| `NamingNonCompliant` | Does not match naming standards |
| `ExternalSharingWithoutExtPrefix` | Sharing on without EXT- site prefix |
| `HighExternalSharing` | OneDrive external links above threshold |
| `SensitiveData` | User flagged for sensitive content review |
| `RiskyConnector:HTTP` | Power Platform connector needs security review |
| `SecurityReviewRequired` | App marked for security review in inventory |

### RiskLevel values

| Level | Typical triggers |
|-------|------------------|
| **High** | Orphaned owner + sharing; sensitive OneDrive + many external links; SQL/HTTP apps with bad ownership |
| **Medium** | Inactive but owned; security review pending; moderate guest counts |
| **Low** | Minor flags only; compliant Facilities/IT resources with small issues |

### RecommendedAction

Human-readable remediation text generated by `M365LabHelpers.ps1`—use as ticket description starters.

---

## Error Handling

| Situation | Script behavior |
|-----------|-----------------|
| CSV file missing | Red error message with expected path; exits code 1 |
| CSV unreadable | Catch block shows parse error; exits code 1 |
| Optional file missing in `Find-InactiveResources.ps1` | Yellow warning; continues with remaining files |
| Output folder missing | Creates `reports/output/` automatically |

---

## How This Relates to Microsoft 365 Platform Administration

| Admin responsibility | Lab script |
|---------------------|------------|
| Teams sprawl / lifecycle | `Get-M365TeamsInventory.ps1` |
| SharePoint ownership & sharing | `Get-SharePointSitesInventory.ps1` |
| OneDrive oversharing / compliance | `Get-OneDriveAccessReview.ps1` |
| Power Platform / Power Automate governance | `Get-PowerPlatformInventory.ps1` |
| Quarterly governance review | `Find-InactiveResources.ps1` (executive summary) |

In production, you replace `Import-Csv` with **scheduled exports** from admin centers or **PowerShell modules** (Graph, PnP, Teams). The **governance questions stay the same**: Who owns it? Is it still used? Who has access? Are connectors and sharing compliant?

---

## Shared Helper File

`M365LabHelpers.ps1` is dot-sourced by every script. It provides:

- `Import-M365LabCsv` — safe CSV import with error handling
- `Export-M365LabReport` — writes to `reports/output/`
- `Test-M365NamingCompliance` / `Test-M365InvalidOwner`
- `Get-M365RiskLevel` / `Get-M365RemediationAction`
- `Write-M365Table` — readable terminal tables

---

## Related Documentation

- [Sample data scenarios](../data/README.md)
- [Admin runbook](../docs/admin-runbook.md)
- [Governance framework](../docs/governance-framework.md)
