---
name: wodby2-stack
description: Author Wodby 2 stack manifests by composing existing services, links, derivatives, options, integrations, and storage, and validate the composition without importing or deploying it. Also bring an organization's existing stack up to date, from its origin, its Git source or newer service revisions, add or remove a service such as Redis, and publish or discard its draft.
---

# Author a Wodby 2 stack

Produce a portable stack using existing service capabilities. Stop after generation and read-only validation unless import, publication, app creation, or deployment is separately requested. To bring a stack the organization already has up to date, follow [Update an existing stack](#update-an-existing-stack).

## Inspect the composition contract

Read relevant [stack documentation](https://wodby.com/docs/2.0/stacks/) and `get_stack_schema`. Inspect the user's existing manifest and target repository instructions. Discover reusable services and inspect each selected revision with `get_service_contract`; use `get_stack_contract` when extending an existing stack.

Contracts expose resolved metadata, not editable manifests. They omit configuration and credential values. Consult authorized source files or public manifests for unexposed behavior; never replace an existing manifest with a metadata response.

Keep the stack-local service name, referenced service name, derivative name, and display title distinct. Match machine contracts, not titles. Reuse general-purpose or framework-specific inherited services before inventing new ones. A stack composes services; it should not repair a service or chart defect.

## Preserve compatible choices

`services[].options` is an allowlist, not merely a default selector. Omit it when all options supported by the service are acceptable. Restrict options only for an actual framework/runtime boundary, database format, extension/protocol constraint, EOL/security requirement, or a deliberately tested support matrix.

Do not narrow choices just because one version is current or a loosely coupled ancillary service is included. A list that names a service's only current option breaks every update of the stack when the service replaces that option. Prefer defaults in the reusable service. If composition needs a different default while retaining choice, include all acceptable options and select the intended default; account for maintaining that allowlist.

Use unversioned service references unless the stack genuinely depends on a particular revision. A pin is a compatibility decision, not a universal safety measure.

## Compose a valid graph

- Map declared source link names to stack-local targets satisfying their type, labels, and option selectors.
- Supply required links. Leave optional links absent when they add unnecessary coupling or cycles.
- Use the actual rewritten derivative name from the resolved inherited service and a unique stack-local name.
- Mark a service required only if the application needs it; keep genuine add-ons optional. Enabled services must have enabled required dependencies.
- Choose the intended main HTTP service explicitly. Use `depends` only for additional real ordering not already expressed by links.
- Separate durable queues/stores from disposable caches when persistence, eviction, or failure policies differ.

## Place values correctly

Keep reusable runtime behavior in the service. Use stack env/Helm overrides for composition-specific defaults, settings for per-app inputs, links for another service's values, and integrations for external connections. Use stack-owned tokens only for deliberately shared secrets; token identity is `(name, envType)`.

Mark sensitive fixed tokens with `tokens[].secret`. Use `services[].options[].disabled` only when an exposed option should be unavailable for selection; it does not disable the stack service itself.

Prefer capability-based integration requirements. Do not hardcode credentials, generated secrets, environment hosts, or account IDs. Do not request service-owned constants from an integration.

## Validate and hand off

Call `validate_stack_manifest` with the complete YAML and intended organization/project. Schema-only validation is insufficient. Fix duplicate mapping keys, nonexistent services/options/workloads/derivatives, incompatible link targets, disabled required dependencies, and cycles. Audit placeholders and integration requirements against resolved service contracts; not every structured runtime reference is proved by the validator.

Check option restrictions, main routing, workers/cron, storage ownership, and resource overrides. Keep optional and disabled combinations coherent. If server validation or necessary source inspection is unavailable, report that limitation instead of creating a stack as a test.

Return the stack files, service reuse decisions, justified option restrictions or pins, and validation results. A valid stack manifest is not evidence that an application has been deployed.

## Update an existing stack

Use this when the user wants a stack their organization already has brought up to date, or a setting of one of its services changed. Look first with `get_stack`:

- `servicesOutdated`: some of its services have newer revisions.
- `draftRevId`: it has unpublished changes.
- `gitRepoRef`: it comes from a Git repository.
- `originStackRevNumber`: the revision of the stack it was copied from. Compare it with that stack's `latestRevNumber`.

Choose the way that matches where the change comes from:

- From Git: `update_stack_from_git` with the branch, tag or commit. It creates a new revision.
- From the stack it was copied from: `sync_stack_with_origin`. It creates a new revision. Its delete options remove what the organization added to or changed in its copy. Leave them off unless the user wants the copy to match the origin exactly, and say what they remove before you use them.
- Newer service revisions: `update_stack_service_revisions`. Given the IDs of the stack services the user chose, it moves only those; with `scope` `STATELESS_ONLY`, services that keep data, such as databases, stay on their revision. Services pinned to their revision never move; name them when they are outdated. When the user wants to skip one offered revision, `ignore_stack_service_revision` stops offering it until a newer one comes.
- One stack service's replicas, required or disabled state, main service or pinning: `update_stack_service`. Find the stack service's ID with `get_stack_contract`.
- A whole new composition for a stack that does not come from Git, such as a manifest the user wrote or reworked: `update_stack_from_manifest` with the complete manifest, after `validate_stack_manifest`. Services the manifest leaves out are removed from the stack. It refuses a Git stack, which changes in its repository, and a stack with an unpublished draft. For one or two services, the tools below are smaller changes.
- A service the stack does not have yet, such as Redis for caching: `add_stack_service` with the organization's or a public catalog service, then `set_stack_service_link` so the services that should use it point at it. Check the service's links in `get_stack_contract` to see which link names exist. `remove_stack_service` takes one out; a required service, or one other services require, is refused.
- What a stack service gives the environments made from the stack: `list_stack_services` names them, `get_stack_service_configuration` shows one service's versions, settings, config files, resources, volumes, variables and cron schedules. Change them with `set_stack_service_config`, `set_stack_service_resources`, `set_stack_service_setting`, `set_stack_service_volume`, `update_stack_service_options`, `set_stack_service_env_var`, `delete_stack_service_env_var` and the `*_stack_service_cron_schedule` tools. Secret settings are refused; the user sets those in the dashboard. A stack from Git is refused too: change its repository instead.

Preview before changing anything: `get_stack_service_update_changelog` for newer service revisions and `get_stack_origin_sync_changelog` for the origin's changes. Tell the user what the release notes say.

Syncing with the origin never moves the copy's existing stack services to other service revisions. When the origin moved one of them to a newer major version, the sync can fail with an error that a link is not provided by that service: the origin added a link only the newer major has. Automatic sync skips such a copy until the service is updated. Move that service with `update_stack_service_revisions` first, then sync again. A major version can change how the service behaves, so show the user its release notes from `get_stack_service_update_changelog` and get their go-ahead before moving it.

### Drafts

`update_stack_service`, `add_stack_service`, `remove_stack_service`, `set_stack_service_link` and the stack service configuration tools save their changes to the stack's draft; all but the first name stack services by their stack-local names, because a draft's stack services have new IDs. `update_stack_service_revisions` publishes its change itself only when the stack had no draft and the result passes the checks; otherwise the change waits in the draft. A draft reaches no environment until `publish_stack_draft`, which checks the main service and required links and changes nothing when they fail: fix what it names and publish again.

A draft that existed before you started may hold changes someone made in the dashboard. Tell the user, and publish or discard it only on their go-ahead. `discard_stack_draft` drops every unpublished change, not only yours.

### Then the environments

A new stack revision changes nothing that runs. Environments on the stack show `stack upgrade available` in `show_app_status`, or `outdated` in `get_app_environment`. Upgrade each one the user wants moved with `upgrade_app_environment_stack`, after previewing it with `get_app_environment_stack_upgrade_changelog`, as `wodby2-environment` describes under Stack upgrades. Environments with automatic stack upgrades move on their own, within their time window. A cluster's infrastructure apps are upgraded together with `upgrade_cluster_infra_apps` (`wodby2-cluster`).

Report the stack, the revision it is on now, what changed in it, whether a draft is left, and which environments still run an older revision.
