# Interview Talking Points

## Purpose

This guide helps you present the **Microsoft 365 Platform Administration Lab** in recruiter screens, hiring manager conversations, and technical interviews—especially roles focused on **Microsoft 365 administration**, **SharePoint Online**, **Teams**, **OneDrive**, **Power Platform**, **Power Automate**, and **PowerShell** governance.

> **Important:** This is a **portfolio lab project** using fictional Contoso Labs data. Present it as applied learning and documented methodology—not as production enterprise employment experience.

---

## 30-Second Explanation

"I built a Microsoft 365 governance lab that models how a platform team manages Teams, SharePoint, OneDrive, and Power Platform. It includes policy documents, runbooks, sample inventories with intentional problems—like a Team with no owner called `test team 123`—and PowerShell scripts that flag inactive resources, external sharing risks, and risky Power App connectors. I can walk you from the governance policy to the script output to a prioritized remediation plan."

---

## 60-Second Explanation

"After studying Microsoft 365 administration, I wanted to show I understand platform work—not just end-user support. I created Contoso Labs, a fictional tenant, and wrote a full governance framework: naming standards, lifecycle reviews at 30, 90, and 180 days, access control guidelines, and Power Platform connector policies.

I populated CSV inventories with realistic problems you'd see in a tenant audit—duplicate Finance Teams, a SharePoint site called `temp-site` with external sharing and no owner, OneDrive users with 15 to 22 external links on sensitive data, and Power Apps using HTTP or SQL connectors without completed security review.

I built PowerShell scripts in simulation mode that read those CSVs and export governance reports—the same logic I'd apply to Microsoft Graph and SharePoint admin exports in a real environment. The repo also includes Power Automate workflow documentation, security checklists, incident runbooks, and sample governance reports. It's designed so a hiring manager can run the scripts in two minutes and see the full story from policy to finding to action."

---

## STAR Method Explanation

| Element | Response |
|---------|----------|
| **Situation** | Organizations that adopt Microsoft 365 often develop Teams sprawl, unused SharePoint sites, unclear ownership, excessive guest permissions, and citizen-developed Power Apps without security review. These issues create security, compliance, and platform health risks. |
| **Task** | I needed a portfolio project that demonstrates I understand **platform administration and governance**—how to design standards, run inventory reviews, document findings, and prioritize remediation—aligned with Microsoft 365 / Power Platform career roles. |
| **Action** | I designed a governance framework and eight supporting policy documents. I created sample CSV inventories with deliberate flaws, wrote five PowerShell scripts with shared helper logic to flag risks, documented Power Automate approval workflows, built security checklists and incident runbooks, and produced sample governance and security reports with P1–P4 remediation tables. |
| **Result** | The repository gives a complete audit trail: policy → inventory data → script output → narrative report → runbook. It maps to resume bullets on M365 governance, access control, security review, and PowerShell administration concepts. A reviewer can clone the repo and validate the approach without a live tenant. |

---

## What I Personally Learned From This Project

| Topic | What the lab taught me |
|-------|------------------------|
| **Governance design** | Policies only work when tied to roles, review cadence, and escalation paths—not standalone documents |
| **Ownership** | Missing owners (`test team 123`, `PROJ-LegacyMigration`) block lifecycle decisions and amplify sharing risk |
| **Lifecycle management** | Inactivity thresholds (180 days) must connect to owner notification and archive/delete workflows |
| **Least privilege** | Defaulting to Member—not Owner—and reviewing guest counts prevents permission sprawl |
| **External sharing** | Sharing policy and naming (`EXT-` prefix) must be enforced together; one without the other fails |
| **Power Platform** | Connectors (SQL, HTTP, Twitter) are governance objects, not maker details—DLP and security review matter |
| **Power Automate** | Flows need the same ownership and naming standards as Teams and sites |
| **PowerShell** | Inventory scripts surface what needs human review; they don't replace owner attestation |
| **Audit readiness** | Checklists, tickets, and retained reports are compliance evidence—not optional extras |
| **Communication** | Translating CSV flags into prioritized remediation plans is a core admin skill |

---

## How This Project Relates to the Acuity Microsoft 365 / Power Platform Role

> Use this section if you are interviewing for Microsoft 365, Power Platform, or modern workplace roles at **Acuity** or similar professional services / consulting organizations. Adapt language to the specific job description you receive.

Acuity and comparable firms often place consultants and analysts on **client Microsoft 365 and Power Platform engagements**—tenant assessments, governance design, CoE support, security reviews, and administration runbooks. This lab demonstrates readiness for that type of work **without claiming prior client delivery experience**.

| Acuity-style responsibility | How this lab demonstrates it |
|-----------------------------|------------------------------|
| **Microsoft 365 tenant assessment** | CSV inventories + scripts mirror Teams, SharePoint, and OneDrive review exports |
| **Governance framework design** | `governance-framework.md` with roles, approvals, and review cadence |
| **SharePoint Online administration** | Site ownership, external sharing, storage, lifecycle in runbooks and sample data |
| **Microsoft Teams governance** | Guest access, naming, inactive Team remediation (`EXT-SALES-PartnerPortal-2025`) |
| **Power Platform / Power Automate governance** | Connector tiers, DLP concepts, app review forms, approval workflow documentation |
| **Security and compliance support** | 54-point checklist, incident runbook, sample security report |
| **PowerShell automation concepts** | Five scripts with production cmdlet notes for Graph and PnP |
| **Client-ready documentation** | Templates, workflows, and reports suitable for walkthrough in an interview |
| **Executive communication** | Prioritized P1–P4 remediation tables in governance and security reports |

### How to position this honestly in an Acuity interview

"I haven't led a live client tenant engagement yet, but I built this lab to practice the deliverables your team would produce—governance standards, inventory analysis, security findings, and remediation plans. I'm ready to learn your delivery methodology and apply this foundation on client work with mentorship."

### Acuity-relevant lab walkthrough (2 minutes)

1. Open `governance-framework.md` — explain ownership and review cadence  
2. Run `Find-InactiveResources.ps1` — show Critical items (`temp-site`, `APP-UNKNOWN-LegacyTool`)  
3. Open `sample-security-review-report.md` — explain P1 remediation and escalation  
4. Reference `power-automate-approval-workflow.md` — show you understand request automation  

---

## Tie Lab Findings to Admin Concepts

| Interview topic | Lab example | Script / doc |
|-----------------|-------------|--------------|
| Duplicate Teams | `FIN-Budget-Team` vs `FIN-BudgetPlanning-2025` | `naming-conventions.md` |
| Unused SharePoint site | `SharedDocuments-Old` — 45.6 GB, inactive since 2022 | `Get-SharePointSitesInventory.ps1` |
| Orphaned owner | `PROJ-LegacyMigration` — Inactive User, 2 guests | `Find-InactiveResources.ps1` |
| Excessive permissions / guests | 12 guests on `EXT-SALES-PartnerPortal-2025` | `Get-M365TeamsInventory.ps1` |
| Unmanaged Power Automate risk | `APP-IT-PasswordResetPortal` — HTTP, inactive owner | `power-platform-governance.md` |
| Risky connectors | `APP-FIN-BudgetDashboard` — SQL Server | `Get-PowerPlatformInventory.ps1` |
| External sharing risk | `temp-site` — sharing on, owner Unknown | `incident-and-escalation-runbook.md` |
| OneDrive oversharing | Dana Kim — 22 external shares, sensitive flag | `Get-OneDriveAccessReview.ps1` |

---

## Production vs Lab (Say Proactively)

"In this lab, scripts read CSV files. In a client or production tenant, I would use **Microsoft Graph** for Teams and group activity, **SharePoint admin center / PnP PowerShell** for site ownership and sharing, **sharing reports** for OneDrive, and **Power Platform admin center** exports for apps and connectors. The review logic and governance standards transfer directly—the data source changes."

---

## 10 Interview Questions with Strong Answers

### 1. "Walk me through this project."

"I modeled a fictional enterprise called Contoso Labs and wrote the governance documentation a platform team would maintain—framework, naming, lifecycle, access control, Power Platform policies, security checklist, and incident runbook. I created CSV inventories with realistic problems and PowerShell scripts that flag inactive, orphaned, and risky resources. Sample reports show how I'd prioritize remediation for Security and compliance stakeholders. Everything is runnable locally in simulation mode."

### 2. "How would you find inactive Teams in a real tenant?"

"I'd use Teams admin center usage reports or Microsoft Graph `getTeamsUserActivityDetail`, compare last activity to our policy threshold—180 days in the lab—and cross-reference owners in Entra ID. Disabled accounts trigger the orphaned-owner workflow in `lifecycle-management.md`. In the lab, `Get-M365TeamsInventory.ps1` does this against CSV data."

### 3. "What's the difference between a Team Owner and Member?"

"Owners control settings, apps, and membership—including deletion. Members collaborate on content. I apply least privilege: most users should be Members. Owners are limited to accountable leads. In the lab, `ENG-ProductLaunch-Alpha` has 25 members—that's fine—but Owner count should stay small."

### 4. "How do you handle external sharing risks?"

"At the tenant level, restrict SharePoint and OneDrive sharing in the admin center, set default link type to Specific people, require link expiration, and use the `EXT-` prefix for external collaboration workspaces. I inventory sites with sharing enabled and flag those without the prefix—like `SALES-ContosoDeal-2024`. Ownerless sites with sharing, like `temp-site`, escalate as P1 per the incident runbook."

### 5. "What Power Platform governance would you recommend?"

"Register every app, require business sponsor approval, complete security review for SQL, HTTP, and custom connectors, enforce DLP between business and non-business connectors, keep production apps out of the Default environment, and validate owners quarterly. The lab flags `APP-UNKNOWN-LegacyTool` and `APP-MKT-SocialScheduler` as examples of what happens without those controls."

### 6. "What does least privilege mean in Microsoft 365?"

"Give the minimum access required: Visitors instead of Members for read-only, cap Team Owners, remove departed users promptly, sponsor every guest, use security groups for scale, and review quarterly. The lab's access control guidelines document defines SLAs—for example, same-day removal on termination."

### 7. "How often should access reviews happen?"

"Quarterly for Teams, SharePoint membership, and guests, plus ad-hoc reviews on offboarding or incidents. Owners complete the access review template; IT executes removals and retains forms for audit readiness. The lab workflow is in `../workflows/access-review-workflow.md`."

### 8. "A Team has no owner—what do you do?"

"Flag it in inventory, assign an interim owner—usually the requester's manager—review content sensitivity and guests, then require a permanent owner within 30 days or archive/delete. Lab example: `test team 123` with owner `Unknown`. That's Critical in the consolidated inactive report."

### 9. "Why do naming conventions matter for governance?"

"They enable reporting and duplicate detection. `FIN-BudgetPlanning-2025` tells me department, purpose, and year. `test team 123` tells me nothing and can't be governed at scale. PowerShell naming checks in `M365LabHelpers.ps1` automate flagging non-compliant names."

### 10. "How is this different from earning a Microsoft certification?"

"Certifications validate knowledge. This project shows I can produce **operational artifacts**—frameworks, runbooks, inventory analysis, security findings, and remediation plans—that platform and governance roles require daily. It's the difference between knowing the admin center exists and documenting how a team would run a quarterly review."

---

## Questions to Ask the Interviewer

- "How does your team approach Teams sprawl and lifecycle reviews for clients?"
- "Is Power Platform governance centralized through a CoE or federated to business units?"
- "Do you use Entra ID Access Reviews or a manual quarterly process for guest access?"
- "What does a typical M365 assessment deliverable look like on your engagements?"
- "How much of your work is hands-on PowerShell/Graph versus admin center operations?"

---

## Quick Reference — Key Files to Mention

| Topic | File |
|-------|------|
| Governance model | `governance-framework.md` |
| Operational procedures | `admin-runbook.md` |
| Security review | `security-review-checklist.md` |
| Power Platform | `power-platform-governance.md` |
| Power Automate design | `../workflows/power-automate-approval-workflow.md` |
| Scripts | `../scripts/Find-InactiveResources.ps1` |
| Sample deliverable | `../reports/sample-governance-review-report.md` |

---

## Related Resources

- [Documentation Index](README.md)
- [Project README](../README.md)
