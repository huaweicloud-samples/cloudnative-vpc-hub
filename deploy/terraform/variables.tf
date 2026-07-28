variable "environment" {
  description = "部署环境名称"
  type        = string
}

variable "env_config" {
  description = "各环境配置映射"
  type = map(object({
    ipam_cidr        = string
    er_route_tables  = list(string)
    root_domain      = string
  }))
}

variable "region" {
  description = "华为云区域"
  type        = string
  default     = "cn-north-4"
}

variable "vpc_endpoints" {
  description = "需要创建的VPC终端节点服务列表"
  type        = list(string)
}

variable "tags" {
  description = "应用到所有资源的默认标签"
  type        = map(string)
}