# Admin Runbook

## Purpose

This runbook gives **platform administrators** a repeatable procedure for Microsoft 365 **governance reviews** at Contoso Labs. It connects policy documents to daily operational tasks: inventory export, ownership validation, access control review, lifecycle remediation, and escalation.

**Default mode:** Lab simulation using PowerShell scripts and CSV files in `../data/`.  
**Production note:** Each section includes the Microsoft Graph, SharePoint, Teams, or Power Platform admin experience that would replace simulation in a live tenant.

This runbook supports **platform health** monitoring, **audit readiness**, and **documentation standards** for quarterly governance cycles.

---

## Runbook Metadata

| Field | Value |
|-------|-------|
| Document owner | Platform Administration Team |
| Last updated | 2026-06-01 |
| Review frequency | Quarterly (full); monthly (spot checks) |
| Inactivity threshold | 180 days |
| Output location | `../reports/` |

---

## Prerequisites

| Item | Lab | Production |
|------|-----|------------|
| Data access | `../data/*.csv` | Graph, SharePoint admin, Power Platform admin roles |
| PowerShell | 5.1+ | 5.1 or 7+ with modules |
| Scripts | `../scripts/*.ps1`, `M365LabHelpers.ps1` | Authorized change window |
| Documentation | Governance tracker or ITSM tickets | ServiceNow / Teams workflow |

```powershell
# Production modules (do not run without authorization):
# Install-Module Microsoft.Graph, MicrosoftTeams, PnP.PowerShell
# Connect-MgGraph -Scopes "Group.Read.All","User.Read.All","Reports.Read.All"
# Connect-PnPOnline -Url "https://contoso-admin.sharepoint.com" -Interactive
```

---

## Quarterly Review Workflow (Overview)

| Phase | Procedures | Output |
|-------|------------|--------|
| **1. Inventory** | Sections 1–5 below | CSV reports in `../reports/` |
| **2. Analysis** | Sort by flags and RiskLevel | Prioritized finding list |
| **3. Remediation** | Owner outreach; access removal | Tickets with SLA |
| **4. Documentation** | Section 6 | Governance + security reports |
| **5. Escalation** | Section 7 | Security/compliance engagement |

**Estimated lab runtime:** 10–15 minutes for all scripts.

---

## 1. Review Teams Inventory

### Purpose

Identify inactive Teams, **orphaned owners**, excessive **guest access**, and **naming violations**—primary drivers of Teams sprawl.

### Step-by-step

| Step | Action |
|------|--------|
| 1 | `cd ../scripts` |
| 2 | Run `.\Get-M365TeamsInventory.ps1` |
| 3 | Review console: inactive (>180 days), owner `Unknown`/`Inactive User`, guests > 5 |
| 4 | Open `../reports/teams-governance-review.csv` |
| 5 | For each flagged row: verify owner, contact for lifecycle review, log ticket |
| 6 | Update inventory `ReviewNeeded` and `Status` fields |

### Flags to prioritize

| Flag | Lab example | Action |
|------|-------------|--------|
| `MissingOwner` | `test team 123` | Assign owner or delete within 30 days |
| `Inactive` | `MKT-Campaign-Summer2024` | Archive project Team |
| `HighGuestCount` | `EXT-SALES-PartnerPortal-2025` (12) | Guest attestation |
| `NamingNonCompliant` | `FINANCE BUDGET TEAM` | Merge or rename |

### Production equivalent

- Teams admin center > Analytics and reports > Teams usage
- Graph: `GET /reports/getTeamsUserActivityDetail`
- `Get-MgGroup` with Teams filter

---

## 2. Review SharePoint Site Ownership

### Purpose

Confirm every site has an **active owner**; flag **external sharing** drift and **unused SharePoint sites**.

### Step-by-step

| Step | Action |
|------|--------|
| 1 | Run `.\Get-SharePointSitesInventory.ps1` |
| 2 | Review `ExternalSharingWithoutExtPrefix` flags |
| 3 | Review inactive sites (`LastModifiedDate` > 180 days) |
| 4 | Open `../reports/sharepoint-governance-review.csv` |
| 5 | For ownerless or externally shared sites: escalate per incident runbook |
| 6 | Schedule lifecycle review for inactive sites |

### Lab priority sites

| Site | Issue |
|------|-------|
| `temp-site` | Owner Unknown; external sharing |
| `SharedDocuments-Old` | 45.6 GB; inactive since 2022 |
| `SALES-ContosoDeal-2024` | External sharing without EXT- prefix |

### Production equivalent

- SharePoint admin center > Active sites > Export
- `Get-PnPTenantSite` — Owner, SharingCapability, LastContentModifiedDate

---

## 3. Review OneDrive Sharing

### Purpose

Support **access control** and **least privilege** for personal file sharing—especially **external sharing risks** and sensitive data exposure.

### Step-by-step

| Step | Action |
|------|--------|
| 1 | Run `.\Get-OneDriveAccessReview.ps1` |
| 2 | Filter `RiskLevel = High` |
| 3 | Prioritize `SensitiveDataFlag = Yes` AND `ExternalSharingCount >= 10` |
| 4 | Open `../reports/onedrive-access-review-report.csv` |
| 5 | Notify user and manager; request link cleanup |
| 6 | Document in access review template |

### Lab priority users

| User | External shares | Department |
|------|-----------------|------------|
| Dana Kim | 22 | Sales |
| Drew Martinez | 15 | Finance |
| Taylor Brooks | 18 | Sales |

### Production equivalent

- SharePoint admin center > Reports > Sharing
- Microsoft Purview DLP reports for sensitive data

---

## 4. Review Power Platform Apps and Flows

### Purpose

Inventory **Power Apps**, flag **risky connectors**, and enforce **security review** before production use.

### Step-by-step

| Step | Action |
|------|--------|
| 1 | Run `.\Get-PowerPlatformInventory.ps1` |
| 2 | Review `SecurityReviewRequired = Yes` |
| 3 | Review `RiskyConnector` flags (SQL, HTTP, Azure, Twitter) |
| 4 | Review ownership — `Unknown`, `Inactive User` |
| 5 | Route High-risk apps to Security Team |
| 6 | Update app status in inventory |

### Lab priority apps

| App | Issue |
|-----|-------|
| `APP-UNKNOWN-LegacyTool` | HTTP; Unknown owner; Default environment |
| `APP-IT-PasswordResetPortal` | HTTP; inactive owner |
| `APP-FIN-BudgetDashboard` | SQL Server in Production |

### Production equivalent

- Power Platform admin center > Resources > Power Apps > Export
- DLP policy violation reports
- Power Automate > Flows > run history for orphaned flows

---

## 5. Consolidated Inactive Resource Scan

### Purpose

Merge Teams, SharePoint, Power Platform, and OneDrive cohorts into a **single remediation list** sorted by risk—core **platform health** dashboard.

### Step-by-step

| Step | Action |
|------|--------|
| 1 | Run `.\Find-InactiveResources.ps1` |
| 2 | Open `../reports/inactive-resources-consolidated.csv` |
| 3 | Address **Critical** first (ownerless + sharing, or risky orphaned apps) |
| 4 | Assign remediation owner and due date per row |
| 5 | Track to completion in governance tracker |

**Expected lab output:** ~14 resources (8 Critical, 6 High) when run against current sample data.

---

## 6. Document Findings (Audit Readiness)

### Purpose

Produce **compliance support** evidence for quarterly governance cycles.

### Step-by-step

| Step | Action |
|------|--------|
| 1 | Collect all `../reports/*.csv` from this review cycle |
| 2 | Use `../reports/sample-governance-review-report.md` as narrative template |
| 3 | Include: date, scope, counts, findings by category, P1–P4 actions |
| 4 | Attach completed `security-review-checklist.md` for Critical items |
| 5 | Store in document library / ITSM (retain 12+ months) |
| 6 | Brief Security/Compliance if Critical findings exist |

### Documentation standards (minimum)

| Element | Required |
|---------|----------|
| Review date and reviewer | Yes |
| Resources in scope and counts | Yes |
| Findings with severity | Yes |
| Remediation owner and due date | Yes |
| Evidence attachment (CSV, checklist) | Yes for Critical/High |

---

## 7. Escalation

| Finding | Escalate to | SLA |
|---------|-------------|-----|
| Sensitive data externally shared | Security Team | Same day |
| No owner after 30 days | Manager + Platform Admin lead | 10 business days |
| DLP / connector violation | Security Team | 4 hours |
| Guest count > 10 on confidential Team | Security Team | 1 business day |
| Owner non-responsive to access review | Manager → HR | 15 business days |

**Escalation path detail:** `incident-and-escalation-runbook.md`

---

## Review Cadence Checklist

| Activity | Monthly | Quarterly | Annually |
|----------|---------|-----------|----------|
| Teams inventory (`Get-M365TeamsInventory.ps1`) | ☐ | ☐ | ☐ |
| SharePoint ownership (`Get-SharePointSitesInventory.ps1`) | ☐ | ☐ | ☐ |
| OneDrive sharing (`Get-OneDriveAccessReview.ps1`) | | ☐ | ☐ |
| Power Platform (`Get-PowerPlatformInventory.ps1`) | ☐ | ☐ | ☐ |
| Inactive scan (`Find-InactiveResources.ps1`) | ☐ | ☐ | ☐ |
| Governance report published | | ☐ | ☐ |
| Full security checklist | | | ☐ |

---

## Related Documents

- [Governance Framework](governance-framework.md)
- [Lifecycle Management](lifecycle-management.md)
- [Incident and Escalation Runbook](incident-and-escalation-runbook.md)
- [Scripts README](../scripts/README.md)
