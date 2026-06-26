# Final Project Review — Microsoft 365 Platform Administration Lab

**Purpose:** Interview and publish readiness checklist for the Contoso Labs portfolio project.  
**Audience:** You (the candidate), recruiters, and technical interviewers.  
**Data:** All inventories, users, and findings are **simulated sample lab data** — not a real production tenant.

---

## Project Strengths

| Strength | Why it matters to hiring managers |
|----------|-----------------------------------|
| **End-to-end story** | Policy → sample data → scripts → workflows → reports — not just scripts in isolation |
| **Realistic flaws built in** | `test team 123`, `temp-site`, `APP-UNKNOWN-LegacyTool` mirror real audit findings |
| **Runnable in 2 minutes** | Interviewers can clone and execute without M365 credentials |
| **Production mapping** | Scripts document Graph, SharePoint Admin Center, and Power Platform equivalents |
| **Process design** | Workflows, forms, and Mermaid diagrams show operational thinking |
| **Security depth** | Separate governance and security reports; connector/DLP coverage |
| **Resume alignment** | Every resume bullet maps to specific files with evidence tables |
| **Honest framing** | Clear disclaimers — lab/simulation, not fake enterprise employment |

---

## Skills Demonstrated

| Category | Skills |
|----------|--------|
| **Platform administration** | Teams/site inventory, ownership validation, lifecycle management, guest access review |
| **Documentation** | Runbooks, checklists, workflows, IT forms, analyst-style reports |
| **Automation concepts** | PowerShell CSV processing, risk scoring, consolidated reporting |
| **Process design** | Approval chains, escalation paths, quarterly access review cadence |
| **Security awareness** | External sharing, sensitive data, connector risk, incident escalation |
| **Stakeholder communication** | Manager-ready reports with priorities, owners, and target dates |
| **Power Platform governance** | App review, DLP concepts, environment strategy, Power Automate workflow design |

---

## Microsoft 365 Keywords Demonstrated

| Keyword | Where demonstrated |
|---------|-------------------|
| Microsoft 365 | Framework scope across workloads |
| Microsoft Teams | Teams inventory, guest counts, naming, lifecycle |
| SharePoint Online | Site inventory, sharing capability, ownership, storage |
| OneDrive for Business | External sharing review, sensitive data flags |
| Entra ID (Azure AD) | Identity, MFA, RBAC, guest access context |
| Microsoft Graph | Referenced as production API for Teams/groups (scripts) |
| External sharing / B2B collaboration | `EXT-` prefix policy, guest attestation |
| Sensitivity labels / retention | Request forms and lifecycle template |
| Microsoft 365 admin centers | Documented equivalents for each script |
| Unified Audit Log | Security report and incident runbook |
| Least privilege | Access control guidelines |
| Guest access | Partner portal Team (12 guests) scenario |
| Workspace governance | Full lab theme |

---

## Power Platform Keywords Demonstrated

| Keyword | Where demonstrated |
|---------|-------------------|
| Power Platform | App inventory and governance framework |
| Power Apps | App review form, connector risk scenarios |
| Power Automate | `FLOW-IT-TeamsRequest-Provision` approval workflow |
| Data Loss Prevention (DLP) | Connector tier policy, Twitter/HTTP violations |
| Connectors | SQL, HTTP, Azure, Twitter risk examples |
| Environments | Developer / Test / Production / Default strategy |
| Power Platform Admin Center | Documented export and review process |
| Citizen development / fusion teams | App review and maker attestation |
| Solution review | Security review form and checklist |

---

## Security and Governance Keywords Demonstrated

| Keyword | Where demonstrated |
|---------|-------------------|
| Governance framework | `docs/governance-framework.md` |
| Identity and access management (IAM) | Access control guidelines |
| Multi-factor authentication (MFA) | Security checklist and guidelines |
| Role-based access control (RBAC) | Admin role documentation |
| Privileged Identity Management (PIM) | Referenced for admin roles |
| Data protection | OneDrive sensitive flags, sharing review |
| Compliance / audit evidence | Access review templates, retained reports |
| Risk prioritization | High / Medium / Low in scripts and reports |
| Incident response | Incident and escalation runbook |
| Shadow IT | Orphaned Power Apps with HTTP connectors |
| Security review | 54-point checklist, security report |
| Lifecycle management | 30/90/180-day reviews, inactive remediation |
| Naming standards | Department prefixes, `EXT-` for external collab |

---

## What to Study Before Interviews

| Topic | Study focus | Lab reference |
|-------|-------------|---------------|
| **Teams administration** | Ownership, guests, archiving, activity reports | Teams script + inventory CSV |
| **SharePoint admin** | Site properties, sharing policies, site owners | SharePoint script + `temp-site` scenario |
| **OneDrive sharing** | Anyone links, external recipients, revocation | OneDrive script + Dana Kim scenario |
| **Entra ID / guests** | B2B invitation, sponsorship, access reviews | Access control guidelines |
| **Power Platform DLP** | Business vs non-business connectors | `APP-MKT-SocialScheduler` (Twitter) |
| **Microsoft Graph basics** | Groups, sites, reports endpoints | Script header comments |
| **PowerShell for admins** | `Import-Csv`, filtering, export, error handling | `scripts/` folder |
| **ITIL / service management** | Request → approve → fulfill → review | Workflows and forms |
| **Compliance frameworks** | Evidence retention, access certification | Access review workflow |

**Honesty rule:** If asked about production experience, say: *"This is a lab project. In production I would use Graph and admin center exports with the same review logic."*

---

## 10 Interview Questions to Prepare For

### 1. "Walk me through this project."

**Prepare:** 30-second pitch (below) → open README → run one script → show one report finding.

### 2. "How would you find inactive Teams in a real tenant?"

**Prepare:** Teams usage reports via Graph (`getTeamsUserActivityDetail`), Teams Admin Center analytics, 180-day threshold, owner notification before archive.

### 3. "What do you do when a SharePoint site has no owner?"

**Prepare:** Restrict sharing → identify site purpose from URL/content → assign interim owner from department → lifecycle decision (archive/delete) → update inventory. Reference `temp-site`.

### 4. "How do you govern external sharing?"

**Prepare:** Default-deny or limited sharing policy, `EXT-` naming prefix, security review for guest access, quarterly attestation, sensitivity labels.

### 5. "What Power Platform risks concern you most?"

**Prepare:** HTTP/SQL connectors, Default environment production apps, orphaned owners, DLP bypass via connector combinations. Reference `APP-UNKNOWN-LegacyTool`.

### 6. "How do you run an access review?"

**Prepare:** Scope → export membership → owner attestation template → validate vs HR terminations → execute removals → store evidence. Reference quarterly workflow.

### 7. "What is least privilege in Microsoft 365?"

**Prepare:** Minimum role (Member vs Owner), limit guest access, review sharing links, PIM for admins, no permanent Global Admin for daily work.

### 8. "How does PowerShell help platform admins?"

**Prepare:** Automate inventory, flag policy violations at scale, export for tickets — but remediation still needs owner approval. Reference simulation scripts.

### 9. "How do you prioritize remediation findings?"

**Prepare:** P1 = ownerless + external sharing or orphaned security-sensitive apps; P2 = sensitive OneDrive oversharing; P3 = inactive with valid owner; P4 = naming sprawl.

### 10. "Is this production experience?"

**Prepare:** "No — it's a structured lab using simulated data. It demonstrates my understanding of governance workflows and the same review logic I'd apply with Graph and admin center tools in a real role."

---

## 30-Second Elevator Pitch

"I built a Microsoft 365 governance lab that shows how a platform team manages Teams, SharePoint, OneDrive, and Power Platform. It includes policy docs, sample inventories with realistic problems like ownerless sites and risky Power Apps, and PowerShell scripts that export prioritized risk reports. I can walk you from the governance policy to a specific finding — like temp-site with external sharing and no owner — to the remediation step I'd take."

---

## 2-Minute Technical Explanation

"After studying Microsoft 365 administration, I wanted to demonstrate platform-level thinking — not just end-user support. I created Contoso Labs, a fictional tenant, and built a full governance model around it.

On the policy side, I wrote a governance framework plus naming conventions, lifecycle management, access control guidelines, and a Power Platform governance doc. I also created security checklists, incident runbooks, and admin runbooks that describe how a platform team would operate day to day.

For data, I built CSV inventories — about 20 rows each for Teams, SharePoint, OneDrive, and Power Apps — with intentional problems you'd see in a real audit: duplicate Finance Teams, a site called temp-site with external sharing and an Unknown owner, OneDrive users with 15 to 22 external links on sensitive data, and apps using HTTP or SQL connectors without completed security review.

I wrote five PowerShell scripts in simulation mode. They read those CSVs, apply naming and ownership rules, assign High/Medium/Low risk, and export reports to an output folder. Find-InactiveResources.ps1 consolidates everything into one remediation list.

On the process side, I documented workflows for Team requests, Power Automate approvals, quarterly access reviews, and inactive resource lifecycle — with IT forms and Mermaid diagrams. I also wrote sample governance and security reports formatted like something I'd send to my manager.

Everything is simulation-only — no production tenant — but the structure mirrors enterprise IT: detect with inventory, prioritize by risk, remediate with owner attestation, and document evidence for compliance. That's the same approach I'd use in a real Microsoft 365 platform or IT support role."

---

## Publish Readiness Checklist

| Item | Status |
|------|--------|
| README is recruiter- and interviewer-friendly | Done |
| Sample data clearly labeled as fictional | Done |
| No production tenant claims | Done |
| Scripts run without credentials | Verify before publish |
| `.gitignore` excludes editor/OS files | Done |
| Reports reference `reports/output/` | Done |
| Disclaimer on README and reports | Done |
| FINAL_PROJECT_REVIEW.md created | Done |

---

## Related Documents

- [README.md](README.md) — project overview
- [docs/interview-talking-points.md](docs/interview-talking-points.md) — STAR method and extended Q&A
- [docs/governance-framework.md](docs/governance-framework.md) — policy baseline
- [reports/sample-governance-review-report.md](reports/sample-governance-review-report.md) — sample deliverable

> **Reminder:** Present this project as applied learning and documented methodology — not as production enterprise employment.
