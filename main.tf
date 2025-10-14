terraform {
  required_providers {
    meraki = {
      source  = "ciscodevnet/meraki"
      version = "= 1.5.0" # Fixed to 1.5.0 untill Port IDs moved to range, PR #1677
    }
  }
}

provider "meraki" {
  api_key = var.meraki_api_key
}

variable "meraki_api_key" {
  type        = string
  description = "Meraki API Key"
  sensitive   = true
  nullable    = false
}

module "meraki" {
  source   source           = "github.com/netascode/terraform-meraki-nac-meraki?ref=managed_networks"        = "github.com/netascode/terraform-meraki-nac-meraki?ref=managed_networks"
  yaml_directories = ["data/"]
}