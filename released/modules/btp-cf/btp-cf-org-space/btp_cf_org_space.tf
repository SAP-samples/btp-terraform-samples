# ------------------------------------------------------------------------------------------------------
# Define the required providers for this module
# ------------------------------------------------------------------------------------------------------
terraform {
  required_providers {
    btp = {
      source  = "sap/btp"
      version = "~> 1.5.0"
    }
    cloudfoundry = {
      source  = "cloudfoundry/cloudfoundry"
      version = "~> 1.19.0"
    }
  }
}

# ------------------------------------------------------------------------------------------------------
# Fetch all available environments for the subaccount
# ------------------------------------------------------------------------------------------------------
data "btp_subaccount_environments" "all" {
  subaccount_id = var.subaccount_id
}

# ------------------------------------------------------------------------------------------------------
# Take the landscape label from the first CF environment if no environment label is provided
# ------------------------------------------------------------------------------------------------------
resource "null_resource" "cache_target_environment" {
  triggers = {
    label = length(var.environment_label) > 0 ? var.environment_label : [for env in data.btp_subaccount_environments.all.values : env if env.service_name == "cloudfoundry" && env.environment_type == "cloudfoundry"][0].landscape_label
  }

  lifecycle {
    ignore_changes = all
  }
}

# ------------------------------------------------------------------------------------------------------
# Create the Cloud Foundry environment instance
# ------------------------------------------------------------------------------------------------------
resource "btp_subaccount_environment_instance" "cf" {
  subaccount_id    = var.subaccount_id
  name             = var.instance_name
  environment_type = "cloudfoundry"
  service_name     = "cloudfoundry"
  plan_name        = var.plan_name
  landscape_label  = null_resource.cache_target_environment.triggers.label
  parameters = jsonencode({
    instance_name = var.cf_org_name
  })
  timeouts = {
    create = "1h"
    update = "35m"
    delete = "30m"
  }
}

# ------------------------------------------------------------------------------------------------------
# Create the Cloud Foundry org users
# ------------------------------------------------------------------------------------------------------
resource "cloudfoundry_org_role" "org_role" {
  for_each   = var.cf_org_admins
  username   = each.value
  type       = "organization_user"
  org        = btp_subaccount_environment_instance.cf.platform_id
  origin     = var.origin
  depends_on = [btp_subaccount_environment_instance.cf]
}

resource "cloudfoundry_org_role" "manager_role" {
  for_each   = var.cf_org_admins
  username   = each.value
  type       = "organization_manager"
  org        = btp_subaccount_environment_instance.cf.platform_id
  origin     = var.origin
  depends_on = [cloudfoundry_org_role.org_role]
}

resource "cloudfoundry_org_role" "auditor_role" {
  for_each = var.cf_org_auditors
  username = each.value
  type     = "organization_auditor"
  org      = btp_subaccount_environment_instance.cf.platform_id
}

resource "cloudfoundry_org_role" "billing_role" {
  for_each = var.cf_org_billing_managers
  username = each.value
  type     = "organization_billing_manager"
  org      = btp_subaccount_environment_instance.cf.platform_id
}

# ------------------------------------------------------------------------------------------------------
# Create the Cloud Foundry space
# ------------------------------------------------------------------------------------------------------
resource "cloudfoundry_space" "space" {
  depends_on = [btp_subaccount_environment_instance.cf]
  name       = var.space_name
  org        = btp_subaccount_environment_instance.cf.platform_id
}

# ------------------------------------------------------------------------------------------------------
# Create the CF users
# ------------------------------------------------------------------------------------------------------
resource "cloudfoundry_space_role" "manager" {
  for_each   = var.cf_space_managers
  username   = each.value
  type       = "space_manager"
  space      = cloudfoundry_space.space.id
  origin     = var.origin
  depends_on = [cloudfoundry_org_role.manager_role]
}

resource "cloudfoundry_space_role" "developer" {
  for_each   = var.cf_space_developers
  username   = each.value
  type       = "space_developer"
  space      = cloudfoundry_space.space.id
  origin     = var.origin
  depends_on = [cloudfoundry_org_role.manager_role]
}

resource "cloudfoundry_space_role" "auditor" {
  for_each   = var.cf_space_auditors
  username   = each.value
  type       = "space_auditor"
  space      = cloudfoundry_space.space.id
  origin     = var.origin
  depends_on = [cloudfoundry_org_role.manager_role]
}




