# ------------------------------------------------------------------------------------------------------
# Define the required providers for this module
# ------------------------------------------------------------------------------------------------------
terraform {
  required_providers {
    cloudfoundry = {
      source  = "cloudfoundry/cloudfoundry"
      version = "~> 1.19.0"
    }
  }
}

# ------------------------------------------------------------------------------------------------------
# Create the Cloud Foundry space
# ------------------------------------------------------------------------------------------------------
resource "cloudfoundry_space" "space" {
  name = var.name
  org  = var.cf_org_id
}

# ------------------------------------------------------------------------------------------------------
# Create the CF users
# ------------------------------------------------------------------------------------------------------
resource "cloudfoundry_org_role" "member" {
  for_each = toset(concat(var.cf_space_managers, var.cf_space_developers, var.cf_space_auditors))
  username = each.value
  type     = "organization_user"
  org      = var.cf_org_id
}

resource "cloudfoundry_space_role" "manager" {
  for_each   = toset(var.cf_space_managers)
  username   = each.value
  type       = "space_manager"
  space      = cloudfoundry_space.space.id
  depends_on = [cloudfoundry_org_role.member]
}

resource "cloudfoundry_space_role" "developer" {
  for_each   = toset(var.cf_space_developers)
  username   = each.value
  type       = "space_developer"
  space      = cloudfoundry_space.space.id
  depends_on = [cloudfoundry_org_role.member]
}

resource "cloudfoundry_space_role" "auditor" {
  for_each   = toset(var.cf_space_auditors)
  username   = each.value
  type       = "space_auditor"
  space      = cloudfoundry_space.space.id
  depends_on = [cloudfoundry_org_role.member]
}
