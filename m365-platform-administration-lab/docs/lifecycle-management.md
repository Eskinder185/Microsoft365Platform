# Lifecycle Management

## Purpose

Lifecycle management defines how Microsoft 365 resources move from **creation** through **active use**, **review**, **archival**, or **deletion**. Without lifecycle controls, tenants accumulate:

- **Unused SharePoint sites** consuming storage and compliance scope
- **Inactive Teams** with stale guests and unclear ownership
- **Orphaned Power Apps and Power Automate flows** running after owners depart
- **OneDrive links** that outlive the projects they supported

This document provides the **step-by-step lifecycle process** for Contoso Labs. It supports audit readiness by requiring documented owner decisions at each review gate.

**Tools referenced:** Teams admin center, SharePoint admin center, Power Platform admin center, Entra ID, PowerShell scripts in `../scripts/`, and forms in `../templates/`.

---

## Lifecycle Overview

```
Create → 30-day check-in → Active use → 90-day review → 180-day inactivity scan
    → [Continue | Archive | Delete]
```

| Stage | Platform health signal |
|-------|------------------------|
| Healthy | Owner responsive; activity within 180 days; access reviews complete |
| At risk | No activity 180+ days; owner slow to respond |
| Unhealthy | Missing owner, external sharing drift, or policy flags open |

---

## Creation Process

### Step-by-step (Teams / SharePoint)

| Step | Owner | Action |
|------|-------|--------|
| 1 | Requester | Submit `../templates/new-team-request-form.md` or site request form |
| 2 | Manager + IT | Complete approval workflow (`../workflows/teams-site-request-workflow.md`) |
| 3 | Platform Admin | Provision with compliant name; apply retention label |
| 4 | Platform Admin | Assign primary and secondary owner in inventory |
| 5 | Platform Admin | Set sharing defaults (no external unless approved) |
| 6 | Platform Admin | Schedule 30-day check-in ticket |
| 7 | Platform Admin | Add row to `../data/teams-inventory.csv` or SharePoint inventory (lab) |

**Power Automate:** Optional provisioning flow documented as `FLOW-IT-TeamsRequest-Provision` in `../workflows/power-automate-approval-workflow.md`.

---

## Ownership Assignment

| Field | Requirement |
|-------|-------------|
| Primary owner | Active employee; accountable for permissions and lifecycle |
| Secondary owner | Required if external sharing, guests, or business-critical |
| Inventory | Owner name recorded in governance tracker / CSV |
| Succession | Owner names successor before role change or departure |

### Orphaned owner procedure

| Step | Action | Lab example |
|------|--------|-------------|
| 1 | Detect owner `Unknown` or `Inactive User` in inventory | `PROJ-LegacyMigration` |
| 2 | Assign interim owner (manager) within 5 business days | IT manager for legacy migration site |
| 3 | Review content sensitivity and guest access | 2 guests on archived Team |
| 4 | Permanent owner assigned or resource archived within 30 days | Escalation if no response |
| 5 | Document in governance report | `../reports/sample-governance-review-report.md` |

---

## 30-Day Check-In (New Resource)

| Step | Actor | Task |
|------|-------|------|
| 1 | Platform Admin | Send check-in notice to owner |
| 2 | Owner | Confirm Team/site is in use; membership correct |
| 3 | Owner | Confirm naming and business purpose still accurate |
| 4 | Platform Admin | Log result; close or open remediation ticket |

**Failure example:** `test team 123` — created 2024-06-01, owner never assigned, still `Active` in inventory.

---

## 90-Day Active Use Review

Performed using `../templates/lifecycle-review-template.md`.

| Owner attestation | Platform Admin verification |
|-------------------|----------------------------|
| Business purpose still valid | No duplicate workspace in inventory |
| Membership and guests current | Naming compliant |
| Sharing settings appropriate | Retention label applied |
| No excessive permissions | Flags cleared or remediation scheduled |

---

## 180-Day Inactive Resource Review

### Procedure

| Step | Action | Tool |
|------|--------|------|
| 1 | Run inactive scan | `../scripts/Find-InactiveResources.ps1` |
| 2 | Sort by RiskLevel (Critical first) | `reports/inactive-resources-consolidated.csv` |
| 3 | Notify owner with last activity date | Email / Teams message |
| 4 | Owner selects: Continue, Archive, or Delete | Lifecycle form |
| 5 | If no response in 10 business days | Escalate to manager |
| 6 | Update inventory status | CSV / CMDB |

### Activity indicators by workload

| Workload | Inactivity signal (production) |
|----------|-------------------------------|
| Microsoft Teams | Last channel message, meeting, or Graph activity report |
| SharePoint Online | `LastContentModifiedDate` from admin center |
| OneDrive | Last sharing link activity; sharing report |
| Power Platform | Last flow run or app modification date |

### Lab inactive examples

| Resource | Last activity | Days inactive | Recommended action |
|----------|---------------|---------------|-------------------|
| `MKT-Campaign-Summer2024` | 2024-11-30 | 573+ | Archive marketing project |
| `John's Team` | 2024-04-20 | 797+ | Archive; non-compliant name |
| `SharedDocuments-Old` | 2022-11-05 | 1,329+ | Compliance review before delete |
| `APP-MKT-SocialScheduler` | 2024-11-30 | 573+ | Decommission; Twitter DLP risk |

---

## Archival Process

Use when the project ends but **retention obligations** require keeping content.

| Step | Action |
|------|--------|
| 1 | Owner submits archival request with retention reason |
| 2 | Compliance confirms retention period |
| 3 | Platform Admin sets status to `Archived` |
| 4 | Permissions reduced to read-only (owners + compliance) |
| 5 | Guests removed unless legally required |
| 6 | Document archival date and scheduled deletion date |
| 7 | Revisit at retention end date |

**Lab example:** `PROJ-LegacyMigration` — status `Archived` but owner inactive and external sharing still enabled → **remediation required**.

---

## Deletion Process

| Step | Action | Compliance note |
|------|--------|-----------------|
| 1 | Owner + manager approve deletion | Business sign-off |
| 2 | Compliance confirms no legal hold / eDiscovery | Required for audit readiness |
| 3 | Export audit log of deletion | Unified Audit Log |
| 4 | Platform Admin deletes resource | SharePoint / Teams admin center |
| 5 | Remove from inventory | Governance tracker |
| 6 | 7-day follow-up scan | Confirm no orphaned links |

> Deletion is irreversible after retention expires. **Compliance support** is required for regulated content.

---

## Duplicate Teams and Sites

| Step | Action |
|------|--------|
| 1 | Identify similar names in inventory (`FIN-Budget-Team` vs `FIN-BudgetPlanning-2025`) |
| 2 | Platform Admin facilitates owner meeting |
| 3 | Agree on canonical workspace |
| 4 | Migrate files and channels |
| 5 | Archive duplicate; update naming training if recurring |

---

## Lifecycle Schedule Summary

| Milestone | Timing | Responsible | Documentation |
|-----------|--------|-------------|---------------|
| Provisioning | Day 0 | Platform Admin | Request form + ticket |
| Check-in | 30 days | Owner + Admin | Lifecycle template |
| Active use review | 90 days | Owner | Lifecycle template |
| Inactive scan | 180 days | Platform Admin | Script report |
| Access review | Quarterly | Owner + Security | Access review template |
| Annual audit | 12 months | Admin + Compliance | Governance report |
| Power Platform review | Annual + on change | Security | App review form |

---

## Status Definitions

| Status | Meaning | Platform Admin action |
|--------|---------|----------------------|
| `Active` | In use; owner responsive | Monitor only |
| `Inactive` | No recent activity | Notify owner |
| `Under Review` | Policy or security flag open | Track remediation SLA |
| `Archived` | Read-only retention | Annual compliance check |
| `Deleted` | Removed from tenant | Retain ticket evidence 1+ years |

---

## Lifecycle Decision Table

| Trigger | Owner action | Admin action | Outcomes |
|---------|--------------|--------------|----------|
| New resource | Adopt workspace | Provision; schedule 30-day review | Active |
| 30-day check-in | Confirm use | Verify ownership | Continue / remediate |
| 180-day inactive | Respond to notice | Run `Find-InactiveResources.ps1` | Continue / archive / delete |
| Owner departed | N/A | Interim owner assignment | Reassign or archive |
| Security incident | Cooperate with review | Contain per incident runbook | Under Review → remediated |

---

## Related Documents

- [Governance Framework](governance-framework.md)
- [Naming Conventions](naming-conventions.md)
- [Admin Runbook](admin-runbook.md)
- [Lifecycle Review Template](../templates/lifecycle-review-template.md)
