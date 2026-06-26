# Microsoft 365 Governance Framework

## Purpose

This document defines the **governance operating model** for **Contoso Labs**, a fictional enterprise tenant used in this portfolio lab. It answers four questions platform teams are expected to answer in any Microsoft 365 environment:

1. **Who** is accountable for each Teams workspace, SharePoint site, OneDrive sharing pattern, and Power Platform solution?
2. **How** are new resources requested, approved, and provisioned?
3. **When** are lifecycle reviews, access reviews, and security reviews performed?
4. **What** happens when ownership, sharing, or compliance requirements are not met?

This is a **lab-designed framework** based on common enterprise patterns. It is not a claim of production implementation experience. It demonstrates the documentation standards a platform administrator or governance analyst would produce.

**Primary workloads:** Microsoft Teams, SharePoint Online, OneDrive for Business, Power Platform (Power Apps, Power Automate), with PowerShell used for inventory and review automation concepts.

---

## Platform Health Goals

| Goal | Platform health indicator | Lab example |
|------|---------------------------|-------------|
| Reduce sprawl | Duplicate workspaces identified and merged | `FIN-Budget-Team` vs `FIN-BudgetPlanning-2025` |
| Ensure ownership | Zero resources without active owner > 30 days | `test team 123` — owner `Unknown` |
| Protect data | External sharing aligned to policy | `temp-site` — sharing on, no `EXT-` prefix |
| Support compliance | Review evidence retained for audit readiness | Quarterly access review templates |
| Enable safe innovation | Citizen apps reviewed before production | `APP-FIN-BudgetDashboard` — SQL connector |
| Operational efficiency | Repeatable runbooks and scripted inventory | `scripts/Find-InactiveResources.ps1` |

---

## Administrative Surfaces

Platform administrators implement this framework using standard Microsoft 365 admin experiences:

| Admin center | Governance use |
|--------------|----------------|
| **Microsoft 365 admin center** | User lifecycle, group membership, service health |
| **Microsoft Entra admin center** | MFA, Conditional Access, guest settings, access reviews |
| **Teams admin center** | Guest access policies, app policies, usage reports |
| **SharePoint admin center** | Site lifecycle, sharing policies, storage, ownership |
| **Power Platform admin center** | Environments, DLP policies, connector inventory |
| **Microsoft Purview** | Sensitivity labels, DLP, audit log, eDiscovery alignment |

**PowerShell / Graph (production):** Inventory scripts in `../scripts/` simulate exports that would come from Microsoft Graph, PnP PowerShell, and Power Platform admin APIs.

---

## Scope

| In scope | Out of scope (this lab) |
|----------|-------------------------|
| Microsoft Teams workspaces | Exchange Online mailbox governance |
| SharePoint Online sites | Full Entra ID tenant build-out |
| OneDrive sharing and access review | Intune / endpoint management |
| Power Apps and Power Automate governance | Azure infrastructure outside Power Platform |

---

## Roles and Responsibilities

| Role | Accountability | Key deliverables |
|------|----------------|------------------|
| **Platform Administrator** | Tenant hygiene, provisioning, inventory, escalation | Runbooks, CSV/script reports, lifecycle scheduling |
| **Team Owner** | Membership, guests, channel purpose, lifecycle response | Completed access and lifecycle review forms |
| **Site Owner (SharePoint)** | Permissions, content structure, sharing within policy | Site permission attestation |
| **Security Team** | High-risk sharing, connectors, incident response | Security review sign-off, exception documentation |
| **Compliance Team** | Retention, legal hold, audit evidence | Archival/deletion approval |
| **Business User / Maker** | Justified requests, accurate ownership data | Request forms, app review forms |
| **Citizen Developer** | Build within guardrails; register apps and flows | `templates/power-platform-app-review-form.md` |

---

## Governance Principles

| Principle | What it means in practice |
|-----------|---------------------------|
| **Least privilege** | Default to Member, not Owner; limit guest access; remove departed users promptly |
| **Documented ownership** | Every resource has a named, reachable primary owner in inventory |
| **Lifecycle management** | Resources pass 30/90/180-day and annual reviews—not "create and forget" |
| **Naming standards** | Predictable names support reporting, deduplication, and automation |
| **Periodic review** | Quarterly access reviews; scripted inactive resource scans |
| **Security by design** | Security review at creation for external sharing and risky connectors |
| **Audit readiness** | Decisions documented in tickets, forms, and governance reports |
| **Compliance support** | Retention and legal hold checked before deletion |

---

## New Resource Approval Process

### Process overview

```
Request → Manager approval → IT platform review → Security review (if required)
    → Provisioning → Owner assignment → Lifecycle schedule → Inventory update
```

### Step-by-step procedure

| Step | Actor | Action | Documentation standard |
|------|-------|--------|------------------------|
| 1 | Business user | Submit `templates/new-team-request-form.md` or SharePoint site form | Ticket ID, business justification |
| 2 | Manager | Approve business need; confirm department | Approval timestamp in ticket |
| 3 | Platform Admin | Validate naming; search for duplicates; select template | Duplicate check notes |
| 4 | Security Team (if triggered) | Review external sharing, guests, or sensitive data | Security checklist excerpt |
| 5 | Platform Admin | Provision Team/site in Teams or SharePoint admin center | URL, creation date |
| 6 | Platform Admin | Assign primary + secondary owner; add to inventory | Owner recorded in CSV/CMDB |
| 7 | Platform Admin | Schedule 30-day lifecycle check-in | Calendar / ticket follow-up |

### When security review is required

- External sharing requested
- Any guest users expected
- HR, Finance, Legal, or customer data involved
- Power Platform app uses SQL, HTTP, Azure, or custom connectors

**Lab example:** `SALES-ContosoDeal-2024` — external sharing enabled without `EXT-` prefix; status `Under Review`.

---

## Ownership Requirements

| Requirement | Standard |
|-------------|----------|
| Primary owner | Active employee; accountable for access control and lifecycle |
| Secondary owner | Required for external-facing or business-critical resources |
| Response SLA | 10 business days for lifecycle or access review requests |
| Departure | Manager assumes interim ownership until reassigned |
| Orphaned resource | Remediate within 30 days — assign owner, archive, or delete |

**Lab examples of ownership failure:**

| Resource | Owner | Risk |
|----------|-------|------|
| `test team 123` | Unknown | No one attests membership or deletes workspace |
| `PROJ-LegacyMigration` | Inactive User | 2 guests remain; external sharing on backing site |
| `APP-IT-PasswordResetPortal` | Inactive User | HTTP connector in production |

---

## Review Frequency and Platform Health Cadence

| Review type | Frequency | Responsible | Output |
|-------------|-----------|-------------|--------|
| New resource check-in | 30 days after creation | Platform Admin + Owner | Lifecycle form |
| Active use review | 90 days | Owner | Continuation or archive decision |
| Inactive resource scan | 180 days | Platform Admin | `Find-InactiveResources.ps1` report |
| Access review | Quarterly | Owners + Security | `templates/access-review-template.md` |
| Power Platform security review | On change + annually | Security Team | App review form |
| Annual governance audit | Annually | Platform Admin + Compliance | Governance review report |

---

## Escalation Path

| Trigger | Escalation path | Reference |
|---------|-----------------|-----------|
| Owner non-responsive (10+ days) | Platform Admin → Manager | `lifecycle-management.md` |
| External sharing policy violation | Platform Admin → Security Team | `incident-and-escalation-runbook.md` |
| Sensitive data in OneDrive/SharePoint | Owner → Security → Compliance | `access-control-guidelines.md` |
| Orphaned resource with data risk | Platform Admin → HR/Manager → Security | `admin-runbook.md` |
| Power Platform DLP / connector violation | Maker → Security → Platform Admin | `power-platform-governance.md` |
| P1 security incident | Security → Compliance/Legal | `incident-and-escalation-runbook.md` |

---

## Connection to Lab Artifacts

| Framework topic | Lab artifact |
|-----------------|--------------|
| Inventory and ownership | `../data/teams-inventory.csv`, `../data/sharepoint-sites-inventory.csv` |
| OneDrive access control | `../data/onedrive-access-review.csv` |
| Power Platform governance | `../data/power-platform-apps-inventory.csv` |
| Automated review | `../scripts/Get-M365TeamsInventory.ps1`, `../scripts/Find-InactiveResources.ps1` |
| Approval workflow | `../workflows/teams-site-request-workflow.md`, `../workflows/power-automate-approval-workflow.md` |
| Sample findings | `../reports/sample-governance-review-report.md` |

---

## Related Documents

- [Naming Conventions](naming-conventions.md)
- [Lifecycle Management](lifecycle-management.md)
- [Access Control Guidelines](access-control-guidelines.md)
- [Power Platform Governance](power-platform-governance.md)
- [Security Review Checklist](security-review-checklist.md)
- [Admin Runbook](admin-runbook.md)
- [Incident and Escalation Runbook](incident-and-escalation-runbook.md)
