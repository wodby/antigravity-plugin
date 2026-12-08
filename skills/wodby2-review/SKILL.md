---
name: wodby2-review
description: Review a Wodby 2 app environment, an app or a whole organization without changing anything, and report what is unhealthy, unprotected or out of date, with what to fix first. Covers failed tasks, service health, backups, domains and certificates, resources, replicas and pending upgrades.
---

# Review what is running

Use this workflow when asked whether an environment, an app or the organization is healthy, safe or ready for production, or simply to "check" it. It reads and reports. Change nothing: a finding is fixed with `wodby2-environment`, `wodby2-data`, `wodby2-cluster` or `wodby2-troubleshoot`, when the user asks for the fix.

## Decide the scope

- One environment: review it in full.
- One app: review each of its environments; a production one first.
- The organization: start from `list_apps` and `list_clusters`, review production environments in full and summarize the rest. Say which environments you did not look at.

Use `list_envs` to tell what an environment is for. A finding weighs differently on production than on a development environment; a paused development environment is not a problem.

## Gather the evidence

Read before judging, and judge only from what a tool returned.

1. State: `show_app_status` for the app, its environments, services, latest build and deployment, and whether an environment is outdated or needs a rebuild or a deployment.
2. Recent failures: `list_tasks` with the FAILED and TIMED_OUT statuses for the environment. A failure that a later successful run of the same kind followed is history, not a finding.
3. Services: `list_app_services`, then `get_app_service_pods` for each enabled service. Restarts, pods that are not ready and services that do not run the replicas they are set to are findings.
4. Resources: `get_app_service_resources` and `get_app_services_metrics`. Look for containers without a memory limit, usage close to a limit, and a request far above what is used.
5. Domains: `list_app_routes`. Look for domains whose DNS does not reach the cluster, domains without a certificate, and a production environment served only on its generated domain.
6. Backups: `list_backup_presets` and `list_backups` for the environment. Look for data that no preset covers, a schedule that is turned off, and the age and status of the last backup.
7. Cluster: `get_cluster`, `get_cluster_metrics` and `list_cluster_node_metrics` for the cluster the environment runs on. Look for nodes that are not ready, memory or CPU close to capacity, and pending infrastructure upgrades.

Metrics are a reading of now, not a history. Say so instead of drawing a trend from one reading.

## Judge

Sort findings by what they put at risk, in this order:

1. **Data that can be lost**: a service that stores data with no backup, backups that fail, a last backup older than its schedule.
2. **An application that is down or about to be**: pods that are not ready or keep restarting, a failed latest deployment, a cluster with no room.
3. **Users who cannot reach it safely**: a domain that does not resolve, a missing certificate.
4. **A single point of failure on production**: one replica of a service that can run several, a single-node cluster.
5. **Drift**: an outdated stack, pending cluster upgrades, a rebuild or deployment that is due.
6. **Waste**: resources reserved far above use, environments that could be paused.

Do not report a setting as a problem only because it differs from a default. A single replica is right for a database that cannot run several; a development environment needs no HSTS.

## Report

Lead with one sentence: healthy, healthy with things to fix, or at risk. Then the findings in the order above, each with the environment and service, what you saw, why it matters and the fix in one line. Finish with what you could not check and why. Keep praise and restated configuration out of it.

Offer to fix the first finding; do not start fixing.
