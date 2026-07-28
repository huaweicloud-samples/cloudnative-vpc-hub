# 项目2 手动修改指南（小白版）

> 源仓：aws-samples/aws-network-hub-for-terraform
> 目标仓：cloudnative-vpc-hub
> 
> 本指南逐步告诉你：哪个文件要改、改哪里、改成什么。

---

## 第1步：下载源仓

```bash
git clone https://github.com/aws-samples/aws-network-hub-for-terraform.git
cd aws-network-hub-for-terraform
```

---

## 第2步：改 provider.tf（最简单，1分钟）

**文件位置**：`provider.tf`

**改之前**：
```hcl
terraform {
  required_providers {
    aws = {                          # ← 改这里
      source  = "hashicorp/aws"      # ← 改这里
      version = ">= 4.4.0"           # ← 改这里
    }
  }
  required_version = "~> 1.1"
}

provider "aws" {                     # ← 改这里
  region = var.aws_region            # ← 改这里
  default_tags {
    tags = local.tags
  }
}
```

**改之后**：
```hcl
terraform {
  required_providers {
    huaweicloud = {                  # aws → huaweicloud
      source  = "huaweicloud/huaweicloud"  # hashicorp/aws → huaweicloud/huaweicloud
      version = ">= 1.60"           # 版本号换成华为云provider版本
    }
  }
  required_version = ">= 1.0"
}

provider "huaweicloud" {             # aws → huaweicloud
  region = var.region                # aws_region → region
}
```

**就改4处，其他不用动。**

---

## 第3步：改 backend.tf（2分钟）

**文件位置**：`backend.tf`

原来用S3存Terraform状态，华为云用OBS存。

**改之前**（大概长这样）：
```hcl
terraform {
  backend "s3" {                     # ← 改这里
    bucket = "xxx"
    key    = "xxx"
    region = "xxx"
  }
}
```

**改之后**：
```hcl
terraform {
  backend "s3" {                     # 华为云OBS兼容S3协议，不用改backend类型！
    bucket                      = "your-obs-bucket"
    key                         = "terraform.tfstate"
    region                      = "cn-north-4"
    endpoint                    = "obs.cn-north-4.myhuaweicloud.com"  # 新增这行
    skip_credentials_validation = true                                  # 新增这行
    skip_region_validation      = true                                  # 新增这行
  }
}
```

**关键点**：华为云OBS兼容S3协议，backend类型仍然是`s3`，但要加`endpoint`指向华为云OBS。

---

## 第4步：改 variables.tf（2分钟）

**文件位置**：`variables.tf`

**改之前**：
```hcl
variable "aws_region" {              # ← 改变量名
  description = "AWS region being deployed to"
  type        = string
}
```

**改之后**：
```hcl
variable "region" {                  # aws_region → region
  description = "华为云区域"
  type        = string
  default     = "cn-north-4"         # 加个默认值
}
```

其他变量（environment, env_config, vpc_endpoints, tags）**不用改**，保持原样。

---

## 第5步：改 main.tf（最核心，10分钟）

**文件位置**：`main.tf`

这个文件调用了5个模块，还定义了IAM和KMS资源。逐块改：

### 5.1 模块调用部分

**改之前**：
```hcl
module "ipam" { ... }               # ← 删除！华为云没有IPAM
module "tgw" { ... }                # ← 改名！tgw → er（企业路由器）
module "vpc_endpoints" { ... }      # ← 保留，改内部资源
module "dns" { ... }                # ← 保留，改内部资源
module "network_firewall_vpc" { ... } # ← 改名！→ firewall_vpc
```

**改之后**：
```hcl
# module "ipam" 删除，华为云没有IPAM服务
# IPAM的功能在华为云中通过VPC网段规划手动实现

module "er" {                        # tgw → er
  source                = "./modules/er"     # 模块路径也要改
  er_route_tables       = local.config.tgw_route_tables  # 变量名可保持
  cidr                  = local.config.ipam_cidr
  az_names              = local.availability_zone_names
  environment           = var.environment
}

module "vpc_endpoints" {             # 保留
  source              = "./modules/vpc_endpoints"
  kms_key_id          = huaweicloud_kms_key.log_key.id   # aws_kms_key → huaweicloud_kms_key
  iam_role_id         = huaweicloud_identity_role.flow_logs.id  # 改IAM引用
  er_route_tables     = module.er.er_route_table          # tgw → er
  er                  = module.er.er                      # tgw → er
  cidr                = local.config.ipam_cidr
  interface_endpoints = local.endpoints
  az_names            = local.availability_zone_names
  environment         = var.environment
}

module "dns" {                       # 保留
  source              = "./modules/dns"
  kms_key_id          = huaweicloud_kms_key.log_key.id
  iam_role_id         = huaweicloud_identity_role.flow_logs.id
  er_route_tables     = module.er.er_route_table
  er                  = module.er.er
  cidr                = local.config.ipam_cidr
  root_domain         = local.config.root_domain
  interface_endpoints = local.endpoints
  az_names            = local.availability_zone_names
  environment         = var.environment
}

module "firewall_vpc" {              # network_firewall_vpc → firewall_vpc
  source           = "./modules/firewall_vpc"  # 模块路径改
  kms_key_id       = huaweicloud_kms_key.log_key.id
  iam_role_id      = huaweicloud_identity_role.flow_logs.id
  er_route_tables  = module.er.er_route_table
  er               = module.er.er
  cidr             = local.config.ipam_cidr
  az_names         = local.availability_zone_names
  environment      = var.environment
  region           = var.region                    # aws_region → region
}
```

### 5.2 IAM资源部分

**改之前**：
```hcl
resource "aws_iam_role" "central_network" { ... }
resource "aws_iam_policy" "central_network" { ... }
resource "aws_iam_policy_attachment" "central_network" { ... }
resource "aws_iam_role" "flow_logs" { ... }
resource "aws_iam_role_policy" "flow_logs" { ... }
```

**改之后**：
```hcl
resource "huaweicloud_identity_role" "central_network" {   # aws_iam_role → huaweicloud_identity_role
  name        = "${var.environment}_network_automation_role"
  description = "Central network automation role"
  # 华为云IAM角色的策略写法不同，需要用agency或自定义策略
  # 具体策略内容需要参考华为云IAM API文档调整
}

resource "huaweicloud_identity_role" "flow_logs" {          # 同上
  name        = "${var.environment}_endpoint_vpc_flow_logs"
  description = "VPC flow logs role"
}
```

**注意**：华为云IAM的策略语法和AWS不同，这部分需要对照华为云IAM文档重写策略内容。

### 5.3 KMS资源部分

**改之前**：
```hcl
resource "aws_kms_key" "log_key" { ... }
```

**改之后**：
```hcl
resource "huaweicloud_kms_key" "log_key" {                # aws_kms_key → huaweicloud_kms_key
  key_alias       = "vpc-flow-logs-${var.environment}"
  key_description = "KMS key for VPC flow logs encryption"
  pending_days    = "7"                                    # deletion_window_in_days → pending_days
}
```

---

## 第6步：改5个模块目录（核心工作量，30-60分钟）

这是**最核心的工作**。源仓有5个模块目录，需要逐个改：

### 6.1 modules/ipam/ → 删除

华为云没有IPAM服务，这个模块**直接删除**。
IPAM的功能（网段分配管理）在华为云中通过VPC网段规划手动实现。

### 6.2 modules/tgw/ → 改名为 modules/er/

**核心替换表**：

| AWS Terraform资源 | 华为云Terraform资源 | 说明 |
|-------------------|---------------------|------|
| `aws_ec2_transit_gateway` | `huaweicloud_er_instance_v3` | Transit Gateway → 企业路由器 |
| `aws_ec2_transit_gateway_route_table` | `huaweicloud_er_route_table_v3` | 路由表 |
| `aws_ec2_transit_gateway_vpc_attachment` | `huaweicloud_er_vpc_attachment_v3` | VPC挂载 |
| `aws_ec2_transit_gateway_route` | `huaweicloud_er_route_v3` | 路由条目 |

**操作方法**：
1. 把文件夹名从 `tgw` 改为 `er`
2. 打开里面的 `.tf` 文件
3. 把上面左边的资源名替换为右边的
4. 把资源内的参数名对照华为云Terraform文档调整

**举例**：

改之前：
```hcl
resource "aws_ec2_transit_gateway" "this" {
  description                     = "Transit Gateway"
  default_route_table_association = "disable"
  default_route_table_propagation = "disable"
  tags                            = local.tags
}
```

改之后：
```hcl
resource "huaweicloud_er_instance_v3" "this" {
  name        = "${var.environment}-er"
  asn         = "64512"
  description = "Enterprise Router"
}
```

### 6.3 modules/network_firewall_vpc/ → 改名为 modules/firewall_vpc/

**核心替换表**：

| AWS Terraform资源 | 华为云Terraform资源 | 说明 |
|-------------------|---------------------|------|
| `aws_networkfirewall_firewall` | `huaweicloud_vpc_firewall_v3` | 防火墙实例 |
| `aws_networkfirewall_firewall_policy` | `huaweicloud_vpc_firewall_policy_v3` | 防火墙策略 |
| `aws_networkfirewall_rule_group` | `huaweicloud_vpc_firewall_rule_group_v3` | 规则组 |
| `aws_vpc` | `huaweicloud_vpc_v1` | VPC |
| `aws_subnet` | `huaweicloud_vpc_subnet_v1` | 子网 |
| `aws_route_table` | `huaweicloud_vpc_route_table_v1` | 路由表 |
| `aws_flow_log` | `huaweicloud_vpc_flow_log_v1` | 流日志 |

**特别注意**：防火墙规则的语法差异较大！
- AWS Network Firewall用5元组（source/destination/protocol/port/action）
- 华为云VPC边界防火墙也支持类似规则，但JSON格式不同
- 需要对照华为云文档逐条改写规则

### 6.4 modules/vpc_endpoints/ → 保留名称，改内部资源

**核心替换表**：

| AWS Terraform资源 | 华为云Terraform资源 | 说明 |
|-------------------|---------------------|------|
| `aws_vpc_endpoint` | `huaweicloud_vpc_endpoint_v1` | VPC终端节点 |
| `aws_vpc` | `huaweicloud_vpc_v1` | VPC |
| `aws_subnet` | `huaweicloud_vpc_subnet_v1` | 子网 |
| `aws_security_group` | `huaweicloud_networking_secgroup_v2` | 安全组 |
| `aws_route53_resolver_endpoint` | 无直接对应 | 需用华为云DNS服务替代 |

### 6.5 modules/dns/ → 保留名称，改内部资源

**核心替换表**：

| AWS Terraform资源 | 华为云Terraform资源 | 说明 |
|-------------------|---------------------|------|
| `aws_route53_zone` | `huaweicloud_dns_zone_v2` | DNS区域 |
| `aws_route53_record` | `huaweicloud_dns_recordset_v2` | DNS记录 |
| `aws_route53_resolver_rule` | 无直接对应 | 华为云DNS解析规则语法不同 |
| `aws_route53_resolver_endpoint` | 无直接对应 | 需用华为云DNS终端节点替代 |

---

## 第7步：改 data.tf（1分钟）

**文件位置**：`data.tf`

**改之前**：
```hcl
data "aws_organizations_organization" "main" { ... }
data "aws_caller_identity" "current" { ... }
```

**改之后**：
```hcl
# aws_organizations_organization → 华为云无直接对应
# 华为云使用IAM项目或企业组织管理，需根据实际架构调整
# 如果不用多账号，可以删除这个data源

# aws_caller_identity → 删除
# 华为云中通过环境变量获取AK/SK，不需要这个data源
```

---

## 第8步：改 locals.tf 和 config.auto.tfvars（3分钟）

**文件位置**：`locals.tf`

把里面引用 `aws_region` 的地方改为 `region`。
把 `aws_org_arn` 等AWS特有的变量根据实际情况调整或删除。

**文件位置**：`config.auto.tfvars`

把AWS的配置值改为华为云的值，例如：
- `aws_region = "eu-central-1"` → `region = "cn-north-4"`
- 其他网络配置（CIDR等）可以保持不变

---

## 第9步：改 example-spoke-vpc/ 目录（5分钟）

这个是示例Spoke VPC，同样按上面的替换表把：
- `aws_vpc` → `huaweicloud_vpc_v1`
- `aws_subnet` → `huaweicloud_vpc_subnet_v1`
- `aws_ec2_transit_gateway_vpc_attachment` → `huaweicloud_er_vpc_attachment_v3`
- `aws_route_table` → `huaweicloud_vpc_route_table_v1`

---

## 第10步：删除AWS特有文件

- 删除 `images/` 目录（AWS品牌图片，需替换为华为云图标）
- 删除 `.terraform-docs.yml`（如需可重新生成）

---

## 总结：你需要改的文件清单

| 序号 | 文件 | 改动量 | 难度 | 说明 |
|------|------|--------|------|------|
| 1 | `provider.tf` | 4处 | ⭐ | 换Provider名和source |
| 2 | `backend.tf` | 3处 | ⭐ | 加OBS endpoint |
| 3 | `variables.tf` | 1处 | ⭐ | aws_region→region |
| 4 | `main.tf` | 多处 | ⭐⭐ | 模块调用+IAM+KMS |
| 5 | `data.tf` | 2处 | ⭐ | 删除AWS data源 |
| 6 | `locals.tf` | 少量 | ⭐ | 变量名替换 |
| 7 | `config.auto.tfvars` | 少量 | ⭐ | 配置值替换 |
| 8 | `modules/ipam/` | 删除 | ⭐ | 整个目录删除 |
| 9 | `modules/tgw/` | 多处 | ⭐⭐⭐ | **核心**：TGW→ER资源替换 |
| 10 | `modules/network_firewall_vpc/` | 多处 | ⭐⭐⭐ | **核心**：防火墙规则改写 |
| 11 | `modules/vpc_endpoints/` | 多处 | ⭐⭐ | VPC+安全组资源替换 |
| 12 | `modules/dns/` | 多处 | ⭐⭐ | DNS资源替换 |
| 13 | `example-spoke-vpc/` | 多处 | ⭐⭐ | 同上替换 |
| 14 | `images/` | 删除+替换 | ⭐ | 换华为云架构图标 |

## 需要参考的华为云文档

在改模块时，对照这些文档查Terraform资源参数：

| 模块 | 参考文档 |
|------|----------|
| ER | https://support.huaweicloud.com/api-er/er-apis-overview.html |
| VPC | https://support.huaweicloud.com/api-vpc/vpc-api-overview.html |
| 防火墙 | https://support.huaweicloud.com/api-cfw/cfw-apis-overview.html |
| DNS | https://support.huaweicloud.com/api-dns/dns-api-overview.html |
| KMS | https://support.huaweicloud.com/api-kms/kms-api-overview.html |
| IAM | https://support.huaweicloud.com/api-iam/iam-api-overview.html |

华为云Terraform Provider文档：https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs