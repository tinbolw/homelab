terraform {
  backend "pg" {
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
  insecure  = true
}
