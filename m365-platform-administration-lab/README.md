# Microsoft 365 Platform Administration Lab

**A portfolio lab project that models enterprise Microsoft 365 governance** — Teams, SharePoint Online, OneDrive, Power Platform, and Power Automate — using documented standards, sample inventories, PowerShell review scripts, workflows, templates, and reports.

**Fictional tenant:** Contoso Labs  
**Mode:** Simulation only (local CSV data — no live tenant, credentials, or production configuration)

---

## Project Overview

Microsoft 365 adoption creates long-term operational work: duplicate Teams, ownerless SharePoint sites, risky external sharing, and citizen-developed Power Apps without security review. This repository demonstrates how a **platform administration team** would address those problems through **policy, process, and repeatable review** — not one-off cleanup.

What you will find here:

- A **governance framework** and supporting documentation (naming, lifecycle, access control, security)
- **Sample CSV inventories** with realistic flaws built in on purpose
- **PowerShell scripts** that flag risks and export reports in simulation mode
- **Workflows and IT forms** for requests, approvals, access reviews, and lifecycle decisions
- **Sample governance and security reports** written for IT leadership

> **Disclaimer:** This is a **lab and portfolio project** using **simulated sample data** for learning and interview discussion. It does **not** represent work performed in a real production Microsoft 365 tenant. Do not present this as paid enterprise employment experience.

---

## Table of Contents

- [Business Problem](#business-problem)
- [Solution](#solution)
- [Tools Used](#tools-used)
- [Repository Structure](#repository-structure)
- [How to Run the Lab](#how-to-run-the-lab)
- [Screenshots or Demo Ideas](#screenshots-or-demo-ideas)
- [What I Learned](#what-i-learned)
- [How This Applies to Enterprise IT Support](#how-this-applies-to-enterprise-it-support)
- [Resume Bullet Alignment](#resume-bullet-alignment)
- [Interview Explanation](#interview-explanation)
- [Documentation Index](#documentation-index)
- [Disclaimer](#disclaimer)
- [License](#license)

---

## Business Problem

After Microsoft 365 rollout, most organizations accumulate collaboration debt. This lab models the symptoms platform and IT support teams see in enterprise environments:

| Problem | Example in sample data | Why it matters |
|---------|------------------------|----------------|
| **Teams sprawl** | `FIN-Budget-Team` vs `FINANCE BUDGET TEAM` vs `FIN-BudgetPlanning-2025` | Users store files in the wrong workspace; audits and eDiscovery miss content |
| **SharePoint site sprawl** | `temp-site`, `SharedDocuments-Old`, `old-facilities` | Orphaned sites consume storage and retain stale permissions |
| **Unclear ownership** | Owner = `Unknown`, `Unclear`, or `Inactive User` on Teams and sites | No one certifies access, approves guests, or authorizes deletion |
| **Risky sharing** | External sharing on sites without `EXT-` prefix; 12 guests on Sales partner Team | Data leaves the tenant without sponsor accountability |
| **OneDrive oversharing** | Dana Kim (22 external links); Drew Martinez (15 links) with sensitive data flags | Personal cloud storage becomes an ungoverned exfiltration path |
| **Unmanaged Power Platform apps** | `APP-UNKNOWN-LegacyTool` (HTTP); `APP-IT-PasswordResetPortal` (inactive owner) | Citizen-developed shadow IT bypasses change control and DLP |

Without governance, these issues compound until Security, Compliance, or storage costs force a reactive cleanup. This project shows a **proactive, documented approach**.

---

## Solution

The lab delivers an end-to-end governance model from policy through remediation evidence:

```
Policy (docs/)  →  Sample data (data/)  →  Review scripts (scripts/)
       →  Workflows + forms (workflows/, templates/)  →  Reports (reports/)
```

| Component | Purpose | Location |
|-----------|---------|----------|
| **Governance framework** | Roles, approvals, review cadence, escalation | [`docs/governance-framework.md`](docs/governance-framework.md) |
| **Naming and lifecycle standards** | Reduce duplicate and unused workspaces | [`docs/naming-conventions.md`](docs/naming-conventions.md), [`docs/lifecycle-management.md`](docs/lifecycle-management.md) |
| **Access and security guidelines** | Least privilege, guests, sharing, MFA context | [`docs/access-control-guidelines.md`](docs/access-control-guidelines.md), [`docs/security-review-checklist.md`](docs/security-review-checklist.md) |
| **Sample inventories** | 20+ rows per workload with deliberate governance scenarios | [`data/`](data/) |
| **PowerShell review scripts** | Flag inactive resources, naming issues, sharing risk, connector risk | [`scripts/`](scripts/) |
| **Workflows** | Team/site requests, Power Automate approvals, quarterly access review | [`workflows/`](workflows/) |
| **IT forms and templates** | Request forms, access review, lifecycle review | [`templates/`](templates/) |
| **Reports** | Analyst-style findings for managers and Security | [`reports/`](reports/) |

**Design principle:** Detect and prioritize with automation; remediate with owner attestation and documented approval.

---

## Tools Used

| Tool | Role in this lab |
|------|------------------|
| **Microsoft 365** | Collaboration platform context (Teams, SharePoint, OneDrive, Entra ID) |
| **SharePoint Online** | Site inventory, ownership, external sharing, retention concepts |
| **Microsoft Teams** | Workspace inventory, guest access, activity-based lifecycle |
| **OneDrive for Business** | Personal sharing review and sensitive-data flags |
| **Power Platform** | App and flow inventory, connector risk, DLP governance |
| **Power Automate** | Documented approval workflow for Team/site requests |
| **PowerShell** | Simulation-mode inventory scripts with production API notes |
| **Excel / CSV** | Sample admin-center-style exports used as script input |
| **Markdown** | Documentation, workflows, forms, and narrative reports |
| **Mermaid** | Workflow diagrams in [`workflows/workflow-diagrams.md`](workflows/workflow-diagrams.md) |

---

## Repository Structure

```
m365-platform-administration-lab/
├── README.md                      # Project overview (start here)
├── FINAL_PROJECT_REVIEW.md        # Interview prep, keywords, elevator pitch
├── docs/                          # Governance policies, runbooks, security checklists
│   └── README.md                  # Documentation index
├── data/                          # Sample lab CSV inventories (fictional Contoso data)
│   └── README.md                  # Data scenarios and column definitions
├── scripts/                       # PowerShell review scripts (simulation mode)
│   ├── M365LabHelpers.ps1         # Shared naming, risk, and export helpers
│   └── README.md                  # Script usage and production equivalents
├── workflows/                     # Request, approval, and access-review workflows
├── templates/                     # IT request forms and review templates
└── reports/                       # Sample findings and script-generated CSV output
    ├── README.md
    └── output/                    # Default export folder for script runs
```

---

## How to Run the Lab

**Requirements:** Windows, macOS, or Linux with PowerShell 5.1+ (or PowerShell 7+). No Microsoft 365 license or admin tenant required.

### Step 1 — Read the governance baseline

Start with [`docs/governance-framework.md`](docs/governance-framework.md) for scope, roles, and review cadence.

### Step 2 — Explore sample data

Open CSV files in [`data/`](data/). Every row is a deliberate scenario (inactive Team, missing owner, risky connector, etc.). See [`data/README.md`](data/README.md) for the full scenario list.

### Step 3 — Run the PowerShell scripts

```powershell
cd m365-platform-administration-lab\scripts
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

.\Get-M365TeamsInventory.ps1
.\Get-SharePointSitesInventory.ps1
.\Get-OneDriveAccessReview.ps1
.\Get-PowerPlatformInventory.ps1
.\Find-InactiveResources.ps1
```

**Output:** CSV reports in `reports/output/` plus risk summaries in the terminal.  
**Details:** [`scripts/README.md`](scripts/README.md)

### Step 4 — Review narrative reports

- [`reports/sample-governance-review-report.md`](reports/sample-governance-review-report.md) — quarterly governance findings
- [`reports/sample-security-review-report.md`](reports/sample-security-review-report.md) — security-focused review

### Step 5 — Follow a workflow end to end (optional)

1. Read [`workflows/teams-site-request-workflow.md`](workflows/teams-site-request-workflow.md)
2. Open [`templates/new-team-request-form.md`](templates/new-team-request-form.md)
3. View the diagram in [`workflows/workflow-diagrams.md`](workflows/workflow-diagrams.md)

**Estimated run time:** ~2 minutes for all scripts.

---

## Screenshots or Demo Ideas

Screenshots are not included yet. These are strong demo options for GitHub, LinkedIn, or live interviews:

| Demo | What to capture | Talking point |
|------|-----------------|---------------|
| **Script terminal output** | Risk summary table from `Get-M365TeamsInventory.ps1` | "The script flags 13 of 21 Teams — inactive, missing owners, high guest counts" |
| **Consolidated report** | `Find-InactiveResources.ps1` output sorted by High/Medium/Low | "One script merges all workloads into a remediation list" |
| **CSV in Excel** | `reports/output/teams-governance-review.csv` with filters | "Same structure as admin-center exports, ready for owner outreach" |
| **Workflow diagram** | Mermaid render of New Team request | "Every request follows manager → IT → Security → provision" |
| **Security report excerpt** | P1 items: `temp-site`, `APP-UNKNOWN-LegacyTool` | "I prioritize ownerless sharing and orphaned HTTP apps first" |
| **Before/after naming** | Side-by-side: `test team 123` vs `FIN-BudgetPlanning-2025` | "Naming standards prevent sprawl at creation time" |
| **Form walkthrough** | `templates/new-team-request-form.md` in preview | "Owners, guests, and sensitivity are captured before provisioning" |

**Live interview tip:** Share screen, run `Find-InactiveResources.ps1`, then open the governance report and trace one finding from CSV → script flag → recommended action.

---

## What I Learned

Through this lab, I learned:

- How to define **accountable ownership** for Teams, SharePoint sites, and Power Apps — and what breaks when ownership is missing or unclear.
- How to operationalize **lifecycle reviews** (30, 90, 180 days, and annual) instead of treating cleanup as a one-time project.
- How **naming conventions** and duplicate detection reduce Teams and site sprawl before storage and permission debt accumulate.
- How **least privilege**, **guest sponsorship**, and **external sharing defaults** work together to limit permission sprawl.
- How **Power Platform DLP and connector tiers** belong in the same governance model as SharePoint sharing policies.
- How to translate admin-center-style CSV exports into **prioritized remediation lists** using PowerShell.
- How to produce **audit-ready evidence** — checklists, workflows, forms, and ticket-style reports — not just technical output.
- How to document **production-equivalent steps** (Graph, SharePoint Admin Center, Power Platform Admin Center) without requiring a live tenant for portfolio review.

---

## How This Applies to Enterprise IT Support

Platform administration and IT support teams routinely:

| Enterprise task | Lab equivalent |
|-----------------|----------------|
| Triage new Teams/site requests | [`workflows/teams-site-request-workflow.md`](workflows/teams-site-request-workflow.md) + request forms |
| Enforce naming and prevent duplicates | [`docs/naming-conventions.md`](docs/naming-conventions.md) + script naming checks |
| Run quarterly access reviews with owners | [`workflows/access-review-workflow.md`](workflows/access-review-workflow.md) + access review template |
| Identify inactive or orphaned resources | `Find-InactiveResources.ps1` + lifecycle template |
| Escalate sharing and connector risk to Security | Sample security report + incident runbook |
| Coach citizen developers on app registration | Power Platform review form + governance doc |
| Document findings for managers and Compliance | Governance and security sample reports |

This lab mirrors deliverables IT support and platform admin roles produce — in a safe, repeatable format hiring managers can evaluate without tenant access.

---

## Resume Bullet Alignment

**Resume entry:**

> Microsoft 365 Platform Administration Lab | Microsoft 365, SharePoint Online, Teams, OneDrive, Power Automate, PowerShell, Excel

### Bullet 1 — Governance framework

> Built a sample Microsoft 365 governance framework for managing Teams workspaces, SharePoint Online sites, OneDrive access, and Power Platform usage in an enterprise environment.

| Evidence | Location |
|----------|----------|
| Framework scope, roles, approvals | [`docs/governance-framework.md`](docs/governance-framework.md) |
| Workload-specific standards | [`docs/access-control-guidelines.md`](docs/access-control-guidelines.md), [`docs/power-platform-governance.md`](docs/power-platform-governance.md) |
| Sample inventories | [`data/*.csv`](data/) |
| Review automation concept | [`scripts/*.ps1`](scripts/) |

### Bullet 2 — Naming, lifecycle, and sprawl reduction

> Created naming convention standards, lifecycle review steps, access control guidelines, and documentation for reducing duplicate or unused collaboration spaces.

| Evidence | Location |
|----------|----------|
| Naming standards | [`docs/naming-conventions.md`](docs/naming-conventions.md) |
| Lifecycle stages | [`docs/lifecycle-management.md`](docs/lifecycle-management.md) |
| Request and review forms | [`templates/`](templates/) |
| Duplicate/inactive findings | [`reports/sample-governance-review-report.md`](reports/sample-governance-review-report.md) |

### Bullet 3 — Security and compliance documentation

> Documented security considerations related to authentication, permissions, data protection, citizen-developed apps, and Power Platform solution reviews.

| Evidence | Location |
|----------|----------|
| Security checklist | [`docs/security-review-checklist.md`](docs/security-review-checklist.md) |
| Connector and DLP governance | [`docs/power-platform-governance.md`](docs/power-platform-governance.md) |
| Sample security findings | [`reports/sample-security-review-report.md`](reports/sample-security-review-report.md) |
| Incident handling | [`docs/incident-and-escalation-runbook.md`](docs/incident-and-escalation-runbook.md) |

### Bullet 4 — PowerShell administration practice

> Practiced PowerShell-based administration concepts for reviewing users, groups, permissions, site ownership, and platform configuration.

| Evidence | Location |
|----------|----------|
| Inventory scripts | [`scripts/`](scripts/) |
| Shared flag and naming logic | [`scripts/M365LabHelpers.ps1`](scripts/M365LabHelpers.ps1) |
| Admin procedures | [`docs/admin-runbook.md`](docs/admin-runbook.md) |

---

## Interview Explanation

**Short answer you can say out loud:**

> "I built a Microsoft 365 governance lab around a fictional company called Contoso Labs. The sample data includes realistic problems — duplicate Finance Teams, a SharePoint site called temp-site with no owner and external sharing turned on, and Power Apps using HTTP connectors without a security review. I wrote PowerShell scripts that read CSV inventories and export prioritized risk reports, plus the full policy layer: naming standards, lifecycle workflows, access review forms, and sample reports I'd send to a manager. It's simulation-only — no production tenant — but it shows how I think about platform administration from policy through remediation."

**Deeper prep:** [`FINAL_PROJECT_REVIEW.md`](FINAL_PROJECT_REVIEW.md) and [`docs/interview-talking-points.md`](docs/interview-talking-points.md)

---

## Documentation Index

| Folder | Index |
|--------|-------|
| Policies and runbooks | [`docs/README.md`](docs/README.md) |
| Sample CSV data | [`data/README.md`](data/README.md) |
| PowerShell scripts | [`scripts/README.md`](scripts/README.md) |
| Reports | [`reports/README.md`](reports/README.md) |
| Interview preparation | [`FINAL_PROJECT_REVIEW.md`](FINAL_PROJECT_REVIEW.md) |
| Portfolio website | [`website/`](website/) |

---

## Disclaimer

**Educational portfolio project only.**

- All organization names, users, sites, Teams, metrics, and findings are **fictional sample lab data**.
- Scripts run in **simulation mode** against local CSV files.
- No real tenant IDs, secrets, passwords, or production configurations are included.
- This project does **not** claim experience administering a production enterprise Microsoft 365 tenant.
- Production use requires appropriate licensing, admin roles, organizational policy approval, and change control.

Adapt templates and policies to your organization's standards before any operational use.

---

## License

Provided for portfolio and learning. Use and adapt with attribution to your own organization's requirements.
