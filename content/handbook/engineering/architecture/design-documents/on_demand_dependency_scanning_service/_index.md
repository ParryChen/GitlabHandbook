---
title: "On-demand Dependency Scanning service"
status: proposed
creation-date: "2025-08-26"
authors: [ "@gonzoyumo" ]
coaches: [ "@mbenayoun", "@theoretick" ]
dris: [ "@nilieskou" ]
owning-stage: "~devops::secure"
participating-stages: []
# Hides this page in the left sidebar. Recommended so we don't pollute it.
toc_hide: true
---

<!-- This renders the design document header on the detail page, so don't remove it-->
{{< engineering/design-document-header >}}

<!--
Don't add a h1 headline. It'll be added automatically from the title front matter attribute.
For long pages, consider creating a table of contents.
-->

## Summary

GitLab's dependency scanning capabilities are evolving beyond traditional CI pipelines to serve multiple scanning contexts.
To ensure consistency and eliminate code duplication, we propose an on-demand Dependency Scanning service that provides
generalized component analysis.

## Motivation

Continuous Vulnerability Scanning introduced the GitLab SBOM Vulnerability Scanner as our core scanning engine within the Rails backend.
Initially, our new CI pipeline workflow with SBOM-based Dependency Scanning approach was designed to reuse this scanner, with the downside of
exclusively offering post-pipeline analysis. However, user feedback has shown the need to maintain real-time scan results within active CI pipelines,
requiring us to reconsider this strategy.

Additionally, upcoming features on our roadmap require scanning capabilities in various contexts, and also decoupled from vulnerability management processes.
So far, the go to solution was to continue to rely on CI pipelines, as demonstrated by our Container Scanning for the Registry implementation.
Though, this approach presents unnecessary complexity, limitations, and workarounds to bypass the vulnerability management process.
This dependency on CI pipelines will also increasingly hinder adoption of these features.

Example use cases requiring scanning capabilities outside CI pipelines include:

- IDE integration
- Web IDE scanning
- Package registry scanning
- Dependency firewall

### Goals

- Design a Dependency Scanning service that can operate with minimal requirements and report detected vulnerabilities for a given list of components.
- Reuse the existing GitLab SBOM Vulnerability Scanner to maintain a single implementation of our scanning engine.
- Support all GitLab deployment types (gitlab.com, self-managed, dedicated) including offline environments.

### Non-Goals

- Define a public API for service consumption - instead, provide an internal interface that multiple ad hoc services or public-facing APIs can consume with their own needs
- Cover Container Scanning related workflows - while similar in many ways, Container Scanning workflows present some specificity that requires distinct handling

## Proposal

Create a generic Dependency Scanning service layer in the Rails application that:

1. Takes a collection of components and configuration as input
2. Performs security analysis using the GitLab SBOM Vulnerability Scanner
3. Outputs results in a standardized format that can be transformed for various presentation contexts

### Advantages

- **Single Source of Truth**: By centralizing security analysis through the proven GitLab SBOM Vulnerability Scanner, we eliminate implementation divergence and maintain consistent vulnerability detection across all contexts.
- **Flexible and future-proof**: The service architecture enables various scanning contexts:
  - Without additional infrastructure requirements - the rails application and background jobs (Sidekiq) are core components available in all installations
  - With different entrypoints based on needs - internal or public API, internal service calls
  - With different input formats that can be pre-processed into the required format
  - With different output formats through specialized presentation layers

### Challenges

- A generic service might lack the necessary context for certain optimizations
- A single service for various scanning contexts will create a single point of failure
- A rails service requires consumer to interface with the monolithic backend and related components. This calls for additional considerations to handle scalability, usage-based metering and limits, particularly when compared to CI based or user-owned cloud native solution.

## Architecture

The dependency scanning service follows a modular architecture with clear separation of concerns:

```mermaid
flowchart TD
    %% Define styles
    classDef contextStyle fill:#d0e0ff,stroke:#3080ff,stroke-width:2px
    classDef apiStyle fill:#d0ffee,stroke:#30c0a0,stroke-width:2px
    classDef coreStyle fill:#ffe0d0,stroke:#ff8040,stroke-width:2px
    classDef presenterStyle fill:#fff0c0,stroke:#ffaa00,stroke-width:2px
    classDef postProcStyle fill:#ffd0e0,stroke:#ff60a0,stroke-width:2px
    classDef outputStyle fill:#e8d0ff,stroke:#9040ff,stroke-width:2px
    classDef dbStyle fill:#ffd0d0,stroke:#ff4040,stroke-width:2px
    classDef findingsStyle fill:#c0ffc0,stroke:#40a040,stroke-width:2px

    %% Contexts Group
    subgraph Contexts[Scanning Contexts]
        CI[CI Job]
        IDE[IDE Integration]
        WebIDE[Web IDE]
        PMDB[PMDB update]
        DEPS_FW[Dependency Firewall]
    end

    %% API Layer Group
    subgraph APILayer[Pre-processing]
        SBOM_API(SBOM Scan API)
        IDE_API(IDE Scan API)
        DB_API(GlobalAdvisoryScanner)
        DEPS_FW_API(Dependency Firewall API)
    end

    %% Core Service
    SERVICE{Dependency Scanning Service}:::coreStyle

    %% Findings output from service
    FINDINGS[Findings]:::findingsStyle

    %% Results Processing Layer
    subgraph ResultsProcessingLayer[Results Processing]
        %% Presenters
        CI_PRESENTER(CI Report Presenter)
        DB_PRESENTER(Ingestion Service)
        IDE_PRESENTER(IDE Presenter)
        WEBIDE_PRESENTER(Web IDE Presenter)
        DEPS_FW_PRESENTER(Dependency FW Presenter)

        %% Post-processing components
        CI_POSTPROC[CI Job Integration]:::postProcStyle
        IDE_POSTPROC[IDE UI Integration]:::postProcStyle
        DEPS_FW_POSTPROC[Dependency FW Integration]:::postProcStyle
        VULN_MNGMT[Vulnerability Management Integration]:::postProcStyle
    end

    %% Outcomes Group
    subgraph Outcomes[Outcomes]
        DS_REPORT[DS Report in CI job]
        IDE_ALERTS[IDE Alerts]
        WEBIDE_ALERTS[Web IDE Alerts]
        VULN_REPORT[Vulnerability Report]
        DEPS_FW_BLOCK[Policy Enforcement]
    end

    %% Connection flows - Input path
    CI -->|scan request| SBOM_API
    IDE -->|scan request| IDE_API
    WebIDE -->|scan request| IDE_API
    PMDB -->|advisories| DB_API
    DEPS_FW -->|scan request| DEPS_FW_API

    %% Direct component flows to service
    SBOM_API -->|components| SERVICE
    IDE_API -->|components| SERVICE
    DB_API -->|components| SERVICE
    DEPS_FW_API -->|components| SERVICE

    %% Service outputs raw findings
    SERVICE --> FINDINGS

    %% Findings flow to presentation layer
    FINDINGS --> CI_PRESENTER
    FINDINGS --> DB_PRESENTER
    FINDINGS --> IDE_PRESENTER
    FINDINGS --> WEBIDE_PRESENTER
    FINDINGS --> DEPS_FW_PRESENTER

    %% Presenters to post-processing
    CI_PRESENTER --> CI_POSTPROC
    DB_PRESENTER --> VULN_MNGMT
    IDE_PRESENTER --> IDE_POSTPROC
    WEBIDE_PRESENTER --> IDE_POSTPROC
    DEPS_FW_PRESENTER --> DEPS_FW_POSTPROC

    %% Post-processing to final outputs
    CI_POSTPROC --> DS_REPORT
    IDE_POSTPROC --> IDE_ALERTS
    IDE_POSTPROC --> WEBIDE_ALERTS
    VULN_MNGMT --> VULN_REPORT
    DEPS_FW_POSTPROC --> DEPS_FW_BLOCK

    %% Apply styles
    class CI,IDE,WebIDE,PMDB,DEPS_FW contextStyle
    class SBOM_API,IDE_API,DB_API,DEPS_FW_API apiStyle
    class CI_PRESENTER,DB_PRESENTER,IDE_PRESENTER,WEBIDE_PRESENTER,DEPS_FW_PRESENTER presenterStyle
    class DS_REPORT,IDE_ALERTS,WEBIDE_ALERTS,VULN_REPORT,DEPS_FW_BLOCK outputStyle
```

## Alternative Solutions

### Create a Satellite Service with Runway

[Runway(https://docs.runway.gitlab.com/reference/blueprints/satellite-services-vision/#objective)] would be the ideal solution for a stateless service like this.

Unfortunately, support for all deployment types is not yet available and only part of the long term vision, which doesn't meet our requirements.

An hybrid approach using a Runway service in supported environments and a fallback to a different implementation in others would create additional development and maintenance costs.
Note that this could be considered further if we face performance limitations with the current proposal.

### Package GitLab SBOM Vulnerability Scanner into a Gem and its own container image

Multiple scanning contexts could reuse the generic scanner without depending on the Rails platform, either by bundling the gem or executing the container.

Though, the GitLab SBOM Vulnerability Scanner still requires access to the Package Metadata DB data to function, which is currently available with the GitLab rails application DB. This approach would
then require an API on the rails platform that the SBOM Scanner could use to fetch advisory data.

Additionally, some scanning contexts might lack the infrastructure to either run the scan directly (gem) or orchestrate the container execution. This would lead to additional complexity and requirements like triggering a CI pipeline to execute the workload and find a way to collect results.

## References

- [Dependency Scanning Analyzer](../dependency_scanning_analyzer/_index.md)
- [Dependency Scanning using SBOM](https://docs.gitlab.com/user/application_security/dependency_scanning/dependency_scanning_sbom/)
- [Continuous Vulnerability Scanning](https://docs.gitlab.com/user/application_security/continuous_vulnerability_scanning/)
