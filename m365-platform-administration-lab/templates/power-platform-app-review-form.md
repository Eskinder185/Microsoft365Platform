# Power Platform App Review Form

```
╔══════════════════════════════════════════════════════════════════╗
║  CONTOSO LABS — INTERNAL IT USE ONLY                             ║
║  Form ID: M365-PP-REV-001  |  Version: 2.0  |  Rev: 2026-06    ║
╚══════════════════════════════════════════════════════════════════╝
```

**Required for:** Production apps, Default environment apps, high-risk connectors (SQL, HTTP, Azure, Twitter), HR/Finance data access, external data flows

**Submit via:** IT Service Portal | platform-admin@contosolabs.example

---

## Section A — Requestor and App Information

| Field | Response |
|-------|----------|
| **Requestor** (maker) | |
| Requestor email | |
| **Department** | ☐ IT ☐ HR ☐ Finance ☐ Operations ☐ Sales ☐ Legal ☐ Facilities ☐ Engineering ☐ Other: ___ |
| App or flow name | *(Format: `APP-DEPT-Purpose`, e.g., `APP-FIN-BudgetDashboard`)* |
| Type | ☐ Power App ☐ Power Automate flow ☐ Both |
| Environment | ☐ Developer ☐ Test ☐ Production ☐ Default |
| Business sponsor | |
| Date submitted | |
| Request ID *(IT use)* | |

---

## Section B — Business Purpose

**Business purpose** *(what problem does this app solve?)*:




**Users and estimated audience:** _______

**Alternatives considered (including manual process):**




**Planned decommission date** *(if project-based)*: _____________

---

## Section C — Ownership and Access

| Field | Response |
|-------|----------|
| **Owner** (primary app owner) | |
| **Backup owner** | |
| **Members** / shared users (names or groups) | |
| **Guest access needed** | ☐ No ☐ Yes — describe: _________________ |
| **External sharing needed** | ☐ No ☐ Yes — describe data sent outside M365: _________________ |

---

## Section D — Technical and Data Details

| Field | Response |
|-------|----------|
| Data sources | |
| Connectors used | *(List all — e.g., SharePoint, SQL Server, HTTP, Twitter, Azure Blob)* |
| **Data sensitivity** | ☐ Public ☐ Internal ☐ Confidential ☐ Regulated |
| **Retention requirement** | ☐ N/A ☐ Standard ☐ Extended ☐ Records management required |
| Stores credentials? | ☐ No ☐ Yes — describe secure storage |
| Sends data outside M365? | ☐ No ☐ Yes — destination: _________________ |
| **Security review required** | ☐ No ☐ Yes *(required for production, risky connectors, or Confidential data)* |

---

## Section E — Maker Self-Assessment

- [ ] App follows naming convention (`APP-DEPT-Purpose` or `FLOW-DEPT-Purpose`)
- [ ] Connections use individual user accounts (not shared passwords)
- [ ] No PII displayed to unauthorized users
- [ ] DLP policies reviewed for connector combinations
- [ ] Tested in non-production environment before production request

**Maker signature:** _________________________ **Date:** _____________

---

## Section F — Security Team Review *(Internal Use Only)*

| Check | Pass | Fail | N/A | **Notes** |
|-------|------|------|-----|-----------|
| Connectors approved for use case | ☐ | ☐ | ☐ | |
| DLP policy compliance | ☐ | ☐ | ☐ | |
| Least privilege data access | ☐ | ☐ | ☐ | |
| Ownership documented | ☐ | ☐ | ☐ | |
| Audit logging adequate | ☐ | ☐ | ☐ | |

**Security reviewer:** _________________________ **Review date:** _____________

**Security decision:** ☐ Approved ☐ Approved with conditions ☐ Rejected

**Conditions / remediation required:**




---

## Section G — Approval and Status *(Internal Use Only)*

| Role | Name | **Approval status** | **Review date** | **Notes** |
|------|------|---------------------|-----------------|-----------|
| Business sponsor | | ☐ Approved ☐ Rejected ☐ Pending | | |
| Platform admin | | ☐ Approved ☐ Returned ☐ Pending | | |
| Security reviewer | | ☐ Approved ☐ Waived ☐ N/A ☐ Rejected | | |

**Final disposition:** ☐ Active in production ☐ Remediation required ☐ Disabled

**Notes:**




---

## Related Documents

- [Power Platform Governance](../docs/power-platform-governance.md)
- [Security Review Checklist](../docs/security-review-checklist.md)
- [Workflow Diagrams](../workflows/workflow-diagrams.md)
