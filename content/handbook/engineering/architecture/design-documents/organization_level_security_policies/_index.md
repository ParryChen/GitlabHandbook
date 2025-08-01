---
title: "Organization-level security policies"
status: ongoing
creation-date: "2023-08-01"
authors: ["@bauerdominic"]
coach: TBD
approvers: ["@g.hickman", "@alan"]
owning-stage: "~devops::security risk management"
participating-stages: ["~group::security policies"]
toc_hide: true
---

{{< engineering/design-document-header >}}

## Summary

This document proposes the introduction of organization-level security policies.

Organization-level security policies will co-exist with the currently supported project-/group-level
security policies.  Eventually we will provide a migration path from project-/group-level security
policies to organization-level policies.

Organization-level security policies will be implemented within the existing security policy
database [design
model](https://handbook.gitlab.com/handbook/engineering/architecture/design-documents/security_policies_database_read_model/).

## Dependencies

TBD

## Motivation

The current architecture of security policies presents several challenges that hinder adoption and
user experience:

* __High barrier to entry__: The mandatory use of YAML and the need to understand GitLab's
  project/group hierarchy create a steep learning curve for new users, particularly those migrating
  from competitor tools that offer a more direct, UI-based experience. This slows down adoption.

* __Operational robustness__: The current architecture uses a single, monolithic `policy.yml` file
  as SSoT. A syntax error in this file effectively disables all policies defined in the file.

* __Fragmented policy authoring workflow__: Policy management requires users to navigate between a
  UI at the group/project level and the separate security policy project where the `policy.yml` file
  is stored. Although a policy editor UI is available, it only supports the indirect creation of
  security policies through merge requests targeting a security policy project. This is exacerbated
  by the limits we impose on project-/group-level security policy configurations, which may force
  users to maintain separate security policy projects in order to remain within limits.

* __Inflexible permissions model__: Access control is derived from project membership roles in the
  security policy project. This access control model is unfit for security governance, makes
  auditing difficult, and may result in overly broad or insufficient permissions.

* __Lack of centralized visibility__: There is no unified interface for security engineers to view
  and manage security policies across for an entire GitLab organization.

### Goals

#### Near term

* Introduce organization-level security policies next to project-/group-level security policies
* Establish the database as SSoT for organization-level security policies by default, but optionally
  support a Policy-as-Code experience where changes to YAML definitions continue to take effect
* Provide a UI-first workflow for policy creation and management, removing the requirement to
  interact with or merge YAML
* Implement a granular permissions model that is decoupled from project/group membership roles and
  instead based on user roles assigned per policy
* Provide optional support for mirroring security policies from the database to their YAML
  representation into a designated sync project
* Continue to support the Policy-as-Code experience as an equal authoring mode to the graphical
  editor UI
* Provide a centralized UI that provides an organization-wide view of all policies, their metadata
  and status
* Provide a migration path from project-/group-level security policies to organization-level
  security policies

## Proposal

### Policy management UI pages

From a user perspective, organization-level policy management will proceed through the following
pages:

* __Overview__: Lists all organization-level security policies, paginated
* __Policy editor__: Typically accessed through __Overview__, used to:
  * create or update the security policy definition
  * manage access to the security policy by assigning roles to users
* __Policy settings__: Affords designating a project as sync project

### Policy management roles

* __Policy Admin__: Instance administrators.
* __Policy Owner__: Full CRUD rights on policies they own. Can create new policies and assign other
  owners or managers to them.
* __Policy Manager__: Can edit and maintain policies to which they are assigned, but cannot create
  or delete policies.
* __Policy Viewer__: Read-only access to view policies.

### Policy-as-Code and the policy sync project

Instance administrators can designate a project within an organization to serve as the __policy sync
project__.  The policy sync project can be set in the __policy settings__ page.  When a security
policy database record is created, updated or deleted, the change will be reflected in the
repository of the policy sync project.

The repository structure contains root directories per policy type (e.g. Scan execution policy,
Pipeline execution policy, etc.)  and these directories contain one YAML file per organization-level
security policy, where the filename is derived from the security policy's name, for example:

```
policy-sync-project
├── approval_policies
│   ├── approval_settings.yml
│   └── new_vulnerabilities.yml
├── pipeline_execution_policies
├── pipeline_execution_schedule_policies
├── scan_execution_policies
│   ├── sast.yml
│   └── secret_detection.yml
```

In order to continue support for the Policy-as-Code workflow, where changes to security policies are
made to their YAML definition through merge requests, we need to implement Two-way-sync.

Security policy synchronization is not selective: Either all or none organization-level security
policies are synchronized to the same repository.

#### Two-way-sync

When a security policy's YAML definition in the policy sync project's repository changes due to a
commit, this change needs to reflect in the security policy's database record.

Because invalid YAML definitions may be committed, we need to maintain a security policy's validity
state in the database and enforce only valid organization-level security policies. We also need to
surface the policy validity state in the user interface.

Because Two-way-sync poses a risk of privilege escalation, where a user with write access to the
policy sync project edits a policy YAML definition whose associated database record they should have
no access to, we need to require signed commits to this project and authorize incoming commits
according to the permissions model by the commit author.

### API

All operations around organization-level security policies will be implemented through extensions of
the REST API.  Where asynchronicity is required, we use GraphQL subscriptions.

## Iterations

Organization-level security policies will be delivered in multiple iterations.

### Iteration 1: Admin-only CRUD

* Only instance administrators are be able to create, update and destroy organization-level security
  policies.
* Organization-level security policies are enforced on all groups and projects they contain,
  respecting their policies `policy_scope`.
* Organization-level security policies show up in the policy overview pages of projects and groups
  they affect, but can't be edited.

### Iteration 2: Role management

* The policy editor UI supports assigning roles to users.
* API operations enforce permissions.
* User interfaces adapt to permissions.

### Iteration 3: One-way-sync

* The policy settings page lets instance administrators designate a policy sync project.
* When a policy sync project is designated, we immediately write all
* When a security policy is updated, we always override its YAML definition in the policy sync
  project.
* Changes to a security policy's YAML definition are not reflected in the database.

### Iteration 4: Two-way-sync

* Changes to a security policy's YAML definition are reflected in the database.
* We track the validity state of each security policy database record and surface it in the user
  interface.

### Iteration 5: Migration

* Open-ended: we provide a migration path for instance administrators to migrate
project-/group-level security policy configuration to organization-level security policies.
* By migrating towards organization-level security policies, the organization-level overview page
  becomes a full view over all security policies.

## Design and Implementation Details

### Database design

TBD. See: https://gitlab.com/gitlab-org/gitlab/-/merge_requests/199765

## Links

- [Organization-Level Security Policy Management with Improved Scalability and UX (Policies v2)
](https://gitlab.com/groups/gitlab-org/-/epics/16664)
- [https://gitlab.com/gitlab-org/gitlab/-/issues/549779](https://gitlab.com/gitlab-org/gitlab/-/issues/549779)
