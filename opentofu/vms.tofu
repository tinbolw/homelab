locals {
  # TODO: create "vm" block for all vms, and keep debian separate for alpine
  debian-vms = {
    test-opentofu = {
      vm_id = 150
      ip    = "192.168.0.47"
    }
  }
}

resource "proxmox_virtual_environment_vm" "vm" {
  for_each = local.debian-vms

  name      = each.key
  node_name = "jitserver"
  vm_id     = each.value.vm_id
  started   = true

  clone {
    vm_id = proxmox_virtual_environment_vm.debian.vm_id
    full  = true
  }

  initialization {
    datastore_id = "local-lvm"
    ip_config {
      ipv4 {
        address = "${each.value.ip}/24"
        gateway = "192.168.0.1"
      }
    }
  }
}
