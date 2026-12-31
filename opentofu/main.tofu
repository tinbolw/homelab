terraform {
  backend "pg" {
    conn_str    = var.pg_conn_str
    schema_name = "homelab"
  }

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.126.0" # x-release-please-version
    }
  }
}

provider "proxmox" {
  endpoint  = var.pve_endpoint
  api_token = var.pve_api_token
  insecure  = false
}
