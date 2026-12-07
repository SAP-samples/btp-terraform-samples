terraform {
  required_providers {
    btp = {
      source  = "SAP/btp"
      version = "~> 1.8.0"
    }
    cloudfoundry = {
      source  = "cloudfoundry/cloudfoundry"
      version = "~> 1.19.0"
    }
  }
}

provider "btp" {
  #idp = var.custom_idp
  globalaccount  = var.globalaccount
  cli_server_url = var.cli_server_url
}

provider "cloudfoundry" {
  #origin = "${element(split(".", var.custom_idp), 0)}-platform"
  api_url = var.cf_api_url
}