---
title: "Business Continuity Plan"
controlled_document: true
---

## Purpose

Business Continuity Plan is the process involved in creating a system of prevention and recovery from potential threats to GitLab. The plan ensures that personnel and assets are protected and are able to function quickly in the event of a disaster.

## Scope

GitLab, by its remote-only nature, is not easily affected by typical causes of business disruption, such as local failures of equipment, power supplies, telecommunications, social unrest, terrorist attacks, fire, or natural disasters. System data from the [Business Impact Analysis](/handbook/security/security-assurance/security-risk/storm-program/business-impact-analysis/) may be leveraged as part of business continuity planning and testing. 

## Roles & Responsibilities

| Role | Responsibility |
|-----------|-----------|
| GitLab Team Members | Responsible for following the requirements in this procedure |
| Security Risk Engineer | Responsible for conducting periodic Business Impact Analysis and applying Critical System Tiers to Tech Stack Systems |
| Security Risk Senior Engineer | Responsible for integrating bcp considerations into the IRP tabletop exercise. | 
| Security Risk Manager | Responsible for reviewing and operationalizing procedures BCP procedures. Serves as back up for Senior Engineer if necessary. | 

## Procedure

### BCP for Remote Workers

In case of an all-remote company like GitLab, it is sufficient to have simple contingency plans in the form of service-level agreements with companies that host our data and services. The advantage of an all-remote workforce like GitLab is that if there are clusters of people or systems that are unavailable, the rest of the company will continue to operate normally. By nature of GitLab’s structure as a fully remote company, the Incident Response Process encompasses the bulk of our Business Continuity Plan. More information regarding Incident Response and its relationship with Business Continuity can be found [here](https://handbook.gitlab.com/handbook/business-technology/entapps-documentation/policies/gitlab-business-continuity-plan/).

### What triggers the Business Continuity Plan

For a business continuity plan to be effective, it needs to be triggered as soon as possible; too early or late can reduce its efficacy. Key decision points to consider when a BCP has to be triggered or invoked are given below:

- When an incident turns into an event like a disaster, breach, or something which classifies as a [Severity 1](/handbook/security/engaging-with-security/#severity-and-priority-labels-on-security-issues)
- When the estimated time of resolution for a potential breach is greater than the normal estimated time for regular [security incidents](/handbook/security/security-operations/sirt/sec-incident-response/)
- When the recovery of an incident is uncertain, a decision must be made to invoke the business continuity plan if the disruption cannot be resolved within the specified [incident recovery timelines](/handbook/security/security-operations/sirt/sec-incident-response/)
- When resolution of an incident with critical customers, depending on their service-level agreements is delayed, then the BC plan must be triggered

### Escalations

Procedures can be found [here](/handbook/security/security-operations/sirt/sec-incident-response/#internal-engagement--escalation-for-high-severity-incidents) in the event that an incident needs to be escalated within GitLab. SIRT maintains an [on-call schedule](https://handbook.gitlab.com/handbook/security/security-operations/sirt/engaging-security-on-call/) to ensure ongoing coverage and cross-training for incident response procedures.

### Vendor communication and service restoration plan

A plan cannot be successful without restoring customer confidence. As a final step, ensure that there is a detailed vendor communication plan as part of the Business continuity preparation plan. This plan will check for all the systems and services to ensure normal operations have resumed as intended once the damage is repaired in the area. Also, include the section to check with the main service providers on restoration and access. Alternate suppliers and service providers should be identified for critical services where possible.

### Root Cause Analysis

Any time the business continuity plan is activated, a root cause analysis should be performed to identify lessons-learned. The root cause analysis should review the trigger of the event and recommend remediations that prevent future occurrences of the issue. Additionally, if opportunities for improvements in the response to the specific business continuity scenario are identified, the business continuity plan and applicable procedures should be updated to reflect those lessons learned.

### External Communications

External communications should be issued once the scope and impact of the incident have been determined. Procedues can be found [here](/handbook/security/security-operations/sirt/security-incident-communication-plan/#communicating-externally).

## Business Continuity Test

After formalizing the business continuity plan, or BCP,  the next important step is to test the plan. Testing verifies the effectiveness of the plan, trains plan participants on what to do in a real scenario, and identifies areas where the plan needs to be strengthened. A test of the plan must be conducted at least annually, and should have clearly defined test objectives and success criteria prior to the test.

Note that by nature of GitLab’s operating structure as a fully remote company, the Incident Response Process encompasses the bulk of our Business Continuity Plan. The scope of  Incident Response testing may be expanded to include other parties that could be impacted by the incident and serves as our BCP testing activity.
### Testing the plan

Testing can present a lot of challenges and requires time and resource investment. With that in mind, it may make more sense to conduct a tabletop test at a conference room rather than involving the entire organization in a full-blown drill. An initial "dry run" of the plan can be performed by conducting a structured walk-through test of the approved BC plan. The initial testing is done in sections and after normal business hours to minimize disruptions. Subsequent tests can occur during normal business hours. An actual test-run can be performed eventually. The various types of tests that can be conducted include checklist tests, simulation tests, parallel tests, and full interruption tests. 

### Requirements and Considerations

The below criteria must be met when performing the BCP test:

- Tests should include an assessment of financial, operational and reputational impacts of disruptions.
- Testing should include engagement of key vendors, suppliers, and partners when necessary. 
- Metrics should be in place to gauge effectiveness of the plan and identify weaknesses.
- Test results must be formally documented, including gaps and weaknesses identified during testing.
- Plans should be developed to address any gaps and weaknesses, with the plan updated to document any changes.

### Business Continuity Plan Testing Scenarios

There are several types of tests, such as a plan review, a tabletop test, or a simulation test, which was detailed in the previous section.
Some testing scenarios that can be performed, are given below:

1. Data Loss/Breach

    - One of the most prevalent workplace disasters today. Cause of data loss or breach could be due to any of the following:
        - Ransomware and cyberattacks
        - Unintentionally erased files or folders
        - Server/drive crash
        - Datacenter outage
    - Data is mission-critical and losing it can have many serious consequences, such as significantly impacting sales and logistics applications.
    - The goal is to regain access to that data as soon as possible. Restoring backup is the solution. However, who's responsible for that? What's the communication plan in this case? What are the priorities? Who needs to be contacted right away? Are there any vendors involved? These and many other questions will be answered during this test.

1. Data Recovery Testing

    - This testing scenario, is used to make sure that the backup and recovery  systems work as intended. To prove that, run a test that involves losing a bulk of data, and then try to recover it.
    - Some of the elements to be evaluated include the RTO, and whether the team met its objectives.
    - Also make note of, if there were any damage to the files during recovery? Was the backup stored in the cloud, recovered successfully and on time.

1. Emergency Communication

    - Being able to communicate during a disaster or an emergency is crucial. Yet, the most disruptive events can leave with no traditional means of staying in contact.
    - For these scenarios, the BC plan needs to outline the actions to be taken. An alternate mode of communication should be tested for its reliability and efficiency, for a company like GitLab which has team members all around the globe.
    - Regular updates to all GitLab team members contact information, so that all of them can receive timely notifications thus streamlining the disaster scenario process.

This plan is reviewed and updated annually and after significant organizational changes.

## Emergency Contacts

Please see the handbook pages linked below for guidance on engaging key teams.

People Ops: https://handbook.gitlab.com/handbook/people-group/people-ops-tech-analytics/
Finance: https://handbook.gitlab.com/handbook/finance/
Infrastructure: https://handbook.gitlab.com/handbook/engineering/infrastructure/
Legal & Corporate Affairs: https://handbook.gitlab.com/handbook/legal/
Security Risk: https://handbook.gitlab.com/handbook/security/security-assurance/security-risk/
SIRT: https://handbook.gitlab.com/handbook/security/security-operations/sirt/

## Exceptions

Exceptions to this procedure will be tracked as per the [Information Security Policy Exception Management Process](/handbook/security/controlled-document-procedure/#exceptions).

## References

- [Business Impact Analysis](/handbook/security/security-assurance/security-risk/storm-program/business-impact-analysis/)
- [Disaster Recovery Plan (DRP)](https://gitlab.com/gitlab-com/gl-infra/readiness/-/blob/master/library/disaster-recovery/index.md)
