---
title: "Disaster Recovery of GitLab.com"
description: "This policy specifies requirements for Disaster Recovery of GitLab.com"
controlled_document: true
---

## Purpose

GitLab continually assesses ways to improve the recovery capabilities across the full platform to ensure that should a disaster arise, normal operation can be
restored as quickly, and with as little disruption, as possible.

This policy outlines the current capabilities to respond to disaster scenarios for GitLab.com, how [GitLab.com backups](/handbook/engineering/gitlab-com/policies/backup/) are validated and tested for restore, and how GitLab tests procedures for service recovery in the unlikely event of a large-scale disruption to service.

## Disaster Recovery

### Scope

GitLab.com's Disaster Recovery is divided into the following:

1. Regular validation and testing of restore procedures
2. Automated restore and validation of backups
3. Deploying across multiple data centers in `us-east1` to be tolerant of localized disruption

### Validation and Testing of Restore Procedures

Mock disaster recovery (DR) events, called Game Days, are conducted quarterly to simulate incidents affecting one or more services.
These exercises validate DR processes and readiness for real incidents.

During these [Game Days](https://gitlab.com/gitlab-com/runbooks/-/blob/master/docs/disaster-recovery/gameday.md), RTO and RPO targets are validated by [recording measurements for each procedure](https://gitlab.com/gitlab-com/runbooks/-/blob/master/docs/disaster-recovery/recovery-measurements.md).

### Regional Recovery

All [GitLab.com backups](/handbook/engineering/gitlab-com/policies/backup/) are stored in multi-region object storage so that in the unlikely case of a regional disaster, we have the capability to recover customer data.
Recovery from regional backups is validated through our automated recovery and data validation listed below.

### Automated restore testing and data integrity test of backups

GitLab employs automated mechanisms to ensure data integrity of backups.

#### PostgreSQL

For the GitLab.com application databases a restore is performed daily in [CI pipelines](https://ops.gitlab.net/gitlab-com/gl-infra/data-access/durability/gitlab-restore/postgres-gprd/-/pipelines) (internal) using the [PostgreSQL Database Restore Validation](https://gitlab.com/gitlab-com/gl-infra/data-access/durability/gitlab-restore/postgres-gprd) project.
This performs a PITR restore into a new instance and verifies the data by running queries on the restored database.
The same process is used for CustomersDOT database in [scheduled pipeline runs](https://ops.gitlab.net/gitlab-com/gl-infra/data-access/durability/gitlab-restore/postgres-prdsub/-/pipelines) (internal) in the [postgres-prdsub](https://gitlab.com/gitlab-com/gl-infra/data-access/durability/gitlab-restore/postgres-prdsub) project.

#### Gitaly Disk Snapshots

For Git repositories a restore is performed hourly for a randomly selected Gitaly disk which is run in [CI pipelines](https://ops.gitlab.net/gitlab-com/gl-infra/data-access/durability/gitlab-restore/gitaly-snapshot-verification/-/pipelines) (internal) using the [Gitaly snapshot verification](https://gitlab.com/gitlab-com/gl-infra/data-access/durability/gitlab-restore/gitaly-snapshot-verification) project.
This takes a random Gitaly snapshot, restores it into a new disk and verifies the data by checking for recent commits after restore.

#### Object Storage

Automated restore validation is not required for Object Storage due to its inherent protections through versioning and soft delete.

### Multiple zone deployments

GitLab.com is deployed in the `us-east1` region across multiple GCP availability zones.
For short-term outages affecting a single zone within `us-east1`, unaffected zones will scale to restore service.
For the Gitaly service, recovery from backups will be necessary if data loss occurs.

## Exceptions

Exceptions to this policy will be managed in accordance with the [Information Security Policy Exception Management Process](/handbook/security/controlled-document-procedure/#exceptions).

## References

- [Backups](/handbook/engineering/gitlab-com/policies/backup/)
- [Postgresql Database Restore Validation Project](https://gitlab.com/gitlab-com/gl-infra/data-access/durability/gitlab-restore/postgres-gprd)
- [Postgresql Database Restore Validation Pipeline Runs](https://ops.gitlab.net/gitlab-com/gl-infra/data-access/durability/gitlab-restore/postgres-gprd/-/pipelines)
- [Gitaly snapshot verification Project](https://gitlab.com/gitlab-com/gl-infra/data-access/durability/gitlab-restore/gitaly-snapshot-verification)
- [Gitaly snapshot verification Project Pipeline Runs](https://ops.gitlab.net/gitlab-com/gl-infra/data-access/durability/gitlab-restore/postgres-prdsub/-/pipelines)
- [Records Retention & Disposal](/handbook/security/standards/records-retention-deletion/)
- [Disaster Recovery runbooks](https://runbooks.gitlab.com/disaster-recovery/recovery/)
- [GameDays](https://gitlab.com/gitlab-com/runbooks/-/blob/master/docs/disaster-recovery/gameday.md)
