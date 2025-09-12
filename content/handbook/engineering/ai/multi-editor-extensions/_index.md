---
title: Multi Editor Extensions Group
description: "We own and maintain code editor extensions for JetBrains, Visual Studio, Neovim & Eclipse IDEs, as well as contributing to the Language Server bringing GitLab’s core features and AI capabilities directly into developer workflows"
---

## 🚀 Vision
We bring GitLab’s core features and AI capabilities directly into developer workflows, unlocking productivity by making GitLab accessible in the tools developers use every day.

---


## 🚀 Team Members

{{< team-by-manager-slug "aelhusseiny" >}}

---

## 🤝 Stable counterparts
Below are our [stable counterparts](/handbook/leadership/#stable-counterparts)

{{< group-by-slugs dashaadu mcorren sam_reiss>}}

---

## 👨‍💻 Scope
### Our team owns the following products:
1. **GitLab Extension for JetBrains**
   1. [Repo](https://gitlab.com/gitlab-org/editor-extensions/gitlab-jetbrains-plugin)
   2. [Docs](https://docs.gitlab.com/editor_extensions/jetbrains_ide/)
   3. [Backlog](https://gitlab.com/groups/gitlab-org/-/issues/?label_name%5B%5D=Editor%20Extensions%3A%3AJetBrains)
   4. Slack Channel: [#f_jetbrains_plugin](https://gitlab.enterprise.slack.com/archives/C02UY9XKABH)
2. **GitLab Extension for Visual Studio**
   1. [Repo](https://gitlab.com/gitlab-org/editor-extensions/gitlab-visual-studio-extension)
   2. [Docs](https://docs.gitlab.com/editor_extensions/visual_studio/)
   3. [Backlog](https://gitlab.com/groups/gitlab-org/-/issues/?label_name%5B%5D=Editor%20Extensions%3A%3AVisual%20Studio)
   4. Slack Channel: [#f_visual_studio_extension](https://gitlab.enterprise.slack.com/archives/C0581SE363C)
3. **GitLab Extension for Eclipse**
   1. [Repo](https://gitlab.com/gitlab-org/editor-extensions/gitlab-eclipse-plugin)
   2. [Docs](https://docs.gitlab.com/editor_extensions/eclipse/)
   3. [Backlog](https://gitlab.com/groups/gitlab-org/-/issues/?label_name%5B%5D=Editor%20Extensions%3A%3AEclipse)
   4. Slack Channel: [#f_eclipse_plugin](https://gitlab.enterprise.slack.com/archives/C07MKHCFGHG)
4. **GitLab Extension for Neovim**
   1. [Repo](https://gitlab.com/gitlab-org/editor-extensions/gitlab.vim)
   2. [Docs](https://docs.gitlab.com/editor_extensions/neovim/)
   3. [Backlog](https://gitlab.com/groups/gitlab-org/-/issues/?label_name%5B%5D=Editor%20Extensions%3A%3ANeovim)
   4. Slack Channel: [#f_neovim_plugin](https://gitlab.enterprise.slack.com/archives/C05BF7L6PEX)

### As well as co-own with the [Core Editor Extensions](/handbook/engineering/ai/core-editor-extensions/) team:
1. **GitLab Language Server**
   1. [Repo](https://gitlab.com/gitlab-org/editor-extensions/gitlab-lsp)
   2. [Backlog](https://gitlab.com/groups/gitlab-org/-/issues/?label_name%5B%5D=Editor%20Extensions%3A%3ALanguage%20Server)
   3. Slack Channel: [#f_language_server](https://gitlab.enterprise.slack.com/archives/C05B1PFHRPU)

---

## 🏗️ How we work
Something about how we take this as an iterative approach

### Issues' state
We use the issue `Status` field to indicate state, following the [Product Development Flow](https://handbook.gitlab.com/handbook/product-development/how-we-work/product-development-flow/)
. To keep things simple, we focus on the main states below and optionally use others when appropriate.

- **New →** Not yet prioritized or refined.

- **Planning breakdown →** Needs team attention soon (within ~1–2 months); gather scope, risks/deps, acceptance criteria.

- **Ready for development →** Immediate priority; clear scope; should be picked up next and ideally completed within ~2 weeks.

- **In dev →** Assigned DRI(s), milestone set, work in progress.

- **In review →** Implementation complete; MR opened and under review/verification.

- **Blocked →** Cannot proceed due to a dependency or external constraint; comment the blocker and next check-in date.

- **Closed →** Done (or closed as duplicate/won’t fix) with outcome noted.

**Note:** We chose `Planning breakdown` & `Ready for development` as these statues exist on both Issues and Tasks, letting us build one unified set of boards and embedded tables with a single status filter easily.

### Issues Boards
- [By assignee]()
- [By Status]()


### Tickets' refinement
Every two weeks we run a refinement checkpoint to keep the top of the backlog current and focused. The goals are to re-prioritize and adopt to the changing requirements, and customer issues support needed so the next tickets to pick up are always clear,, and give everyone a chance to surface and champion issues (new/urgent bugs, tech improvements or debt). This cadence provides consistent oversight to confirm priorities, capture new work, and prevent items from slipping through.

{{% details summary="This is the summary text, click me to expand"%}}

#### [Rolling Backlog Issue](https://gitlab.com/gitlab-org/editor-extensions/meta/-/issues/248)
This updated ticket is the output of this refinement process, it serves as a visible, prioritized, and team-reviewed top-of-backlog list for every scope we own.

**Note:** We also take into account most thumbed up tickets to make sure we also capture community feedback.

#### How to Participate (for team members)
To contribute or push a ticket forward:
- Add one of these labels:
    - [`group::editor extensions`](https://gitlab.com/gitlab-org/editor-extensions/meta/-/issues?label_name%5B%5D=group%3A%3Aeditor%20extensions)
    - [`Category:Editor Extensions`](https://gitlab.com/gitlab-org/editor-extensions/meta/-/issues?label=Category%3AEditor%20Extensions)
- Set the status to one of (see [Issues' state](#issues-state)):
    - `Planning breakdown`
    - `Ready for development`
- Comment as needed
  - Comment in the relevant issue itself or in the rolling backlog ticket if your comment is more relevant there e.g. more about order of issues than about a particular issue
  -  tag EM + PM in your comment
  -  For example, comment why this issue is not longer needed, should not be priotize now, is blocked by other work, is urgent or time-sensitive, is missing info, etc..

#### How to Participate (for non-team members)
If you want to bring an issue to the attention of the team, please create an issue, if no issue exist yet, then reach out on [#g_editor-extensions](https://gitlab.enterprise.slack.com/archives/C058YCHP17C)

#### Flow

1. **EM + PM async pre-pass**: Review the backlog, slack pings, re-order, de-duplicate, link and move issues as needed to prepare the initial draft update of the [Rolling Backlog Issue](#rolling-backlog-issue)

2. **Team async review (timebox ~30 min, triggered by Slack reminder)**: Review the [Rolling Backlog Issue](#rolling-backlog-issue), include any issues you want to push forward, and validate the current priorities if they make sense, and comment as needed
   - Feel free to move tickets directly, just please comment your reasoning and tag EM + PM
   - Please bring your own tech improvement ticket you want to include
   - Don't spend time deep investigating any issue at this point, just high level overview of the priorities is enough
3. **EM + PM Sync call:**  Read team comments, confirm ranking, make trade-offs, and pick target deliverables for the next two weeks. (and once every month use this output to create a milestone planning ticket that can be subject to change with the next refinement)


{{% /details %}}


### Planning
### Team sync meetings
### Weekly async updates
### Issues labels & statuses
### Retro?

---

## Dashboards and Monitoring

---

## Useful Links

