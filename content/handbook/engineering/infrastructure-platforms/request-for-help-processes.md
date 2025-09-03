---
title: "Infrastructure Platforms Department Request for Help Process"
description: "Infrastructure Platforms standardized approach to manage RFH issues."
---

# Background 

The Infrastructure Platforms department is restructuring how inbound support requests are handled to help us triage and respond to requests within in a reasonable amount of time. 

Our current model of team members responding to Slack questions is no longer scaling. As an example, the #infrastructure-lounge Slack channel has 800 members and generates approximately 200 messages per month. Without a process we're creating constant interrupts for team members and missing urgent requests in the noise. 

## Current Challenges

- Scale Problem: Every message in #infrastructure-lounge becomes an interrupt for nearly all Infrastructure Platform engineers
- Inconsistent Response: Not every team member gets the help they need due to irregular message handling
- Bystander Effect: Questions without clear ownership often go unanswered
- Knowledge Gaps: Requesters often don't know which team to ask

# New Process Overview

## Philosophy

This process should be as generic as possible, leaving as much of the decision making in the individual teams and groups as possible, while still offering guidance on the best way to solve this common problem. 

We want to enable teams with a process and tools that can help, but each team is different and should use the approach that works best for them. 

It should limit duplication of data and issue templates.

It should have a single source of truth on how to request help that we direct people to for all group level questions.

## Structure

1. Group Responsibilities

- Designate a DRI (Directly Responsible Individual) per group to coordinate request handling
- Implement a triage process for general questions
- Establish SLA expectations (typically 1 business day response time)
- Create a Slack workflow automation for general questions
- Implement a continuous improvement process

2. For General Infrastructure Questions:

- Route to centralized Request for Help (RFH) repository: gitlab-com/saas-platforms/saas-platforms-request-for-help
- Categorize and redistribute to appropriate teams as needed

3. Team Responsibilities

- Use Slack workflow automation with emoji reactions to route requests to appropriate team trackers
- Each team maintains their own issue templates and triage processes
- Each team confirms that the single source of truth is updated to route people correctly
- Implement a continous improvement process

4. Continuous Improvement

- Regular Analysis: Weekly/monthly review of request patterns and categories
- Documentation Updates: Improve self-service documentation based on common questions
- Process Iteration: Adjust routing and handling based on data and feedback
- Toil Reduction: Use analytics to identify and address systemic issues causing repeated requests

## Automation and Tools

### Slack Workflow Emojis

Automated responses directing users to appropriate issue trackers

### Issue Templates

 Standardized templates for different request types including standardized labels

### Triage Bot Integration

Where applicable, automated issue assignment and labeling

### Analytics Dashboard

 Track request volume, response times, and categories using GitLab's Value Stream Analytics