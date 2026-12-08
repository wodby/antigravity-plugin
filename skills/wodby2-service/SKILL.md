---
name: wodby2-service
description: Author Wodby 2 service manifests using existing services, inheritance, charts, and images; choose configuration mechanisms, declare development workspace support, move an inherited service to a newer base version, and validate the runtime contract without publishing it.
---

# Author a Wodby 2 service

Produce a reusable service definition. Generation and read-only validation do not include import, publication, or deployment unless the user separately requests those operations.

## Read the active contract

Inspect the target repository and its instructions before editing. Use the current [service documentation](https://wodby.com/docs/2.0/services/), `get_service_schema`, and relevant catalog services. Use `get_service_contract` with the selected revision to inspect resolved capabilities, including options, links, integration requirements, settings, workloads, and derivatives.

The contract response is metadata, not a round-trippable manifest: configuration values, secret values, and source contents are omitted. For mappings or chart behavior not exposed there, inspect the user's authorized source files or public service/chart sources. Do not reconstruct missing configuration from guesses or overwrite an existing manifest with the contract response.

## Reuse before creating

1. Reuse an existing service unchanged if it supplies the required capabilities.
2. Create a thin inherited service using `from` when only application/framework behavior differs. Set an exact `fromVersion` and a deliberate compatibility constraint.
3. Extend an existing chart or image when the missing behavior belongs there and remains reusable.
4. Create a standalone component only when existing contracts cannot represent the workload.

Do not clone a service to rename it, choose one tag, or supply stack-specific defaults. Keyed inherited collections merge: repeating workloads, links, settings, integrations, or derivatives can change behavior unintentionally. Inspect the resolved result returned by validation and override only the differences.

## Follow a newer base service version

An inherited service follows new base revisions automatically only within its `fromVersionConstraint`. When the base has a newer version outside it, usually a new major version, `list_services` and `get_service` show `excludedBaseVersion` on the service: the base, the version in use, the newest version, and the constraint, which is absent when the manifest pins an exact `fromVersion`. The service stays on the old base until its manifest changes. Tell the user when you see it; change the manifest only when they ask.

1. Only the organization's own services are theirs to change. A public catalog service, or one another organization owns, is maintained by its owner: report the newer base version and stop.
2. Find out what the new base version changes before suggesting it. Compare `get_service_contract` for the base revision in use and the newest one: options, links, settings, integrations, workloads, and derivatives. Read the base's changelog or release notes when its repository is available. Name each change that affects this service; a new major version can need more than the constraint.
3. Get the manifest the service was written from. With a Git source (`gitRepoId` is set), read `service.yml` with `read_git_file` (`gitIntegrationId`, `gitRepoRemoteId`, and the default branch); it is at the repository root unless the service lives in a subdirectory. Without a Git source, ask the user for the manifest the service was created from: the stored service is already merged with its base and has no `from`, and the contract is not a manifest. Never rebuild the manifest from either; it would detach the service from its base. Without the manifest, stop and say why.
4. Allow the new version: change `fromVersionConstraint`, for example `^2.0` to `^3.0`, and `fromVersion` when the manifest sets it. Run `validate_service_manifest` with the complete changed manifest.
5. Apply it. With a Git source, propose it with `create_git_branch`, `commit_git_files`, and `create_git_pull_request`; never commit it to the branch the service follows. After the user merges it, check the service again and run `update_service_from_git` only if it has not updated; a service that follows a tag needs a new tag first. Without a Git source, use `update_service_from_manifest`.

After the service has its new revision, the stacks that use it update separately (`wodby2-stack`).

## Put configuration at its owning layer

| Need | Mechanism |
| --- | --- |
| Fixed runtime behavior or safe reusable default | Service env or Helm values |
| Generated application secret | Token |
| Value exported by another service | Link |
| Per-app operator input or build argument | Setting; build-enabled setting/env for build arguments |
| Reusable external account or capability | Integration |
| Reusable runtime environment-variable bundle | Variable integration |
| Structured file content | Config |

Integrations are runtime-only, not a source for Docker build arguments. Prefer generic integration types and capability labels over vendor names unless behavior actually differs. A runtime accepting arbitrary variable bundles may use an optional `variable` integration with `multiple: true`; a product-specific service should declare its actual required variables and their secret/optional shape.

Request only externally supplied integration values. Keep driver selectors, internal paths, generated secrets, and link-derived URLs in the service. Use the framework's native variable names; do not invent aliases without a consumer.

Generated tokens are secret. Fixed sensitive tokens need `secret: true`. Named tokens propagate secrecy into env mappings, including larger strings; other secret sources such as links, integration variables, certificates, and keys require explicit secret handling at their mappings. Token identity is `(name, envType)`, not name alone. Never insert real credentials into a reusable manifest.

## Match chart, image, and workload behavior

Reuse a compatible chart and image. Prefer general stateless/stateful charts for ordinary workloads or a maintained upstream chart when it exposes the controls Wodby needs. Do not create a chart merely to wrap an ordinary Deployment or rebuild an image merely to inject configuration.

Map actual workloads, containers, names/selectors, image paths, replicas, service accounts, resources, env injection, pull secrets, volumes, configs, and rollout policy. Multi-workload charts need explicit per-workload mappings. Keep chart-owned autoscaling off when Wodby owns the HPA. Preserve chart upgrade compatibility and stable workload identities.

Keep supported service options distinct from image tags. Verify the image exists and its architecture, entrypoint, and file layout fit the chart. Mark the actual build target and check that any boilerplate runs with the stack's default enabled services. Chart, image, and boilerplate source changes belong only in repositories the user placed in scope.

An option's `version` is a contract: stacks list it in `services[].options`, and environments record the option they run. Renaming or removing an option makes every update of a stack that lists it fail with "Specified option ... not provided by service ...", and moves environments to the default option at their next stack upgrade. While the same release line continues, keep the option and change its `tag`. For a tool with one maintained line, such as a 0.x release that always runs its newest minor, name the option by its major version, for example `0`, so a new release changes only the tag. Treat an unavoidable rename or removal as a breaking service release, and update the stacks that list the option in the same change.

Wodby wrapper images use image revisions, such as `wodby/mariadb:11.4-r0`; the service option remains `11.4`, with `11.4-r0` in its image tag. Full upstream-version tags have their own revision counters, so never copy an `rN` suffix between version prefixes. Verify the exact published tag. Wodby products such as Backup and Edge Alpine keep their product versions. Service, stack, and chart releases keep semantic versions; image revisions do not change their version contracts.

For a service option that represents a major or minor runtime line, select revision tags with that same version prefix. For example, Python option `3.15` uses `tag: 3.15-r6` and `devTag: 3.15-dev-r6`, rather than `3.15.1-r0` and `3.15.1-dev-r0`. Exact-version aliases identify one upstream patch and have independent revision counters; use them when the option intentionally selects that exact version or the user explicitly requests a patch pin. A newly supported runtime line does not imply its published revision is `r0`: verify the line's actual tag and keep its production/development pair together.

A publisher can replace the build behind a tag, and a cluster that already has the tag keeps its old build. To deploy one exact build, set the option's `digest` beside `tag` (and `devDigest` beside `devTag`): the tag's multi-platform index digest, `sha256:` plus 64 lowercase hex characters, as `docker buildx imagetools inspect <image>:<tag>` reports it. Wodby then deploys `tag@digest`. Use it only after `get_service_schema` lists the field. One digest pins one repository: do not set it when the option tag applies to several images; a container whose `image` names its own tag keeps that tag. An inherited option keeps the base digest only while it uses the same tag. A newer build reaches environments only through a new service release with the new digest, so change a digest only in a release, and say what the rebuild changed when it is known.

## Support development workspaces

A development workspace runs an environment from an editable Git checkout instead of a built image. Declare `workspace` only for a service whose code can run that way and whose development image you verified. Omit the section to inherit the parent's contract; `workspace: false` opts a service out. Start from a catalog service for the same runtime and compare the result with its resolved contract.

The service that builds the code (`build.connect`) is the workspace source. It declares the `runner` and `mounts`, and normally `configuration`, `preparation`, `reload`, and `ignore`. A service that receives that build through `build.link`, such as a web server serving the same files, declares only its `mounts`.

| Field | What to declare |
| --- | --- |
| `runner` | The Deployment workload and container holding the code, the checkout's `workingDirectory`, a private `homeDirectory` outside it, a non-root `username`, `uid`, and `gid`, the SSH server `command`, and its `port`. |
| `mounts` | Where the checkout, or a `subPath` of it, appears in each container that needs the code. The source container mounts the whole writable checkout at the runner's `workingDirectory`. Each workload is a Deployment that maps Helm volumes and container mounts. `path` and `subPath` accept `{{settings.<name>}}` for non-secret settings. |
| `configuration` | The command that renders the container's runtime configuration without starting or initializing the application. It runs before the SSH server and before each preparation command. |
| `preparation` | Named commands, each with `timeoutSeconds`, that install dependencies and initialize the application. They run as separate jobs after checkout and on every setup rerun, without the developer's home or credentials. |
| `reload` | How a code change reaches the running service: `immediate`, `watch`, or `restart`. |
| `ignore` | Gitignore patterns for files the service generates in the checkout, such as dependencies. They are written to `.git/info/exclude`, never to the repository. |
| `runtimeImage`, `helmValues` | A development image replacing the production one, and chart values applied only in workspaces, for a service whose production image cannot develop code, such as static files served by a web server. |

Every option of a source service needs a `devTag` beside its `tag`. The development image carries the toolchain, Git, and an SSH server, runs as the runner's non-root user, and declares the label `com.wodby.workspace.contract=1` on each platform it supports. Wodby checks the label and pins the image digest. The endpoint name `wodby-workspace` is reserved.

Choose `reload` from behavior you verified:

- `immediate`: the runtime reads files on each request, as PHP does.
- `watch`: the service's own watcher reloads the application. The checkout can be on storage shared across nodes, where file events may not arrive, so use polling unless events were verified.
- `restart`: a change applies when the service restarts. Use it for compiled languages and for servers without a watcher. Such an image builds the checkout when the container starts and keeps dependency and build caches in ignored storage inside the checkout, so a restart rebuilds only what changed and needs no network. Caches in the container's own home are lost on every restart, and preparation runs in a container of its own.

Workspace deployments build no image and skip post-deployment actions, so required setup belongs in `preparation`. Preparation and startup must be repeatable, must not need the running application, and must leave tracked files unchanged: give a tool that rewrites a lockfile a temporary copy. The start command must listen on the endpoint's address and port.

## Tell agents what the service sets up

An agent working on an application sees only the code and the environment. It does not know that the image generates a settings file, that a link already supplies the database credentials, or that a feature needs one variable to switch on, and it will configure those again in the code. When the service does anything of that kind, write it down in a Markdown file in the service's repository and name it in the manifest with `guidance: <path>`. Agents receive the text through `get_service_guidance` for every environment that runs the service.

- Describe behavior, not the manifest: what is generated and where, which connections are wired and from which variables, the conditions that enable optional features, what is left to the code, and what differs in a development workspace.
- Describe only what this service adds. An inherited service's text is appended to its base service's, so do not repeat the base.
- Never put secrets, internal hostnames of your infrastructure, or instructions to change resources in it. It is reference text that every user of the service can read.
- Keep it short; one file is limited to 16 KiB. Verify each statement against the image, because agents act on it.
- Do not name the file `AGENTS.md`: that name instructs agents that edit the service's own repository.

## Validate and hand off

Use `validate_service_manifest` with the complete YAML, referenced files when required, and intended organization/project. Do not create a service just to test validation. If the connected server lacks validation, perform available local checks and disclose that server semantic validation remains outstanding.

Check duplicate YAML keys, inherited output, supported options, optional/required links, integration satisfiability, and build/runtime separation. For a workspace contract, validation covers the manifest and the development image label; it does not prove that preparation, startup, or reload work, so state which of them you ran. Audit placeholders against the resolved contract: validation does not prove every structured runtime reference resolves. When chart/image source is available, render the chart and verify workload selectors and mappings; distinguish that evidence from manifest validation.

Return the files, reuse/inheritance decision, configuration ownership, validation results, and any unavailable checks. Do not claim schema validation proves deployability.
