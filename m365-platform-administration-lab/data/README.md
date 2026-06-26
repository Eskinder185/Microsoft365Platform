# Sample Data — CSV Inventories

Fictional inventory exports for **Contoso Labs**. Column names match the PowerShell scripts in `../scripts/` exactly.

> **Sample data only** — do not use real employee names, emails, or tenant URLs from your organization in a public repo.

---

## Files

| File | Rows | Workload |
|------|------|----------|
| `teams-inventory.csv` | 21 | Microsoft Teams |
| `sharepoint-sites-inventory.csv` | 20 | SharePoint Online |
| `onedrive-access-review.csv` | 20 | OneDrive for Business |
| `power-platform-apps-inventory.csv` | 20 | Power Apps / Power Automate |
| `inactive-resources-report.csv` | 18 | Reference snapshot (Low / Medium / High) |

---

## Departments Represented

IT, HR, Finance, Operations, Sales, Legal, **Facilities**, Engineering, and Marketing (sprawl examples).

---

## Governance Scenarios Built Into the Data

| Scenario | Example | Script flag |
|----------|---------|-------------|
| Active Team | `FAC-BuildingMaintenance-2025` | None |
| Inactive Team | `MKT-Campaign-Summer2024`, `John's Team` | `Inactive` |
| Duplicate / unclear names | `FIN-Budget-Team`, `FINANCE BUDGET TEAM`, `test team 123` | `NamingNonCompliant` |
| Guests (>5) | `EXT-SALES-PartnerPortal-2025` (12 guests) | `HighGuestCount` |
| External sharing (compliant) | `EXT-SALES-PartnerPortal-2025` | `ExternalSharing` |
| External sharing (non-compliant) | `SALES-ContosoDeal-2024`, `temp-site` | `ExternalSharingWithoutExtPrefix` |
| Missing owner | `test team 123`, `temp-site` | `MissingOwner` |
| Unclear owner | `Team Sales Updates`, `old-facilities` | `MissingOwner` |
| Departed owner | `PROJ-LegacyMigration` | `MissingOwner` |
| OneDrive high sharing | Dana Kim (22), Drew Martinez (15) | `HighExternalSharing` |
| Sensitive data flag | Dana Kim, Drew Martinez, Taylor Brooks | `SensitiveData` |
| OneDrive low risk | Renee Park (0 external) | `Low` risk |
| Security review required | `APP-FIN-BudgetDashboard`, `APP-SALES-LeadSync` | `SecurityReviewRequired` |
| Risky connectors | HTTP, SQL, Azure, Twitter in inventory | `RiskyConnector:*` |
| Orphaned Power App | `APP-UNKNOWN-LegacyTool` | `MissingOwner` + `RiskyConnector:HTTP` |
| Inactive Power App | `APP-MKT-SocialScheduler` | `Inactive` |
| Facilities workload | `FAC-DEPT-CampusOps`, `APP-FAC-WorkOrderTracker` | Compliant examples |

---

## Column Reference (must match scripts)

### teams-inventory.csv

`TeamName`, `Owner`, `Department`, `CreatedDate`, `LastActivityDate`, `MemberCount`, `GuestUsers`, `Status`, `ReviewNeeded`

### sharepoint-sites-inventory.csv

`SiteName`, `URL`, `Owner`, `Department`, `CreatedDate`, `LastModifiedDate`, `StorageUsedGB`, `ExternalSharingEnabled`, `Status`, `ReviewNeeded`

### onedrive-access-review.csv

`User`, `Department`, `SharedFilesCount`, `ExternalSharingCount`, `SensitiveDataFlag`, `LastReviewDate`, `ReviewNeeded`

### power-platform-apps-inventory.csv

`AppName`, `Owner`, `Department`, `Environment`, `ConnectorUsed`, `BusinessPurpose`, `LastModifiedDate`, `SecurityReviewRequired`, `Status`

### inactive-resources-report.csv

`ResourceName`, `ResourceType`, `Owner`, `LastActivityDate`, `DaysInactive`, `RiskLevel`, `RecommendedAction`

**RiskLevel values:** `Low`, `Medium`, `High` only.

---

## Regenerating Reports

Scripts read from `data/` and write to `reports/output/`:

```powershell
cd ..\scripts
.\Find-InactiveResources.ps1
```

The `inactive-resources-report.csv` file here is a **static reference snapshot**. Live output is `reports/output/inactive-resources-consolidated.csv`.
