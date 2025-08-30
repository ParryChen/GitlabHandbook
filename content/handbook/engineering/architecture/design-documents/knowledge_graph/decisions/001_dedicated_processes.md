---
title: "ADR-001: FFI vs Dedicated Process Integration"
owning-stage: "~devops::create"
toc_hide: true
---

## Context

The initial implementation used Foreign Function Interface (FFI) to integrate the
Rust-based Knowledge Graph functionality within the Go-based `gitlab-zoekt-indexer`
service. This approach was chosen to simplify deployment within Omnibus and reduce
operational complexity.

However, after committing to the [segmentation strategy](../../selfmanaged_segmentation/_index.md),
the Omnibus constraints no longer apply to the Knowledge Graph service.

## Problem

The FFI approach presented several challenges:

1. **Querying Complexity**: Knowledge Graph querying requires additional query building,
   connection establishment, and result type mapping, making FFI integration complex
2. **Separation of Concerns**: The Knowledge Graph's increasing complexity for both
   indexing and querying, especially for server-side entities, led to business logic
   being integrated into the Zoekt Indexer project under FFI constraints
3. **Independent Upgrades**: The FFI model requires two upgrade maintenance points
   for any API changes - both the Knowledge Graph repo and the Zoekt indexer repo
4. **Observability**: FFI makes it difficult to monitor and debug the Knowledge Graph
   components independently
5. **Safety Concerns**: Unsafe FFI code poses potential security and stability risks

## Decision

Move away from FFI-based integration and adopt a dedicated process model where:

- Knowledge Graph functionality is encapsulated within its own long-running processes in a separate stateful set
- Services are deployed as "sidecar" containers within the same Kubernetes pod as Zoekt container
- The existing `gitlab-zoekt-indexer` service acts as a proxy which handles
  authentication, processing incoming requests, fetching repository using Gitaly
  and forwarding requests to the Knowledge Graph Service
- Knowledge graph indexing and querying requests are forwarded to dedicated GKG
  service

## Consequences

### Benefits

- Fault Isolation: KG crashes don't affect the Go service
- Independent Lifecycle: Ship, roll back, scale KG without touching Go service
- Better Observability: Dedicated processes expose their own health, metrics, and logs
- Stable API: HTTP/gRPC provides schema validation and versioning
- Testability: Black-box testing directly against KG services

### Concerns

- More complex deployment - instead of deploying single Zoekt service, two
  separate services will be deployed
- Additional complexity in inter-service communication
- Need to build and maintain separate container images
- Different programming language - GKG is written in Rust

## Implementation

This decision was made based on discussion in [issue #168](https://gitlab.com/gitlab-org/rust/knowledge-graph/-/issues/168).

## References

- [Knowledge Graph Server Epic](https://gitlab.com/groups/gitlab-org/-/epics/17518)
- [FFI vs Dedicated Process Discussion](https://gitlab.com/gitlab-org/rust/knowledge-graph/-/issues/168)
- [Segmentation Strategy](../../selfmanaged_segmentation/_index.md)
