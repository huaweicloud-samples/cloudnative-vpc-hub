# 华为云OBS兼容S3协议存储Terraform状态
# 使用前请先创建OBS桶
# terraform {
#   backend "s3" {
#     bucket                      = "your-obs-bucket"
#     key                         = "cloudnative-vpc-hub/terraform.tfstate"
#     region                      = "cn-north-4"
#     endpoint                    = "obs.cn-north-4.myhuaweicloud.com"
#     skip_credentials_validation = true
#     skip_region_validation      = true
#   }
# }