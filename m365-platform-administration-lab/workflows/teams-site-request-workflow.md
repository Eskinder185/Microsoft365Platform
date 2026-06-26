# Teams and SharePoint Site Request Workflow

**Workflow ID:** M365-WF-001  
**Owner:** Platform Administration Team  
**SLA:** 5 business days (standard) | 10 business days (external sharing or security review)

---

## 1. Purpose

Provide a controlled, auditable path for business users to request new Microsoft Teams workspaces and SharePoint Online sites. This workflow ensures every new workspace has a valid owner, follows naming conventions, receives appropriate security review, and is enrolled in lifecycle monitoring before it enters production use.

---

## 2. Trigger

| Trigger type | Description |
|--------------|-------------|
| **Primary** | User submits `templates/new-team-request-form.md` or `templates/sharepoint-site-request-form.md` via IT service portal, Microsoft Form, or email to platform-admin@contosolabs.example |
| **Secondary** | Manager or department lead requests provisioning on behalf of a project team |
| **Automated** | Power Automate flow `FLOW-IT-TeamsRequest-Provision` creates a tracker item when a Form response is received (see [power-automate-approval-workflow.md](power-automate-approval-workflow.md)) |

---

## 3. Required Inputs

| Input | Team request | Site-only request |
|-------|--------------|-----------------|
| Requestor name and email | Required | Required |
| Department | Required | Required |
| Business purpose / justification | Required | Required |
| Proposed name (naming convention) | Required | Required |
| Primary owner | Required | Required |
| Backup owner | Required if external sharing or confidential data | Required if external sharing |
| Members or security groups | Required | Required |
| Guest access needed (Yes/No + justification) | Required | Required |
| External sharing needed (Yes/No) | Required | Required |
| Data sensitivity classification | Required | Required |
| Retention requirement | Required | Required |
| Expected duration (project vs ongoing) | Required | Required |
| Security review required (auto-flagged or declared) | Conditional | Conditional |

---

## 4. Approver Roles

| Role | Responsibility | Typical actor |
|------|----------------|---------------|
| **Requestor** | Submits accurate information; accepts ownership duties | Business user or project lead |
| **Manager** | Validates business need, budget alignment, and naming prefix | Requestor's direct manager |
| **Platform Administrator** | Naming compliance, duplicate check, template selection, provisioning | IT Platform Admin team |
| **Security Team** | Reviews external sharing, guest access, and sensitive data exposure | Information Security |
| **Compliance** | Consulted for regulated data, legal hold, or retention exceptions | Compliance / Legal liaison |

---

## 5. IT Review Steps

1. **Validate ticket completeness** — confirm all required form fields are populated.
2. **Naming convention check** — compare proposed name to `docs/naming-conventions.md` (e.g., `FIN-BudgetPlanning-2025`, `EXT-SALES-PartnerPortal-2025`, `FAC-BuildingMaintenance-2025`).
3. **Duplicate inventory search** — run `Get-M365TeamsInventory.ps1` / `Get-SharePointSitesInventory.ps1` or search admin centers for similar workspaces.
   - Example: reject `FINANCE BUDGET TEAM` when `FIN-BudgetPlanning-2025` already exists.
   - Example: return `test team 123` to requester with compliant name guidance.
4. **Select site/Team template** — Team site, communication site, or project site based on use case.
5. **Assign default policies** — sharing policy, sensitivity label, retention label.
6. **Determine security review requirement** — flag if guests, external sharing, or Finance/HR/Legal data involved.
7. **Provision resource** — Teams Admin Center, SharePoint Admin Center, or scripted Graph/PnP provisioning.
8. **Assign owners** — primary and backup owner in Entra ID / SharePoint site collection admins.
9. **Update inventory** — add row to governance inventory or CMDB.
10. **Schedule lifecycle check-in** — 30-day review; add to quarterly access review calendar.

---

## 6. Security Review Steps

**Required when any of the following apply:**

- External sharing requested
- Guest users expected (any count)
- Data sensitivity = Confidential or Regulated
- Department is Finance, HR, or Legal
- Site will store customer PII or payment data

**Security review checklist:**

1. Confirm business justification for external collaboration.
2. Validate `EXT-` prefix applied when external sharing is enabled.
3. Review guest invitation policy and sponsor accountability.
4. Confirm sensitivity label and DLP policy coverage.
5. Approve, approve with conditions, or reject with documented reason.
6. Log decision in request tracker and security review evidence folder.

---

## 7. Documentation Requirements

| Document | Retention | Storage location |
|----------|-----------|------------------|
| Completed request form (signed) | 3 years | IT Service Management ticket attachment |
| Manager approval record | 3 years | Ticket + SharePoint tracker list |
| Security review decision (if applicable) | 3 years | Security review library |
| Provisioning confirmation (URL, owners) | Life of resource + 1 year | CMDB / inventory CSV |
| Owner responsibilities acknowledgment | 3 years | Email archive or ticket |
| 30-day lifecycle check-in record | 3 years | `templates/lifecycle-review-template.md` |

---

## 8. Completion Criteria

All of the following must be true before the request is closed:

- [ ] Manager approval recorded
- [ ] IT platform review completed (naming, duplicate check, template)
- [ ] Security review completed or formally waived with documented reason
- [ ] Team and/or SharePoint site provisioned and accessible to approved members
- [ ] Primary and backup owner assigned and notified
- [ ] Resource added to governance inventory
- [ ] 30-day lifecycle review scheduled
- [ ] Requester receives welcome email with governance links
- [ ] Ticket status = `Closed — Active Monitoring`

---

## 9. Escalation Path

| Condition | Escalation action | Target | Timeline |
|-----------|-------------------|--------|----------|
| Manager no response | Reminder email, then escalate | Manager's director | Day 3 / Day 5 |
| Security review delayed | Notify Security lead | Security Team lead | Day 5 |
| Duplicate workspace dispute | Facilitate merge decision | Department heads + Platform Admin | Day 7 |
| Provisioning failure | Open incident ticket | Platform Admin on-call | Same day |
| External sharing without approval | Restrict sharing immediately | Security Team (P2) | Same day |
| Requestor disputes rejection | Review appeal | IT Manager | 3 business days |

See `docs/incident-and-escalation-runbook.md` for severity definitions.

---

## 10. Example Scenario

**Scenario:** Sales manager Taylor Brooks requests a partner collaboration workspace for the Contoso deal renewal.

| Field | Value |
|-------|-------|
| Requestor | Taylor Brooks |
| Department | Sales |
| Proposed name | `EXT-SALES-PartnerPortal-2025` |
| Business purpose | Secure document exchange with three partner organizations during Q3 renewal |
| Data sensitivity | Confidential |
| Guest access | Yes — up to 12 partner users |
| External sharing | Yes |
| Primary owner | Taylor Brooks |
| Backup owner | Sales director |

**Workflow path:**

1. Taylor submits `new-team-request-form.md` via IT portal.
2. Sales director approves within 2 days.
3. Platform Admin confirms `EXT-` prefix, finds no duplicate, flags security review.
4. Security approves with condition: quarterly guest attestation required.
5. IT provisions Team + SharePoint site; assigns Taylor and backup owner.
6. Resource added to inventory; 30-day and quarterly reviews scheduled.
7. Ticket closed — active monitoring.

**Contrast — rejected example:** A user submits `test team 123` with owner `Unknown` and no business justification. IT returns the request on day 1 for compliant naming and named owner.

---

## Status Definitions

| Status | Meaning |
|--------|---------|
| Submitted | Awaiting manager approval |
| Manager Approved | Awaiting IT review |
| IT Approved | Awaiting security review (if required) or provisioning |
| Security Approved | Cleared for provisioning |
| Provisioned | Resource created |
| Owner Assigned | Governance handoff complete |
| Rejected | Request denied with reason |
| Returned to Requester | More information needed |
| Closed — Active Monitoring | All completion criteria met |

---

## RACI Summary

| Step | Requester | Manager | Platform Admin | Security |
|------|-----------|---------|----------------|----------|
| Submit request | R | I | I | I |
| Manager approval | C | A/R | I | I |
| IT review | C | I | A/R | C |
| Security review | I | I | C | A/R |
| Provisioning | I | I | A/R | I |
| Owner assignment | C | C | A/R | I |
| Lifecycle scheduling | I | I | A/R | I |

*R = Responsible, A = Accountable, C = Consulted, I = Informed*

---

## Related Documents

- [Power Automate Approval Workflow](power-automate-approval-workflow.md)
- [Workflow Diagrams](workflow-diagrams.md)
- [New Team Request Form](../templates/new-team-request-form.md)
- [SharePoint Site Request Form](../templates/sharepoint-site-request-form.md)
- [Governance Framework](../docs/governance-framework.md)
- [Naming Conventions](../docs/naming-conventions.md)
