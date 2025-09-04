---
# This is the title of your design document. Keep it short, simple, and descriptive. A
# good title can help communicate what the design document is and should be considered
# as part of any review.
title: Group and project operations and state management
status: ongoing
creation-date: "2025-05-26"
authors: [ "@lohrc", "@rymai" ]
dris: [ "@lohrc", "@rymai" ]
owning-stage: "~devops::runtime"
participating-stages: []
# Hides this page in the left sidebar. Recommended so we don't pollute it.
toc_hide: true
---

{{< engineering/design-document-header >}}

## Summary

This blueprint proposes a unified state management and tracking system for GitLab namespaces (groups and projects), as well as guidelines on making state-related operations asynchronous.
Currently, groups and projects implement state management (deletion, archival, transfer) as separate features with inconsistent data representations and no historical tracking.
The proposed solution introduces a centralized state management system using `namespaces.state` and `namespace_details.state_metadata` to provide consistent state tracking, metadata storage, and historical records across all namespace types.

## Motivation

Groups and Projects currently have inconsistent state management implementations that create several problems:

**Current Issues:**

- No consistency in group state management
- No consistency in project state management
- No consistency between group and project state management
- State in descendants is sometimes inferred from ancestors inconsistently
- No audit trail for state changes. For instance, it's impossible to know when a project was archived, then unarchived, or when a group was transferred from another namespace
- Different data models for similar operations (for example `group_deletion_schedules` vs `projects.marked_for_deletion_at` to track the "scheduled for deletion" state)
- Performance issues with long-running synchronous operations (99.95th percentile: group transfer 51s, project transfer 27s)

**Business Impact:**

- Poor user experience due to inconsistent behavior and bugs
- Poor user experience due to performance bottlenecks causing timeouts
- Increased load on the Support and Engineering teams to resolve operations that failed due to timeouts or bugs
- Difficulty in auditing and compliance
- Maintenance overhead from duplicated and inconsistent code

### Goals

- Establish a unified state management system for all namespace types
- Provide consistent APIs and behavior across groups and projects
- Enable audit trail for state changes
- Improve performance by making appropriate operations asynchronous
- Support metadata tracking (who initiated actions, error states, inheritance)
- Reduce code duplication and maintenance overhead
- Enable better observability and debugging capabilities

### Non-Goals

- Complete rewrite of existing functionality (iterative migration approach)
- Changes to user-facing APIs or UI in the initial implementation
- Migration of non-state related group/project consolidation work
- Performance optimizations unrelated to state management

## Proposal

Introduce a centralized namespace state management system and asynchronous operation guidelines.

### Core State Model

**New Attributes:**

- `namespaces.state` (SMALLINT) - State identifier
- `namespace_details.state_metadata` (JSONB) - Associated metadata

**State Metadata Structure:**

```json
{
  "last_updated_at": "2025-05-26T10:00:00Z",
  "last_changed_by_user_id": 12345,
  "last_error": "Transfer failed: insufficient permissions"
}
```

### State definitions

| State Integer | State Name | Description |
|----------|------------|-------------|
| 0 | ancestor_inherited | State inherited from ancestor (or normal operational state) |
| 1 | archived | Archived but recoverable |
| 2 | deletion_scheduled | Marked for deletion with a grace period |
| 3 | creation_in_progress | Currently being created |
| 4 | deletion_in_progress | Currently being deleted |
| 5 | transfer_in_progress | Currently being transferred |

### State transitions

```mermaid
stateDiagram-v2
    direction LR
    ai: ancestor_inherited
    ar: archived
    ds: deletion_scheduled
    cip: creation_in_progress
    dip: deletion_in_progress
    tip: transfer_in_progress
    [*] --> ai
    [*] --> cip
    note right of cip
        Temporary state while operation is in progress
    end note
    cip --> ai
    note right of ai
        Permanent state until human action
    end note
    ai --> ar: archive
    note right of ar
        Permanent state until human action
    end note
    ar --> ai: unarchive
    ar --> ds: schedule_deletion
    ds --> ai: restore
    note right of ds
        Temporary state until operation starts
    end note
    ai --> ds: schedule_deletion
    note right of dip
        Temporary state while operation is in progress
    end note
    ds --> dip: delete_immediately
    note right of tip
        Temporary state while operation is in progress
    end note
    ai --> tip: transfer_start
    tip --> ai: transfer_done
    ai --> [*]
    dip --> [*]
```

### Asynchronous operation guidelines

Operations must be asynchronous if they meet any of the following criteria:

- P99.95 performance exceeds 10 seconds
- Operation involves cascading changes to descendants
- Operation requires external service calls or integrations
- Operation involves bulk database writes, deletes, or migrations
- Risk of creating database locks that affect concurrent operations
- Memory-intensive operations that could impact system resources

#### Implementation requirements

All asynchronous operations must provide:

- State transition to appropriate `_in_progress` state
- Immediate acknowledgment of the successful request and ongoing operation
- Progress indicators where technically feasible
- Completion notifications through appropriate channels (activity, notification center, email)
- Comprehensive error handling with user-facing error messages
- Rollback capabilities for failed operations

#### Current operations requiring async implementation

Based on current performance metrics:

- Group transfers (P99.95: 51s) - Priority 1
- Project transfers (P99.95: 27s) - Priority 1
- [Upcoming group archiving](https://gitlab.com/groups/gitlab-org/-/epics/15019)

## Design and implementation details

See decisions [001: Unified State Management System](decisions/001_unified_state_management.md), [003: State Inheritance Model](decisions/003_state_inheritance_model.md),
and  [004: State Changes Audit Integration](decisions/004_state_changes_audit_integration.md).

### Migration strategy

**Iteration 1: Infrastructure setup**

- Add `state` column to `namespaces`

**Iteration 2: Make transfer async**

- Add `Namespaces::Stateful` concern
- Make group/project transfer async by taking advantage of the new `transfer_in_progress` state
- Show a "Transfer in progress" badge in the UI as an MVC

**Iteration 3: `deletion_scheduled` state migration**

**Iteration 4: `deletion_in_progress` state migration**

**Iteration 5: `archived` state migration**

**Iteration 6: Legacy cleanup**

- Remove legacy state columns/tables
- Update documentation
- Performance optimization

### Performance considerations

**Asynchronous operations:**

- Group transfers (P1 priority - currently 51s at 99.95th percentile)
- Project transfers (P1 priority - currently 27s at 99.95th percentile)
- Large group archival operations

**Optimization strategies:**

- Reduced database writes by not propagating state to descendants and using state inheritance through ancestor lookup
- Database indexes on `state` and related columns

## Alternative solutions

The proposed solution balances complexity with benefits, providing immediate improvements while enabling future enhancements,
but the following alternative solutions were also considered.

### Alternative 1: Separate state tables per type

**Pros:**

- Clear separation of concerns
- Type-specific optimizations possible

**Cons:**

- Maintains current inconsistency
- Duplicated logic and maintenance overhead
- No unified querying capabilities

### Alternative 2: Event sourcing approach

**Pros:**

- Complete audit trail
- Time-travel capabilities
- Excellent for compliance

**Cons:**

- Significant complexity increase
- Performance overhead for simple state queries
- Steep learning curve for team

### Alternative 3: Do nothing

**Pros:**

- No development effort required
- No migration risks

**Cons:**

- Performance issues persist (P1 transfer operations)
- Inconsistency continues to create bugs
- Technical debt accumulates
- Poor user experience remains

## Metrics and success criteria

**Performance targets:**

- Reduce P99.95 group transfer time from 51s to <10s
- Reduce P99.95 project transfer time from 27s to <5s
- Maintain deletion operation performance (<2s for scheduling)

**Quality metrics:**

- Zero state inconsistency bugs after full migration
- 100% audit event coverage for state changes
- Unified test coverage across all namespace types

**Developer experience:**

- Single API for all state management operations
- Consistent behavior documentation
- Reduced code duplication (target: 50% reduction in state-related code)

## Decisions

- [001: Unified State Management System](decisions/001_unified_state_management.md)
- [002: Asynchronous Operations Guidelines](decisions/002_asynchronous_operations.md)
- [003: State Inheritance Model](decisions/003_state_inheritance_model.md)
- [004: State Changes Audit Integration](decisions/004_state_changes_audit_integration.md)

## Risks and mitigations

**Risk: Data migration complexity**

- *Mitigation:* Iterative approach with rollback capabilities, extensive testing

**Risk: Performance impact during migration**

- *Mitigation:* Ancestor lookup is similar to the status quo, feature flags, monitoring

**Risk: API breaking changes**

- *Mitigation:* Maintain backward compatibility, versioned APIs

**Risk: State consistency issues**

- *Mitigation:* Bidirectional synchronization during transition, validation checks
