# Backend as Kubernetes/Kyma

This Terraform backend configuration utilizes Kubernetes as a [backend](https://developer.hashicorp.com/terraform/language/settings/backends/kubernetes), storing the state in Kubernetes Secrets. It also supports state locking using a Lease resource to prevent concurrent state updates. State locking does not protect the confidentiality of state.

## State security and production prerequisites

> **Warning:** Terraform state can contain credentials such as HANA passwords and OAuth client secrets. Marking a Terraform value as `sensitive` hides it from normal CLI output; it does not remove or encrypt that value in state. Anyone able to read the state Secrets can recover the full state and every credential it contains.

Kubernetes Secrets are stored **unencrypted in etcd by default**. Base64 encoding and compression are not encryption. Managed Kubernetes/Kyma offerings may provide encryption at rest, but you must verify the guarantees for your cluster. Even with encryption at rest enabled, the Kubernetes API returns decrypted Secret data to authorized readers.

This sample configures Terraform's built-in backend only. It does not configure cluster encryption or access controls. Before storing real credentials in this backend:

1. **Verify encryption at rest.** Ask the cluster operator to enable and verify [encryption of Secret data at rest](https://kubernetes.io/docs/tasks/administer-cluster/encrypt-data/), including appropriate key management. For managed Kubernetes/Kyma, confirm this with the service operator. Enabling encryption does not automatically encrypt existing Secrets: follow the operator's procedure to rewrite and verify existing state Secrets. Protect etcd snapshots and state backups as well.
2. **Use a dedicated state namespace.** Create the namespace (for example, `state-storage`) before initializing the backend. Separate state for environments with different access requirements into different namespaces. Do not run unrelated application workloads there: permission to create Pods can allow indirect access to Secrets even without Secret-read RBAC.
3. **Apply least-privilege RBAC.** Use a dedicated Terraform identity and a namespaced `Role`/`RoleBinding` limited to the backend's required operations on `secrets` in the core API group and `leases` in `coordination.k8s.io` for locking. Determine the required verbs for the Terraform version and workflows in use, including workspace creation/deletion and state locking; do not grant wildcard permissions or `cluster-admin`. Restrict Secret `get`, `list`, and `watch` permissions to identities trusted with **all credentials in that state**. Review inherited ClusterRoleBindings too: a namespaced Role cannot revoke access granted elsewhere. Account for workspace-specific Secret names and possible state chunking when restricting individual resource names.
4. **Protect backend authentication and transport.** For CI/CD, use a dedicated service account with short-lived credentials where supported, rather than a personal or cluster-admin kubeconfig. Keep kubeconfig files and tokens out of version control, logs, and shared artifacts. Use TLS certificate verification; do not set `insecure = true`.
5. **Verify access before use.** With each relevant identity's kubeconfig/context, check permissions using commands such as `kubectl auth can-i get secrets --namespace state-storage`, repeating for `list` and `watch`. Unrelated users and application service accounts should receive `no`; also check that they cannot create Pods in this namespace. Verify that the Terraform identity can perform the required Secret and Lease operations. Have the operator review cluster-wide grants and encryption independently; RBAC checks do not prove encryption is enabled.

If these controls cannot be provided, choose a remote backend whose encryption and access controls meet your requirements. If state was accessible to unintended principals, restrict access and rotate the credentials it contained; enabling encryption alone does not revoke credentials already obtained.

See [Kubernetes Secret security practices](https://kubernetes.io/docs/concepts/security/secrets-good-practices/) and [Terraform sensitive data in state](https://developer.hashicorp.com/terraform/language/state/sensitive-data) for further guidance.

## Example Configuration

```terraform
terraform {
  backend "kubernetes" {
    secret_suffix    = "state"
    config_path      = "<path/to/your/kubeconfig>"
    namespace        = "<Namespace to store the secret>"
  }
}
```
