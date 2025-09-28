---
title: "Intake Process"
description: "Defines the intake and prioritization funnel for Database Operations requests."
---

## Funnel

### **Gate 1 – Intake**

* All non-S1/S2 requests must have an RFH issue created using the standard [template](https://gitlab.com/gitlab-com/request-for-help/-/issues/new?description_template=SupportRequestTemplate-DatabaseOperations).
* Issues missing context or scope are returned for clarification.

### **Gate 2 – Validation**

* Triage DRI verifies the request is within DBRE scope, feasible, and complete.
* Invalid or misrouted requests are redirected or closed.

### **Gate 3 – Scoring**

* **Priority (High / Medium / Low)** determined by:
  * **Impact** on reliability/performance
  * **Urgency** / time sensitivity
  * **Risk** of deferring
* **Effort (High / Medium / Low)** determined by:
  * Estimated engineering size
  * Resource availability
  * Conflicting priorities

### **Gate 4 – Approval**

* DBO team reviews scores, validates alignment with quarterly goals, and approves or defers.

### **Gate 5 – Scheduling**

* Approved items receive a start date and milestone.
* **High-priority, low-effort “Quick Wins”** are prioritized first.
* Deferred work is labeled `status::backlog` for quarterly planning.

---

## Exit Criteria

Requests remaining in *Validation* or *Scoring* for more than **2 weeks** will be **closed with feedback** to the requester.

Items deferred for future consideration should be labeled `~"workflow-infra::Backlog"` and **revisited during quarterly planning.**

---

## Guiding Principles

* **S1/S2 incidents** bypass the funnel — respond immediately.  All other work is **evaluated, scored, and scheduled** based on impact, urgency, and alignment.
* The team’s limited capacity is used for **reliability engineering**, not reactive consulting or ad-hoc requests.
* Work selection is **data-driven** and **impact-oriented**.
* Focus on **reducing toil** and **improving reliability**.
* Maintain transparency via labels and issue boards.
