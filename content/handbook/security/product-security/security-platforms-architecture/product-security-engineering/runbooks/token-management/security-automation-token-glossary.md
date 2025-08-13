---
title: "Security Automation Token Glossary"
---

## Product Security Engineering Token Glossary

This page is designed to be SSoT for all of the tokens used for Security automations maintained by the Product Security Engineering team. Team members are recommended to review this page on a regular basis to ensure that all information is up to date, and to avoid unexpected token expiration.

### Token Hunter Report GITLAB_PAT project access token

*Purpose*: see [token hunter reports README](https://gitlab.com/gitlab-private/gl-security/engineering-and-research/product-security-engineering/token-hunter-reports#cicd-usage).

*Lifespan*: `1 year`

*How to rotate*: Visit [token-hunter-reports > Settings > Access tokens](https://gitlab.com/gitlab-private/gl-security/engineering-and-research/product-security-engineering/token-hunter-reports/-/settings/access_tokens), remove the existing `GITLAB_PAT` if there's still one, create a new entry with title `GITLAB_PAT`, `api` scope, and `maintainer` role.

*After token rotation*:
    - Update the value for CI variable `GITLAB_PAT` under the [token hunter reports CI/CD settings](https://gitlab.com/gitlab-private/gl-security/engineering-and-research/product-security-engineering/token-hunter-reports/-/settings/ci_cd).
    - Update the value in 1Password under `GITLAB > Security Automation > GITLAB_PAT for Token Hunter Reports`.

### Token Hunter Report pipeline trigger token

*Purpose*: trigger [token-hunter-report pipelines](https://gitlab.com/gitlab-private/gl-security/engineering-and-research/product-security-engineering/token-hunter-reports/-/pipeline_schedules) by the `Distributed token scan` scheduled pipeline.

*Lifespan*: This token never expires until the current owner's GitLab account is deactivated. To review the last token rotation history, please visit [this issue](https://gitlab.com/gitlab-com/gl-security/product-security/product-security-engineering/product-security-engineering-team/-/issues/288).

*How to rotate*: Visit the [token-hunter-reports project's CI/CD setting](https://gitlab.com/gitlab-private/gl-security/engineering-and-research/product-security-engineering/token-hunter-reports/-/settings/ci_cd#js-pipeline-triggers) and create a new token under `Pipeline trigger tokens` section.

*After token rotation*:
    - Update the value for CI variable `SCAN_JOB_TRIGGER_TOKEN` under the [token hunter reports CI/CD settings](https://gitlab.com/gitlab-private/gl-security/engineering-and-research/product-security-engineering/token-hunter-reports/-/settings/ci_cd).
    - Update the value in 1Password under `GitLab > Security Automation > GITLAB_PAT for Token Hunter Reports`.
    - Open a [new change request issue such as this](https://gitlab.com/gitlab-com/gl-infra/production-engineering/-/issues/24369) to whitelist the associating bot user from Global Search rate limit. If you need help figuring out what the new bot user ID is, see [this comment for instructions](https://gitlab.com/gitlab-com/gl-infra/production/-/issues/20309#note_2671174935).

### PHONEBOOK_LIVE_OKTA (DEPRECATED)

*Deprecation Notice*: this token is designed to be deprecated, see [this epic for details](https://gitlab.com/groups/gitlab-com/gl-security/product-security/product-security-engineering/-/epics/43).

*Purpose*: Allow Phonebook to fetch team member data from Okta via Okta api.

*Lifespan*: Valid until January 26, 2026

*How to rotate*: Open an access request issue such as [this one](https://gitlab.com/gitlab-com/team-member-epics/access-requests/-/issues/38178) as only CorpSec team members can rotate this token.

*After token rotation*:
  - Update CI variable `PHONEBOOK_LIVE_OKTA` in [token-ping CI/CD settings](https://gitlab.com/gitlab-private/gl-security/engineering-and-research/automation-team/token-ping/-/settings/ci_cd#js-cicd-variables-settings).
  - Update `phonebook` value in [glsec-secauto-live Secret Manager](https://console.cloud.google.com/security/secret-manager/secret/phonebook/versions?inv=1&invt=Ab5Z9Q&project=glsec-secauto-live).
  - Update CI variable `OKTA_API_TOKEN` in [h1-gitlab](https://gitlab.com/gitlab-private/gl-security/engineering-and-research/automation-team/h1-gitlab/-/settings/ci_cd#js-cicd-variables-settings).

### Video Scanner Dev YouTube OAuth2.0 refresh token

*Purpose*: upload videos from `video-scanner-dev` to YouTube through YouTube api

*Lifespan*: 6 months of inactivity.

*How to rotate*: See [Rotating OAuth2.0 refresh token](https://gitlab.com/gitlab-com/gl-security/security-research/security-research-terraform-config#rotating-oauth20-refresh-token).

*After token rotation*:
    - See [Update the refresh token value in Secret Manager](https://gitlab.com/gitlab-com/gl-security/security-research/security-research-terraform-config#update-the-refresh-token-value-in-secret-manager).
    - Update the `refresh_token` value in 1Password under `op://Security/YouTube Video Scanner OAuth Tokens - dev`


### Video Scanner Live YouTube OAuth2.0 refresh token

*Purpose*: upload videos from `video-scanner-live` to YouTube through YouTube api

*Lifespan*: 6 months of inactivity.

*How to rotate*: See [Rotating OAuth2.0 refresh token](https://gitlab.com/gitlab-com/gl-security/security-research/security-research-terraform-config#rotating-oauth20-refresh-token).

*After token rotation*:
    - See [Update the refresh token value in Secret Manager](https://gitlab.com/gitlab-com/gl-security/security-research/security-research-terraform-config#update-the-refresh-token-value-in-secret-manager).
    - Update the `refresh_token` value  in 1Password under `op://Security/YouTube Video Scanner OAuth Tokens - live`
