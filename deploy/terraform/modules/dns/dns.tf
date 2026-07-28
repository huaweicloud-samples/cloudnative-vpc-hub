resource "huaweicloud_dns_zone_v2" "private_zone" {
  name        = "${var.root_domain}."
  description = "Private DNS zone for ${var.environment}"
  zone_type   = "private"

  router {
    router_id   = var.vpc_id
    router_type = "vpc"
  }
}

resource "huaweicloud_dns_recordset_v2" "ns_record" {
  zone_id     = huaweicloud_dns_zone_v2.private_zone.id
  name        = "${var.root_domain}."
  type        = "NS"
  ttl         = 300
  records     = ["ns1.huaweicloud-dns.com."]
}

variable "environment" { type = string }
variable "root_domain" { type = string }
variable "vpc_id" { type = string }