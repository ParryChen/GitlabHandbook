---
title: "Optimizely"
description: "Optimizely is an experimentation tool managed by the Digital Experience team to conduct A/B tests across [about.gitlab.com](http://about.gitlab.com)."
---

## Process

### Step 1: Ideation

Anyone at GitLab can contribute an experiment idea.

1. [Create an issue using the "experiment" issue template](https://gitlab.com/gitlab-com/marketing/digital-experience/about-gitlab-com/-/issues/new?description_template=experiment) and complete the hypothesis section.

2. The issue will be automatically assigned to the DEx Design Manager and Marketing Analyst to complete the remaining sections and experiment setup.

   - **UX Designers**: Responsible for initial experiment setup and variation design using the visual editor.
   - **DEx Engineers**: Handle experiments requiring advanced configurations beyond the visual editor's capabilities.
   - **Marketing Analysts**: Manage audience targeting, traffic allocation, roll-out strategy, and success metrics definition.

3. **Approval Process**: All experiments require approval from the Design Manager, Engineering Manager, Director of DEx, or Marketing Analyst before launching to production.

4. **Localization Considerations**: When determining if separate experiments are needed for localized paths:
   - **Text-based variants**: Consult the Localization team to verify if translated text maintains the intended message. If the meaning differs significantly, create separate experiments for localized pages.
   - **Non-text variants**: Experiment only on the default English page.

### Step 2: Prioritization

We use the following prioritization framework to evaluate experiments and incorporate them into work planning.

#### Impact

The Marketing Analyst will assess the experiment's business impact:

- High traffic page: +2
- Above the fold: +1
- Conversion related (trial, contact sales, purchase): +2
- Top-level navigation: +1
- Addresses an existing issue: +1

**Impact score**: Low: 0-2 points, Medium: 3-4 points, High: 5-7 points

#### Effort

The Engineering Manager will assess the design's implementation complexity:

- **Low effort**: Less than 4 hours
- **Medium effort**: Less than 2 days
- **High effort**: More than 2 days

### Step 3: Design Experiment

1. The Marketing Analyst will define:

   - Audience targeting
   - Traffic allocation
   - Roll-out strategy
   - Success metrics
   - Estimated duration

   **Duration Calculation**:

   1. Use the [Optimizely sample size calculator](https://www.optimizely.com/sample-size-calculator/#/?conversion=3&effect=20&significance=95)
   2. Apply this formula: [(Sample size per variation) × (number of variants)] ÷ daily site traffic = estimated duration

2. The DEx Designer will create mockups in Figma, which require review and approval by the Design Manager.

### Step 4: Optimizely Configuration

#### Experiment Setup

**Naming Convention**:

```text
[Page Name] - [Experiment Name]
```

Examples:

- "Home - Hero Trial CTA"
- "The Source - Sticky CTA"

**Description**: Include your hypothesis, design changes, and a link to the GitLab issue.

**Target By**:

1. Search for existing pages under "Saved Pages" first
2. If the page doesn't exist, click "Create New Page"
3. Use the page path as the Name (excluding the Home page)

Examples:

- Home
- /pricing/
- /sales/
- /solutions/supply-chain/

**Variation Naming Convention**:

- Control: [element name] (e.g., "Control: Get Started")
- Variant: [element name] (e.g., "Variant: Free Trial")

#### Audience Targeting

> "Targeted experiments can generate 41% higher impact on specific audiences than general experiences"

Optimizely offers multiple targeting options:

- **Standard attributes**: Device type, location, browser
- **Behavioral targeting**: Based on web browsing behaviors
- **Third-party integrations**: Google Analytics and 6Sense audiences, including Sales Segments (SMB, MM, ENT)

#### Traffic Allocation

Default to 100% unless the experiment is considered high risk; in such cases, gradually roll out to 100%.

#### Traffic Distribution

- **High-traffic pages**: Use manual 50/50 traffic split
- **Low-traffic pages**: Consider "Stats Accelerator" distribution mode, which allocates more traffic to the currently winning variant to reach statistical significance faster
- **General rule**: Traffic distribution should always be an even split

#### Metrics

**Before creating new metrics**: Verify if the event already exists to avoid duplication.

**Metric Types**:

- **Click Event Metric**: For click-based metrics
- **Page View Metric**: Based on page hits (e.g., confirmation page)
- **Custom Event Metric**: For all other events (requires Google Tag Manager integration)

**Naming Convention**:

```text
[Metric Type] - [Page/Area Name] - [Element Name]
```

Examples:

- "Click - Home - Free Trial"
- "Custom - Contact Sales - Form"
- "Click - Navigation Menu - Platform"

#### Integration

**Required**: Enable "Google Analytics 4" tracking to send Optimizely experiment data to Google Analytics for further analysis.

### Step 5: Announcement

Once the experiment launches, announce it in the #digital-experience-team Slack channel for team visibility.

### Step 6: Analysis and Next Steps

Once the experiment reaches statistical significance (ideally 95% confidence), the Marketing Analyst will provide final results and declare a winner in the issue.

**Optional**: Share results in the #digital-experience-team Slack channel.

**Next steps based on results**:

- **If the variant wins**: The Designer will:

  - Roll out the variant to 100% of traffic
  - Create a new Engineering issue to implement the winning design permanently
  - Turn off the experiment after the permanent implementation goes live

- **If the control wins**: The Designer will turn off the experiment.
