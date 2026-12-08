---
name: wodby2-data
description: Protect and move the data of Wodby 2 applications and databases. Covers backup destinations and schedules, taking and verifying backups, restoring a backup, importing a dump or files, copying data from one environment to another, and standalone databases with their DBs and users.
---

# Protect and move data

Use this workflow for anything that reads or writes an application's stored data as a whole: backups, restores, imports, copies between environments, and databases. Data operations are the ones that cannot be taken back, so each has a check before and a check after.

## Know what holds data

`list_app_services` shows an environment's services; database and file-storing services expose backup and import operations, described in the service's contract (`get_service_contract`). `list_databases`, `list_database_dbs` and `list_database_users` show standalone databases.

A container-based database belongs to its app environment and is backed up through its app service. A managed database is a resource of its own, at a cloud provider, with its own backups page.

## Backups

1. Look first: `list_backup_presets` and `list_backups` for the resource. Do not give a resource a second schedule.
2. Choose the destination. Without a storage integration, backups go to Wodby Blob Storage: no bucket to manage, a paid subscription required, billed per stored GB. With a storage integration (`list_integrations` with `types: ["STORAGE"]`) they go to the user's bucket, whose lifecycle and cost are theirs. Say which and what it costs before creating anything.
3. Schedule with `create_backup_preset`: a daily window outside the application's busy hours, in the user's time zone. A preset for the whole environment covers every service that can be backed up; a preset for one service and backup type is for an exception.
4. Prove it: take one backup with `create_backup` using the preset's destination, follow the task, and confirm in `list_backups` that it completed with a plausible size. A schedule that has never produced a backup protects nothing.

To download a backup's file, the user opens the environment's or database's Backups page in the dashboard. Where `get_backup_download` is available to you, it returns a time-limited link that works for anyone holding it: give it only to the user who asked, and never post it elsewhere.

Scheduled backups do not run while an environment is paused. A backup that was never restored is a hope; suggest restoring into a non-production environment once.

## Restore and import

An import replaces what the target holds. Before one:

1. Confirm the exact target with the user: environment, service or database DB. Restoring into the wrong environment is the classic accident.
2. Take a fresh backup of the target, unless it is empty or the user declines, and wait for it to complete.
3. For a production target, offer maintenance mode for the duration (`set_app_environment_maintenance_mode`).

The source is a completed backup (`list_backups`; its file must not have been deleted), an archive at a URL, or an upload, which only the dashboard can do. A backup can be imported into another app only inside the same organization and ownership boundary.

A database import through the service's init volume is transactional: Wodby imports into a new volume and switches the service to it only if the import succeeds. A files import unpacks into the running volume and is not.

`create_import` starts an import where that tool is available to you. Where it is not, give the user the exact steps: the environment's Data page, Imports, New import, the source and the target. Never work around a missing import tool by other means.

Afterward: follow the task, read its log on failure, check the service is healthy (`get_app_service_pods`), turn maintenance mode off, and have the user confirm the application shows the expected data.

## Copy production to another environment

This is an import whose source is a production backup. The same steps apply, with two more:

- Production data contains personal data and live credentials. Ask whether the copy needs to be sanitized, and say that Wodby copies it as it is. A database backup can exclude the contents of chosen tables where the service supports it.
- After the import, the target runs production's data with its own configuration. Outgoing email, payment keys, cron jobs and webhooks of a non-production environment should not act on real users; check the environment's variables and cron schedules before it is used.

## Standalone databases

`create_database` creates a managed database at a cloud provider through an integration; it is billed by that provider. `create_database_db` adds a DB to it. Passwords never pass through these tools: where one is needed Wodby generates it, and the user reveals it in the dashboard. Creating a database user and deleting a database, a DB or a user are done in the dashboard unless those tools are available to you and the user asked for exactly that.

## Report

State what was backed up, restored or moved, from where to where, the task and its result, and how the result was verified. Name what the user still has to check themselves.
