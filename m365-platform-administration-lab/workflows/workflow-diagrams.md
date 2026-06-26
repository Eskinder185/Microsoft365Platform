# Workflow Diagrams

Mermaid diagrams for key Microsoft 365 governance workflows in the Contoso Labs project. Render in GitHub, Azure DevOps, or any Markdown viewer with Mermaid support.

---

## 1. New Team Request

```mermaid
flowchart TD
    A[Requestor submits New Team Request Form] --> B{Manager approval}
    B -->|Rejected| Z[Notify requestor with reason]
    B -->|Approved| C[IT platform review]
    C -->|Invalid name or duplicate| Y[Return to requestor]
    C -->|Approved| D{Security review required}
    D -->|Yes| E[Security team review]
    D -->|No| F[Provision Microsoft Team]
    E -->|Rejected| Z
    E -->|Approved| F
    F --> G[Assign primary and backup owner]
    G --> H[Add to governance inventory]
    H --> I[Schedule 30-day lifecycle check-in]
    I --> J[Closed - Active monitoring]
```

**Workflow reference:** [teams-site-request-workflow.md](teams-site-request-workflow.md)  
**Form:** [new-team-request-form.md](../templates/new-team-request-form.md)

---

## 2. New SharePoint Site Request

```mermaid
flowchart TD
    A[Requestor submits SharePoint Site Request Form] --> B{Manager approval}
    B -->|Rejected| Z[Notify requestor with reason]
    B -->|Approved| C[IT platform review]
    C -->|Check naming and duplicates| C1{Site only or with Team}
    C1 -->|Team-backed| C2[Link to existing or new Team request]
    C1 -->|Site only| D{External sharing requested}
    C2 --> D
    D -->|Yes| E[Security review - EXT prefix required]
    D -->|No| F[Provision SharePoint site]
    E -->|Rejected| Z
    E -->|Approved| F
    F --> G[Apply retention label and sharing policy]
    G --> H[Assign site owners]
    H --> I[Add to governance inventory]
    I --> J[Schedule lifecycle review]
    J --> K[Closed - Active monitoring]
```

**Workflow reference:** [teams-site-request-workflow.md](teams-site-request-workflow.md)  
**Form:** [sharepoint-site-request-form.md](../templates/sharepoint-site-request-form.md)

---

## 3. Power Platform App Review

```mermaid
flowchart TD
    A[Maker submits Power Platform App Review Form] --> B{Business sponsor approval}
    B -->|Rejected| Z[Return to maker with feedback]
    B -->|Approved| C[IT platform inventory check]
    C --> D{Risky connectors or production environment}
    D -->|Yes| E[Security team review]
    D -->|No| F[IT documents app in inventory]
    E -->|Rejected| G[Disable app or remediate connectors]
    E -->|Approved with conditions| F
    F --> H{Promote to production environment}
    H -->|Approved| I[App active in production]
    H -->|Not required| I
    I --> J[Schedule annual re-certification]
    J --> K[Closed - In monitoring]
    G --> K
```

**Form:** [power-platform-app-review-form.md](../templates/power-platform-app-review-form.md)  
**Governance:** [power-platform-governance.md](../docs/power-platform-governance.md)

---

## 4. Quarterly Access Review

```mermaid
flowchart TD
    A[Platform admin initiates quarterly review] --> B[Run inventory scripts and export membership]
    B --> C[Prioritize high-risk resources]
    C --> D[Distribute access review template to owners]
    D --> E[Owners review members guests and sharing links]
    E --> F{Owner response within 10 days}
    F -->|No| G[Escalate to owner manager]
    G --> E
    F -->|Yes| H[IT validates submissions vs HR data]
    H --> I{High-risk exceptions}
    I -->|Yes| J[Security team approval]
    I -->|No| K[Execute access removals]
    J --> K
    K --> L[Update inventory and ReviewNeeded flags]
    L --> M[Store evidence for compliance]
    M --> N[Publish quarterly summary report]
    N --> O[Close review ticket]
```

**Workflow reference:** [access-review-workflow.md](access-review-workflow.md)  
**Template:** [access-review-template.md](../templates/access-review-template.md)

---

## 5. Inactive Resource Lifecycle Review

```mermaid
flowchart TD
    A[Run Find-InactiveResources.ps1] --> B[Sort findings by risk level]
    B --> C[Notify resource owner]
    C --> D{Owner response within 10 days}
    D -->|Continue active| E[Owner completes lifecycle review template]
    D -->|Archive| F[Restrict permissions to read-only]
    D -->|Delete| G[Compliance sign-off required]
    D -->|No response| H[Escalate to owner manager]
    E --> I[Update inventory status Active]
    F --> J[Archive site or Team]
    G --> K[Delete resource and audit log]
    H --> L[Assign interim owner]
    L --> M{Interim owner decision}
    M -->|Archive| F
    M -->|Delete| G
    M -->|Continue| E
    I --> N[Schedule next review cycle]
    J --> N
    K --> N
```

**Script:** `scripts/Find-InactiveResources.ps1`  
**Template:** [lifecycle-review-template.md](../templates/lifecycle-review-template.md)

---

## Diagram Index

| Diagram | Workflow document | Primary template |
|---------|-------------------|------------------|
| New Team request | [teams-site-request-workflow.md](teams-site-request-workflow.md) | [new-team-request-form.md](../templates/new-team-request-form.md) |
| New SharePoint site request | [teams-site-request-workflow.md](teams-site-request-workflow.md) | [sharepoint-site-request-form.md](../templates/sharepoint-site-request-form.md) |
| Power Platform app review | [power-automate-approval-workflow.md](power-automate-approval-workflow.md) | [power-platform-app-review-form.md](../templates/power-platform-app-review-form.md) |
| Quarterly access review | [access-review-workflow.md](access-review-workflow.md) | [access-review-template.md](../templates/access-review-template.md) |
| Inactive resource lifecycle | [lifecycle-management.md](../docs/lifecycle-management.md) | [lifecycle-review-template.md](../templates/lifecycle-review-template.md) |

---

## Related Documents

- [Teams Site Request Workflow](teams-site-request-workflow.md)
- [Power Automate Approval Workflow](power-automate-approval-workflow.md)
- [Access Review Workflow](access-review-workflow.md)
- [Incident and Escalation Runbook](../docs/incident-and-escalation-runbook.md)
