locals {
  config = var.env_config[var.environment]
}

locals {
  tags = merge(
    var.tags,
    {
      Env = var.environment
    },
  )
  availability_zone_names = data.huaweicloud_availability_zones.available.names
  endpoints               = { for e in var.vpc_endpoints : e => "${e}.${var.region}.myhuaweicloud.com" }
}