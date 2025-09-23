---
title: "Data Team Incident Management"
description: "Incident Management covers incident definitions, creation, resolution and communication procedures. The goal is to establish a structured process for rapidly detecting, responding to, and resolving unplanned disruptions to business operations in order to minimize impact and restore normal service as quickly as possible. content around managing, securing, and governing the Enterprise Data Platform and related activities."
---

## Why Incident Management Matters

* **Consistency and Reliability in Data Operations** - As the GitLab Data team manages critical analytics infrastructure and data pipelines that support business decision-making across the organization, having standardized incident management processes ensures consistent response times and resolution quality. Without clear guidelines, incidents may be handled differently by various team members, leading to inconsistent outcomes and potentially prolonged downtime that impacts data availability for stakeholders.
* **Improved Response Times and Accountability** - Standardized incident management creates clear escalation paths, defined roles and responsibilities, and established communication protocols. This structure eliminates confusion during high-pressure situations, ensuring that the right people are notified quickly and that response efforts are coordinated effectively. When everyone knows their role and the expected procedures, incidents can be resolved faster with less organizational friction.
* **Knowledge Preservation and Continuous Improvement** - Formal incident management processes include documentation requirements that capture what went wrong, how it was resolved, and what can be improved. This creates an institutional knowledge base that helps prevent similar incidents in the future and enables new team members to learn from past experiences. The structured approach also facilitates post-incident reviews that drive systematic improvements to data infrastructure and processes.
* **Stakeholder Communication and Trust** - Clear incident management standards ensure that affected stakeholders receive timely, accurate updates about data availability issues. This transparency builds trust with business users who depend on data for their operations and helps manage expectations during outages. Consistent communication also demonstrates the Data team's professionalism and commitment to service reliability.
* **Compliance and Risk Management** - For a data team handling sensitive business information, having documented incident response procedures helps meet compliance requirements and reduces organizational risk. Standardized processes ensure that security considerations are consistently addressed during incidents and that appropriate stakeholders are notified when data integrity or confidentiality may be compromised.

## Outcome of Incident Management Mechanism

Faster Problem Resolution

* **Reduced downtime** for critical data pipelines, ETL/ELT processes, and analytics dashboards
* **Clear escalation paths** when data quality issues, pipeline failures, or performance degradation occur
* **Documented troubleshooting procedures** for common issues like failed data loads, schema changes, or API rate limits

Better Data Quality & Reliability

* **Proactive monitoring** catches data anomalies, missing data, or drift before downstream users are affected
* **Root cause analysis** helps identify systemic issues in data infrastructure (e.g., recurring transformation failures, source system instabilities)
* **Service level objectives (SLOs)** for data freshness, completeness, and accuracy become measurable and enforceable

Improved Collaboration

* **Clear ownership** of data assets and pipelines - knowing exactly who to contact when specific data sources or models break
* **Cross-functional** coordination between data teams and stakeholders during outages (e.g., notifying analysts when marts are unavailable)
* **Shared knowledge base** of past incidents helps new team members understand common failure patterns

## I. Incident Definition, Severity and Creation

### 1. Incident Definition

An incident is any anomalous condition that results in—or may lead to—service degradation, data quality issues, or system outages that require immediate human intervention to prevent disruptions or restore operational status.

Incidents may manifest through:

* **Availability Issues**: Data, dashboards, or analytics tools becoming inaccessible or unavailable to users
* **Quality Degradation**: Data inaccuracy, corruption, validation failures, or unexpected schema changes
* **Timeliness Violations**: Data not refreshing within expected timeframes, stale metrics, or delayed reporting
* **Processing Failures**: Pipeline breakages, ETL/ELT job failures, model errors, or instrumentation logic failures that impact downstream processes
* **Security Concerns**: Unauthorized data exposure, access control breaches, or data leakage
* **Collection Disruptions**: Interruption to event tracking, data capture mechanisms, or source system failures

**Incident Criteria** - not all issues qualify as incidents. An incident must meet one or more of these criteria:

* Whether there is immediate impact on downstream models or dependencies, business operations or data consumers
* Whether there is an SLO breach
* Whether there is immediate action required
* Whether there is potential for permanent data loss or corruption if not addressed immediately

#### For Data Team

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

Not all technical failures constitute incidents. The key criteria is: 1. whether there is immediate impact on downstream models, business operations or data consumers; 2. whether there is an SLO breach per SLOs standards defined [here](/handbook/enterprise-data/platform/#data-sources); 3. whether immediate action is needed to resolve the incident.

#### For Analytics Instrumentation Team

An incident is any deviation from standard processes that significantly disrupts metric reporting and requires immediate action to resolve. The following situations warrant incident creation:

* **Monte Carlo Alerts**: Any SEV-1 alert posted to #g_analytics_instrumentation_alerts that is not already associated with an existing incident
* **Event Collection Disruptions**: Any interruption to data collection on the main Snowplow event collection infrastructure
* **Data Loss or Delays**: Any suspected loss or delay of analytics data that affects metrics with a `performance_indicator_type` and originates within the Analytics Instrumentation domain.
* **Schema compatibility issues**: Upstream schema changes that break downstream processes and datasets
* **Instrumentation logic failures**: Errors in data capture logic resulting in data loss, such as: data not updating within expected timeframes, sudden drops in record counts, unexpected duplicate records

### 2. Incident Severity

Incident severity is determined by evaluating three key dimensions: 

* Business disruption and impact
* Data criticality and impact
* Downstream dependencies

When in doubt between two severity levels, choose the higher one initially. Severity can be downgraded or re-classified as more information becomes available and understanding improves.

#### For Data Team

Below is a comprehensive severity decision matrix for our data team, based on [Data Source Tier](/handbook/enterprise-data/platform/#data-sources), business impact and if downstream jobs are impacted.

| Severity Level | Data Source Tier | Business Impact | Downstream Jobs Impacted |
| :-- | :-- | :-- | :-- |
| Sev1 | Tier 1 | any | any |
| Sev2 | Tier 2 | department operations blocked | any |
| Sev2 | Tier 2 | Individual workflows affected | yes |
| Sev3 | Tier 2 | Individual workflows affected | no |
| Sev3 | Tier 3 | department operations blocked | any |
| Sev3 | Tier 3 | Individual workflows affected | yes |
| Sev4 | Tier 3 | Individual workflows affected | no |

#### For Analytics Instrumentation Team

We decide on the severity level from business impact, availability and security perspectives.

* Sev1: Customer-facing teams blocked, critical decisions can't be made, or data breach/exposure, or impending loss of data for many metrics or moderate to severe loss in business critical metrics that have a performance_indicator_type value.
* Sev2: Significant workflow disruption with workarounds, or potential security vulnerability/compliance issues
* Sev3: Inconvenience but work continues, or internal-only data inappropriately accessed
* Sev4: Nice-to-have missing with no real impact.

### 3. Incident Creation

Once you decide to create an incident, you can follow the following steps:

1. Use the incident template in the appropriate project folder
2. Document all essential information
3. Add `incident` and `sev` labels
4. Assign to the right DRI and tag relevant team members
5. Communicate via Slack

Incident VS Issue: Use `/type incident` to convert issues to incidents when escalation is needed.

#### For Data Team

When determining whether to log an incident or escalate an issue to incident status, consider the following factors and use your best judgement:

* whether there is immediate impact on downstream models, business operations or data consumers; 
* whether there is an SLO breach per SLOs standards defined [here](/handbook/enterprise-data/platform/#data-sources); 
* whether immediate action is needed to resolve the incident.

The following common scenarios provide you practical examples to guide your decision-making:

Scenario 1:

* dbt model/test failures
* Snowflake failures
* permission related failures

When the above failures happen, create an incident using the “Incident Report” template (optionally) directly in the Data Team Project. You should detail the relevant information with appropriate timestamps, and appropriate `Sev` label, tag and assign people on the Data Team and any other teams that need to be informed

Scenario 2:

For pipeline failure or airflow DAG failures from the [Data-Server Rebuild Ansible project](https://gitlab.com/gitlab-com/gl-infra/data-server-rebuild-ansible), after re-trigger the failed pipeline and rebuild the database:

* If the database does come up and there is no SLO breach, log all your steps in an Issue and close accordingly.
* If the database does not come back up, then create an incident following this [runbook instructions](https://gitlab.com/gitlab-data/runbooks/-/blob/main/Gitlab_dotcom/Gitlab_DB_recreation_failure.md?ref_type=heads#step-3)

All Data Team Incidents can be reviewed in [Incident Overview page](https://gitlab.com/gitlab-data/analytics/-/incidents) within the main project.

**Tooling**:

Depending on the types of incidents:

* If you have to collaborate with SREs on-call (i.e. in case of Postgres pipeline issues), then use [incident.io](https://incident.io/) to log and track incidents. However, there should always be a corresponding Incident within GitLab in our Analytics project (created by data team members).
* For all other types of incidents, create a brand new issue or incident on GitLab [here](https://gitlab.com/gitlab-data/analytics/-/issues/new?type=ISSUE) with `incident` label. You can use `/type incident` to convert the issue to incident.

#### For Analytics Instrumentation Team

* Create an incident and fill all necessary information using the [Analytics Instrumentation Incident Template](https://gitlab.com/gitlab-org/gitlab/-/issues/new?issuable_template=Analytics%20Instrumentation%20Incident).
* Add appropriate `Sev` label 
* Add `incident` label
* Assign the Incident to [Analytics Instrumentation Group PM and EM](/handbook/engineering/data-engineering/analytics/analytics-instrumentation/#team-members).
* Post in the #g_analyze_analytics_instrumentation slack channel and tag Analytics Instrumentation Group PM and EM.
* Notify these slack channels #analytics-section, #data-rd-analytics, #data with link to the incident.
* Depending on your own experience either take on the role of resolution DRI, or actively tag EM and engineers in slack to find DRI for incident.

Note: For cases when there is minimal impact on data and manual steps or correction is needed, please raise a bug rather than an incident.
