output "er" {
  description = "ER实例ID，用于VPC挂载"
  value       = huaweicloud_er_instance_v3.org_er.id
}

output "er_route_tables" {
  description = "路由表映射，用于关联和传播"
  value = tomap({
    for k, rt in huaweicloud_er_route_table_v3.org_er : k => rt.id
  })
}