module "meraki" {
  source           = "github.com/netascode/terraform-meraki-nac-meraki?ref=release-0.5.0"
  yaml_directories = ["data"]
}
