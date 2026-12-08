---
name: wodby2-provider
description: Choose an existing Wodby 2 integration contract or author and validate a custom variable provider for reusable runtime configuration. Does not implement new OAuth or infrastructure providers.
---

# Author a Wodby 2 variable provider

First decide whether a provider is needed. This workflow produces a validated manifest, not a configured external account. Importing a provider, creating an integration, and attaching it to a service are separate operations requiring the user's request and available capabilities.

## Reuse an existing contract

1. Prefer an existing typed provider when the capability is already modeled: SMTP, storage, registry, database, Git, CI, Kubernetes, or Private App Access.
2. Reuse a built-in variable provider when its fields fit.
3. Use an existing generic variable integration slot when the application intentionally accepts arbitrary runtime variables.
4. Create a custom variable provider only for a missing, reusable runtime-variable bundle.

Consult the current [provider documentation](https://wodby.com/docs/2.0/providers/) and the user's available catalog. `list_integrations` lists configured integrations, not every available provider. If provider discovery is unavailable through MCP, use public documentation or ask the user to inspect Providers; do not claim no provider exists based only on that list.

Do not create a provider for fixed service behavior, generated application secrets, link-derived values, a one-off app setting, or merely renaming existing variables. Provider variables are runtime-only and cannot supply build arguments. Typed provisioning, OAuth, permission audits, and new infrastructure behavior are outside custom variable providers.

## Define the variable contract

Read `get_provider_schema` and the [custom variable provider guide](https://wodby.com/docs/2.0/providers/custom-variable-providers/). Generate `provider.yml`; for a multi-provider repository use `index.yml` with unique relative provider directories.

- Custom providers support only `variable` kinds. Do not copy `permissionAudit`, `scope`, or typed kinds from public provider definitions.
- Omit a top-level `version`; Wodby manages custom provider revision numbers.
- Keep the local manifest name stable. Wodby namespaces the resulting provider name with its organization; use that full name when a workflow requests its machine name.
- Define only externally supplied values. Keep driver constants, internal paths, generated tokens, and link-derived values out.
- Choose stable field names, labels, output variables, secret types, optionality, and justified validation rules. Avoid regexes or selections that unnecessarily reject legitimate values.
- Mark credentials as secret fields but do not put real credential values in the manifest. Reject duplicate YAML keys and aliases.
- Set `requireSecretsOnChange: true` on a non-secret field that decides where a saved secret is sent, such as a host, base URL, domain, or site. Changing that field then requires entering the saved secrets again, so an edit cannot send them to another server. Do not set it when the address is fixed by validation, when only part of it can change under a fixed domain, when the provider has no secret, or when the secret only signs requests and is never sent.

## Match consuming services

Inspect the consuming service's resolved integration requirements with `get_service_contract` where available. Match type, labels, options, and required variable names/secrecy/optionality. Prefer a typed generic contract when Wodby needs semantics beyond environment injection.

Use provider-specific service mappings to adapt an existing variable shape, rather than duplicating the provider. Runtime services accepting arbitrary bundles may expose `variable` with `multiple: true`; product-specific services should request their actual variable contract. Keep output names stable when updating a provider and evaluate existing integrations' compatibility separately.

## Validate and hand off

Call `validate_provider_manifest` with the complete YAML and intended organization/project. Do not import it just to test validation. Report structural and semantic errors separately when useful; disclose if only local/schema validation was possible.

When the user asks for the provider to exist in their organization: `create_provider_from_manifest` with the validated manifest, or `import_providers` when it lives in a Git repository (provider.yml at its root, or the providers an index.yml lists). A provider that already exists gets a new revision with `update_provider_from_manifest`, or `update_provider_from_git` for one from Git; `list_providers` finds it. Existing integrations stay on their revision until they are upgraded in the dashboard. Creating an integration of the provider is done in the dashboard, where its secret values are entered; never ask for them in a conversation.

Return the manifest files, reuse-versus-create decision, field/kind contract, service compatibility, and validation results. Do not describe a validated manifest as an installed or connected integration.
