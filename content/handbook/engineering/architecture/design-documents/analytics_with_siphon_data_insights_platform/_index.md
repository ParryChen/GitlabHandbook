---
# This is the title of your design document. Keep it short, simple, and descriptive. A
# good title can help communicate what the design document is and should be considered
# as part of any review.
title: Real Time Analytics with Siphon and Data Insights Platform
status: proposed
creation-date: "2025-07-22"
authors: [ "@arun.sori" ]
coaches: [ "@aheygi" ]
dris: [ "", "" ]
owning-stage: "~group::platform insights"
participating-stages: []
# Hides this page in the left sidebar. Recommended so we don't pollute it.
toc_hide: true
---
<!-- Design Documents often contain forward-looking statements -->
<!-- vale gitlab.FutureTense = NO -->

<!-- This renders the design document header on the detail page, so don't remove it-->
{{< engineering/design-document-header >}}

<!--
Don't add a h1 headline. It'll be added automatically from the title front matter attribute.

For long pages, consider creating a table of contents.
-->

## Summary

Within ~group::platform insights we have been building foundational blocks like [Siphon](https://gitlab.com/gitlab-org/analytics-section/siphon) that aims to unlock real time analytics on data generated across Gitlab in a consistent and performant manner.

<!-- TODO: specify scale at which this will be applicable at -->

This proposal aims to outline design and recommended patterns for implmentations that can come together using the foundational pieces to solve our analytical use cases at _scale_.
It does so using an existing use case to serve as an example and dig into future possibilities.

Several of the blocks like [Siphon](/handbook/engineering/architecture/design-documents/siphon) or [Data Insights Platform(DIP)](/handbook/engineering/architecture/design-documents/data_insights_platform) have their own blueprints regarding partiular details on their design which should be referenced separately.

<!--
Content to be written
> we can draft it by starting from an existing use case that we are currently working on like the internal first analytics and how our platform solves this.
> describes a technical vision, a set of principles and key architectural decisions that will guide implementation, as we move forward. It acts as guardrails to keep team aligned

-->
## Motivation

The motivation behind building the foundational blocks stem from our work within the [Product Usage Data Unification Effort](https://internal.gitlab.com/handbook/product-usage-data-architecture/) wherein we established a need for [unification](https://gitlab.com/groups/gitlab-org/architecture/gitlab-data-analytics/-/epics/3) of all our current multiple ways of collecting, synchronizing and querying analytical data generated across GitLab into a cohesive abstraction.

While we have successfully built individual components like Siphon for real-time data replication, teams across GitLab still lack clear patterns and examples for combining these pieces into production-ready analytical solutions.

This blueprint addresses the gap between having foundational components and enabling teams to build real-time analytical features efficiently.

An established set of recommended architectural patterns and demonstrating them through a concrete implementation should accelerate the adoption of our unified data platform and provide teams with
proven blueprints for building scalable analytical workloads.

### Goals

* Define architectural patterns for real-time analytics using Siphon, DIP and ClickHouse
* Establish reusable components and best practices for teams building analytical features
* Demonstrate the pattern through a concrete implementation (internal-first analytics use case)
* Create a foundation for migrating existing analytical workloads to the unified platform

<!-- TODO: maybe remove these -->
#### Success Metrics:

* Reduction in time-to-market for new analytical features (target: 50% faster development cycles)
* Improved query performance for analytical workloads (target: sub-second response times for most queries)
* Decreased operational overhead through infrastructure consolidation
* Increased developer satisfaction with analytics development experience

<!-- TODO: maybe remove these -->
#### Secondary Opportunities:

* Establish GitLab as a platform that provides comprehensive real-time insights to customers
* Create opportunities for advanced AI/ML features built on real-time data
* Enable new business models through detailed usage analytics and insights

### Non-Goals

* Detailed implementation specifications for individual components (covered in separate blueprints)
* Migration strategies for existing production analytical workloads
* Data governance and privacy compliance frameworks (separate initiative)

## Proposal
<!--
concrete writing Blocks:
* start with laying down internal Analytics use case, define it first
* _maybe_ drawing parrallels with other use cases
* Pick up each component one by one to show its detail
* Siphon and ClickHouse
1. Replicate specific tables via siphon using NATS to individual ClickHouse tables.
2. Definition of MVs that brings columns together into a analytics-optimized table.
3. LR that keeps tables up to date.
4. The "refresh" feature that ensures our analytics optimized MVs are up to date.
* Query API in DIP / direct rails access / GLQL
-->

This blueprint proposes **standardized architectural patterns** for building real-time analytics features at scale using our foundational data platform components: Siphon, NATS, ClickHouse, and Data Insights Platform(DIP).
Rather than each team solving data replication and analytics independently, we establish proven patterns that can be replicated across GitLab.

### Reference Use Case: Issue and Value Stream Analytics

We will demonstrate these patterns through GitLab's analytics use cases, which provides real-time insights into our own development workflows and productivity metrics.
Also we will be targeting these use cases for our [internal use](https://gitlab.com/groups/gitlab-org/architecture/gitlab-data-analytics/-/epics/57) at first, but it is possible to further extend these to external customers as well.

This covers metrics from [Value Stream Analytics](https://docs.gitlab.com/user/group/value_stream_analytics/), specifically:
* Group Contributions
* Work item aggregations (counts, opened/closed in the given time range, lead times)
* MR rate

and also metrics from [Issue Analytics](https://docs.gitlab.com/user/group/issues_analytics/), such as:
* Opened/closed issues in the given time range, filterable by authors, labels etc.

<!-- TODO: Add specific details about what internal analytics covers:
- What are the performance requirements (query latency, data freshness)?
-->

#### Requirements:

- Offer consistent functionality as available via PostgreSQL
- Improve query performance for interactive dashboards (sub-second to 5 seconds)
- Data freshness within minutes of source changes
- Real-time visibility into work item lifecycle (creation, updates, completion)

<!-- TODO: Are there other specific use cases we should call out that would benefit from this pattern?

**Parallel Use Cases:**
This pattern applies broadly to other analytical needs across GitLab:
- Usage-based billing analytics for customer consumption tracking
- Observability data correlation (metrics, traces, logs with business events)
- Security analytics for threat detection and compliance reporting
- Customer success insights for product adoption and health scoring
-->

### Architectural Components

![Overview of the components](/images/engineering/architecture/design-documents/analytics_with_siphon_data_insights_platform/PG_Siphon_NATS.png)

#### 1. Data Ingestion with Siphon

**Pattern**: Selective table replication from PostgreSQL to ClickHouse via Siphon and NATS streams

- Siphon replicates specific tables data (`issues`, `merge_requests`, `issue_assignees`, `label_links`, `audit_events`) as Logical Replication (LR) Events to dedicated NATS subjects
- NATS provides ordering guarantees and durability for change events
- Each replicated table maps to a corresponding ClickHouse table with an identical schema
- ClickHouse consumer reads the LR events from NATS and converts them into applicable rows which are inserted in batches

Note that consumers will ignore the columns from the events that they don't know about so it is important to keep the clickhouse schema in sync. See this [decision](https://gitlab.com/gitlab-org/architecture/gitlab-data-analytics/design-doc/-/blob/master/decisions/009_downstream_db_schema_management.md?ref_type=heads) for more details.


##### How to enable replication with siphon and enable querying from DIP/ClickHouse

Steps for including respective Gitlab tables for replication via Siphon and available for querying:

0. Recognize the tables that should be optimized for analytical use cases
1. Add tables configuration to siphon
2. Define correspoding schema for the tables in ClickHouse
3. Define queries by applying the patterns that reflects the usage of the data
4. Query the data available on ClickHouse

#### 2. Analytics-Optimized Storage with Materialized Views

**Pattern**: Transform normalized data into analytics-optimized structure

As the schema in ClickHouse are identical to Postgres version at first, we often need to move the data via [materialized views](https://clickhouse.com/docs/materialized-view/incremental-materialized-view) to a more de-normalized and analytics friendly schema.

Materialized View Strategy:
1. Raw Data Tables: Direct replicas from PostgreSQL maintain referential integrity
2. Denormalized Views: Join related tables into analysis-friendly structures
3. Aggregated Views: Pre-compute common metrics and time-series data

Key thing to note about the [materialized views](https://clickhouse.com/docs/materialized-view/incremental-materialized-view) here is that they should be think of as insert triggers which only operate on the incoming block of data on which they are defined.

Specific definitions will depend on the underlying schema but we have compiled few optimizations for improved reference lookups via filters like namespaces and projects.

First of these optimization is **improved hierarchical lookup** for gitlab data like merge requests, issues, vulerabilities etc. See this [blueprint]() for more details.

In short each row is attached with a `traversal_path`  which contains all ancestors for the given namespace record. This improves lookups for specific projects, namespaces or groups significantly.

For example `traversal_path='1/9970/55154808/95754906/'` for [Siphon]() project.

A concrete example of filtering issues down to a particular user:

```sql
CREATE TABLE namespace_traversal_paths(
  `id` Int64 DEFAULT 0,
  `traversal_path` String DEFAULT '0/',
  `version` DateTime64(6, 'UTC') DEFAULT now(),
  `deleted` Bool DEFAULT false
)
ENGINE = ReplacingMergeTree(version, deleted)
ORDER BY id
SETTINGS index_granularity = 512; -- optimize single-row value lookups

CREATE MATERIALIZED VIEW namespace_traversal_paths_mv TO namespace_traversal_paths
(
    `id` Int64,
    `traversal_path` String,
    `version` DateTime64(6, 'UTC'),
    `deleted` Bool
)
AS SELECT
    id,
    -- concat organization_id and the traversal_ids array
    if(length(traversal_ids) = 0, concat(toString(ifNull(organization_id, 0)), '/'), concat(toString(ifNull(organization_id, 0)), '/', arrayStringConcat(traversal_ids, '/'), '/')) AS traversal_path,
    _siphon_replicated_at AS version,
    _siphon_deleted AS deleted
FROM gitlab_clickhouse_development.siphon_namespaces

CREATE TABLE IF NOT EXISTS hierarchy_issues
(
        traversal_path String,
        id Int64,
        title Nullable(String),
        author_id Nullable(Int64),
        ...
        version DateTime64(6, 'UTC') DEFAULT now(),
        deleted Bool DEFAULT FALSE
)
ENGINE = ReplacingMergeTree(version, deleted)
PRIMARY KEY (traversal_path, id);

CREATE MATERIALIZED VIEW hierarchy_issues_mv TO hierarchy_issues
AS WITH
    cte AS
    (
        SELECT *
        FROM siphon_issues
    ),
    namespace_paths AS
    (
        -- look up `traversal_path` values
        SELECT
            id,
            traversal_path
        FROM namespace_traversal_paths
        WHERE id IN (
            SELECT DISTINCT namespace_id
            FROM cte
        )
    )
SELECT
    -- handle the case where namespace_id is null
    multiIf(cte.namespace_id != 0, namespace_paths.traversal_path, '0/') AS namespace_path,
    cte.id Int64,
    cte.title,
    cte.author_id,
    cte.project_id,
    ...
    cte._siphon_replicated_at AS version,
    cte._siphon_deleted AS deleted
FROM cte
LEFT JOIN namespace_paths ON namespace_paths.id = cte.namespace_id

SELECT *
FROM hierarchy_issues
WHERE
  startsWith(traversal_path, '1/9970/') AND
  author_id = 4156052
ORDER BY created_at, id
LIMIT 20;
```

```plaintext
20 rows in set. Elapsed: 0.034 sec. Processed 780.83 thousand rows
```

Additional optimization can be done to improve a particular lookup e.g. for `author_id`, by adding [data skipping indexes](https://clickhouse.com/docs/optimize/skipping-indexes).

```sql
ALTER TABLE hierarchy_issues ADD INDEX idx_author_id author_id TYPE set(1000) GRANULARITY 1;
```

This reduces the number of processed rows.

```plaintext
20 rows in set. Elapsed: 0.022 sec. Processed 421.14 thousand rows
```

<!-- TODO: Provide specific examples:
- How do we handle late-arriving data?
- What are the refresh strategies and performance characteristics?
-->

#### 3. Data Consistency with Refresh Mechanisms in Siphon

**Pattern**: Automated systems ensure data remains current and consistent via Materialized views and Siphon

Refresh Architecture:
- Change Detection: Recognize source tables that see updates via materialized views
- Dependency Tracking: Manage refresh order based on dependencies in Siphon config and trigger re-inserts on changes

While the replication streams correctly mirrors the updates, it does only for the normalized versions of the configured tables. As we move to de-normalize the tables for analytical purposes, separate efforts have to be made to make sure that designed tables remains consistent with updates. See [issue](https://gitlab.com/gitlab-org/analytics-section/siphon/-/issues/148) for more details.

This is better illustrated via an example:

![Issue-> Assignee->Work Items Overview](/images/engineering/architecture/design-documents/analytics_with_siphon_data_insights_platform/siphon_issue.png)

In this example, the hierarchy_work_items pulls `id` via a MV on `siphon_issues` and also assignees using JOINs on the source table.

However, when a related table like `siphon_issue_assignees` change, those changes are not automatically reflected in `hierarchy_work_items` because the MV can only listens to changes on its source table `siphon_issues`.

Siphon solves this problem by introducing a mechanism that automatically re-inserts a row in the final table by tracking updates on its depenedent table.

It is controlled via configuration:

```yaml
clickhouse:
  host: localhost
  ...
  refresh_on_change:
    - stream_identifier: siphon_issue_assignees # which stream to trigger refresh
      filters: # optional, filter for specific events
        - column: target_type
          value: Issue
      target_keys: # foreign key value columns within the current stream
        - target_id
      target_stream_identifier: 'siphon_issues' # which stream to submit the refresh package
      source_keys:
        - id
```


##### How it works (WIP, to be re-worded)
When we receive a change event on the issue_assignees subject, the ClickHouse consumer:

Inserts the rows into siphon_issue_assignees as usual.
Before acknowledging the message, it emits a logical replication event to the issues subject with a special event type (e.g., type = 2).
This event only contains the primary key values for the related parent rows.

The goroutine processing the issues subject picks up this event.
      It recognizes the special type.
      For each primary key:
      It selects the latest row from siphon_issues.
      It re-inserts that row with a new version value.

As a result, the hierarchy_work_items MV sees an update for the parent row, triggering a fresh JOIN — so labels and assignees stay in sync.

#### 4. Consistent access optimized tables (WIP, to be re-worded)

In ClickHouse materialized views act as an INSERT trigger. For all Siphon tables we use the ReplacingMergeTree engine where row updates would also arrive as INSERT statements.
This can cause data consistency issues in case we use a materialized view to optimize for a different table access method.

Example
Source table:

```sql
      CREATE TABLE IF NOT EXISTS siphon_label_links
      (
        id Int64,
        label_id Nullable(Int64),
        target_id Nullable(Int64),
        target_type Nullable(String),
        created_at DateTime64(6, 'UTC') DEFAULT now(),
        updated_at DateTime64(6, 'UTC') DEFAULT now(),
        _siphon_replicated_at DateTime64(6, 'UTC') DEFAULT now(),
        _siphon_deleted Bool DEFAULT FALSE
      )
      ENGINE = ReplacingMergeTree(_siphon_replicated_at, _siphon_deleted)
      PRIMARY KEY id
```

MV table, optimizing access via target_id:

```sql
      CREATE TABLE IF NOT EXISTS work_item_label_links
      (
        id Int64,
        label_id Int64,
        target_id Int64,
        created_at DateTime64(6, 'UTC'),
        updated_at DateTime64(6, 'UTC'),
        version DateTime64(6, 'UTC') DEFAULT now(),
        deleted Bool DEFAULT FALSE
      )
      ENGINE = ReplacingMergeTree(version, deleted)
      PRIMARY KEY (target_id, label_id, id)
```
When the target_id value (old: 1, new: 2) of a label_links record with id=2 in PostgreSQL changes, the change would be properly applied on the source table.
In the work_item_label_links we would end up with the old row and the new row. No deduplication would happen.
Proposal

Rework the ClickHouse consumer to handle inserts and updates: instead of inserting a new row version, we should insert 2 rows (delete+insert).
      Locate the most recent row via the primary keys and re-insert them with the delete flag set to true.

This would "cascade" delete the row in downstream materialized views where different primary key configuration is used.

      Insert the row.

#### 5. Query Interface Options

**Pattern**: Multiple access patterns for different use cases and consumers

**Access Methods:**
1. **DIP GraphQL API**: Unified, secure access for application features
2. **Direct ClickHouse**: High-performance queries for dashboards and reports
3. **GLQL Integration**: Future GitLab Query Language support for advanced analytics

<!-- TODO: Define:
- When should teams use each access method?
- What are the security and authorization patterns?
- How do we handle query optimization and caching?
- What are the rate limiting and resource management strategies?
-->

### Implementation Phases

**Phase 1: Foundation** (Current)
- Siphon replication for core tables
- Basic ClickHouse table structures
- Initial materialized views for key metrics

**Phase 2: Production Readiness**
- Automated refresh mechanisms
- Monitoring and alerting
- Performance optimization

**Phase 3: Platform Expansion**
- DIP GraphQL integration
- Additional use case implementations
- Documentation and developer tooling

<!-- TODO: Add timeline estimates and success criteria for each phase -->

### Pros and Cons

**Advantages:**
- **Reusable Patterns**: Standardized approach reduces development time for new analytical features
- **Real-time Performance**: Sub-second queries on large datasets through ClickHouse optimization
- **Operational Efficiency**: Single platform reduces infrastructure complexity
- **Scalability**: Architecture designed for GitLab.com scale requirements

**Trade-offs:**
- **Complexity**: Requires understanding multiple technologies (NATS, ClickHouse, Siphon)
- **Data Consistency**: Eventually consistent model may not suit all use cases
- **Resource Requirements**: ClickHouse infrastructure needs significant compute/storage resources
- **Learning Curve**: Teams need training on new patterns and technologies

<!-- TODO: Are there other significant pros/cons we should highlight? -->



## Design and implementation details

<!--
This section should contain enough information that the specifics of your
change are understandable. This may include API specs (though not always
required) or even code snippets. If there's any ambiguity about HOW your
proposal will be implemented, this is the place to discuss them.

If you are not sure how many implementation details you should include in the
document, the rule of thumb here is to provide enough context for people to
understand the proposal. As you move forward with the implementation, you may
need to add more implementation details to the document, as those may become
valuable context for important technical decisions made along the way. A
document is also a register of such technical decisions. If a technical
decision requires additional context before it can be made, you probably should
document this context in a document. If it is a small technical decision that
can be made in a merge request by an author and a maintainer, you probably do
not need to document it here. The impact a technical decision will have is
another helpful information - if a technical decision is very impactful,
documenting it, along with associated implementation details, is advisable.

If it's helpful to include workflow diagrams or any other related images.
Diagrams authored in GitLab flavored markdown are preferred. In cases where
that is not feasible, images should be placed under `images/` in the same
directory as the `index.md` for the proposal.
-->

## Alternative Solutions

<!--
It might be a good idea to include a list of alternative solutions or paths considered, although it is not required. Include pros and cons for
each alternative solution/path.

"Do nothing" and its pros and cons could be included in the list too.
-->
