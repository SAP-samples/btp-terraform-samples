# Set Up SAP BTP Account using Terraform - Kyma
The Terraform provider for SAP Business Technology Platform (BTP) enables you to automate the provisioning, management, and configuration of resources on SAP BTP. By leveraging this provider, you can simplify and streamline the deployment and maintenance of SAP BTP services and applications.

Currently, the SAP BTP provider is available in beta for non productive usage: [SAP BTP Terraform](https://registry.terraform.io/providers/SAP/btp/latest).

The Terraform script documented here automates the setup of an SAP BTP subaccount based on a predefined template. The scripts can be used create SAP BTP subaccount with Cloud Foundry or Kyma runtime. The Terraform script does the below configuration after creating a SAP BTP subaccount:

1. Configures the SAP BTP entitlements required to complete the mission. See [Setup SAP BTP Account using Terraform](https://github.com/SAP-samples/btp-terraform-samples/blob/main/released/discovery_center/mission_4327/step2_kyma/README.md#entitlements).
2. Enables the SAP BTP runtime (Cloud Foundry or Kyma).
3. Creates the neccessary subscription to applications: SAP Business Application Studio (BAS), SAP Build Work Zone, standard edition, etc.
4. Assigns users the neccessary roles required to access the applications, such as SAP Business Application Studio.
5. Adds additional users to the subaccount.

## Prerequisites

You can install the Terraform CLI locally on your machine as described in the installation instructions [here](https://github.com/SAP-samples/btp-terraform-samples/blob/main/GET_STARTED.md)

 ### Entitlements

| Service     |      Plan      |  Quota required |
| ------------- | :-----------: | ----: |
| kyma Runtime     | aws | 1 |
| SAP Build Work Zone, standard edition    |  Standard    |   1 |
| SAP HANA Cloud |   hana    |    1 |
| SAP HANA Cloud |   tools   |    1 |
| SAP HANA Schemas & HDI Containers |   hdi-shared   |    1 |

## Deploying the resources

To deploy the resources you must:
1. Clone repository `git clone https://github.com/SAP-samples/btp-terraform-samples.git`
2. Navigate to `released/discovery_center/mission_4327/setup_subaccount_kyma`
3. You will be seeing these files named `main.tf`,`provider.tf`,`samples.tfvars`,`variables.tf`.
4. Create a file named terraform.tfvars and copy samples.tfvars content to terraform.tfvars. Update the variables to meet your requirements (By default free-tier plans are used, if you want to use it for production update in the terraform.tfvars accordingly) Follow these steps to use the script:
5. Set `BTP_USERNAME`,`BTP_PASSWORD`,`CF_USER` and `CF_PASSWORD` as ENV variables.
   
Windows PowerShell:
```Powershell
  $env:BTP_USERNAME="<your email address>"
  $env:BTP_PASSWORD="<your password>"
  $env:CF_USER="<your email address>"
  $env:CF_PASSWORD="<your password>"
```
Linux, macOS:
```mac OS
  export BTP_USERNAME="<your email address>"
  export BTP_PASSWORD="<your password>"
  export CF_USER="<your email address>"
  export CF_PASSWORD="<your password>"
```
6. **Install Terraform Plugins**: Open a terminal and navigate to the directory containing your Terraform configuration files. Run the following command to initialize and upgrade Terraform plugins:

    ```shell
    terraform init
    ```

7. **Review Changes**: Generate an execution plan to review the changes that will be made to your SAP BTP account. Run:

    ```shell
    terraform plan
    ```

8. **Apply Configuration**: Apply the Terraform configuration to create the SAP BTP subaccount and entitlements. Run:

    ```shell
    terraform apply
    ```

    Confirm the changes by typing "yes."

9. **Cleanup**: After your session or project is complete, you can delete the SAP BTP subaccount and associated resources to avoid charges:

    ```shell
    terraform destroy
    ```

    Confirm the resource destruction by typing "yes."

10. **Optional**: You can remove the Terraform state file (`terraform.tfstate`) manually if needed.

Please exercise caution when using this script, especially in production environments, and ensure you understand the resources that will be created or modified.

## Accessing the Kyma cluster

This mission downloads a kubeconfig into its working directory for use in subsequent steps. The generated `.kubeconfig` file has owner-only permissions (`0600` on Linux/macOS) and is ignored by this repository's Git rules. On Windows, restrict access using equivalent file and directory ACLs. Keep the working directory private and exclude the file from shared artifacts and backups. Follow the kubeconfig's OIDC/kubelogin flow when prompted.

Both the HTTP response and the local file's content are also stored in Terraform state; `sensitive` does not encrypt them. Protect state, saved plans, and backups with access controls and encryption at rest. A kubeconfig containing a valid token or private key grants that credential's permissions; a kubeconfig that only configures interactive OIDC login does not grant cluster-admin access by itself.

After completing the mission, `terraform destroy` removes the managed kubeconfig along with the provisioned resources. Delete any additional downloaded or copied kubeconfigs once no tools need them. If retaining the cluster, you can delete the local file when finished, but a later Terraform apply may recreate it. Git ignore rules do not protect already tracked files or copies in artifacts. Remove retained copies according to your retention policy and revoke or rotate any embedded credentials that may have been exposed; deleting a local file does not erase historical state, backups, or saved plans.
