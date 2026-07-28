variable "environment" {
  description = "部署环境名称"
  type        = string
}

variable "az_names" {
  description = "可用区名称列表"
  type        = list(string)
}

variable "cidr" {
  description = "企业网段CIDR，用于黑洞路由"
  type        = string
}

variable "inspection_attachment" {
  description = "防火墙检查VPC的ER挂载ID"
  type        = string
}

variable "er_route_tables" {
  description = "需要创建的ER路由表列表"
  type        = list(string)
}