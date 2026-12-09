# Existing sandbox resources are read only. Never import them.
data "huaweicloud_vpc" "primary" {
  name = "vpc-primary"
}
data "huaweicloud_vpc_subnet" "web" {
  name   = "subnet-web"
  vpc_id = data.huaweicloud_vpc.primary.id
}
data "huaweicloud_networking_secgroup" "web" {
  name = "sg-web"
}
resource "huaweicloud_vpc_subnet" "db" {
  count      = var.create_network ? 1 : 0
  name       = "subnet-db"
  cidr       = "192.168.2.0/24"
  gateway_ip = "192.168.2.1"
  vpc_id     = data.huaweicloud_vpc.primary.id
}
resource "huaweicloud_networking_secgroup" "db" {
  count                = var.create_network ? 1 : 0
  name                 = "sg-db"
  delete_default_rules = true
}
resource "huaweicloud_networking_secgroup_rule" "mysql" {
  count             = var.create_network ? 1 : 0
  security_group_id = huaweicloud_networking_secgroup.db[0].id
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 3306
  port_range_max    = 3306
  remote_group_id   = data.huaweicloud_networking_secgroup.web.id
}
resource "huaweicloud_networking_secgroup_rule" "db_egress" {
  count             = var.create_network ? 1 : 0
  security_group_id = huaweicloud_networking_secgroup.db[0].id
  direction         = "egress"
  ethertype         = "IPv4"
  remote_ip_prefix  = "0.0.0.0/0"
}
# Optional extra ECS. Only enable when lab explicitly authorizes it.
resource "huaweicloud_compute_instance" "student" {
  count              = var.create_ecs ? 1 : 0
  name               = "tf-ecs-student"
  availability_zone  = var.ecs_az
  image_id           = var.ecs_image_id
  flavor_id          = var.ecs_flavor_id
  security_group_ids = [data.huaweicloud_networking_secgroup.web.id]
  system_disk_type   = "SAS"
  system_disk_size   = 40
  charging_mode      = "postPaid"
  admin_pass         = var.ecs_password
  network {
    uuid = data.huaweicloud_vpc_subnet.web.id
  }
  lifecycle {
    precondition {
      condition     = var.ecs_az != "" && var.ecs_image_id != "" && var.ecs_flavor_id != "" && length(var.ecs_password) >= 12
      error_message = "Set approved AZ, image ID, flavor ID and a strong ECS password before enabling ECS."
    }
  }
}
