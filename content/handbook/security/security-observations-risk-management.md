---
title: Security Observations & Exceptions Management Procedure
---

## Purpose

This document establishes division-wide procedures for security risk management across all Security Division teams at GitLab. These procedures ensures consistent identification, documentation, prioritization, treatment, and tracking of security observations, recommendations and findings to improve efficiency, enable holistic visibility, and increase adoption rates of security recommendations.

## Scope

These procedures applies to all Security Division risk sources and teams responsible for generating security recommendations, findings, and observations. The onboarding of different risk sources into the Security Observations & Exceptions Manangement (SOEM) process will be deployed through a phased approach to ensure proper standardization and successful adoption across teams.

Coverage includes identified risk sources:

| # | Project | Team | USRM Phase |
|:-:| :------ | :--: |-----------|
| 1 | [Compliance Observations](https://gitlab.com/gitlab-com/gl-security/security-assurance/security-compliance-commercial-and-dedicated/observation-management/-/issues) | Sec Compliance | Phase 1 |
| 2 | [Security Policy Exceptions](https://gitlab.com/gitlab-com/gl-security/security-assurance/security-compliance-commercial-and-dedicated/exceptions/-/issues/?sort=created_asc&state=opened&first_page_size=100) | Sec Compliance | Phase 1 |
| 3 | [Product Risk Register](https://gitlab.com/gitlab-com/gl-security/security-assurance/security-risk-team/storm-risk-register/-/issues/?sort=created_asc&state=opened&label_name%5B%5D=Department%3A%3AProduct%20Security&first_page_size=100) | ProdSec | TBD |
| 4 | [TPRM Security Notices](https://gitlab.com/gitlab-com/gl-security/security-assurance/security-risk-team/third-party-vendor-security-management/-/issues/?sort=created_date&state=opened&label_name%5B%5D=TPRM%3ASecurity%20Notice&first_page_size=100) | Sec Risk | Phase 1 |
| 5 | [Vulnerabilities](https://gitlab.com/groups/gitlab-com/gl-security/product-security/vulnerability-management/-/issues/?sort=created_asc&state=opened&label_name%5B%5D=bug%3A%3Avulnerability&first_page_size=100) | Vuln Mgmt. | TBD |
| 6 | Incidents | SIRT | TBD |
| 7 | Red Team Recommendations (~RTRec::) | Red Team | Phase 1 |
| 8 | [Inventory findings](https://gitlab.com/gitlab-com/gl-security/product-security/inventory/-/issues) | Sec Architecture | Phase 1 |
| 9 | [Wiz Findings](https://app.wiz.io/p/production) | InfraSec | TBD |
| 10 | Threat Intel Recommendations (~TIRec::) | Threat Intel | TBD |
| 11 | Signals Engineering (~SET::Signals-Improvement, SET::Detection-New, SET::Signal-Gap) | Signals Engineering | TBD |
| 12 | [GitLab vulnerabilities](https://gitlab.com/gitlab-org/gitlab/-/issues/?sort=created_date&state=opened&label_name%5B%5D=bug%3A%3Avulnerability&first_page_size=100) | AppSec/Multiple | TBD |
| 13 | Data Security Recommendations (~DataSec::consult) | DataSec | TBD |
| 14 | Corp Sec Recommendations (~corpsec-metric::consult and ~corpsys-gitlab-com) | CorpSec | TBD |
| 15 | Trust and Safety Contributions (~"Trust and Safety contribution") | T&S | TBD |
| 16 | [Security Reviews](https://gitlab.com/gitlab-com/gl-security/product-security/infrastructure-security/bau/-/issues/?sort=created_asc&state=all&search=Security+review&first_page_size=100&show=eyJpaWQiOiI0OTYiLCJmdWxsX3BhdGgiOiJnaXRsYWItY29tL2dsLXNlY3VyaXR5L3Byb2R1Y3Qtc2VjdXJpdHkvaW5mcmFzdHJ1Y3R1cmUtc2VjdXJpdHkvYmF1IiwiaWQiOjEzNjYzMDUzOH0%3D) | InfraSec | TBD |

## Roles and Responsibilities

| Role            | Responsibility                                                        |
|-----------------|-----------------------------------------------------------------------|
| Risk Identifier | DRI for identifying the risk, providing the recommendation, and determining stakeholders involved with remediation |
| Business Risk Manager | DRI for validating the risk is valid and confirming a remediation owner <br><br> If no remediation path is available, the business risk manager must follow the formal risk acceptance process and document the decision. |
| Remediation Owner| DRI of risk management lifecycle including confirming assignees, due dates and fine tuning remediation plans in order to meet requirements identified in recommendation. |
| Security Risk Manager | DRI for validating the remediation plan addresses the recommendation |
| Remediation Coordinator | DRI (from the Compliance or Risk team) for ensuring security risks identified meet service level commitments and escalating as necessary |

### Authority Matrix

When security risks are identified, the following management levels must be informed based on risk priority to make decisions about risk response (remediation, acceptance, or other treatment options).

| Risk Priority | Business Risk Manager Authority Level | Security Risk Manager Authority Level |
|---------------|--------------------------------|--------------------------------|
| **Low (Priority 4)** | Manager level | Manager level (from originating security team) |
| **Medium (Priority 3)** | Director level | Director level (from originating security team) |
| **High (Priority 2)** | VP level | VP level (from originating security team) |
| **Critical (Priority 1)** | VP level | VP level (from originating security team) |

## Procedure

The risk management flow can be seen below:

```mermaid
graph TD;
    A[Security Risk Identification] --> B[Risk Rating]
    B --> C[Recommendation]
    C --> D[Business Acknowledgment]
    D --> E[Remediation Plan]
    E --> F[Security Acknowledgment]
    F --> G[Monitoring]
    G --> H[Remediation/Closure]
```

### Service Level Commitments

These commitments establish standardized timing expectations for each phase of the security risk management process. They ensure consistent response times across all security teams and provide clear expectations to business stakeholders regarding when they can expect actions and responses during the risk lifecycle.

| Phase | Duration |
|-------|----------|
| Risk Rating | 2 business days |
| Recommendation Development | 1 business day |
| Business Acknowledgment | 2 business days |
| Action Plan Development | 5 business days |
| Security Acknowledgment | 2 business days |
| Monitoring Setup | 1 business day |
| Remediation/Closure | Based on risk source and priority |

### Identification

Each team in Security has their own defined workflows. One of the outputs of these workflows is a risk being identified that requires action or remediation. In order to normalize risks in order to assess priority, the following steps should be completed.

Once identified, the risk should be opened in a issue following the team's standard format and issue templates. The risk identifier is responsible for opening an issue in the related GitLab project. The risk identifier fills out all necessary risk information, remediation recommendations and submits the risk to the remediation owner for validation. The Risk Manager is responsible for managing the risk through the risk lifecycle. This includes linking the risk to the associated issues/epics, validating the risk with the Remediation Owner, tracking all remediation progress and updating the GitLab issue with current information and status updates. Each risk will be assigned a risk rating, which should drive the priority of remediation.

#### Drafting Risk Description Guidance

The description should include the who, what, when, where, why, and how related to the risk. As a review step, if you knew nothing about this risk could you understand the finding, how it was identified, and the effect it has on objectives? Consider leveraging the 4Cs model:

- Condition - current state
- Criteria - desired state based on policy, requirement, control, regulation, etc.
- Cause - root cause of the observation
- Consequence - actual or potential effect on objectives/assets

For additional helpful risk drafting guidance from the Prod Sec department can be found [here](/handbook/security/product-security/security-platforms-architecture/risk-register/well-articulated-prodsec-risks/#what-makes-a-well-articulated-risk).

#### Required Labels

Required labels need to be applied to enable prioritization and reporting and metrics. These labels are as follows:

| Label Category | Options | Usage |
|----------------|---------|-------|
| **Workflow Status** | Use [GitLab work item status](https://docs.gitlab.com/user/work_items/status/) | Process tracking |
| **Department**|`Department:[department-name]`| To identify interested department or where the issue originated from |
| **Division**| `Division:Security`| To identify the security division issues|
| **Priority** | `priority::1`, `priority::2`, `priority::3`, `priority::4` | Aligns with GitLab standard priority framework |
| **Severity** | `severity::1`, `severity::2`, `severity::3`, `severity::4` | Aligns with GitLab standard severity framework |
| **Team** | `team:[team-name]` | `team:sec-compliance`, `team:prodsec` |
| **Risk Type** | `risk-type:vulnerability`, `risk-type:compliance`, `risk-type:policy`, `risk-type:configuration`, `risk-type:process` | Risk categorization |
| **STORM Risk** | `STORM RISK:#` | To enable risk reporting |

#### Optional Labels

| Label Category | Options | Usage |
|----------------|---------|-------|
| **System** | `system:[system-name]` | For affected systems |
| **Fiscal Year and Quarter** | `FY25-Q3`, `FY25-Q4` | Planning alignment |
| **Escalation** | `escalated::level-1`, `escalated::level-2` | When escalated |
| **Product Group** | `group::authorization` | For action owning group |

#### Team-Specific Labels (preserve existing conventions)

| Team | Label Format | Examples |
|------|-------------|----------|
| **Red Team** | `~RTRec::` | `~RTRec::findings` |
| **Threat Intel** | `~TIRec::` | `~TIRec::recommendations` |
| **Data Security** | `~DataSec::consult` | `~DataSec::consult` |
| **Signals Engineering** | `~SET::` | `~SET::Signals-Improvement`, `~SET::DetectionNew`, `~SET::Signal-Gap` |
| **Corp Sec** | `~corpsec-metric::consult`, `~corpsys-gitlab-com` | Team conventions |
| **Trust and Safety** | `~"Trust and Safety contribution"` | Team conventions |
| **Observations** | `Observation Workflow::` | `Observation Workflow::Identified`, `Observation Workflow::Validated` |
| **Risk Management** | `RiskRating::` | `RiskRating::Critical`, `RiskRating::High` |

### Risk Rating

Many teams (example [SIRT](/handbook/security/security-operations/sirt/severity-matrix/)) have existing risk assessment methodologies. For those that don't, please use the standardized GitLab [priority](https://docs.gitlab.com/development/labels/#priority-labels) and [severity](https://docs.gitlab.com/development/labels/#severity-labels) framework, adapted for security division requirements:

#### Priority Rating (Business Impact and Urgency)

| Priority | Label | Criteria | Target Resolution | Notification | Equivalent Mappings |
|----------|-------|----------|-------------------|--------------|-------------------|
| **1 (Critical)** | `priority::1` | Urgent security threat requiring immediate action regardless of team capacity | 30 days maximum | Immediate escalation to Security leadership | StORM Critical (26-30), Vulnerability Critical (CVSS 9.0-10.0), Observations Critical (16) |
| **2 (High)** | `priority::2` | High impact security issue that will be addressed soon with dedicated capacity | 60-90 days | Security management notification within 24 hours | StORM High (21-25), Vulnerability High (CVSS 7.0-8.9), Observations (12-15) |
| **3 (Medium)** | `priority::3` | Important security improvements that may compete with other priorities | 90-120 days | Standard team lead notification | StORM Medium (11-20), Vulnerability Medium (CVSS 4.0-6.9), Observations (4-11) |
| **4 (Low)** | `priority::4` | Security enhancements with no designated timeline | No specific timeline | Standard backlog management | StORM Low (1-10), Vulnerability Low (CVSS 0.1-3.9), Observations (1-3) |

#### Severity Rating (Technical Impact and Complexity)

| Severity | Label | Definition | Examples | Remediation SLO |
|----------|-------|------------|----------|-----------------|
| **1 (Blocker)** | `severity::1` | Security issue that completely blocks normal operations or causes data loss | System compromise with no workaround, active data breach, critical control failure | Immediate mitigation required |
| **2 (Critical)** | `severity::2` | Security issue with significant impact but complex workaround available | Critical vulnerabilities with limited exploit scenarios, major compliance gaps | 30 days for Critical vulnerabilities, 90 days for observations |
| **3 (Major)** | `severity::3` | Security issue with moderate impact and reasonable workaround | Medium vulnerabilities, process improvements, minor compliance issues | 90 days for vulnerabilities, 12 months for observations |
| **4 (Minor)** | `severity::4` | Security enhancement or minor issue with minimal impact | Best practice improvements, documentation updates, low-priority recommendations | 180 days for vulnerabilities, 18 months for observations |

#### Risk Assessment Guidelines

When assigning priority and severity ratings, consider these factors:

**Priority Assessment Factors**:

- **Business Impact**: Effect on operations, customers, and revenue
- **Regulatory Requirements**: Compliance deadlines and obligations
- **Stakeholder Urgency**: Leadership and customer expectations
- **Resource Availability**: Team capacity and competing priorities

**Severity Assessment Factors**:

- **Technical Impact**: System functionality and security posture
- **Scope of Affected Systems**: Number and criticality of impacted assets
- **Exploitability**: Ease of exploitation or occurrence
- **Compensating Controls**: Existing mitigations that reduce severity

### Recommendations

Recommendations reflect how the risk/observation will be addressed. ISO 31000 recommends applying one or more of the following approaches to treating risks:

- Avoid - Deciding not to start or continue with an activity that gives rise to the risk, or removing the risk source altogether
- Mitigate - Introducing controls that reduce either the likelihood of the risk occurring or the impact.
- Transfer - Sharing the risk with a third-party through contracts, outsourcing, or insurance.
- Accept - Making an informed decision to take the risk.

Recommendations should:

- Address the root cause - If this can't be done, the recommendation should reduce the likelihood or impact of the risk.
- Be low-context.
- Achievable – Realistic given available resources, skills, and constraints.
- Actionable – Clearly states what needs to be done, by whom, and when.

Additional helpful guidance from the Red Team can be found [here](/handbook/security/security-operations/red-team/how-we-operate/#security-recommendations-across-gitlab).

### Business Acknowledgement

As mentioned above, getting stakeholder buy-in greatly increases the likelihood that the issue will be addressed. Tag the risk owner in the issue for acknowledgment and offer to create an issue in their project.

### Remediation Plan

Using your recommendation, work with the appropriate owner group to develop a [SMART](/handbook/security/critical-projects/#smart-and-not-an-okr) remediation plan.

#### Immediate Actions (if applicable for Critical/High risks)

- List urgent steps to reduce immediate risk
- Assign responsible individuals
- Set short-term deadlines (24-72 hours)

#### Short-term Actions (Current Quarter)

- Primary remediation activities
- Resource requirements and assignments
- Milestone dates and deliverables
- Testing and validation procedures

#### Long-term Actions (Multi-quarter if needed)

- Strategic improvements or large-scale changes
- Project planning requirements
- Budget and resource planning
- Success metrics and monitoring

#### Contingency Planning

- Alternative approaches if primary plan fails
- Compensating controls for interim protection
- Risk acceptance criteria if remediation not feasible

#### Implementation Timeline

| Phase | Activities | Owner | Target Date | Status |
|-------|------------|-------|-------------|---------|
| 1 | [Activity] | [Owner] | [Date] | [Status] |
| 2 | [Activity] | [Owner] | [Date] | [Status] |

### Risk Acceptance

There may be instances where we decide to accept risk rather than avoid, mitigate, or transfer it. If risk acceptance is desired, the remediation owner must provide:

1. **Risk Description**: Clear statement of the risk
2. **Business Justification**: Why acceptance is necessary
3. **Compensating Controls**: What mitigations are in place to reduce exposure
4. **Expected Duration**: How long acceptance is needed (maximum is 24 months based on risk rating)
5. **Residual Risk**: What risk remains after compensating controls

The risk coordinator validates that acceptance is appropriate based on our risk tolerance and compliance/regulatory obligations. Approvals are required from the department's management team per the [Authority Matrix](/handbook/security/security-observations-risk-management.md#authority-matrix).

Once approved, apply the `risk-acceptance::active` label and the appropriate risk level label. **The issue remains open** as an active risk acceptance that will be tracked and periodically reviewed.

#### Periodic Review Schedule

The risk coordinator performs periodic reviews at these intervals:

| Risk Level | Review Frequency |
|------------|------------------|
| Critical | Every 6 months |
| High | Every 12 months |
| Medium | Every 18 months |
| Low | Every 24 months |

For each review, the risk coordinator will:

1. Evaluate if original risk conditions still exist
2. Assess whether risk severity has changed
3. Review changes to threat landscape or business environment
4. Confirm acceptance justification remains valid
5. Evaluate if remediation options have become available
6. Verify compensating controls are still effective

### Security Acknowledgment

Security will validate that the following is in place:

- Treatment plan or risk acceptance
- Due date for follow-up/remediation testing
- Required labels
- Monitoring in place

### Monitoring

### Recommendation Quality and Escalation

To ensure recommendation issues from security teams are accurate, current, and properly managed, we leverage the [triage bot](https://gitlab.com/gitlab-org/ruby/gems/gitlab-triage) in each team's project that provides recommendations. This automated system maintains issue quality and ensures timely resolution of security recommendations across the division.

#### Required Triage Bot Policies

All security teams generating recommendations must implement the following automated policies in their respective projects:

1. **Stale Issue Nudging**

Policy: Automated nudging when issues remain inactive

- Trigger: Issues without updates for 30 days
- Action: After 30 days of inactivity, add `stale` label and add comment requesting status update and tag assignee
- Exception: Issues labeled `ignore` or `blocked` are excluded

<details>
  <summary>Example Policy</summary>

  ```yaml
  - name: Nudge stale issues
    conditions:
      issue_type: issue
      forbidden_labels:
        - stale
        - <blocked team label here>
      state: opened
      date:
          attribute: updated_at
          condition: older_than
          interval_type: months
          interval: 1
      actions:
          redact_confidential_resources: false
          comment: |
             {{author}} This issue has not been updated in 1 month.

              If this issue is still relevant, please provide an update and/or update the workflow status.

              The `stale` label has been applied to help track issues requiring attention.
          labels:
            - stale
```

</details>

1. **Missing Assignee Management**

Policy: All recommendation issues must have designated owners

- Trigger: Issues without assignees after 48 hours of creation
- Action: Add `needs-assignee` label
- Exception: Issues in backlog milestone may remain unassigned

<details>
  <summary>Example Policy</summary>

  ```yaml
    - name: Alert when issue has no assignees
      conditions:
        issue_type: issue
        forbidden_labels:
            - Missing_Assignee
        ruby: resource[:assignees].empty?
        state: opened
      actions:
          redact_confidential_resources: false
          comment: |
            {{author}}, This issue is missing an assignee.
          labels:
            - Missing_Assignee
    - name: Remove Missing_Assignee label when there are assignees
      conditions:
        issue_type: issue
        labels:
            - Missing_Assignee
        ruby: |
            !resource[:assignees].empty?
        state: opened
        actions:
          remove_labels:
            - Missing_Assignee
  ```

</details>

1. **Past Due Issue Tracking**

Policy: Overdue issues require immediate attention and justification

- Trigger: Issues past their due date
- Action: Add `overdue` label and comment requesting updated timeline
- Exception: Issues with approved timeline extensions (documented in comments)

<details>
  <summary>Example Policy</summary>

  ```yaml
    - name: Comment on past due issues
      conditions:
        state: opened
        issue_type: issue
        forbidden_labels:
            - overdue
            - bot-ignore
        ruby: |
            past_due_date?
        actions:
          redact_confidential_resources: false
          comment: |
            {{author}} This issue is past due. Please review and update the timeline or mark as completed.
          labels:
            - overdue
  ```

</details>

1. **Due Date Enforcement**

Policy: All recommendation issues must have realistic timelines

- Trigger: Issues older than 7 days without due dates
- Action: Add `needs-due-date` label and request timeline from assignee
- Exception: Research or discovery issues may use milestone dates instead

<details>
  <summary>Example Policy</summary>

  ```yaml
    - name: Comment no due date issues
      conditions:
        state: opened
        issue_type: issue
        forbidden_labels:
            - missing_duedate
        ruby: resource[:due_date].nil?
      actions:
          redact_confidential_resources: false
          comment: |
            {{author}} This issue has no due date. Please review and update the timeline or mark as completed.
          labels:
            - missing_duedate
  ```

</details>

1. **Required Labels Enforcement**

Policy: All recommendation issues must have required labels for metrics and reporting

- Trigger: Required label is missing from issue
- Action: Add `missing-label` label and tag assignee for action
- Exceptions: Issues in backlog are ignored

<details>
  <summary>Example Policy</summary>

  ```yaml
    - name: Alert when an issue is missing required labels
      conditions:
        issue_type: issue
        forbidden_labels:
            - Missing_Labels
            - bot-ignore
        ruby: |
            [" list labels"].any? { |rl| !resource[:labels].any? { |l| l.start_with?(rl) } }
        state: opened
        actions:
          redact_confidential_resources: false
          comment: |
            {{author}} this issue does not have an appropriate project work labels.

            Please label it accordingly based on the Labeling Guide). The following labels are missing:
            #{ [" list labels"].map{ |rl| "- #{ rl } #{ resource[:labels].any?{ |l| l.start_with?(rl) } ? ':white_check_mark:' : ':x:' }"}.join("\n") }

            Once you add the missing labels, please remove the `Missing_Labels` label. If you are not a member of SecCompliance, please kindly ignore this message.
          labels:
            - Missing_Labels
  ```

</details>

### Remediation and Closure

Most teams perform testing after a control is deployed. Leverage this documentation if possible and ensure completeness and accuracy of remediation evidence.

## References

### Support Channels

Please reach out to `#security-help` in slack, or tag the team managing the issue in the respective issue.

### Internal Documentation

- [Unified Security Risk Management Epic](https://gitlab.com/groups/gitlab-com/gl-security/security-assurance/-/epics/153)
- [Security Risk Sources](https://internal.gitlab.com/handbook/security/#security-risk-sources)
- [GitLab Issue Triage Guidelines](/handbook/product-development/how-we-work/issue-triage/)
- [StORM Program Procedures](/handbook/security/security-assurance/security-risk/storm-program/)
- [Observation Management Procedure](/handbook/security/security-assurance/observation-management-procedure/)
- [Vulnerability Resolution SLAs](/handbook/security/product-security/vulnerability-management/sla/)
- [GitLab Security Handbook](/handbook/security/)
