# Setting up a sub account with the SAP AI Core service deployed

## Overview

This script shows how to create a SAP BTP subaccount with the `SAP AI Core` service deployed

## Content of setup

The setup comprises the following resources:

- Creation of a SAP BTP subaccount
- Entitlement of the SAP AI Core service
- Entitlement and setup of SAP HANA Cloud (incl. hana cloud tools)
- Role collection assignments to users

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

6. Transfer the environment variables to your genAI application using the sensitive `genai_envs` output. Terraform does not automatically write a credential file.

   If your application reads a `.env` file, explicitly create it on a trusted POSIX host:

   ```bash
   (umask 077 && touch .env && chmod 600 .env && terraform output -raw genai_envs > .env)
   ```

   This sets owner-only read/write permissions even if `.env` already exists. Transfer the file securely to the application's environment-file location and retain those permissions. On Windows, restrict access using file ACLs before saving credentials.

   The output contains AI Core credentials and the HANA `DBADMIN` password. `sensitive` hides it in normal plan/apply output, but `terraform output -raw genai_envs` reveals it. Avoid printing it in CI logs. Keep `.env` and Terraform state out of shared artifacts; both contain credentials. File permissions do not prevent access by processes running as the same OS user. The sample HANA IP allowlist permits all IPv4 addresses; restrict it to your required client addresses.

   When upgrading from the version that managed `.env` with `local_file`, first run `chmod 600 .env` on any existing file. The next apply removes the previously managed file; recreate it with the command above if needed. If credentials may already have been exposed, rotate them. Manually created files are not removed by `terraform destroy`; delete them when no longer needed.

## In the end

You probably want to remove the assets after trying them out to avoid unnecessary costs. To do so execute the following command:

```bash
terraform destroy
```
