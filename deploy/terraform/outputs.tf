# ER路由表ID
output "er_route_tables" {
  value = module.er.er_route_tables
}

# 防火墙VPC挂载ID
output "inspection_attachment" {
  value = module.firewall_vpc.inspection_attachment
}