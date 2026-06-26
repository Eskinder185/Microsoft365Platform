# Access Control Guidelines

## Purpose

Access control guidelines define **who can access what** across Microsoft Teams, SharePoint Online, OneDrive, and Power Platform—and how permissions are **granted, reviewed, and removed**. These standards support:

- **Least privilege** — minimum access required for the role
- **Audit readiness** — documented quarterly reviews and removal evidence
- **Compliance support** — alignment with retention and data classification
- **Platform health** — fewer excessive permissions and stale guest accounts

This is a **lab policy document** for Contoso Labs. It reflects common enterprise Microsoft 365 patterns without claiming production tenant configuration experience.

---

## Permission Models by Workload

### Microsoft Teams and SharePoint sites

| Role | Capabilities | When to assign |
|------|--------------|----------------|
| **Owner** | Settings, membership, deletion | 1–3 accountable leads only |
| **Member** | Create and edit content | Active contributors (default) |
| **Visitor** | Read-only | Stakeholders who must not edit |

### OneDrive for Business

| Sharing type | Scope | Risk level | Policy default |
|--------------|-------|------------|----------------|
| Specific people (internal) | Named employees | Low | Preferred |
| Anyone in organization | Broad internal link | Medium | Use with caution |
| Specific people (external) | Named guests | Medium–High | Requires justification |
| Anyone with link (anonymous) | Unauthenticated | High | Block for sensitive data |

### Power Platform

| Access type | Applies to | Governance note |
|-------------|------------|-----------------|
| App user / co-owner | Power Apps | Co-owners can edit connectors—limit co-owners |
| Run-only user | Power Apps | Preferred for broad audiences |
| Flow owner | Power Automate | Owner sees run history—may contain sensitive data |

---

## Least Privilege Standards

| # | Rule | Lab example |
|---|------|-------------|
| 1 | Default new users to **Member**, not Owner | `ENG-ProductLaunch-Alpha` — 25 members; limit Owners to leads |
| 2 | Use **Visitor** for read-only stakeholders | PMO read access without edit rights |
| 3 | Cap Owners at **2–3** unless business-critical | `HR-DEPT-SharedServices` — 45 members; few Owners |
| 4 | No "Everyone except external users" on confidential sites | Finance sites internal-only |
| 5 | Prefer **Entra security groups** over direct user assignment | `SG-TEAM-FIN-BudgetPlanning-2025-Members` |
| 6 | Remove access within **5 business days** of role change | Departed employee offboarding |
| 7 | Review guests **quarterly** | `EXT-SALES-PartnerPortal-2025` — 12 guests flagged |

---

## Authentication and MFA (Entra ID)

| Control | Standard | Admin surface |
|---------|----------|---------------|
| Workforce MFA | Required for all users | Entra ID > Conditional Access |
| Guest MFA | Required at invitation | Entra external collaboration settings |
| Admin MFA | MFA + compliant device for privileged roles | Entra PIM recommended |
| Legacy authentication | Blocked | Conditional Access |

**Lab note:** This lab documents MFA requirements; it does not configure a live Conditional Access policy.

---

## Role-Based Access Control (RBAC)

| Admin role | Typical use | Least privilege note |
|------------|-------------|----------------------|
| Global Administrator | Tenant-wide emergencies | Few assignees; PIM; no daily use |
| SharePoint Administrator | Sites, sharing policies | Primary owner of SharePoint governance |
| Teams Administrator | Teams policies, apps | Guest access policies |
| Power Platform Administrator | Environments, DLP | Connector and environment strategy |
| User | Self-service (if enabled) | Restrict Team creation where sprawl is a problem |

---

## Guest Access Controls

### Guest invitation procedure

| Step | Action |
|------|--------|
| 1 | Sponsor documents business justification |
| 2 | Sponsor invites guest to specific Team or site |
| 3 | Guest accepts; MFA enforced |
| 4 | Guest added to quarterly access review scope |
| 5 | Sponsor requests removal when project ends |

### Guest risk examples (lab data)

| Team | Guests | Issue |
|------|--------|-------|
| `EXT-SALES-PartnerPortal-2025` | 12 | Exceeds review threshold (>5); validate each guest |
| `SALES-ContosoDeal-2024` | 8 | Under Review status; sponsor attestation needed |
| `PROJ-LegacyMigration` | 2 | Owner inactive — guests should be removed |

---

## External Sharing Controls

| Setting | Recommended default | Admin surface |
|---------|---------------------|---------------|
| SharePoint external sharing | Existing guests or more restrictive | SharePoint admin center |
| OneDrive external sharing | Existing guests only | SharePoint admin center > Policies |
| Default link type | Specific people | Sharing policy |
| Link expiration | 30–90 days for external | Sharing policy |
| Domain restrictions | Block consumer domains for Finance/Legal | SharePoint admin center |

### External sharing risk matrix (lab)

| Site | External sharing | EXT prefix | Owner | Risk |
|------|------------------|------------|-------|------|
| `temp-site` | Yes | No | Unknown | **Critical** |
| `SALES-ContosoDeal-2024` | Yes | No | Taylor Brooks | High |
| `EXT-SALES-PartnerPortal-2025` | Yes | Yes | Taylor Brooks | Medium (guest count) |
| `FIN-BudgetPlanning-2025` | No | N/A | Alex Morgan | Low |

**Script flag:** `ExternalSharingWithoutExtPrefix` in `Get-SharePointSitesInventory.ps1`.

---

## OneDrive Access Review

### Procedure

| Step | Action | Tool |
|------|--------|------|
| 1 | Export sharing report | `Get-OneDriveAccessReview.ps1` (lab) |
| 2 | Prioritize sensitive + high external count | `SensitiveDataFlag` + `ExternalSharingCount` |
| 3 | Notify user and manager | Ticket template |
| 4 | User revokes or shortens links | OneDrive manage access |
| 5 | Document completion | Access review template |

### Lab high-risk users

| User | Department | External shares | Sensitive flag |
|------|------------|-----------------|----------------|
| Dana Kim | Sales | 22 | Yes |
| Drew Martinez | Finance | 15 | Yes |
| Taylor Brooks | Sales | 18 | Yes |
| Pat Rivera | Finance | 12 | Yes |

---

## Quarterly Access Review Process

| Step | Actor | Deliverable |
|------|-------|-------------|
| 1 | Platform Admin | Export membership + sharing data (`../scripts/`) |
| 2 | Platform Admin | Distribute `../templates/access-review-template.md` to owners |
| 3 | Owner | Mark each identity Retain / Remove / Change role (10-day SLA) |
| 4 | Platform Admin | Execute removals; log exceptions |
| 5 | Security Team | Sample 10% for audit validation |
| 6 | Compliance | Store completed forms (12+ months) |

**Workflow reference:** `../workflows/access-review-workflow.md`

---

## Access Removal SLAs

| Scenario | Timeline | Steps |
|----------|----------|-------|
| Termination | Same day | Disable Entra account → revoke sessions → remove from groups/Teams |
| Role change | 5 business days | Manager notifies IT → owner reviews membership |
| Guest project end | 5 business days | Sponsor requests removal |
| Excessive permissions found | 10 business days | Downgrade or remove → document |

---

## Example Access Matrix

| Resource | Owners | Members | Visitors | Guests |
|----------|--------|---------|----------|--------|
| `HR-DEPT-SharedServices` | HR Manager, HR Lead | HR staff | — | Blocked |
| `ENG-ProductLaunch-Alpha` | Project lead | Engineering | PMO | Approved partners only |
| `EXT-SALES-PartnerPortal-2025` | Sales lead | Sales team | — | Named partners (12 — review) |
| `APP-FIN-ExpenseApproval` | App owner | Finance approvers | — | No guest access |
| OneDrive — Finance project | File owner | Named collaborators | — | Approval required |

---

## Connection to PowerShell Administration

| Access review task | Lab script | Production equivalent |
|--------------------|------------|----------------------|
| Teams membership flags | `Get-M365TeamsInventory.ps1` | Graph `Get-MgGroupMember` |
| SharePoint sharing | `Get-SharePointSitesInventory.ps1` | `Get-PnPTenantSite` sharing capability |
| OneDrive sharing | `Get-OneDriveAccessReview.ps1` | SharePoint admin sharing reports |
| Consolidated risk | `Find-InactiveResources.ps1` | Combined Graph + admin exports |

---

## Related Documents

- [Governance Framework](governance-framework.md)
- [Security Review Checklist](security-review-checklist.md)
- [Incident and Escalation Runbook](incident-and-escalation-runbook.md)
- [Access Review Workflow](../workflows/access-review-workflow.md)
