# Quarterly Microsoft 365 Governance Review

**To:** IT Manager / Senior Platform Engineer  
**From:** Platform Administration Team (Contoso Labs)  
**Date:** 2026-06-26  
**Subject:** Q2 2026 Governance Review — Findings and Recommended Actions  
**Classification:** Internal

---

## Summary

I completed the Q2 2026 Microsoft 365 governance review using our lab inventory scripts against sample Contoso data (`data/*.csv`). This report summarizes ownership gaps, inactive workspaces, naming sprawl, external sharing drift, OneDrive oversharing, and Power Platform apps that need security review.

**Bottom line:** 28 resources require remediation action. I recommend we prioritize 12 High-risk items this week, particularly ownerless SharePoint sites with external sharing enabled and orphaned Power Apps using HTTP connectors.

| Metric | Count | Source |
|--------|-------|--------|
| Teams reviewed | 21 | `Get-M365TeamsInventory.ps1` |
| Teams flagged | 13 | `reports/output/teams-governance-review.csv` |
| SharePoint sites reviewed | 20 | `Get-SharePointSitesInventory.ps1` |
| SharePoint sites flagged | 9 | `reports/output/sharepoint-governance-review.csv` |
| External sharing without `EXT-` prefix | 5 | SharePoint governance report |
| OneDrive users reviewed | 20 | `Get-OneDriveAccessReview.ps1` |
| OneDrive High / Medium risk | 4 / 4 | `reports/output/onedrive-access-review-report.csv` |
| Power Apps / flows reviewed | 20 | `Get-PowerPlatformInventory.ps1` |
| Apps requiring security review | 9 | `reports/output/power-platform-governance-report.csv` |
| Consolidated remediation items | 28 | `Find-InactiveResources.ps1` |
| Risk breakdown | High 12 / Medium 12 / Low 4 | Consolidated report |

---

## Key Findings

### 1. Inactive Teams

Teams exceeding the 180-day inactivity threshold or marked `Inactive`:

| Team | Owner | Department | Last activity | Days inactive | Priority |
|------|-------|------------|---------------|---------------|----------|
| PROJ-LegacyMigration | Inactive User | IT | 2023-08-22 | 1,039 | **High** |
| John's Team | Chris Johnson | Engineering | 2024-04-20 | 797 | Medium |
| MKT-Campaign-Summer2024 | Riley Chen | Marketing | 2024-11-30 | 573 | Medium |
| test team 123 | Unknown | Marketing | 2024-10-01 | 633 | **High** |

**Recommended actions:**

| Action | Follow-up owner | Target date |
|--------|-----------------|-------------|
| Assign interim owner or archive `PROJ-LegacyMigration`; review 2 guests | Casey Nguyen (IT) | 2026-07-03 |
| Send lifecycle template to Chris Johnson for `John's Team` | Platform Admin | 2026-07-01 |
| Confirm archive for `MKT-Campaign-Summer2024` with Riley Chen | Riley Chen | 2026-07-10 |
| Delete or reassign `test team 123` — no accountable owner | IT Manager | 2026-07-01 |

---

### 2. Unclear or Non-Compliant Naming

| Resource | Issue | Related resource | Priority | Follow-up owner |
|----------|-------|------------------|----------|-----------------|
| FINANCE BUDGET TEAM | Spaces; non-standard prefix | FIN-BudgetPlanning-2025 | Low | Pat Rivera |
| FIN-Budget-Team | Probable duplicate | FIN-BudgetPlanning-2025 | Medium | Alex Morgan |
| test team 123 | Test prefix; no owner | — | **High** | Platform Admin |
| John's Team | Personal naming pattern | — | Medium | Chris Johnson |
| Team Sales Updates | Unclear owner | — | Medium | Sales director |
| temp-site | Non-compliant SharePoint name | — | **High** | Platform Admin |
| SharedDocuments-Old | Legacy generic site (45+ GB) | — | **High** | Platform Admin |

**Recommended actions:** Merge Finance duplicates into `FIN-BudgetPlanning-2025` by 2026-07-15. Schedule a 30-minute naming workshop for Marketing and Sales leads by 2026-07-31.

---

### 3. External Sharing Risks

| Site | Owner | External sharing | `EXT-` prefix | Priority | Follow-up owner |
|------|-------|------------------|---------------|----------|-----------------|
| temp-site | Unknown | Yes | No | **High** | Platform Admin + Security |
| SharedDocuments-Old | Unknown | Yes | No | **High** | Platform Admin + Security |
| old-facilities | Unclear | Yes | No | **High** | Facilities manager |
| PROJ-LegacyMigration | Inactive User | Yes | No | **High** | Casey Nguyen (IT) |
| SALES-ContosoDeal-2024 | Taylor Brooks | Yes | No | Medium | Taylor Brooks |

**Recommended actions:**

| Action | Follow-up owner | Target date |
|--------|-----------------|-------------|
| Restrict anonymous and guest links on `temp-site` and `SharedDocuments-Old` | Platform Admin | 2026-06-27 (same day) |
| Assign owner to `old-facilities` or archive | Facilities lead | 2026-07-03 |
| Security review for `SALES-ContosoDeal-2024` — migrate to `EXT-` site or disable sharing | Taylor Brooks + Security | 2026-07-08 |

---

### 4. OneDrive Sharing Concerns

| User | Department | External shares | Sensitive data | Priority | Follow-up owner |
|------|------------|-----------------|----------------|----------|-----------------|
| Dana Kim | Sales | 22 | Yes | **High** | Dana Kim + manager |
| Drew Martinez | Finance | 15 | Yes | **High** | Drew Martinez + manager |
| Pat Rivera | Finance | 12 | Yes | **High** | Pat Rivera |
| Taylor Brooks | Sales | 18 | Yes | Medium | Taylor Brooks |
| Logan Price | Facilities | 9 | No | Low | Logan Price |

**Recommended actions:** Complete OneDrive link review for Dana Kim and Drew Martinez within 3 business days. Revoke unused links; shorten remaining external links to 30-day expiration. Document results in `access-review-template.md`.

---

### 5. Power Platform Apps Needing Review

| App | Owner | Connectors | Environment | Priority | Follow-up owner |
|-----|-------|------------|-------------|----------|-----------------|
| APP-UNKNOWN-LegacyTool | Unknown | HTTP | Default | **High** | Platform Admin + Security |
| APP-IT-PasswordResetPortal | Inactive User | HTTP | Production | **High** | Security Team |
| APP-MKT-SocialScheduler | Riley Chen | Twitter, SharePoint | Default | Medium | Riley Chen |
| APP-FIN-BudgetDashboard | Pat Rivera | SQL Server | Production | Medium | Pat Rivera + Security |
| APP-SALES-LeadSync | Taylor Brooks | HTTP | Production | Medium | Taylor Brooks |
| APP-FIN-InvoiceArchive | Alex Morgan | Azure Blob | Production | Medium | Alex Morgan |

**Recommended actions:**

| Action | Follow-up owner | Target date |
|--------|-----------------|-------------|
| Disable `APP-UNKNOWN-LegacyTool` and `APP-IT-PasswordResetPortal` pending review | Platform Admin | 2026-06-27 |
| Decommission `APP-MKT-SocialScheduler` (Twitter connector DLP violation) | Riley Chen | 2026-07-10 |
| Complete SQL connector attestation for `APP-FIN-BudgetDashboard` | Security Team | 2026-07-08 |

---

### 6. Missing Ownership

Resources with `Unknown`, `Inactive User`, or `Unclear` owners:

| Resource | Type | Owner | Priority |
|----------|------|-------|----------|
| temp-site | SharePoint | Unknown | **High** |
| SharedDocuments-Old | SharePoint | Unknown | **High** |
| test team 123 | Team | Unknown | **High** |
| old-facilities | SharePoint | Unclear | **High** |
| Team Sales Updates | Team | Unclear | Medium |
| PROJ-LegacyMigration | Team / Site | Inactive User | **High** |
| APP-UNKNOWN-LegacyTool | Power App | Unknown | **High** |
| APP-IT-PasswordResetPortal | Power App | Inactive User | **High** |

**Policy reminder:** No resource should remain without a valid owner beyond 30 calendar days (`docs/lifecycle-management.md`).

---

## Prioritized Remediation Plan

| Priority | Action | Follow-up owner | Target date | Status |
|----------|--------|-----------------|-------------|--------|
| **P1 — High** | Restrict sharing on ownerless sites (`temp-site`, `SharedDocuments-Old`) | Platform Admin | 2026-06-27 | Open |
| **P1 — High** | Disable orphaned HTTP apps | Platform Admin + Security | 2026-06-27 | Open |
| **P2 — High** | OneDrive review — Dana Kim, Drew Martinez | Owners + managers | 2026-07-01 | Open |
| **P2 — High** | Assign owners to orphaned Teams/sites | Dept managers + Platform Admin | 2026-07-03 | Open |
| **P3 — Medium** | Archive inactive marketing workspace | Riley Chen | 2026-07-10 | Open |
| **P3 — Medium** | Merge Finance duplicate Teams | Alex Morgan / Pat Rivera | 2026-07-15 | Open |
| **P4 — Low** | Quarterly access review for Logan Price (Facilities) | Logan Price | 2026-07-31 | Open |

---

## Next Review Dates

| Activity | Owner | Scheduled date |
|----------|-------|----------------|
| Monthly inactive resource scan | Platform Admin | 2026-07-26 |
| Q3 quarterly access review kickoff | Platform Admin | 2026-07-07 |
| Power Platform security re-certification | Security Team | 2026-09-01 |
| Finance naming remediation check-in | Alex Morgan | 2026-07-15 |
| Guest attestation — EXT-SALES-PartnerPortal-2025 | Taylor Brooks | 2026-07-08 |

---

## Appendix — Generated Reports

- `reports/output/teams-governance-review.csv`
- `reports/output/sharepoint-governance-review.csv`
- `reports/output/onedrive-access-review-report.csv`
- `reports/output/power-platform-governance-report.csv`
- `reports/output/inactive-resources-consolidated.csv`

Regenerate by running scripts from `scripts/`. Day counts update based on run date.

---

## Related Documents

- [Sample Security Review Report](sample-security-review-report.md)
- [Governance Framework](../docs/governance-framework.md)
- [Access Review Workflow](../workflows/access-review-workflow.md)
- [Lifecycle Review Template](../templates/lifecycle-review-template.md)

> **Note:** All data in this report is fictional sample data from the Contoso Labs portfolio project.
