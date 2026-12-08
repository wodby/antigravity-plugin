# Wodby

Wodby deploys and runs applications on Kubernetes clusters that you connect or create. This plugin connects your
agent to the Wodby MCP server and adds skills for planning a migration, deploying, configuring, reviewing and
troubleshooting Wodby 2 applications, and for authoring your own services and stacks.

## Before you start

- You need a [Wodby](https://wodby.com) account. These skills apply to Wodby 2 only.
- The plugin connects to `https://mcp.wodby.com/mcp`. The first time a Wodby tool runs, a browser window opens in the
  Wodby dashboard: sign in, choose the organization the agent may access, and approve the requested permissions.
- A new connection can only read. When a task needs more, such as starting a deployment or changing a setting, Wodby
  asks for that permission in a new consent screen. The agent acts with your own Wodby permissions in the
  organization you chose.
- The agent's access to your source code comes from your editor, not from Wodby.

## What you can ask

| Skill | Use it to |
| --- | --- |
| `wodby2-get-started` | Check whether an application fits Wodby 2 and choose the next workflow. |
| `wodby2-create-app` | Create a new application from a stack, a boilerplate, a repository and a cluster. |
| `wodby2-migrate` | Plan a move from another host, rehearse it on staging, and cut over production only when you approve it. |
| `wodby2-deploy` | Deploy an app environment, follow its builds and deployments, and check the result. |
| `wodby2-environment` | Change variables, resources, replicas, cron schedules, domains, certificates and stack revisions. |
| `wodby2-connect` | Connect your code to the database, cache, search and mail services Wodby runs for it. |
| `wodby2-data` | Set up backups, restore them, import dumps and copy data between environments. |
| `wodby2-cluster` | Choose, compare costs, create, scale and upgrade a cluster. |
| `wodby2-ci` | Write and fix the CI pipeline that builds your app service. |
| `wodby2-review` | Report what is unhealthy, unprotected or out of date, without changing anything. |
| `wodby2-troubleshoot` | Find the cause of a failed build, deployment or running service from logs, tasks and metrics. |
| `wodby2-service` | Author and validate a service definition. |
| `wodby2-stack` | Compose services into a stack, validate it, and keep it up to date. |
| `wodby2-provider` | Reuse an integration or validate a custom variable provider. |

Example prompts:

- Assess this existing application and plan its migration to Wodby 2 without changing anything.
- Diagnose the failed deployment for my Wodby app.
- Show the status of my app's staging environment, including its latest deployment.

A migration plan does not approve a deployment, and approving staging does not approve a production cutover.

## Documentation

- [Connect an agent to Wodby](https://wodby.com/docs/2.0/dev/mcp/)
- [Skills](https://wodby.com/docs/2.0/agents/skills/)
- [Permissions and audit history](https://wodby.com/docs/2.0/agents/permissions/)
