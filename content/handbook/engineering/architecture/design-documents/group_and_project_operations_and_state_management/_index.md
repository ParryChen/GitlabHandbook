---
# This is the title of your design document. Keep it short, simple, and descriptive. A
# good title can help communicate what the design document is and should be considered
# as part of any review.
title: Group and project operations and state management
status: ongoing
creation-date: "2025-05-26"
authors: [ "@lohrc", "@rymai" ]
dris: [ "@lohrc", "@rymai" ]
owning-stage: "~devops::tenant scale"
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

### Database layer

**Phase 1: Add new columns and indices**

```ruby
class AddStateToNamespaces < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  disable_ddl_transaction!

  def change
    add_column :namespaces, :state, :smallint
  end
end

class AddStateMetadataToNamespaceDetails < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  disable_ddl_transaction!

  CONSTRAINT_NAME = 'check_namespace_details_state_metadata_is_hash'

  def up
    with_lock_retries do
      add_column :namespace_details, :state_metadata, :jsonb, default: {}, null: false
    end

    add_check_constraint :namespace_details, "(jsonb_typeof(state_metadata) = 'object')", CONSTRAINT_NAME
  end

  def down
    remove_check_constraint :namespace_details, CONSTRAINT_NAME

    with_lock_retries do
      remove_column :namespace_details, :state_metadata
    end
  end
end

class AddIndexToStateOnNamespaces < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  disable_ddl_transaction!

  INDEX_NAME = 'index_namespaces_on_state'

  def up
    add_concurrent_index :namespaces, :state, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :namespaces, INDEX_NAME
  end
end
```

**Phase 2: Audit events integration**

State changes will be tracked through GitLab's existing audit events system rather than a separate table. This provides:

- Consistent audit trail with other GitLab operations
- Built-in compliance and security features
- Unified audit log viewing and filtering
- Existing retention and export capabilities

### Model layer

**New Concern: `Namespaces::Stateful`**

```ruby
module Namespaces
  module Stateful
    extend ActiveSupport::Concern
    included do
      STATES = {
        ancestor_inherited: 0,
        archived: 1,
        deletion_scheduled: 2,
        creation_in_progress: 3,
        deletion_in_progress: 4,
        transfer_in_progress: 5
      }.with_indifferent_access.freeze

      state_machine :state, initial: :ancestor_inherited, initialize: false do
        event :creation_done do
          transition creation_in_progress: :ancestor_inherited
        end

        event :archive do
          transition [:ancestor_inherited] => :archived
        end

        event :unarchive do
          transition archived => :ancestor_inherited
        end

        event :schedule_deletion do
          transition [:ancestor_inherited, :archived] => :deletion_scheduled
        end

        event :restore do
          transition deletion_scheduled => :ancestor_inherited
        end

        event :deletion_start do
          transition deletion_scheduled => :deletion_in_progress
        end

        event :transfer_start do
          transition ancestor_inherited: :transfer_in_progress
        end

        event :transfer_done do
          transition transfer_in_progress: :ancestor_inherited
        end

        # Validation guards to prevent inconsistent state updates
        before_transition any => :deletion_scheduled do |namespace|
          if namespace.has_archived_ancestor?
            raise StateMachine::InvalidTransition, "Cannot schedule deletion when ancestor is archived"
          end
        end

        before_transition any => :archived do |namespace|
          if namespace.has_deletion_scheduled_ancestor?
            raise StateMachine::InvalidTransition, "Cannot archive when ancestor is scheduled for deletion"
          end
        end

        after_transition any => any do |namespace, transition|
          namespace.run_after_commit do
            # Create audit event for state change
            AuditEventService.new(
              namespace.state_metadata['last_changed_by_user_id'],
              namespace,
              {
                action: :namespace_state_changed,
                custom_message: "Namespace state changed from #{transition.from} to #{transition.to}",
                target_details: namespace.full_path
              }
            ).for_namespace.security_event
          end
        end

        state :ancestor_inherited, value: STATES[:ancestor_inherited]
        state :archived, value: STATES[:archived]
        state :deletion_scheduled, value: STATES[:deletion_scheduled]
        state :creation_in_progress, value: STATES[:creation_in_progress]
        state :deletion_in_progress, value: STATES[:deletion_in_progress]
        state :transfer_in_progress, value: STATES[:transfer_in_progress]
      end
    end

    class_methods do
      def non_inheritable_state?(state)
        [:creation_in_progress, :deletion_in_progress, :transfer_in_progress].include?(state)
      end
    end

    def effective_state
      return state if state.present? && state != :ancestor_inherited

      # When state is nil, lookup first ancestor with a state
      ancestors.where.not(state: nil).first&.state || :active
    end

    def change_state!(new_state, changed_by_user:)
      self.state = new_state

      namespace_details.state_metadata = {
        last_updated_at: Time.current,
        last_changed_by_user_id: changed_by_user.id
      }.compact

      save!
    end

    def state_metadata
      namespace_details&.state_metadata || {}
    end

    def has_archived_ancestor?
      ancestors.where(state: STATES[:archived]).exists?
    end

    def has_deletion_scheduled_ancestor?
      ancestors.where(state: STATES[:deletion_scheduled]).exists?
    end
  end
end
```

**State inheritance and lookup**

When a namespace's `state` is `nil`, the effective state is determined by looking up the hierarchy to find the first ancestor with a defined state. A `nil` state is equivalent to the `ancestor_inherited` state, providing a useful fallback until existing namespaces are backfilled. This eliminates the need to propagate state changes to all descendants, reducing database writes and improving performance.

### Migration strategy

**Iteration 1: Infrastructure setup**

- Add `state` column to `namespaces`
- Add `Namespaces::Stateful` concern

**Iteration 2: Make transfer async**

- Make group/project transfer async by taking advantage of the new `transfer_in_progress` state
- Show a "Transfer in progress" badge in the UI as an MVC

**Iteration 3: State inheritance and validation**

- Implement state inheritance lookup logic
- Add state transition validation checks
- Integrate audit events for state changes

**Iteration 4: Backfill historical data**

- Backfill `state` from legacy columns/tables for direct state assignments only
- Data validation and cleanup

**Iteration 5: Feature migration**

- Replace legacy state checks with new system
- Update controllers and services
- Maintain backward compatibility

**Iteration 6: Legacy cleanup**

- Remove legacy state columns/tables
- Update documentation and tests
- Performance optimization

### Performance considerations

**Asynchronous operations:**

- Group transfers (P1 priority - currently 51s at 99.95th percentile)
- Project transfers (P1 priority - currently 27s at 99.95th percentile)
- Large group archival operations

**Optimization strategies:**

- State inheritance through ancestor lookup eliminates need for descendant propagation
- Background job processing for heavy operations
- Caching for frequently accessed state information
- Database indexes on `state` and related columns
- Reduced database writes by not propagating state to descendants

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

## Risks and mitigations

**Risk: Data migration complexity**

- *Mitigation:* Iterative approach with rollback capabilities, extensive testing

**Risk: Performance impact during migration**

- *Mitigation:* Background migrations, feature flags, monitoring

**Risk: API breaking changes**

- *Mitigation:* Maintain backward compatibility, versioned APIs

**Risk: State consistency issues**

- *Mitigation:* Bidirectional synchronization during transition, validation checks
