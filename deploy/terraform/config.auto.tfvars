region        = "cn-north-4"
vpc_endpoints = ["ecs", "rds", "dms", "smn", "ces", "cts", "iam", "kms", "vpc", "elb", "nat"]

tags = {
  Product    = "Network_Automation"
  Owner      = "HuaweiCloud"
  Project_ID = "12345"
}

env_config = {
  dev = {
    ipam_cidr        = "10.0.0.0/10"
    er_route_tables  = ["prod", "dev", "shared"]
    root_domain      = "network-dev.internal"
  }
  test = {
    ipam_cidr        = "10.64.0.0/10"
    er_route_tables  = ["prod", "dev", "shared"]
    root_domain      = "network-test.internal"
  }
  preprod = {
    ipam_cidr        = "10.128.0.0/10"
    er_route_tables  = ["prod", "dev", "shared"]
    root_domain      = "network-preprod.internal"
  }
  prod = {
    ipam_cidr        = "10.192.0.0/10"
    er_route_tables  = ["prod", "dev", "shared"]
    root_domain      = "network-prod.internal"
  }
}