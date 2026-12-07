# Cloud Foundry provider migration

The samples use [cloudfoundry/cloudfoundry](https://registry.terraform.io/providers/cloudfoundry/cloudfoundry/1.19.0/docs), with the constraint `~> 1.19.0`. The checked-in lockfiles select `1.19.0` and include registry package checksums. This constraint permits patch updates; updates to another minor release require a reviewed constraint change.

## Fresh installations and dependency updates

Keep the root sample's `.terraform.lock.hcl` when copying it. In that directory, run:

```sh
terraform init -lockfile=readonly
terraform validate
```

CI also uses read-only initialization whenever a lockfile exists. For an intentional provider update, run `terraform init -upgrade`, review every changed provider selection and checksum, run `terraform validate`, and commit the resulting lockfile alongside the configuration. Lockfiles inside reusable modules do not control a caller's provider selection: each root configuration needs its own lockfile.

## Existing infrastructure

These configuration changes are not an automatic state migration. Before upgrading, securely back up the state and record existing Cloud Foundry resource GUIDs using the old configuration. State and service credentials must not be committed. Test the migration on a copy of the state in an isolated workspace before changing the real backend.

For configurations previously using `SAP/cloudfoundry`, the provider address in existing state must change. After backing up state, the address replacement command is:

```sh
terraform state replace-provider registry.terraform.io/sap/cloudfoundry registry.terraform.io/cloudfoundry/cloudfoundry
```

This changes the provider address only. It does not convert incompatible resource schemas. Initialize with the new configuration, inspect the plan, and resolve any state compatibility errors by importing the existing resources using the GA provider's documented import formats.

For `cloudfoundry-community/cloudfoundry` state, do not rely on address replacement alone. The legacy provider uses different schemas and resource types:

| Previous configuration | GA configuration |
| --- | --- |
| `cloudfoundry_org_users` | Individual `cloudfoundry_org_role` resources keyed by username |
| `cloudfoundry_space_users` | Individual `cloudfoundry_space_role` resources keyed by username, plus organization membership |
| `cloudfoundry_service_key` | `cloudfoundry_service_credential_binding` with `type = "key"` |
| `cloudfoundry_service` data source | `cloudfoundry_service_plans`; select the plan by name |
| `json_params` / `params_json` | `parameters` |
| Service instance `timeouts { ... }` | `timeouts = { ... }` |

After recording GUIDs and backing up state, remove only the affected legacy Cloud Foundry resource addresses from state with `terraform state rm`, then import the existing objects at their new configuration addresses. Do not apply between removal and import: Terraform would otherwise try to create the objects again. An aggregate users resource requires importing each role separately using its role GUID; service keys require their credential-binding GUIDs. Also re-import retained Cloud Foundry resource types whose legacy state schema is incompatible. Leave BTP resources in state.

The migrated role resources manage only the explicitly listed assignments; they do not remove unlisted roles. Ensure each role has a single Terraform owner, including organization membership managed by the legacy space module. Reconcile any overlapping ownership before importing.

Run `terraform plan` after migration and confirm that it proposes no unintended resource creation, replacement, deletion, or credential rotation before applying. Static validation checks configuration and provider schemas; it does not verify live BTP/Cloud Foundry permissions, service availability, or state migration.
