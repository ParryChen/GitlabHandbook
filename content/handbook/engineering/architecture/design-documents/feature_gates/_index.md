---
title: "Feature Gates - A unified solution for feature release control"
status: proposed
creation-date: "2025-06-25"
authors: [ "@splattael", "@nao.hashizume", "@mgamea" ]
coaches: [ "@rymai" ]
dris: []
owning-stage: "~group::developer tooling"
participating-stages: []
toc_hide: true
---

{{< engineering/design-document-header >}}

## Executive Summary

Feature Gates propose a unified system to manage feature releases across all GitLab environments: GitLab.com, Dedicated, and self-managed instances. This standardizes the existing fragmented feature flag ecosystem, bringing consistent lifecycle governance, observability, and rollout control.

Unlike fine-grained feature flags, this system introduces coarse-grained feature gates (mapped per product feature), backed by mandatory lifecycle enforcement, auditability, and automated workflows. The solution addresses critical limitations including a lack of kill switches for stable features, inconsistent rollout patterns, and accumulated technical debt from 700+ legacy flags.

## Context

### Scope

This document outlines the conceptual design, objectives, and comparative analysis for a unified feature gates system tailored for GitLab.

### Non-Scope

Implementation details, deployment architecture, and SDK APIs will be addressed in follow-up technical documents.

## Problem Statement

GitLab currently operates across a variety of environments (e.g., GPRD, GSTG, CNY variants, OPS, Dedicated instances), with over 700 feature flags in use. The current fragmented flag strategy creates pain points in lifecycle management, observability, and operational coordination.

Key issues include:

- Rollouts coordinated manually via ChatOps.
- Lack of centralized flag status tracking.
- Disparate ownership and visibility across projects.
- Slowed down disaster recovery.

## Objectives

- **Ensure environment-specific control and isolation** of feature releases, supporting the unique operational needs of GitLab SaaS, Dedicated, and Self-managed platforms.

- **Enable progressive, data-driven rollouts** through built-in strategies like percentage-based gating, staged enablement, and environment-specific configurations.

- **Improve incident response and resiliency** by allowing features to be instantly disabled (kill switch) without triggering redeployments or rollbacks.

- **Accelerate delivery velocity** by empowering teams to integrate incomplete or experimental code safely behind gates, promoting trunk-based development and reducing merge conflicts.

- **Enhance development and release governance** by providing a clear audit trail, ownership structure, and lifecycle automation from gate creation to cleanup.

- **Elevate observability and product insight** by integrating gate state into metrics, logs, and alerts, enabling correlation between feature exposure and system behavior.


## Status Quo

There are two solutions for feature flag management in GitLab:

- Feature Flags feature in GitLab application
- Feature Flags used in GitLab development

### Scope
| Area           | GitLab Application (Product Feature)                                   | GitLab Platform Development (Internal Use)                                  |
| -------------- | ---------------------------------------------------------------------- | --------------------------------------------------------------------------- |
| **Audience**   | GitLab end-users (DevOps teams)                                        | GitLab engineers and contributors                                           |
| **Purpose**    | Enable teams to roll out features gradually, A/B test, and reduce risk | Control availability of features in development, CI/CD, staging, production |
| **Visibility** | Exposed in GitLab UI and API                                           | Primarily internal and configured via YAML, code, or ChatOps                |

### Capabilities
| Capability                                | GitLab Application                   | GitLab Platform Development                                    |
| ----------------------------------------- | ------------------------------------ | -------------------------------------------------------------- |
| **UI Management**                         | Yes – Manage flags via GUI or API    | No native UI – managed via code, YAML, or ChatOps              |
| **Per-Environment Control**               | ✅ Supported                          | ✅ Supported via environments logic                             |
| **Targeting by User / Group / % Rollout** | ✅ Supported                          | ⚠️ Limited – manual or scripted targeting                      |
| **Flag Types**                            | Boolean flags, user/actor targeting  | Mostly boolean flags, some YAML-based config toggles           |
| **Feature Flag Scopes**                   | Project-level scope                  | Global (codebase-wide), environment-specific                   |
| **Audit Logs & History**                  | ✅ via Audit Events                   | ❌ Manual tracking via Git or scripts                           |
| **API Support**                           | ✅ Full CRUD APIs available           | ❌ No formal public API for internal flags                      |
| **Analytics / Metrics**                   | ⚠️ Basic insights, not real-time     | ❌ No native tracking; external tools like Sentry or Prometheus |
| **Flag Lifecycle Management**             | ✅ Deprecated flags can be cleaned up | ⚠️ Manual cleanup; technical debt risk                         |
| **Governance / Ownership**                | Assignable ownership via project     | ⚠️ Often unclear; shared codebase responsibility               |
| **Testing / Staging Integration**         | ✅ Fully testable via CI/CD           | ✅ GitLab CI pipelines use flags in dynamic envs                |

### Limitations
| Limitation                         | GitLab Application                 | GitLab Platform Development                                                      |
| ---------------------------------- | ---------------------------------- | -------------------------------------------------------------------------------- |
| **Frontend Independence**          | Partial (JS SDK used)              | Hardcoded flags in Rails & Vue – limited decoupling                              |
| **Observability**                  | Minimal out-of-the-box metrics     | Lacks consistent observability tooling                                           |
| **Lifecycle Governance**           | Some guardrails (UI, APIs, audits) | Largely ad hoc, risk of stale flags                                              |
| **Local Development Alignment**    | ✅ Testable locally                 | ⚠️ Not standardized across contributors                                          |
| **Cross-SDK Support**              | JS only in application             | ⚠️ Not unified – uses Ruby (Flipper), JS (global JS object), Go (custom toggles) |
| **Multi-Tenancy / Cell Awareness** | ❌ Not multi-tenant aware           | ❌ No Cell-awareness unless customized per Cell                                   |
| **Rollout Automation**             | Limited % rollout                  | Manual toggling or scripting in DevOps pipelines                                 |
| **Incident Workflow Integration**  | ❌ No native incident toggling      | ✅ Used for mitigation, but ChatOps-driven and non-auditable                      |
| **Tooling**                        | Polished user-facing tools         | Custom scripts, internal ChatOps, YAML configs                                   |

### Summary
| Dimension                      | GitLab Application (Feature) | GitLab Platform Development (Internal) |
| ------------------------------ | ---------------------------- | -------------------------------------- |
| **Maturity**                   | User-facing, productized     | Custom, fragmented tooling             |
| **Governance**                 | Project-level policies       | Lacks global policy enforcement        |
| **Automation & Integration**   | Basic                        | Manual or ChatOps-driven               |
| **SDK Strategy**               | JavaScript                   | Ruby + JS + Go + YAML (no unification) |
| **Visibility & Observability** | Moderate                     | Low, ad hoc tracking                   |
| **Flag Lifecycle**             | Better managed via API/UI    | Risk of flag accumulation & drift      |

## Competition Analysis

Comparing Feature Flags feature in GitLab application vs top three 3rd party feature flag solutions from capabilities and limitations aspects.

### Scope
| Solution                 | Type                      | Hosting Model                      |
| ------------------------ | ------------------------- | ---------------------------------- |
| **GitLab Feature Flags** | Built-in (minimalist)     | Self-managed / SaaS                |
| **LaunchDarkly**         | Enterprise-grade platform | SaaS (with Relay Proxy for hybrid) |
| **Flagsmith**            | Open-source + SaaS        | SaaS / Self-hosted                 |
| **Unleash**              | Open-source first         | Self-hosted / SaaS                 |

### Capabilities

| Capability                               | GitLab FF              | LaunchDarkly                            | Flagsmith                  | Unleash                      |
| ---------------------------------------- | ---------------------- | --------------------------------------- | -------------------------- | ---------------------------- |
| **UI for Flag Management**               | ✅ Basic                | ✅ Rich                                  | ✅ Good                     | ✅ Good                       |
| **Environment Support**                  | ✅ Basic (manual)       | ✅ Multi-env with workflows              | ✅ Multi-env                | ✅ Multi-env                  |
| **Targeting Rules (user, cohort, etc.)** | ⚠️ Basic actor IDs     | ✅ Advanced (segments, traits)           | ✅ Rules & segments         | ✅ Strategies                 |
| **Percentage Rollouts**                  | ✅ Supported            | ✅ Advanced                              | ✅ Supported                | ✅ Supported                  |
| **SDKs (Languages)**                     | ❌ Only JS SDK          | ✅ 20+ SDKs                              | ✅ 10+ SDKs                 | ✅ 10+ SDKs                   |
| **Auditing / History**                   | ⚠️ Minimal             | ✅ Full audit trails                     | ✅ Audit logs               | ✅ History via API/UI         |
| **Metrics / Experimentation**            | ❌ None                 | ✅ Built-in experimentation & metrics    | ⚠️ Basic exposure tracking | ⚠️ Optional via custom setup |
| **Flag Dependencies**                    | ❌ None                 | ✅ Flag links & prerequisites            | ❌                          | ❌                            |
| **Kill Switch**                          | ✅ Manual               | ✅ Instant kill via SDK/server           | ✅ Kill via UI              | ✅ Kill via UI                |
| **Secrets / PII Privacy**                | ⚠️ Manual              | ✅ Encrypted targeting, no PII leakage   | ⚠️ Manual                  | ⚠️ Manual                    |
| **Change Approvals / Workflows**         | ❌ None                 | ✅ Custom approval workflows             | ✅ Flags + roles            | ⚠️ Basic                     |
| **SDK Behavior Offline**                 | ⚠️ JS only             | ✅ SDK caching + relay proxy             | ✅ On-device logic          | ✅ Caching strategies         |
| **Integrations**                         | ⚠️ GitLab only         | ✅ 3rd party, CI/CD, observability tools | ✅ GitHub, Slack, CI/CD     | ✅ CI/CD, Slack               |
| **Feature Lifecycle Management**         | ❌ Manual               | ✅ Flag TTL, cleanup workflows           | ⚠️ Manual                  | ⚠️ Manual                    |
| **Governance & Ownership**               | ⚠️ Per-project only    | ✅ Team roles, audit, ownership          | ✅ Teams, roles             | ⚠️ Teams manually defined    |
| **SDK Decoupling**                       | ❌ Tight coupling to JS | ✅ Strong backend-first design           | ✅ Flag resolver pattern    | ✅ Strategy-first SDKs        |


### Limitations
| Area                          | GitLab Feature Flags         | LaunchDarkly                       | Flagsmith                  | Unleash                    |
| ----------------------------- | ---------------------------- | ---------------------------------- | -------------------------- | -------------------------- |
| **SDK Availability**          | ❌ Only JS SDK                | ✅ Comprehensive                    | ✅ Many SDKs                | ✅ OSS SDKs                 |
| **Observability**             | ❌ No metrics/logs            | ✅ First-class                      | ⚠️ Basic                   | ⚠️ Manual setup            |
| **Flag Ownership**            | ⚠️ Per-project, no hierarchy | ✅ Ownership roles                  | ✅ Assignable owners        | ⚠️ Tag-based, not enforced |
| **Multi-Tenant / Cell-Aware** | ❌ Not supported              | ✅ Multi-tenant ready               | ⚠️ Customizable            | ⚠️ Needs custom logic      |
| **Complex Targeting**         | ⚠️ Basic actor matching      | ✅ Traits, segments, rules          | ✅ Segments + traits        | ⚠️ Strategy-based logic    |
| **Approvals / Governance**    | ❌ None                       | ✅ Full approval workflows          | ✅ Partial                  | ⚠️ Lacking                 |
| **Usage in Incidents**        | ⚠️ Manual toggle             | ✅ API + UI toggles                 | ⚠️ Manual                  | ⚠️ Manual                  |
| **Local Dev Alignment**       | ❌ Hard to test flags locally | ✅ SDK simulation + test modes      | ✅ Local testing via CLI/UI | ✅ Supports dev toggles     |
| **Feature Flag Debt Cleanup** | ❌ Manual / ad hoc            | ✅ TTL, reminders, orphan detection | ⚠️ Manual                  | ⚠️ Manual                  |

### Summary
| Dimension                         | GitLab                        | LaunchDarkly                     | Flagsmith          | Unleash                                 |
| --------------------------------- | ----------------------------- | -------------------------------- | ------------------ | --------------------------------------- |
| **Maturity**                      | 🟠 Basic                      | 🟢 Enterprise-ready              | 🟢 Advanced        | 🟢 OSS-focused                          |
| **Governance**                    | 🔴 Poor                       | 🟢 Strong                        | 🟡 Moderate        | 🟡 Basic                                |
| **Developer Experience**          | 🔴 Minimal                    | 🟢 Rich tooling                  | 🟡 CLI + UI        | 🟢 Dev-friendly                         |
| **Customization / Extensibility** | 🔴 Limited                    | 🟢 Strong APIs                   | 🟢 API + OSS       | 🟢 OSS-first                            |
| **Best for**                      | 🟠 GitLab-native, small teams | 🟢 Large-scale, enterprise teams | 🟡 Mid-sized teams | 🟢 OSS-friendly, privacy-sensitive orgs |

## Proposal

Feature Gates is a standalone system for feature flag and remote confirguation management, enabing various stakeholders across GitLab to contribute to the release lifecycle safely and efficiently.

### High-level architectural Overview

Feature Gates consists of the following layers:

1. **Persistance layer**: Database storing everything concerning feature gates metadata, users and environments.
2. **Business Layer**: Client-side and Server-Side native SDKs backed up with wide range of APIs.
3. **Presentation Layer**: Comprehensive UI and dashboards for managing feature gates across all environments, Projects and features with ease.

### System Overview

#### Feature Gate Types 
- The system supports the following gate types:
  - **Boolean**: simply true or false.
    - **Suitable for**: Kill switches, dis/enabling changes in UI or feature behavior or operational workflow, etc.
  - **Multivariate**: have more than two variations. Values can be String, Number, or JSON.
    - **Suitable for**: A/B/n Testing, Attribute targeting or Incremental rollouts.
- Depending on the use case at hand and what the teams are trying to accomplish, they can decide which gate type(s) to use, mixing and matching as deems fit.
- Gates are typically removed  when their context is completed (e.g. 100% rollout, migration completed, experiment concluded,...).

#### Feature Gate Structure 

- Org account can contain one or several projects, each project has one or more environments.
- Feature gates are defined on a project level.
- Feature gates that belong to certain project are available to all environements in that project. However, the gates can have different states, targets, and rules in each environment.

### Key Components

#### Multi-language SDKs

- These SDKs provide consistent interfaces across all major languages used on Client-side and Server-Sid (i.e. Ruby, Go, Python, Rust and JavaScript). 
- SDKs offer an easier way to access the APIs; abstracting complex logic from Application logic and keeping Developer's focus on the task as hand.
- SDKS carry out different operations such as handling gate value evaluation, caching, and fallback behavior transparently, lifecycle management, etc.

#### APIs

- APIs enable interactions with the system to perform different operations across environments, services and projects such as:
  - Configuration managment
  - Auditing and compliance
  - Automation
  - Integrations with other system
- All underlying endpoints are versioned and specs are documented on swagger.

### Capablities List

#### Feature Development workflow

The system is designed to accompany teams and different stakeholders every step throughout the SDLC of a product feature.

##### High-Level Workflow

![alt text](<Feature Gates - Dev workflow.png>)

##### Working with Feature Gates: Design

- While It's a team's decision whether to use feature gates when rolling out a change or not, it's highly recommended to design features against failures and take measures such as using feature gates for faster disaster recovery.
- Somethings to consider when deciding whether to use or skip the use of feature gates:
  - Blast radius of change
  - Impacted user segments
  - Complexity of change
  - Test coverage of change (and Test stability)
  - Performance impact of change
  - Roll back cost for failures (Think twice)
- Feature/Change Roll out decisions should be documented in the feature gates decision log; a centralized repo where all roll out requests and descisions are kept for better tracibility and visibility.
- Teams should consider the impact of feature gates on the overall user journey(s) and have a fallback behavior.
- Settings vs. feature gates; That's the question to which the answer is that:
  - Feture gates are short-lived and meant to be removed after a certain period of stability following roll out (i.e. 2 releases). Their main purpose is disaster recovery.
  - Settings are configurations, and intened to customize and personalise the user experience, therefore they are permanent.

##### Working with Feature Gates: Active Development

- Interactions with the system happen via Client-side and Server-side SDKs where gate evaluations take place locally.
- During active development:
  - Gates are disabled by default and only enabled within the scope of development environment enabling safe continuous integration of changes.
  - Local testing can occur in two ways:
    - Offline: using SDKs to create some mocks (i.e. configuration files) to test different states without interacting with the system. (e.g. unit tests)
    - Online: using SDKs to validate changes against the system based on different gate states. (e.g. integration & end-to-end tests)

##### Working with Feature Gates: Qualify

- Gate states changes are scoped per environment, enabling verifying changes on test environments in isolation.
- Using SDKs, tests can configure ad-hoc test enviroments in the feature gates system  where state changes for gates in question are scoped to. This allows parallel execution of tests testing the same feature in isolation.
- Consider testing the following flag combinations:
  - Gates and their settings as they are in the current production state.
  - Gates and their settings as they will be in the upcoming production state. Multiple combinations can exist, one for each feature.
  - Gate fallback values. This is the variation the code will use if it can’t connect to the system, or there is some other error evaluating the gate.
  - Any state considered particularly important or problematic, especially if the state has previously caused errors.

##### Working with Feature Gates: Deploy

- Changes get deployed to different environements safely and continuously even if they're incomplete as long as they're integrated behind feature gates which are disabled by default. This promotes for short-lived branches and saves developer's time dealing with code conflicts or stale branches (e.g. trunk-based development).
- Deployment jobs can make use of feature gates to customize the features delivered to every environment, as states are scoped per environment. (e.g. same package is distributed to staging and canary, but enabled features are different). This enbaled teams to test their features safely, as they can always disable the gate if feature is unstable without the need to redeploy.

##### Working with Feature Gates: Rollout

The system supports the following rollouts strategies:
- **Automated Rollouts**: release pipelines can be configured via APIs to deploy code from source to production without manual intervention after fulfiling some checks(e.g. non/funtional tests, linting, ...), typically triggered after merging to main.
- **Percentage-based Rollouts**: feature is gradually enabled for a percentage of users or traffic rather than everyone at once based on some rules defined in the system for each feature gate and accessible via API and SDKs.

##### Rollout Workflow

- Feature Gates goes hand-in-hand with our [Experimental, Beta, and Public Availability workflow](https://docs.gitlab.com/policy/development_stages_support), providing a consistent, unified experience for delivering preview functionality to all of our platforms, self-managed included.

- The following schema explains the Feature Gates workflow; introducing a new mandatory development stage called **Discovery**:
![alt text](image-1.png)

  ###### GitLab.com Rollout

  1. All stages are supported.
  2. Users can opt-in for Experiments and Beta, but can disabled globally in case issues arise.
  3. Gate is removed after 100 % rollout and pre-defined stability period to accomodate for adoption period. (e.g. 2 releases).

  ###### Dedicated Rollout (Commercial)

  1. All stages are supported.
  2. Users can opt-in for Experiments and Beta, but can disabled globally in case issues arise.
  3. Gate is removed after 100 % rollout and pre-defined stability period to accomodate for adoption period. (e.g. 2 releases).

  ###### Dedicated (Gov) and Self-managed Rollout

  1. All stages are supported expect Discovery.
  2. Users can opt-in for Experiments and Beta where admins can enable features through the preview panel.
  3. Admins can disable features in case issues arise.
  4. Gate is removed after 100 % rollout and pre-defined stability period to accomodate for adoption period. (e.g. 2 releases).

- It’s up to the development team to define what is the correct actor for each feature, it could be a user, a project, a group, an organization, or the whole instance. This will enable us to develop a set of cascading controls where from the instance admin, down to the single user, a given feature preview could be enabled or not.
- Practical examples:
  ###### Scenario 1: A new feature without any preview stage

  - If we have a feature that will not require a preview stage (Experiment or Beta) it will begin in the Discovery stage with an assigned feature gate.

  - Workflow:  
    1. In the first rollout the gate will be OFF
    2. When the development team is ready to validate the feature, they will enable it selectively for themselves and their PM.
    3. The feature may or may not require adjustments, when ready they will enable it for all gitlab employees. 
    4. The feature may or may not require adjustments, when ready they will enable a gradual rollout that will safely increase the functionality exposure to our users.
    5. When the feature hits a full rollout and is stable for a while, it can be defaulted to ON and later removed from the codebase. Effectively moving the feature in the Public Availability stage.

  - In this workflow the feature gate acts as a simple control to enable a feature.

  ###### Scenario 2: A new feature with Experiment and Beta

  - Some features require a longer development time and benefit from early feedback from interested users without affecting the stability of customers not interested in these features.

  - The development begins always in the Discovery stage and will only be available as a feature gate on our SaaS.

  - Workflow:
    1. In the first rollout the gate will be OFF.
    2. When the development team is ready to validate the feature, they will enable it selectively for themselves and their PM.
    3. The feature may or may not require adjustments, when ready they will enable it for all gitlab employees. 
    4. As we work on improving the new feature, the development team and their PM will decide when the feature should be moved to the Experiment stage.
    5. When the feature is set to Experiment, it will show up in the feature preview panel according to the decision made in the hierarchy of controls (instance admin > organization > group > user).
    6. Customers can opt-in and provide feedback according to the outlined [process](https://docs.gitlab.com/policy/development_stages_support).
    7. As the team keeps working on the feature and the feedback it will move to Beta and later to Public Availability.

  - In this workflow the feature gate is always in place until we reach the Public Availability, this will allow us to have an override control to fully disable a feature in case of necessity, for self-managed the same function will be provided by the admin feature preview panel.

###### Correlation with Cells and Ring deployments

![alt text](image.png)

- In the Cells project we introduced the concept of [Rings](https://handbook.gitlab.com/handbook/engineering/architecture/design-documents/cells/infrastructure/#rings) to partition our infrastructure into isolated segments that will receive changes (deployment and configurations). This is how we defined a ring.

- Rings serve as the basis of the mental model of how we group the Cells we provision and the existing infrastructure. Inside of a ring, there is X number of Cells, subsequent rings consist of more cells gradually covering the entire fleet. [...] **Changes cascade outwards from inner rings to outer rings in discrete stages**. For example If a change has reached ring 5, it will have reached ring 4, 3, 2, and 1.

- **Any type of rollout will start from ring 0 and move to subsequent rings if the change is successful, if it fails we can stop the rollout and we don’t affect all of our customers**. With this type of progressive rollout, we’ll get the following benefits:
  - Changes have a smaller blast radius, not affecting all customers at once.
  - Clear boundaries on how to roll out a change.
  - Removes the need of having different environments like [Staging](https://handbook.gitlab.com/handbook/engineering/architecture/design-documents/cells/infrastructure/#staging), all Cells will be production.
  - The more confident we are with a change the wider the audience.

- This was conceived before the idea of Feature Gates, but these two streams of work greatly improve each other, building a powerful synergy.

- In Cells, an Organization belongs to a specific Cell, because of that it belongs to a specific ring and all of its users share a risk-acceptance factor.
- The approach we took in Cells is to mitigate risk by a strong infrastructure (and code) isolation. By pausing code changes on a predefined ring that we call the perimeter, we effectively protect certain users from the newest changes (more details on the [application deployment blueprint](https://handbook.gitlab.com/handbook/engineering/architecture/design-documents/cells/infrastructure/deployments/)).

- During the CTO Tech Summit we introduced the idea of [ProtoCells](https://gitlab.com/gitlab-com/engineering-division/engineering/-/issues/50), a lightweight approach (a stop-gap solution) where we start decomposing our monolithic deployment into smaller instances sharing some layers of infrastructure but allowing a strong code deployment isolation. This will allow us to split the existing userbase into rings without waiting for the completion of Cells 2.0 and the migration tools.

- Feature Gates adds an extra step to this where we could keep the same concepts of rings, binding our users to those, and implement automatic rollout strategies that enable features ring by ring. We will have feature release isolation and the same familiar concept, the ring, shared between Product, Development, and Infrastructure.


  | Project | Isolation level                          |
  | ----------- | ------------------------------------- |
  | Cells         | AInfrastructure          |
  | ProtoCells (temporary solution)     | Code deployment |
  | Feature Gates  | Feature release          |


#### Integration Points

The system offers a variety of integration points supporting feature development and release workflows:

##### CI/CD Pipeline Integration

- Automated testing with feature gates in different states or mocked variates.
- Measuring Performance of implementation paths per feature gate state or variate.
- Validating Feature gate's state in merge requests.
- Deployment markers for gate changes.

##### Monitoring Integration

- Integration with existing monitoring tools (e.g. Kibana, Grafana, Sentry) with feature gate state included in events, logs and alerts .
- Automated correlation of error rates with feature gates state changes to quickly identify problematic features (e.g. send flag, environment, and project updates to Grafana as annotations to add context to graphs).
- Performance impact tracking per feature gate state to measure how feature gates affect system response times and resource utilization.
- User engagement metrics for features behind gates to inform release decisions.
- Alerting on anomalous behavior after feature gate state changes.

##### Incident Response Integration

- Incident.io integration for emergency disabling.
- Automated contingency actions based on error patterns and defined rules for error threshold(e.g. turn off the gates, roll back to lower percentage,...).
- Slack notifications for feature gate state changes.

#### Lifecycle Management

##### Gate Creation and configuration

- Gate greation can take place via UI or API (e.g. Danger bot suggests gate creation for new features with Pre-filled metadata from MR context).
- Besides gate meta info, dependency to other gates is also captured during creation which is later shown in gate details page in the depdendency graph.
- Feature gates are disabled by default upon creation.
- Rollout issues are created automatically upon pre-checks completion (i.e. non/funtional testing, linting, interlock approval, ...).

##### Gate Cleanup

- Automated checks for stale gates take place on a monthly basis (e.g with every release).
- Removing feature gates after full rollout and certain stability period (e.g. 2 releases).
- A clean up issue and Mr removing code references are automatically created, once approved and merged by owning group/team, gate is deleted from the system.
- Archiving feature gate history for analysis.

#### Auditing and Governonace

##### Role-based Access Control

- Roles define who can do what on which gates in which environments
- Example of roles and access level per environment:

  | Role                   | Permissions                                          |
  | ----------------------- | ---------------------------------------------------- |
  | **Developer**     | Create & edit gates in *dev/staging*                 |
  | **QA / SAT**      | Enable/disable gates in *QA*, view production status |
  | **Release Manager** | Toggle gates in *production*, manage rollout %       |
  | **Admin / Security** | Manage roles, audit logs, flag ownership             |
  | **Observer**         | Read-only access to flag state & metrics             |

  | Environment | Restrictions                          |
  | ----------- | ------------------------------------- |
  | Dev         | All devs can create & toggle          |
  | Staging     | QA, Product, Devs with limited rights |
  | Production  | Only release managers & SREs          |
  | Cell (X/Y)  | Role-based per cell, if multi-tenant  |

##### Auditing

- The system acts as the SSoT for feature gates offering logs on who changed what when and why.

  | Event             | Tracked Info                                 |
  | ----------------- | -------------------------------------------- |
  | Gate toggled      | Who toggled, when, where, value before/after |
  | Rule changed      | What changed (e.g., % rollout from 5 → 10)   |
  | Role modified     | Who updated access or ownership              |
  | Production access | Gate with approvals, track usage             |

#### Observability and Monitoring

There are several means via SDKs to stay on top of health and usage of the system:
- Error tracking:
  - System offers stack traces of recorded errors.
  - Users can get error details like how many times the error has occurred, how many users have been affected, which feature gates have been affected, and when the error was first and most recently observed.
- Metrics:
  - Users can get details on how the error has occurred over time and across different environments.
- Alerting:
  - Alerts can be set based on sessions, errors, logs, or traces, or when important conditions are met, ex:
    - Alerting on gates states changes.
    - Alerting on gates approaching maximum lifespan.
- Logs:  
  - The Logs page displays a list of session logs for an application. 
  - Users can use the page to view the logs for a specific time range. 
  - Logs have different levels: Debug, Info, Warn, and Error.

## Success Metrics

The following are proposed success metrics to measure the effectiveness of the feature gates solution:

### Quantitative Metrics (Data-Driven)

1. **Deployment Frequency**
- **What it shows:** How often new features are deployed behind gates.
- **Success Indicator:** Higher frequency indicates increased agility.

2. **Time to Rollout / Time to Market**
- **What it shows:** Time between development and feature exposure to users.
- **Success Indicator:** Shorter times show increased speed and flexibility.

3. **Rollback Frequency / Mean Time to Revert**
- **What it shows:** How often and how quickly a flagged feature is turned off due to issues.
- **Success Indicator:** Quick, low-effort rollbacks show effectiveness of flag-based mitigations.

4. **Percentage of Controlled Rollouts**
- **What it shows:** % of deployments using gradual or canary rollouts via gates.
- **Success Indicator:** Higher usage suggests good risk management and confidence in controlled exposure.

5. **Flag Lifecycle Duration**
- **What it shows:** How long feature gates remain active.
- **Success Indicator**: Shorter lifespans indicate cleaner code and disciplined flag cleanup.

6. **System Performance Impact**
- **What it shows:** CPU, memory, or latency overhead introduced by feature flag checks.
- **Success Indicator**: Minimal impact on performance.

7. **Error Rate/Incident Rate Post Rollout**
- **What it shows:** Errors or incidents after enabling features via gates.
- **Success Indicator**: Fewer issues imply gates are improving quality and safety.

### Qualitative Metrics (Feedback-Based)

1. **Developer Experience**
- **What it shows:** Ease of using, managing, and removing feature gates.
- **Measurement:** Surveys, interviews, or internal feedback loops.
- **Success Indicator:** Developers feel empowered and not burdened by gates.

2. **Product Team Autonomy**
- **What it shows:** Ability for non-engineers (e.g., PMs, marketers) to control feature exposure.
- **Success Indicator:** Positive feedback from cross-functional teams using gates independently.

3. **Customer Satisfaction**
- **What it shows:** User response to gradually introduced features.
- **Measurement:** NPS scores, feedback, support tickets.
- **Success Indicator:** Higher satisfaction and lower disruption reports.

4. **Bonus: Governance Metrics**
- Reduced number of stale/unused gates.
- Reduced frequency of flag reviews/cleanups.

## Conclusion

With mature capabilities, a well-defined governance and lifecycle management framework, and scalable infrastructure, the Feature Gates System is poised to support our business through 2026 and beyond. Ongoing updates and maintenance will ensure the system remains aligned with technological advancements and evolving business requirements.

## References
- [Feature Flags Survey results](https://docs.google.com/document/d/1eQuUTiiM8PzFs--NDgOacOa6m9Sqwh5A9sHvWsTMfnI/edit?tab=t.0#heading=h.7fhqmltt32dl)
- [Feature Gates - Delivery](https://docs.google.com/document/d/19DCi1pTeiNKQPGX1Q0GwZDXbTi5G22IDvB8C0P3nFhg/edit?tab=t.0#heading=h.pcd43qwybjob)
- [Beyond Feature Gates - Delivery](https://docs.google.com/document/d/1yqyXcqw21a4hYZjQvjjYm6N_wYb3zY4-UuuD0z3gl6U/edit?tab=t.0#heading=h.gouqe6g6xhle)
