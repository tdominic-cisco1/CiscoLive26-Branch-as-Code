terraform {
  cloud {

    organization = "CX-Branch"

    workspaces {
      name = "cx-branch"
    }
  }
}


module "meraki" {
  source           = "github.com/netascode/terraform-meraki-nac-meraki?ref=v0.5.1"
  yaml_directories = ["data"]
}
