resource "huaweicloud_vpc_firewall_v3" "inspection_firewall" {
  name        = "VPCFirewall"
  vpc_id      = huaweicloud_vpc_v1.inspection_vpc.id
  policy_id   = huaweicloud_vpc_firewall_policy_v3.firewall_policy.id
}

resource "huaweicloud_vpc_firewall_policy_v3" "firewall_policy" {
  name = "firewall-policy"

  rule_group_ids = [
    huaweicloud_vpc_firewall_rule_group_v3.block_domains.id
  ]
}

resource "huaweicloud_vpc_firewall_rule_group_v3" "block_domains" {
  name        = "block-domains"
  type        = "4"
  description = "Block specific domains"

  rules {
    name          = "block-social-domains"
    action        = "deny"
    direction     = "outbound"
    protocol      = "6"
    source_ip_address = var.cidr
    destination_ip_address = "0.0.0.0/0"
  }
}

resource "huaweicloud_lts_group" "firewall_alert_log_group" {
  group_name  = "/vpc/firewall/alerts"
  ttl_in_days = 7
}

resource "huaweicloud_lts_group" "firewall_flow_log_group" {
  group_name  = "/vpc/firewall/flows"
  ttl_in_days = 7
}