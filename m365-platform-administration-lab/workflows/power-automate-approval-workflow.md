# Power Automate Approval Workflow

**Workflow ID:** M365-WF-002  
**Flow name:** `FLOW-IT-TeamsRequest-Provision`  
**Type:** Design document for lab/portfolio use — adapt connectors and IDs for your tenant

---

## 1. Purpose

Automate the intake, approval routing, logging, and notification steps for Microsoft Team and SharePoint site requests. This flow reduces manual ticket handling, enforces consistent approval order (manager before IT), and creates an auditable record in a SharePoint tracking list for every submission.

---

## 2. Trigger

| Trigger | Configuration |
|---------|---------------|
| **Connector** | Microsoft Forms — *When a new response is submitted* |
| **Form** | New Team Request Form (maps to `templates/new-team-request-form.md`) |
| **Alternate trigger** | SharePoint list item created in `M365-Request-Tracker` (for portal integrations) |

---

## 3. Required Inputs

Captured from the Form and stored as flow variables:

| Form field | Flow variable | Used for |
|------------|---------------|----------|
| Requestor name | `RequesterName` | Notifications, logging |
| Requestor email | `RequesterEmail` | Approval routing, confirmation |
| Department | `Department` | IT review, naming prefix validation |
| Proposed Team/site name | `ProposedName` | Approval title, duplicate check |
| Business purpose | `BusinessPurpose` | Manager and Security review |
| Data sensitivity | `DataSensitivity` | Security review flag |
| Guest access needed | `GuestsRequired` | Security review flag |
| External sharing needed | `ExternalSharing` | Security review flag |
| Primary owner | `PrimaryOwner` | Provisioning handoff |
| Backup owner | `BackupOwner` | Provisioning handoff |
| Retention requirement | `Retention` | IT policy assignment |

**Computed variables:**

- `RequestId` — `concat('REQ-', formatDateTime(utcNow(), 'yyyyMMdd'), '-', substring(guid(), 0, 8))`
- `RequiresSecurityReview` — `true` if guests = Yes OR external sharing = Yes OR sensitivity = Confidential/Regulated OR department in (Finance, HR, Legal)

---

## 4. Approver Roles

| Stage | Approver | Approval type | Timeout |
|-------|----------|---------------|---------|
| Stage 1 | Requestor's manager | Approve / Reject — first to respond | 5 business days |
| Stage 2 (conditional) | Security Team shared mailbox or group | Approve / Reject — first to respond | 5 business days |
| Post-approval | Platform Admin team | Manual provisioning (not an approval step) | Per SLA |

---

## 5. IT Review Steps

After manager approval, the flow notifies IT. Platform Administrators complete these steps **outside the flow** (manual or separate automation):

1. Receive Teams channel post and email notification from the flow.
2. Open request in `M365-Request-Tracker` SharePoint list.
3. Validate proposed name against naming conventions.
4. Search inventory for duplicates (e.g., `FIN-Budget-Team` vs `FIN-BudgetPlanning-2025`).
5. Confirm owner and backup owner are valid Entra ID users.
6. Select Team/site template and retention label.
7. Provision workspace in admin center or via approved script.
8. Update tracker status to `Provisioned` and paste site/Team URL.
9. Send owner responsibilities email to primary and backup owner.

---

## 6. Security Review Steps

When `RequiresSecurityReview = true`, the flow starts a second approval before IT notification:

1. **Assign to Security Team** with request details, sensitivity, guest count, and external sharing flag.
2. Security validates:
   - `EXT-` prefix if external sharing enabled
   - Guest sponsor and business justification
   - DLP and sensitivity label coverage
3. **On approve:** flow continues to IT notification and logging.
4. **On reject:** flow emails requester with comments; updates list status to `Rejected`; terminates.

---

## 7. Documentation Requirements

| Artifact | Created by | Location |
|----------|------------|----------|
| Form response (raw) | Microsoft Forms | Forms response export |
| Tracker list item | Power Automate | SharePoint `M365-Request-Tracker` |
| Approval history | Approvals connector | Microsoft 365 compliance / audit |
| Request ID | Flow variable | Embedded in all emails and list items |
| Provisioning confirmation | Platform Admin (manual) | Tracker list — `ProvisionedDate`, `ResourceURL` columns |

**Recommended tracker list columns:** Title (Request ID), ProposedName, Requester, Department, Status, SubmittedDate, ManagerApprovedDate, SecurityReviewRequired, SecurityApprovedDate, ProvisionedDate, ResourceURL, Notes.

---

## 8. Completion Criteria

| Criterion | How verified |
|-----------|--------------|
| Form submitted successfully | Flow run status = Succeeded |
| Manager approval recorded | Approval connector output stored in list |
| Security approval completed or skipped | `SecurityReviewRequired` = No, or approval date populated |
| IT notified | Teams message and email sent (check flow run history) |
| Tracker item created | Item exists in SharePoint list with status `Approved — Pending Provisioning` |
| Requester notified | Confirmation email sent with Request ID |
| *(Production)* Resource provisioned | Tracker status = `Provisioned`; URL populated |

---

## 9. Escalation Path

| Condition | Flow action | Human escalation |
|-----------|-------------|------------------|
| Manager approval timeout (5 days) | Send reminder via Outlook | IT contacts manager's director on day 7 |
| Security approval timeout (5 days) | Send reminder to Security Team | Security lead notified on day 7 |
| SharePoint list write failure | Retry 3x; alert flow owner | Platform Admin creates manual ticket |
| Invalid proposed name detected (manual IT step) | N/A | IT returns request; updates list to `Returned to Requester` |
| Flow run failure | Power Automate failure notification | Flow owner investigates within 1 business day |

---

## 10. Example Scenario

**Input:** Jordan Lee (HR) submits a Form response for `HR-NewHire-Onboarding` — ongoing department Team, no guests, Internal data sensitivity.

| Step | Result |
|------|--------|
| Trigger fires | `RequestId = REQ-20260626-a1b2c3d4` |
| `RequiresSecurityReview` | `false` (no guests, no external sharing, Internal data) |
| Manager approval | Approved by HR director in 1 day |
| Security branch | Skipped |
| IT notification | Posted to `#platform-admin-requests` Teams channel |
| SharePoint log | List item created — status `Approved — Pending Provisioning` |
| Requester email | "Your Team request HR-NewHire-Onboarding has been approved. IT will provision within 5 business days." |

**Contrast — security path:** Taylor Brooks requests `SALES-ContosoDeal-2024` with external sharing and 8 guests. `RequiresSecurityReview = true`. Security must approve before IT is notified. In the lab inventory, this Team remains `Under Review` until guest attestation is complete.

---

## Flow Step Reference

```
Trigger (Forms)
  → Initialize variables (RequestId, RequiresSecurityReview)
  → Start manager approval
      → If rejected: email requester, update list, terminate
      → If approved:
          → If RequiresSecurityReview: start security approval
              → If rejected: email requester, terminate
          → Notify IT (Teams + email)
          → Create SharePoint tracker item
          → Email requester confirmation
          → [Optional] Call provisioning automation
```

---

## Error Handling

| Error | Action |
|-------|--------|
| Approval timeout | Reminder email; escalate to IT after 7 days |
| SharePoint list write failure | Retry 3x; alert flow owner |
| Invalid proposed name | IT returns to requester via manual step |
| Connector throttling | Built-in retry policy; monitor run history |

---

## Monitoring

- Review flow run history weekly in Power Automate admin center.
- Track failed runs for `FLOW-IT-TeamsRequest-Provision`.
- Include flow SLA metrics in quarterly Power Platform governance review (`Get-PowerPlatformInventory.ps1`).

---

## Related Documents

- [Teams Site Request Workflow](teams-site-request-workflow.md)
- [Workflow Diagrams](workflow-diagrams.md)
- [New Team Request Form](../templates/new-team-request-form.md)
- [Power Platform Governance](../docs/power-platform-governance.md)
