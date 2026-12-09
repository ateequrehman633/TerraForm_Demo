terraform {
  required_version = ">= 1.4.0, < 2.0.0"
  required_providers {
    huaweicloud = {
      source  = "huaweicloud/huaweicloud"
      version = "= 1.99.0"
    }
  }
}
provider "huaweicloud" {
  region         = var.region
  security_token = var.security_token == "" ? null : var.security_token
}
