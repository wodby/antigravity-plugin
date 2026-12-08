---
name: wodby2-ci
description: Create or repair the Wodby CI pipeline and post-deployment scripts of a repository that builds a Wodby 2 app service, validate both files, and follow the first build. Covers moving the same steps to GitHub Actions, GitLab CI or CircleCI.
---

# Create a Wodby CI pipeline

Produce `.wodby/pipeline.yml`, and `.wodby/post-deployment.yml` when the application needs it, for a repository that is the build source of an app service. Stop after generating and validating the files unless committing them, starting a build or deploying is separately requested.

## Establish what is being built

A pipeline belongs to one repository and builds the app services that use it as their build source. Before writing anything, find out:

- the app, environment and app service (`show_app_status`, `list_app_services`, `get_app_service`), and whether the environment uses Wodby CI or a third-party CI as its default (`get_app_environment`);
- what the repository contains: its dependency and lock files, an existing `Dockerfile`, existing `.wodby/` files and any CI configuration (`list_git_files` and `read_git_file` when the repository is connected through a Git integration, otherwise the user's checkout);
- the service's runtime and its build contract (`get_service_contract` for the service revision the app service runs).

A development workspace has no builds and needs no pipeline. A service built from a public boilerplate already has one in the boilerplate.

Read the [Wodby CI](https://wodby.com/docs/2.0/cicd/wodby-ci/) and [CI/CD](https://wodby.com/docs/2.0/cicd/) pages with `read_wodby_docs` when a detail below is not enough. Do not invent step types, keys or CLI flags.

## Write the pipeline

The supported version is `0.1`. A workflow lists jobs; a job lists steps. The step types are `clone`, `cache_restore`, `cache_save` and `run`.

```yml
version: 0.1

workflows:
  main:
    jobs:
      - build

jobs:
  build:
    steps:
      - clone

      - cache_restore:
          path: ~/.composer/cache
          key: 'composer-{{ hash "composer.lock" }}-v1'

      - run: wodby ci init $WODBY_BUILD_ID
      - run: wodby ci run -- composer install -n --no-ansi

      - cache_save:
          key: 'composer-{{ hash "composer.lock" }}-v1'
          path: ~/.composer/cache

      - run: wodby ci build
      - run: wodby ci push
      - run: wodby ci deploy
```

Keep this order: `clone`, restore caches, `wodby ci init $WODBY_BUILD_ID`, dependency and asset commands through `wodby ci run`, save caches, then `wodby ci build`, `wodby ci push`, `wodby ci deploy`.

- `wodby ci run -- COMMAND` runs the command in a container of the service's image with the checkout mounted. Use `-i IMAGE` for tooling the stack does not have, for example `wodby ci run -i wodby/node:24 -- npm ci`.
- Install dependencies from the lock file (`composer install`, `npm ci`, `bundle install`, `uv sync`), not with commands that change it.
- `wodby ci run` mounts the npm, Composer, Bundler and uv download caches from `~/.npm`, `~/.composer/cache`, `~/.bundle/cache` and `~/.cache/uv`. Persist the one the project uses with `cache_restore` and `cache_save`, keyed by a hash of its lock file. Bump the `-v1` suffix to drop a cache.
- A job may set `working_dir` and `env`; the pipeline may set `env` for every job. In a workflow, `after` orders jobs: `- deploy: { after: [test] }`. Jobs without `after` run side by side.
- `wodby ci build`, `push` and `deploy` take service names to act on some of the services; without names they act on every build target of the build.

Builds must not need runtime credentials. Wodby exports the build-scoped environment variables and settings of the app service's main container into the build, with secrets hidden from logs. Runtime-only values, stack variables and variable integrations are not available in a build. `WODBY_BUILD_ID`, `WODBY_BUILD_NUMBER`, `WODBY_APP_NAME`, `WODBY_ENV_NAME` and `WODBY_ENV_TYPE` are always set.

Add tests or linters as separate jobs that the build job comes `after`, only when the repository already has them and the user wants the build to depend on them.

## Write post-deployment scripts when needed

`.wodby/post-deployment.yml` runs after a rollout that uses the build has completed, in the deployed service. It has the pipeline's syntax without workflows; its jobs run side by side unless ordered with `after`.

```yml
version: 0.1

jobs:
  update:
    steps:
      - run: drush updatedb -y
      - run: drush cache:rebuild
```

Use it for what must happen against the running application and its provisioned database: migrations, cache rebuilds, search index updates. Migrate the provisioned database; do not create databases or run a framework's test mode. A failing script is reported as a warning on the deployment: it does not fail or roll back the deployment, and it can be retried without redeploying. `wodby ci deploy --skip-post-deploy` skips the scripts.

Do not put a step here that the service already runs as its own post-deployment action; check the service contract first.

## Validate

Validate both files with `validate_ci_files` before presenting or committing them, and fix what it reports. Validation checks the structure only: it cannot tell whether a command exists in the image or a path exists in the repository, so check those against the repository and the service contract yourself.

## Deliver and follow the first build

The files take effect when they are in the branch or tag the app service builds from. Committing to the user's repository needs their request; say which files to add when you cannot commit.

When asked to build, start it with `create_builds`, follow the task with `wait_for_task`, and on failure read `get_task_logs` before changing the pipeline. Load `wodby2-troubleshoot` for a build or deployment that keeps failing.

## Third-party CI

The same CLI steps run in GitHub Actions, GitLab CI and CircleCI. The differences:

- the job installs Wodby CLI itself and checks out the code with the provider's own step;
- it runs `wodby ci init $WODBY_APP_SERVICE_ID`, which creates the build, instead of `wodby ci init $WODBY_BUILD_ID`;
- it needs `WODBY_API_KEY` as a secret and `WODBY_APP_SERVICE_ID`, the ID of the app service being built;
- with docker-in-docker, pass `--dind` to `wodby ci init` and persist `.wodby-ci-cache/` instead of the home cache paths.

`.wodby/pipeline.yml` is not read by a third-party CI; `.wodby/post-deployment.yml` still is. The environment's default CI must be that provider, and when the service links a repository in Wodby, only builds from the selected branch, tag or commit are accepted. Read [third-party CI](https://wodby.com/docs/2.0/cicd/third-party/) before writing a provider's workflow file.
