---
title: "Access Management Policy"
controlled_document: true
tags:
  - security_policy
  - security_policy_acia
---

## Purpose

This policy is intended to outline the access management controls implemented by GitLab.

## Scope

These controls apply to information and information processing systems at the application and operating system layers, including networks and network services.

## Roles & Responsibilities

| Role | Responsibility |
| --- | --- |
| Security Assurance | Responsible for implementing and executing this policy |
| Business or System Owners |Alignment to this policy and any related standards |
| Security Assurance Management (Code Owners) | Responsible for approving significant changes and exceptions to this policy |
| Team Members | Responsible for adhering to the requirements of this policy |

## Policy

1. Each system, whether owned and operated by the organization or externally maintained by a vendor, will have a technical system owner, designated by the Chief Technology Officer, who will specify authorized users of the system, approve requests for access by users and other systems, and remove users when access is no longer needed. The system owner will designate themselves or a team to perform account management functions. The use of automated account management and role-based access control is strongly encouraged whenever practicable. All actions that grant, remove, enable, or disable permissions will be logged. (AC-2, AC-2.1, AC-2.4, AC-3, AC-14)
2. Access to systems will not be granted before the [background screenings](/handbook/people-group/contracts-probation-periods/#background-screenings) and other required pre-onboarding processes have been completed. (AC-2)
3. System owners and account managers will be notified in advance of planned employee transfer or termination events, and as soon as possible in the case of unplanned events. Upon such events, they will revoke all no-longer-necessary access within five business days In the case of an involuntary termination, the organization will revoke access to all systems within a maximum of eight business hours, and in any case as soon as practicable. As part of access termination, the organization will take possession of any organization-owned equipment, including authenticator hardware, in the possession of the employee or contractor, and disable, if possible, or delete the employee or contractor's accounts on all systems. (AC-2)
4. System owners and/or account managers will, not less frequently than once per quarter, review all users with access to their system and determine if access is still required and has been used within the last six months; if it is not, they will remove access and require a new access request to be completed before access will be restored. (AC-2, AC-2.1)
5. Superuser access requests, if granted, will not be granted to a user's day-to-day use account; instead, users must use a separate account with a distinctive name to utilize superuser permissions, and must not use this account for other purposes. Access to superuser privileges will be restricted to personnel requiring such access as part of their role. (AC-2.7)
6. Users will use individually-assigned credentials to communicate with any system that can be configured not to allow shared credentials. Where shared credentials are unavoidable, whenever any employee with access to a shared credential no longer needs that access (through leaving the organization or changing to another role), the system owner or their designee will rotate the credential. If this is not possible, there must be an approved security exemption for the credential explaining why it cannot be rotated, reviewed not less than annually. When stored, credentials must be protected using no less security than the systems to which they grant access. (AC-2, IA-2, IA-5.6, IA-8)
7. Multifactor authentication (MFA), such as a FIDO2 token (in software or hardware) or a PKCS#11 card (for example, a PIV credential), will be required for user access to any system that can be configured to support it. OATH TOTP tokens, or other epoch-based replayable MFA credentials, are acceptable only where non-replayable credentials cannot be used. (IA-2, IA-2.1, IA-2.2, IA-2.8, IA-2.12, IA-8.1)
8. Where it is technically feasible, systems should log and consider as many of the following pieces of data as possible when granting access:
    1. Whether the authenticators (for example, a password, MFA, an mTLS certificate) match the user.
    2. Whether the user is logging in from an expected network or geographic location.
    3. Whether the user is logging in at an expected time.
    4. Whether the user's endpoint has passed applicable security posture checks.
    5. Whether the user's behavior is anomalous or high-risk in some way. (AC-2.12, AC-2.13, IA-3)
9. System owners will be responsible for considering requests to connect systems or transfer information between systems, and will approve or deny such requests (in conjunction with [Security Assurance](/handbook/security/security-assurance/) and [Corporate Security](/handbook/security/corporate/)) before systems are connected. (See also the [Third-Party Risk Management](/handbook/security/security-assurance/security-risk/third-party-risk-management/) process.) Unapproved connections are prohibited, and are subject to termination without notice. Removable media may not be used without an approved security exception, to be reviewed annually. (AC-4, AC-20, AC-20.5)
10. Mobile devices (laptops, phones, tablets) that are connected to organization systems, or used to process organization data, including email, must be configured for full-disk encryption that requires a password to be entered upon system startup, at a minimum. Devices for which this is not possible must be individually approved for connection to organization systems by [Corporate Security](/handbook/security/corporate/). Phones and tablets which are "jailbroken" (the core security measures have been removed) may not be connected to organization systems or used to process organization data at any time. (AC-19, AC-19.5)
11. Users will lock their screen or log out whenever they expect to be inactive for more than 15 minutes. Endpoints with human users will automatically lock their screens after no more than 15 minutes of inactivity. Remote sessions will terminate after no more than 12 hours of inactivity. Unlocking a device, or re-authenticating a terminated session, will require authentication. (AC-2.5, AC-11, AC-12, IA-11)
12. Logs will be monitored for unusual activities or patterns from allowed users. If unusual activities are detected and determined to be of high risk, the associated accounts will be disabled within one hour. (AC-2.12, AC-2.13)
13. When granting access to systems, system owners and account managers will employ the principles of least privilege and separation of duties to ensure that a single person cannot gain excessive permissions or subvert organizational controls. (AC-5, AC-6)
14. Remote superuser access to systems will be appropriately encrypted (see the [Cryptography Standard](/handbook/security/standards/cryptographic-standard/)), and use auditable access mechanisms, following the [Production Infrastructure Access Standard](https://internal.gitlab.com/handbook/security/standards/infrastructure-access-standard/) (internal). (AC-17, AC-17.1, AC-17.2, AC-17.3, AC-17.4)
15. Where passwords or other static credentials are used for system authentication:
    1. Default passwords must be changed on all systems.
    2. Unique passwords must be used for all systems.
    3. Systems must be capable of masking or otherwise not displaying passwords as they are entered.
    4. GitLab team members must be given access to 1Password and strongly advised to use it to generate and store passwords.
    5. Passwords must be stored using appropriate hashes (see the [Cryptography Standard](/handbook/security/standards/cryptographic-standard/)), and may never be stored or transmitted in cleartext, including in source code.
    6. Systems capable of doing so must check for and prohibit commonly-used passwords. (IA-5, IA-5.1, IA-5.7, IA-6)
16. Where public key-based credentials are used for system authentication:
    1. Certificates must be validated, including through a chain of trust linking to an accepted root certificate.
    2. The system must maintain a local revocation data cache quickly to check for certificate revocation. (IA-5.2)

### FedRAMP

In a FedRAMP environment, we make the following changes to the above policy statements:

* AC-2: 24 hours for access no longer required, 8 hours for transfers or changes of need-to-know, 2h for termination.
* AC-11: Logout, not screen lock, required in FedRAMP.
* AC-12 FedRAMP uses 15 minutes inactivity for remote session termination.
* AC-7, AC-8, AC-18 (+ 18.1, 18.3), AC-21, AC-22 are added.
* IA-2.6: MFA must use a separate hardware device with FIPS certification
* IA-2.8: Ban OATH TOTP or other replayable MFA
* IA-4.4: Contractors who are not employed by a GitLab subsidiary must be identified as such in their GitLab usernames.
* IA-5, IA-7: Require FIPS-certified password storage methods and cryptographic modules.
* IA-8.2, IA-8.4: Added.
* IA-12, IA-12.2, IA-12.3, IA-12.5: Added.

## Access Management Standard

For further details on GitLab's access management processes, please review the [Access Management Standard](https://internal.gitlab.com/handbook/security/access-management-standard/) in the Internal Handbook.

## Exceptions

Exceptions to this policy will be tracked as per the [Security and Technology Policy Exception Management Process](/handbook/security/security-and-technology-policy-exception/).

## NIST 800-53r5 Controls in Scope

* AC-2 + 1, 3, 4, 5, 7, 12, 13
* AC-3
* AC-4
* AC-5
* AC-6
* AC-11
* AC-12
* AC-14
* AC-17 + 1, 2, 3, 4
* AC-19 + 5
* AC-20 + 2
* IA-2 + 1, 2, 5, 6, 12
* IA-3
* IA-4
* IA-5 + 1, 2, 6, 7
* IA-6
* IA-8 + 1
* IA-11

### Additionally for FedRAMP

* AC-7
* AC-8
* AC-18 + 1, 3
* AC-21
* AC-22
* IA-2.8
* IA-4.4
* IA-7
* IA-8.2, IA-8.4
* IA-12 + 2, 3, 5

## Revision History

{{< security/revisions-table >}}
