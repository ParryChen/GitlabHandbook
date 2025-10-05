---
title: "Intake Process"
description: "Defines the intake and prioritization funnel for Database Operations requests."
---

## Funnel

### **Gate 1 – Intake of the different types of toil**

- **External / Interrupt Toil**
  - Any non-urgent request requiring more than **1 hour** of a DBRE’s time must have an RFH issue created using the standard [template](https://gitlab.com/gitlab-com/request-for-help/-/issues/new?description_template=SupportRequestTemplate-DatabaseOperations).
  - Requests missing context, scope, or the right counterparts (e.g., Support Engineering for customer escalations) will be returned for clarification.
  - Most external requests are expected to be small and resolved quickly.  
  - **Exemptions:**
    - S1/S2 incidents via Incident.io
    - Work that, if neglected, could escalate into an S1/S2 (e.g., corrective actions). DBREs may use discretion to determine priority in these cases.

- **Internal / Embedded Toil**
  - Toil within our operational processes and workflows will be addressed through **mid- to long-term projects** under the *Toil Reduction* theme.
  - The goal is to shift how we work and sustain continuous toil reduction efforts across multiple quarters.
  - This type of toil typically involves larger projects that take at least one quarter to complete.  

### **Gate 2 – Validation**

- DBO EM or DBRE on-shift will verify, upon and in the order received, the request is within DBRE scope, feasible, and complete. We endeavor to reply back ASAP but due to staffing levels, could take up to one business day to reply. For good measure, if your RFH issue is urgent, please also reach out at #g_database_operations Slack channel.
- Invalid or misrouted requests are redirected or closed.

### **Gate 3 – Scoring**

- **Priority (High / Medium / Low)** determined by:
  - **Impact** on reliability/performance
  - **Urgency** / time sensitivity
  - **Risk** of deferring

- **Effort (High / Medium / Low)** determined by:
  - Estimated engineering size
  - Resource availability
  - Conflicting priorities

- The DBO EM or DBRE on-shift will initially assign a Priority / Effort using the criteria below.  Team will validate initial assignment in weekly team sync meetings. Reqeusts will be prioritized using a 2x2 Eisenhower matrix.  It is the responsibility of the DBO EM to ensure all requests are funneled through this prioritization process and that external requesters are kept informed of the progress of their request.

- **Quadrant 1: High Priority + Low Effort**
  - Quick Wins — do these first (high impact, fast to complete).

- **Quadrant 2: High Priority + High Effort**
  - Major Projects — plan and allocate resources.

- **Quadrant 3: Low Priority + Low Effort**
  - Fill-Ins — do only if time allows.

- **Quadrant 4: Low Priority + High Effort**
  - Avoid / Defer — likely not worth the investment.

### **Gate 4 – Approval**

- DBO team reviews scores, validates alignment with quarterly goals, and approves or defers.

### **Gate 5 - Assignmenting**

- DBO EM identifies a DRI for the Issue on a weekly basis.

### **Gate 5 – Scheduling**

- Approved items receive a start date and milestone.
- **High-priority, low-effort “Quick Wins”** are prioritized first.
- Deferred work will be labeled `workflow-infra::backlog` for quarterly planning.

---

## Drop-out Criteria

Requests remaining in *Validation* or *Scoring* for more than **2 weeks** will be **closed with feedback** by the DBO EM to the requester.

Items deferred for future consideration will be labeled `~"workflow-infra::Backlog"` and **revisited during quarterly planning.**

---

## Guiding Principles

- **S1/S2 incidents** bypass the funnel — respond immediately.  All other work is **evaluated, scored, and scheduled** based on a 2x2 Eisenhower Matrix of Priority / Effort
- The team’s limited capacity is used for **reliability engineering**, not reactive consulting or ad-hoc requests.
- Work selection is **data-driven** and **impact-oriented**.
- Focus on **reducing toil** and **improving reliability**.
- Maintain transparency via labels and issue boards.
