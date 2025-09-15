---
title: "Data Team Incident Management"
description: "Incident Management covers incident definitions, creation, resolution and communication procedures. The goal is to establish a structured process for rapidly detecting, responding to, and resolving unplanned disruptions to business operations in order to minimize impact and restore normal service as quickly as possible. content around managing, securing, and governing the Enterprise Data Platform and related activities."
---

## Why Incident Management Matters

* Consistency and Reliability in Data Operations - As the GitLab Data team manages critical analytics infrastructure and data pipelines that support business decision-making across the organization, having standardized incident management processes ensures consistent response times and resolution quality. Without clear guidelines, incidents may be handled differently by various team members, leading to inconsistent outcomes and potentially prolonged downtime that impacts data availability for stakeholders.
* Improved Response Times and Accountability - Standardized incident management creates clear escalation paths, defined roles and responsibilities, and established communication protocols. This structure eliminates confusion during high-pressure situations, ensuring that the right people are notified quickly and that response efforts are coordinated effectively. When everyone knows their role and the expected procedures, incidents can be resolved faster with less organizational friction.
* Knowledge Preservation and Continuous Improvement - Formal incident management processes include documentation requirements that capture what went wrong, how it was resolved, and what can be improved. This creates an institutional knowledge base that helps prevent similar incidents in the future and enables new team members to learn from past experiences. The structured approach also facilitates post-incident reviews that drive systematic improvements to data infrastructure and processes.
* Stakeholder Communication and Trust - Clear incident management standards ensure that affected stakeholders receive timely, accurate updates about data availability issues. This transparency builds trust with business users who depend on data for their operations and helps manage expectations during outages. Consistent communication also demonstrates the Data team's professionalism and commitment to service reliability.
* Compliance and Risk Management - For a data team handling sensitive business information, having documented incident response procedures helps meet compliance requirements and reduces organizational risk. Standardized processes ensure that security considerations are consistently addressed during incidents and that appropriate stakeholders are notified when data integrity or confidentiality may be compromised.

## Incident Definition, Severity and Creation

### For Data Team

According to [Incident Management](https://handbook.gitlab.com/handbook/engineering/infrastructure/incident-management/) from Engineering: Incidents are anomalous conditions that result in—or may lead to—service degradation or outages, requiring immediate human intervention to prevent disruptions or restore operational status.

For data systems, service degradation or outages manifest as:

* Data unavailability or inaccessibility
* Data inaccuracy or corruption
* Data freshness violations (stale/outdated data)
* Unauthorized data exposure or leakage

Based on the above, the following events typically qualify as incidents:

* Pipeline failures: DBT model failures causing downstream impacts, ETL job failures
* Data quality issues: DBT test failures, data validation errors, freshness threshold breaches
* Infrastructure outages: Snowflake, Tableau, or other critical platform unavailability
* Source system failures: External data feeds stopped or corrupted
* Access issues: Users unable to reach essential data or systems

Not all technical failures constitute incidents. The key criteria is whether there is immediate impact on business operations or data consumers and immediate action is needed to resolve the incident.