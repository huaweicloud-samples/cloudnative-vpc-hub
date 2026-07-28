# AWS → 华为云 转换报告 - 项目2

## 转换概览

| 项目 | 值 |
|------|-----|
| 源仓 | aws-samples/aws-network-hub-for-terraform |
| 目标仓 | huaweicloud-samples/cloudnative-vpc-hub |
| 转换时间 | 2026-07-27 |
| IaC框架 | Terraform（直接换Provider） |
| 源License | MIT-0 |
| 目标License | MIT-0 |

## 服务映射

| AWS服务 | 华为云服务 | 映射完整度 |
|---------|-----------|-----------|
| VPC | VPC | 高 |
| Transit Gateway | ER (企业路由器) | 高 |
| Network Firewall | VPC边界防火墙 | 高 |
| Route53 Resolver | DNS | 高 |
| VPC Endpoints | VPC终端节点 | 中 |
| VPC Flow Logs | VPC流日志 | 高 |
| RAM | RAM (资源访问管理) | 高 |
| IAM | IAM | 高 |
| CloudTrail | CTS | 高 |

## 文件变更清单

| 文件 | 变更类型 | 说明 |
|------|----------|------|
| README.md | 重写 | AWS格式→华为云17章节标准结构 |
| deploy/terraform/main.tf | 重写 | aws provider→huaweicloud provider |
| LICENSE | 替换 | MIT-0华为云版权 |
| CONTRIBUTING.md | 替换 | 华为云DCO贡献流程 |
| CODE_OF_CONDUCT.md | 替换 | Contributor Covenant v2.1 |
| .github/* | 新增 | Issue/PR模板+CI workflows |

## 未转换项（需人工处理）

| 项目 | 原因 | 建议 |
|------|------|------|
| 源仓Terraform模块细节 | 需逐模块替换aws资源 | 按VPC/ER/防火墙映射表逐个替换 |
| Network Firewall规则 | VPC边界防火墙规则语法有差异 | 需适配华为云防火墙规则格式 |
| Route53 Resolver规则 | DNS解析规则语法差异 | 需适配华为云DNS API |
| 架构图 | AWS品牌资源 | 需替换为华为云架构图标 |

## 评估：手动改动量 **低**

纯网络/安全Terraform项目，所有服务都有高映射度对应，只需换Provider和资源名。这是最适合转换的项目类型。