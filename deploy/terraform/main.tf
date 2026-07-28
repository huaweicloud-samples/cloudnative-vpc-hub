module "er" {
  source                = "./modules/er"
  inspection_attachment = module.firewall_vpc.inspection_attachment
  er_route_tables       = local.config.er_route_tables
  cidr                  = local.config.ipam_cidr
  az_names              = local.availability_zone_names
  environment           = var.environment
}

module "vpc_endpoints" {
  source              = "./modules/vpc_endpoints"
  kms_key_id          = huaweicloud_kms_key.log_key.id
  iam_role_id         = huaweicloud_identity_role.flow_logs.id
  er_route_tables     = module.er.er_route_tables
  er                  = module.er.er
  cidr                = local.config.ipam_cidr
  interface_endpoints = local.endpoints
  az_names            = local.availability_zone_names
  environment         = var.environment
}

module "dns" {
  source              = "./modules/dns"
  kms_key_id          = huaweicloud_kms_key.log_key.id
  iam_role_id         = huaweicloud_identity_role.flow_logs.id
  er_route_tables     = module.er.er_route_tables
  er                  = module.er.er
  cidr                = local.config.ipam_cidr
  root_domain         = local.config.root_domain
  interface_endpoints = local.endpoints
  az_names            = local.availability_zone_names
  environment         = var.environment
}

module "firewall_vpc" {
  source           = "./modules/firewall_vpc"
  kms_key_id       = huaweicloud_kms_key.log_key.id
  iam_role_id      = huaweicloud_identity_role.flow_logs.id
  er_route_tables  = module.er.er_route_tables
  er               = module.er.er
  cidr             = local.config.ipam_cidr
  az_names         = local.availability_zone_names
  environment      = var.environment
  region           = var.region
}

resource "huaweicloud_identity_role" "central_network" {
  name        = "${var.environment}_network_automation_role"
  description = "Central network automation role for ER association and DNS management"
}

resource "huaweicloud_identity_role" "flow_logs" {
  name        = "${var.environment}_endpoint_vpc_flow_logs"
  description = "VPC flow logs role"
}

resource "huaweicloud_kms_key" "log_key" {
  key_alias       = "vpc-flow-logs-${var.environment}"
  key_description = "KMS key for VPC flow logs encryption"
  pending_days    = "7"
}

resource "huaweicloud_lts_group" "flow_logs" {
  group_name  = "vpc-flow-logs"
  ttl_in_days = 7
  tags        = local.tags
}
