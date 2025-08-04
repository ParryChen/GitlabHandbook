---
title: Cloud Connector - Component ownership
---

## Ownership update

The Cloud Connector team was disbanded as of 2025-06-16. Ownership of Cloud Connector components has moved to the following teams:

- [Permissions & entitlements](#permissions--entitlements)
- [Key & token management](#key--token-management)
- [Duo Healthcheck](#duo-healthcheck) 
- [Network ingress & service infrastructure](#network-ingress--service-infrastructure)

We added a [decision chart](#decision-chart) to help find the right team to direct issues and questions to.

### Permissions & entitlements

- **Owner:**  [Fulfillment:Provision](/handbook/engineering/development/fulfillment/provision/)
- **Themes:**
  - Unit Primitive ("cloud entitlements") configuration
  - How these entitlements map to GitLab license tiers and add-ons
  - How this information propagates to and is stored by GitLab instances
  - Alerting and incident response for Cloud Connector issues as they relate to above mentioned themes

### Key & token management

- **Owner:** [SSCS:Authentication](/handbook/engineering/development/sec/software-supply-chain-security/authentication/)
- **Themes:**
  - Token and key creation, storage and distribution
  - Tooling for rotation and invalidation of keys and tokens
  - Mapping of cloud entitlements to token payloads
  - Alerting and incident response for Cloud Connector issues as they relate to above mentioned themes

### Duo Healthcheck

- **Owner:** [Custom Models](/handbook/engineering/ai/custom-models/)
- **Themes:**
  - Implementation of the Duo Health Check feature for Cloud Connector/SHM components

### Network ingress & service infrastructure

- **Owner:** [Runway](/handbook/engineering/infrastructure/team/runway/)
- **Themes:**
  - Maintaining Cloudflare Terraform modules for `cloud.gitlab.com` service ingress (routing + rate limiting)
  - Service infrastructure for Cloud Connector backends running on Runway
  - Alerting and incident response for Cloud Connector issues as they relate to above mentioned themes

### Decision chart

The following chart may help guide you to the right team.

```mermaid
flowchart TD
    A[Cloud Connector Question/Issue] --> B{What type of issue?}
    
    B --> C{Related to permissions\nor licensing}
    B --> D{Related to tokens\nor signing keys}
    B --> E{Related to Duo configuration\n& health checking}
    B --> F{Related to infrastructure\nor network edge}
       
    C --> H1[Fulfillment:Provision]
    D --> L1[SSCS:Authentication]
    E --> O1[Custom Models]    
    F --> Q1[Infra:Runway]

    B --> Z{Something else}
    Z --> Z1[Ask in #f_cloud_connector]
```
