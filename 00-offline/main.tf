terraform {
  required_version = ">= 1.4.0, < 2.0.0"
}
variable "message" {
  type    = string
  default = "HCCDP Terraform Lab v1"
}
resource "terraform_data" "demo" {
  input = var.message
}
output "message" {
  value = terraform_data.demo.output
}
