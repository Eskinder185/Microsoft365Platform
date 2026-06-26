# Microsoft 365 Security Review Report

**To:** Senior Platform Engineer / Security Liaison  
**From:** Platform Administration Team (Contoso Labs)  
**Date:** 2026-06-26  
**Subject:** Q2 2026 Security Review — Sharing, Connectors, and Ownership Exposure  
**Classification:** Internal — Security Coordination  
**Companion report:** [sample-governance-review-report.md](sample-governance-review-report.md)

---

## Executive Summary

This security-focused review complements the quarterly governance report. I assessed authentication posture, permission hygiene, external collaboration controls, OneDrive data exposure, and Power Platform connector risk using lab inventory data and script output from `reports/output/`.

**Assessment:** The sample tenant shows patterns common in production environments — orphaned resources with sharing enabled, citizen-developed apps with HTTP/SQL connectors, and Finance/Sales users with elevated external sharing on sensitive content. I am recommending 6 same-week actions and tracking 6 additional items through Q3.

| Severity | Count | Examples |
|----------|-------|----------|
| **High** | 12 | Ownerless sites with external sharing; unknown HTTP apps; Finance OneDrive oversharing |
| **Medium** | 12 | Inactive project workspaces; non-`EXT` Sales site; Twitter connector app |
| **Low** | 4 | Naming sprawl without active exposure; moderate OneDrive sharing |

---

## Authentication and Identity Controls

| Control | Assessment | Notes |
|---------|------------|-------|
| Entra ID as identity provider | Pass (documented) | Baseline in `docs/access-control-guidelines.md` |
| MFA for workforce users | Pass (documented) | Required for all users |
| MFA for B2B guests | Pass (documented) | Guest invitation policy enforced |
| Privileged role protection | Pass (documented) | PIM recommended for admin roles |
| Service / connection account hygiene | **Fail** | `APP-IT-PasswordResetPortal` — HTTP connector, owner inactive |

**Required action:** Disable `APP-IT-PasswordResetPortal` until Security validates the endpoint and a named owner is assigned. **Follow-up owner:** Security Team. **Target:** 2026-06-27.

---

## Permissions and Guest Access

| Team | Department | Guests | Status | Severity | Follow-up owner | Next review |
|------|------------|--------|--------|----------|-----------------|-------------|
| EXT-SALES-PartnerPortal-2025 | Sales | 12 | Active | Medium | Taylor Brooks | 2026-07-08 |
| SALES-ContosoDeal-2024 | Sales | 8 | Under Review | Medium | Taylor Brooks | 2026-07-08 |
| PROJ-LegacyMigration | IT | 2 | Inactive; owner departed | **High** | Casey Nguyen | 2026-07-03 |
| ENG-ProductLaunch-Alpha | Engineering | 5 | Active | Low | Sam Patel | 2026-07-31 |

**Required action:** Guest attestation for `EXT-SALES-PartnerPortal-2025` — sponsor must justify all 12 retained guests or remove within 10 business days.

---

## Missing or Invalid Ownership

| Resource | Type | Owner | External sharing | Severity | Follow-up owner | Target date |
|----------|------|-------|------------------|----------|-----------------|-------------|
| temp-site | SharePoint | Unknown | Yes | **High** | Platform Admin | 2026-06-27 |
| SharedDocuments-Old | SharePoint | Unknown | Yes (45+ GB) | **High** | Platform Admin + Compliance | 2026-06-27 |
| old-facilities | SharePoint | Unclear | Yes | **High** | Facilities manager | 2026-07-03 |
| test team 123 | Team | Unknown | No | **High** | Platform Admin | 2026-07-01 |
| APP-UNKNOWN-LegacyTool | Power App | Unknown | N/A | **High** | Security Team | 2026-06-27 |
| APP-IT-PasswordResetPortal | Power App | Inactive User | N/A | **High** | Security Team | 2026-06-27 |
| Team Sales Updates | Team | Unclear | No | Medium | Sales director | 2026-07-10 |

**Policy:** Resources without valid owners must not exceed 30 calendar days (`docs/lifecycle-management.md`).

---

## OneDrive Data Protection

| User | Department | External shares | Sensitive data flag | Severity | Follow-up owner | Target date |
|------|------------|-----------------|---------------------|----------|-----------------|-------------|
| Dana Kim | Sales | 22 | Yes | **High** | Dana Kim + Sales manager | 2026-07-01 |
| Drew Martinez | Finance | 15 | Yes | **High** | Drew Martinez + Finance manager | 2026-07-01 |
| Pat Rivera | Finance | 12 | Yes | **High** | Pat Rivera | 2026-07-03 |
| Taylor Brooks | Sales | 18 | Yes | Medium | Taylor Brooks | 2026-07-08 |
| Logan Price | Facilities | 9 | No | Low | Logan Price | 2026-07-31 |

**Required action:** Same-week review for Dana Kim and Drew Martinez. Revoke unused links; apply sensitivity labels where missing. Document in `access-review-template.md`.

---

## SharePoint External Sharing

| Site | Owner | Sharing enabled | `EXT-` prefix | Severity | Recommended action | Follow-up owner |
|------|-------|-----------------|---------------|----------|-------------------|-----------------|
| temp-site | Unknown | Yes | No | **High** | Restrict sharing immediately | Platform Admin |
| SharedDocuments-Old | Unknown | Yes | No | **High** | Restrict sharing; compliance review before delete | Platform Admin |
| old-facilities | Unclear | Yes | No | **High** | Assign owner; archive or restrict | Facilities lead |
| PROJ-LegacyMigration | Inactive User | Yes | No | **High** | Assign interim owner; restrict sharing | Casey Nguyen |
| SALES-ContosoDeal-2024 | Taylor Brooks | Yes | No | Medium | Migrate to `EXT-` site or disable sharing | Taylor Brooks |
| EXT-SALES-PartnerPortal-2025 | Taylor Brooks | Yes | Yes | Low | Continue monitoring; Q3 guest review | Taylor Brooks |

---

## Power Platform Connectors and DLP

| App | Owner | Environment | Connectors | Finding | Severity | Follow-up owner |
|-----|-------|-------------|------------|---------|----------|-----------------|
| APP-UNKNOWN-LegacyTool | Unknown | Default | HTTP | Orphaned; unapproved endpoint | **High** | Platform Admin |
| APP-IT-PasswordResetPortal | Inactive User | Production | HTTP | Security-sensitive function; no owner | **High** | Security Team |
| APP-FIN-BudgetDashboard | Pat Rivera | Production | SQL Server | Financial data; review incomplete | Medium | Security Team |
| APP-SALES-LeadSync | Taylor Brooks | Production | HTTP | CRM sync; endpoint not approved | Medium | Taylor Brooks |
| APP-MKT-SocialScheduler | Riley Chen | Default | Twitter, SharePoint | DLP violation — business + non-business connectors | Medium | Riley Chen |
| APP-FIN-InvoiceArchive | Alex Morgan | Production | Azure Blob | Under review; validate storage account | Medium | Alex Morgan |

**DLP principle:** Business data connectors (SharePoint, Dataverse) must not combine with non-business connectors (Twitter, personal email) in production environments.

**Required actions:**

| ID | Action | Priority | Follow-up owner | Due | Status |
|----|--------|----------|-----------------|-----|--------|
| SEC-001 | Disable `APP-UNKNOWN-LegacyTool` | High | Platform Admin | 2026-06-27 | Open |
| SEC-002 | Disable `APP-IT-PasswordResetPortal` | High | Security Team | 2026-06-27 | Open |
| SEC-003 | Restrict sharing on `temp-site` + `SharedDocuments-Old` | High | Platform Admin | 2026-06-27 | Open |
| SEC-004 | OneDrive review — Dana Kim, Drew Martinez | High | Platform Admin | 2026-07-01 | Open |
| SEC-005 | Guest attestation — EXT-SALES-PartnerPortal | Medium | Taylor Brooks | 2026-07-08 | Open |
| SEC-006 | SQL connector review — APP-FIN-BudgetDashboard | Medium | Security Team | 2026-07-08 | Open |
| SEC-007 | Decommission APP-MKT-SocialScheduler | Medium | Riley Chen | 2026-07-10 | Open |

---

## Audit Logging and Evidence

| Capability | Status | Note |
|------------|--------|------|
| Microsoft 365 Unified Audit Log | Documented | Required for sharing investigations |
| SharePoint sharing events | Documented | External link creation timeline |
| Power Platform admin analytics | Partial gap | Orphaned apps lack active monitoring |
| Access review evidence retention | Documented | Store completed templates 12+ months |
| Governance script output | Available | `reports/output/*.csv` per review cycle |

---

## Incident-Aligned Escalations

| Finding | Runbook severity | Escalate to | Containment step |
|---------|------------------|-------------|------------------|
| `temp-site` — sharing on, no owner | P1 | Security + Compliance | Disable external sharing same day |
| `APP-UNKNOWN-LegacyTool` — HTTP, unknown owner | P2 | Security Team | Disable app; preserve audit log |
| Dana Kim — 22 external shares + sensitive flag | P2 | Security + user's manager | Revoke stale links within 72 hours |

See `docs/incident-and-escalation-runbook.md` for full containment procedures.

---

## Conclusion and Next Steps

The Contoso Labs sample data reflects realistic M365 governance challenges: ownership drift, external sharing without `EXT-` compliance, duplicate workspaces, and Power Platform sprawl with elevated connectors. The documented workflows, templates, and scripts provide a repeatable path from **inventory → risk prioritization → owned remediation → compliance evidence**.

**Next review dates:**

| Activity | Scheduled |
|----------|-----------|
| P1 remediation verification | 2026-07-01 |
| Q3 quarterly access review | 2026-07-07 |
| Power Platform annual re-cert | 2026-09-01 |
| Full security re-assessment | 2026-09-26 |

Please let me know if you want me to present these findings in the next IT leadership sync or open formal incident tickets for the P1 items.

---

## Related Documents

- [Sample Governance Review Report](sample-governance-review-report.md)
- [Security Review Checklist](../docs/security-review-checklist.md)
- [Power Platform App Review Form](../templates/power-platform-app-review-form.md)
- [Incident and Escalation Runbook](../docs/incident-and-escalation-runbook.md)

> **Note:** All findings are fictional sample data for portfolio demonstration. This report does not represent a real production tenant assessment.
