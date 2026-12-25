resource "proxmox_virtual_environment_vm" "nixos_template" {
  name          = "nixos-26-11-template"
  node_name     = var.pve_node_name
  vm_id         = 9001
  template      = true
  started       = false
  on_boot       = false
  boot_order    = ["scsi0"]
  scsi_hardware = "virtio-scsi-single"

  agent {
    enabled = true
  }

  cpu {
    cores = 2
    type  = "x86-64-v2-AES"
  }

  memory {
    dedicated = 4096
    floating  = 4096
  }

  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    import_from  = proxmox_virtual_environment_file.nixos_image.id
    iothread     = true
    size         = 8
  }

  network_device {
    firewall = true
  }

  lifecycle {
    replace_triggered_by = [proxmox_virtual_environment_file.nixos_image]
  }
}
