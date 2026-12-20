resource "proxmox_download_file" "debian" {
  node_name    = var.pve_node_name
  datastore_id = "local"
  content_type = "import"

  url = "https://cloud.debian.org/images/cloud/trixie/latest/debian-13-genericcloud-amd64.qcow2"
}

resource "proxmox_download_file" "alpine" {
  node_name    = var.pve_node_name
  datastore_id = "local"
  content_type = "import"

  url = "https://dl-cdn.alpinelinux.org/alpine/v3.25/releases/cloud/alpine-3.25.1-x86_64-cloudinit-r0.qcow2"
}
