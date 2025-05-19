module "model" {
   source  = "github.com/netascode/terraform-meraki-nac-meraki?ref=feature-0.3.0-release""
   yaml_directories = ["../data"]
   write_model_file = "merged_configuration.nac.yaml"
 }