---
title: "Duo Workflow ADR 005: Unify Model Context Protocol integration for Duo Workflow"
owning-stage: "~devops::ai_powered"
toc_hide: true
---

## Context

Duo Agent Platform is Gitlab owned AI powered agentic platform providing LLM backed automation of various DevSecOps lifecycle related processes. At the current moment Duo Agent Platform high-level architecture consists of following participants as shown in this design document's [diagram](../_index.md#gitlabcom-architecture):
1. Duo Workflow Service - built with Python, LangGraph based orchestration platform for multi-step LLM interactions
1. Duo Workflow Executor -  twin clients built with TypeScript and GO, which provides integration into external world for an AI agents operating at Duo Workflow Service. Executors both supply additional context information on AI agents demand, as well as takes actions on their behalf (eg: reading and writing files on local filesystem). Executors can be spawned either on a local user machine, or on a CI runner virtual machine.
1. LSP (Language Server) - GitLab Language Server integrating Duo Workflow Executor (among other features) into IDEs

[Tools](https://docs.anthropic.com/en/docs/agents-and-tools/tool-use/overview) - integrations that extends LLM's capabilities beyond its training dataset. Tools are offered as a function that LLM can call to either query data from an external service, or to trigger an action withing the external service.

The [Model Context Protocol (MCP)](https://modelcontextprotocol.io/introduction) defines a standardized way of integrating LLMs with external services (via tools). Since its inception, many official [MCP servers](https://github.com/modelcontextprotocol/servers?tab=readme-ov-file#%EF%B8%8F-official-integrations) have been built. AI agents can use these servers to increase their effectiveness. Understanding the importance of MCP, Duo Agent Platform engineers have already started pilot implementations ([1](https://gitlab.com/gitlab-org/gitlab/-/issues/519938), [2](https://gitlab.com/gitlab-org/editor-extensions/gitlab-lsp/-/merge_requests/1764/), [3](https://gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist/-/merge_requests/2611/)) for integration of MCP support within Duo Agent Platform. In addition importance of an official GitLab MCP server has been recognized and there is an ongoing [effort](https://gitlab.com/groups/gitlab-org/-/epics/18413) to develop one.

## Problem

Duo Agent Platform was designed prior to introduction of MCP. As a result, its core integrations (including GitLab API, local filesystem, and terminal access) do not follow MCP protocol.
This creates disparity between GitLab owned Duo Agent Platform integrations and external MCP servers.
Supporting MCP and non-MCP integrations results in a system that is more expensive to maintain and more likely to be error-prone. 
What is more once recently started [effort to develop the official GitLab MCP server](https://gitlab.com/groups/gitlab-org/-/epics/18413)
will be completed a lot of already existing Duo Agent Platform integrations will have their duplicates within the official GitLab MCP server,
causing GitLab to spent twice as much effort in maintaining redundant solutions.

## Proposal

Implement MCP client support within Executors and centralize GitLab owned Duo Agent Platform integrations built as part of Executors via reusable MCP servers.

Executors shall become [hosts](https://modelcontextprotocol.io/specification/2025-06-18/architecture#host) applications,
offering MCP [clients](https://modelcontextprotocol.io/specification/2025-06-18/architecture#clients) for both 3rd party customer provided MCP servers,
as well as for **GitLab build MCP servers**.

Furthermore new tools instead of being implemented directly within Executors should be added into GitLab owned MCP servers instead.

This change should unify Duo Agent Platform integrations fully with the domain standard for LLMs integrations.

![MCP servers integration](/images/engineering/architecture/design-documents/duo_workflow/diagrams/duo-workflow-mcp-integration-highlvel-diagram.png)

[PoC: Self contained tools as GitLab maintained MCP Servers](https://gitlab.com/gitlab-org/editor-extensions/gitlab-lsp/-/merge_requests/1786)


### Implementation

Executors shall implement complete MCP host specification, managing MCP clients for each configured MCP server.

Duo Agent Platform tools should be implemented within GitLab's MCP servers (instead of being added directly into Executors codebase).
GitLab MCP servers will group different tools into packages when it is reasonable and practical,
for example: all tools that interact with a local filesystem could be implemented as a single _filesystem_ MCP Server,
while GitLab Rails API integration shall be handled via [the official GitLab API MCP server](https://gitlab.com/groups/gitlab-org/-/epics/18413).

In addition packaging purpose related tools into stand alone MCP servers will enable composability for Duo Agent Platform tools, allowing the system to select the most 
appropriate tools based on an execution environment. For example there might be an MCP server offering filesystem integration via an LSP, and another MCP server which will use direct integration with
filesystem. Depending on Duo Agent Platform execution environment (dictating presence or lack of the LSP) Executors will be preconfigured with correct set of MCP servers assuring seamless environment compatibility.

#### Remote MCP servers

##### GitLab API's official MCP server

Duo Agent Platform shall natively integrate with [GitLab API's official MCP server](https://gitlab.com/groups/gitlab-org/-/epics/18413#goals).
Executors will resolve the API's MCP server endpoint based on a connect GitLab instance base address.
Furthermore Duo Agent Platform already generates short lived OAuth token for its APIs
tools following process described in [Duo Agent Platform's architecture blueprint](../_index.md#authentication),
that OAuth token shall be reused for seamless GitLab API's MCP server authentication. 

##### 3rd party remote MCP servers

Duo Agent Platform [already offers](https://docs.gitlab.com/user/gitlab_duo/model_context_protocol/#remote) ability to integrate with remote 3rd party MCP servers via [mcp-remote](https://github.com/geelen/mcp-remote#readme)

#### Local MCP servers

GitLab owned local MCP Servers should be vendored along with Executors assuring compatibility, as well as reducing potential friction related to 
downloading and managing multiple dependencies on a client side, on top of that MCPs vendoring should also help with service discovery process described in a [following section](#mcp-discovery) of this document.

In order to vendor GitLab owned MCP servers, they will be published as independent package to GitLab's package [registry via CI/CD pipeline](https://docs.gitlab.com/user/packages/npm_registry/#publish-a-package-with-a-cicd-pipeline).

Executors will manage GitLab MCP Servers via dedicated package managers (eg: `npm` or `pip`), and will have dedicated configuration files eg: `package.json` to control
which version of GitLab MCP Servers are being vendored with.

##### Local MCP Discovery

Each GitLab owned local MCP Server repository should include `mcp.json` file, with a default configuration for an MCP Server (see an [example `mcp.json`](https://gitlab.com/gitlab-org/editor-extensions/gitlab-lsp/-/merge_requests/1786/diffs#721cf765f17ef4b992af1cf791d1b9bc69077d7f_0_4)).
```json
{
  "mcpServers": {
    "simple-file-server": {
      "command": "npx",
      "args": ["/gitlab/gitlab-lsp/vendor/duo_workflow_mcps/duo-workflow-test-project"],
      "description": "Simple MCP server for reading local files",
    }
  }
}
```

During packaging process of each Executor GitLab MCP Servers will be downloaded and vendored. Upon an Executor start up a `/vendor/gitlab/mcps` directory will be
scanned in search of `mcp.json` files for each available MCP Server, which will be combined together forming a config for complete set of GitLab's local MCP Servers

See [discovery procedure built in the PoC](https://gitlab.com/gitlab-org/editor-extensions/gitlab-lsp/-/merge_requests/1786/diffs#57c558b2fab1dbef0f543cdb809aaaa183e0e8f9_26_156)

#### Permissions and approval system

##### The current tools approval system

1. Developers assigning requested tools to agents during a graph implementation via `Toolset`s
2. Users define available tools buckets via agent privileges
3. Users define pre-approved tools buckets through pre-approved agent privileges
4. Workflow at runtime intersect sets of tools that are being defined by agent privileges with requested agent's `Toolset`s to constitute resulting `Toolset`
5. The resulting `Toolset` is being split between pre approved tools allow list, and all other tools
6. Tools from pre approved allowlist are being skipped when resolving tool approval requirements
7. Tools that are NOT included in allowlist trigger tools approval subworkflow before their execution

For more details refer to the Duo Agent Platform [architectural blueprint](../_index.md#tools-permissions-and-approval-system)

##### New MCP approval system

There are few ways in which MCP serves can be integrated into tools approval system, following section outlines them to promote
inclusive conversation. Each of this solutions can be used as a stand alone, or in a complementary fashion with each other.

##### Tool name prefixing

MCP protocol [best practices](https://modelcontextprotocol.io/docs/concepts/tools#tool-name-conflicts) suggests usage of a tool name prefixing on client side as a means to resolve tool names
conflicts. Following that idea Duo Agent Platform can relay on tool name prefixes to tie tools with agent privileges that controls tools approvals.
For example to tie `list_epics` tool with `read_only_gitlab` agent privilege, Duo Agent Platform will be presented with MCP a tool named `read_only_gitlab__list_epics`.

**On MCP server side**

In this approach tools authors will be responsible for assigning tools into a pre existing (or newly created) agent privilege by prefixing name of a tool with the privilege name eg: `read_only_gitlab__list_epics`.

This approach puts more responsibility, but also enables more self-service approach for tools authors. In addition is more self contained then its alternative

**On Executor (MCP client) side**

In this approach tools authors or Duo Agent Platform maintainers will assigning tools into a pre existing (or newly created) agent privilege by, mapping a tool name (eg: `gitlab__list_epics`) and a server id (eg: `gitlab_mcp`) into the agent privilege (eg: `read_only_gitlab`),
which is used to prefix tool name (eg: `list_epics`) resulting in: `read_only_gitlab__list_epics`

That approach grants more control to Duo Agent Platform maintainers with decision how to arrange tool approval systems. It also remove responsibility for understanding tool approval system from tool developers,
at cost of reduced pace of tools delivery, which stems from the fact that newly added tool won't only need to be implemented in an MCP server, but also categorized into agent privilege on the Executor side.

##### Per MCP server approvals

MCP Servers can also be treated as stand alone tool buckets, that users could gate with approvals, or disable at will.

Following that approach each MCP Server will constitute an agent privilege eg: `GitLab Epics MCP Server` would have a corresponding `gitlab_epics` agent privilege.
In the new MCP based approach Duo Agent Platform admins will enable and pre approve MCPs rather then a tool buckets.

In addition [`message McpTool`](https://gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist/-/blob/94e861a26c6209970a1337111814ba105d58ec03/contract/contract.proto#L147) protobuff contract should
include new field `server_id` that is going to identify owning MCP Server, and tie each tool with corresponding approval rule.

##### Per Tool approvals

In situations when current bucket based approval system is too broad, forcing admins to either pre approve tools that they won't be fully comfortable with, or hindering productivity with excessive approvals for tools that are being considered safe to use, it should be possible to supplement the current approach with a per tool based extension. MCP protocol define [tools discovery API](https://modelcontextprotocol.io/docs/concepts/tools#tool-discovery-and-updates) which is used by MCP clients discover available tools, by plugging into this API GitLab could extract list of available tools from each of installed MCP servers.
That tools list then should be presented to Admins as a drill down option of general high level MCP approval settings section.

## Decision

Executors shall implement complete MCP host specification, managing MCP clients for each configured MCP server.

Every new Duo Agent Platform tool should be implemented inside a GitLab owned MCP server.
The currently existing tools implemented as part of Executors, should be deprecated and their development frozen,
they may remain in use as long as there won't be any change required.
If a change to a tool implemented by Executors will be required, that tool should be moved into a GitLab owned MCP server.
Once [the official GitLab API MCP server](https://gitlab.com/groups/gitlab-org/-/epics/18413) will get released,
redundant Duo Agent Platform tools should be removed for Executors.

In addition an automation like [renovate bot](https://gitlab.com/gitlab-org/frontend/renovate-gitlab-bot) should be configured to automatically
propagate GitLab local MCP servers releases to dependant repositories.

## Consequences

- **Pros**
  - Tools implementation is encapsulated to a single repository including tool interface definition, description, and tool implementation, reducing burden related with cross system coordination, or reimplementing tools for each supported client
  - Opportunity to streamline and open up development of Duo Agent Platform integrations
  - Standardized communication architecture for all available integrations  
  - Standardized permissions and approval patterns for all integrations
  - Simplified interoperability of GitLab owned integrations across different execution environment including CI runners, and various IDEs
  - Avoid redundant effort required to maintain tools exposed as official GitLab MCP servers
  - Ability to versions tools
  - Improved backwards compatibility

- **Cons**  
  - A risk of overindexing on a new protocol, that might be subjected to changes, or might get superseded in the future
  - Negative impact on executor start up time caused by added overhead related to launch of broad set of MCP servers
    

## Open questions:

1. Which programming languages should be supported for GitLab maintained MCP Servers? At the current moment available [SDKs](https://modelcontextprotocol.io/introduction) include: Python, TypeScript, Java, Kotlin, C#, Swift and Ruby
1. What will be the impact of starting up multiple MCP servers on workflows time to first response, should some warmup procedure be considered?