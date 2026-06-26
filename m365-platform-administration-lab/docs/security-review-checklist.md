# Security Review Checklist

## Purpose

This checklist provides a **structured security review** for Microsoft 365 resources during:

- New Teams, SharePoint site, or Power Platform app provisioning
- Quarterly governance and access review cycles
- Incident-driven investigations
- Annual compliance audits

It supports **audit readiness** and **compliance support** by producing signed, repeatable evidence. Mark each item **Pass**, **Fail**, **N/A**, or **Exception** (with documented approval and expiration).

> **Lab use:** Apply this checklist to Contoso Labs sample resources in `../data/` and document findings in `../reports/sample-security-review-report.md`. This demonstrates review methodology—not live tenant assessment experience.

**Workloads covered:** Microsoft Teams, SharePoint Online, OneDrive, Power Platform (Power Apps, Power Automate), Entra ID authentication controls.

---

## How to Use This Checklist

| Step | Action |
|------|--------|
| 1 | Complete review metadata below |
| 2 | Work through each section for the resource in scope |
| 3 | Record Pass/Fail with notes; attach evidence (CSV row, screenshot, audit log) |
| 4 | Summarize findings by severity |
| 5 | Assign remediation owner and target date |
| 6 | Store completed checklist per documentation standards (12+ months) |

---

## Review Metadata

| Field | Value |
|-------|-------|
| Reviewer | |
| Review date | |
| Resource name / URL / app name | |
| Resource type | ☐ Team ☐ SharePoint ☐ OneDrive ☐ Power App ☐ Power Automate flow |
| Review type | ☐ New provisioning ☐ Quarterly ☐ Incident-driven ☐ Annual |
| Related ticket ID | |

---

## Authentication

| # | Check | Pass | Fail | N/A | Notes |
|---|-------|------|------|-----|-------|
| 1 | Users authenticate via Entra ID (no legacy auth) | ☐ | ☐ | ☐ | |
| 2 | Conditional Access blocks non-compliant sign-ins | ☐ | ☐ | ☐ | |
| 3 | Service accounts use managed identity or vault secrets | ☐ | ☐ | ☐ | |
| 4 | Shared credentials not used for Power Platform connections | ☐ | ☐ | ☐ | Fail example: `APP-IT-PasswordResetPortal` |

---

## Multi-Factor Authentication (MFA)

| # | Check | Pass | Fail | N/A | Notes |
|---|-------|------|------|-----|-------|
| 5 | MFA enforced for workforce users | ☐ | ☐ | ☐ | |
| 6 | MFA enforced for B2B guests | ☐ | ☐ | ☐ | |
| 7 | Privileged admin roles require MFA + compliant device | ☐ | ☐ | ☐ | |
| 8 | External sharing links require MFA where supported | ☐ | ☐ | ☐ | |

---

## Permissions and Least Privilege

| # | Check | Pass | Fail | N/A | Notes |
|---|-------|------|------|-----|-------|
| 9 | Least privilege — no unnecessary Owners | ☐ | ☐ | ☐ | |
| 10 | No broad "Everyone" on sensitive sites | ☐ | ☐ | ☐ | |
| 11 | Security groups used where practical | ☐ | ☐ | ☐ | |
| 12 | Permissions match access matrix | ☐ | ☐ | ☐ | See `access-control-guidelines.md` |
| 13 | Departed users removed from Teams and groups | ☐ | ☐ | ☐ | |

**Lab fail examples:** `EXT-SALES-PartnerPortal-2025` (12 guests); duplicate Finance Teams with overlapping membership.

---

## Data Protection

| # | Check | Pass | Fail | N/A | Notes |
|---|-------|------|------|-----|-------|
| 14 | Sensitivity labels on confidential content | ☐ | ☐ | ☐ | |
| 15 | DLP active for M365 and Power Platform | ☐ | ☐ | ☐ | |
| 16 | No credentials in plain text in files or flows | ☐ | ☐ | ☐ | |
| 17 | Retention labels per compliance requirements | ☐ | ☐ | ☐ | |
| 18 | Encryption at rest/in transit (platform default) | ☐ | ☐ | ☐ | |

---

## External Sharing (SharePoint / OneDrive)

| # | Check | Pass | Fail | N/A | Notes |
|---|-------|------|------|-----|-------|
| 19 | External sharing limited to policy | ☐ | ☐ | ☐ | |
| 20 | External sites use `EXT-` naming prefix | ☐ | ☐ | ☐ | Fail: `SALES-ContosoDeal-2024`, `temp-site` |
| 21 | Sharing links have expiration | ☐ | ☐ | ☐ | |
| 22 | "Anyone" links restricted for sensitive workloads | ☐ | ☐ | ☐ | |

**Lab Critical examples:** `temp-site`, `SharedDocuments-Old` — sharing on, owner Unknown.

---

## Guest Access (Teams / SharePoint)

| # | Check | Pass | Fail | N/A | Notes |
|---|-------|------|------|-----|-------|
| 23 | Each guest has sponsor and business justification | ☐ | ☐ | ☐ | |
| 24 | Guest count reviewed (flag if > 5 per Team) | ☐ | ☐ | ☐ | Fail: 12 guests on partner portal Team |
| 25 | Guest access reviewed in last 90 days | ☐ | ☐ | ☐ | |
| 26 | Guests cannot enumerate directory | ☐ | ☐ | ☐ | Entra setting |

---

## Power Platform Connectors

| # | Check | Pass | Fail | N/A | Notes |
|---|-------|------|------|-----|-------|
| 27 | Connectors documented in inventory | ☐ | ☐ | ☐ | |
| 28 | High-risk connectors approved by Security | ☐ | ☐ | ☐ | SQL, HTTP, custom |
| 29 | DLP prevents business + non-business connector mix | ☐ | ☐ | ☐ | Fail: Twitter + SharePoint |
| 30 | No consumer email connectors in production | ☐ | ☐ | ☐ | |

**Lab apps to review:** `APP-UNKNOWN-LegacyTool`, `APP-FIN-BudgetDashboard`, `APP-SALES-LeadSync`.

---

## App Ownership (Power Apps)

| # | Check | Pass | Fail | N/A | Notes |
|---|-------|------|------|-----|-------|
| 31 | Primary owner is active employee | ☐ | ☐ | ☐ | Fail: Inactive User, Unknown |
| 32 | Business purpose documented | ☐ | ☐ | ☐ | |
| 33 | Secondary owner for production apps | ☐ | ☐ | ☐ | |
| 34 | App registered in organizational inventory | ☐ | ☐ | ☐ | |

---

## Flow Ownership (Power Automate)

| # | Check | Pass | Fail | N/A | Notes |
|---|-------|------|------|-----|-------|
| 35 | Flow owner documented and reachable | ☐ | ☐ | ☐ | |
| 36 | Service flows use approved service principal | ☐ | ☐ | ☐ | |
| 37 | Failure notifications exclude sensitive data | ☐ | ☐ | ☐ | |
| 38 | Orphaned flows identified and remediated | ☐ | ☐ | ☐ | |

**Approved pattern:** `FLOW-IT-TeamsRequest-Provision` in workflow documentation.

---

## Audit Logging

| # | Check | Pass | Fail | N/A | Notes |
|---|-------|------|------|-----|-------|
| 39 | Microsoft 365 Unified Audit Log enabled | ☐ | ☐ | ☐ | |
| 40 | SharePoint/OneDrive events retained per policy | ☐ | ☐ | ☐ | |
| 41 | Power Platform analytics enabled | ☐ | ☐ | ☐ | |
| 42 | Admin role changes logged (PIM preferred) | ☐ | ☐ | ☐ | |

---

## Sensitive Data Exposure

| # | Check | Pass | Fail | N/A | Notes |
|---|-------|------|------|-----|-------|
| 43 | No improperly shared PII/financial data | ☐ | ☐ | ☐ | |
| 44 | SensitiveDataFlag users reviewed | ☐ | ☐ | ☐ | Dana Kim, Drew Martinez |
| 45 | External sharing count within threshold | ☐ | ☐ | ☐ | |
| 46 | Classification matches sharing level | ☐ | ☐ | ☐ | |

---

## Retention and Compliance Support

| # | Check | Pass | Fail | N/A | Notes |
|---|-------|------|------|-----|-------|
| 47 | Retention labels on regulated content | ☐ | ☐ | ☐ | |
| 48 | Legal hold checked before deletion | ☐ | ☐ | ☐ | `SharedDocuments-Old` |
| 49 | Archival documented for inactive resources | ☐ | ☐ | ☐ | |
| 50 | Deletion aligned with records management | ☐ | ☐ | ☐ | |

---

## Incident Escalation Readiness

| # | Check | Pass | Fail | N/A | Notes |
|---|-------|------|------|-----|-------|
| 51 | Incident contacts documented | ☐ | ☐ | ☐ | `incident-and-escalation-runbook.md` |
| 52 | Escalation path defined for sharing violations | ☐ | ☐ | ☐ | |
| 53 | Security notified for high-severity findings | ☐ | ☐ | ☐ | |
| 54 | Post-incident review scheduled for Critical events | ☐ | ☐ | ☐ | |

---

## Findings Summary

| Severity | Count | Example lab finding | Remediation owner | Target date |
|----------|-------|---------------------|-------------------|-------------|
| Critical | | `temp-site` — external sharing, no owner | Platform Admin | |
| High | | `APP-FIN-BudgetDashboard` — SQL connector | Security Team | |
| Medium | | `FIN-Budget-Team` duplicate workspace | Finance owner | |
| Low | | Naming non-compliance without exposure | Owner | |

**Reviewer signature:** _________________________ **Date:** _____________

---

## Related Documents

- [Governance Framework](governance-framework.md)
- [Incident and Escalation Runbook](incident-and-escalation-runbook.md)
- [Sample Security Review Report](../reports/sample-security-review-report.md)
