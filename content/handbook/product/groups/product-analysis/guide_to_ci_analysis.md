---
title: "Guide to CI Analysis"
description: "A quick start guide for doing product data analysis for the CI product group"
---

## What Data is Available? 

### GitLab.com

* We have namespace-level, project-level, and user-level data for most commonly used CI features in the product. This includes data on builds, pipelines, and runners. These tables below are the most commonly used tables for CI activity on GitLab.com: 

| Table Name | Description | Key Fields |
| :---- | :---- | :---- |
| [mart\_ci\_runner\_activity](https://dbt.gitlabdata.com/#!/model/model.gitlab_snowflake.mart_ci_runner_activity) | A mart table that connects dim\_ci\_build\_id to other relevant identifiers for CI activity such as project, namespace, pipelines, and runners. This table is the most commonly used for CI feature analysis. | <ul><li>dim\_ci\_build\_id</li> <li>dim\_ci\_pipeline\_id</li> <li>dim\_ci\_runner\_id</li> <li>dim\_project\_id</li><li>dim\_namespace\_id</li><li>is\_dag\_pipeline</li> <li>ci\_pipeline\_source <li>scheduling\_type</li> </ul> |
| [fct\_ci\_runner\_activity](https://dbt.gitlabdata.com/#!/model/model.gitlab_snowflake.fct_ci_runner_activity) | A fact table containing quantitative data on build lengths (ci\_build\_duration\_in\_s) along with unique identifiers for CI activity.  | <ul><li>dim\_ci\_build\_id</li><li>dim\_ci\_pipeline\_id</li><li>dim\_ci\_runner\_id</li><li>dim\_user\_id <li>dim\_project\_id</li> <li>dim\_namespace\_id</li><li>ci\_build\_duration\_in\_s</li> |
| [dim\_ci\_runner](https://dbt.gitlabdata.com/#!/model/model.gitlab_snowflake.dim_ci_runner) | A dimension table that contains all data related to CI runners. | <ul><li>dim\_ci\_runner\_id</li> <li>ci\_runner\_description</li> <li>ci\_runner\_type</li> <li>ci\_runner\_manager</li> <li>ci\_runner\_machine\_type</li> <li>executor\_type</li> |
| [dim\_ci\_pipeline](https://dbt.gitlabdata.com/#!/model/model.gitlab_snowflake.dim_ci_pipeline) | A dimension table that contains all data related to CI pipelines. | <ul><li>dim\_ci\_pipeline\_id</li> <li>dim\_user\_id</li>  <li>ci\_pipeline\_duration\_in\_s</li> <li>ci\_pipeline\_source</li> <li>failure\_reason</li> |
| [wk\_gitlab\_dotcom\_monthly\_ci\_minutes](https://dbt.gitlabdata.com/#!/model/model.gitlab_snowflake.wk_gitlab_dotcom_monthly_ci_compute_minutes) | A workspace model that contains quantitative data on job minutes as well as identifiable information on runners, pipelines, namespaces, and projects | <ul><li>ultimate\_parent\_namespace\_id</li>  <li>dim\_project\_id <li>dim\_user\_id</li>  <li>ci\_runner\_machine\_type</li>  <li>executor\_type</li>  <li>count\_of\_pipelines</li>  <li>ci\_build\_minutes <li>compute\_minutes\_with\_cost\_factor</li> |

* For more information on what each field means, please refer to the [CI Runner Activity](https://internal.gitlab.com/handbook/enterprise-data/data-governance/data-catalog/ci-runner-activity/) handbook page.

### Self-Managed & Dedicated 

* For Self-Managed and Dedicated, we collect data via [Service Ping](https://docs.gitlab.com/development/internal_analytics/service_ping/), which aggregates data per month per installation. Due to the nature of this aggregation, we do not have more granular data (user, project) outside of what was implemented.  
  * There is some event-level data that is available (starting in 18.0), but metrics must be implemented via Internal Event Tracking to get event-level tracking.   
* You can use the [Metrics Dictionary](https://metrics.gitlab.com/?status=active) to sort by feature group or search a specific metric by name to see if a metric is already implemented.

Examples of Service Ping metrics:

| Metrics Path | Definition |
| :---- | :---- |
| [usage\_activity\_by\_stage.verify.ci\_pipelines](https://metrics.gitlab.com/keys/service-ping/?q=usage_activity_by_stage.verify.ci_pipelines) | Distinct users triggering pipelines  |
| [counts.count\_total\_create\_ci\_internal\_pipeline\_with\_schedule\_monthly](https://metrics.gitlab.com/keys/service-ping/?q=counts.count_total_create_ci_internal_pipeline_with_schedule_monthly) | Monthly count of internal pipelines created through a schedule |
| [redis\_hll\_counters.count\_distinct\_user\_id\_from\_use\_run\_keyword\_in\_cicd\_yaml\_monthly](https://metrics.gitlab.com/keys/service-ping/?q=redis_hll_counters.count_distinct_user_id_from_use_run_keyword_in_cicd_yaml_monthly) | Count of unique users using run keyword in CICD yaml |

## What Questions Can We Answer with Data? 

With these data points, we can look at CI activity across various dimensions. Here are examples of questions that we can answer using data: 

* How many job minutes are being used on Hosted Runners?   
* How many pipelines are being run by a specific user?   
* How many job minutes are being used by a hosted runner machine type?   
* How many runners are currently active on GitLab.com?   
* How many builds has a certain pipeline run?   
* What is the average number of builds for specific plan types? 

Note: Service Ping has limitations to granularity due to the aggregate nature of these metrics. Any metric implemented via the Internal Event Tracking System is more likely to have additional granularity. 

## What Dashboards are Available?

[PD: Service Ping Exploration Dashboard](https://10az.online.tableau.com/#/site/gitlab/workbooks/2259557/views)

* Self-service access to Service Ping metric values and trends, filterable by group, time frame, and metrics path. This dashboard is not intended for reporting metrics, but rather for metric value exploration and validation.  
* You can use this dashboard to validate if a Service Ping metric that has been implemented is currently coming through to databases for reporting. 

[PD: Snowplow Exploration Last 30 Days](https://10az.online.tableau.com/#/site/gitlab/views/SnowplowEventExplorationLast30Days/SnowplowEventExplorationLast30D) 

* Overview of Snowplow events from the last 30 days. Please note that the dashboard might take several minutes to load due to high data volumes.  
* You can use this dashboard to validate if events implemented via the Internal Event Tracking system are coming through to databases for reporting.

[PD: Centralized Product Usage Metrics Dashboard](https://10az.online.tableau.com/#/site/gitlab/workbooks/2069845/views)

* This dashboard provides all-in-one reporting for Product PIs and xMAUs  
* You can use this dashboard to see the monthly values of metrics that have been implemented in Service Ping \- be sure to toggle the Select Metric Level to PI to ensure that you can select a specific metric you’re looking for. 

[Verify Performance Indicator Dashboard](https://10az.online.tableau.com/#/site/gitlab/workbooks/3212640/views)

* A dashboard that monitor and report on trends within Verify feature usage  
* You can use this dashboard to look at the most common KPIs for Verify by different dimensions such as plan title and dimensions related to CI features like runners and pipelines (executor type, pipeline source, etc).

[Package Performance Indicator Dashboard](https://10az.online.tableau.com/#/site/gitlab/workbooks/2284774/views)

* A dashboard that monitor and report on trends within Package feature usage   
* You can use this dashboard to look at the most common KPIs for Package by Package Type. 

[Deploy Performance Indicator Dashboard](https://10az.online.tableau.com/#/site/gitlab/workbooks/2280622/views)

* A dashboard that monitor and report on trends within Deploy feature usage   
* You can use this dashboard to look at the most common KPIs for Deploy by specific events.

[Job Minutes Reporting](https://10az.online.tableau.com/#/site/gitlab/views/JobMinutesReporting/JobMinutesExecutiveSummary)

* This dashboard contains data for Job Minutes for Service Ping and for Hosted Runners on [GitLab.com](http://GitLab.com).  
* You can use this dashboard to look at job minutes usage across product entities and hosted runner machine types. 

[CI Section ARR Attribution](https://10az.online.tableau.com/#/site/gitlab/workbooks/3209499/views)

* This dashboard contains the ARR Attribution for main features within the CI section.  
* You can use this dashboard to see what percentage of paid seats are utilizing certain product groups based on a specific usage metric.   
* SAFE access is required to view this dashboard.

## Can’t Find the Data You’re Looking For?

If there is an analysis or dashboard that you are looking to do that isn’t listed above, please feel free to reach out to [the Product Data Insights team](https://gitlab.com/gitlab-data/product-analytics/-/issues). 
