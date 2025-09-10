---
title: "Feature Readiness"
description: "Feature Readiness group within Developer Experience sub-department"
---

## Mission

Accelerate GitLab's engineering velocity while elevating quality standards by connecting feature readiness processes, tools, and insights into the cohesive DevEx development ecosystem. We eliminate toolchain overhead through automated, AI assisted assessments and well-designed, discoverable tools that are directly integrated with the development process, enabling teams to take complete ownership of delivering production-ready features for our customers.

## Vision

Establish feature readiness as a foundational component of GitLab's DevEx platform that provides a single, easily discoverable entry point to platform readiness requirements. Through this platform, every engineer will confidently ship high-quality features with rapid feedback on production readiness, feature quality, and compliance—strengthening cross-department alignment and standardizing development practices to enable more consistent and efficient feature delivery across all GitLab platform offerings.

## What We Do

### Quality Insights

We develop and maintain an analytics dashboard that provides continuous visibility into feature quality health through measurable criteria across multiple categories including Test Health, Security, Performance, Infrastructure, and User Impact.
Our Quality Insights app serves as both a measurement tool and a quality benchmark, helping teams make data-driven decisions to improve feature quality.

## Framework for Platform Readiness Enablement Process (PREP)

We provide automated, AI assisted assessment capabilities that evaluate features against requirements in multiple categories across all development stages,
integrated directly into the development workflow. Our systems ensure every feature meets platform expectations across the SDLC, reducing manual overhead while maintaining comprehensive quality checks.

## Roadmap

### Immediate (FY26-Q3)

For the PREP process, our immediate focus is on establishing automated discovery capabilities for [Platform Readiness Enablement Process (PREP)](https://gitlab.com/gitlab-org/architecture/readiness) process:

1. **Feature Epic Discovery System**: Ensure consistency in feature epic labeling to assist in identifying feature epics requiring readiness assessments
2. **Framework Awareness & Adoption**: Ensure new and existing work-in-progress features are properly onboarded into the FRA process

For the Quality Insights app, we plan on implementing analytics for Quarantine tests and test Coverage for the Test Health vertical.

### Next (FY26-Q4 to FY27-Q1)

Next we will focus on implementing the and Single Point of Entry System with initial automation along with a tracking system for the assessments:

1. **Feature Readiness Catalog**: Build comprehensive dashboard for tracking Feature Readiness status, development stage and platform availability of features that go through the FRA process
2. **Intelligent Assessment Questionnaire**: Deploy smart questionnaire to determine required checklists based on feature characteristics
3. **Automated MR Creation**: Automatically generate assessment MRs based on single point of entry responses
4. **AI Agent Foundation**: Establish the foundational AI system with comprehensive knowledge of all assessment questions and domains
5. **Evidence Collection Framework**: Implement structured evidence gathering (issues, documentation, code references) to support AI-assisted assessments

### Future (FY27-Q2 and beyond)

Advanced AI-assisted assessment system and continuous improvements:

* **Intelligent Evidence Analysis**: AI agent studies collected evidence and automatically answers high-confidence assessment questions
* **Adaptive Question Filtering**: AI removes irrelevant questions based on feature context and evidence analysis
* **Smart Question Prioritization**: AI flags uncertain areas and prioritizes remaining questions for DRI review
* **Progressive Disclosure**: Show only relevant checklist items based on AI analysis and user context

## Team members

Engineering Manager: Paul Phillips (@pjphillips)

| S.No |                    |
|------|-------------------------|
| 1    | Richard Chong (@richard.chong)   |
| 2    | Sanad Liaquat (@sliaquat)    |
| 3    | Sofia Vistas (@svistas)      |
| 4    | Alberto Bignotti (@abignotti)      |

## Working with us

For individual questions please reach out to the team through our Slack channels.

### Slack Channels

| Channel | Purpose |
| :---: | :--- |
| [#g_feature_readiness](https://gitlab.slack.com/archives/C080HSGD162) | Channel to engage with the Feature Readiness Team |

## How we work

### Meetings and Scheduled Calls

Our preference is to work asynchronously, within our projects issues trackers.

The team does have a set of regular synchronous calls:

- Feature Readiness Team meeting
- 1-1s between the Individual Contributors and Engineering Manager

### Project Management

The majority of our [project management process is described at the Platforms level](/handbook/engineering/infrastructure/platforms/project-management/) and is shared between all Infrastructure Platform teams.

For more information on current projects, refer to [parent epic](https://gitlab.com/groups/gitlab-org/quality/-/epics/102).

#### Status Updates

- ASYNC weekly epic project status updates
