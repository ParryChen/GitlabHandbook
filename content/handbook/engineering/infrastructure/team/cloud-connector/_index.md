---
title: Cloud Connector - Component ownership
---

# Ownership update

The Cloud Connector team was disbanded as of 2025-06-16. Ownership of Cloud Connector components has moved to the following teams:

- [Permissions & entitlements](#permissions--entitlements)
- [Key & token management](#key--token-management)
- [Duo Healthcheck](#duo-healthcheck) 
- [Network ingress & service infrastructure](#network-ingress--service-infrastructure)

## Permissions & entitlements

- **Owner:**  [Fulfillment:Provision](/handbook/engineering/development/fulfillment/provision/)
- **Themes:**
  - Unit Primitive ("cloud entitlements") configuration
  - How these entitlements map to GitLab license tiers and add-ons
  - How this information propagates to and is stored by GitLab instances
  - Alerting and incident response for Cloud Connector issues as they relate to above mentioned themes

## Key & token management

- **Owner:** [SSCS:Authentication](/handbook/engineering/development/sec/software-supply-chain-security/authentication/)
- **Themes:**
  - Token and key creation, storage and distribution
  - Tooling for rotation and invalidation of keys and tokens
  - Mapping of cloud entitlements to token payloads
  - Alerting and incident response for Cloud Connector issues as they relate to above mentioned themes

## Duo Healthcheck

- **Owner:** [Custom Models](/handbook/engineering/ai/custom-models/)
- **Themes:**
  - Implementation of the Duo Health Check feature for Cloud Connector/SHM components

## Network ingress & service infrastructure

- **Owner:** [Runway](/handbook/engineering/infrastructure/team/runway/)
- **Themes:**
  - Maintaining Cloudflare Terraform modules for `cloud.gitlab.com` service ingress (routing + rate limiting)
  - Service infrastructure for Cloud Connector backends running on Runway
  - Alerting and incident response for Cloud Connector issues as they relate to above mentioned themes

## Decision chart

The following chart may help guide you to the right team.

```mermaid
flowchart TD
    A[Cloud Connector Question/Issue] --> B{What type of issue?}
    
    B --> C{Related to permissions or licensing}
    B --> D{Related to tokens or signing keys}
    B --> E{Related to Duo configuration & health checking}
    B --> F{Related to infrastructure or network edge}
    
    C --> H{License tiers & add-ons}
    C --> I{Unit Primitive configuration}
    C --> J{Entitlement storage and synchronization}
    
    H --> H1[Fulfillment:Provision]
    I --> I1[Fulfillment:Provision]
    J --> J1[Fulfillment:Provision]
    
    D --> L{Token/key creation and storage}
    D --> M{Token/key rotation/invalidation}
    D --> N{Token/key synchronization}
    
    L --> L1[SSCS:Authentication]
    M --> M1[SSCS:Authentication]
    N --> N1[SSCS:Authentication]
    
    E --> O{Duo Health Check}
    E --> P{Self-hosted models}
    O --> O1[Custom Models]
    P --> O2[Custom Models]
    
    F --> Q{Cloudflare routing & rate limiting}
    F --> R{Runway service deployments}
    
    Q --> Q1[Infra:Runway]
    R --> R1[Infra:Runway]
    
    B --> Z{Something else}
    Z --> slack[Ask in #f_cloud_connector]

    style H1 fill:#e1f5fe
    style I1 fill:#e1f5fe
    style J1 fill:#e1f5fe
    style L1 fill:#fff3e0
    style M1 fill:#fff3e0
    style N1 fill:#fff3e0
    style O1 fill:#f3e5f5
    style O2 fill:#f3e5f5
    style Q1 fill:#e8f5e8
    style R1 fill:#e8f5e8
```
