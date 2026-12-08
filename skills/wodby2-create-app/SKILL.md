---
name: wodby2-create-app
description: Create a new application from what the user wants to build, recommending the stack, boilerplate, repository and cluster, then hand the coding to Wodby Agent in a development workspace and take the result to production.
---

# Create an application from an idea

Use this workflow when the user wants a new application built, for example "make me a booking site" or "start a FastAPI service with a database". For an application that already exists elsewhere, use `wodby2-migrate`; for an existing Wodby app, use `wodby2-deploy` or `wodby2-environment`.

## Recommend at every step

Every choice below has a best option for most users. Recommend it with a one-line reason, then name the alternatives; never present a neutral list. When only one option makes sense, state it and go on. When a prepare tool returns `recommended` on an option, offer that option unless the user's goal says otherwise. When you ask with `ask_user`, mark the recommended answer.

## 1. Understand what to build

Ask only what changes the choices: the language or framework the user prefers, if any; whether the app stores data; whether it needs background jobs, search or email. One short round of questions is enough. Do not ask about names, domains or sizes that have defaults.

## 2. Choose the stack

- Look first: `list_stacks` for the organization's own stacks, and `list_public_stacks` with `workspace_ready=true` for catalog stacks in which Wodby Agent can write code. A stack that cannot run a workspace cannot be coded here; say so if the user's choice is one.
- Recommend the stack closest to what the user described, for example: Next.js for a JavaScript web app, Node.js for a JavaScript API, Django for a Python app with an admin and an ORM, FastAPI for a Python API, Flask for a small Python app, Laravel or PHP for PHP, Rails or Ruby for Ruby, Go for a Go service, WordPress for a content site or blog, Drupal for structured content, HTML for a static page. Use `get_stack_contract` when the services matter, for example whether a database is included.
- A public stack must be duplicated into the organization before an app uses it (`duplicate_stack`); preparation says so when needed.
- Do not author a new service or stack for a new application unless no stack fits; then use `wodby2-stack`.
- Confirm the stack with `ask_user` before going on: the stack you recommend, marked recommended with why, and the other stacks that fit, so the user can choose differently. Change the plan when they do.

## 3. Decide where the code lives

Wodby Agent works in a development workspace, which needs a repository the user owns. Decide this before you create anything: copying a boilerplate creates its repository as part of the app's creation.

- Never create the repository yourself with `create_git_repository`. App creation with `CLONE` creates it and copies the boilerplate in; a repository created first makes app creation refuse the name.
- Find Git integrations with `list_integrations` and `types: ["GIT"]`, then confirm which one with `ask_user`:
  - Several: ask which one to use. Recommend GitHub, then GitLab, then Bitbucket, unless the user's words say otherwise.
  - One: ask whether to use it, and offer connecting another provider instead.
  - None: recommend connecting GitHub under Integrations in the dashboard and wait for the user; never ask for a token in the chat. If they only want to see the starter app running, an app can build the boilerplate as it is (`PUBLIC`), but nobody can change that code and no workspace can use it.
- Check the chosen integration with `check_git_access` before you plan a repository under it. When creating a repository or pushing is denied, tell the user the returned fix in plain words and wait, or offer another integration; an unknown check is not a refusal. A workspace also needs to open pull requests to reach production, so mention a denied pull request check too.
- The stack's default boilerplate is copied into a new private repository: `workspace.source` with `build_source_type` `CLONE`, the `boilerplate`, `integration_id` and `new_repo_name`. Name the repository after the app, check with `list_git_repositories` that the name is free, and say where it will be created. The approval of the app's creation names the integration and the repository again.
- When the user names an existing repository, read it first (`list_git_files`, `read_git_file`), check with `check_git_access` and its `repository_id` that the integration can push to it, and connect it (`CONNECT` with a base `git_ref`) instead of copying a boilerplate.

## 4. Choose where it runs

Preparation recommends a cluster. An existing cluster with enough capacity is usually best. Without one, recommend a demo cluster for trying the app; it is temporary. Wodby Cloud is a convenience recommendation for a persistent app when the user wants Wodby to operate its infrastructure; say that it is billed before you create it. When cost or another hosting preference matters, load `wodby2-cluster` and compare the suitable options before accepting preparation's default. Production alone does not make Wodby Cloud the cheapest choice.

## 5. Create the app with its workspace

1. `prepare_app_creation` with the stack, `execution_mode` `WORKSPACE`, a `workspace` with a working branch such as `workspace/first-version` and the source from step 3, and the cluster choice. Answer its questions and rerun it until it is ready.
2. Summarize what will be created: the app, its workspace environment, the repository, the cluster and anything billed. Then `create_app_from_stack` with the same arguments.
3. Follow the creation task with `wait_for_task`. The boilerplate is copied into the repository and the workspace is set up before it can take work.

## 6. Hand the coding to the workspace

Call `start_workspace_agent_chat` with the workspace environment and the task. The message is all the workspace agent knows, so write it completely: what to build in the user's words, the stack and boilerplate it starts from, the features to add, and how to check the result works, for example the page to open or the command to run. Keep one coherent piece of work per chat.

- When it returns `started: false`, the workspace is still being set up: wait for the returned task and call again.
- When it says AI credits are used up, stop and tell the user. Name what they can do: buy tokens, upgrade to a paid plan or raise the AI spending limit under the organization's AI credits. Do not retry.
- Only the workspace's owner can start its agent. That is the user who created the workspace; if someone else must code, they create their own workspace.

Give the user the workspace chat's link from `dashboardPath`. The workspace agent asks them there before it pushes, or before every command, depending on the workspace's approval setting. Its changes reach the repository on the working branch.

## 7. Take it to production

When the user is happy with the workspace:

1. Open a pull request from the working branch with `create_workspace_pull_request`; the user reviews and merges it.
2. Create a production environment with `prepare_app_environment_creation` for the app. Its choices recommend building the app's own repository at the branch the workspace merges into; pass that `build_source`. Recommend a persistent cluster rather than a demo cluster.
3. Follow the build and deployment as in `wodby2-deploy`, and give the user the environment's link and URL.

## Report

Say what was created and where: the app, its environments, the repository and branch, the cluster, the workspace chat. Name anything still open, such as a pull request to merge or a production environment not yet created. Never describe the app as working because creation succeeded; the workspace agent's checks and the deployment's state are the evidence.
