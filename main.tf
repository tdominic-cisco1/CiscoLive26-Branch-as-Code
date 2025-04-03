module "meraki" {
  source  = "netascode/nac-meraki/meraki"
  version = "0.3.0"

  yaml_directories = ["data/", "templates/"]
}
