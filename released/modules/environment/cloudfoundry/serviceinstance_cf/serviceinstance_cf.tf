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
# Fetch the technical ID of the service plan
# ------------------------------------------------------------------------------------------------------
data "cloudfoundry_service_plans" "service" {
  service_offering_name = var.service_name
}


# ------------------------------------------------------------------------------------------------------
# Create the service instance
# ------------------------------------------------------------------------------------------------------
resource "cloudfoundry_service_instance" "service" {
  type         = "managed"
  name         = var.service_name
  space        = var.cf_space_id
  service_plan = one([for plan in data.cloudfoundry_service_plans.service.service_plans : plan.id if plan.name == var.plan_name])
  parameters   = var.parameters
}