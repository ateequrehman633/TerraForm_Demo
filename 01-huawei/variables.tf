variable "region" {
  type    = string
  default = "ap-southeast-3"
}
variable "security_token" {
  type      = string
  sensitive = true
  default   = ""
}
variable "create_network" {
  type    = bool
  default = false
}
variable "create_ecs" {
  type    = bool
  default = false
}
variable "create_rds" {
  type    = bool
  default = false
}
variable "create_dcs" {
  type    = bool
  default = false
}
variable "ecs_az" {
  type    = string
  default = ""
}
variable "ecs_image_id" {
  type    = string
  default = ""
}
variable "ecs_flavor_id" {
  type    = string
  default = ""
}
variable "ecs_password" {
  type      = string
  sensitive = true
  default   = ""
}
variable "rds_flavor" {
  type    = string
  default = ""
}
variable "rds_azs" {
  type    = list(string)
  default = []
}
variable "rds_password" {
  type      = string
  sensitive = true
  default   = ""
}
variable "dcs_azs" {
  type    = list(string)
  default = []
}
variable "web_private_ip" {
  type    = string
  default = ""
}
