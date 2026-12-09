# Optional: do not enable until instructor confirms live API permissions/SKU.
resource "huaweicloud_rds_instance" "primary" {
  count               = var.create_rds ? 1 : 0
  name                = "rds-primary"
  flavor              = var.rds_flavor
  availability_zone   = var.rds_azs
  ha_replication_mode = "semisync"
  charging_mode       = "postPaid"
  time_zone           = "UTC+08:00"
  vpc_id              = data.huaweicloud_vpc.primary.id
  subnet_id           = try(huaweicloud_vpc_subnet.db[0].id, null)
  security_group_id   = try(huaweicloud_networking_secgroup.db[0].id, null)
  db {
    type     = "MySQL"
    version  = "5.7"
    password = var.rds_password
    port     = 3306
  }
  volume {
    type = "CLOUDSSD"
    size = 40
  }
  lifecycle {
    precondition {
      condition     = var.create_network && var.rds_flavor != "" && length(distinct(var.rds_azs)) == 2 && length(var.rds_password) >= 12
      error_message = "RDS requires the lab network, approved HA flavor, two distinct AZ codes and a strong password."
    }
  }
}
resource "huaweicloud_dcs_instance" "cache" {
  count              = var.create_dcs ? 1 : 0
  name               = "dcs-discuz"
  engine             = "Redis"
  engine_version     = "5.0"
  capacity           = 0.5
  flavor             = "redis.ha.xu1.tiny.r2.512"
  availability_zones = var.dcs_azs
  vpc_id             = data.huaweicloud_vpc.primary.id
  subnet_id          = try(huaweicloud_vpc_subnet.db[0].id, null)
  charging_mode      = "postPaid"
  whitelist_enable   = true
  whitelists {
    group_name = "web-only"
    ip_address = ["${var.web_private_ip}/32"]
  }
  lifecycle {
    precondition {
      condition     = var.create_network && length(distinct(var.dcs_azs)) == 2 && can(cidrhost("${var.web_private_ip}/32", 0))
      error_message = "DCS requires the lab network, two approved AZ codes and the private IP of ecs-web."
    }
  }
}
