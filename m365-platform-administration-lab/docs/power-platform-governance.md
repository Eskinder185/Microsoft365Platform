# Power Platform Governance

## Purpose

Power Platform governance defines how **Power Apps**, **Power Automate flows**, and related connectors are registered, reviewed, and monitored in Contoso Labs. Citizen developers can solve business problems quickly—but without governance, organizations accumulate:

- **Unmanaged Power Automate flows** sending data to unapproved endpoints
- **Risky connectors** (SQL, HTTP, custom) accessing production data without security review
- **Environment sprawl** with duplicate apps in the Default environment
- **Orphaned solutions** when makers leave and flows continue running

This document supports **security review**, **compliance support**, and **platform health** for low-code assets alongside Teams and SharePoint governance.

> **Lab scope:** Policies and inventory are simulated in `../data/power-platform-apps-inventory.csv` and `../scripts/Get-PowerPlatformInventory.ps1`. This does not claim production Power Platform admin center configuration experience.

---

## Governance Objectives

| Objective | Platform health outcome |
|-----------|-------------------------|
| Safe citizen development | Makers innovate within DLP and connector guardrails |
| Connector control | SQL/HTTP/custom connectors require security review |
| Documented ownership | Every app and flow has an active owner |
| Environment discipline | Production apps only in managed environments |
| Audit readiness | App review forms and inventory exports retained |

---

## Citizen Developer Risks and Lab Examples

| Risk | What goes wrong | Lab example |
|------|-----------------|-------------|
| Data exfiltration | Flow posts data to personal or unknown services | `APP-SALES-LeadSync` — HTTP connector |
| Over-permissioned connectors | SQL access to financial data | `APP-FIN-BudgetDashboard` — SQL Server |
| Shadow IT | App not registered or reviewed | `APP-UNKNOWN-LegacyTool` — owner Unknown |
| Orphaned automation | Owner departed; flow still runs | `APP-IT-PasswordResetPortal` — Inactive User |
| DLP violation | Business + consumer connector mix | `APP-MKT-SocialScheduler` — SharePoint + Twitter |
| Default environment production | No separation of dev/prod | `APP-UNKNOWN-LegacyTool` in Default |

---

## Environment Strategy

| Environment | Purpose | Who builds | Connector policy |
|-------------|---------|------------|------------------|
| **Developer** | Experimentation | Licensed makers | Restricted connectors |
| **Test / UAT** | Pre-production validation | Approved makers | Medium-risk connectors with attestation |
| **Production** | Business-critical solutions | Approved apps only | Strict DLP; security review complete |
| **Default** | Avoid for production | Redirect makers to Dev | Highest restriction recommended |

**Admin surface:** Power Platform admin center > Environments

---

## Connector Risk Tiers

| Tier | Examples | Security review | Registration |
|------|----------|-----------------|--------------|
| **Low** | SharePoint, Teams, Outlook, Forms | Standard inventory | App review form — sponsor only |
| **Medium** | Excel Online, Dataverse, approved HTTP endpoints | Owner attestation + IT inventory | Document endpoint URL |
| **High** | SQL Server, Azure Blob, unrestricted HTTP, custom connectors | **Security Team required** | Block promotion until approved |

**PowerShell lab flag:** `Get-PowerPlatformInventory.ps1` marks `RiskyConnector:SQL`, `RiskyConnector:HTTP`, etc.

### Lab connector inventory

| App | Connectors | Tier | Status |
|-----|------------|------|--------|
| `APP-FIN-ExpenseApproval` | SharePoint; Outlook | Low | Active |
| `APP-FIN-BudgetDashboard` | SharePoint; SQL Server | High | Security review required |
| `APP-SALES-LeadSync` | SharePoint; HTTP | High | Under Review |
| `APP-MKT-SocialScheduler` | SharePoint; Twitter | High (DLP) | Inactive — decommission |
| `APP-IT-TeamsProvisioner` | SharePoint; Teams; Graph | Medium | Active — IT-owned |

---

## DLP Policy Concepts

Data Loss Prevention in Power Platform groups connectors to prevent unsafe combinations.

| DLP concept | Application |
|-------------|-------------|
| Business group | SharePoint, Dataverse, SQL (approved) |
| Non-business group | Twitter, personal email connectors |
| Blocked group | Connectors explicitly denied |
| Per-environment | Stricter policies on Production than Developer |

**Lab violation:** `APP-MKT-SocialScheduler` combines SharePoint (business) with Twitter (non-business)—documented for decommission.

**Admin surface:** Power Platform admin center > Data policies > Data loss prevention

---

## App and Flow Ownership

### Ownership requirements

| Requirement | Power Apps | Power Automate |
|-------------|------------|----------------|
| Primary owner | Active employee | Active employee |
| Business sponsor | Department manager | Department manager |
| Business purpose in inventory | Required | Required |
| Security review status | Complete before Production | Complete for sensitive triggers |
| Naming standard | `APP-DEPT-Purpose` | `FLOW-DEPT-Trigger-Action` |

### Unmanaged flow example

`FLOW-IT-TeamsRequest-Provision` (documented in `../workflows/power-automate-approval-workflow.md`) is the **approved pattern** for request automation. Contrast with orphaned `APP-IT-PasswordResetPortal`—no valid owner, HTTP connector, security-sensitive function.

---

## Security Review Process

### When security review is required

- Production deployment or environment promotion
- SQL, HTTP, Azure, or custom connectors
- HR, Finance, Legal, or customer PII data
- App shared beyond a single team
- Annual re-certification

### Step-by-step

| Step | Actor | Action |
|------|-------|--------|
| 1 | Maker | Complete `../templates/power-platform-app-review-form.md` |
| 2 | Sponsor | Approve business purpose and audience |
| 3 | Platform Admin | Add to `power-platform-apps-inventory.csv` |
| 4 | Security Team | Complete checklist sections for connectors and data |
| 5 | Platform Admin | Promote to Production or return for remediation |
| 6 | Platform Admin | Schedule annual re-review |

**Checklist:** `security-review-checklist.md` — Power Platform Connectors, App Ownership, Flow Ownership sections.

---

## Approval Workflow Summary

```
Maker intake → Sponsor approval → IT inventory → Security review (if triggered)
    → Production promotion → Quarterly monitoring → Annual re-certification
```

| Step | Owner | Documentation standard |
|------|-------|------------------------|
| Intake | Maker | App review form |
| Sponsor | Manager | Email or ticket approval |
| Inventory | Platform Admin | CSV / admin center export |
| Security | Security Team | Signed checklist |
| Monitoring | Platform Admin | Monthly inventory script run |

---

## Monitoring and Platform Health

| Activity | Frequency | Method |
|----------|-----------|--------|
| App inventory export | Monthly | `Get-PowerPlatformInventory.ps1`; admin center analytics |
| Connector / DLP audit | Quarterly | DLP violation reports |
| Orphaned app scan | Quarterly | Match owners to Entra enabled users |
| Failed flow review | Monthly | Power Automate run history |
| Security re-certification | Annually | App review form |

---

## Power Automate Governance Notes

| Control | Requirement |
|---------|-------------|
| Naming | `FLOW-DEPT-Trigger-Action` — no default template names |
| Error handling | Failure notifications must not include sensitive data |
| Service flows | Use approved service principal or managed identity |
| HTTP actions | Security-approved endpoints only; document URL |
| Decommission | Disable flow when app owner departs |

**Lab workflow design:** `../workflows/power-automate-approval-workflow.md` — form trigger, manager approval, IT notification, SharePoint list logging.

---

## Related Documents

- [Governance Framework](governance-framework.md)
- [Naming Conventions](naming-conventions.md)
- [Security Review Checklist](security-review-checklist.md)
- [Power Automate Approval Workflow](../workflows/power-automate-approval-workflow.md)
- [Power Platform App Review Form](../templates/power-platform-app-review-form.md)
