resource "huaweicloud_vpc_v1" "endpoint_vpc" {
  name = "${var.environment}-endpoint-vpc"
  cidr = "10.252.0.0/22"
}

resource "huaweicloud_vpc_subnet_v1" "endpoint_subnet" {
  for_each          = local.endpoint_subnets
  name              = "${var.environment}-endpoint-${each.value.az}"
  vpc_id            = huaweicloud_vpc_v1.endpoint_vpc.id
  cidr              = each.value.subnet
  availability_zone = each.value.az
  gateway_ip        = cidrhost(each.value.subnet, 1)
}

resource "huaweicloud_er_vpc_attachment_v3" "endpoint" {
  instance_id = var.er
  vpc_id      = huaweicloud_vpc_v1.endpoint_vpc.id
  subnet_id   = values(huaweicloud_vpc_subnet_v1.endpoint_subnet)[0].id
  name        = "${var.environment}-endpoint-attachment"
}

variable "environment" { type = string }
variable "er" { type = string }
variable "cidr" { type = string }
variable "az_names" { type = list(string) }