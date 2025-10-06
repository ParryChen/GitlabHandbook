---
title: Tier 2 Escalations
---

## Overview

Tier 2 on-call rotations provide specialized subject matter expertise during incident response. These teams serve as escalation points when incidents require domain-specific knowledge beyond the scope of the primary Engineer On Call (EOC).

## When to Escalate to Tier 2

Escalate to a Tier 2 team when:

- The incident requires deep domain expertise in a specific service
- The EOC has identified the problem area but needs specialized assistance
- Performance issues or outages are isolated to a specific subsystem

## How to Escalate

To page a Tier 2 team:

1. Use the `/inc escalate` command in Slack or click to escalate in the right sidebar of the incident UI
2. Select the appropriate team from the "Oncall team" dropdown menu
3. Provide a clear message describing the issue and what assistance is needed

## Available Tier 2 Rotations

### Gitaly

**Expertise Areas:**

- Git repository storage, access, and replication issues
- Gitaly service performance and node failures
- Repository corruption or data integrity concerns
- Git operations (clone, fetch, push) failures

**When to Escalate:**

- High error rates on Git operations
- Repository access failures affecting multiple projects
- Gitaly node or cluster issues

**Coverage:** 24x5 (Monday-Friday, business hours)

---

### Database Operations (DBO)

**Expertise Areas:**

- PostgreSQL performance, replication, and failover
- Query performance issues, deadlocks, and connection pool problems
- Database migrations blocking deployments
- PgBouncer and database capacity issues

**When to Escalate:**

- Database performance degradation or replication lag
- Failed migrations blocking deployments
- Connection pool saturation
- Slow queries impacting application performance

**Coverage:** 24x5 (Monday-Friday, business hours)

---

### AI

**Expertise Areas:**

- AI Gateway and Code Suggestions availability
- Model serving infrastructure and AI feature performance
- Token usage, rate limiting, and AI provider integrations

**When to Escalate:**

- AI features unavailable or degraded
- High error rates from AI services
- Model serving or AI Gateway connectivity issues

**Coverage:** 24x5 (Monday-Friday, business hours)

---

### DevOps Rails

**Expertise Areas:**

- Rails application errors and performance issues
- Sidekiq job processing and queue backlogs
- Memory leaks and application deployment problems
- Feature flag rollouts and API endpoint issues

**When to Escalate:**

- Application-level errors (500s, 422s) with unclear cause
- Sidekiq queue backlogs or processing failures
- Memory issues in Rails processes
- Application deployment failures requiring rollback

**Coverage:** 24x5 (Monday-Friday, business hours)
*Note: APAC coverage utilizes IMOC rotation during APAC hours*

---

## Future Rotations

Additional Tier 2 rotations are being evaluated and onboarded. Teams under consideration include:

- **Delivery/Release Management** - Deployment pipeline and release issues
- **Runners** - CI/CD runner infrastructure and job execution
- **Observability** - Monitoring, metrics, and logging infrastructure
- **Networking** - Network connectivity and routing problems

## Coverage Expectations

- **24x5 Coverage**: Monday 00:00 UTC through Friday 23:59 UTC
- **Response SLA**: 15 minutes during coverage hours
- **Weekend/Holiday Coverage**: Critical escalations go to IMOC and Infrastructure Leadership

## Related Pages

- [Incident Management](/handbook/engineering/infrastructure/incident-management/)
- [Tier 2 On-Call](/handbook/engineering/infrastructure/incident-management/tier2-oncall/)
- [Engineer On Call](/handbook/engineering/infrastructure/team/ops/oncall/)
