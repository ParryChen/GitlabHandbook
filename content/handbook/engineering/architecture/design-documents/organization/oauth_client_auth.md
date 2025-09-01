---
title: Organizations - Authentication - OpenID/OAuth Client
status: proposed
creation-date: "2025-08-12"
authors: [ "@skundapur" ]
coaches: [ "@ayufan" ]
dris: [ ]
owning-stage: "~devops::tenant scale"
participating-stages: ["~devops::software_supply_chain_security"]
# Hides this page in the left sidebar. Recommended so we don't pollute it.
toc_hide: true
---


{{< engineering/design-document-header >}}

## Summary

This design details how the authentication flow where GitLab acts as the OpenID/OAuth client will work with organizations.

## Motivation

With the introduction of the [Cells Architecture](../cells/_index.md) and the [Organizations](../_index.md), all features
that work at an instance level need to be adapted to be compatible with the new architecture.
Authentication is a key impacted area as several flows currently work instance-wide.

The aim of this proposal is to provide details on how the GitLab as OpenID/OAuth client flow works.

### Goals

- Define how the GitLab as an OpenID/OAuth client flow works in conjunction with Cells and Organizations.
- Specify how routing of requests will work.
- Ensure backward compatibility with no breaking changes for customers.

### Current State

Gitlab.com currently supports login with 4 OAuth providers (Google, Github, Bitbucket and Salesforce) and [self-managed GitLab](https://docs.gitlab.com/integration/omniauth/)
supports a lot more providers, both using [OmniAuth](https://github.com/omniauth/omniauth) as the base.

<details>
<summary>Current OAuth Client Flow - Sequence Diagram</summary>

~~~mermaid
sequenceDiagram
    participant User
    participant Browser
    participant Gitlab as Gitlab Rails
    participant DB as Gitlab Postgres Database
    participant Google as Google OAuth Provider

    Note over User, Google: OpenID Connect Authorization Code Flow with Google as the OpenID provider

    User->>Browser: Navigate to Gitlab Login page
    Browser->>Gitlab: Request Gitlab Login Page
    Gitlab->>Browser: Present Gitlab Login page
    Browser->>User: Display Gitlab Login page

    Note over User, Google: User chooses Login with Google
    User->>Browser: Click on Login with Google
    Browser->>Gitlab: Request Login with Google
    note right of Browser: POST https://gitlab.com/users/auth/google_oauth2
    Gitlab->>Gitlab: Generate OAuth authorization request
    Note right of Gitlab: Omniauth builds authorization URL with:<br/>• client_id<br/>• response_type=code<br/>• scope=profile email<br/>• redirect_uri=/auth/google_oauth2/callback<br/>• state (CSRF protection)<br/>• access_type=offline (for refresh token)
    Gitlab->>Browser: Redirect to Google authorization endpoint
    Note right of Gitlab: HTTP 302 to Google OAuth URL<br/>https://accounts.google.com/oauth/authorize<br/>?client_id=...&scope=profile+email&response_type=code<br/>&redirect_uri=...&state=...&access_type=offline
    Browser->>Google: Request Google authorization endpoint
    Google->>Google: Validate authorization request
    Note left of Google: • Verify client_id<br/>• Validate redirect_uri against registered URIs<br/>• Check requested scopes<br/>• Validate state parameter format
    Google->>Google: Authenticate user, check for Consent
    Google->>Browser: Redirect to Gitlab with authorization code
    Browser->>Gitlab: Submit authorization code to Gitlab
    Note right of Browser: GET /auth/google_oauth2/callback<br/>?code=AUTH_CODE&state=STATE_VALUE<br/>(NO user data available yet)
    Gitlab->>Gitlab: Validate request
    Gitlab->>Google: Exchange code for access token
    Google->>Gitlab: Return access token
    Gitlab->>Google: Get user profile information
    Google->>Gitlab: Validate access token and return user profile data

    Note over Gitlab, DB: User Provisioning & Session Creation

    Gitlab->>Gitlab: Create Omniauth auth hash
    Note right of Gitlab: Build standardized auth hash:<br/>• provider: "google_oauth2"<br/>• uid: "google-user-id-123"<br/>• info: {name, email, image}<br/>• credentials: {token, expires_at}<br/>• extra: {raw_info} - handled by OmniAuth
    Gitlab->>DB: Lookup user by email or identity in the `identities` table
    alt User exists without linked Google identity
        Gitlab->>DB: Get user from the users table
        Gitlab->>DB: Link user to Google indentity - Insert into identities
    else User does not exist
        Gitlab->>DB: Insert into users
        Gitlab->>DB: Insert into identities
    end
    Gitlab->>Gitlab: Create Rails session
    Gitlab->>Browser: Redirect to intended destination
    Note right of Gitlab: HTTP 302 to originally requested resource<br/>or default dashboard
~~~

</details>

## Proposal

The OAuth client flow displays `Login with ...` options on all GitLab login pages (global and organization-specific).
The cell that renders the login buttons handles the initial OAuth flow, then uses Event Bus ID token handoff to transfer 
user authentication to the appropriate user-owning cell.

### Key Changes

- All GitLab login pages display the same `Login with ...` options
- Each cell can have the same or different OAuth application IDs (preferably different for isolation)
- The cell that renders the login buttons handles the OAuth flow until user information is available
- Once user information is obtained, the handling cell uses Event Bus `ID_TOKEN_HANDOFF` to transfer authentication
- The target cell receives the handoff via a `callback_handoff` endpoint with a secure slot identifier
- This provides consistent user experience across all GitLab pages while maintaining cell isolation

### Proposed Flow - Sequence Diagram

<details>
<summary>Login with Google from Organization-Specific Page</summary>

~~~mermaid
sequenceDiagram
    participant Browser as User/Browser
    participant Router as HTTP Router
    participant Cell0 as Legacy Cell
    participant TS as Topology Service
    participant Cell1 as User Owning Cell
    participant DB as Gitlab Postgres Database
    participant Google as Google OAuth Provider

    Note over Browser, Google: OpenID Connect Authorization Code Flow with Google as the OpenID provider
    Note over Browser, TS: User navigates to global Gitlab Login page

    Browser->>Router: Request Gitlab Login page
    Router->>Cell0: Request Gitlab Login page
    Cell0->>Router: Present email input page without OAuth login options
    Router->>Browser: Display email input page
    Browser->>Router: Enter email
    Router->>Cell0: Submit email
    Cell0->>TS: Classify email
    TS->>Cell0: Org info for email
    Cell0->>Router: Redirect to org-specific Gitlab Login page
    note right of Router: Pass email as query param in URL
    Router->>Browser: Redirect to org-specific Gitlab Login page

    Note over Browser, Google: User navigates to org-specific Gitlab Login page

    Browser->>Router: Request org-specific Gitlab Login page
    Router->>Cell1: Request org-specific Gitlab Login page
    rect rgb(255, 255, 153)
      note right of Router: Routing based on org-path in URL
    end
    Cell1->>Router: Present org-specific Gitlab Login page with email pre-filled
    Router->>Browser: Display org-specific Gitlab Login page with email pre-filled

    Note over Browser, Google: User chooses Login with Google
    Browser->>Browser: Click on Login with Google
    Browser->>Router: Request Login with Google
    note right of Browser: POST https://gitlab.com/o/org-path/users/auth/google_oauth2?login_hint=...
    Router->>Cell1: Request Login with Google
    rect rgb(255, 255, 153)
      note right of Router: Routing based on org-path in URL
    end
    Cell1->>Cell1: Generate OAuth authorization request
    Note right of Cell1: Omniauth builds authorization URL with:<br/>• client_id<br/>• response_type=code<br/>• scope=profile email<br/>• redirect_uri=o/org-path/auth/google_oauth2/callback<br/>• state (CSRF protection)<br/>• login_hint=emmail
    Note right of Cell1: Add org-id to the state parameter
    Cell1->>Browser: Redirect to Google authorization endpoint
    Note right of Cell1: HTTP 302 to Google OAuth URL<br/>https://accounts.google.com/oauth/authorize<br/>?client_id=...&scope=profile+email&response_type=code<br/>&redirect_uri=...&state=...&login_hint=emmail
    Browser->>Google: Request Google authorization endpoint
    Google->>Google: Validate authorization request
    Note left of Google: • Verify client_id<br/>• Validate redirect_uri against registered URIs<br/>• Check requested scopes
    Google->>Google: Authenticate user, check for Consent
    Google->>Browser: Redirect to Gitlab with authorization code
    Browser->>Router: Submit authorization code to Gitlab
    Note right of Browser: GET o/org-path/auth/google_oauth2/callback<br/>?code=AUTH_CODE&state=STATE_VALUE<br/>(NO user data available yet)
    Router->>Cell1: Submit authorization code to Gitlab
    rect rgb(255, 255, 153)
      note right of Router: Routing based on org-id in state parameter
    end
    Cell1->>Cell1: Validate request
    Cell1->>Google: Exchange code for access token
    Google->>Cell1: Return access token
    Cell1->>Google: Get user profile information
    Google->>Cell1: Validate access token and return user profile data

    Note over Cell1, DB: User Provisioning & Session Creation

    Cell1->>Cell1: Create Omniauth auth hash
    Note right of Cell1: Build standardized auth hash:<br/>• provider: "google_oauth2"<br/>• uid: "google-user-id-123"<br/>• info: {name, email, image}<br/>• credentials: {token, expires_at}<br/>• extra: {raw_info} - handled by OmniAuth
    Cell1->>DB: Lookup user by email or identity in the `identities` table
    alt User exists without linked Google identity
        Cell1->>DB: Get user from the users table
        Cell1->>DB: Link user to Google indentity - Insert into identities
    else User does not exist
        Cell1->>DB: Insert into users
        Cell1->>DB: Insert into identities
    end
    Cell1->>Cell1: Create Rails session
    Cell1->>Router: Redirect to intended destination
    Note right of Cell1: HTTP 302 to originally requested resource<br/>or default dashboard
    Router->>Browser: Redirect to intended destination
~~~

</details>

### Event Bus ID Token Handoff Flow

To provide consistent user experience across all GitLab pages, `Login with ...` options are displayed on both 
global and organization-specific login pages. The cell that renders the login page handles the OAuth flow until
user information is available, then transfers the authentication to the user-owning cell.

We leverage the [Event Bus](../cells/topology_service_event_bus.md) `ID_TOKEN_HANDOFF` bucket type to securely pass 
user identity tokens between cells via a callback handoff mechanism.

### ID Token Handoff Mechanism

The Event Bus `ID_TOKEN_HANDOFF` bucket type enables secure transfer of user identity tokens between cells:

1. **Handling Cell**: Creates ephemeral slot with handoff ID as bucket_value, encrypted user identity data as payload
2. **User Owning Cell**: Receives redirect to `callback_handoff` endpoint with handoff ID parameter
3. **Target Cell**: Retrieves and decrypts user identity data using the handoff ID from Event Bus
4. **Automatic Cleanup**: Event Bus automatically purges handoff data after use or TTL expiration (max 60 minutes)

#### Callback Handoff Endpoint

The callback handoff mechanism works as follows:

- **Endpoint Pattern**: `o/org-path/auth/google_oauth2/callback_handoff?id=handoff_slot_id`
- **Parameter**: `id` contains the Event Bus slot identifier for retrieving the handoff token
- **Security**: Handoff ID is cryptographically secure and single-use
- **Routing**: Router directs request to user-owning cell based on org-path

The handoff data includes:

- User identity information (email, provider, external UID)
- OAuth credentials and profile data
- Source cell identifier for audit purposes
- Expiration timestamp for security

### ID Token Handoff Flow - Sequence Diagram

<details>
<summary>Login with Google from Global Login Page</summary>

~~~mermaid
sequenceDiagram
    participant Browser as User/Browser
    participant Router as HTTP Router
    participant Cell0 as Legacy Cell
    participant Cell0_DB as Legacy Cell Database
    participant TS as Topology Service
    participant EB as Event Bus
    participant Google as Google OAuth Provider
    participant Cell1 as User Owning Cell
    participant DB as User Owning Cell Database

    Note over Browser, DB: OpenID Connect Authorization Code Flow with Google as the OpenID provider

    Browser->>Router: Request Gitlab Login page
    Router->>Cell0: Request Gitlab Login page
    Cell0->>Router: Present email input page with OAuth login options
    Router->>Browser: Display email input page with OAuth login options
    Browser->>Browser: Click on Login with Google
    Browser->>Router: Request Login with Google
    note right of Browser: POST https://gitlab.com/users/auth/google_oauth2
    Router->>Cell0: Request Login with Google
    Cell0->>Cell0: Generate OAuth authorization request
    Note right of Cell0: Omniauth builds authorization URL with:<br/>• client_id<br/>• response_type=code<br/>• scope=profile email<br/>• redirect_uri=/auth/google_oauth2/callback<br/>• state (CSRF protection)
    Cell0->>Browser: Redirect to Google authorization endpoint
    Note right of Cell0: HTTP 302 to Google OAuth URL<br/>https://accounts.google.com/oauth/authorize<br/>?client_id=...&scope=profile+email&response_type=code<br/>&redirect_uri=...&state=...
    Browser->>Google: Request Google authorization endpoint
    Google->>Google: Validate authorization request
    Note left of Google: • Verify client_id<br/>• Validate redirect_uri against registered URIs<br/>• Check requested scopes
    Google->>Google: Authenticate user, check for Consent
    Google->>Browser: Redirect to Gitlab with authorization code
    Browser->>Router: Submit authorization code to Gitlab
    Note right of Browser: GET /auth/google_oauth2/callback<br/>?code=AUTH_CODE&state=STATE_VALUE<br/>(NO user data available yet)
    Router->>Cell0: Submit authorization code to Gitlab
    Cell0->>Cell0: Validate request
    Cell0->>Google: Exchange code for access token
    Google->>Cell0: Return access token
    Cell0->>Google: Get user profile information
    Google->>Cell0: Validate access token and return user profile data
    Cell0->>Cell0: Create Omniauth auth hash
    Note right of Cell0: Build standardized auth hash:<br/>• provider: "google_oauth2"<br/>• uid: "google-user-id-123"<br/>• info: {name, email, image}<br/>• credentials: {token, expires_at}<br/>• extra: {raw_info} - handled by OmniAuth
    Cell0->>Cell0_DB: Lookup user by email or identity in the `identities` table

    Note over Browser, DB: User not found in Legacy Cell - Session Handoff Required

    Cell0->>TS: Lookup user by email in TS
    TS->>Cell0: Provide org-info for email
    Cell0->>Cell0: Generate secure handoff ID
    Cell0->>Cell0: Encrypt user identity data with cell public key
    Cell0->>EB: Create ID token handoff slot
    Note right of Cell0: bucket_type=ID_TOKEN_HANDOFF<br/>bucket_value=handoff_id<br/>data={"user_info": "...", "oauth_credentials": "..."}
    Cell0->>Browser: Redirect to organization callback handoff endpoint
    Note right of Cell0: HTTP 302 to /o/org-path/auth/google_oauth2/callback_handoff?id=handoff_id

    Browser->>Router: Request organization callback handoff endpoint
    Router->>Cell1: Request organization callback handoff endpoint
    rect rgb(255, 255, 153)
      note right of Router: Routing based on org-path in URL
    end

    Note over Cell1, DB: User Provisioning & Session Creation via ID Token Handoff
    Cell1->>EB: Get ID token handoff slot
    Note right of Cell1: bucket_type=ID_TOKEN_HANDOFF<br/>bucket_value=handoff_id (from query param)
    EB->>Cell1: Return encrypted user identity data
    Cell1->>Cell1: Decrypt user identity data
    Cell1->>EB: Destroy ID token handoff slot
    Note right of Cell1: Clean up after successful handoff
    Cell1->>DB: Lookup user by email or identity in the `identities` table
    alt User exists without linked Google identity
        Cell1->>DB: Get user from the users table
        Cell1->>DB: Link user to Google identity - Insert into identities
    else User does not exist
        Cell1->>DB: Insert into users
        Cell1->>DB: Insert into identities
    end
    Cell1->>Cell1: Create Rails session
    Cell1->>Router: Redirect to intended destination
    Note right of Cell1: HTTP 302 to originally requested resource<br/>or default dashboard
    Router->>Browser: Redirect to intended destination
~~~

</details>
