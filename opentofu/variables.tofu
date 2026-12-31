variable "pg_conn_str" {
  description = "PostgreSQL backend connection string"
  type        = string
}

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
