resource "proxmox_download_file" "debian" {
  node_name    = var.pve_node_name
  datastore_id = "local"
  content_type = "import"

  url = "https://cloud.debian.org/images/cloud/trixie/latest/debian-13-genericcloud-amd64.qcow2"
}

locals {
  nixos_image_path = "${path.module}/../build/nixos-image/nixos-template.qcow2"
}

resource "proxmox_virtual_environment_file" "nixos_image" {
  node_name    = var.pve_node_name
  datastore_id = "local"
  content_type = "import"

  source_file {
    path      = local.nixos_image_path
    file_name = "nixos-template.qcow2"
    checksum  = fileexists(local.nixos_image_path) ? filesha256(local.nixos_image_path) : null
  }

  lifecycle {
    precondition {
      condition     = fileexists(local.nixos_image_path)
      error_message = "Run make build-nixos-image before provisioning."
    }
  }
}
