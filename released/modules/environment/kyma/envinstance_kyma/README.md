# Terraform BTP Kyma Runtime Module

This Terraform module is used to create and manage a Kyma Runtime in a BTP (Business Technology Platform) subaccount.

## Usage

```hcl
module "kyma_runtime" {
  source        = "github.com/SAP-samples/released/modules/environment/kyma/envinstance_kyma"
  subaccount_id = "your-subaccount-id"
  name          = "kyma-cluster-name"
  administrators = ["user1@example.com", "user2@example.com"]
}
```

## Providers

| Name | Version |
|------|---------|
| btp  | n/a     |

## Inputs

| Name            | Description                                                                    | Type           | Default | Required |
|-----------------|--------------------------------------------------------------------------------|----------------|---------|:--------:|
| subaccount_id   | The ID of the subaccount.                                                      | `string`       | n/a     | yes      |
| plan            | The kyma service plan to be used.                                              | `string`       | `null`  | no       |
| name            | The name of the kyma cluster.                                                  | `string`       | n/a     | yes      |
| administrators  | Users to be assigned as administrators.                                        | `set(string)`  | `[]`    | no       |
| oidc            | Custom OpenID Connect IdP to authenticate users in your Kyma runtime.          | `object`       | `null`  | no       |
| region          | The region of the kyma environment.                                            | `string`       | `"eu12"`| no       |

## Outputs

| Name           | Description                       |
|----------------|-----------------------------------|
| dashboard_url  | The URL of the Kyma dashboard.    |

## Accessing the cluster

After applying the configuration, download the kubeconfig from the Kyma environment in the SAP BTP cockpit. Store it outside the repository, restrict access to the file (for example, `chmod 600 /absolute/path/to/kubeconfig`), and use it with `kubectl` or your local tools. Follow the kubeconfig's login flow if it uses OIDC/kubelogin. This module does not download or output kubeconfig contents.

### Terraform state and credentials

Earlier versions fetched the kubeconfig with `data.http.kubeconfig` and wrote it with `local_sensitive_file.kubeconfig`. Both `response_body` and the file resource's `content` were persisted in Terraform state. Marking a value sensitive hides it in normal CLI output; it does not encrypt or omit it from state. Using a provider download function as the file's content has the same persistence problem. The optional download example has therefore been removed.

This is a sample, but real credentials used with it still need protection. A state reader could use any valid embedded token or client private key with the permissions it grants. Cluster takeover is possible if that credential grants cluster-admin access; a kubeconfig that only configures interactive OIDC login does not by itself grant those permissions. The configuration alone does not establish which credentials or permissions a particular download contains.

If you used the earlier download flow, review the Terraform plan before applying this version: the old local file resource is removed and its managed file may be deleted. Download a fresh kubeconfig afterward. Removing the configuration does not erase historical state versions, backups, or saved plans. Restrict access to those artifacts, remove retained copies according to your retention policy, and revoke or rotate any embedded credentials that may have been exposed. Protect state with access controls and encryption at rest; the BTP environment resource still stores metadata such as labels and URLs.

## OIDC Object

| Field           | Description   |
|-----------------|---------------|
| issuer_url      | The URL of the OpenID issuer (use the https schema). |
| client_id       | The client ID for the OpenID client. |
| groups_claim    | The name of a custom OpenID Connect claim for specifying user groups. |
| signing_algs    | The list of allowed cryptographic algorithms used for token signing. The allowed values are defined by RFC 7518. |
| username_prefix | The prefix for all usernames. If you don't provide it, username claims other than “email” are prefixed by the issuerURL to avoid clashes. To skip any prefixing, provide the value as -. |
| username_claim  | The name of a custom OpenID Connect claim for specifying a username. |
