---
title: Topology Service - Event Bus
status: proposed
creation-date: "2025-09-01"
authors: [ "@ayufan" ]
coaches: [ ]
dris: [ ]
owning-stage: "~devops::tenant scale"
participating-stages: ["~devops::software_supply_chain_security"]
# Hides this page in the left sidebar. Recommended so we don't pollute it.
toc_hide: true
---

{{< engineering/design-document-header >}}

## Summary

This design describes the Topology Service's Event Bus, which provides secure short-lived message passthrough 
between Cells and cluster-wide notifications using an EventBusService backed by Redis or NATS.

## Motivation

With the introduction of the [Cells Architecture](../cells/_index.md), there is a need for:

- Secure, ephemeral communication between cells for temporary data exchange
- Cluster-wide notifications for operations like deletions that must reach all cells
- Guaranteed delivery mechanisms for critical system events
- Short-lived data storage with automatic expiration (max 60 minutes)

### Goals

- Provide secure message passthrough between cells
- Enable short-lived data storage with automatic expiration (max 60 minutes TTL)
- Support cluster-wide notifications with delivery guarantees
- Enable queueing and event-based communication patterns
- Ensure data isolation and attribution by cell
- Maintain high availability and low latency

### Non-Goals

- Long-term data persistence (use regular databases instead)
- Complex message routing or transformation
- Message ordering guarantees across different message types
- Cross-cell transaction coordination

## Proposal

The Topology Service will include an EventBusService that provides ephemeral storage and messaging capabilities 
with guaranteed delivery for cluster-wide notifications.

### EventBusService Interface

The `EventBusService` is a gRPC service within the Topology Service:

```protobuf
service EventBusService {
  rpc Get(GetRequest) returns (GetResponse);
  rpc Create(CreateRequest) returns (CreateResponse);
  rpc Destroy(DestroyRequest) returns (DestroyResponse);
  rpc Subscribe(SubscribeRequest) returns (stream EventMessage);
  rpc PublishClusterEvent(PublishClusterEventRequest) returns (PublishClusterEventResponse);
}

enum BucketType {
  DEVICE_CODE = 0;
  ID_TOKEN_HANDOFF = 1;
  NOTIFICATION = 2;
}

message GetRequest {
  BucketType bucket_type = 1;
  string bucket_value = 2;
}

message GetResponse {
  bytes data = 1;
  string cell_id = 2;
  int64 created_at = 3;
}

message CreateRequest {
  BucketType bucket_type = 1;
  string bucket_value = 2;
  bytes data = 3;
  int64 ttl_seconds = 4; // Max 3600 seconds (60 minutes)
  bool overwrite = 5;
  string cell_id = 6;
}

message CreateResponse {}

message DestroyRequest {
  BucketType bucket_type = 1;
  string bucket_value = 2;
  string cell_id = 3;
}

message DestroyResponse {}

message SubscribeRequest {
  BucketType bucket_type = 1;
  string pattern = 2;
  string cell_id = 3;
}

message EventMessage {
  BucketType bucket_type = 1;
  string bucket_value = 2;
  bytes data = 3;
  string cell_id = 4;
  int64 timestamp = 5;
  EventType event_type = 6;
}

message PublishClusterEventRequest {
  string event_type = 1;
  bytes data = 2;
  string source_cell_id = 3;
  bool guarantee_delivery = 4;
}

message PublishClusterEventResponse {
  string event_id = 1;
}

enum EventType {
  CREATED = 0;
  UPDATED = 1;
  DELETED = 2;
}
```

### Error Handling

- `Get` returns `NOT_FOUND` gRPC status code if key doesn't exist or has expired
- `Create` returns `ALREADY_EXISTS` if key exists and overwrite=false
- `Create` returns `INVALID_ARGUMENT` if ttl_seconds > 3600
- `Destroy` returns `NOT_FOUND` if key doesn't exist
- All operations include `cell_id` for attribution and security

### Cluster-Wide Notifications

The Event Bus supports guaranteed delivery for critical system events:

- **OAuth Application Deletions**: Notify all cells to clean up associated tokens
- **User Deletions**: Propagate user removal across all cells
- **Configuration Changes**: Broadcast system-wide configuration updates
- **Security Events**: Alert all cells about security incidents

### Implementation Considerations: Redis vs NATS

The exact implementation will be evaluated between Redis and NATS based on operational requirements:

#### Redis Implementation

**Pros:**

- Simple key-value storage with TTL
- Built-in Pub/Sub functionality
- Redis Streams for guaranteed delivery

**Cons:**

- Limited message delivery guarantees
- Single point of failure without clustering
- Memory-based storage limitations

#### NATS Implementation

**Pros:**

- Strong delivery guarantees with JetStream
- Built for distributed messaging
- Lower memory footprint
- Better handling of connection failures

**Cons:**

- Additional operational complexity
- Requires separate storage for key-value operations

#### Hybrid Approach

A potential hybrid approach uses:

- **Redis**: For ephemeral key-value storage (device codes, session tokens)
- **NATS**: For guaranteed cluster-wide event delivery

### Security and Isolation

- All data is attributed to the originating `cell_id`
- Cross-cell access is controlled through the Topology Service's authorization layer
- Data is automatically purged based on TTL (max 60 minutes) to prevent information leakage
- Authentication mechanisms secure the backing store

### Use Cases

#### Device Authorization Flow

OAuth device authorization uses `DEVICE_CODE` bucket type:

1. Application cell creates ephemeral slot with device code as bucket_value
2. User cell retrieves and updates slot with encrypted access token
3. Application cell polls for authorization and cleans up slot

#### Cluster-Wide OAuth Application Deletion

When an OAuth application is deleted:

1. Source cell publishes cluster event with `guarantee_delivery=true`
2. All cells receive deletion notification
3. Each cell cleans up associated tokens and grants
4. Delivery confirmation ensures no cell misses the deletion

#### ID Token Handoff

Cross-cell OAuth authentication transfers use `ID_TOKEN_HANDOFF` bucket type:

1. Source cell completes OAuth flow and creates encrypted identity data in ephemeral storage
2. Target cell receives callback_handoff request with handoff ID and retrieves identity data
3. Target cell establishes user session and automatic cleanup prevents data leakage

## Alternative Solutions

TBD
