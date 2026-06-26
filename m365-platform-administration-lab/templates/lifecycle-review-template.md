# Lifecycle Review Template

```
╔══════════════════════════════════════════════════════════════════╗
║  CONTOSO LABS — INTERNAL IT USE ONLY                             ║
║  Form ID: M365-LC-REV-001  |  Version: 2.0  |  Rev: 2026-06    ║
╚══════════════════════════════════════════════════════════════════╝
```

**Used for:** 30-day, 90-day, 180-day, and annual resource reviews | Inactive resource remediation

---

## Section A — Resource Information

| Field | Response |
|-------|----------|
| Resource name | |
| Resource type | ☐ Team ☐ SharePoint site ☐ Power App ☐ OneDrive |
| **Department** | |
| **Owner** (primary) | |
| **Backup owner** | |
| Created date | |
| Last activity date | |
| Days inactive *(IT use)* | |
| Review type | ☐ 30-day ☐ 90-day ☐ 180-day ☐ Annual ☐ Inactive remediation |
| **Review date** | |

---

## Section B — Business Purpose and Membership

**Business purpose** *(is ongoing need documented?)*:




| Field | Response |
|-------|----------|
| **Members** (count and summary) | |
| **Guest access needed** | ☐ No ☐ Yes — count: ___ — justified: ☐ Yes ☐ No |
| **External sharing needed** | ☐ No ☐ Yes — compliant (`EXT-` prefix): ☐ Yes ☐ No ☐ N/A |
| **Data sensitivity** | ☐ Public ☐ Internal ☐ Confidential ☐ Regulated |
| **Retention requirement** | ☐ Standard ☐ Extended ☐ Legal hold ☐ None (eligible for delete) |
| **Security review required** | ☐ No ☐ Yes ☐ Completed — date: ___ |
| Current status | ☐ Active ☐ Inactive ☐ Under Review |
| Storage used *(if applicable)* | |

---

## Section C — Business Need Assessment

**Is the business purpose still valid?**

☐ Yes — describe ongoing need:




☐ No — resource is no longer required

**Duplicate or overlapping resource?**

☐ No ☐ Yes — duplicate name: _________________________ *(e.g., `FIN-Budget-Team` vs `FIN-BudgetPlanning-2025`)*

---

## Section D — Ownership Confirmation

- [ ] Primary owner is active and reachable
- [ ] Backup owner assigned (required for external/sensitive resources)
- [ ] Succession plan documented if owner is changing roles

**If owner change needed:**

| Field | Response |
|-------|----------|
| New **owner** | |
| New **backup owner** | |
| Effective date | |

---

## Section E — Access and Security Checks

| Check | Pass | Fail | N/A | **Notes** |
|-------|------|------|-----|-----------|
| Membership appropriate (least privilege) | ☐ | ☐ | ☐ | |
| Guest access justified | ☐ | ☐ | ☐ | |
| External sharing compliant | ☐ | ☐ | ☐ | |
| Naming convention compliant | ☐ | ☐ | ☐ | |
| Retention label applied | ☐ | ☐ | ☐ | |

---

## Section F — Lifecycle Decision

Select **one** outcome:

☐ **Continue active** — no changes required  
☐ **Continue with remediation** — list actions below  
☐ **Archive** — project complete; retain read-only  
☐ **Delete** — no retention obligation; compliance approved  
☐ **Merge** — consolidate into: _________________________

**Remediation actions:**

| Action | Follow-up owner | Target date | Complete | **Notes** |
|--------|-----------------|-------------|----------|-----------|
| | | | ☐ | |
| | | | ☐ | |
| | | | ☐ | |

---

## Section G — Approval and Sign-Off *(Internal Use Only)*

| Role | Name | **Approval status** | **Review date** | **Notes** |
|------|------|---------------------|-----------------|-----------|
| Resource owner | | ☐ Approved ☐ Pending | | |
| Platform administrator | | ☐ Approved ☐ Pending | | |
| Compliance *(if delete/archive)* | | ☐ Approved ☐ N/A | | |

**Next scheduled review date:** _____________

**Notes:**




---

## Related Documents

- [Lifecycle Management](../docs/lifecycle-management.md)
- [Admin Runbook](../docs/admin-runbook.md)
- [Workflow Diagrams](../workflows/workflow-diagrams.md)
- [Find-InactiveResources.ps1](../scripts/Find-InactiveResources.ps1)
