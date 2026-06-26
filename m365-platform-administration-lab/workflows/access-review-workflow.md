# Quarterly Access Review Workflow

**Workflow ID:** M365-WF-003  
**Frequency:** Quarterly (Q1, Q2, Q3, Q4)  
**Owner:** Platform Administration Team

---

## 1. Purpose

Ensure Microsoft 365 access remains appropriate across Teams, SharePoint Online, OneDrive, and Power Platform. This workflow drives owners to certify membership, validate guest access, review external sharing links, and document removals for compliance evidence.

---

## 2. Trigger

| Trigger | Timing | Actor |
|---------|--------|-------|
| **Scheduled quarterly cycle** | First week of each quarter | Platform Administrator |
| **Ad-hoc high-risk review** | Within 3 business days of critical finding | Security Team or Platform Admin |
| **HR offboarding signal** | Same day as termination date | Platform Admin (automated ticket from HRIS integration in production) |
| **Script threshold breach** | When inventory scripts flag `ReviewNeeded = Yes` | Platform Admin |

**Lab reference commands:**

```powershell
cd scripts
.\Get-M365TeamsInventory.ps1
.\Get-SharePointSitesInventory.ps1
.\Get-OneDriveAccessReview.ps1
.\Get-PowerPlatformInventory.ps1
```

---

## 3. Required Inputs

| Input | Source | Required for |
|-------|--------|--------------|
| Teams membership export | Graph / Teams Admin Center | Team access review |
| SharePoint permissions report | SharePoint Admin Center | Site access review |
| OneDrive sharing report | SharePoint Admin reports | External link review |
| Power Platform co-owner list | Power Platform Admin Center | App access review |
| HR terminated employee list | HR / Entra ID | Cross-check removals |
| Inventory script output | `reports/output/*.csv` | Prioritization and scope |
| Completed access review template | `templates/access-review-template.md` | Owner attestation |

---

## 4. Approver Roles

| Role | Responsibility |
|------|----------------|
| **Resource owner** | Reviews and certifies all members, guests, and sharing links |
| **Backup owner** | Completes review if primary owner is unavailable |
| **Platform Administrator** | Validates submissions, executes removals, updates inventory |
| **Security Team** | Approves exceptions for high-risk guest or external sharing retention |
| **Compliance** | Accepts quarterly evidence package for audit retention |
| **Owner's manager** | Escalation recipient when owner does not respond |

---

## 5. IT Review Steps

1. **Initiate cycle** — announce Q_ review; set due date (10 business days from launch).
2. **Generate scope** — run inventory scripts; export membership and sharing reports.
3. **Prioritize resources** — sort by risk: departed users, sensitive OneDrive, high guest counts, external sharing without `EXT-` prefix.
4. **Distribute templates** — email `access-review-template.md` to each owner with resource-specific membership data.
5. **Track responses** — maintain review tracker spreadsheet or SharePoint list.
6. **Validate owner submissions** — confirm all rows have Retain/Remove/Change decisions.
7. **Cross-check HR data** — flag departed employees still on membership lists.
8. **Execute removals** — remove access within 5 business days of owner confirmation.
9. **Update inventory** — set `ReviewNeeded = No` and `LastReviewDate` on completed resources.
10. **Compile evidence** — attach templates, script reports, and removal log for Compliance.
11. **Close quarterly ticket** — publish summary metrics to IT leadership.

---

## 6. Security Review Steps

Security Team involvement is required when:

- Guest count exceeds 5 on Confidential or Regulated workspaces
- External sharing exists on sites without `EXT-` prefix (e.g., `SALES-ContosoDeal-2024`, `temp-site`)
- OneDrive user has `SensitiveDataFlag = Yes` and external shares >= 10 (e.g., Dana Kim — 22 shares, Drew Martinez — 15)
- Owner requests exception to retain stale guest access beyond 90 days
- Power App uses risky connectors and shared with broad audience

**Security steps:**

1. Review owner's justification for retained high-risk access.
2. Approve, approve with time-bound conditions, or mandate removal.
3. Document exception in security review log with expiration date.
4. Re-review exceptions at next quarterly cycle.

---

## 7. Documentation Requirements

| Document | Owner | Retention |
|----------|-------|-----------|
| Quarterly review announcement email | Platform Admin | 3 years |
| Scope list (resources in review) | Platform Admin | 3 years |
| Completed `access-review-template.md` per resource | Resource owner | 3 years minimum |
| Removal execution log (who, what, when) | Platform Admin | 3 years |
| Script output CSVs | Platform Admin | 1 year |
| Security exception approvals | Security Team | Life of exception + 1 year |
| Quarterly summary metrics | Platform Admin | 3 years |

**Evidence storage:** Compliance document library — `Governance/AccessReviews/Q_20__/`  
**Lab outputs:** `reports/output/onedrive-access-review-report.csv`, `teams-governance-review.csv`, etc.

---

## 8. Completion Criteria

- [ ] All in-scope resources assigned to an owner for review
- [ ] Owner response rate = 100% (completed or escalated and resolved)
- [ ] All owner-approved removals executed
- [ ] HR offboarding cross-check completed with zero unresolved departed-user access
- [ ] High-risk exceptions documented and approved by Security
- [ ] Inventory `ReviewNeeded` flags updated
- [ ] Evidence package stored in compliance library
- [ ] Quarterly summary report published (see `reports/sample-governance-review-report.md`)
- [ ] Review ticket closed with metrics: resources reviewed, removals, exceptions

---

## 9. Escalation Path

| Day | Condition | Action | Escalate to |
|-----|-----------|--------|-------------|
| 1–10 | Normal review window | Owner completes template | — |
| 11 | Owner no response | Email reminder with resource list | Owner |
| 12 | Still no response | Escalate to owner's manager | Manager |
| 15 | Manager non-response | Platform Admin performs risk-based removal or read-only restriction | IT Manager |
| 15 | High-risk unresolved | Security notification | Security Team |
| 20 | Critical item open | Incident process (P2) | Security + Compliance |

**Priority overrides (same-day action):**

| Priority | Criteria |
|----------|----------|
| P1 | Departed employee with active access |
| P2 | Sensitive data + high external sharing (Dana Kim, Drew Martinez) |
| P3 | Stale guest access (> 90 days inactive) |
| P4 | Standard membership certification |

---

## 10. Example Scenario

**Quarter:** Q2 2026  
**Resource:** `EXT-SALES-PartnerPortal-2025` (Owner: Taylor Brooks, 12 guests)

1. Platform Admin runs `Get-M365TeamsInventory.ps1` — Team flagged `HighGuestCount`.
2. Taylor receives `access-review-template.md` with full guest list and last-active dates.
3. Taylor marks 2 guests as **Remove** (partners whose contracts ended), retains 10 with written justification.
4. Platform Admin validates submission; removes 2 guests via Teams Admin Center.
5. Security reviews retained guest list; approves with condition: re-certify in Q3.
6. Inventory updated; evidence filed under `Governance/AccessReviews/Q2_2026/`.

**OneDrive example:** Dana Kim (Sales) — 22 external shares, sensitive data flag. Owner and manager complete OneDrive link review within 3 business days; 8 links revoked, 14 shortened to 30-day expiration. Documented in security review report.

---

## Scope Summary

| Workload | What is reviewed |
|----------|------------------|
| Teams | Members, owners, guests |
| SharePoint | Site owners, members, visitors, sharing settings |
| OneDrive | External sharing links, sensitive data exposure |
| Power Platform | Co-owners, shared users on production apps |

---

## Related Documents

- [Access Review Template](../templates/access-review-template.md)
- [Access Control Guidelines](../docs/access-control-guidelines.md)
- [Workflow Diagrams](workflow-diagrams.md)
- [Admin Runbook](../docs/admin-runbook.md)
- [Sample Governance Review Report](../reports/sample-governance-review-report.md)
