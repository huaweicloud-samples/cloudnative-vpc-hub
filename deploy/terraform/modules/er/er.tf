resource "huaweicloud_er_instance_v3" "org_er" {
  name        = "Org_ER_${var.environment}"
  asn         = "64512"
  description = "Org ER with auto accept shared for prod, dev and shared environments"
}

resource "huaweicloud_er_route_table_v3" "org_er" {
  for_each    = toset(var.er_route_tables)
  instance_id = huaweicloud_er_instance_v3.org_er.id
  name        = each.value
}

resource "huaweicloud_er_route_v3" "blackhole_route" {
  for_each           = huaweicloud_er_route_table_v3.org_er
  instance_id        = huaweicloud_er_instance_v3.org_er.id
  route_table_id     = each.value.id
  destination        = var.cidr
  is_blackhole       = true
}

resource "huaweicloud_er_route_v3" "default_route" {
  for_each           = huaweicloud_er_route_table_v3.org_er
  instance_id        = huaweicloud_er_instance_v3.org_er.id
  route_table_id     = each.value.id
  destination        = "0.0.0.0/0"
  attachment_id      = var.inspection_attachment
  is_blackhole       = false
}