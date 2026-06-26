# Naming Conventions

## Purpose

Naming conventions are a **governance control**, not a formatting preference. Predictable names allow platform administrators to:

- Run inventory reports and PowerShell reviews (`../scripts/M365LabHelpers.ps1` uses naming rules)
- Detect **duplicate Teams and SharePoint sites** before sprawl grows
- Route **lifecycle reviews** to the correct department
- Flag **non-compliant resources** for remediation during platform health checks

This document applies to **Contoso Labs** (fictional tenant). Standards are enforced at provisioning time and validated during quarterly governance reviews.

**Workloads covered:** Microsoft Teams, SharePoint Online, Power Apps, Power Automate flows, and Entra ID security groups used for access control.

---

## General Rules

| Rule | Requirement |
|------|-------------|
| Structure | `[PREFIX]-[Purpose]-[Year or Version]` |
| Separators | Hyphens only — **no spaces** |
| Casing | Department prefix in uppercase; purpose segments in PascalCase |
| Personal names | Not permitted in production workspace names |
| External collaboration | `EXT-` prefix required |
| Project workspaces | Include year when time-bound (`-2025`) |
| Exceptions | Documented in ticket with Security approval |

**Standard pattern:** `FIN-BudgetPlanning-2025`

---

## Department Prefix Reference

| Prefix | Department |
|--------|------------|
| `FIN` | Finance |
| `HR` | Human Resources |
| `ENG` | Engineering |
| `IT` | Information Technology |
| `MKT` | Marketing |
| `SALES` | Sales |
| `OPS` | Operations |
| `LEGAL` | Legal |
| `EXT` | External collaboration |
| `PROJ` | Cross-department project |

---

## Microsoft Teams

### Naming patterns

| Team type | Pattern | Example |
|-----------|---------|---------|
| Project team | `DEPT-ProjectName-Year` | `FIN-BudgetPlanning-2025` |
| Department team | `DEPT-DEPT-Function` | `HR-DEPT-SharedServices` |
| External partner | `EXT-DEPT-PartnerName-Year` | `EXT-SALES-PartnerPortal-2025` |

### Compliant examples (lab inventory)

| Team name | Why it works |
|-----------|--------------|
| `FIN-BudgetPlanning-2025` | Department, purpose, year |
| `ENG-ProductLaunch-Alpha` | Department, project, phase |
| `IT-PlatformOps-Team` | Department function team |

### Non-compliant examples (lab findings)

| Team name | Problem | Governance action |
|-----------|---------|-------------------|
| `test team 123` | Spaces, no department, test prefix | Assign owner; rename or delete |
| `John's Team` | Personal name | Archive; migrate content |
| `FINANCE BUDGET TEAM` | Spaces; duplicate of `FIN-BudgetPlanning-2025` | Merge with canonical workspace |
| `FIN-Budget-Team` | Overlaps with `FIN-BudgetPlanning-2025` | Owner meeting; merge or archive |

### Enforcement procedure

1. Platform Admin validates name at provisioning (Teams admin center or scripted provisioning).
2. `Get-M365TeamsInventory.ps1` flags `NamingNonCompliant` in simulation mode.
3. Owner renames where supported, or documents approved exception.
4. Unresolved items escalated at quarterly governance review.

---

## SharePoint Online

### Naming patterns

| Site type | Pattern | URL example |
|-----------|---------|-------------|
| Team-connected site | Match backing Team name | `/sites/FIN-BudgetPlanning-2025` |
| Communication site | `DEPT-Comms-Purpose` | `/sites/MKT-Comms-BrandHub` |
| Project site | `PROJ-ProjectName-Year` | `/sites/PROJ-LegacyMigration` |
| Department hub | `DEPT-DEPT-Function` | `/sites/HR-DEPT-SharedServices` |

### Lab examples

| Site | Compliant? | Notes |
|------|------------|-------|
| `MKT-Comms-BrandHub` | Yes | Communication site pattern |
| `temp-site` | **No** | Generic; owner `Unknown`; external sharing on |
| `SharedDocuments-Old` | **No** | Legacy generic name; 45.6 GB; inactive |
| `Johns-Project-Site` | **No** | Personal name prefix |

**SharePoint admin center action:** Site ownership and URL alias reviewed during `Get-SharePointSitesInventory.ps1` export.

---

## Power Platform Apps

| Element | Standard |
|---------|----------|
| Prefix | `APP-` |
| Pattern | `APP-DEPT-Purpose` |

| Compliant | Non-compliant |
|-----------|---------------|
| `APP-FIN-ExpenseApproval` | `My App` |
| `APP-HR-OnboardingChecklist` | `APP-UNKNOWN-LegacyTool` (unknown purpose) |
| `APP-IT-TeamsProvisioner` | `Copy of Expense Form` |

**Governance link:** Apps appear in `../data/power-platform-apps-inventory.csv` with `SecurityReviewRequired` and connector fields.

---

## Power Automate Flows

| Element | Standard |
|---------|----------|
| Prefix | `FLOW-` |
| Pattern | `FLOW-DEPT-Trigger-Action` |

| Compliant | Non-compliant |
|-----------|---------------|
| `FLOW-IT-TeamsRequest-Provision` | `Untitled flow` |
| `FLOW-HR-NewHire-NotifyManager` | `When a new email arrives` (default name) |

**Lab workflow:** `../workflows/power-automate-approval-workflow.md` documents `FLOW-IT-TeamsRequest-Provision` for Team/site request approvals.

**Risk example:** Unmanaged flows with HTTP connectors (`APP-SALES-LeadSync`) require security review per `power-platform-governance.md`.

---

## Security Groups (Entra ID)

| Group purpose | Pattern | Example |
|---------------|---------|---------|
| Team membership | `SG-TEAM-[TeamName]-Members` | `SG-TEAM-FIN-BudgetPlanning-2025-Members` |
| SharePoint access | `SG-SPO-[SiteName]-Visitors` | `SG-SPO-HR-DEPT-SharedServices-Visitors` |
| Role-based access | `SG-ROLE-[Function]` | `SG-ROLE-Finance-Approvers` |

Using security groups supports **least privilege** and simplifies **quarterly access reviews**—remove a user from one group instead of dozens of sites.

---

## External Sharing and EXT- Prefix

Sites and Teams with external guests or anonymous sharing links must:

1. Use `EXT-` in the display name
2. Appear on the external collaboration inventory
3. Have a documented review/expiration date
4. Complete security review before provisioning

| Lab resource | EXT prefix | External sharing | Assessment |
|--------------|------------|------------------|------------|
| `EXT-SALES-PartnerPortal-2025` | Yes | Yes | Compliant naming; review 12 guests |
| `SALES-ContosoDeal-2024` | No | Yes | Policy exception — security review required |
| `temp-site` | No | Yes | Critical — owner unknown |

---

## Duplicate Detection Procedure

| Step | Action |
|------|--------|
| 1 | Export Teams and SharePoint inventory (scripts or admin center) |
| 2 | Search for similar department + purpose keywords |
| 3 | Notify both owners with merge recommendation |
| 4 | Migrate content to canonical workspace |
| 5 | Archive or delete duplicate; update inventory |
| 6 | Document in governance review report |

**Lab duplicate pair:** `FIN-Budget-Team` and `FIN-BudgetPlanning-2025` — both Finance budget workspaces; merge recommended in `../reports/sample-governance-review-report.md`.

---

## Related Documents

- [Governance Framework](governance-framework.md)
- [Lifecycle Management](lifecycle-management.md)
- [Admin Runbook](admin-runbook.md)
- [Sample Governance Review Report](../reports/sample-governance-review-report.md)
