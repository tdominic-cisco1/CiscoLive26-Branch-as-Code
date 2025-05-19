module "meraki" {
  source = "github.com/netascode/terraform-meraki-nac-meraki?ref=feature-0.3.0-release""
  yaml_directories = ["data/"]
}

