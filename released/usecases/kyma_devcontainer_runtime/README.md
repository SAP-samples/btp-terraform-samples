# Terraform Module - Devcontainer Runtime

This Terraform module is used to provision a devcontainer runtime based on [Kyma](https://github.com/kyma-project/kyma) on [SAP Business Technology Platform (BTP)](https://account.hanatrial.ondemand.com/). It creates a subaccount, sets up entitlements, and deploys a Kyma runtime environment.

## Prerequisites

- [SAP BTP trial account](https://developers.sap.com/tutorials/hcp-create-trial-account.html)
- [terraform CLI](https://developer.hashicorp.com/terraform/install)
- [kubectl CLI](https://github.com/kubernetes/kubectl)
- [kubelogin CLI](https://github.com/int128/kubelogin)
- [devpod CLI](https://github.com/loft-sh/devpod)

Make sure all the CLI tools are installed and can be resolved via the system $PATH.

## Usage

To use this module, include the following code in your Terraform configuration:

```hcl
module "devcontainer_runtime" {
  source         = "github.com/SAP-samples/btp-terraform-samples/released/usecases/kyma_devcontainer_runtime"
  users          = [
    "user1@test.com",
    "user2@test.com",
  ]
}
```

After `terraform apply`, download the kubeconfig from the Kyma environment in the SAP BTP cockpit using the module's [secure storage instructions](../../modules/environment/kyma/envinstance_kyma/README.md#accessing-the-cluster). Register that file with DevPod locally:

```sh
devpod provider add kubernetes --name sap-btp --option KUBERNETES_NAMESPACE= --option KUBERNETES_CONFIG="$HOME/.kube/kyma-sample/config.kubeconfig"
```

Follow the kubeconfig's OIDC/kubelogin flow when prompted. Terraform provisions the runtime; kubeconfig download and DevPod registration are separate local steps so kubeconfig contents do not enter Terraform state. The former `kubeconfig` output is no longer available. See the Kyma module's [state and credential guidance](../../modules/environment/kyma/envinstance_kyma/README.md#terraform-state-and-credentials) if you used an earlier version.

Only register the kubeconfig with tooling you trust: DevPod receives access to the cluster with the permissions of the authenticated identity. Keep the file available while DevPod needs it.

When finished, delete any DevPod workspaces using this runtime, then run `devpod provider delete sap-btp`. Delete the downloaded file with `rm -- "$HOME/.kube/kyma-sample/config.kubeconfig"` once no other tools need it, and remove any additional copies you made. Removing the registration or running `terraform destroy` does not clean up manually downloaded files. Run `terraform destroy` separately to remove the provisioned runtime.

## Inputs

| Name                  | Description                                                      | Type         | Default                   |
|-----------------------|------------------------------------------------------------------|--------------|---------------------------|
| subaccount_name       | The name of the subaccount.                                      | string       | "devcontainer-runtime"    |
| subaccount_subdomain  | The subdomain of the subaccount.                                 | string       | "devcontainer-runtime"    |
| region                | The BTP region the devcontainer runtime shall be created in.     | string       | "us10"                    |
| users                 | Users that shall have access to the runtime.                     | set(string)  | []                        |

## Outputs

| Name                  | Description                                                      | Type         |
|-----------------------|------------------------------------------------------------------|--------------|
| subaccount_id         | The ID of the created subaccount.                                | string       |
| kyma_dashboard        | The URL of the Kyma runtime dashboard.                           | string       |
