---
title: "AWS Primary Region Selection for Cells Infrastructure"
owning-stage: "~devops::tenant-scale"
group: cells-infrastructure
creation-date: "2025-05-08"
authors: ["@tkhandelwal3"]
coach:
approvers: []
toc_hide: true
---

{{< engineering/design-document-header >}}

## Summary

This ADR documents the decision to use **`us-east-1` (Northern Virginia)** as the primary AWS region for Cells infrastructure based on comprehensive latency testing against the Topology Service hosted in GCP.

## Context

As part of the Cells architecture evolution, we are moving from GCP to AWS for Cells deployment while maintaining critical infrastructure components like the Topology Service in GCP. This cross-cloud architecture requires careful consideration of network latency to ensure optimal performance.

The Topology Service, hosted in GCP, is a critical component that Cells must communicate with for:

- Organization classification and routing
- Cell discovery and health checks
- Configuration management

Given this architecture, the latency between AWS-hosted Cells and the GCP-hosted Topology Service directly impacts:

- User request routing performance
- Overall system responsiveness
- Cell operational efficiency

## Problem Statement

We need to determine the optimal AWS region for hosting Cells that minimizes latency to the Topology Service while considering:

- Network performance and latency characteristics
- Future scalability requirements
- Geographic distribution of traffic
- Disaster recovery capabilities

## Testing Methodology

### Test Infrastructure

- **Load Testing Tool**: k6 with custom scripts for generating consistent load
- **Test Duration**: 5 runs of 360 seconds each per region
- **Virtual Users**: 100 concurrent connections
- **Target Endpoint**: `https://topology-rest.gitlab.net/v1/classify` (Production Topology Service)
- **Instance Type**: `m5a.xlarge` (4 vCPUs, 16GB RAM, up to 10Gbps network)

### Regions Tested

- **us-east-1**: Northern Virginia (geographically closest to GCP us-east1)
- **us-east-2**: Ohio

Note: `us-central-1` does not exist in AWS; only `us-east` and `us-west` regions are available.

### Test Configuration

```javascript
// k6 test configuration
export const options = {
  vus: 100,           // 100 virtual users
  duration: '360s',   // 6 minutes per run
  // Connection reuse enabled due to socket exhaustion issues with noConnectionReuse
};
```

Testing was performed and documented in [GitLab Issue #475 Comment](https://gitlab.com/gitlab-com/gl-infra/tenant-scale/cells-infrastructure/team/-/issues/475#note_2705749726).

## Results

### Latency Measurements

The following results represent the average across 5 test runs for each region:

| Region | Median | P95 | P99.9 | Requests/sec |
|--------|--------|-----|-------|--------------|
| **us-east-1** | 23.608ms | **32.31ms** | **80.88ms** | 3,589/s |
| **us-east-2** | 43.768ms | 51.234ms | 106.462ms | 2,031/s |

> [!note]
> See the complete test data at: <https://gitlab.com/gitlab-com/gl-infra/tenant-scale/cells-infrastructure/team/-/issues/475#note_2705749726>

### Performance Analysis

1. **P95 Latency**: `us-east-1` demonstrates **40% better performance** than `us-east-2`
   - us-east-1: 32.31ms
   - us-east-2: 51.234ms
   - Improvement: ~37% reduction

2. **P99.9 Latency**: `us-east-1` shows **~30% better performance** for tail latencies
   - us-east-1: 80.88ms
   - us-east-2: 106.462ms
   - Improvement: ~24% reduction

3. **Throughput**: `us-east-1` achieved **76% higher request throughput**
   - us-east-1: ~3,589 requests/second
   - us-east-2: ~2,031 requests/second

### Detailed Test Results Summary

#### us-east-1 Performance (5 runs)

- Consistent sub-33ms P95 latency across all runs
- Stable performance with minimal variance
- Average throughput: 3,556-3,684 req/s

#### us-east-2 Performance (5 runs)

- P95 latency consistently above 50ms
- Higher variance between runs
- Average throughput: 2,025-2,040 req/s

## Decision

We will use **`us-east-1` (Northern Virginia)** as the primary region for AWS Cells deployment.

### Rationale

1. **Superior Performance**: 40% better P95 latency ensures better user experience for the majority of requests
2. **Higher Throughput**: 76% higher request processing capability provides better scalability
3. **Geographic Proximity**: Closest AWS region to GCP's us-east1 where Topology Service is hosted
4. **Network Path Optimization**: Shorter network paths between Northern Virginia and GCP's eastern regions
5. **Consistency**: More stable performance characteristics across test runs
