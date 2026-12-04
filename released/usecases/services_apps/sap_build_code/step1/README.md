# Setting up a subaccount with the SAP Build Code deployed - Step 1

## Overview

This script shows how to create a SAP BTP subaccount with `SAP Build Code` deployed.

## Content of setup

The setup comprises the following resources that are split into `step1` and `step2`:

- Creation of a SAP BTP subaccount
- Entitlement of all services and app subscrptions
- Role collection assignments to users

## Credentials and Terraform state

This sample creates a CI/CD service binding and copies its UAA client secret into the `cicd-backend` destination. The BTP provider marks both the binding's `credentials` and the destination service instance's `parameters` as sensitive. Terraform preserves that marking through `jsondecode` and `jsonencode`, redacting normal plan/apply output, but stores the secret in both resources in state. Anyone who can read the state can recover the client credentials; their usable permissions depend on the client's OAuth grants and scopes.

Even for a sample, treat state and saved plans as secrets. Use an encrypted remote backend with access restricted to trusted operators and automation. Protect local state, backups, and historical state versions too; do not commit or share them or JSON plan/state exports. Encryption at rest does not prevent an authorized state reader from retrieving credentials. If state has been exposed, rotate or revoke the CI/CD service key and update the destination; changing Terraform's sensitive marking does not invalidate leaked credentials.

The provider version used here offers no write-only parameters or ephemeral binding alternative for this flow. Adding `sensitive()` would not keep the secret out of state. If your environment requires credentials never to enter Terraform state, create the service key and configure the authenticated destination outside Terraform, and remove their credential handling from this configuration.

See [Terraform's sensitive data guidance](https://developer.hashicorp.com/terraform/language/manage-sensitive-data) for the distinction between redaction and omission from state.

## Deploying the resources

To deploy the resources you must:

1. Change the variables in the `sample.tfvars` file to meet your requirements

2. Export the variables for user name and password

   ```bash
   export BTP_USERNAME='<Email address of your BTP user>'
   export BTP_PASSWORD='<Password of your BTP user>'
   ```

3. Initialize your workspace:

   ```bash
   terraform init
   ```

4. You can check what Terraform plans to apply based on your configuration:

   ```bash
   terraform plan -var-file="sample.tfvars"
   ```

5. Apply your configuration to provision the resources:

   ```bash
   terraform apply -var-file="sample.tfvars"
   ```

6. The outputs of this `step1` will be needed for the `step2` of this use case. In case you want to create a file with the content of the variables, you should set the variable `create_tfvars_file_for_step2` to `true`. This will create a `terraform.tfvars` file in the `step2` folder.

## In the end

You probably want to remove the assets after trying them out to avoid unnecessary costs. To do so execute the following command:

```bash
terraform destroy -var-file="sample.tfvars"
```
