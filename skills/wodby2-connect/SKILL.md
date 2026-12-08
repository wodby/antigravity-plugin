---
name: wodby2-connect
description: Connect an application's code to the services Wodby 2 runs for it, such as a database, cache, search, mail or file storage. Covers finding out what Wodby already generates and wires for the services of an environment, using it instead of adding settings to the code, and adding a service that is missing. Applies to deployed environments and development workspaces.
---

# Connect code to its services

Use this before adding connection settings, credentials, hosts or a settings file to an application that runs on Wodby, and whenever the user asks to "install", "set up" or "configure" a database, cache, search, mail or storage for it. Wodby runs those services next to the application and usually has connected them already. The common mistake is to configure in code what the platform has configured, which leaves two sources of truth and credentials in the repository.

## Find out what is already set up

1. Resolve the environment (`show_app_status` or `find_environment`) and list its services with `list_app_services`. A service that is disabled is not running and is not connected.
2. Call `get_service_guidance` for the environment. Each service that has notes says what it generates, which connections it wires, the conditions that must hold, and what is left to the code. The notes belong to the service revision the environment runs. An inherited service's notes start with those of the service it is based on.
3. Call `list_app_service_env_vars` for the application's service. A variable with a link as its origin exists because another service is linked: `DB_*`, `REDIS_*` and similar names carry the host, port, name and credentials of that service. Quote variable names, never secret values.
4. When the notes mention a generated file, read it in the running container or the workspace before deciding anything. Generated files are rewritten on start: never edit them, and never copy their values into the repository.

A service that has no guidance can still be wired through its links. Its variables are then the whole contract.

## Use what is wired

- Read connection details from the variables the service receives, or rely on the generated configuration the notes describe. Do not hardcode hosts, ports, names or passwords.
- Inside an environment a linked service is reached by its app service name as the host, as the link's variables show.
- Keep the include or hook that loads Wodby's generated configuration, and keep project settings where the notes say they take effect.
- Where the notes name a condition, such as a module, package or variable that enables a feature, meet that condition. Do not build a parallel configuration.

## When something is missing

- The service is not in the environment or is disabled: enable it in the environment's services and make sure it is linked to the application's service, then deploy. The variables and generated configuration appear with that deployment.
- A variable that switches a feature on is not set: set it on the application's service with `set_app_service_env_var` and deploy that service. `wodby2-environment` covers variables and applying them.
- The stack has no such service: say so. Adding a service to a stack is the stack owner's decision (`wodby2-stack`).
- A library or module is missing from the code: that part belongs in the repository, through the project's package manager.

## In a development workspace

A workspace runs the same services against the live checkout, with the same variables and generated files, so everything above applies. Code changes are immediate; a change to services or variables still needs a deployment of the environment, after which the generated files are written again.

## Check and report

Verify against the running application, with the check the service's notes suggest or with the application's own status command. Report what was already wired, what you changed in the code and in the environment, and what the user still has to do.
