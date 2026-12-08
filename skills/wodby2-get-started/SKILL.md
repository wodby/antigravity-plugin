---
name: wodby2-get-started
description: Assess application fit and prerequisites for Wodby 2, connect an agent, and choose an existing stack or the appropriate migration, deployment, troubleshooting, or authoring workflow.
---

# Get started with Wodby 2

Wodby 2 runs applications composed from reusable services and stacks on Kubernetes. These instructions do not apply to Wodby 1.

## Determine the next useful step

- For a suitability question, inspect the application's runtime, build process, workers, scheduled jobs, persistent data, and external dependencies. Compare them with the current [Wodby documentation](https://wodby.com/docs/2.0/) and catalog. State any unsupported or unverified requirements; do not promise migration compatibility or quote unverified prices.
- For an existing Wodby app, identify its organization, project, and app environment. Do not create a duplicate app or cluster simply because an identifier is missing.
- For a new deployment, prefer a suitable catalog stack. Creating custom services, stacks, providers, or infrastructure is not a prerequisite for every app.

An app instance is an app environment; an app service is a running component in that environment. A service defines reusable runtime capabilities. A stack composes services. A provider defines an integration's contract; an integration supplies a configured external connection. Keep these objects distinct.

## Connect and discover

Use the Wodby MCP server configured by the agent's host. If it is not available, direct the user to the [MCP setup guide](https://wodby.com/docs/2.0/dev/mcp/) and continue with public documentation or local artifact preparation. Installing a skill does not authenticate an account or authorize operations.

After the user authorizes account inspection, use `get_current_user`, `list_orgs`, and `list_projects`; use `list_apps`, `list_clusters`, and `list_integrations` only as needed. Resolve ambiguous names before operating. Read the live tool schemas: clients may prefix tool names and older servers may not provide every tool mentioned here.

Review the target environment, available cluster capacity, required external integrations, and build source. Explain missing prerequisites and any provisioning or cost decision. Do not request raw credentials in chat; use the platform's supported authentication and integration setup.

## Route by outcome

- Bring an application running elsewhere to Wodby, including its data and cutover plan: `wodby2-migrate`. Start read-only; connecting MCP does not grant access to the source host or authorize a migration.
- Build a new application from an idea, with Wodby Agent writing the code in a development workspace: `wodby2-create-app`.
- Deploy a new or existing app: `wodby2-deploy`.
- Check whether an environment, an app or the organization is healthy and protected, without changing anything: `wodby2-review`.
- Choose, create, scale or upgrade a cluster, including its Kubernetes version: `wodby2-cluster`.
- Back up, restore, import or copy data, or manage a standalone database: `wodby2-data`.
- Change an existing environment's variables, resources, cron schedules, domains or backups, a service's version, code branch, config files or integrations, protect it with basic auth or Private App Access, move it to another cluster, pause it, or upgrade its stack: `wodby2-environment`.
- Write or repair a repository's Wodby CI pipeline and post-deployment scripts: `wodby2-ci`.
- Investigate a failed build, deployment, task, or unhealthy service: `wodby2-troubleshoot`.
- Define reusable runtime behavior: `wodby2-service`.
- Compose existing capabilities, or bring an existing stack up to date: `wodby2-stack`.
- Define a reusable runtime-variable contract: `wodby2-provider`.

Load the relevant skill if installed. Otherwise use `get_wodby_guidance` with its name, or follow the versioned skill link in the public guidance index. Fetch only the selected workflow, not the entire library. If neither retrieval path is available, explain the limitation rather than inventing operations.

Return a concise fit assessment, the reusable stack or workflow selected, and unresolved prerequisites. An evaluation request remains read-only.
