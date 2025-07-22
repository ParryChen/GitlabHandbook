---
title: "Organizations OAuth Providers"
owning-stage: "~devops::tenant scale"
group: Organizations
toc_hide: true
---

## Summary

This document outlines the design for OAuth applications within GitLab's Organizations and Protocells architecture. The proposed changes scope all OAuth applications to Organizations.

## Problem Statement

Currently, all OAuth applications in GitLab are available instance-wide, regardless of whether they are instance-owned, user-owned, or group-owned. With the introduction of Organizations and Protocells, we need to:

1. Enable organization-scoped OAuth applications for better security and tenant isolation
1. Support future architectural changes including Cells and Authentication architecture improvements

## Current State

### Existing OAuth Application Scopes

- **Instance-owned applications**: Created by administrators, available to all instance users
- **User-owned applications**: Created by individual users, available to all instance users
- **Group-owned applications**: Created within groups, available to all instance users

**Key limitation**: Despite different ownership models, all applications are globally accessible to all users across the entire GitLab instance.

## Proposed Solution

### Organization-Scoped OAuth Applications

- **Scope**: Only accessible to users within the same organization
- **Management**: Created and managed by organization owners, group owners, or users
- **Authentication**: Users can only authenticate if they belong to the same organization as the application

### Routing

Paths for the default organization will remain global. All other applications endpoints will be scoped to Organization.
By ensuring that all relevant paths are scoped under the same base path (`/o/my-org/`) we ensure the widest compatibility
with third-party integrators who may have a single "Base URL" or "Base Path" configuration.

| Existing path                                                            | Proposed path                                                                                                |
|--------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------|
| `/oauth/authorize`, `/oauth/token`, `/oauth/token/info`, `/oauth/revoke` | `/o/my-org/oauth/authorize`, `/o/my-org/oauth/token`, `/o/my-org/oauth/token/info`, `/o/my-org/oauth/revoke` |
| `/oauth/applications`, `/oauth/applications/*`                           | `/o/my-org/oauth/applications`, `/o/my-org/oauth/applications/*`                                             |
| `/.well-known/*`                                                         | `/o/my-org/.well-known/*`                                                                                    |

#### Non-goals

- Creating a solution for backward-compatible, instance-wide/cells-wide Applications.
  - Users who rely on current GitLab.com OAuth applications will be unable to migrate to an Organization.
  - Groups, projects or users that have created OAuth applications will only be able to migrate to an Organization if they only intend to authenticate users within their Organization.
  - Third-party integrations that support GitLab self-managed installations will likely support GitLab.com Organization-scoped OAuth applications.
  - This may be solved in future iterations or through Auth architecture efforts.
