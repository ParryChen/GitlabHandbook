---
# This is the title of your design document. Keep it short, simple, and descriptive. A
# good title can help communicate what the design document is and should be considered
# as part of any review.
title: Passwordless authentication with passkey
status: proposed
creation-date: "2025-06-26"
authors: [ "@habdul-razak" ]
coaches: [ "@bdenkovych" ]
dris: [ "@adil.farrukh" ]
owning-stage: "~devops::software_supply_chain_security"
participating-stages: []
# Hides this page in the left sidebar. Recommended so we don't pollute it.
toc_hide: true
---

<!--
Before you start:

- Copy this file to a sub-directory and call it `_index.md` for it to appear in
  the design documents list.
- Remove comment blocks for sections you've filled in.
  When your document ready for review, all of these comment blocks should be
  removed.

To get started with a document you can use this template to inform you about
what you may want to document in it at the beginning. This content will change
/ evolve as you move forward with the proposal.  You are not constrained by the
content in this template. If you have a good idea about what should be in your
document, you can ignore the template, but if you don't know yet what should
be in it, this template might be handy.

- **Fill out this file as best you can.** At minimum, you should fill in the
  "Summary", and "Motivation" sections.  These can be brief and may be a copy
  of issue or epic descriptions if the initiative is already on Product's
  roadmap.
- **Create a MR for this document.** Assign it to an Architecture Evolution
  Coach (i.e. a Principal+ engineer).
- **Merge early and iterate.** Avoid getting hung up on specific details and
  instead aim to get the goals of the document clarified and merged quickly.
  The best way to do this is to just start with the high-level sections and fill
  out details incrementally in subsequent MRs.

Just because a document is merged does not mean it is complete or approved.
Any document is a working document and subject to change at any time.

When editing documents, aim for tightly-scoped, single-topic MRs to keep
discussions focused. If you disagree with what is already in a document, open a
new MR with suggested changes.

If there are new details that belong in the document, edit the document. Once
a feature has become "implemented", major changes should get new blueprints.

The canonical place for the latest set of instructions (and the likely source
of this file) is
[content/handbook/engineering/architecture/design-documents/_template.md](https://gitlab.com/gitlab-com/content-sites/handbook/-/blob/main/content/handbook/engineering/architecture/design-documents/_template.md).

Document statuses you can use:

- "proposed"
- "accepted"
- "ongoing"
- "implemented"
- "postponed"
- "rejected"

-->

<!-- Design Documents often contain forward-looking statements -->
<!-- vale gitlab.FutureTense = NO -->

<!-- This renders the design document header on the detail page, so don't remove it-->
{{< engineering/design-document-header >}}

<!--
Don't add a h1 headline. It'll be added automatically from the title front matter attribute.

For long pages, consider creating a table of contents.
-->

## Table of Contents

## Summary

Implements [FIDO2](https://fidoalliance.org/fido2/) compliant [passkey](https://developers.google.com/identity/passkeys) support to enable [passwordless authentication](https://auth0.com/docs/authenticate/passwordless) to GitLab. 

- This will allow users to sign in using [virtual](https://developers.google.com/identity/passkeys/supported-environments#virtual-authenticators), [platform](https://www.w3.org/TR/webauthn-2/#platform-authenticators) and [roaming authenticators](https://www.w3.org/TR/webauthn-2/#roaming-authenticators) without entering a username or password into Gitlab, replacing the need the for [two-factor authentication](https://docs.gitlab.com/user/profile/account/two_factor_authentication/) and improving both security.

- The implementation also extends our existing WebAuthn infrastructure while maintaining backward compatibility with current 2FA implementations.


<!--
This section is very important, because very often it is the only section that
will be read by team members. We sometimes call it an "Executive summary",
because executives usually don't have time to read entire documents like this.
Focus on writing this section in a way that anyone can understand what it says,
the audience here is everyone: executives, product managers, engineers, wider
community members.

A good summary is probably at least a paragraph in length.
-->


## Motivation

<!--
This section is for explicitly listing the motivation, goals and non-goals of
this document. Describe why the change is important, all the opportunities,
and the benefits to users.

The motivation section can optionally provide links to issues that demonstrate
interest in a document within the wider GitLab community. Links to
documentation for competing products and services is also encouraged in cases
where they demonstrate clear gaps in the functionality GitLab provides.

For concrete proposals we recommend laying out goals and non-goals explicitly,
but this section may be framed in terms of problem statements, challenges, or
opportunities. The latter may be a more suitable framework in cases where the
problem is not well-defined or design details not yet established.
-->

The authentication landscape is shifting from passwords to the more secure, passkeys, driven by [major early adoption](https://www.passkeys.io/who-supports-passkeys) in the DevSecOps space. With our compatible infrastructure, transitoning to passkeys is a no brainer.


### Goals

<!--
List the specific goals / opportunities of the document.

- What is it trying to achieve?
- How will we know that this has succeeded?
- What are other less tangible opportunities here?
-->

- Enable passwordless authentication with passkeys
- Allow passkeys to be used as a two-factor authentication method
- Maintain full backward compatibility with existing WebAuthn 2FA credentials
- Provide seamless upgrade path from 2FA WebAuthn keys to passkeys

### Non-Goals

<!--
Listing non-goals helps to focus discussion and make progress. This section is
optional.

- What is out of scope for this document?
-->

- Deprecate existing authentication methods (passwords/2FA remain available)
- Force passkeys first authentication adoption (remains optional for now)
- Modify existing WebAuthn 2FA user experience (passkeys only add onto it)

## Proposal

<!--
This is where we get down to the specifics of what the proposal actually is,
but keep it simple!  This should have enough detail that reviewers can
understand exactly what you're proposing, but should not include things like
API designs or implementation. The "Design Details" section below is for the
real nitty-gritty.

You might want to consider including the pros and cons of the proposed solution so that they can be
compared with the pros and cons of alternatives.
-->

Extend the existing webauthn_registrations table to support passkeys while maintaining clear separation between 2FA and passkey usage. 

- Continue with the usage of the [webauthn-ruby](https://github.com/cedarcode/webauthn-ruby) gem
- Reference exisiting POCs by community contributors [[1](https://gitlab.com/gitlab-org/gitlab/-/merge_requests/135324), [2](https://gitlab.com/gitlab-org/gitlab/-/merge_requests/169365)] to create a working POC based on our [UX flow](https://www.figma.com/design/h8xsQafKqKr205RSsJU5Wk/Passkeys)
- Use the WebAuthn credProps extension to detect passkey elegibility during registration and offer appropriate authentication flows based on credential type
- Add a passkey_upgrade_prompt to drive adoption
- Use [W3C WebAuthn Level 2](https://www.w3.org/TR/webauthn-2/) as the central source of truth for any passkeys and WebAuthn API related documentation

The implementation will be iterative across multiple milestones.

**Pros:**
- Leverages existing WebAuthn infrastructure and database schema, minimizing risk
- Clear upgrade path for users with existing 2FA devices
- Community POCs provide proven implementation patterns
- Single source of auth devices simplifies user mental model

**Cons:**
- The webauthn_registrations serves dual purpose (2FA & passkeys), which could complicate future queries and cause performance issues
- Requires careful data modeling to prevent authentication type confusion
- Migrations of existing records needs careful consideration

## Design and implementation details

Since we would be building off the already exisiting [webauthn-ruby](https://github.com/cedarcode/webauthn-ruby) implementation, the
- 

### UX Flow

See the figma [link](https://www.figma.com/design/h8xsQafKqKr205RSsJU5Wk/Passkeys?node-id=2105-8854&t=HXN2mZsaJmIgzvXi-0).

### Sequence Diagrams

https://handbook.gitlab.com/handbook/tools-and-tips/mermaid/#sequence-diagram-right-aligned

(Understand webauthn-ruby sequence diagrams first)

#### Current WebAuthn Flow

#### Registration Flow

```mermaid
sequenceDiagram
    participant User
    participant Browser
    participant RelyingParty
    participant Redis
    participant Database

    User->>Browser: Navigate to registration page
    Browser->>RelyingParty: Begin Registration ceremony
    RelyingParty->>Redis: Create & Store challenge
    Redis-->>RelyingParty: Challenge stored
    RelyingParty-->>Browser: Send webauthn request options

    Browser->>User: Prompt for authenticator
    User->>Browser: Provides webauthn attestation response

    Browser->>RelyingParty: POST /profiles/account_two_factor_auths/create_webauthn
    RelyingParty->>Redis: Retrieve challenge
    Redis-->>RelyingParty: Return challenge

    alt Passkey with Resident Key (RK) and User Verification (UV) successful
        RelyingParty->>Database: Store passkey credential
        Database-->>RelyingParty: Credential saved
        RelyingParty-->>Browser: Registration success
    else Fail RK or UV check
        RelyingParty-->>Browser: Registration failed - invalid passkey
    end

```

#### Sign-in Flow

```mermaid
sequenceDiagram
    participant User
    participant Browser
    participant RelyingParty
    participant Redis
    participant Database

    User->>Browser: Visit login page
    Browser->>RelyingParty: GET /users/sign_in/passkeys
    RelyingParty->>Redis: Create & store challenge
    Redis-->>RelyingParty: Challenge stored
    RelyingParty-->>Browser: Send challenge

    Browser->>User: Prompt for authenticator
    User->>Browser: Provides WebAuthn assertion response

    Browser->>RelyingParty: POST /users/sign_in/passkeys
    RelyingParty->>Redis: Retrieve challenge
    Redis-->>RelyingParty: Return challenge
    RelyingParty->>Database: Lookup credential by credential_xid
    Database-->>RelyingParty: Credential info

    alt Assertion verification successful
        RelyingParty-->>Browser: Login success, create session
    else Assertion verification failed
        RelyingParty-->>Browser: Login failed, show error
    end
```

### Architecture Diagram

```mermaid
graph TB

    subgraph "Authenticator Layer"
        VirtualAuth[Virtual<br/>Password Managers]
        PlatformAuth[Platform Auth<br/>Touch ID/Windows Hello]
        RoamingAuth[Roaming<br/>YubiKey/Titan/Phones]
    end

    subgraph "Client Layer"
        Browser[Browser<br/>WebAuthn API]
    end

    subgraph "GitLab Application"
        subgraph "Controllers"
            PC[Profiles::AccountTwoFactorAuthsController<br/>NEW]
            AC[Profiles::AccountsController<br/>MODIFIED]
            WC[Profiles::TwoFactorAuthsController<br/>MODIFIED]
        end

        CtrlServicesGateway[Gateway]:::gateway

        subgraph "Services"
            RegService[Webauthn::RegisterService<br/>MODIFIED]
            AuthService[Webauthn::AuthenticateService<br/>MODIFIED]
            DestroyService[Webauthn::DestroyService<br/>MODIFIED]
        end

        subgraph "Models"
            WebauthnRegs[webauthn_registrations<br/>MODIFIED]
        end

        subgraph "Gems"
            WebauthnGem[webauthn-ruby gem<br/>EXTENDED]
        end
    end

    subgraph "Storage"
        DB[(PostgreSQL<br/>webauthn_registrations)]
        Redis[(Redis<br/>Challenge Storage)]
    end

    VirtualAuth --> Browser
    PlatformAuth --> Browser
    RoamingAuth --> Browser

    Browser --> PC
    Browser --> AC
    Browser --> WC

    PC --> CtrlServicesGateway
    AC --> CtrlServicesGateway
    WC --> CtrlServicesGateway

    CtrlServicesGateway --> RegService
    CtrlServicesGateway --> AuthService
    CtrlServicesGateway --> DestroyService

    RegService --> WebauthnGem
    AuthService --> WebauthnGem
    DestroyService --> WebauthnGem

    RegService --> WebauthnRegs
    AuthService --> WebauthnRegs
    DestroyService --> WebauthnRegs

    RegService --> Redis
    AuthService --> Redis

    WebauthnRegs --> DB

    class PC,AC,WC modified
    class RegService,AuthService,DestroyService modified
    class WebauthnRegs modified
    class WebauthnGem,DB,Redis existing

    classDef modified fill:#fef3c7,stroke:#f59e0b,stroke-width:2px,color:#000000
    classDef existing fill:#f3f4f6,stroke:#6b7280,stroke-width:2px,color:#000000
    classDef gateway fill:#cbd5e1,stroke:#94a3b8,stroke-width:2px,color:#000000

```

- The frontend team will be [consolidating](https://gitlab.com/gitlab-org/gitlab/-/merge_requests/200073/) all MFA tabs into once page and allowing for nested redirects into their individuals pages. This will be done with duplicated controllers gated behind a `:account_2fa_unification` feature flag
- The backend team will work also work off this feature flag and new controllers


### Upgrading Eligible Devices To Passkeys

After registration of a new FIDO2 key for 2FA, we would send a request to the WebAuthn API to retrive the value of the [credProps](https://developer.mozilla.org/en-US/docs/Web/API/Web_Authentication_API/WebAuthn_extensions#credprops) key from the browser after authentication. 

If it returns `credProps.rk == true`, it confirms that the user's FIDO2 key is a discoverable credential.

This means that users will have to [re-register](https://www.w3.org/TR/webauthn-2/#sctn-authenticator-credential-properties-extension) their exisiting FIDO2 keys for 2FA before we can suggest upgrading their passkeys. 

NB: As of this moment, this feature is not supported by the WebAuthn API on Safari. See [here](https://developer.mozilla.org/en-US/docs/Web/API/Web_Authentication_API/WebAuthn_extensions#browser_compatibility).


### Key Design Decisions

1. Single Table Approach

- Reuse webauthn_registrations table to avoid data duplication
- Add an `is_discoverable` column to store a boolean for passkey eligibility
- Add an `:authentication_level` column to store an enumerable attribute to differenciate between passkeys and all other webauthn credentials

3. Backward Compatibility

- Gated behind feature flags
- Default `authentication_level: 'second_factor'` maintains existing 2FA behavior
- No breaking changes to existing queries 

### Instrumentation 

Instrument the adoption of passkeys with the following metrics:
- Number of unique users who signed up for passkeys
- Number of unique users who authenticate with passkeys
- Number of unique users who upgraded to passkeys (this will require instrumenting webauthn keys)

### Audit Events

All passkey operations logged with context as audit-events, available to users as a feature-enhancement

### Documentation

- Make note of any lack of notable browser and authenticator support by the WebAuthn API
- Create and link an issue in the docs for users to comment on the feature after release


## Database Model

### WebAuthn
- Backfill the following into the `webauthn_registrations` table

```sql
ALTER TABLE webauthn_registrations
ADD COLUMN is_discoverable boolean DEFAULT false NOT NULL,
ADD COLUMN authentication_level character DEFAULT 'second_factor' NOT NULL


CREATE INDEX index_discoverable_on_webauthn_registrations ON webauthn_registrations USING btree (user_id, is_discoverable) WHERE is_discoverable IS TRUE;

CREATE INDEX index_authentication_level_on_webauthn_registrations ON webauthn_registrations USING btree (user_id, authentication_level);
```

- Add the enumerables to the `WebauthnRegistration` application model

```ruby
enum :authentication_level, %i[first_factor second_factor].index_with(&:to_s)
```

### Passkey Pop-Up
- Add a passkey_popup column to the user_preference table.

```sql
ALTER TABLE user_preferences
ADD COLUMN passkey_prompt_preferences jsonb DEFAULT '{}'::jsonb NOT NULL;
```

Add jsonB columns to it by following this [documentation](https://docs.gitlab.com/development/application_settings/):

```ruby
{
  "dismissed": "boolean",
  "last_shown_at": "timestamp",
  "times_shown": "int"
}
```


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

## Application Security 

https://gitlab.com/gitlab-org/gitlab/-/issues/532450

NB: To move the threat model here: https://gitlab.com/gitlab-com/gl-security/product-security/appsec/threat-models and hyperlink in this ADR if needed.


### Threat Model

| Threat | Description | Impact | Likelihood | Mitigation | Test/Issue |
|--------|-------------|--------|------------|------------|------------|
| **Spoofing: ** | explanation... | High | Medium | explanation.. | Issue #XXX |


### Trust & Boundaries Diagram

https://handbook.gitlab.com/handbook/security/product-security/application-security/threat-modeling/howto/

### Possible Solutions

1. Rate Limiting

- Extend the [users_sign_up](https://docs.gitlab.com/security/rate_limits/#users-sign-up) rate_limit to webauthn and passkeys registration/authentication

2. Audit Logging

- passkey_registered
- passkey_authenticated
- passkey_failed_auth
- passkey_deleted

3. Backup reminders

- Banner to remind users to have at least 2 webauthn keys per domain


## Alternative Solutions

### Multi-table Implementation 

To account for future user growth and passkey adoption, we can create a seperate passkeys table that belongs to each user. What we lose in duplication, we gain in scalable growth.

### Domain Binding 

Although we currently use implicit domain binding with webauthn, there is an oportunity for us to restrict a list of domains per passkeys under the control of a top-level-group owner (enterprise users verified domains) and self-managed admin (self-hosted domain).

<!--
It might be a good idea to include a list of alternative solutions or paths considered, although it is not required. Include pros and cons for
each alternative solution/path.

"Do nothing" and its pros and cons could be included in the list too.
-->
