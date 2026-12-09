output "preset_vpc_id" {
  value = data.huaweicloud_vpc.primary.id
}
output "preset_vpc_cidr" {
  value = data.huaweicloud_vpc.primary.cidr
}
output "preset_web_subnet_id" {
  value = data.huaweicloud_vpc_subnet.web.id
}
output "preset_web_sg_id" {
  value = data.huaweicloud_networking_secgroup.web.id
}
output "db_subnet_id" {
  value = try(huaweicloud_vpc_subnet.db[0].id, null)
}
output "db_security_group_id" {
  value = try(huaweicloud_networking_secgroup.db[0].id, null)
}
output "ecs_id" {
  value = try(huaweicloud_compute_instance.student[0].id, null)
}
output "rds_id" {
  value = try(huaweicloud_rds_instance.primary[0].id, null)
}
output "dcs_id" {
  value = try(huaweicloud_dcs_instance.cache[0].id, null)
}
