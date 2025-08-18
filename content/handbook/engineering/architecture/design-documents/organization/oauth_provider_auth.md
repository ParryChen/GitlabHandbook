---
title: Organizations - Authentication - OpenID/OAuth Provider
status: proposed
creation-date: "2025-07-31"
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

This design details how the authentication flow where GitLab acts as the OpenID/OAuth provider will work with organizations.

## Motivation

With the introduction of the [Cells Architecture](../cells/_index.md) and the [Organizations](../_index.md), all features
that work at an instance level need to be adapted to be compatible with the new architecture.
Authentication is a key impacted area as several flows currently work instance-wide.

The aim of this proposal is to provide details on how the GitLab as OpenID/OAuth provider flow works.

This flow depends on OAuth applications that represent OAuth clients that rely on GitLab as the provider. These
applications can currently be classifed as:

- **Instance-level applications**: Created by administrators, available to all instance users
- **Group-level applications**: Created within groups, available to all instance users
- **User-level applications**: Created by individual users, available to all instance users

Regardless of the level at which the applications are created, any user with a GitLab account is allowed to login with
GitLab as the OAuth provider.
In the new architecture, GitLab.com continues to operate as a single authentication domain.
This means users, regardless of the cell they belong to, must be able to authenticate with OAuth applications transparently.
Ensuring a unified authentication experience across cells requires changes in how OAuth applications are stored, accessed, and routed.
want to authenticate with the same OAuth application.

### Goals

- Define how the GitLab as an OpenID/OAuth provider flow works in conjunction with Cells and Organizations.
- Specify how routing of requests will work.
- Ensure backward compatibility with no breaking changes for customers.
- Enable seamless user experience before and after migration.

### Non-Goals

- Designing other authentication flows, these will follow later.
- Defining how an unauthenticated request will be routed to the correct cell, this will also follow later.
- Addressing authorization or permission management.
- Password flow will not be supported as it will be [deprecated](https://docs.gitlab.com/update/deprecations/#resource-owner-password-credentials-grant-is-deprecated)

### Current State

[GitLab's implementation of an OpenID/OAuth provider](https://docs.gitlab.com/integration/oauth_provider/) depends on the
[Doorkeeper](https://github.com/doorkeeper-gem/doorkeeper) gem and it's [OpenID extension](https://github.com/doorkeeper-gem/doorkeeper-openid_connect).

<details>
<summary>Current OAuth Authorization Code Flow - Sequence Diagram</summary>

~~~mermaid
sequenceDiagram
    participant User as User/Browser
    participant Client as Grafana
    participant Gitlab as Gitlab Rails
    participant DB as Gitlab Postgres Database

    Note over User, DB: OAuth 2.0 Authorization Code Flow with OpenID Connect - GitLab as the OIDC Provider, Grafana as the Client

    User->>Client: Select login with Gitlab
    Client->>User: Redirect to OIDC authorization URL
    Note right of Client: GET /oauth/authorize?response_type=code&client_id=...<br/>&redirect_uri=...&scope=openid profile email&state=...&nonce=...

    User->>Gitlab: Access authorization endpoint
    Gitlab->>DB: Fetch Doorkeeper::Application by client_id
    Note right of Gitlab: It also queries the DB for existing tokens and grants,<br/> but generates a new grant anyway
    Gitlab->>User: Present login form
    User->>Gitlab: Submit credentials
    Gitlab->>DB: Validate credentials
    Gitlab->>Gitlab: Create Rails session

    Gitlab->>User: Redirect to consent page (if required)
    Note right of User: GET /oauth/authorize?response_type=code&client_id=...<br/>&redirect_uri=...&scope=openid profile email&state=...&nonce=...
    User->>Gitlab: Grant permissions
    Note right of User: POST /oauth/authorize?response_type=code&client_id=...&redirect_uri=...<br/>&scope=openid profile email&state=...&nonce=...&authenticity_token=...

    Gitlab->>Gitlab: Retrieve OAuth request from session
    Gitlab->>DB: Verify against Doorkeeper::Application (redirect_uri)
    Gitlab->>DB: Store code in `oauth_access_grants` table
    Gitlab->>User: Redirect with authorization code
    Note left of Gitlab: redirect_uri?code=AUTH_CODE&state=...

    User->>Client: Browser follows redirect with code
    Client->>Client: Validate state parameter

    Client->>Gitlab: Exchange code for tokens
    Note right of Client: POST /oauth/token grant_type=authorization_code <br/> code=AUTH_CODE client_id=... client_secret=...
    Gitlab->>DB: Fetch Doorkeeper Application and Access Grant
    Gitlab->>Gitlab: Create token with reference to user and application
    Gitlab->>DB: Store tokens in `oauth_access_tokens` table
    Gitlab->>DB: Set `revoked_at` on Access Grant
    Gitlab->>Client: Return tokens

    Client->>Client: Validate & decode ID token
    Note right of Client: Verify JWT signature, iss, aud, exp, nonce claims

    Client->>Client: Extract user identity
    Note right of Client: Get sub, email, name from ID token claims

    Client->>Gitlab: Get additional user info (optional)
    Note right of Client: GET /oauth/userinfo Authorization: Bearer ACCESS_TOKEN

    Gitlab->>Client: Return user profile

    Client->>Client: Create user session
    Client->>User: User logged in successfully

    Note over User, DB: Making API calls with access token

    User->>Client: Request protected resource
    Client->>Gitlab: API call with access token
    Note right of Client: Authorization: Bearer ACCESS_TOKEN

    Gitlab->>DB: Validate access token
    Note right of Gitlab: Also verify JWT signature

    Gitlab->>Client: Return protected data
    Client->>User: Display content

    Note over User, DB: Logout

    User->>Client: Logout request
    Client->>Gitlab: End session (optional)
    Note right of Client: GET /oauth/logout? id_token_hint=...& post_logout_redirect_uri=...

    Gitlab->>User: Redirect after logout
    Client->>Client: Clear local session
~~~

</details>

## Proposal

This proposal depends on the `oauth_applications` being available for querying cluster-wide, but this will be done with
some caveats - we introduce the concept of realm-level and organization-level OAuth applications - and only realm-level
applications will be queryable globally.

There will be no breaking changes to any of the currently used endpoints, including the `.well-known` endpoints.

### Key Changes

- OAuth applications can be configured as realm-level and organization-level applications.
- All realm-level applications will be [published/synced to the Topology service](../cells/topology_service.md#claim-service)
and will be available for querying globally. Cells may choose to cache some of the realm-level application details since
they are queried several times in the flow.
- All current OAuth applications will be realm-level, to ensure backward compatibility.
- All new OAuth applications will be organization-level by default, this includes group and user level applications.
- The decision on whether this setting should be visible to the customer and modifiable by the customer should be taken
along with Product.
- Access grants and access tokens will be scoped to an organization.
- Access grants and access tokens will be [routable](../cells/routable_tokens.md).
- Each cell will have it's own OpenID keys, but the [keys endpoint](https://gitlab.com/oauth/discovery/keys) will
include keys from all cells, so these keys are also synced to the Topology service.

### Proposed Flow - Sequence Diagrams

<details>
<summary>Authorization Code Flow</summary>

~~~mermaid
sequenceDiagram
    participant Browser as User/Browser
    participant Client as Grafana
    participant Router as HTTP Router
    participant TS as Topology Service
    participant Cell1 as User Owning Cell
    participant DB as Postgres

    Note over Browser, DB: OAuth 2.0 Authorization Code Flow with OpenID Connect - GitLab as the OIDC Provider, Grafana as the Client (Realm wide Application)
    Note over Browser, DB: User requests Login with Gitlab on Grafana, already logged into Gitlab
    Browser->>Client: Request Login with Gitlab on Grafana
    Client->>Browser: Redirect to OIDC authorization URL
    Note right of Browser: GET /oauth/authorize?<br/>response_type=code&redirect_uri=...
    Browser->>Router: Request OAuth authorization endpoint
    Router->>Cell1: Request OAuth authorization endpoint
    rect rgb(255, 255, 153)
        note right of Router: Routing based on session cookie
    end
    Cell1->>DB: Lookup OAuth application in local DB
    rect rgb(255, 255, 153)
        Note left of Cell1: Fallback to Global DB when not found. <br/> Maybe cache the response?
    end
    Cell1->>TS: Lookup OAuth app by client id
    TS->>Cell1: Return application details
    Cell1->>Cell1: Validate OAuth Request parameters

    alt Consent is required
    Cell1->>Cell1: Store OAuth request in session
    Cell1->>Router: Redirect to Consent page content
    Note right of Router: /oauth/authorize?<br/>response_type=code&redirect_uri=...
    Router->>Browser: Redirect to Gitlab OAuth Consent page
    Browser->>Router: Grant permissions to Gitlab
    Note right of Browser: POST /oauth/authorize?response_type=code<br/>&client_id=...&redirect_uri=...<br/>&scope=openid profile email&state=...&nonce=...&authenticity_token=...
    Router->>Cell1: Submit request with granted permissions
    rect rgb(255, 255, 153)
        note right of Router : Routing based on user session cookie
    end
    Cell1->>Cell1: Retrieve OAuth request from session
        Cell1->>DB: Lookup OAuth application in local DB
    Cell1->>Cell1: Fetch OAuth application from cache?
    Cell1->>Cell1: Verify redirect_uri
    Cell1->>DB: Store code in `oauth_access_grants` table
    Note right of Cell1: Authorization code is routable.<br/> `application_id` refers to the global `application_id`
    Cell1->>Router: Redirect to Grafana with authorization code
    Note left of Cell1: redirect_uri?code=AUTH_CODE&state=...
    Router->>Browser: Redirect to Grafana with authorization code
    else Application is trusted
    Cell1->>DB: Fetch existing OAuth Access token
    Cell1->>DB: Store code in `oauth_access_grants` table
    Note right of Cell1: Authorization code is routable.<br/> `application_id` refers to the global `application_id`
    Cell1->>Router: Return `redirect` view contents with authorization code
    Router->>Browser: Return `redirect` view contents with authorization code
    Browser->>Browser: Redirect to Grafana with authorization code
    end

    Browser->>Client: Browser follows redirect with code

    Client->>Client: Validate state parameter
    Client->>Router: Exchange code for tokens
    Note right of Client: POST /oauth/token grant_type=authorization_code<br/>code=AUTH_CODE client_id=... client_secret=...
    Router->>Cell1: Submit request for token
    rect rgb(255, 255, 153)
        note right of Router : Routing based on auth code
    end
    Cell1->>DB: Fetch OAuth Application and Access Grant
    Cell1->>Cell1: Fetch OAuth application from cache?
    Cell1->>Cell1: Create token with reference to user and application
    Cell1->>DB: Store tokens in `oauth_access_tokens` table
    Cell1->>DB: Set `revoked_at` on Access Grant
    Cell1->>Client: Return tokens
    Client->>Router: Get user profile info
    Router->>Cell1: Request user profile info
    rect rgb(255, 255, 153)
        note right of Router : Routing based on OAuth access token
    end
    Cell1->>DB: Fetch access token
    Cell1->>Cell1: Validate access token
    Cell1->>Router: Return user profile info
    Router->>Client: Return user profile info
    Client->>Client: Create user session
    Client->>Browser: User logged in successfully
~~~

</details>

<details>
<summary>Client Credentials Flow</summary>

~~~mermaid
sequenceDiagram
    participant Client as User/Client
    participant Router as HTTP Router
    participant TS as Topology Service
    participant Cell1 as Application Owning Cell
    participant DB as Postgres

    Note over Client, DB: OAuth Client Credentials Flow with Gitlab as OAuth Provider
    Client->>Router: Request an access token with client_credentials type
    Note right of Client: POST /oauth/token grant_type=client_credentials<br/>&client_id=...&client_secret=...&organization_id=...
    Router->>Cell1: Request OAuth access token endpoint
    rect rgb(255, 255, 153)
        note right of Router: Routing based on client_id
    end
    Cell1->>DB: Lookup OAuth application in local DB
    Cell1->>DB: Validate client credentials
    Cell1->>DB: Fetch existing Access Tokem
    Cell1->>Cell1: Create token with reference to application
    Cell1->>DB: Store tokens in `oauth_access_tokens` table
    Cell1->>Client: Return tokens
~~~

</details>

<details>
<summary>Device Authorization Grant Flow</summary>

~~~mermaid
sequenceDiagram
    participant Client as Device
    participant Browser as User/Browser
    participant Router as HTTP Router
    participant TS as Topology Service
    participant Cell0 as Application Owning Cell
    participant Cell1 as User Owning Cell
    participant DB as Postgres

    Note over Client, DB: OAuth 2.0 Device Authorization Grant Flow - GitLab as the OAuth Provider (Realm wide Application)
    Client->>Router: Request device authorization
    Note right of Client: POST /oauth/authorize_device?<br/>client_id=client_123<br/>&scope=api
    Router->>Cell0: Request OAuth device authorization endpoint
    rect rgb(255, 255, 153)
        note right of Router: Routing based on client id
    end
    Cell0->>DB: Lookup OAuth application and device grant
    Cell0->>Cell0: Validate OAuth Request parameters
    Cell0->>DB: Store device credentials in oauth_device_grants
    Cell0->>Router: Return device authorization response
    rect rgb(255, 255, 153)
        note left of Cell0: Add client id to verification URI
    end
    Router->>Client: Return device authorization response

    Client->>Browser: Display user instructions
    Note right of Client: "To authorize this device:<br/>1. Go to: /oauth/device<br/>2. Enter code: BDWD-HQPK"
    Client->>Client: Start polling for authorization

    Note over Browser, DB: User is already logged into Gitlab
    Browser->>Router: Navigate to verification URI
    Note right of Browser: /oauth/device?client_id=client_123
    Router->>Cell1: Request device verification page
    rect rgb(255, 255, 153)
        note right of Router: Routing based on user session cookie
    end
    Cell1->>Router: Return Consent page content
    Router->>Browser: Render Gitlab OAuth Consent page
    Browser->>Router: Grant permissions to Gitlab
    Note right of Browser: POST /oauth/device/confirm?<br/>client_id=client_123&user_code=BDWD-HQPK
    Router->>Cell1: Submit request with granted permissions
    rect rgb(255, 255, 153)
        note right of Router : Routing based on user session cookie
    end
    Cell1->>DB: Lookup OAuth device grant in local DB
    Cell1->>TS: Lookup OAuth device grant by client id
    TS->>Cell1: Return device grant details
    rect rgb(255, 255, 153)
        note right of TS : Device grants also need to be published to TS
    end
    Cell1->>DB: Store OAuth device grant in local DB
    Cell1->>TS: Delete OAuth device grant by id
    Cell1->>Router: Return device verification page with user code input field
    Router->>Browser: Render device verification page
    Browser->>Router: Enter user code
    Router->>Cell1: Submit user code
    rect rgb(255, 255, 153)
        note right of Router: Routing based on user session cookie
    end
    Cell1->>DB: Lookup OAuth device grant
    Cell1->>DB: Update OAuth device grant with user_id and set user_code to `null`
    Note over Client, DB: Device polling for authorization
    Client->>Router: Request OAuth token with device code
    Note right of Client: POST /oauth/token?<br/>grant_type=urn:ietf:params:oauth:grant-type:device_code<br/>&client_id=client_123&device_code=e71e3cf...
    rect rgb(255, 255, 153)
        note right of Router: How do we route this to the user owning cell?
    end
    Router->>Cell1: Request OAuth token with device code
    Cell1->>DB: Lookup OAuth application in local DB
    Cell1->>TS: Lookup OAuth application by client id
    TS->>Cell1: Return application details
    Cell1->>DB: Lookup OAuth device grant in local DB
    Cell1->>DB: Lookup existing OAuth access token
    Cell1->>DB: Delete OAuth device grant
    Cell1->>DB: Store OAuth access token
    Cell1->>Router: Return tokens
    Router->>Client: Return tokens
~~~

</details>

### Open Questions

The following questions will be addressed later:

- When a user who is not yet logged in to GitLab uses GitLab as the OAuth provider, the request will be partially
handled by the application owning cell before being transferred to the user owning cell. At this point, we also need to
transfer the original OAuth request parameters from one cell to the other. This is also a problem for flows where Gitlab
is the OAuth Client. 
- How do we propagate the deletion of a realm-level OAuth application to the individual cells so that they can clean up
the associated authorization grants and tokens?
