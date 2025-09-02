---
title: "Create:Code Review AI prompts "
description: Common prompts we can use with Duo Chat to be more efficient
---

## Responding to requests for help (RFH)

### Use Case / Impact

When responding to a [request for help (RFH)](/handbook/engineering/devops/dev/create/code-review/#requests-for-help-rfh) issue,
we need to generate ideas based on knowledge of the product (features and implementation) to determine a root cause.

To triage and respond to RFH issues faster, Duo Chat can help identify potential root causes,
questions to ask the customer/Support to narrow down the problem, or find relevant past issues.

### Prompt

Open the RFH issue and use these prompts:

```markdown
Investigate this issue, read the feature docs, suggest possible root causes and questions to ask the customer.
```

```markdown
Identify if any other issues in the `request-for-help` project could be related.
```
