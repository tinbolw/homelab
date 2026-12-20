resource "proxmox_virtual_environment_vm" "debian" {
  name       = "debian-13-genericcloud-amd64"
  node_name  = var.pve_node_name
  vm_id      = 9000
  template   = true
  started    = false
  on_boot    = false
  boot_order = ["scsi0"]

  scsi_hardware = "virtio-scsi-single"

  initialization {
    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    user_account {
      username = var.vm_username
      password = var.vm_password
      keys     = var.vm_ssh_public_keys
    }
  }

  memory {
    dedicated = 4096
    floating  = 4096
  }

  cpu {
    cores = 2
    type  = "x86-64-v2-AES"
  }

  disk {
    interface   = "scsi0"
    import_from = proxmox_download_file.debian.id
    iothread    = true
    size        = 8
  }

  network_device {
    firewall = true
  }
}

resource "proxmox_virtual_environment_vm" "alpine" {
  name       = "alpine-3.25-x86-64-cloudinit"
  node_name  = var.pve_node_name
  vm_id      = 9001
  template   = true
  started    = false
  on_boot    = false
  boot_order = ["scsi0"]

  scsi_hardware = "virtio-scsi-single"

  initialization {
    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    user_account {
      username = var.vm_username
      password = var.vm_password
      keys     = var.vm_ssh_public_keys
    }
  }

  memory {
    dedicated = 4096
    floating  = 4096
  }

  cpu {
    cores = 2
    type  = "x86-64-v2-AES"
  }

  disk {
    interface   = "scsi0"
    import_from = proxmox_download_file.alpine.id
    iothread    = true
    size        = 8
  }

  network_device {
    firewall = true
  }
}
