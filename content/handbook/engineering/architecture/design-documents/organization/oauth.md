---
title: "Organizations OAuth Providers"
owning-stage: "~devops::tenant scale"
group: Organizations
toc_hide: true
---

## Summary

This document outlines the design for OAuth applications within GitLab Organizations. The proposed changes scope OAuth applications to Organizations.

## Problem Statement

OAuth applications allow third-party applications to securely access resources associated with a GitLab user.
OAuth applications can be created at different levels: instance-owned, user-owned, and group-owned.
However, this is only for management purposes — all OAuth applications can authenticate users for the entire instance.

With the addition of GitLab Organizations we will:

1. Enable organization-scoped OAuth applications for better security and tenant isolation
1. Support future architectural changes including Cells and Authentication architecture improvements

The data flow for OAuth applications is detailed in the following documentation:

[OAuth 2.0 identity provider API](https://docs.gitlab.com/ee/api/oauth2)
[GitLab as an OpenID Connect identity provider](https://docs.gitlab.com/ee/integration/openid_connect_provider.html)

### Existing OAuth Applications

- **Instance-owned applications**: Created by administrators, available to all instance users
- **User-owned applications**: Created by individual users, available to all instance users
- **Group-owned applications**: Created within groups, available to all instance users

### Organization-Scoped OAuth Applications

- **Scope**: Only accessible to users within the same organization
- **Management**: Created and managed by organization owners, group owners, or users
- **Authentication**: Users can only authenticate if they belong to the same organization as the application

### Routing

Paths for the default organization will remain global. All other applications endpoints will be scoped to Organization.
By ensuring that all relevant paths are scoped under the same base path (`/o/my-org/`) we ensure the widest compatibility
with third-party integrations that may have a single "Base URL" or "Base Path" configuration.

| Existing path                                                            | Proposed path                                                                                                |
|--------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------|
| `/oauth/authorize`, `/oauth/token`, `/oauth/token/info`, `/oauth/revoke` | `/o/my-org/oauth/authorize`, `/o/my-org/oauth/token`, `/o/my-org/oauth/token/info`, `/o/my-org/oauth/revoke` |
| `/oauth/applications`, `/oauth/applications/*`                           | `/o/my-org/oauth/applications`, `/o/my-org/oauth/applications/*`                                             |
| `/.well-known/*`                                                         | `/o/my-org/.well-known/*`                                                                                    |

#### Non-goals

- Creating a solution for backward-compatible, instance-wide, cross-Organization, cross-Cell applications. These concerns may be solved for Cells but is out of scope for this document.
- Describing a solution for GitLab as an authentication service provider, for example, with OmniAuth.
