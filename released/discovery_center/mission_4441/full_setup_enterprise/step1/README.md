# Discovery Center Mission: Get Started with SAP Build Code and Joule using Generative AI (4441)

## Overview

This sample shows how to create a landscape for the Discovery Center Mission - [Get Started with SAP Build Code and Joule using Generative AI](https://discovery-center.cloud.sap/missiondetail/4441/)

## Content of setup

The setup comprises the following resources:

- Creation of the SAP BTP subaccount
- Entitlements of services
- Subscriptions to applications
- Role collection assignments to users
- Management of users and roles on org and space level

## Credentials and Terraform state

This sample creates a CI/CD service binding and copies its UAA client secret into the `cicd-backend` destination. The BTP provider marks both the binding's `credentials` and the destination service instance's `parameters` as sensitive. Terraform preserves that marking through `jsondecode` and `jsonencode`, redacting normal plan/apply output, but stores the secret in both resources in state. Anyone who can read the state can recover the client credentials; their usable permissions depend on the client's OAuth grants and scopes.

Even for a sample, treat state and saved plans as secrets. Use an encrypted remote backend with access restricted to trusted operators and automation. Protect local state, backups, and historical state versions too; do not commit or share them or JSON plan/state exports. Encryption at rest does not prevent an authorized state reader from retrieving credentials. If state has been exposed, rotate or revoke the CI/CD service key and update the destination; changing Terraform's sensitive marking does not invalidate leaked credentials.

The provider version used here offers no write-only parameters or ephemeral binding alternative for this flow. Adding `sensitive()` would not keep the secret out of state. If your environment requires credentials never to enter Terraform state, create the service key and configure the authenticated destination outside Terraform, and remove their credential handling from this configuration.

See [Terraform's sensitive data guidance](https://developer.hashicorp.com/terraform/language/manage-sensitive-data) for the distinction between redaction and omission from state.

## Deploying the resources

Make sure that you are familiar with SAP BTP and know both the [Get Started with btp-terraform-samples](https://github.com/SAP-samples/btp-terraform-samples/blob/main/GET_STARTED.md) and the [Get Started with the Terraform Provider for BTP](https://developers.sap.com/tutorials/btp-terraform-get-started.html)

To deploy the resources you must:

1. Set your credentials as environment variables
   
   ```bash
   export BTP_USERNAME ='<Email address of your BTP user>'
   export BTP_PASSWORD ='<Password of your BTP user>'
   export CF_USER ='<Email address of your BTP user>'
   export CF_PASSWORD ='<Password of your BTP user>'   
   ```

2. Change the variables in the `sample.tfvars` file to meet your requirements

   > The minimal set of parameters you should specify (besides user_email and password) is global account (i.e. its subdomain) and the used custom_idp and all user assignments

   > ⚠ NOTE: You should pay attention **specifically** to the users defined in the samples.tfvars whether they already exist in your SAP BTP accounts. Otherwise, you might get error messages like, e.g., `Error: The user could not be found: jane.doe@test.com`.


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

## In the end

You probably want to remove the assets after trying them out to avoid unnecessary costs. To do so execute the following command:

```bash
terraform destroy -var-file="sample.tfvars"
```
