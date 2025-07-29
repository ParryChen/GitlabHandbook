---
title: Batched Background operations
status: proposed
creation-date: "2025-07-16"
authors: [ "@praba.m7n", "@morefice" ]
coaches: [  ]
dris: [ "@alexives" ]
owning-stage: "~devops::data access"
participating-stages: []
toc_hide: true
---

<!-- Design Documents often contain forward-looking statements -->
<!-- vale gitlab.FutureTense = NO -->

<!-- This renders the design document header on the detail page, so don't remove it-->
{{< engineering/design-document-header >}}

## Summary

Create a framework to do Batched Background data Operations (BBO). It can be used (triggered) from anywhere in the application, should be aware
of the database health to not overload it and should be able to track its progress and retry any failed operations.

## Motivation

There are many places (Sidekiq service, Cronjobs, etc.,) in the application from where we tend to do large data operations, by simply batching over the records
and performing some action(s). Such operations can result in degraded database performance, as it often touches huge amount
of records without proper measures implemented to avoid overloading the Db.

[BBM (Batched Background Migrations)](https://docs.gitlab.com/development/database/batched_background_migrations/) is a matured framework used widely to do such large data operations, it has in-built
[throttling](https://docs.gitlab.com/development/database/batched_background_migrations/#throttling-batched-migrations) and [retry](https://docs.gitlab.com/development/database/batched_background_migrations/#job-retry-mechanism) mechanisms, but it
can only be enqueued from regular rails migrations.

So it is natural to adopt the existing BBM framework's working parts to make general purpose batched data operations safe and maintainable.

### Goal and proposal

We do not want to mix BBO with BBM framework (underlying tables/modules) for following reasons:

1. BBM related tables have details not useful for Batched Background Operations (BBOs), example: `batched_background_migrations.queued_migration_version` column and other
migration specific tools
2. To [avoid STI](https://docs.gitlab.com/development/database/single_table_inheritance).
3. To not intervene logic in BBM framework to accomodate BBOs and then hide them from Admin UIs and other places.
4. BBMs are not triggered by user action, so the growth of the tables tend to be in control unlike BBOs.

So we want to develop a new framework for batched background data operations by (re)using BBM modules.

### Non-Goals

This will only support data operations which batches using existing [BBM strategies](https://gitlab.com/gitlab-org/gitlab/blob/dcca730e20427a33a49220930c298632fd1e18db/lib/gitlab/background_migration/batching_strategies/).

Example: [Todos::DeleteAllDoneWorker](https://gitlab.com/gitlab-org/gitlab/-/blob/2852f2f817e9ac70a0d733484b2433cb2ed2bfc0/app/workers/todos/delete_all_done_worker.rb) can be supported but [Ci::DestroyOldPipelinesWorker](https://gitlab.com/gitlab-org/gitlab/-/blob/63f878e8e793ecdcfc60a059c12e2e4cb46ff467/app/workers/ci/destroy_old_pipelines_worker.rb) can not be, because the latter
uses Redis cache to get the next item in the batch.

## Design and implementation details

Similar to `Database::BatchedBackgroundMigrationWorker` cron, `Database::BatchedBackgroundOperationWorker` will run every minute,
which will process any newly added `batched_background_operations`.

Common methods will be pulled out from modules/classes in [workers/database/batched_background_migration](https://gitlab.com/gitlab-org/gitlab/blob/676e40c4dfa0071d4931b25ddbaf1375e59baeb0/app/workers/database/batched_background_migration/)
to reuse them in BBO framework.

### Database design

#### batched_background_operations

New operations will be created in `batched_background_operations` table. It has ['active', 'paused', 'failed', 'finished'] statuses and below partitions.

1. batched_background_operations_executable (active or paused)
2. batched_background_operations_failed
3. batched_background_operations_finished

Ideally we want `batched_background_operations_executable` to be hash partitioned to reduce table writes load and help out vacuum operation, but since our existing partition manager
does not support nested partition yet, we will have proper indexes on this table and extend when [issue#557874](https://gitlab.com/gitlab-org/gitlab/-/issues/557874) gets completed.

`drop_failed_batched_background_operations` and `drop_finished_batched_background_operations` crons will be running every `14 days` which will DROP failed and finished partitions respectively.

The above crons can be replaced with time decay (nested)partitions once [issue#557874](https://gitlab.com/gitlab-org/gitlab/-/issues/557874) gets completed.

#### batched_background_operation_jobs

With BBM framework there is an ongoing performance [problem](https://gitlab.com/gitlab-org/gitlab/-/issues/434089) on deleting the _batched_background_migrations_ records, it cascades to its referenced records in
_batched_background_migration_jobs_ and _batched_background_migration_transition_logs_, for a large BBM the volume of jobs/transition logs are huge and it times out on deleting them.

To avoid this issue in BBO, as `batched_background_migration_jobs` holds the batched job information and only last job's `max_cursor` is used to create the next job, we can safely delete the operation_jobs by storing last job's max-cursor info in `batched_background_operations` table itself.

It has ['pending', 'running', 'failed', 'succeeded'] statuses, and to avoid a bulk deletes we can create a new partition `batched_background_migration_jobs_executed` to hold failed/succeeded jobs which can then be dropped by a cron.
So that `batched_background_operations` deletes don't have to cascade to jobs table.

#### batched_background_operation_transition_logs

There is an ongoing [discussion](https://gitlab.com/gitlab-org/gitlab/-/issues/434089#note_2653929336) around not having this table (in BBM framework) and handle exceptions elsewhere.

We will try to avoid this additional table, if not this will be partitioned with a retention period.

### Specifications

Unlike BBM, this

1. Will default to cursor based batching strategy.
2. Will use `SELECT ... FOR UPDATE SKIP LOCKED` from workers to fetch executable operations, references: https://www.inferable.ai/blog/posts/postgres-skip-locked, https://www.postgresql.org/docs/17/sql-select.html.
