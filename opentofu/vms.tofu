locals {
  # TODO: create "vm" block for all vms, and keep debian separate for alpine
  debian-vms = {
    test-opentofu = {
      vm_id = 150
      ip    = "192.168.0.221"
    }
  }
}

resource "proxmox_virtual_environment_file" "debian_vendor_data" {
  node_name    = "jitserver"
  datastore_id = "local"
  content_type = "snippets"

  source_raw {
    file_name = "debian-vendor-data.yaml"
    data      = <<-YAML
      #cloud-config
      package_update: true
      packages:
        - qemu-guest-agent
      runcmd:
        - [systemctl, enable, --now, qemu-guest-agent.service]
    YAML
  }
}

resource "proxmox_virtual_environment_vm" "vm" {
  for_each = local.debian-vms

  name      = each.key
  node_name = "jitserver"
  vm_id     = each.value.vm_id
  started   = true

  agent {
    enabled = true
  }

  clone {
    vm_id = proxmox_virtual_environment_vm.debian.vm_id
    full  = true
  }

  initialization {
    datastore_id        = "local-lvm"
    vendor_data_file_id = proxmox_virtual_environment_file.debian_vendor_data.id

    ip_config {
      ipv4 {
        address = "${each.value.ip}/24"
        gateway = "192.168.0.1"
      }
    }
  }
}
