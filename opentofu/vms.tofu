locals {
  vm_defaults = {
    debian = {
      template_id         = proxmox_virtual_environment_vm.debian.vm_id
      vendor_data_file_id = proxmox_virtual_environment_file.debian_vendor_data.id
    }
    alpine = {
      template_id         = proxmox_virtual_environment_vm.alpine.vm_id
      vendor_data_file_id = proxmox_virtual_environment_file.alpine_vendor_data.id
    }
  }

  vms = {
    test-opentofu = {
      os    = "debian"
      vm_id = 150
      ip    = "192.168.0.221"
    }
  }
}

resource "proxmox_virtual_environment_file" "debian_vendor_data" {
  node_name    = var.pve_node_name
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

resource "proxmox_virtual_environment_file" "alpine_vendor_data" {
  node_name    = var.pve_node_name
  datastore_id = "local"
  content_type = "snippets"

  source_raw {
    file_name = "alpine-vendor-data.yaml"
    data      = <<-YAML
      #cloud-config
      package_update: true
      packages:
        - qemu-guest-agent
      runcmd:
        - [rc-update, add, qemu-guest-agent, default]
        - [rc-service, qemu-guest-agent, start]
    YAML
  }
}

resource "proxmox_virtual_environment_vm" "vm" {
  for_each = local.vms

  name      = each.key
  node_name = var.pve_node_name
  vm_id     = each.value.vm_id
  started   = true

  agent {
    enabled = true
  }

  clone {
    vm_id = local.vm_defaults[each.value.os].template_id
    full  = true
  }

  initialization {
    datastore_id        = "local-lvm"
    vendor_data_file_id = local.vm_defaults[each.value.os].vendor_data_file_id

    ip_config {
      ipv4 {
        address = "${each.value.ip}/24"
        gateway = "192.168.0.1"
      }
    }
  }
}
