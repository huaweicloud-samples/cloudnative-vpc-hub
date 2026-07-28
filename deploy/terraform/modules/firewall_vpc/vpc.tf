resource "huaweicloud_vpc_v1" "inspection_vpc" {
  name = "inspection_vpc"
  cidr = "10.248.0.0/22"
}

resource "huaweicloud_vpc_subnet_v1" "attachment_subnet" {
  for_each           = local.attachment_subnet
  name               = format("inspection_attachment_%s", each.value.az)
  vpc_id             = huaweicloud_vpc_v1.inspection_vpc.id
  cidr               = each.value.subnet
  availability_zone  = each.value.az
  gateway_ip         = cidrhost(each.value.subnet, 1)
}

resource "huaweicloud_vpc_route_table_v1" "attachment" {
  for_each = local.attachment_subnet
  name     = format("inspection_attachment_%s", each.value.az)
  vpc_id   = huaweicloud_vpc_v1.inspection_vpc.id
}

resource "huaweicloud_vpc_route_v1" "default_route" {
  for_each           = local.attachment_subnet
  route_table_id     = huaweicloud_vpc_route_table_v1.attachment[each.key].id
  destination        = "0.0.0.0/0"
  type               = "vpc_endpoint"
  nexthop            = local.eni_lookup[each.key]
}

resource "huaweicloud_er_vpc_attachment_v3" "vpc_inspection" {
  instance_id = var.er
  vpc_id      = huaweicloud_vpc_v1.inspection_vpc.id
  subnet_id   = values(huaweicloud_vpc_subnet_v1.attachment_subnet)[0].id
  name        = "inspection_vpc_attachment"
}

resource "huaweicloud_vpc_subnet_v1" "inspection_subnet" {
  for_each          = local.inspection_subnet
  name              = format("inspection_inspection_%s", each.value.az)
  vpc_id            = huaweicloud_vpc_v1.inspection_vpc.id
  cidr              = each.value.subnet
  availability_zone = each.value.az
  gateway_ip        = cidrhost(each.value.subnet, 1)
}

resource "huaweicloud_vpc_route_table_v1" "inspection" {
  for_each = local.inspection_subnet
  name     = format("inspection_inspection_%s", each.value.az)
  vpc_id   = huaweicloud_vpc_v1.inspection_vpc.id
}

resource "huaweicloud_vpc_route_v1" "internal_route" {
  for_each       = huaweicloud_vpc_route_table_v1.inspection
  route_table_id = each.value.id
  destination    = var.cidr
  type           = "er"
  nexthop        = var.er
}

resource "huaweicloud_vpc_subnet_v1" "internet_subnet" {
  for_each          = local.internet_subnet
  name              = format("inspection_internet_%s", each.value.az)
  vpc_id            = huaweicloud_vpc_v1.inspection_vpc.id
  cidr              = each.value.subnet
  availability_zone = each.value.az
  gateway_ip        = cidrhost(each.value.subnet, 1)
}

resource "huaweicloud_vpc_route_table_v1" "internet" {
  for_each = local.internet_subnet
  name     = format("inspection_internet_%s", each.value.az)
  vpc_id   = huaweicloud_vpc_v1.inspection_vpc.id
}

resource "huaweicloud_vpc_eip_v1" "internet_vpc_nat" {
  for_each = local.inspection_subnet
}

resource "huaweicloud_nat_gateway_v2" "internet" {
  for_each    = local.internet_subnet
  name        = format("inspection_natgw_%s", each.value.az)
  vpc_id      = huaweicloud_vpc_v1.inspection_vpc.id
  subnet_id   = huaweicloud_vpc_subnet_v1.internet_subnet[each.key].id
  floating_ip_id = huaweicloud_vpc_eip_v1.internet_vpc_nat[each.key].id
}