---
name: wodby2-deploy
description: Deploy an application to Wodby 2 using an existing stack or app environment, resolve prerequisites, follow builds and deployments, and verify the resulting runtime state.
---

# Deploy an application on Wodby 2

Use this workflow for a requested deployment, not merely a suitability assessment. Read the available tool schemas and preserve the user's chosen organization, project, environment, stack, repository, and revision.

For an application running elsewhere, first use `wodby2-migrate` to establish source compatibility, data isolation, and an approved migration stage. Deploying an environment is not permission to import production data or change traffic routing.

## Choose the deployment path

- Existing app environment: resolve it with `find_environment` or `show_app_status`. Inspect current services, builds, and deployments before choosing a new build, deploying a completed build, or redeploying an existing deployment. These are different operations.
- New app or app environment: inspect `list_public_stacks`, `list_stacks`, and `get_stack_contract`. Reuse a suitable stack. Use `get_service_contract` for the exact service revisions when compatibility is unclear.
- Custom application behavior: use the service or stack authoring skill only if existing contracts cannot represent it. Do not create a new platform component just to change an app setting.

Contracts contain resolved metadata, not editable manifests. Configuration values and credentials are omitted; an omitted value is not an empty setting. Read [deployment documentation](https://wodby.com/docs/2.0/apps/deploys/) for the relevant workflow.

## Resolve prerequisites before creation

Use `prepare_app_creation` or `prepare_app_environment_creation` for new environments. These are read-only preparation calls, not deployments. Use their questions, warnings, and proposed inputs to resolve required services, settings, integrations, build source, and cluster choices. Rerun preparation after changing selections; do not invent IDs or assume a partial plan is ready.

Reuse suitable existing integrations. If an integration must be connected and the available tools cannot configure it, hand off that specific step to the user in Wodby. Do not compensate by copying credentials into manifests or requesting broader access through another transport.

Provisioning a cluster, changing persistent storage, or enabling a paid resource requires the user's authorization for that target and consequence. A tool's `confirm` argument expresses existing approval; setting it is not a substitute for obtaining approval. Do not create a cluster to make a preparation error disappear.

## Execute and follow the whole operation

1. For an authorized new environment, use the appropriate creation tool with the prepared inputs. For an existing environment, choose `create_builds`, `deploy_build`, `create_deployment`, or `redeploy_deployment` according to the required artifact and target. Confirm service selection, source revision, and affected environment.
2. Follow returned task IDs and relevant `suggestedCalls`. Use `wait_for_task` and bounded task logs. Build completion can lead to a separate deployment task; inspect that follow-up before starting another deployment.
3. After a connection failure or timeout, inspect current tasks, builds, and deployments before resubmitting. An uncertain response does not prove the mutation failed.
4. On failure, collect evidence with the troubleshooting workflow. Do not repeatedly rebuild, redeploy, or repeat a task without identifying why a retry is appropriate.

## Verify and report

Distinguish request acceptance, task completion, deployment completion, and runtime readiness. Refresh `show_app_status`, inspect the selected deployment and affected service pods, and report failed or unready components. An application-level smoke test may be appropriate when the user has authorized access to that endpoint; pod readiness alone does not prove application correctness.

Return the environment and deployed revision/build, final task and deployment states, runtime evidence, and any remaining warnings or verification gaps. Never report a deployment as healthy solely because its creation request succeeded.
