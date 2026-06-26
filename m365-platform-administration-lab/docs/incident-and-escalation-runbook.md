# Incident and Escalation Runbook

## Purpose

This runbook defines how Contoso Labs responds to **Microsoft 365 governance and security incidents**—from external sharing violations and excessive permissions to **unmanaged Power Automate flows** and **orphaned resources** with active guest access.

It provides:

- **Severity levels** and response SLAs
- **Escalation paths** for platform, security, and compliance teams
- **Step-by-step containment and investigation** procedures
- **Documentation standards** for audit readiness
- **Lab-grounded scenarios** tied to sample inventory data

> **Lab disclaimer:** Contacts, SLAs, and scenarios are fictional training examples. This documents incident response **methodology** learned through the portfolio lab—not production on-call experience.

---

## When to Use This Runbook

| Trigger | Example |
|---------|---------|
| External sharing violation | Anonymous link on confidential SharePoint site |
| Permission escalation | Unauthorized Owner added to Finance Team |
| Guest access abuse | Unapproved guests on sensitive workspace |
| OneDrive data exposure | PII shared via external link |
| Power Platform incident | Flow exfiltrating data via HTTP connector |
| Orphaned resource | Departed owner; site still externally shared |
| Authentication concern | Compromised account with M365 access |

---

## Severity Levels

| Level | Definition | Response SLA | Lab example |
|-------|------------|--------------|-------------|
| **Critical (P1)** | Active breach or regulated data exposure | 1 hour | `temp-site` — sharing on, owner Unknown |
| **High (P2)** | Policy violation with likely exposure | 4 hours | `APP-SALES-LeadSync` — HTTP connector; Dana Kim 22 external shares |
| **Medium (P3)** | Policy violation; limited exposure | 1 business day | `SALES-ContosoDeal-2024` — 8 guests, Under Review |
| **Low (P4)** | Hygiene issue; no active exposure | 5 business days | Naming non-compliance only |

---

## Escalation Path

```
Discovery (Admin / Owner / User / Script)
    → Platform Administrator (triage + ticket)
        → Security Team (P1/P2 or data risk)
            → Compliance / Legal (P1 regulated data)
    Service Desk (tracking throughout)
```

### Fictional lab contacts

| Role | Contact | Channel |
|------|---------|---------|
| Platform Admin on-call | platform-admin@contosolabs.example | Teams: Platform Ops |
| Security Team | security@contosolabs.example | Teams: Security Incidents |
| Compliance | compliance@contosolabs.example | Email |
| Microsoft Support | Admin portal | Severity A for tenant P1 |

---

## Incident Response Procedure

### Phase 1 — Triage

| Step | Action | Documentation |
|------|--------|---------------|
| 1 | Record date/time, reporter, affected resource | Ticket `[M365-Incident]-####` |
| 2 | Assign severity P1–P4 | Severity field |
| 3 | Preserve evidence — do not delete logs or links yet | Evidence attachment |
| 4 | Notify escalation contact per severity | Notification timestamp |

### Phase 2 — Contain

| Step | Action | Workload |
|------|--------|----------|
| 1 | Revoke anonymous / external sharing links | SharePoint / OneDrive admin center |
| 2 | Remove unauthorized guests or permissions | Teams / SharePoint |
| 3 | Disable compromised Entra account | Entra admin center |
| 4 | Disable offending Power App or Power Automate flow | Power Platform admin center |
| 5 | Block connector combination via DLP if needed | Power Platform admin center |

### Phase 3 — Investigate

| Step | Action | Tool |
|------|--------|------|
| 1 | Query Unified Audit Log for sharing/permission events | Microsoft Purview audit |
| 2 | Identify actor who created link or granted access | Audit search |
| 3 | Determine data scope (files, users, external domains) | Site collection / OneDrive URL |
| 4 | Check if sensitivity labels were bypassed | Purview DLP reports |

### Phase 4 — Remediate

| Step | Action |
|------|--------|
| 1 | Apply least privilege permissions |
| 2 | Notify affected data owners |
| 3 | Reassign orphaned resource ownership |
| 4 | Update inventory and governance reports |
| 5 | Complete security review checklist for root cause |

### Phase 5 — Close and Learn

| Step | Action |
|------|--------|
| 1 | Document timeline and root cause |
| 2 | Update runbook or training if process gap found |
| 3 | Schedule post-incident review for P1/P2 |
| 4 | Retain ticket per documentation standards (12+ months) |

---

## Documentation Requirements

| Field | P1/P2 | P3/P4 |
|-------|-------|-------|
| Incident ID | Required | Required |
| Severity | Required | Required |
| Affected resource (URL / Team / app) | Required | Required |
| Discovery method (script, user, audit) | Required | Required |
| Timeline | Required | Required |
| Containment actions | Required | Required |
| Data exposure assessment | Required | If applicable |
| Escalation contacts notified | Required | Required |
| Resolution date | Required | Required |
| Lessons learned | Required | Optional |

---

## Scenario 1 — Ownerless Site with External Sharing (P1)

**Symptoms:** `Get-SharePointSitesInventory.ps1` flags `temp-site` — owner `Unknown`, `ExternalSharingEnabled = Yes`.

| Step | Action |
|------|--------|
| 1 | Assign P1; notify Security and Compliance |
| 2 | Restrict site sharing in SharePoint admin center immediately |
| 3 | Audit log: who enabled sharing, what links exist |
| 4 | Assign interim owner or quarantine site pending review |
| 5 | Delete or archive after compliance sign-off |
| 6 | Post-incident: block provisioning without owner assignment |

---

## Scenario 2 — High Guest Count on Partner Team (P2)

**Symptoms:** `EXT-SALES-PartnerPortal-2025` — 12 guests; `HighGuestCount` flag.

| Step | Action |
|------|--------|
| 1 | Assign P2; notify Team owner (Taylor Brooks) and Security |
| 2 | Owner provides guest list + sponsor justification within 4 hours |
| 3 | Remove unapproved guests; downgrade to Visitor if read-only suffices |
| 4 | Verify confidential channels not visible to all guests |
| 5 | Add to priority quarterly guest access review |
| 6 | Document exception if business requires >5 guests |

---

## Scenario 3 — Orphaned Team with Departed Owner (P3)

**Symptoms:** `PROJ-LegacyMigration` — owner `Inactive User`, status `Archived`, 2 guests remain.

| Step | Action |
|------|--------|
| 1 | Assign P3; interim owner = departed user's manager |
| 2 | Remove guest access pending content review |
| 3 | Restrict external sharing on backing SharePoint site |
| 4 | Owner decides: reassign, archive fully, or delete |
| 5 | Update `../data/teams-inventory.csv` status; close ticket |

---

## Scenario 4 — Unmanaged Power Automate / HTTP Connector (P2)

**Symptoms:** `APP-UNKNOWN-LegacyTool` — HTTP connector, owner `Unknown`, Default environment.

| Step | Action |
|------|--------|
| 1 | Assign P2; Security reviews flow definition in Power Platform admin center |
| 2 | Disable app/flow immediately if endpoint not on approved list |
| 3 | Identify maker via audit log if possible |
| 4 | Require `../templates/power-platform-app-review-form.md` before re-enable |
| 5 | Update DLP to block recurrence; add to monthly inventory |

**Related:** `APP-SALES-LeadSync`, `APP-IT-PasswordResetPortal` — same connector class.

---

## Scenario 5 — Finance OneDrive Oversharing (P2)

**Symptoms:** `Get-OneDriveAccessReview.ps1` flags Drew Martinez — 15 external shares, `SensitiveDataFlag = Yes`.

| Step | Action |
|------|--------|
| 1 | Notify user and Finance manager same day |
| 2 | User revokes unused links or sets expiration |
| 3 | Verify sensitivity labels on shared files |
| 4 | If PII confirmed external → escalate to P1 |
| 5 | Document in quarterly access review evidence |

---

## Scenario 6 — Duplicate Teams Causing Permission Sprawl (P4)

**Symptoms:** `FIN-Budget-Team` and `FIN-BudgetPlanning-2025` both active; overlapping membership.

| Step | Action |
|------|--------|
| 1 | Assign P4; facilitate owner meeting |
| 2 | Agree on canonical workspace |
| 3 | Migrate content; archive duplicate |
| 4 | Access review on merged membership |
| 5 | Update naming standards training |

---

## Connection to PowerShell Lab Scripts

| Script | Incident use |
|--------|--------------|
| `Get-SharePointSitesInventory.ps1` | Detect external sharing without EXT- prefix |
| `Get-M365TeamsInventory.ps1` | Guest count and missing owner |
| `Get-OneDriveAccessReview.ps1` | Sensitive + high external sharing |
| `Get-PowerPlatformInventory.ps1` | Risky connectors and orphaned apps |
| `Find-InactiveResources.ps1` | Prioritized Critical/High resource list |

---

## Related Documents

- [Security Review Checklist](security-review-checklist.md)
- [Admin Runbook](admin-runbook.md)
- [Access Control Guidelines](access-control-guidelines.md)
- [Power Platform Governance](power-platform-governance.md)
