variable "pve_node_name" {
  type = string
}

variable "pve_endpoint" {
  type = string
}

variable "pve_api_token" {
  type      = string
  sensitive = true
}

variable "vm_username" {
  type = string
}

variable "vm_password" {
  type      = string
  sensitive = true
}

variable "vm_ssh_public_keys" {
  type    = list(string)
  default = []
}
