resource "proxmox_download_file" "debian" {
  node_name    = "jitserver"
  datastore_id = "local"
  content_type = "import"

  url = "https://cloud.debian.org/images/cloud/trixie/latest/debian-13-genericcloud-amd64.qcow2"
}