# Documentation Index

Governance and operational documentation for the **Microsoft 365 Platform Administration Lab** (fictional **Contoso Labs** tenant).

> All policies, users, and findings are sample lab content for portfolio and interview use.

---

## Start Here

| Audience | Start with |
|----------|------------|
| Recruiter / hiring manager | [../README.md](../README.md) → [../FINAL_PROJECT_REVIEW.md](../FINAL_PROJECT_REVIEW.md) → [interview-talking-points.md](interview-talking-points.md) |
| New platform admin | [governance-framework.md](governance-framework.md) → [admin-runbook.md](admin-runbook.md) |
| Security / compliance reviewer | [security-review-checklist.md](security-review-checklist.md) → [../reports/sample-security-review-report.md](../reports/sample-security-review-report.md) |
| Citizen developer / maker | [power-platform-governance.md](power-platform-governance.md) → [../templates/power-platform-app-review-form.md](../templates/power-platform-app-review-form.md) |

---

## Core Governance

| Document | Purpose |
|----------|---------|
| [governance-framework.md](governance-framework.md) | Scope, roles, principles, approvals, escalation |
| [naming-conventions.md](naming-conventions.md) | Teams, SharePoint, Power Platform, groups |
| [lifecycle-management.md](lifecycle-management.md) | Creation through archival/deletion; review schedule |
| [access-control-guidelines.md](access-control-guidelines.md) | Least privilege, MFA, RBAC, guests, sharing |
| [power-platform-governance.md](power-platform-governance.md) | Environments, DLP, connectors, app review |

---

## Operations and Security

| Document | Purpose |
|----------|---------|
| [admin-runbook.md](admin-runbook.md) | Quarterly inventory review procedures |
| [security-review-checklist.md](security-review-checklist.md) | 54-point review for audits and provisioning |
| [incident-and-escalation-runbook.md](incident-and-escalation-runbook.md) | Severity matrix, scenarios, documentation |
| [interview-talking-points.md](interview-talking-points.md) | STAR narrative, Q&A, recruiter guidance |

---

## Related Folders

| Folder | Contents |
|--------|----------|
| [../workflows/](../workflows/) | Team/site requests, Power Automate approvals, access reviews |
| [../templates/](../templates/) | Request forms and review templates |
| [../scripts/](../scripts/) | PowerShell inventory scripts (simulation mode) |
| [../data/](../data/) | Sample CSV inventories |
| [../reports/](../reports/) | Sample governance and security findings |

---

## Lab Conventions

- **Tenant name:** Contoso Labs (`contoso.sharepoint.com` in sample URLs)
- **Inactivity threshold:** 180 days (configurable in scripts)
- **Guest risk threshold:** More than 5 guests per Team
- **External sharing risk:** Sites with sharing enabled but no `EXT-` prefix
- **Owner invalid values:** `Unknown`, `Inactive User`
