variable "virtual_environment_endpoint" {
  type = string
}

variable "virtual_environment_api_token" {
  type      = string
  sensitive = true
}

variable "debian_username" {
  type = string
}

variable "debian_password" {
  type      = string
  sensitive = true
}

variable "debian_ssh_public_keys" {
  type    = list(string)
  default = []
}
