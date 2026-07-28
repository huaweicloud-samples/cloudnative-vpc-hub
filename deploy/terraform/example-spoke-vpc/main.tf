resource "huaweicloud_vpc_v1" "spoke_vpc" {
  name = "${var.environment}-spoke-vpc"
  cidr = var.spoke_cidr
}

resource "huaweicloud_vpc_subnet_v1" "spoke_subnet" {
  for_each          = var.subnets
  name              = "${var.environment}-spoke-${each.key}"
  vpc_id            = huaweicloud_vpc_v1.spoke_vpc.id
  cidr              = each.value
  availability_zone = "${var.region}a"
  gateway_ip        = cidrhost(each.value, 1)
}

resource "huaweicloud_er_vpc_attachment_v3" "spoke" {
  instance_id = var.er_id
  vpc_id      = huaweicloud_vpc_v1.spoke_vpc.id
  subnet_id   = values(huaweicloud_vpc_subnet_v1.spoke_subnet)[0].id
  name        = "${var.environment}-spoke-attachment"
}

variable "environment" { type = string }
variable "spoke_cidr" { type = string }
variable "subnets" { type = map(string) }
variable "er_id" { type = string }
variable "region" { type = string }