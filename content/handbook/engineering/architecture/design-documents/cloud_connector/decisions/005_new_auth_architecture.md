---
title: "Cloud Connector ADR 005: New Auth architecture"
toc_hide: true
---

## Context

GitLab is working on [redesigning its auth stack](https://gitlab.com/gitlab-org/architecture/auth-architecture/design-doc).

We [found](https://gitlab.com/gitlab-org/gitlab/-/issues/545931) that Cloud Connector would benefit from this proposed new architecture in several ways:

- **Improve security:**
  - Reduce the number of GitLab-managed keys from 2 to 1
  - Reduce the number of token types used from 2 to 1
  - Reduce scope of tokens from "tenant" to "end user"
  - Minimize permissions granted by these access token
- **Reduce maintenance overhead:**
  - Reduce token issuer systems from 3 to 1
  - Reduce architectural drift between single- and multi-tenant setups

## Decision

Rework Cloud Connector's architecture to align with New Auth, with the following key changes:

- Collapse the 2 existing tokens types (IJWTs, UJWTs) into a single user-scoped token
- Centralize token issuing logic from GitLab Rails (multi-tenant IJWTs), CDot (single-tenant IJWTs) and cloud backends (UJWTs) into STS (Secure Token Service)
- Centralize entitlement authority in CDot as the SSoT (for both single- and multi-tenant use cases)
- Synchronize CDot-issued credentials to IAM_TS RPC service and its underlying database

## Proposal

### Concepts and terms

**Existing today:**

- CC backend: GitLab-hosted cloud service such as the AI gateway that uses Cloud Connector auth
- RSA PKey: GitLab-held private key (root key) used to sign credentials used for accessing GitLab cloud services
- JWK: JSON Web Key, a JSON-based representation of these RSA keys
- JWT: JSON Web Token, a JSON-based representation of an access or identity token
- IJWT: Cloud Connector specific instance-scoped JWT (where instance means customer)
- UJWT: Cloud Connector specific user-scoped JWT (obtained from CC backend by narrowing down a given IJWT)

**Borrowed from New Auth proposal:**

- URT: Uniform Request Token holding end-user entitlements
- STS: Mints tokens before a request passes into Rails, where it expands into session context
- PDP: Holds and executes logic as it relates to granting user entitlements encoded in a token
- IAM_TS: Query and update IAM data, including Cloud Connector entitlements and customer keys

**New in this proposal:**

- Cloud Credentials (CloudCreds): A set of credentials encoded as a JWS (see [Cloud Creds data structure](#cloudcreds-data-structure))

### Design criteria

- **Cloud entitlement front-loading.** All cloud entitlements should be readily accessible in the Rails user session, not just right before making requests upstream.
  - Streamlines permission frameworks (Cloud Connector vs Declarative Policy)
  - Simplifies business logic and improves developer ergonomics in Rails monolith
  - Reduces likelihood for security holes
- **Only user-scoped access tokens.** A token entering a CC backend service will always be tied to an end-user, not an instance or namespace. There will be only one kind of Cloud Connector token.
  - Reduces complexity in existing token management
- **Principle of least privilege.** A token minted to access cloud services contains the least amount of privileges necessary to access endpoint relevant to the originating request.
  - Reduces blast radius of leaked bearer tokens
- **Only short-lived tokens.** A token minted to access cloud services will be short-lived (minutes).
  - Reduces blast radius of leaked bearer tokens
- **Minimize drift between single- and multi-tenant setups.** In all cases, entitlements are issued and signed by CDot, and tokens are always minted in the same service component (the STS).
  - Reduces maintenance overhead as a result of two separate Ruby implementations and key holders
  - Cloud backends only need to discover keys held by CDot
- **Minimize need for company-wide managed secret keys.** Only CDot will hold a root key to verify CloudCreds.
  - Reduces maintenance overhead and security risks arising from holding more than one GitLab-managed key
- **No new components or infrastructure.** Build purely on systems already proposed with New Auth.
  - Minimizes system complexity and maintenance

### CloudCreds data structure

Cloud Connector credentials (CloudCreds) are a [JWS](https://datatracker.ietf.org/doc/html/rfc7515) consisting of:

- A private key in JWK encoding, which can be used by any STS instance around the world to mint Cloud Connector tokens
- A short-lived (3 days) certificate for this key, signed with the GitLab-held root key
- A set of cloud entitlements, describing what a customer may access in GitLab cloud infrastructure
- A cryptographic signature, created using the GitLab-held root key

CloudCreds are the primary vehicle by which we can delegate trust to self-managed customers who make
requests into GitLab cloud infrastructure. In a nutshell, customer-local STS instances will be able
to sign tokens for use with CC backends using their own private key, while Cloud Connector
backends can validate these tokens by first validating the corresponding CloudCreds, then using the
enclosed certificate (now proven valid) to validate the token itself.

CloudCreds are emphemeral. While they originate from CDot and may be stored or cached in other systems,
CDot itself does not store CloudCreds itself.
Because their utility expires along with the embedded certificate (after which no more tokens can be validated
with this certificate), new CloudCreds need to be requested from CDot regularly.

CloudCreds will be scoped (and linked) to an Organization.

Because CloudCreds are a JWS, they will consist of:

- A JOSE header
- A JWS Payload
- A JWS Signature

**Payload example:**

```json
{
  "iss": "https://customers.gitlab.com",
  "exp": 1300819380,
  "pkey": {
    "kty": "RSA",
    "n": "skXBc8oG...",
    "e": "AQAB",
    "d": "SKMReqtTa...",
    "p": "6DrXCjo...",
    "q": "xIUPs3Qs...",
    "dp": "tQepOj_KgTeW...",
    "dq": "i-QcdSYx4f...",
    "qi": "1_coWkify3c0...",
    "kid": "(unique key ID)"
  },
  "x5c": [
    "a54sdUGkhd..."
  ],
  "entitlements": {
    ...
  }
}
```

- `iss`: The JWS issuer
- `exp`: Expiration UNIX time
- `pkey`: Private key encoded as JWK, which the customer will use to sign tokens
- `x5c`: Base64-encoded X.509 DER certificate for `pkey`
  - Signed with the GitLab-held private root key
  - Expires at `exp`
- `entitlements`: Cloud entitlements for this tenant or customer. Structure is TBD, but they might
  be segmented by audience, i.e. which CC backend they are valid for

### Request and data flow

At a high level, there are two data flows:

1. An asynchronous (out-of-band) flow, to distribute Cloud Connector credentials.
2. A synchronous (in-band) flow, to mint and validate Cloud Connector credentials.

We will use the AI gateway as a representative example for any CC backend.

Legend:

- _italic text_: New functionality
- normal text: Existing functionality

#### Out-of-band: Customer triggers credential refresh

This flow triggers when a customer buys a new subscription or refreshes their access credentials.

1. Customer purchases subscription on `customers.gitlab.com` (CDot)
2. CDot:
   1. Loads the long-lived, GitLab-owned private root key
   2. _Creates new customer CloudCreds_
   3. On multi-tenant GitLab: Performs callback to Rails with subscription data _including CloudCreds_
   4. On single-tenant GitLab: GitLab instance syncs subscription data from CDot on regular schedule
      _including CloudCreds_
3. Rails:
   1. _Sends Update Notification with credentials to IAM_TS Update API_
   2. _IAM_TS stores credentials in local `pg_iam` DB_

#### In-band: End-user makes Duo request

1. Client requests `/api/v4/code_suggestions/completions` with PAT
2. _L7 Envoy performs pre-auth step with STS and swaps PAT for two tokens:_
   1. A URT representing the GitLab Rails session entitlements (not part of this proposal)
   2. _A JWT for use with the AI gateway specifically_
3. STS:
   1. _Fetches CloudCreds via IAM_TS Lookup API_
   2. _Decodes customer JWK into RSA private key_
   3. _Decodes entitlements superset from JWS_
   4. _Creates new downscoped JWT for AIGW access, signed with customer JWK_
4. Envoy injects tokens into request, then forwards it to Rails
5. Rails receives `/api/v4/code_suggestions/completions`
6. Entitlements from tokens are decoded into GitLab session context
   - _Cloud Connector JWT must also remain intact in the session_
7. Duo business logic runs, acting on entitlements, collecting context etc.
8. Business logic prepares request to AI gateway, attaches CC JWT
9. AI gateway verifies and decodes access token
   1. (async) Obtain public key for GitLab root key from CDot via OIDC key discovery
   2. _Obtain the JWS for this customer (see [JWS distribution](#jws-distribution))_
   3. _Validate signature of the JWS with key from step 1_
   4. _Validate the JWT with the pub key held in the certificate embedded in the JWS_
   5. Verify that entitlements granted in JWS are a superset of entitlements requested in the token
10. AI gateway performs requested operation and returns response

A notable property of this approach is that a Cloud Connector JWT can be at most as powerful
as the total entitlement set encoded in the CloudCreds JWS.

TODO: flow chart

#### JWS distribution

To validate a token, a CC backend must have access to the CloudCreds JWS
because it holds the customer's total set of cloud entitlements as well as the public
key used to validate token signatures.

- **Option 1:** Nested attestation
  - **JWS is embedded in JWT**
  - No additional external state needed
  - Backend first validates inner JWS (with key from CDot) then outer JWT with key from JWS
  - Benefits:
    - Stateless approach, no external state management
    - Lower overall system complexity
  - Drawbacks:
    - Increased token size
- **Option 2:** Attestation delegation
  - **JWS is not embedded in JWT**
  - Only a reference to it (attestation)
  - JWS must therefore be accessible to cloud services
    - CDot could post this to cloud IAM_TS instead of just making it accessible to Rails
      - When validating a JWT, a cloud backend lazily loads the referenced JWS from the cloud IAM_TS
        - Alternatively: Cloudflare worker does this and injects it into the request path
  - Benefits:
    - Smaller token size
  - Drawbacks:
    - Increased system complexity
    - Additional state management needed

## Iterations

TODO

## Alternatives

TODO
